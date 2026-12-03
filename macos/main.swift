import AppKit
import SwiftUI
import Foundation
import IOKit
#if WIDGET_SUPPORT
import WidgetKit
#endif

struct ThreadUsage {
    let id: String
    let title: String
    let tokens: Int
    let model: String
    let updatedAtMs: Int64
}

struct UsageSnapshot {
    let current: ThreadUsage?
    let recent: [ThreadUsage]
    let totalRecentTokens: Int
    let checkedAt: Date
    let error: String?
}

struct AccountUsage {
    let shortWindow: AccountUsageWindow?
    let totalWindow: AccountUsageWindow?
    let resetCredits: ResetCredits?
    let planType: String?
    let lastSuccessAt: Date

    var windows: [AccountUsageWindow] { [shortWindow, totalWindow].compactMap { $0 } }
    var planLabel: String {
        switch planType?.lowercased() {
        case "prolite": return "Pro Lite"
        case "pro": return "Pro"
        case "plus": return "Plus"
        default: return planType?.capitalized ?? "Codex"
        }
    }
}

struct ResetCredits {
    let availableCount: Int
    let expirations: [Date]

    func summary(cached: Bool, now: Date = Date()) -> (count: String, expiry: String) {
        let earliest = expirations.min()
        if availableCount > 0, let earliest, earliest <= now {
            return ("上次 \(availableCount) 张", "到期记录待刷新")
        }
        let count = cached ? "缓存 \(availableCount) 张" : "\(availableCount) 张可用"
        guard availableCount > 0 else { return (count, "") }
        guard let earliest else { return (count, "到期时间未知") }
        let prefix = expirations.count < availableCount ? "已知最早到期 " : "最近到期 "
        return (count, prefix + QuotaTimestamp.label(earliest))
    }
}

struct AccountUsageWindow {
    let remainingPercent: Int
    let usedPercent: Int
    let windowLabel: String
    let resetsAt: Date?
    let durationMinutes: Double?
}

extension AccountUsageWindow {
    func forecast(observed: Date, now: Date, cached: Bool) -> String {
        guard !cached, (0...900).contains(now.timeIntervalSince(observed)),
              let resetsAt, resetsAt > now else { return "请刷新额度后查看估算" }
        guard let durationMinutes, [300, 10080].contains(durationMinutes),
              (0...100).contains(remainingPercent) else { return "本窗口暂无可用估算" }
        let untilReset = resetsAt.timeIntervalSince(observed)
        let elapsed = durationMinutes * 60 - untilReset
        guard elapsed >= 0 else { return "本窗口暂无可用估算" }
        if remainingPercent == 0 { return "最近一次采样时额度已用尽" }
        guard elapsed >= 600, remainingPercent < 100 else { return "消耗样本不足，暂无法估算" }
        let left = elapsed * Double(remainingPercent) / Double(100 - remainingPercent)
        if left >= untilReset { return "按当前均速，预计可用至重置" }
        let end = observed.addingTimeInterval(left)
        guard end > now else { return "请刷新额度后查看估算" }
        return "预计用尽 · " + QuotaTimestamp.label(end)
    }
}

struct AppSnapshot {
    let accountUsage: AccountUsage?
    let threadUsage: UsageSnapshot
    let checkedAt: Date
    let nextRefreshAt: Date
    let accountError: String?
    var dailyTokens: DailyTokenUsage = .empty()
}

struct NeedsYouItem: Decodable, Identifiable, Equatable {
    let id: String
    let kind: String
    let title: String
    let project: String
    let status: String
    let summary: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case id, kind, title, project, status, summary
        case updatedAt = "updated_at"
    }
}

struct NeedsYouSnapshot: Decodable {
    let state: String
    let count: Int
    let approvalCount: Int
    let inputCount: Int
    let attentionCount: Int
    let runningCount: Int
    let updatedAt: String
    let items: [NeedsYouItem]

    enum CodingKeys: String, CodingKey {
        case state, count, items
        case approvalCount = "approval_count"
        case inputCount = "input_count"
        case attentionCount = "attention_count"
        case runningCount = "running_count"
        case updatedAt = "updated_at"
    }

    var label: String {
        switch state {
        case "needs_you": return "需要你"
        case "attention": return "需要查看"
        case "running": return "运行中"
        default: return "当前空闲"
        }
    }

    var isStale: Bool {
        guard let date = DailyTokenReader.date(updatedAt) else { return true }
        return Date().timeIntervalSince(date) > 120
    }

    var detailText: String {
        var parts: [String] = []
        if approvalCount > 0 { parts.append("\(approvalCount) 待审批") }
        if inputCount > 0 { parts.append("\(inputCount) 待回复") }
        if attentionCount > 0 { parts.append("\(attentionCount) 异常") }
        if runningCount > 0 { parts.append("\(runningCount) 运行中") }
        let summary = parts.isEmpty ? "没有待处理任务" : parts.joined(separator: " · ")
        return isStale ? summary + " · 状态已缓存" : summary
    }

    var color: NSColor {
        switch state {
        case "needs_you": return .systemRed
        case "attention": return .systemOrange
        case "running": return .systemCyan
        default: return .systemGreen
        }
    }
}

final class NeedsYouReader {
    private let path: URL

    init(home: URL = FileManager.default.homeDirectoryForCurrentUser) {
        path = home
            .appendingPathComponent("Library/Application Support/CodexQuotaWatch")
            .appendingPathComponent("needs-you-snapshot.json")
    }

    func read() -> (NeedsYouSnapshot?, String?) {
        guard FileManager.default.fileExists(atPath: path.path) else {
            return (nil, "任务状态服务尚未生成收件箱")
        }
        do {
            let data = try Data(contentsOf: path)
            let snapshot = try JSONDecoder().decode(NeedsYouSnapshot.self, from: data)
            return (snapshot, nil)
        } catch {
            return (nil, "任务状态数据读取失败")
        }
    }
}


// Local records only: neither provider's account-wide billing history is inferred.
struct DailyTokenUsage {
    struct Day {
        let date: Date
        var codex: Int = 0
        var deepSeek: Int = 0
    }
    var days: [Day]
    var codexStatus: String?
    var deepSeekStatus: String?
    static func calendar(_ zone: TimeZone = .current) -> Calendar {
        var calendar = Calendar(identifier: .gregorian); calendar.timeZone = zone
        return calendar
    }
    static func empty(now: Date = Date(), zone: TimeZone = .current) -> DailyTokenUsage {
        let calendar = calendar(zone), today = calendar.startOfDay(for: now)
        return DailyTokenUsage(days: (-6...0).map { Day(date: calendar.date(byAdding: .day, value: $0, to: today)!) },
                               codexStatus: "读取中", deepSeekStatus: "读取中")
    }
    static func number(_ count: Int) -> String {
        if count >= 1_000_000_000 { return String(format: "%.2fB", Double(count) / 1_000_000_000) }
        if count >= 1_000_000 { return String(format: "%.2fM", Double(count) / 1_000_000) }
        if count >= 1000 { return String(format: "%.1fK", Double(count) / 1000) }
        return String(count)
    }
}

final class DailyTokenReader {
    struct Event { let date: Date; let tokens: Int }
    private struct Cached { let modified: Date; let size: Int; let inode: UInt64; let offset: UInt64; let previous: (Int, Int)?; let events: [String: Event] }
    private var cache: [String: Cached] = [:]
    private let lock = NSLock()
    private let home: URL
    init(home: URL = URL(fileURLWithPath: NSHomeDirectory())) { self.home = home }
    private static let fractionalDate: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
    private static let wholeDate = ISO8601DateFormatter()
    static func date(_ value: String) -> Date? {
        fractionalDate.date(from: value) ?? wholeDate.date(from: value)
    }
    // Input already includes cached input; reasoning output is already in output.
    static func counts(_ value: Any?) -> (Int, Int)? {
        guard let dict = value as? [String: Any], let input = dict["input_tokens"] as? Int,
              let output = dict["output_tokens"] as? Int, input >= 0, output >= 0,
              input <= Int.max - output else { return nil }
        return (input, output)
    }
    static func consume(_ line: Data, previous: inout (Int, Int)?, events: inout [String: Event]) {
        guard let object = try? JSONSerialization.jsonObject(with: line) as? [String: Any],
              let payload = object["payload"] as? [String: Any], payload["type"] as? String == "token_count",
              let info = payload["info"] as? [String: Any], let total = counts(info["total_token_usage"]) else { return }
        let old = previous
        previous = total
        let delta: (Int, Int)?
        if let old, total.0 >= old.0, total.1 >= old.1 { delta = (total.0 - old.0, total.1 - old.1) }
        else { delta = counts(info["last_token_usage"]) }
        guard let delta, delta.0 + delta.1 > 0,
              let stamp = object["timestamp"] as? String, let date = date(stamp) else { return }
        // The same recorded event may appear in both sessions and archived copies.
        let key = "\(stamp)|\(total.0)|\(total.1)"
        events[key] = Event(date: date, tokens: delta.0 + delta.1)
    }
    private func scan(_ path: URL, resume: Cached? = nil) throws -> (UInt64, (Int, Int)?, [String: Event]) {
        // Reuse one line buffer, including for multi-MB image records. Only
        // token events need a Foundation object or JSON decoding.
        guard let file = fopen(path.path, "rb") else { throw CocoaError(.fileReadUnknown) }
        var line: UnsafeMutablePointer<CChar>?
        var capacity = 0
        defer {
            free(line)
            fclose(file)
        }
        var previous = resume?.previous
        var events = resume?.events ?? [:]
        var offset = resume?.offset ?? 0
        guard fseeko(file, off_t(offset), SEEK_SET) == 0 else { throw CocoaError(.fileReadUnknown) }
        while true {
            let count = getline(&line, &capacity, file)
            if count < 0 {
                guard feof(file) != 0 else { throw CocoaError(.fileReadUnknown) }
                break
            }
            guard let line, count > 0, line[count - 1] == 10 else { break }
            if strstr(line, "token_count") != nil {
                autoreleasepool {
                    Self.consume(Data(bytes: line, count: count - 1), previous: &previous, events: &events)
                }
            }
            offset += UInt64(count)
        }
        guard ferror(file) == 0 else { throw CocoaError(.fileReadUnknown) }
        // An unterminated live write is retried when the file changes.
        return (offset, previous, events)
    }
    func read(now: Date = Date(), zone: TimeZone = .current) -> DailyTokenUsage {
        lock.lock(); defer { lock.unlock() }
        var result = DailyTokenUsage.empty(now: now, zone: zone)
        let calendar = DailyTokenUsage.calendar(zone), start = result.days[0].date
        var events: [String: Event] = [:], paths = Set<String>(), rootsFound = false, failure = false
        for name in ["sessions", "archived_sessions"] {
            let root = home.appendingPathComponent(".codex/" + name)
            guard FileManager.default.fileExists(atPath: root.path) else { continue }
            rootsFound = true
            guard let files = FileManager.default.enumerator(at: root, includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey], errorHandler: { _, _ in failure = true; return true }) else { failure = true; continue }
            for case let path as URL in files where path.pathExtension == "jsonl" {
                do {
                    let values = try path.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey])
                    let modified = values.contentModificationDate ?? .distantPast, size = values.fileSize ?? 0
                    guard modified >= start else { continue }
                    paths.insert(path.path)
                    if cache[path.path]?.modified != modified || cache[path.path]?.size != size {
                        let inode = (try FileManager.default.attributesOfItem(atPath: path.path)[.systemFileNumber] as? NSNumber)?.uint64Value ?? 0
                        let old = cache[path.path]
                        let resume = old != nil && inode != 0 && old!.inode == inode && size > old!.size ? old : nil
                        let scanned = try scan(path, resume: resume)
                        cache[path.path] = Cached(modified: modified, size: size, inode: inode, offset: scanned.0, previous: scanned.1, events: scanned.2)
                    }
                    for (key, event) in cache[path.path]?.events ?? [:] where event.date >= start && event.date <= now { events[key] = event }
                } catch { failure = true }
            }
        }
        cache = cache.filter { paths.contains($0.key) }
        // Events are already bounded by start and now. The local day
        // boundaries account for daylight saving without calendar work per event.
        let boundaries = result.days.map { calendar.startOfDay(for: $0.date) }
        for event in events.values {
            if let index = boundaries.lastIndex(where: { $0 <= event.date }) {
                result.days[index].codex += event.tokens
            }
        }
        result.codexStatus = failure ? "部分记录未读到" : (rootsFound ? nil : "未找到会话记录")
        let database = home.appendingPathComponent(".codex/tools/deepseek/state/usage.sqlite3")
        guard FileManager.default.fileExists(atPath: database.path) else { result.deepSeekStatus = "未找到本机记录"; return result }
        let process = Process(), pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/sqlite3")
        process.arguments = ["-readonly", "-json", database.path,
            "select started,total_tokens,prompt_tokens,completion_tokens from calls where julianday(started)>=julianday(\(start.timeIntervalSince1970),'unixepoch') and julianday(started)<=julianday(\(now.timeIntervalSince1970),'unixepoch');"]
        process.standardOutput = pipe; process.standardError = FileHandle.nullDevice
        do {
            try process.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile(); process.waitUntilExit()
            guard process.terminationStatus == 0 else { result.deepSeekStatus = "本机记录读取失败"; return result }
            let rows = data.isEmpty ? [] : (try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? [])
            var incomplete = false
            for row in rows {
                guard let stamp = row["started"] as? String, let date = Self.date(stamp),
                      let index = result.days.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: date) }) else { incomplete = true; continue }
                let total = row["total_tokens"] as? Int ?? {
                    guard let input = row["prompt_tokens"] as? Int, let output = row["completion_tokens"] as? Int, input >= 0, output >= 0, input <= Int.max - output else { return nil as Int? }
                    return input + output
                }()
                if let total, total >= 0 { result.days[index].deepSeek += total } else { incomplete = true }
            }
            result.deepSeekStatus = incomplete ? "部分调用缺少用量" : nil
        } catch { result.deepSeekStatus = "本机记录读取失败" }
        return result
    }
}

private enum UsageColors {
    static let good = NSColor(calibratedRed: 83 / 255, green: 145 / 255, blue: 105 / 255, alpha: 1)
    static let warning = NSColor(calibratedRed: 205 / 255, green: 151 / 255, blue: 67 / 255, alpha: 1)
    static let low = NSColor(calibratedRed: 184 / 255, green: 83 / 255, blue: 83 / 255, alpha: 1)
    static let empty = NSColor(calibratedRed: 246 / 255, green: 246 / 255, blue: 243 / 255, alpha: 1)
    static let unknown = NSColor(calibratedRed: 116 / 255, green: 121 / 255, blue: 128 / 255, alpha: 1)
    static let details = NSColor(calibratedRed: 250 / 255, green: 250 / 255, blue: 248 / 255, alpha: 1)
    static let detailText = NSColor(calibratedRed: 92 / 255, green: 95 / 255, blue: 99 / 255, alpha: 1)
    static let quotaBlue = NSColor(calibratedRed: 20 / 255, green: 128 / 255, blue: 245 / 255, alpha: 1)
    static let quotaAmber = NSColor(calibratedRed: 245 / 255, green: 156 / 255, blue: 33 / 255, alpha: 1)
    static let quotaCoral = NSColor(calibratedRed: 245 / 255, green: 74 / 255, blue: 64 / 255, alpha: 1)

    static func color(for remaining: Int?) -> NSColor {
        guard let remaining else { return unknown }
        if remaining <= 0 { return empty }
        if remaining <= 10 { return quotaCoral }
        if remaining <= 50 { return quotaAmber }
        return quotaBlue
    }

    static func textColor(on background: NSColor) -> NSColor {
        guard let rgb = background.usingColorSpace(.deviceRGB) else { return .white }
        let luminance = 0.2126 * rgb.redComponent + 0.7152 * rgb.greenComponent + 0.0722 * rgb.blueComponent
        return luminance > 0.62 ? NSColor(calibratedWhite: 0.16, alpha: 1) : .white
    }
}

private enum MenuBarQuotaGlyph {
    static func image(short: Int?, total: Int?, statusColor: NSColor? = nil) -> NSImage {
        let remaining = [short, total].compactMap { $0 }.min()
        let ringOffset: CGFloat = statusColor == nil ? 0 : 10
        return NSImage(size: NSSize(width: 16 + ringOffset, height: 18), flipped: false) { _ in
            let center = NSPoint(x: 8 + ringOffset, y: 9)
            let track = NSBezierPath(ovalIn: NSRect(x: 2 + ringOffset, y: 3, width: 12, height: 12))
            track.lineWidth = 1.6
            NSColor.labelColor.withAlphaComponent(0.22).setStroke()
            track.stroke()
            if let remaining, remaining > 0 {
                let arc = NSBezierPath()
                arc.appendArc(withCenter: center, radius: 6, startAngle: 90,
                              endAngle: 90 - 360 * CGFloat(remaining) / 100, clockwise: true)
                arc.lineWidth = 1.8
                arc.lineCapStyle = .round
                UsageColors.color(for: remaining).setStroke()
                arc.stroke()
            }
            NSColor.labelColor.withAlphaComponent(0.8).setFill()
            NSBezierPath(ovalIn: NSRect(x: 6.5 + ringOffset, y: 7.5, width: 3, height: 3)).fill()
            if let statusColor {
                // Keep status separate from quota: a 5 pt dot, vertically centered,
                // with about 5 pt of clear space before the ring's outer stroke.
                statusColor.setFill()
                NSBezierPath(ovalIn: NSRect(x: 1, y: 6.5, width: 5, height: 5)).fill()
            }
            return true
        }
    }
}

final class AccountUsageReader: NSObject, URLSessionWebSocketDelegate {
    static func resolveCodexPath(environment: [String: String] = ProcessInfo.processInfo.environment,
                                 executable: (String) -> Bool = FileManager.default.isExecutableFile(atPath:)) -> String? {
        let candidates = [environment["CODEX_BINARY"],
            "/Applications/Codex.app/Contents/Resources/codex",
            "/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex",
            "/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex",
            "/Applications/ChatGPT.app/Contents/Resources/codex"].compactMap { $0 }
        return candidates.first(where: executable)
    }
    private let url = URL(string: "ws://127.0.0.1:47891")!
    private var serverProcess: Process?
    private let cacheURL = URL(fileURLWithPath: NSHomeDirectory())
        .appendingPathComponent(".codex")
        .appendingPathComponent("codex-usage-bar-cache.json")

    func read() -> (AccountUsage?, String?) {
        if let usage = readFromServer() {
            saveCache(usage)
            return (usage, nil)
        }

        startServerIfNeeded()
        Thread.sleep(forTimeInterval: 1.0)

        if let usage = readFromServer() {
            saveCache(usage)
            return (usage, nil)
        }

        if let cached = loadCache() {
            return (cached, "使用上次成功缓存")
        }

        return (nil, "无法读取 account/rateLimits/read")
    }

    private func startServerIfNeeded() {
        guard serverProcess?.isRunning != true else { return }
        guard let codexPath = Self.resolveCodexPath() else { return }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: codexPath)
        process.arguments = [
            "-c", "features.code_mode_host=true",
            "app-server",
            "--analytics-default-enabled",
            "--listen", "ws://127.0.0.1:47891"
        ]

        let logURL = URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent(".codex")
            .appendingPathComponent("codex-usage-bar-appserver.log")
        FileManager.default.createFile(atPath: logURL.path, contents: nil)
        if let handle = try? FileHandle(forWritingTo: logURL) {
            process.standardOutput = handle
            process.standardError = handle
        }

        do {
            try process.run()
            serverProcess = process
        } catch {
            serverProcess = nil
        }
    }

    private func readFromServer() -> AccountUsage? {
        let session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        let task = session.webSocketTask(with: url)
        let semaphore = DispatchSemaphore(value: 0)
        var result: AccountUsage?

        task.resume()

        let messages: [[String: Any]] = [
            [
                "id": 1,
                "method": "initialize",
                "params": [
                    "clientInfo": ["name": "CodexUsageBar", "title": NSNull(), "version": "0.2.0"],
                    "capabilities": [
                        "experimentalApi": true,
                        "requestAttestation": false,
                        "optOutNotificationMethods": []
                    ]
                ]
            ],
            ["method": "initialized"],
            ["id": 2, "method": "account/rateLimits/read", "params": NSNull()]
        ]

        for message in messages {
            guard let data = try? JSONSerialization.data(withJSONObject: message),
                  let text = String(data: data, encoding: .utf8) else {
                task.cancel(with: .invalid, reason: nil)
                return nil
            }
            task.send(.string(text)) { _ in }
        }

        receive(task: task, attemptsRemaining: 8) { usage in
            result = usage
            semaphore.signal()
        }

        _ = semaphore.wait(timeout: .now() + 5)
        task.cancel(with: .goingAway, reason: nil)
        session.invalidateAndCancel()
        return result
    }

    private func receive(task: URLSessionWebSocketTask, attemptsRemaining: Int, completion: @escaping (AccountUsage?) -> Void) {
        guard attemptsRemaining > 0 else {
            completion(nil)
            return
        }

        task.receive { [weak self] message in
            guard let self else {
                completion(nil)
                return
            }

            switch message {
            case .success(.string(let text)):
                if let usage = self.parseUsageResponse(text) {
                    completion(usage)
                } else {
                    self.receive(task: task, attemptsRemaining: attemptsRemaining - 1, completion: completion)
                }
            case .success:
                self.receive(task: task, attemptsRemaining: attemptsRemaining - 1, completion: completion)
            case .failure:
                completion(nil)
            }
        }
    }

    func parseUsageResponse(_ text: String) -> AccountUsage? {
        guard let data = text.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let id = object["id"] as? Int,
              id == 2,
              let response = object["result"] as? [String: Any] else {
            return nil
        }

        let limit = ((response["rateLimitsByLimitId"] as? [String: Any])?["codex"] as? [String: Any])
            ?? (response["rateLimits"] as? [String: Any])
        guard let limit else {
            return nil
        }

        let windows = [
            parseWindow(limit["primary"] as? [String: Any]),
            parseWindow(limit["secondary"] as? [String: Any])
        ].compactMap { $0 }

        guard !windows.isEmpty else { return nil }

        let sortedWindows = windows.sorted {
            ($0.durationMinutes ?? Double.greatestFiniteMagnitude) < ($1.durationMinutes ?? Double.greatestFiniteMagnitude)
        }
        // A Pro account may expose only a weekly primary window.
        // Classify by actual duration instead of assuming primary means five hours.
        let onlyLongWindow = sortedWindows.count == 1 && (sortedWindows[0].durationMinutes ?? 0) >= 1440
        let shortWindow = onlyLongWindow ? nil : sortedWindows.first
        let totalWindow = onlyLongWindow ? sortedWindows.first : (sortedWindows.count > 1 ? sortedWindows.last : nil)
        let plan = limit["planType"] as? String
        let resetCredits = parseResetCredits(response["rateLimitResetCredits"] as? [String: Any])

        return AccountUsage(
            shortWindow: shortWindow,
            totalWindow: totalWindow,
            resetCredits: resetCredits,
            planType: plan,
            lastSuccessAt: Date()
        )
    }

    private func parseResetCredits(_ object: [String: Any]?) -> ResetCredits? {
        guard let object, let availableCount = object["availableCount"] as? Int, availableCount >= 0 else { return nil }
        let credits = object["credits"] as? [[String: Any]] ?? []
        let expirations = credits.compactMap { credit -> Date? in
            guard let expiresAt = credit["expiresAt"] as? Double else { return nil }
            return Date(timeIntervalSince1970: expiresAt)
        }.sorted()
        return ResetCredits(availableCount: availableCount, expirations: expirations)
    }

    private func parseWindow(_ window: [String: Any]?) -> AccountUsageWindow? {
        guard let window,
              let used = window["usedPercent"] as? Double else {
            return nil
        }

        let duration = window["windowDurationMins"] as? Double
        let resetsAt = (window["resetsAt"] as? Double).map { Date(timeIntervalSince1970: $0) }
        let remaining = max(0, min(100, Int((100.0 - used).rounded())))

        return AccountUsageWindow(
            remainingPercent: remaining,
            usedPercent: Int(used.rounded()),
            windowLabel: windowLabel(minutes: duration),
            resetsAt: resetsAt,
            durationMinutes: duration
        )
    }

    private func loadCache() -> AccountUsage? {
        guard let data = try? Data(contentsOf: cacheURL),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let version = object["version"] as? Int,
              version == 1,
              let lastSuccess = object["lastSuccessAt"] as? Double else {
            return nil
        }

        return AccountUsage(
            shortWindow: decodeCachedWindow(object["shortWindow"] as? [String: Any]),
            totalWindow: decodeCachedWindow(object["totalWindow"] as? [String: Any]),
            resetCredits: decodeCachedResetCredits(object["resetCredits"] as? [String: Any]),
            planType: object["planType"] as? String,
            lastSuccessAt: Date(timeIntervalSince1970: lastSuccess)
        )
    }

    private func saveCache(_ usage: AccountUsage) {
        var object: [String: Any] = [
            "version": 1,
            "lastSuccessAt": usage.lastSuccessAt.timeIntervalSince1970
        ]
        if let shortWindow = encodeCachedWindow(usage.shortWindow) {
            object["shortWindow"] = shortWindow
        }
        if let totalWindow = encodeCachedWindow(usage.totalWindow) {
            object["totalWindow"] = totalWindow
        }
        if let resetCredits = encodeCachedResetCredits(usage.resetCredits) {
            object["resetCredits"] = resetCredits
        }
        if let planType = usage.planType {
            object["planType"] = planType
        }

        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted]) else {
            return
        }

        do {
            try FileManager.default.createDirectory(at: cacheURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let temporary = cacheURL.appendingPathExtension("tmp")
            try data.write(to: temporary, options: .atomic)
            if FileManager.default.fileExists(atPath: cacheURL.path) {
                try FileManager.default.removeItem(at: cacheURL)
            }
            try FileManager.default.moveItem(at: temporary, to: cacheURL)
        } catch {
            try? data.write(to: cacheURL, options: .atomic)
        }
    }

    private func encodeCachedWindow(_ window: AccountUsageWindow?) -> [String: Any]? {
        guard let window else { return nil }
        var object: [String: Any] = [
            "remainingPercent": window.remainingPercent,
            "usedPercent": window.usedPercent,
            "windowLabel": window.windowLabel
        ]
        if let resetsAt = window.resetsAt {
            object["resetsAt"] = resetsAt.timeIntervalSince1970
        }
        if let duration = window.durationMinutes {
            object["durationMinutes"] = duration
        }
        return object
    }

    private func decodeCachedWindow(_ object: [String: Any]?) -> AccountUsageWindow? {
        guard let object,
              let remaining = object["remainingPercent"] as? Int,
              let used = object["usedPercent"] as? Int,
              let label = object["windowLabel"] as? String,
              (0...100).contains(remaining),
              (0...100).contains(used) else {
            return nil
        }

        let resetsAt = (object["resetsAt"] as? Double).map { Date(timeIntervalSince1970: $0) }
        let duration = object["durationMinutes"] as? Double
        return AccountUsageWindow(
            remainingPercent: remaining,
            usedPercent: used,
            windowLabel: label,
            resetsAt: resetsAt,
            durationMinutes: duration
        )
    }

    private func encodeCachedResetCredits(_ credits: ResetCredits?) -> [String: Any]? {
        guard let credits else { return nil }
        return [
            "availableCount": credits.availableCount,
            "expirations": credits.expirations.map { $0.timeIntervalSince1970 }
        ]
    }

    private func decodeCachedResetCredits(_ object: [String: Any]?) -> ResetCredits? {
        guard let object, let availableCount = object["availableCount"] as? Int, availableCount >= 0 else { return nil }
        let expirations = (object["expirations"] as? [Double] ?? [])
            .map { Date(timeIntervalSince1970: $0) }
            .sorted()
        return ResetCredits(availableCount: availableCount, expirations: expirations)
    }

    private func windowLabel(minutes: Double?) -> String {
        guard let minutes else { return "用量窗口" }
        if minutes >= 10080 {
            return "\(Int((minutes / 10080).rounded()))周"
        }
        if minutes >= 1440 {
            return "\(Int((minutes / 1440).rounded()))天"
        }
        if minutes >= 60 {
            return "\(Int((minutes / 60).rounded()))小时"
        }
        return "\(Int(minutes.rounded()))分钟"
    }
}

final class CodexUsageReader {
    private let codexHome: String
    private let contextLimit = 244_800

    init(codexHome: String = NSHomeDirectory() + "/.codex") {
        self.codexHome = codexHome
    }

    func read() -> UsageSnapshot {
        let dbPath = codexHome + "/state_5.sqlite"
        guard FileManager.default.fileExists(atPath: dbPath) else {
            return UsageSnapshot(current: nil, recent: [], totalRecentTokens: 0, checkedAt: Date(), error: "找不到 \(dbPath)")
        }

        let sql = """
        select id, replace(replace(title, char(10), ' '), '|', '/'), tokens_used, coalesce(model,''), coalesce(updated_at_ms, updated_at * 1000)
        from threads
        order by coalesce(updated_at_ms, updated_at * 1000) desc
        limit 8;
        """

        do {
            let output = try run("/usr/bin/sqlite3", args: ["-separator", "\t", dbPath, sql])
            let rows = output
                .split(separator: "\n")
                .compactMap(parseRow)
            let total = rows.reduce(0) { $0 + $1.tokens }
            return UsageSnapshot(current: rows.first, recent: rows, totalRecentTokens: total, checkedAt: Date(), error: nil)
        } catch {
            return UsageSnapshot(current: nil, recent: [], totalRecentTokens: 0, checkedAt: Date(), error: error.localizedDescription)
        }
    }

    func contextRemainingPercent(for thread: ThreadUsage?) -> Int? {
        guard let thread else { return nil }
        let remaining = max(0, contextLimit - thread.tokens)
        return Int((Double(remaining) / Double(contextLimit) * 100).rounded())
    }

    private func parseRow(_ row: Substring) -> ThreadUsage? {
        let parts = row.split(separator: "\t", omittingEmptySubsequences: false)
        guard parts.count >= 5,
              let tokens = Int(parts[2]),
              let updated = Int64(parts[4]) else {
            return nil
        }

        return ThreadUsage(
            id: String(parts[0]),
            title: String(parts[1]).isEmpty ? "未命名任务" : String(parts[1]),
            tokens: tokens,
            model: String(parts[3]).isEmpty ? "unknown" : String(parts[3]),
            updatedAtMs: updated
        )
    }

    private func run(_ launchPath: String, args: [String]) throws -> String {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: launchPath)
        process.arguments = args
        process.standardOutput = pipe
        process.standardError = pipe
        try process.run()
        process.waitUntilExit()

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let output = String(data: data, encoding: .utf8) ?? ""
        guard process.terminationStatus == 0 else {
            throw NSError(
                domain: "CodexUsageReader",
                code: Int(process.terminationStatus),
                userInfo: [NSLocalizedDescriptionKey: output.trimmingCharacters(in: .whitespacesAndNewlines)]
            )
        }
        return output
    }
}

struct DeepSeekBalance: Decodable {
    struct Entry: Decodable {
        let currency: String
        let total_balance: String
        let granted_balance: String
        let topped_up_balance: String
        var display: String {
            let symbol = currency == "CNY" ? "¥" : (currency == "USD" ? "$" : currency + " ")
            return symbol + total_balance
        }
    }
    let is_available: Bool
    let balance_infos: [Entry]

    var orderedEntries: [Entry] {
        balance_infos.sorted {
            func rank(_ currency: String) -> Int { currency == "CNY" ? 0 : (currency == "USD" ? 1 : 2) }
            let left = rank($0.currency), right = rank($1.currency)
            return left == right ? $0.currency < $1.currency : left < right
        }
    }

    // Show every funded currency independently; never convert or add currencies.
    var menuBarAmount: String {
        let ordered = orderedEntries
        let positive = ordered.filter { (Decimal(string: $0.total_balance) ?? 0) > 0 }
        let entries = positive.isEmpty ? ordered : positive
        return entries.isEmpty ? "—" : entries.map(\.display).joined(separator: " / ")
    }
}

enum MenuBarSummary {
    static func title(codex: String, balance: DeepSeekBalance?, error: String? = nil) -> NSAttributedString {
        let text = NSMutableAttributedString(string: codex, attributes: [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .medium)
        ])
        guard error != "未配置 API Key", balance != nil || error != nil else { return text }
        text.append(NSAttributedString(string: " · ", attributes: [
            .font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.secondaryLabelColor
        ]))
        text.append(NSAttributedString(string: "DS " + (balance?.menuBarAmount ?? "异常"), attributes: [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .medium)
        ]))
        return text
    }
}

final class DeepSeekBalanceReader {
    // Reuse CodeCompanion's local configuration without copying keys into the app or widget.
    static func configuredKey(environment: [String: String] = ProcessInfo.processInfo.environment,
                              home: URL = FileManager.default.homeDirectoryForCurrentUser) -> String {
        if let value = environment["DEEPSEEK_API_KEY"]?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty {
            return value
        }
        for path in ["Library/Application Support/CodexQuotaWatch/deepseek-api-key", ".codex/secrets/deepseek-api-key"] {
            if let value = try? String(contentsOf: home.appendingPathComponent(path), encoding: .utf8)
                .trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty { return value }
        }
        return ""
    }

    func read(completion: @escaping (DeepSeekBalance?, String?) -> Void) {
        let key = Self.configuredKey()
        guard !key.isEmpty else { completion(nil, "未配置 API Key"); return }
        var request = URLRequest(url: URL(string: "https://api.deepseek.com/user/balance")!)
        request.timeoutInterval = 12
        request.setValue("Bearer " + key, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let config = URLSessionConfiguration.ephemeral
        config.httpShouldSetCookies = false
        let session = URLSession(configuration: config)
        session.dataTask(with: request) { data, response, error in
            defer { session.finishTasksAndInvalidate() }
            guard error == nil else { completion(nil, "网络连接失败"); return }
            guard let http = response as? HTTPURLResponse else { completion(nil, "响应无效"); return }
            guard http.statusCode == 200 else {
                completion(nil, http.statusCode == 401 ? "API Key 无效" : "查询失败（HTTP \(http.statusCode)）")
                return
            }
            guard let data, let balance = try? JSONDecoder().decode(DeepSeekBalance.self, from: data),
                  !balance.balance_infos.isEmpty else { completion(nil, "余额数据无效"); return }
            completion(balance, nil)
        }.resume()
    }
}

private enum IslandStyle {
    static let base = NSColor(srgbRed: 0.055, green: 0.054, blue: 0.070, alpha: 1)
    static let surface = NSColor(srgbRed: 0.104, green: 0.101, blue: 0.129, alpha: 1)
    static let ink = NSColor(white: 0.97, alpha: 1)
    static let secondary = NSColor(srgbRed: 0.74, green: 0.72, blue: 0.79, alpha: 1)
    static let violet = NSColor(srgbRed: 0.76, green: 0.65, blue: 1, alpha: 1)
    static let mint = NSColor(srgbRed: 0.53, green: 0.88, blue: 0.79, alpha: 1)

    static func label(_ text: String, in rect: NSRect, size: CGFloat, color: NSColor = ink,
                      weight: NSFont.Weight = .regular, alignment: NSTextAlignment = .left,
                      digits: Bool = false) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        paragraph.lineBreakMode = .byTruncatingTail
        let font = digits ? NSFont.monospacedDigitSystemFont(ofSize: size, weight: weight) : NSFont.systemFont(ofSize: size, weight: weight)
        (text as NSString).draw(in: rect, withAttributes: [.font: font, .foregroundColor: color, .paragraphStyle: paragraph])
    }

    static func tile(_ box: NSRect, color: NSColor) {
        let path = NSBezierPath(roundedRect: box, xRadius: 12, yRadius: 12)
        NSColor(srgbRed: 0.095, green: 0.107, blue: 0.125, alpha: 0.98).setFill()
        path.fill()
        color.withAlphaComponent(0.30).setStroke()
        path.lineWidth = 0.8
        path.stroke()
    }

    static func quotaTint(_ remaining: Int?, cached: Bool) -> NSColor {
        if cached { return secondary }
        switch remaining ?? 100 {
        case 0...10: return .systemRed
        case 11...50: return .systemOrange
        default: return violet
        }
    }

    // Both callers draw in flipped views. Noon is the start of a clockwise arc.
    static func ring(in rect: NSRect, remaining: Int?, cached: Bool = false) {
        let track = NSBezierPath(ovalIn: rect)
        track.lineWidth = rect.width > 50 ? 4.5 : 3
        NSColor.white.withAlphaComponent(0.12).setStroke()
        track.stroke()
        let tint = quotaTint(remaining, cached: cached)
        if let remaining, remaining > 0 {
            let arc = NSBezierPath()
            arc.appendArc(withCenter: NSPoint(x: rect.midX, y: rect.midY), radius: rect.width/2,
                          startAngle: -90, endAngle: -90 + 3.6 * CGFloat(min(100, remaining)))
            arc.lineWidth = track.lineWidth
            arc.lineCapStyle = .round
            tint.setStroke()
            arc.stroke()
        }
        let large = rect.width > 50
        if large {
            label("剩余", in: NSRect(x: rect.minX, y: rect.midY - 16, width: rect.width, height: 13),
                  size: 9, color: secondary, alignment: .center)
        }
        let size: CGFloat = large ? 17 : 12
        label(remaining.map { "\($0)%" } ?? "—", in: NSRect(x: rect.minX, y: rect.midY - size * 0.65 + (large ? 6 : 0), width: rect.width, height: size+6),
              size: size, color: remaining == 0 ? tint : ink, weight: .semibold, alignment: .center, digits: true)
    }
}

private struct IslandDetails: Equatable {
    var state = "等待同步"
    var activity = ""
    var period = "Codex 额度"
    var remaining: Int?
    var cached = false
    var reset = "重置时间待同步"
    var forecast = ""
    var balance: String?
}

private final class IslandCard: NSView {
    // Animate only the page artwork. Navigation, settings and their hit targets stay fixed.
    private final class Artwork: NSView {
        override var isFlipped: Bool { true }
        override func draw(_ dirtyRect: NSRect) { (superview as? IslandCard)?.drawPage() }
    }
    private let artwork = Artwork()
    let quota = QuotaPanelController(nibName: nil, bundle: nil)
    var quotaHeightLimit: CGFloat = 505
    let settingsButton = NSButton()
    private let previous = NSButton()
    private let next = NSButton()
    var navigationButtons: [NSButton] { [previous, next] }
    var onSettings: (() -> Void)?
    var onPageChanged: ((IslandPage) -> Void)?
    var selectedPage: IslandPage = .quota {
        didSet {
            guard oldValue != selectedPage else { return }
            quota.view.isHidden = selectedPage != .quota
            needsLayout = true
            updatePageIndicator()
            updateDevices()
            needsDisplay = true
            artwork.needsDisplay = true
            onPageChanged?(selectedPage)
        }
    }
    var overview = IslandHoverOverview() {
        didSet {
            if selectedPage == .wireless { updateDevices() }
            if selectedPage != .quota { artwork.needsDisplay = true }
        }
    }
    var data = IslandDetails() { didSet { needsDisplay = true; artwork.needsDisplay = true } }
    var tint = NSColor.systemGray { didSet { needsDisplay = true } }
    var usesGlass = false { didSet { if oldValue != usesGlass { needsDisplay = true } } }
    override var isFlipped: Bool { true }
    var cardHeight: CGFloat {
        switch selectedPage {
        case .performance: return 408
        case .wireless: return 220
        case .quota: return min(quotaHeightLimit, quota.preferredHeight + 46)
        }
    }
    private var pagePosition: String {
        "\(selectedPage.title)，第 \(selectedPage.rawValue + 1) 页，共 \(IslandPage.allCases.count) 页"
    }

    private var showsActivity: Bool { selectedPage != .quota || quota.section == .tasks }

    var pageAccessibilityLabel: String {
        var values = [pagePosition]
        if showsActivity { values += [data.state, data.activity] }
        switch selectedPage {
        case .quota:
            values.append(quota.section.title)
            guard quota.section == .overview else { break }
            values += [data.period, data.cached ? "缓存" : "", data.remaining.map { "剩余 \($0)%" } ?? "额度待同步",
                       data.reset, data.forecast, data.balance.map { "DeepSeek " + $0 } ?? ""]
            if let credits = quota.creditLabel { values.append(credits) }
        case .performance:
            values += PerformanceChannel.allCases.map { channel in
                channel.rawValue + " " + (metric(channel.rawValue)?.value ?? "等待采样")
            }
            values.append("CPU 活动均频 " + overview.hardware.frequencyLabel)
            values.append("GPU 温度 " + overview.hardware.temperatureLabel)
            values.append("GPU 共享占用 " + capacity(metric("GPU")?.bytes))
            values.append("可用内存 " + capacity(availableRAM))
            let cores = overview.hardware.cores
            values.append("逐核负载 " + cores.enumerated().map { index, fraction in
                "核心 " + String(index + 1) + " " + (fraction.map { String(Int(($0 * 100).rounded())) + "%" } ?? "待采样")
            }.joined(separator: "、"))
            for id in ["磁盘 I/O", "网络"] { values.append(id + " " + (metric(id)?.value ?? "等待采样")) }
            values += overview.ranking.cpu.map { "CPU " + $0.name + String(format: " %.1f%%", $0.cpu) }
            values += overview.ranking.memory.map { "内存 " + $0.name + " " + ByteCountFormatter.string(fromByteCount: $0.residentKB * 1024, countStyle: .memory) }
        case .wireless:
            if let device {
                values += [device.name, device.batteryPercent.map { "\($0)%" } ?? "未上报电量", deviceSource(device)]
                if device.batteries.count > 1 { values.append(device.detail) }
            }
            values.append(overview.wireless.status)
        }
        return values.filter { !$0.isEmpty }.joined(separator: "，")
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        artwork.wantsLayer = true
        addSubview(artwork)
        artwork.addSubview(quota.view)
        configureDevices()
        settingsButton.identifier = NSUserInterfaceItemIdentifier("IslandSettingsButton")
        settingsButton.setAccessibilityIdentifier("IslandSettingsButton")
        settingsButton.image = NSImage(systemSymbolName: "gearshape", accessibilityDescription: nil)
        settingsButton.symbolConfiguration = .init(pointSize: 15, weight: .medium)
        settingsButton.imagePosition = .imageOnly
        settingsButton.isBordered = false
        settingsButton.contentTintColor = IslandStyle.ink
        settingsButton.toolTip = "打开码伴设置"
        settingsButton.setAccessibilityLabel("码伴设置")
        settingsButton.target = self
        settingsButton.action = #selector(openSettings)
        addSubview(settingsButton)
        for (button, symbol, name, id, offset) in [
            (previous, "chevron.left.circle.fill", "上一页", "IslandHoverPrevious", -1),
            (next, "chevron.right.circle.fill", "下一页", "IslandHoverNext", 1)
        ] {
            button.identifier = NSUserInterfaceItemIdentifier(id)
            button.setAccessibilityIdentifier(id)
            button.setAccessibilityLabel(name)
            button.toolTip = name
            button.isBordered = false
            button.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
            button.symbolConfiguration = .init(pointSize: 17, weight: .medium)
            button.imagePosition = .imageOnly
            button.contentTintColor = IslandStyle.secondary
            button.tag = offset
            button.target = self
            button.action = #selector(flip(_:))
            addSubview(button)
        }
        updatePageIndicator()
    }
    required init?(coder: NSCoder) { nil }
    override func layout() {
        super.layout()
        artwork.frame = bounds
        if selectedPage == .quota && bounds.width > 64 {
            quota.resize(width: bounds.width - 60, height: cardHeight - 46)
            quota.view.setFrameOrigin(NSPoint(x: 30, y: 38))
        }
        pin.frame = NSRect(x: deviceLeft + 150, y: 148, width: 35, height: 22)
        let chipWidth = min(max(0, bounds.width - 84), max(142, cycle.attributedTitle.size().width + 45))
        cycle.frame = NSRect(x: (bounds.width - chipWidth) / 2, y: 184, width: chipWidth, height: 24)
        settingsButton.frame = NSRect(x: bounds.maxX - 42, y: 8, width: 30, height: 30)
        previous.frame = NSRect(x: 2, y: 66, width: 28, height: 32)
        next.frame = NSRect(x: bounds.width - 30, y: 66, width: 28, height: 32)
    }
    @objc private func openSettings() { onSettings?() }
    @objc private func flip(_ sender: NSButton) { turnPage(by: sender.tag) }

    func turnPage(by offset: Int) {
        let pages = IslandPage.allCases
        let index = (selectedPage.rawValue + offset % pages.count + pages.count) % pages.count
        guard pages[index] != selectedPage else { return }
        selectedPage = pages[index]
        guard let layer = artwork.layer else { return }
        layer.removeAnimation(forKey: "pageTurn")
        guard !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { return }
        let slide = CABasicAnimation(keyPath: "transform.translation.x")
        slide.fromValue = offset > 0 ? 32 : -32
        slide.toValue = 0
        slide.duration = 0.34
        slide.timingFunction = CAMediaTimingFunction(controlPoints: 1/3, 0, 2/3, 1)
        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 0
        fade.toValue = 1
        fade.beginTime = 0.03
        fade.fillMode = .backwards
        fade.duration = 0.25
        fade.timingFunction = slide.timingFunction
        let turn = CAAnimationGroup()
        turn.animations = [slide, fade]
        turn.duration = slide.duration
        layer.add(turn, forKey: "pageTurn")
    }

    private func updatePageIndicator() {
        for button in navigationButtons { button.setAccessibilityValue(pagePosition) }
    }

    override func draw(_ dirtyRect: NSRect) {
        let w = bounds.width
        if !usesGlass {
            IslandStyle.base.setFill()
            bounds.fill()
        }
        let header = NSRect(x: 18, y: 12, width: 24, height: 22)
        IslandStyle.surface.setFill()
        NSBezierPath(roundedRect: header, xRadius: 6, yRadius: 6).fill()
        IslandStyle.label("›_", in: header.offsetBy(dx: 0, dy: 1), size: 14, color: IslandStyle.violet, weight: .bold, alignment: .center)
        IslandStyle.label(selectedPage.title, in: NSRect(x: 50, y: 14, width: 62, height: 20), size: 13, weight: .semibold)
        for page in IslandPage.allCases {
            let dot = NSRect(x: 115 + 8 * CGFloat(page.rawValue), y: 20, width: 4, height: 4)
            (page == selectedPage ? IslandStyle.violet : IslandStyle.secondary.withAlphaComponent(0.4)).setFill()
            NSBezierPath(ovalIn: dot).fill()
        }
        guard showsActivity else { return }
        let state = data.activity.isEmpty ? data.state : data.state + " · " + data.activity
        IslandStyle.label(state, in: NSRect(x: 146, y: 15, width: max(0, w-197), height: 18), size: 11, color: tint, weight: .medium, alignment: .right)
    }

    private func drawPage() {
        switch selectedPage {
        case .quota: break // Native scrolling content in artwork.
        case .performance: drawPerformance()
        case .wireless: drawWireless()
        }
    }

    private func metric(_ id: String) -> MonitorMetric? {
        overview.metrics.first { $0.id == id }
    }

    private var ram: UInt64 { ProcessInfo.processInfo.physicalMemory }
    private func capacity(_ bytes: UInt64?) -> String {
        guard let bytes else { return "—" }
        let mb = Double(bytes) / 1_048_576
        return mb < 1024 ? String(format: "%.0f MB", mb) : String(format: "%.1f GB", mb / 1024)
    }
    private var availableRAM: UInt64? {
        metric("内存")?.bytes.map { ram - min(ram, $0) }
    }

    private let aqua = NSColor(srgbRed: 0.36, green: 0.89, blue: 0.85, alpha: 1)
    private let lilac = NSColor(srgbRed: 0.71, green: 0.68, blue: 1, alpha: 1)
    private let amber = NSColor(srgbRed: 1, green: 0.81, blue: 0.48, alpha: 1)

    private func caption(_ title: String, x: CGFloat, y: CGFloat, color: NSColor) {
        color.setFill()
        NSBezierPath(ovalIn: NSRect(x: x, y: y + 4, width: 6, height: 6)).fill()
        IslandStyle.label(title, in: NSRect(x: x + 11, y: y, width: 78, height: 16),
                          size: 10.5, color: IslandStyle.secondary, weight: .medium)
    }

    private func drawPerformance() {
        let end = Date().timeIntervalSinceReferenceDate
        let width = (bounds.width - 84) / 3
        for (index, channel) in PerformanceChannel.allCases.enumerated() {
            let color = [aqua, lilac, amber][index]
            let box = NSRect(x: 34 + CGFloat(index) * (width + 8), y: 40, width: width, height: 156)
            let x = box.minX + 10
            let inner = width - 20
            let row = metric(channel.rawValue)
            let segments = overview.history.segments(for: channel, endingAt: end)
            IslandStyle.tile(box, color: color)
            caption(channel.rawValue, x: x, y: 50, color: color)
            if let peak = segments.joined().map(\.fraction).max() {
                IslandStyle.label("峰值 " + String(Int((peak * 100).rounded())) + "%",
                                  in: NSRect(x: x + 38, y: 51, width: inner - 38, height: 15),
                                  size: 9.5, color: IslandStyle.secondary, alignment: .right)
            }
            let number = row?.fraction.map { String(Int(($0 * 100).rounded())) } ?? "—"
            let valueRect = NSRect(x: x, y: 69, width: inner - 26, height: 36)
            IslandStyle.label(number, in: valueRect, size: 27, weight: .bold, digits: true)
            if number != "—" {
                let font = NSFont.monospacedDigitSystemFont(ofSize: 27, weight: .bold)
                let w = (number as NSString).size(withAttributes: [.font: font]).width
                IslandStyle.label("%", in: NSRect(x: x + w + 2, y: 83, width: 16, height: 17),
                                  size: 12, color: IslandStyle.secondary, weight: .semibold)
            }
            let detail: String
            let footer: String
            let reading: String
            switch channel {
            case .cpu:
                detail = overview.hardware.frequencyLabel
                footer = "逻辑核心"
                reading = overview.hardware.cores.isEmpty ? "—" : String(overview.hardware.cores.count)
            case .gpu:
                detail = overview.hardware.temperatureLabel
                footer = "共享占用"
                reading = capacity(row?.bytes)
            case .memory:
                detail = row?.bytes.map { String(format: "%.1f / %.0f GB", Double($0) / 1_073_741_824,
                                                 Double(ram) / 1_073_741_824) } ?? "—"
                footer = "可用"
                reading = capacity(availableRAM)
            }
            IslandStyle.label(detail, in: NSRect(x: x, y: 106, width: inner - 23, height: 16),
                              size: 10.5, color: IslandStyle.secondary)
            drawTrend(segments, in: NSRect(x: x, y: 124, width: inner - 31, height: 18), color: color, end: end)
            drawMeter(NSRect(x: x + inner - 20, y: 69, width: 20, height: 74),
                      fraction: row?.fraction, color: color, vertical: true)
            IslandStyle.label(footer, in: NSRect(x: x, y: 150, width: 48, height: 15),
                              size: 10, color: IslandStyle.secondary)
            IslandStyle.label(reading, in: NSRect(x: x + 43, y: 150, width: inner - 43, height: 15),
                              size: 10, weight: .semibold, alignment: .right, digits: true)
            let bar = NSRect(x: x, y: 168, width: inner, height: 18)
            if channel == .cpu {
                drawCoreLights(in: bar)
            } else {
                let used = row?.bytes.map { Double($0) / Double(max(1, ram)) }
                drawMeter(bar, fraction: used, color: color, vertical: false)
            }
        }
        let half = (bounds.width - 76) / 2
        for (i, name) in ["磁盘 I/O", "网络"].enumerated() {
            let box = NSRect(x: 34 + CGFloat(i) * (half + 8), y: 204, width: half, height: 55)
            let color: NSColor = i == 0 ? .systemPink : .systemBlue
            IslandStyle.tile(box, color: color)
            caption(i == 0 ? "磁盘" : "网络", x: box.minX + 10, y: 211, color: color)
            let context = i == 0 ? "已用 " + (metric("磁盘")?.value ?? "—") : "有线 + Wi-Fi"
            IslandStyle.label(context, in: NSRect(x: box.midX, y: 211, width: half / 2 - 10, height: 15),
                              size: 9.5, color: IslandStyle.secondary, alignment: .right)
            let labels = (metric(name)?.value ?? "—").components(separatedBy: "    ")
            for (index, label) in labels.prefix(2).enumerated() {
                let x = box.minX + 10 + CGFloat(index) * (half / 2 - 6)
                IslandStyle.label(label, in: NSRect(x: x, y: 228, width: half / 2 - 8, height: 15),
                                  size: 10.5, weight: .semibold, digits: true)
            }
            drawTrend(overview.history.transferSegments(for: name, endingAt: end),
                      in: NSRect(x: box.minX + 10, y: 244, width: half - 20, height: 10),
                      color: color, end: end)
        }
        drawRankings(in: NSRect(x: 34, y: 267, width: bounds.width - 68, height: 130))
    }

    private func drawRankings(in box: NSRect) {
        IslandStyle.tile(box, color: IslandStyle.secondary)
        NSColor.white.withAlphaComponent(0.12).setFill()
        NSRect(x: box.midX, y: box.minY + 11, width: 0.7, height: box.height - 22).fill()
        for (i, entries) in [overview.ranking.cpu, overview.ranking.memory].enumerated() {
            let x = (i == 0 ? box.minX : box.midX) + 10
            let width = box.width / 2 - 20
            let color = i == 0 ? aqua : amber
            caption(i == 0 ? "CPU 最高" : "内存最多", x: x, y: box.minY + 9, color: color)
            guard let first = entries.first else {
                IslandStyle.label("等待采样", in: NSRect(x: x, y: box.minY + 29, width: width, height: 15),
                                  size: 10, color: IslandStyle.secondary)
                continue
            }
            for (rank, entry) in entries.enumerated() {
                let y = box.minY + 28 + CGFloat(rank * 24)
                let ratio = i == 0 ? entry.cpu / max(0.1, first.cpu) : Double(entry.residentKB) / Double(max(1, first.residentKB))
                let barWidth = width * min(1, max(0, ratio))
                if barWidth > 1 {
                    color.withAlphaComponent(0.15).setFill()
                    NSBezierPath(roundedRect: NSRect(x: x, y: y, width: barWidth, height: 20), xRadius: 6, yRadius: 6).fill()
                    color.withAlphaComponent(0.6).setFill()
                    NSRect(x: x + barWidth - 1, y: y + 4, width: 1, height: 12).fill()
                }
                let iconRect = NSRect(x: x + 3, y: y + 2, width: 16, height: 16)
                if let icon = entry.icon {
                    icon.draw(in: iconRect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
                } else {
                    color.withAlphaComponent(0.24).setFill()
                    NSBezierPath(roundedRect: iconRect, xRadius: 4, yRadius: 4).fill()
                    IslandStyle.label(String(entry.name.prefix(1)).uppercased(), in: iconRect.offsetBy(dx: 0, dy: 2),
                                      size: 9, weight: .bold, alignment: .center)
                }
                let value = i == 0 ? String(format: "%.1f%%", entry.cpu) : capacity(UInt64(max(0, entry.residentKB)) * 1024)
                IslandStyle.label(entry.name, in: NSRect(x: x + 24, y: y + 3, width: width - 83, height: 15), size: 10.5)
                IslandStyle.label(value, in: NSRect(x: x + width - 58, y: y + 3, width: 54, height: 15),
                                  size: 10, weight: .semibold, alignment: .right, digits: true)
            }
        }
    }

    private func drawMeter(_ box: NSRect, fraction: Double?, color: NSColor, vertical: Bool) {
        let outline = NSBezierPath(roundedRect: box, xRadius: 4, yRadius: 4)
        color.withAlphaComponent(0.32).setStroke()
        outline.stroke()
        NSGraphicsContext.saveGraphicsState()
        outline.addClip()
        let dots = NSBezierPath()
        for x in stride(from: box.minX + 2, to: box.maxX - 1, by: 3.5) {
            for y in stride(from: box.minY + 2, to: box.maxY - 1, by: 3.5) {
                dots.appendRect(NSRect(x: x, y: y, width: 1.2, height: 1.2))
            }
        }
        color.withAlphaComponent(0.18).setFill()
        dots.fill()
        if let fraction {
            let amount = min(1, max(0, fraction))
            var filled = box
            if vertical {
                filled.size.height = max(1, box.height * amount)
                filled.origin.y = box.maxY - filled.height
            } else {
                filled.size.width = max(1, box.width * amount)
            }
            color.withAlphaComponent(0.28).setFill()
            filled.fill()
            let edge = vertical ? NSRect(x: filled.minX, y: filled.minY, width: filled.width, height: 1.4)
                                : NSRect(x: filled.maxX - 1.4, y: filled.minY, width: 1.4, height: filled.height)
            NSGraphicsContext.saveGraphicsState()
            NSBezierPath(rect: filled).addClip()
            color.withAlphaComponent(0.65).setFill()
            dots.fill()
            NSGraphicsContext.restoreGraphicsState()
            NSGraphicsContext.current?.cgContext.setShadow(offset: .zero, blur: 7, color: color.cgColor)
            (color.blended(withFraction: 0.52, of: .white) ?? color).setFill()
            edge.fill()
        }
        NSGraphicsContext.restoreGraphicsState()
    }

    private func drawCoreLights(in area: NSRect) {
        let cores = overview.hardware.cores
        guard !cores.isEmpty else { return }
        let columns = min(cores.count, max(1, Int(area.width / 4)))
        let rows = (cores.count + columns - 1) / columns
        let pitch = area.width / CGFloat(columns)
        let rowHeight = area.height / CGFloat(rows)
        for (index, load) in cores.enumerated() {
            let x = area.minX + (CGFloat(index % columns) + 0.5) * pitch
            let width = min(7, pitch - 1.5)
            let cell = NSRect(x: x - width / 2, y: area.minY + CGFloat(index / columns) * rowHeight,
                              width: width, height: max(1, rowHeight - 1))
            aqua.withAlphaComponent(0.32).setStroke()
            let outline = NSBezierPath(roundedRect: cell, xRadius: 1.5, yRadius: 1.5)
            outline.lineWidth = 0.7
            outline.stroke()
            if let load {
                let fill = max(1, cell.height * load)
                aqua.withAlphaComponent(0.55).setFill()
                NSRect(x: cell.minX, y: cell.maxY - fill, width: width, height: fill).fill()
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current?.cgContext.setShadow(offset: .zero, blur: 3, color: aqua.cgColor)
                IslandStyle.ink.setFill()
                NSRect(x: cell.minX, y: cell.maxY - fill, width: width, height: min(1.4, fill)).fill()
                NSGraphicsContext.restoreGraphicsState()
            }
        }
    }

    private func drawTrend(_ segments: [[PerformanceHistory.Point]], in rect: NSRect, color: NSColor, end: TimeInterval) {
        let duration = PerformanceHistory.duration
        let start = end - duration
        color.setStroke()
        color.setFill()
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current?.cgContext.setShadow(offset: .zero, blur: 3, color: color.withAlphaComponent(0.62).cgColor)
        for segment in segments {
            let path = NSBezierPath()
            path.lineWidth = 1.5
            for (index, reading) in segment.enumerated() {
                let p = NSPoint(x: rect.minX + rect.width * (reading.time - start) / duration,
                                y: rect.maxY - rect.height * reading.fraction)
                if index == 0 { path.move(to: p) } else { path.line(to: p) }
                if segment.count == 1 { NSBezierPath(ovalIn: NSRect(x: p.x-1, y: p.y-1, width: 2, height: 2)).fill() }
            }
            path.stroke()
        }
    }

    private var devices: [WirelessAccessory] {
        var rows = overview.wireless.devices
        if let level = overview.macBattery {
            rows.append(WirelessAccessory(id: "internal-battery", name: "Mac 电池", detail: "内建电池",
                                          receiver: false, batteryPercent: level))
        }
        return rows
    }

    private var selectedDeviceID: String?
    private var device: WirelessAccessory? {
        let rows = devices
        return rows.first { $0.id == selectedDeviceID } ?? rows.first { $0.batteryPercent != nil } ?? rows.first
    }
    private var followingDevice: WirelessAccessory? {
        let rows = devices
        guard rows.count > 1, let current = device, let i = rows.firstIndex(where: { $0.id == current.id }) else { return nil }
        return rows[(i + 1) % rows.count]
    }

    private var deviceLeft: CGFloat { max(42, (bounds.width - 384) / 2) }
    private let pin = NSSwitch()
    private let cycle = NSButton()
    var pinState: ((WirelessAccessory) -> (on: Bool, enabled: Bool))?
    var onPin: ((WirelessAccessory, Bool) -> Void)?
    var deviceControls: [NSView] { [pin, cycle].filter { !$0.isHidden } }

    private func configureDevices() {
        pin.controlSize = .small
        pin.target = self
        pin.action = #selector(togglePin)
        pin.setAccessibilityIdentifier("IslandDevicePin")
        cycle.isBordered = false
        cycle.wantsLayer = true
        cycle.layer?.cornerRadius = 12
        cycle.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.10).cgColor
        cycle.imagePosition = .imageLeading
        cycle.symbolConfiguration = .init(pointSize: 12, weight: .medium)
        cycle.contentTintColor = IslandStyle.ink
        cycle.target = self
        cycle.action = #selector(nextDevice)
        cycle.setAccessibilityIdentifier("IslandDeviceNext")
        for control in [pin, cycle] as [NSView] {
            control.isHidden = true
            addSubview(control)
        }
    }

    func updateDevices() {
        let shown = selectedPage == .wireless && !settingsButton.isHidden
        let selected = shown ? device : nil
        pin.isHidden = selected == nil || selected?.receiver == true
        if let selected, !pin.isHidden {
            let state = pinState?(selected) ?? (on: false, enabled: false)
            pin.isEnabled = state.enabled
            pin.state = state.on ? .on : .off
            pin.toolTip = state.enabled ? "常驻显示 \(selected.name)" : "最多固定两台无线设备"
            pin.setAccessibilityLabel("常驻显示 " + selected.name)
        }
        let following = shown ? followingDevice : nil
        cycle.isHidden = following == nil
        if let following {
            let pct = following.batteryPercent.map { "  \($0)%" } ?? ""
            let title = following.name + pct
            cycle.image = NSImage(systemSymbolName: following.symbol, accessibilityDescription: nil)
            cycle.attributedTitle = NSAttributedString(string: "  " + title + "   ›", attributes: [
                .font: NSFont.systemFont(ofSize: 11, weight: .medium), .foregroundColor: IslandStyle.ink
            ])
            cycle.cell?.lineBreakMode = .byTruncatingMiddle
            cycle.toolTip = "切换到 " + following.name
            cycle.setAccessibilityLabel("切换到 " + title)
            needsLayout = true
        }
        (superview as? NotchContent)?.refreshCardControls()
    }

    @objc private func nextDevice() {
        selectedDeviceID = followingDevice?.id
        updateDevices()
        artwork.needsDisplay = true
        if let host = superview { NSAccessibility.post(element: host, notification: .valueChanged) }
    }

    @objc private func togglePin() {
        if let device { onPin?(device, pin.state == .on) }
        updateDevices()
    }

    private func deviceSource(_ row: WirelessAccessory) -> String {
        let local = row.id == "internal-battery"
        let source = local ? "内建电池" : row.receiver ? "USB 接收器" : "蓝牙"
        let date = local ? overview.batteryUpdatedAt : overview.wirelessUpdatedAt
        return source + (date.map { "  ·  " + $0.formatted(date: .omitted, time: .shortened) + " 读取" } ?? "")
    }

    private func drawWireless() {
        guard let row = device else {
            IslandStyle.label(overview.wireless.status, in: NSRect(x: 40, y: 106, width: bounds.width - 80, height: 25),
                              size: 14, color: IslandStyle.secondary, alignment: .center)
            return
        }
        let level = row.batteryPercent
        let color: NSColor
        switch level {
        case nil: color = IslandStyle.secondary
        case .some(0...10): color = .systemRed
        case .some(11...20): color = .systemOrange
        default: color = NSColor(srgbRed: 0.24, green: 0.87, blue: 0.53, alpha: 1)
        }
        let ring = NSRect(x: deviceLeft + 12, y: 55, width: 108, height: 108)
        let path = NSBezierPath(ovalIn: ring)
        color.withAlphaComponent(0.065).setFill()
        path.fill()
        path.lineWidth = 7
        NSColor.white.withAlphaComponent(0.16).setStroke()
        path.stroke()
        if let level, level > 0 {
            let arc = NSBezierPath()
            arc.appendArc(withCenter: NSPoint(x: ring.midX, y: ring.midY), radius: ring.width / 2,
                          startAngle: -90, endAngle: -90 + 3.6 * CGFloat(level))
            arc.lineWidth = 7
            arc.lineCapStyle = .round
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current?.cgContext.setShadow(offset: .zero, blur: 7, color: color.withAlphaComponent(0.45).cgColor)
            color.setStroke()
            arc.stroke()
            NSGraphicsContext.restoreGraphicsState()
        }
        let config = NSImage.SymbolConfiguration(pointSize: 32, weight: .medium)
            .applying(.init(paletteColors: [IslandStyle.ink]))
        if let icon = NSImage(systemSymbolName: row.symbol, accessibilityDescription: nil)?.withSymbolConfiguration(config) {
            icon.draw(in: NSRect(x: ring.midX - icon.size.width / 2, y: ring.midY - icon.size.height / 2,
                                 width: icon.size.width, height: icon.size.height),
                      from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
        }
        let x = deviceLeft + 152
        let width = bounds.width - x - 38
        IslandStyle.label(row.name, in: NSRect(x: x, y: 48, width: width, height: 24), size: 15, weight: .semibold)
        let value = level.map { "\($0)%" } ?? "未上报电量"
        IslandStyle.label(value, in: NSRect(x: x, y: level == nil ? 79 : 70, width: width, height: 44),
                          size: level == nil ? 18 : 33, color: color, weight: .bold, digits: level != nil)
        IslandStyle.label(deviceSource(row), in: NSRect(x: x, y: 114, width: width, height: 17),
                          size: 11, color: IslandStyle.secondary)
        if row.batteries.contains(where: { $0.label != "设备" }) {
            IslandStyle.label(row.detail, in: NSRect(x: x, y: 131, width: width, height: 15), size: 10)
        }
        if !row.receiver {
            let label = row.id == "internal-battery" ? "常驻显示" : "固定到横条"
            IslandStyle.label(label, in: NSRect(x: x + 38, y: 152, width: width - 38, height: 18),
                              size: 11, color: IslandStyle.secondary, weight: .medium)
        }
        if followingDevice == nil, !overview.wireless.status.isEmpty {
            IslandStyle.label(overview.wireless.status, in: NSRect(x: 34, y: 189, width: bounds.width - 68, height: 17),
                              size: 11, color: IslandStyle.secondary, alignment: .center)
        }
    }
}

private final class IslandApprovalRow: NSButton {
    var project = ""
    override var focusRingMaskBounds: NSRect { bounds.insetBy(dx: 2, dy: 2) }
    override func drawFocusRingMask() { NSBezierPath(roundedRect: focusRingMaskBounds, xRadius: 9, yRadius: 9).fill() }
    override var isFlipped: Bool { true }
    private var hovered = false
    private var area: NSTrackingArea?
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let area { removeTrackingArea(area) }
        let next = NSTrackingArea(rect: .zero, options: [.activeAlways, .inVisibleRect, .mouseEnteredAndExited], owner: self)
        addTrackingArea(next)
        area = next
    }
    override func mouseEntered(with event: NSEvent) { hovered = true; needsDisplay = true }
    override func mouseExited(with event: NSEvent) { hovered = false; needsDisplay = true }
    override func draw(_ dirtyRect: NSRect) {
        let box = bounds.insetBy(dx: 2, dy: 2)
        (hovered || isHighlighted ? IslandStyle.violet.withAlphaComponent(0.18) : IslandStyle.surface).setFill()
        NSBezierPath(roundedRect: box, xRadius: 9, yRadius: 9).fill()
        let mark = NSRect(x: 13, y: bounds.midY - 12, width: 24, height: 24)
        NSColor.systemOrange.withAlphaComponent(0.16).setFill()
        NSBezierPath(roundedRect: mark, xRadius: 7, yRadius: 7).fill()
        let icon = NSImage(systemSymbolName: "hand.raised.fill", accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(paletteColors: [.systemOrange]))
        icon?.draw(in: mark.insetBy(dx: 4, dy: 4), from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
        let hasProject = !project.isEmpty && !title.contains(project)
        IslandStyle.label(title, in: NSRect(x: 47, y: hasProject ? 7 : bounds.midY - 9, width: bounds.width - 76, height: 20), size: 13, weight: .medium)
        if hasProject {
            IslandStyle.label(project, in: NSRect(x: 47, y: 26, width: bounds.width - 76, height: 16), size: 10, color: IslandStyle.secondary)
        }
        IslandStyle.label("›", in: NSRect(x: bounds.width - 24, y: bounds.midY - 12, width: 16, height: 24), size: 17, color: IslandStyle.secondary)
    }
}

enum QuotaSection: Int, CaseIterable {
    case overview, daily, account, tasks

    var title: String {
        switch self {
        case .overview: return "总览"
        case .daily: return "每日明细"
        case .account: return "账户详情"
        case .tasks: return "任务"
        }
    }
}

final class QuotaDashboardView: NSView {
    var section: QuotaSection = .overview {
        didSet { needsDisplay = true }
    }
    let snapshot: AppSnapshot
    let balance: DeepSeekBalance?
    let balanceError: String?
    let balanceDate: Date?
    let widgetError: String?
    var needsYou: NeedsYouSnapshot?
    var needsYouError: String?
    private let ink = NSColor(calibratedWhite: 0.94, alpha: 1)
    private let muted = IslandStyle.secondary
    private let purple = IslandStyle.violet
    private let teal = NSColor(calibratedRed: 0.35, green: 0.83, blue: 0.79, alpha: 1)
    override var isFlipped: Bool { true }
    init(snapshot: AppSnapshot, balance: DeepSeekBalance?, error: String?, date: Date?,
         widgetError: String? = nil, needsYou: NeedsYouSnapshot? = nil, needsYouError: String? = nil) {
        self.snapshot = snapshot; self.balance = balance; balanceError = error; balanceDate = date
        self.widgetError = widgetError; self.needsYou = needsYou; self.needsYouError = needsYouError
        super.init(frame: NSRect(x: 0, y: 0, width: 368, height: 0))
        setFrameSize(NSSize(width: 368, height: contentHeight))
        setAccessibilityElement(true)
        setAccessibilityRole(.staticText)
    }

    override func accessibilityLabel() -> String? {
        var labels = [section.title]
        switch section {
        case .overview:
            if let account = snapshot.accountUsage {
                labels.append("Codex " + account.planLabel)
                for window in account.windows {
                    labels.append("\(window.windowLabel)剩余 \(window.remainingPercent)%，重置 " + stamp(window.resetsAt))
                    labels.append(window.forecast(observed: account.lastSuccessAt, now: Date(), cached: snapshot.accountError != nil))
                }
            }
            if let creditLabel { labels.append(creditLabel) }
            if let error = snapshot.accountError { labels.append(error) }
            if showsDeepSeek {
                labels.append("DeepSeek " + (balance?.orderedEntries.map(\.display).joined(separator: "，") ?? balanceError ?? "等待余额"))
            }
        case .daily:
            let daily = snapshot.dailyTokens
            for day in daily.days {
                labels.append(String(stamp(day.date).prefix(5)))
                labels.append("Codex " + dailyValue(day.codex, status: daily.codexStatus))
                if showsDeepSeek { labels.append("DeepSeek " + dailyValue(day.deepSeek, status: daily.deepSeekStatus)) }
            }
        case .account:
            labels += accountRows.map { $0.0 + "，" + $0.1 }
        case .tasks:
            labels.append(needsYou?.detailText ?? needsYouError ?? "任务状态未连接")
            if let needsYou { labels += needsYou.items.prefix(3).map { $0.title + "，" + $0.summary } }
            labels += taskRows.map { $0.0 + "，" + $0.1 }
        }
        return labels.joined(separator: "。")
    }
    required init?(coder: NSCoder) { fatalError() }
    // Distribute the original column grid across the island without stretching glyphs.
    private var columnScale: CGFloat { (bounds.width - 58) / 310 }
    private func column(_ x: CGFloat) -> CGFloat { 28 + (x - 28) * columnScale }

    private func text(_ value: String, x: CGFloat, y: CGFloat, width: CGFloat = 310, size: CGFloat = 12,
                      color: NSColor? = nil, weight: NSFont.Weight = .regular, mono: Bool = false, alignment: NSTextAlignment = .left) {
        let paragraph = NSMutableParagraphStyle(); paragraph.lineBreakMode = .byTruncatingTail; paragraph.alignment = alignment
        (value as NSString).draw(in: NSRect(x: column(x), y: y, width: width * columnScale, height: size + 7), withAttributes: [
            .font: mono ? NSFont.monospacedDigitSystemFont(ofSize: size, weight: weight) : NSFont.systemFont(ofSize: size, weight: weight),
            .foregroundColor: color ?? ink, .paragraphStyle: paragraph
        ])
    }
    private func card(y: CGFloat, height: CGFloat, tint: NSColor = IslandStyle.secondary) {
        IslandStyle.tile(NSRect(x: 4, y: y, width: bounds.width - 8, height: height), color: tint)
    }
    private func stamp(_ date: Date?) -> String {
        QuotaTimestamp.label(date)
    }
    var showsDeepSeek: Bool { balanceError != "未配置 API Key" && (balance != nil || balanceError != nil) }
    private var needsYouCardHeight: CGFloat { 34 + CGFloat(min(3, needsYou?.items.count ?? 0)) * 19 }
    private var balanceHeight: CGFloat { 131 + CGFloat(max(0, (snapshot.accountUsage?.windows.count ?? 0) - 1)) * 75 }
    private var accountRows: [(String, String)] {
        var account: [(String, String)] = []
        if let usage = snapshot.accountUsage {
            account.append(("Codex · " + usage.planLabel, "成功更新 " + stamp(usage.lastSuccessAt)))
            for window in usage.windows {
                account.append((window.windowLabel + " · 已用 \(window.usedPercent)% / 剩余 \(window.remainingPercent)%", "重置 " + stamp(window.resetsAt)))
            }
            if let credits = usage.resetCredits {
                account.append(("重置卡", credits.summary(cached: snapshot.accountError != nil).count))
                for (index, expiry) in credits.expirations.sorted().enumerated() { account.append(("卡 \(index + 1) · 到期", stamp(expiry))) }
            }
        }
        if let error = snapshot.accountError { account.append(("Codex 状态", error)) }
        account.append(("自动刷新", refreshIntervals))
        account.append(("下次额度刷新", stamp(snapshot.nextRefreshAt)))
        if let widgetError { account.append(("小组件同步状态", widgetError)) }
        if showsDeepSeek {
            if let balance {
                account.append(("DeepSeek", balance.is_available ? "账户可用 · 更新 " + stamp(balanceDate) : "余额不足"))
                for entry in balance.orderedEntries {
                    account.append((entry.currency + " · 总余额 " + entry.total_balance, "充值 " + entry.topped_up_balance + " · 赠送 " + entry.granted_balance))
                }
            } else { account.append(("DeepSeek 状态", balanceError ?? "正在查询")) }
        }
        return account
    }
    private var taskRows: [(String, String)] {
        var tasks: [(String, String)] = []
        let usage = snapshot.threadUsage
        tasks.append(("最近 \(usage.recent.count) 个任务 · 累计 token", "\(usage.totalRecentTokens) · 属于任务累计值，不是今日消耗"))
        if let error = usage.error { tasks.append(("读取失败", error)) }
        else if let current = usage.current {
            let context = CodexUsageReader().contextRemainingPercent(for: current)
            tasks.append(("最近更新任务", current.title))
            tasks.append(("上下文剩余（本地估算）", context.map { "\($0)% · 模型 " + current.model } ?? "未知"))
        }
        for thread in usage.recent {
            tasks.append((thread.title, "\(thread.tokens) tokens · \(thread.model)\n更新 " + stamp(Date(timeIntervalSince1970: Double(thread.updatedAtMs) / 1000))))
        }
        if usage.recent.isEmpty && usage.error == nil { tasks.append(("暂无任务", "没有找到本地 Codex 任务记录")) }
        return tasks
    }
    private func wrappedHeight(_ value: String, size: CGFloat) -> CGFloat {
        let paragraph = NSMutableParagraphStyle(); paragraph.lineBreakMode = .byWordWrapping
        let bounds = (value as NSString).boundingRect(with: NSSize(width: self.bounds.width - 58, height: CGFloat.greatestFiniteMagnitude), options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: NSFont.systemFont(ofSize: size), .paragraphStyle: paragraph])
        return max(size + 5, ceil(bounds.height) + 3)
    }
    private func sectionHeight(_ rows: [(String, String)]) -> CGFloat {
        43 + rows.reduce(CGFloat(0)) { $0 + wrappedHeight($1.0, size: 11) + wrappedHeight($1.1, size: 10) + 14 }
    }
    private let dailyTableHeight: CGFloat = 228
    private let chartPitch: CGFloat = 145
    private let creditRowHeight: CGFloat = 36
    var creditLabel: String? {
        guard let credits = snapshot.accountUsage?.resetCredits else { return nil }
        let summary = credits.summary(cached: snapshot.accountError != nil)
        return "Codex 重置卡 " + summary.count + " " + summary.expiry
    }
    var contentHeight: CGFloat {
        switch section {
        case .overview: return balanceHeight + 4 + (snapshot.accountUsage?.resetCredits == nil ? 0 : 8 + creditRowHeight)
        case .daily: return dailyTableHeight + 10 + chartPitch * (showsDeepSeek ? 2 : 1) + 18
        case .account: return accountHeight
        case .tasks: return needsYouCardHeight + 12 + sectionHeight(taskRows)
        }
    }
    private func wrapped(_ value: String, y: CGFloat, size: CGFloat, color: NSColor) -> CGFloat {
        let height = wrappedHeight(value, size: size)
        let paragraph = NSMutableParagraphStyle(); paragraph.lineBreakMode = .byWordWrapping
        (value as NSString).draw(in: NSRect(x: 28, y: y, width: bounds.width - 58, height: height), withAttributes: [.font: NSFont.systemFont(ofSize: size), .foregroundColor: color, .paragraphStyle: paragraph])
        return height
    }
    private func dailyValue(_ value: Int, status: String?) -> String {
        status == nil || value > 0 ? String(value) : "—"
    }
    private func drawDailyTable(y: CGFloat) {
        card(y: y, height: dailyTableHeight)
        text("每日 token · 精确数值", x: 28, y: y + 12, size: 13, weight: .semibold)
        text("日期", x: 28, y: y + 40, width: 58, size: 10, color: muted)
        text("Codex", x: 98, y: y + 40, width: showsDeepSeek ? 111 : 240, size: 11, color: purple, alignment: .right)
        if showsDeepSeek { text("DeepSeek", x: 220, y: y + 40, width: 118, size: 11, color: teal, alignment: .right) }
        for (index, day) in snapshot.dailyTokens.days.enumerated() {
            let row = y + 61 + CGFloat(index) * 20
            text(index == 6 ? "今天" : String(QuotaTimestamp.label(day.date).prefix(5)), x: 28, y: row, width: 58, size: 10, color: muted)
            text(dailyValue(day.codex, status: snapshot.dailyTokens.codexStatus), x: 89, y: row, width: showsDeepSeek ? 120 : 249, size: 10, mono: true, alignment: .right)
            if showsDeepSeek { text(dailyValue(day.deepSeek, status: snapshot.dailyTokens.deepSeekStatus), x: 215, y: row, width: 123, size: 10, mono: true, alignment: .right) }
        }
        text("本机记录 · 含缓存输入 · 非账户全量账单", x: 28, y: y + 205, size: 9, color: muted)
    }
    private func drawRows(_ rows: [(String, String)], title: String, y: CGFloat) {
        let height = sectionHeight(rows)
        card(y: y, height: height)
        text(title, x: 28, y: y + 12, size: 13, weight: .semibold)
        var row = y + 39
        for (label, value) in rows {
            NSColor.white.withAlphaComponent(0.08).setFill()
            NSRect(x: 28, y: row - 6, width: bounds.width - 56, height: 0.6).fill()
            row += wrapped(label, y: row, size: 11, color: ink)
            row += wrapped(value, y: row, size: 10, color: muted) + 14
        }
    }
    private func tokenChart(y: CGFloat, title: String, values: [Int], status: String?, scope: String, tint: NSColor) {
        card(y: y, height: 137, tint: tint)
        text(title, x: 28, y: y + 10, width: 138, size: 13, color: tint, weight: .semibold)
        let total = values.reduce(0, +)
        let totalLabel = status == nil || total > 0 ? DailyTokenUsage.number(total) : "—"
        text("合计 " + totalLabel, x: 180, y: y + 12, width: 158, size: 10, mono: true, alignment: .right)
        let peak = values.max() ?? 0
        text(status ?? scope, x: 28, y: y + 30, width: 193, size: 9, color: muted)
        text(peak > 0 ? "0–" + DailyTokenUsage.number(peak) + " · 独立刻度" : (status == nil ? "无已记录用量" : "暂无刻度"), x: 215, y: y + 30, width: 124, size: 8, color: muted, alignment: .right)
        let base = y + 110, chartHeight: CGFloat = 51
        for fraction in [CGFloat(0), 0.5, 1] {
            NSColor.white.withAlphaComponent(0.07).setFill()
            NSRect(x: 28, y: base - chartHeight * fraction, width: bounds.width - 58, height: 0.5).fill()
        }
        let dates = DateFormatter(); dates.locale = Locale(identifier: "en_US_POSIX")
        dates.calendar = DailyTokenUsage.calendar(); dates.timeZone = .current; dates.dateFormat = "MM/dd"
        let days = snapshot.dailyTokens.days
        let step: CGFloat = 310 / CGFloat(max(1, days.count))
        for (index, day) in days.enumerated() {
            let value = values[index], x = 28 + CGFloat(index) * step
            let today = index == days.count - 1
            let height = peak > 0 ? chartHeight * CGFloat(value) / CGFloat(peak) : 0
            if today {
                tint.withAlphaComponent(0.08).setFill()
                NSBezierPath(roundedRect: NSRect(x: column(x) + 1, y: y + 48, width: step * columnScale - 2, height: 82), xRadius: 5, yRadius: 5).fill()
            }
            if value > 0 {
                let barWidth = min(28, step * columnScale * 0.42)
                let bar = NSRect(x: column(x + step / 2) - barWidth / 2, y: base - height, width: barWidth, height: height)
                let radius = min(4, height / 2)
                let path = NSBezierPath(roundedRect: bar, xRadius: radius, yRadius: radius)
                NSGradient(starting: tint.withAlphaComponent(today ? 1 : 0.80),
                           ending: tint.withAlphaComponent(today ? 0.55 : 0.22))?.draw(in: path, angle: 90)
            }
            let label = status == nil || value > 0 ? DailyTokenUsage.number(value) : "—"
            text(label, x: x, y: base - height - 15, width: step, size: 9, color: today ? ink : muted, mono: true, alignment: .center)
            text(today ? "今天" : dates.string(from: day.date), x: x, y: base + 5, width: step, size: 9, color: today ? tint : muted, alignment: .center)
        }
    }
    private func drawNeedsYouCard(y: CGFloat) {
        let tint = needsYou?.color ?? NSColor.systemGray
        card(y: y, height: needsYouCardHeight, tint: tint)
        tint.setFill()
        NSBezierPath(ovalIn: NSRect(x: 18, y: y + 15, width: 7, height: 7)).fill()
        IslandStyle.label(needsYou == nil ? "状态未连接" : "任务动态", in: NSRect(x: 32, y: y + 10, width: 100, height: 17),
                          size: 11, color: tint, weight: .semibold)
        IslandStyle.label(needsYou?.detailText ?? needsYouError ?? "启动 Mac 任务服务后显示",
                          in: NSRect(x: 130, y: y + 12, width: bounds.width - 148, height: 16),
                          size: 10, color: muted, alignment: .right)
        guard let needsYou else { return }
        for (index, item) in needsYou.items.prefix(3).enumerated() {
            let row = y + 29 + CGFloat(index) * 19
            let itemTint: NSColor = {
                switch item.status {
                case "needs_approval", "needs_input": return .systemRed
                case "stalled", "interrupted": return .systemOrange
                case "running": return .systemCyan
                default: return .secondaryLabelColor
                }
            }()
            itemTint.setFill()
            NSBezierPath(ovalIn: NSRect(x: 19, y: row + 5, width: 5, height: 5)).fill()
            let split = bounds.width * 0.52
            IslandStyle.label(item.title, in: NSRect(x: 32, y: row, width: split - 40, height: 17),
                              size: 11, weight: .medium)
            let project = item.project.isEmpty ? item.summary : item.project + " · " + item.summary
            IslandStyle.label(project, in: NSRect(x: split, y: row + 1, width: bounds.width - split - 18, height: 16),
                              size: 10, color: muted, alignment: .right)
        }
    }
    private func drawBalances() {
        let width = bounds.width - 8
        let codexWidth = showsDeepSeek ? floor((width - 8) * 0.61) : width
        let box = NSRect(x: 4, y: 2, width: codexWidth, height: balanceHeight)
        IslandStyle.tile(box, color: purple)
        let account = snapshot.accountUsage
        let plan = account?.planType == "prolite" ? "Pro" : account?.planLabel
        IslandStyle.label("Codex", in: NSRect(x: 17, y: 12, width: 65, height: 19), size: 14, weight: .bold)
        IslandStyle.label(plan ?? "", in: NSRect(x: 84, y: 14, width: box.maxX - 97, height: 17),
                          size: 11, color: purple, weight: .medium, alignment: .right)
        let cached = snapshot.accountError != nil
        if let account, !account.windows.isEmpty {
            for (index, window) in account.windows.enumerated() {
                let y = 39 + CGFloat(index) * 75
                let diameter: CGFloat = codexWidth < 228 ? 54 : 62
                let ring = NSRect(x: 20, y: y + (62 - diameter) / 2, width: diameter, height: diameter)
                IslandStyle.ring(in: ring, remaining: window.remainingPercent, cached: cached)
                let x = ring.maxX + 14, room = box.maxX - x - 9
                let label = window.windowLabel == "1周" ? "周额度" : window.windowLabel + "额度"
                IslandStyle.label(label, in: NSRect(x: x, y: y + 3, width: room, height: 19), size: 14, weight: .semibold)
                IslandStyle.label("重置 " + stamp(window.resetsAt), in: NSRect(x: x, y: y + 24, width: room, height: 15),
                                  size: 10.5, color: muted)
                let forecast = window.forecast(observed: account.lastSuccessAt, now: Date(), cached: cached)
                IslandStyle.label(forecast, in: NSRect(x: x, y: y + 42, width: room, height: 16),
                                  size: room < 145 ? 9.5 : 10.5, color: cached ? muted : purple)
            }
        } else {
            IslandStyle.label("额度暂不可用", in: box.insetBy(dx: 13, dy: 52), size: 13, color: muted)
        }
        let updated = cached ? "缓存数据 · 暂未连接" : "更新 " + stamp(account?.lastSuccessAt)
        IslandStyle.label(updated, in: NSRect(x: 17, y: box.maxY - 21, width: codexWidth - 26, height: 15),
                          size: 9.5, color: muted)

        guard showsDeepSeek else { return }
        let wallet = NSRect(x: box.maxX + 8, y: 2, width: width - codexWidth - 8, height: balanceHeight)
        IslandStyle.tile(wallet, color: teal)
        let x = wallet.minX + 13, room = wallet.width - 26
        let icon = IslandRibbon.whale
        icon?.draw(in: NSRect(x: x, y: 13, width: 17, height: 17), from: .zero, operation: .sourceOver,
                   fraction: 1, respectFlipped: true, hints: nil)
        let nameX = icon == nil ? x : x + 22
        IslandStyle.label("DeepSeek", in: NSRect(x: nameX, y: 12, width: wallet.maxX - nameX - 10, height: 20),
                          size: 13, weight: .semibold)
        if let balance, let first = balance.orderedEntries.first {
            let y = wallet.midY - 28
            let size: CGFloat = first.display.count > 8 ? 16 : 23
            IslandStyle.label(first.display, in: NSRect(x: x, y: y, width: room, height: 31),
                              size: size, color: teal, weight: .bold, digits: true)
            if let second = balance.orderedEntries.dropFirst().first {
                IslandStyle.label(second.display, in: NSRect(x: x, y: y + 34, width: room, height: 22),
                                  size: 15, weight: .medium, digits: true)
            }
        } else {
            IslandStyle.label(balanceError ?? "等待余额", in: wallet.insetBy(dx: 13, dy: 52), size: 11, color: muted)
        }
        let status = balance?.is_available == false ? "余额不足" : "更新 " + stamp(balanceDate)
        IslandStyle.label(status, in: NSRect(x: x, y: wallet.maxY - 21, width: room, height: 15),
                          size: 9.5, color: balance?.is_available == false ? .systemOrange : muted)
    }

    override func draw(_ dirtyRect: NSRect) {
        switch section {
        case .overview:
            drawBalances()
            if let credits = snapshot.accountUsage?.resetCredits {
                drawCredits(credits, in: NSRect(x: 4, y: balanceHeight + 10, width: bounds.width - 8, height: creditRowHeight))
            }
        case .daily:
            drawDailyTable(y: 2)
            drawDailyCharts()
        case .account:
            drawAccount()
        case .tasks:
            drawNeedsYouCard(y: 2)
            drawRows(taskRows, title: "用量与任务详情", y: needsYouCardHeight + 10)
        }
    }

    private func drawDailyCharts() {
        let daily = snapshot.dailyTokens
        var y = dailyTableHeight + 10
        tokenChart(y: y, title: "Codex · 近 7 天", values: daily.days.map(\.codex), status: daily.codexStatus,
                   scope: "本机 tokens · 含缓存输入", tint: purple)
        y += chartPitch
        if showsDeepSeek {
            tokenChart(y: y, title: "DeepSeek · 近 7 天", values: daily.days.map(\.deepSeek), status: daily.deepSeekStatus,
                       scope: "本机工具 tokens · 不含其他软件", tint: teal)
            y += chartPitch
        }
        text("本地公历日  ·  0 无用量  ·  — 记录不可用", x: 28, y: y, width: 310, size: 9, color: muted)
    }

}

private extension QuotaDashboardView {
    var refreshIntervals: String { showsDeepSeek ? "任务 10 秒 · 余额 60 秒" : "任务 10 秒" }
    var walletEntries: [DeepSeekBalance.Entry] { balance?.orderedEntries ?? [] }

    func messageHeight(_ message: String?) -> CGFloat {
        message.map { wrappedHeight($0, size: 11) + 8 } ?? 0
    }

    var codexMessage: String? {
        snapshot.accountError ?? (snapshot.accountUsage?.windows.isEmpty == false ? nil : "等待额度同步")
    }
    var walletMessage: String? {
        balanceError ?? (walletEntries.isEmpty ? "暂无余额明细" : nil)
    }
    var creditHeight: CGFloat {
        guard let credits = snapshot.accountUsage?.resetCredits else { return 0 }
        return 36 + CGFloat(max(0, credits.expirations.count - 1)) * 20
    }
    var codexHeight: CGFloat {
        50 + CGFloat(snapshot.accountUsage?.windows.count ?? 0) * 66 + creditHeight + messageHeight(codexMessage)
    }
    var walletHeight: CGFloat {
        48 + (walletEntries.isEmpty ? 0 : 20 + CGFloat(walletEntries.count) * 28) + messageHeight(walletMessage)
    }
    var syncHeight: CGFloat { 52 + messageHeight(widgetError.map { "小组件 · " + $0 }) }
    var accountHeight: CGFloat {
        4 + codexHeight + 8 + (showsDeepSeek ? walletHeight + 8 : 0) + syncHeight
    }

    func fillRounded(_ rect: NSRect, radius: CGFloat, color: NSColor) {
        color.setFill()
        NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
    }

    func accountBadge(_ title: String, x: CGFloat, y: CGFloat, color: NSColor) {
        let font = NSFont.systemFont(ofSize: 11, weight: .semibold)
        let width = min(bounds.width - x - 133, ceil((title as NSString).size(withAttributes: [.font: font]).width) + 16)
        guard width > 0 else { return }
        let rect = NSRect(x: x, y: y, width: width, height: 20)
        fillRounded(rect, radius: 8, color: color.withAlphaComponent(0.13))
        IslandStyle.label(title, in: rect.insetBy(dx: 4, dy: 2), size: 11, color: color,
                          weight: .semibold, alignment: .center)
    }

    func accountStamp(_ date: Date?, y: CGFloat, cached: Bool) {
        guard let date else { return }
        IslandStyle.label((cached ? "缓存 " : "更新 ") + stamp(date),
                          in: NSRect(x: bounds.width - 127, y: y, width: 107, height: 17),
                          size: 11, color: cached ? .systemOrange : muted, alignment: .right, digits: true)
    }

    func drawCodexAccount(y: CGFloat) {
        card(y: y, height: codexHeight, tint: purple)
        let width = bounds.width - 40
        let cached = snapshot.accountError != nil
        IslandStyle.label("Codex", in: NSRect(x: 20, y: y + 12, width: 54, height: 21), size: 15, weight: .bold)
        if let account = snapshot.accountUsage {
            if account.planLabel != "Codex" { accountBadge(account.planLabel, x: 76, y: y + 11, color: purple) }
            accountStamp(account.lastSuccessAt, y: y + 14, cached: cached)
        }

        var top = y + 39
        for window in snapshot.accountUsage?.windows ?? [] {
            let tint = IslandStyle.quotaTint(window.remainingPercent, cached: cached)
            let period = window.windowLabel == "1周" ? "周额度" : window.windowLabel + "额度"
            IslandStyle.label(period + "剩余", in: NSRect(x: 20, y: top + 6, width: width - 90, height: 19),
                              size: 13, weight: .medium)
            IslandStyle.label("\(window.remainingPercent)%", in: NSRect(x: 20 + width - 90, y: top, width: 90, height: 26),
                              size: 20, color: tint, weight: .bold, alignment: .right, digits: true)
            var bar = NSRect(x: 20, y: top + 30, width: width, height: 6)
            fillRounded(bar, radius: 3, color: tint.withAlphaComponent(0.16))
            bar.size.width *= CGFloat(max(0, min(100, window.remainingPercent))) / 100
            if bar.width > 0 { fillRounded(bar, radius: min(3, bar.width / 2), color: tint) }
            IslandStyle.label("已用 \(window.usedPercent)%", in: NSRect(x: 20, y: top + 42, width: 90, height: 17),
                              size: 11, color: muted, digits: true)
            IslandStyle.label("重置 " + stamp(window.resetsAt), in: NSRect(x: 110, y: top + 42, width: width - 90, height: 17),
                              size: 11, color: muted, alignment: .right, digits: true)
            top += 66
        }
        if let credits = snapshot.accountUsage?.resetCredits {
            drawCredits(credits, in: NSRect(x: 16, y: top, width: width + 8, height: creditHeight))
            top += creditHeight
        }
        if let codexMessage { _ = wrapped(codexMessage, y: top + 6, size: 11, color: cached ? .systemOrange : muted) }
    }

    func drawCredits(_ credits: ResetCredits, in box: NSRect) {
        let summary = credits.summary(cached: snapshot.accountError != nil)
        let tint = credits.availableCount > 0 ? NSColor(srgbRed: 1, green: 0.81, blue: 0.50, alpha: 1) : muted
        let dates: [String]
        if section == .overview {
            IslandStyle.tile(box, color: tint)
            dates = [summary.expiry]
        } else {
            fillRounded(box, radius: 9, color: tint.withAlphaComponent(0.09))
            dates = credits.expirations.sorted().map { stamp($0) + " 到期" }
        }
        let ticket = NSImage(systemSymbolName: "ticket.fill", accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(paletteColors: [tint]))
        ticket?.draw(in: NSRect(x: box.minX + 12, y: box.minY + 12, width: 17, height: 12),
                     from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
        let title = section == .overview ? "Codex 重置卡" : "重置卡"
        let dateWidth: CGFloat = section == .overview ? 148 : 123
        let dateX = box.maxX - 12 - dateWidth
        let titleX = box.minX + 36
        IslandStyle.label(title + " · " + summary.count,
                          in: NSRect(x: titleX, y: box.minY + 9, width: dateX - titleX - 4, height: 19),
                          size: 12, color: tint, weight: .semibold)
        for (index, date) in dates.enumerated() {
            IslandStyle.label(date, in: NSRect(x: dateX, y: box.minY + 10 + CGFloat(index) * 20, width: dateWidth, height: 17),
                              size: 11, color: ink, alignment: .right, digits: true)
        }
    }

    func drawWallet(y: CGFloat) {
        card(y: y, height: walletHeight, tint: teal)
        let whale = IslandRibbon.whale
        whale?.draw(in: NSRect(x: 20, y: y + 12, width: 18, height: 18), from: .zero, operation: .sourceOver,
                    fraction: 1, respectFlipped: true, hints: nil)
        let x: CGFloat = whale == nil ? 20 : 44
        IslandStyle.label("DeepSeek", in: NSRect(x: x, y: y + 12, width: 76, height: 21), size: 15, weight: .bold)
        if let balance {
            accountBadge(balance.is_available ? "可用" : "余额不足", x: x + 80, y: y + 11,
                         color: balance.is_available ? teal : .systemOrange)
            accountStamp(balanceDate, y: y + 14, cached: balanceError != nil)
        }
        var top = y + 39
        let entries = walletEntries
        if !entries.isEmpty {
            let room = bounds.width - 40
            let edges: [CGFloat] = [0, 0.17, 0.5, 0.75, 1]
            func cell(_ index: Int, _ title: String, header: Bool) {
                let amount = !header && index == 1
                let width = room * (edges[index + 1] - edges[index]) - 4
                let weight: NSFont.Weight = amount ? .bold : .medium
                let size: CGFloat = header ? 11 : amount ? 16 : 12
                let measured = (title as NSString).size(withAttributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: size, weight: weight)])
                let fitted = max(9, min(size, size * width / max(1, measured.width)))
                let left = 20 + room * edges[index] + (index == 0 ? 0 : 4)
                IslandStyle.label(title, in: NSRect(x: left, y: top + (header ? 0 : 18 - fitted), width: width, height: 24),
                                  size: fitted, color: header ? muted : amount ? teal : ink, weight: weight,
                                  alignment: index == 0 ? .left : .right, digits: !header)
            }
            for (index, title) in ["币种", "总余额", "充值", "赠送"].enumerated() { cell(index, title, header: true) }
            top += 20
            for entry in entries {
                NSColor.white.withAlphaComponent(0.07).setFill()
                NSRect(x: 20, y: top, width: room, height: 0.7).fill()
                cell(0, entry.currency, header: false)
                cell(1, entry.display, header: false)
                cell(2, entry.topped_up_balance, header: false)
                cell(3, entry.granted_balance, header: false)
                top += 28
            }
        }
        if let walletMessage { _ = wrapped(walletMessage, y: top + 4, size: 11, color: .systemOrange) }
    }

    func drawAccount() {
        drawCodexAccount(y: 2)
        var y = codexHeight + 10
        if showsDeepSeek {
            drawWallet(y: y)
            y += walletHeight + 8
        }
        card(y: y, height: syncHeight)
        let width = bounds.width - 40
        for (index, pair) in [("自动刷新", refreshIntervals), ("下次额度刷新", stamp(snapshot.nextRefreshAt))].enumerated() {
            let x = index == 0 ? 20 : bounds.width / 2
            let alignment: NSTextAlignment = index == 0 ? .left : .right
            IslandStyle.label(pair.0, in: NSRect(x: x, y: y + 8, width: width / 2, height: 16),
                              size: 10.5, color: muted, alignment: alignment)
            IslandStyle.label(pair.1, in: NSRect(x: x, y: y + 25, width: width / 2, height: 19),
                              size: 12, weight: .medium, alignment: alignment, digits: true)
        }
        if let widgetError { _ = wrapped("小组件 · " + widgetError, y: y + 51, size: 11, color: .systemOrange) }
    }
}

/// One step per trackpad gesture or mouse-wheel notch. Ignore inertial scrolling.
private struct IslandPageScroll {
    private var distance: CGFloat = 0
    private var previousEvent = -Double.infinity
    private var didSwitch = false

    mutating func step(for event: NSEvent) -> Int? {
        guard event.momentumPhase.isEmpty else { return nil }
        if event.phase.contains(.began) || event.timestamp - previousEvent > 0.30 {
            distance = 0
            didSwitch = false
        }
        previousEvent = event.timestamp
        let dx = event.scrollingDeltaX
        let dy = event.scrollingDeltaY
        let delta = abs(dx) > abs(dy) ? dx : dy
        guard delta != 0 else { return nil }
        if event.hasPreciseScrollingDeltas {
            guard !didSwitch else { return nil }
            distance += delta
            guard abs(distance) >= 18 else { return nil }
            didSwitch = true
        } else {
            distance = delta
        }
        return distance < 0 ? 1 : -1
    }
}

final class QuotaPanelController: NSViewController {
    private let scroll = NSScrollView()
    let displayPicker = NSPopUpButton()
    private var actionButtons: [NSButton] = []
    private var sectionButtons: [NSButton] = []
    private var dashboard: QuotaDashboardView?
    private var callbacks: [() -> Void] = []
    private(set) var section: QuotaSection = .overview
    var onContentChange: (() -> Void)?
    private let controlsHeight: CGFloat = 76
    var preferredHeight: CGFloat { controlsHeight + (dashboard?.frame.height ?? 135) }
    var creditLabel: String? { dashboard?.creditLabel }

    func resize(width: CGFloat, height: CGFloat) {
        let size = NSSize(width: width, height: height)
        guard view.frame.size != size else { return }
        view.setFrameSize(size)
        positionControls()
        if let dashboard { sizeDocument(dashboard) }
    }

    private func sizeDocument(_ dashboard: QuotaDashboardView) {
        dashboard.setFrameSize(NSSize(width: view.bounds.width, height: dashboard.frame.height))
        dashboard.setFrameSize(NSSize(width: view.bounds.width, height: dashboard.contentHeight))
    }

    private func positionControls() {
        let width = view.bounds.width, height = view.bounds.height
        scroll.frame = NSRect(x: 0, y: 42, width: width, height: height - controlsHeight)
        let pitch = (width - 8) / 4
        for (index, button) in sectionButtons.enumerated() {
            button.frame = NSRect(x: 6 + CGFloat(index) * pitch, y: height - 28, width: pitch - 4, height: 25)
        }
        let iconPitch = min(40, (width - 145) / 6)
        let actionsX = width - 4 - iconPitch * CGFloat(actionButtons.count)
        displayPicker.frame = NSRect(x: 5, y: 6, width: min(190, actionsX - 14), height: 26)
        for (index, button) in actionButtons.enumerated() {
            button.frame = NSRect(x: actionsX + CGFloat(index) * iconPitch, y: 4, width: iconPitch - 4, height: 30)
        }
    }

    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 418, height: 459))
        view.wantsLayer = true
        view.appearance = NSAppearance(named: .darkAqua)
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.drawsBackground = false
        scroll.scrollerStyle = .overlay
        view.addSubview(scroll)
        for section in QuotaSection.allCases {
            let button = NSButton(title: section.title, target: self, action: #selector(selectTab(_:)))
            button.tag = section.rawValue
            button.isBordered = false
            button.wantsLayer = true
            button.layer?.cornerRadius = 12.5
            view.addSubview(button)
            sectionButtons.append(button)
        }
        displayPicker.isBordered = false
        displayPicker.font = .systemFont(ofSize: 11, weight: .medium)
        displayPicker.toolTip = "选择灵动岛显示屏幕"
        displayPicker.setAccessibilityLabel("灵动岛位置")
        view.addSubview(displayPicker)
        positionControls()
        updateSelection()
    }

    private func updateSelection() {
        for button in sectionButtons {
            let selected = button.tag == section.rawValue
            button.setAccessibilitySelected(selected)
            button.attributedTitle = NSAttributedString(string: button.title, attributes: [
                .font: NSFont.systemFont(ofSize: 11, weight: selected ? .semibold : .medium),
                .foregroundColor: selected ? IslandStyle.base : IslandStyle.ink
            ])
            button.layer?.backgroundColor = (selected ? IslandStyle.violet
                                                      : IslandStyle.surface.withAlphaComponent(0.80)).cgColor
        }
    }

    func setActions(_ actions: [(String, () -> Void)]) {
        _ = view
        callbacks = actions.map(\.1)
        let icons = ["刷新": "arrow.clockwise", "添加小组件": "square.grid.2x2", "手机与手表": "iphone",
                     "关于码伴": "info.circle", "回到顶部": "arrow.up.to.line", "退出": "power"]
        for (index, item) in actions.enumerated() {
            let button = NSButton(title: item.0, target: self, action: #selector(performAction(_:)))
            button.tag = index
            button.isBordered = false
            button.setAccessibilityLabel(item.0)
            button.toolTip = item.0
            if let symbol = icons[item.0], let image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil) {
                button.image = image
                button.imagePosition = .imageOnly
                button.symbolConfiguration = .init(pointSize: 13, weight: .medium)
            }
            button.contentTintColor = item.0 == "刷新" ? IslandStyle.violet : IslandStyle.ink
            button.wantsLayer = true
            button.layer?.cornerRadius = 10
            button.layer?.backgroundColor = IslandStyle.surface.withAlphaComponent(0.75).cgColor
            view.addSubview(button)
            actionButtons.append(button)
        }
        positionControls()
    }
    func update(_ dashboard: QuotaDashboardView) {
        _ = view
        let previousHeight = preferredHeight
        let offset = scroll.contentView.bounds.origin.y
        dashboard.section = section
        sizeDocument(dashboard)
        self.dashboard = dashboard
        scroll.documentView = dashboard
        scroll.contentView.scroll(to: NSPoint(x: 0, y: min(offset, max(0, dashboard.frame.height - scroll.contentSize.height))))
        scroll.reflectScrolledClipView(scroll.contentView)
        if previousHeight != preferredHeight { onContentChange?() }
    }
    func updateTasks(_ tasks: NeedsYouSnapshot?, error: String?) {
        guard let dashboard else { return }
        let oldCount = min(3, dashboard.needsYou?.items.count ?? 0)
        dashboard.needsYou = tasks
        dashboard.needsYouError = error
        guard section == .tasks else { return }
        dashboard.needsDisplay = true
        if oldCount != min(3, tasks?.items.count ?? 0) {
            sizeDocument(dashboard)
            onContentChange?()
        }
    }

    func scrollToTop() {
        scroll.contentView.scroll(to: .zero)
        scroll.reflectScrolledClipView(scroll.contentView)
    }
    @objc private func selectTab(_ sender: NSButton) {
        if let tab = QuotaSection(rawValue: sender.tag) { select(tab) }
    }
    func select(_ tab: QuotaSection) {
        if section != tab {
            section = tab
            if let dashboard {
                dashboard.section = tab
                sizeDocument(dashboard)
            }
            updateSelection()
            onContentChange?()
        }
        scrollToTop()
    }
    @objc private func performAction(_ sender: NSButton) { callbacks[sender.tag]() }
}

private struct IslandDisplay {
    static let allScreens = "all-screens"
    let screen: NSScreen
    let key: String
    let builtIn: Bool

    static var connected: [Self] {
        NSScreen.screens.compactMap { screen in
            guard let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else { return nil }
            let id = number.uint32Value
            guard CGDisplayIsActive(id) != 0 else { return nil }
            let uuid = CGDisplayCreateUUIDFromDisplayID(id)?.takeRetainedValue()
            let key = uuid.map { CFUUIDCreateString(nil, $0) as String } ?? number.stringValue
            return Self(screen: screen, key: key, builtIn: CGDisplayIsBuiltin(id) != 0)
        }
    }

    static var lidClosed: Bool {
        let root = IORegistryEntryFromPath(kIOMainPortDefault, "IOPower:/IOPowerConnection/IOPMrootDomain")
        guard root != 0 else { return false }
        defer { IOObjectRelease(root) }
        return IORegistryEntryCreateCFProperty(root, "AppleClamshellState" as CFString,
                                                kCFAllocatorDefault, 0)?.takeRetainedValue() as? Bool == true
    }

    static func targets(from active: [Self], preferred: String?) -> [Self] {
        if preferred == allScreens { return active }
        return selected(from: active, preferred: preferred).map { [$0] } ?? []
    }

    static func selected(from active: [Self], preferred: String?) -> Self? {
        active.first { $0.key == preferred } ?? active.first { $0.builtIn } ?? active.first
    }
}

// The surface spans the camera housing, while its readable regions stay on either side.
private struct IslandPlacement: Equatable {
    let display: String
    let compact: NSRect
    let left: NSRect?
    let button: NSRect

    init(on screen: NSScreen) {
        display = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.stringValue ?? screen.localizedName
        if let l = screen.auxiliaryTopLeftArea, let r = screen.auxiliaryTopRightArea,
           r.minX > l.maxX, screen.safeAreaInsets.top > 0 {
            let height = screen.safeAreaInsets.top
            let y = screen.frame.maxY - height
            let shoulder = NSRect(x: l.minX, y: y, width: l.width, height: height)
            left = shoulder
            button = NSRect(x: r.minX, y: y, width: r.width, height: height)
            compact = shoulder.union(button)
        } else {
            left = nil
            compact = NSRect(x: screen.frame.minX + 6, y: screen.frame.maxY - 30,
                             width: screen.frame.width - 12, height: 30)
            button = compact
        }
    }

    struct Band: Equatable {
        let leading: NSRect
        let trailing: NSRect
        var frame: NSRect { leading.union(trailing) }
    }

    func band(leading: CGFloat, trailing: CGFloat, scale: CGFloat) -> Band {
        // Even an empty group leaves a small target for the context menu.
        let start = ceil(max(24, leading + 16) * scale)
        let end = ceil(max(24, trailing + 16) * scale)
        if let left {
            let w = min(start, 340 * scale, left.width)
            return Band(leading: NSRect(x: left.maxX - w, y: left.minY, width: w, height: left.height),
                        trailing: NSRect(x: button.minX, y: button.minY, width: min(end, 340 * scale, button.width), height: button.height))
        }
        let w = min(compact.width, 680 * scale, start + end)
        let x = round(compact.midX - w / 2)
        let split = round(w * start / (start + end))
        let height = round(compact.height * scale)
        return Band(leading: NSRect(x: x, y: compact.maxY - height, width: split, height: height),
                    trailing: NSRect(x: x + split, y: compact.maxY - height, width: w - split, height: height))
    }
}

private enum IslandSilhouette {
    static func clip(_ view: NSView, to outline: CGRect, lowerRadius: CGFloat, capsule: Bool = false) {
        guard let layer = view.layer else { return }
        let scale = view.window?.backingScaleFactor ?? 1
        let corners = IslandMaskCorners(rect: outline, lowerRadius: lowerRadius, capsule: capsule, scale: scale)
        let mask = layer.mask as? CAShapeLayer ?? CAShapeLayer()
        let path = corners.path(in: outline)
        if mask.frame != view.bounds || mask.contentsScale != scale || mask.path != path {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            mask.frame = view.bounds
            mask.contentsScale = scale
            mask.path = path
            if layer.mask !== mask { layer.mask = mask }
            CATransaction.commit()
        }
        (view as? IslandMaterialSurface)?.maskGlass(outline: outline, corners: corners, scale: scale)
    }
}

private final class NotchContent: IslandMaterialSurface, NSMenuDelegate {
    var onHover: (() -> Void)?
    var onClick: (() -> Void)?
    var onPressAt: ((NSPoint) -> Bool)?
    var settingsMenu: (() -> NSMenu)?
    var onMenuClose: (() -> Void)?
    private weak var interactiveCard: IslandCard?
    private var pageScroll = IslandPageScroll()
    func exposeCard(_ card: IslandCard?) {
        guard interactiveCard !== card else { return }
        interactiveCard = card
        pageScroll = IslandPageScroll()
        setAccessibilityRole(card == nil ? .button : .group)
        if card == nil { setAccessibilityChildren([]) }
        refreshCardControls()
    }
    func refreshCardControls() {
        guard let card = interactiveCard else { return }
        let controls: [NSView] = card.navigationButtons + [card.settingsButton]
        setAccessibilityChildren(controls + (card.selectedPage == .quota ? [card.quota.view] : card.deviceControls))
    }
    override func accessibilityValue() -> Any? {
        interactiveCard?.pageAccessibilityLabel ?? super.accessibilityValue()
    }
    func card(at point: NSPoint) -> IslandCard? {
        guard let card = interactiveCard, card.bounds.contains(card.convert(point, from: self)) else { return nil }
        return card
    }
    override func scrollWheel(with event: NSEvent) {
        guard let card = card(at: convert(event.locationInWindow, from: nil)) else {
            super.scrollWheel(with: event)
            return
        }
        if let step = pageScroll.step(for: event) { card.turnPage(by: step) }
    }
    override func menu(for event: NSEvent) -> NSMenu? {
        let menu = settingsMenu?()
        menu?.delegate = self
        return menu
    }
    func menuDidClose(_ menu: NSMenu) { onMenuClose?() }
    private var tracking: NSTrackingArea?
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        // AppKit resizes inVisibleRect automatically, including during a reveal.
        guard tracking == nil else { return }
        let area = NSTrackingArea(rect: .zero, options: [.inVisibleRect, .activeAlways, .mouseEnteredAndExited], owner: self)
        addTrackingArea(area)
        tracking = area
    }
    override func hitTest(_ point: NSPoint) -> NSView? {
        guard let hit = super.hitTest(point) else { return nil }
        if let card = interactiveCard, card.selectedPage == .quota,
           hit.isDescendant(of: card.quota.view) { return hit }
        return hit is NSButton || hit is NSSwitch ? hit : self
    }
    override func mouseEntered(with event: NSEvent) { onHover?() }
    override func mouseExited(with event: NSEvent) { onHover?() }
    override func mouseDown(with event: NSEvent) {
        if onPressAt?(convert(event.locationInWindow, from: nil)) != true { onClick?() }
    }
    override func accessibilityPerformPress() -> Bool { onClick?(); return true }
}

private final class MacNotch {
    let panel = makePanel()
    let content = NotchContent()
    private let leftPanel = makePanel()
    private let detailPanel = makePanel()
    private let surfacePanel: NSPanel = {
        let window = makePanel()
        window.title = "码伴刘海外形"
        window.ignoresMouseEvents = true
        window.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 2)
        let surface = IslandMaterialSurface(frame: .zero)
        window.contentView = surface
        surface.setFill(.solid)
        surface.setAccessibilityElement(false)
        return window
    }()
    private let leading = IslandRibbon()
    private let trailing = IslandRibbon()
    private let detail = IslandCard()

    func bindDevices(pins: WirelessRibbonPreferences, modules: IslandModulePreferences) {
        detail.pinState = { device in
            if device.id == "internal-battery" { return (modules.isShown(.macBattery), true) }
            return (modules.isShown(.battery) && pins.contains(device), pins.canToggle(device))
        }
        detail.onPin = { device, on in
            if device.id == "internal-battery" {
                modules.setShown(on, for: .macBattery)
            } else if pins.canToggle(device) {
                if pins.contains(device) != on { pins.toggle(device) }
                if on { modules.setShown(true, for: .battery) }
            }
        }
    }

    private var pendingHover: (expand: Bool, work: DispatchWorkItem)?
    private(set) var placement: IslandPlacement?
    private weak var destination: NSScreen?
    private var band: IslandPlacement.Band?
    private var compact: NSRect { band?.frame ?? .zero }
    private var islandScale: CGFloat = 1
    var quota: QuotaPanelController { detail.quota }
    private var fullCardWidth: CGFloat {
        min(placement?.compact.width ?? 0, max(490 * islandScale, round(compact.width * 1.075)))
    }
    private var fullCardHeight: CGFloat { round(detail.cardHeight * islandScale) }
    private var animationClock: IslandAnimationClock?
    private var reveal = IslandSpring()
    private var widthExtension = IslandSpring()
    private var heightExtension = IslandSpring()
    private var trackingMotion = false
    private var progress: Double { min(1, max(0, reveal.value)) }
    private var visibleHeight: CGFloat { round(max(0, heightExtension.value) * islandScale) }
    private var target = 0.0 {
        didSet { if oldValue != target { onHoverPageChanged?() } }
    }
    private var lastTick = 0.0
    private var detailOffset = CGPoint.zero
    private var hoverEnabled = true
    private var flatShape: IslandFlatShape = .notch
    private var usesGlass = false
    var holdOpen: () -> Bool = { false }
    var onClick: (() -> Void)?
    var onHoverPageChanged: (() -> Void)?
    var hoverPage: IslandPage? { target == 1 && panel.isVisible ? detail.selectedPage : nil }

    func updateHoverOverview(_ snapshot: IslandHoverOverview) {
        detail.overview = snapshot
    }
    var onSettings: (() -> Void)? {
        get { detail.onSettings }
        set { detail.onSettings = newValue }
    }

    private static func makePanel() -> NSPanel {
        let window = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        window.title = "码伴灵动岛"
        window.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 3)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.hidesOnDeactivate = false
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenNone, .stationary, .ignoresCycle]
        return window
    }

    var settingsMenu: (() -> NSMenu)?
    func updateRibbon(leading left: [RibbonSlot], trailing right: [RibbonSlot]) {
        if leading.slots != left || trailing.slots != right {
            if leading.slots != left { leading.slots = left }
            if trailing.slots != right { trailing.slots = right }
            fitRibbon()
        }
        let first = left.map(\.description).joined(separator: "，")
        let second = right.map(\.description).joined(separator: "，")
        let label = placement?.left == nil ? [first, second].filter { !$0.isEmpty }.joined(separator: "，") : second
        if leftPanel.contentView?.toolTip != first {
            leftPanel.contentView?.setAccessibilityLabel(first.isEmpty ? "码伴灵动岛" : first)
            leftPanel.contentView?.toolTip = first
        }
        if content.toolTip != label {
            content.setAccessibilityLabel(label.isEmpty ? "码伴灵动岛" : label)
            content.toolTip = label
        }
    }

    init() {
        detail.quota.onContentChange = { [weak self] in
            guard let self, detail.selectedPage == .quota else { return }
            detail.needsDisplay = true
            guard target == 1 else { return }
            startMotion()
            layoutDetail()
            if let host = detail.superview as? NotchContent {
                NSAccessibility.post(element: host, notification: .valueChanged)
            }
        }
        detail.onPageChanged = { [weak self] _ in
            guard let self else { return }
            startMotion()
            layoutDetail()
            onHoverPageChanged?()
            if let host = detail.superview as? NotchContent {
                NSAccessibility.post(element: host, notification: .valueChanged)
            }
        }
        for (window, view) in [(panel, content), (leftPanel, NotchContent()), (detailPanel, NotchContent())] {
            window.contentView = view
            view.setFill(.solid)
            view.setAccessibilityElement(true)
            view.setAccessibilityRole(.button)
            view.setAccessibilityLabel("码伴灵动岛")
            view.onClick = { [weak self] in self?.onClick?() }
            view.onHover = { [weak self] in self?.hover() }
            // AppKit can consume mouseExited while tracking a context menu.
            view.onMenuClose = { [weak self] in self?.setExpanded(false) }
            view.onPressAt = { [weak self, weak view] point in
                guard let self, let view else { return false }
                if view.card(at: point) != nil {
                    return true
                }
                for ribbon in [leading, trailing] where ribbon.superview === view {
                    if ribbon.slot(at: ribbon.convert(point, from: view))?.page != nil {
                        return true
                    }
                }
                return false
            }
            view.settingsMenu = { [weak self] in self?.settingsMenu?() ?? NSMenu() }
        }
        leftPanel.contentView?.addSubview(leading)
        content.addSubview(trailing)
        detailPanel.contentView?.addSubview(detail)
    }

    var containsPointer: Bool {
        let pointer = NSEvent.mouseLocation
        return [panel, leftPanel, detailPanel].contains { $0.isVisible && !$0.ignoresMouseEvents && $0.frame.contains(pointer) }
    }

    func setGlassEnabled(_ enabled: Bool) {
        let effective = enabled && !NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency
        guard usesGlass != effective else { return }
        usesGlass = effective
        detail.usesGlass = effective
        layoutDetail()
    }

    func applyAppearance(hoverEnabled: Bool, flatShape: IslandFlatShape) {
        guard self.hoverEnabled != hoverEnabled || self.flatShape != flatShape else { return }
        self.hoverEnabled = hoverEnabled
        self.flatShape = flatShape
        if !hoverEnabled { setExpanded(false) }
        layoutDetail()
    }

    private func cancelHover() {
        pendingHover?.work.cancel()
        pendingHover = nil
    }

    private func hover() {
        guard hoverEnabled else { return }
        // All interactive windows form one hover target. Crossing from a
        // shoulder to the card must not restart the dwell or reverse motion.
        let inside = containsPointer
        guard !holdOpen(), pendingHover?.expand != inside else { return }
        let wasPending = pendingHover != nil
        cancelHover()
        guard inside != (target == 1) else {
            if wasPending { startMotion() }
            return
        }
        trackingMotion = true
        let reversing = animationClock != nil && progress > 0 && progress < 0.97
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            pendingHover = nil
            guard panel.isVisible, hoverEnabled, !holdOpen(), containsPointer == inside else {
                startMotion()
                return
            }
            setExpanded(inside)
            trackingMotion = true
        }
        pendingHover = (inside, work)
        if inside && !reversing { startMotion() }
        let delay = reversing ? 0 : (inside ? 0.16 : 0.12)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    func show(on screen: NSScreen) {
        let next = IslandPlacement(on: screen)
        guard placement != next || !panel.isVisible else { return }
        resetMotion()
        placement = next
        destination = screen
        band = nil
        detail.alphaValue = 1
        if next.left != nil {
            leftPanel.contentView?.addSubview(leading)
            detailPanel.contentView?.addSubview(detail)
            detail.isHidden = false
        } else {
            leftPanel.orderOut(nil)
            surfacePanel.orderOut(nil)
            content.addSubview(leading)
            content.addSubview(detail, positioned: .below, relativeTo: trailing)
        }
        fitRibbon()
        if next.left != nil {
            surfacePanel.orderFrontRegardless()
            leftPanel.orderFrontRegardless()
        }
        panel.orderFrontRegardless()
    }

    private func fitRibbon() {
        guard let placement else { return }
        let next = placement.band(leading: leading.preferredWidth, trailing: trailing.preferredWidth, scale: islandScale)
        guard band != next else { return }
        band = next
        let available = (destination?.visibleFrame.height ?? 800) - 60
        detail.quotaHeightLimit = min(505, max(300, floor(available / islandScale)))
        if placement.left != nil {
            leftPanel.setFrame(next.leading, display: true)
            panel.setFrame(next.trailing, display: true)
            layoutRibbon(leading, in: NSRect(origin: .zero, size: next.leading.size))
            layoutRibbon(trailing, in: NSRect(origin: .zero, size: next.trailing.size))
            if target > 0 { positionDetails() }
        }
        layoutDetail()
    }

    func setIslandScale(_ value: CGFloat) {
        guard value.isFinite else { return }
        let scale = min(1.4, max(0.8, value))
        guard islandScale != scale else { return }
        islandScale = scale
        band = nil
        fitRibbon()
    }

    // AppKit uses the same bounds transform to draw and to locate mouse and accessibility targets.
    private func sizeContent(_ view: NSView, in frame: NSRect) {
        if view.frame.size == frame.size && abs(view.bounds.width * islandScale - frame.width) < 0.001 &&
            abs(view.bounds.height * islandScale - frame.height) < 0.001 {
            if view.frame.origin != frame.origin { view.setFrameOrigin(frame.origin) }
            return
        }
        view.frame = frame
        view.bounds = NSRect(x: 0, y: 0, width: frame.width / islandScale, height: frame.height / islandScale)
        view.needsLayout = true
    }

    private func layoutRibbon(_ ribbon: IslandRibbon, in region: NSRect) {
        sizeContent(ribbon, in: region.insetBy(dx: 8 * islandScale, dy: 0))
    }

    private func layoutCard(in frame: NSRect) {
        // Keep text and buttons at their final width while the outline reveals them.
        let fixed = NSRect(x: frame.midX - fullCardWidth / 2, y: frame.minY,
                           width: fullCardWidth, height: frame.height)
        sizeContent(detail, in: fixed.insetBy(dx: 6 * islandScale, dy: 0))
    }

    private func silhouetteFrame(collapsed: Bool = false) -> NSRect {
        if collapsed { return compact }
        let width = compact.width + round(max(0, widthExtension.value) * islandScale)
        let height = compact.height + visibleHeight
        return NSRect(x: compact.minX - round((width - compact.width) / 2), y: compact.maxY - height,
                      width: width, height: height)
    }

    private func layoutCapsule(_ band: IslandPlacement.Band) {
        let frame = silhouetteFrame()
        if panel.frame != frame { panel.setFrame(frame, display: false) }
        let capsule = flatShape == .capsule
        IslandSilhouette.clip(content, to: content.bounds, lowerRadius: ((capsule ? 15 : 12) + 6 * progress) * islandScale, capsule: capsule)
        layoutRibbon(leading, in: band.leading.offsetBy(dx: -frame.minX, dy: -frame.minY))
        layoutRibbon(trailing, in: band.trailing.offsetBy(dx: -frame.minX, dy: -frame.minY))
        detail.isHidden = progress == 0
        layoutCard(in: NSRect(x: 0, y: frame.height - compact.height - fullCardHeight,
                              width: frame.width, height: fullCardHeight))
    }

    private func resetMotion() {
        cancelHover()
        animationClock?.stop()
        animationClock = nil
        trackingMotion = false
        reveal.snap(to: 0)
        widthExtension.snap(to: 0)
        heightExtension.snap(to: 0)
        target = 0
        detailPanel.orderOut(nil)
    }

    func hide() {
        resetMotion()
        leftPanel.orderOut(nil)
        surfacePanel.orderOut(nil)
        panel.orderOut(nil)
        placement = nil
        band = nil
    }

    func preparePopover() {
        resetMotion()
        layoutDetail()
    }

    func showQuota() {
        detail.selectedPage = .quota
        quota.select(.overview)
        setExpanded(true)
    }

    func setExpanded(_ value: Bool) {
        cancelHover()
        if value && target == 0 && placement?.left != nil { positionDetails() }
        trackingMotion = false
        target = value ? 1 : 0
        startMotion()
    }

    private var swelling: Bool { target == 0 && pendingHover?.expand == true }
    private var widthGoal: Double {
        let travel = (fullCardWidth - compact.width) / islandScale
        if target == 1 { return travel }
        return swelling ? min(travel, compact.width * 0.075 / islandScale) : 0
    }
    private var heightGoal: Double {
        if target == 1 { return fullCardHeight / islandScale }
        return swelling ? compact.height * 0.13 / islandScale : 0
    }

    private func startMotion() {
        guard panel.isVisible else { return }
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            animationClock?.stop()
            animationClock = nil
            reveal.snap(to: target)
            widthExtension.snap(to: target == 1 ? widthGoal : 0)
            heightExtension.snap(to: target == 1 ? heightGoal : 0)
            layoutDetail()
        } else if animationClock == nil {
            lastTick = ProcessInfo.processInfo.systemUptime
            animationClock = IslandAnimationClock(screen: panel.screen) { [weak self] in self?.tick() }
        }
    }

    private func tick() {
        let now = ProcessInfo.processInfo.systemUptime
        let dt = min(0.1, max(0, now - lastTick))
        lastTick = now
        // Resizing a borderless window can swallow mouseExited. Reconcile only
        // during pointer-driven motion, never for an explicitly opened card.
        if trackingMotion { hover() }
        let opening = target == 1
        let vertical = opening ? (420.0, 0.83) : swelling ? (420.0, 0.8) : (620.0, 1.0)
        let horizontal = opening ? (460.0, 0.80) : vertical
        let oldFrame = silhouetteFrame()
        let oldProgress = progress
        let widthDone = widthExtension.advance(to: widthGoal, stiffness: horizontal.0, damping: horizontal.1, dt: dt)
        let heightDone = heightExtension.advance(to: heightGoal, stiffness: vertical.0, damping: vertical.1, dt: dt)
        let revealDone = reveal.advance(to: target, stiffness: vertical.0, damping: vertical.1, dt: dt, tolerance: 0.001)
        if widthDone && heightDone && revealDone {
            animationClock?.stop()
            animationClock = nil
        }
        if animationClock == nil || oldFrame != silhouetteFrame() || oldProgress != progress {
            layoutDetail()
        }
    }

    // Atoll keeps a transparent window around its expanded controls even when idle.
    // Read only its public window bounds when starting a reveal, never its contents.
    private func positionDetails() {
        detailOffset = .zero
        detailPanel.ignoresMouseEvents = false
        guard let screen = panel.screen,
              let atoll = NSRunningApplication.runningApplications(withBundleIdentifier: "com.Ebullioscopic.Atoll").first,
              let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]],
              let mainTop = NSScreen.screens.first?.frame.maxY else { return }
        let width = fullCardWidth
        let normalX = compact.midX - width/2
        for row in windows {
            guard row[kCGWindowOwnerPID as String] as? Int32 == atoll.processIdentifier,
                  let dict = row[kCGWindowBounds as String] as? NSDictionary,
                  let cg = CGRect(dictionaryRepresentation: dict) else { continue }
            let frame = NSRect(x: cg.minX, y: mainTop - cg.maxY, width: cg.width, height: cg.height)
            guard frame.intersects(compact), frame.minY < compact.minY else { continue }
            if frame.maxX + 4 + width <= screen.frame.maxX {
                detailOffset.x = frame.maxX + 4 - normalX
            } else if frame.minX - 4 - width >= screen.frame.minX {
                detailOffset.x = frame.minX - 4 - width - normalX
            } else {
                detailOffset.y = min(0, frame.minY - 4 - compact.minY)
            }
            // This read-only card stays open while the pointer rests on a shoulder.
            detailPanel.ignoresMouseEvents = true
            break
        }
    }

    private func layoutDetail() {
        guard let placement, let band else { return }
        let physical = placement.left != nil
        let backdrop = surfacePanel.contentView as? IslandMaterialSurface
        backdrop?.setFill(physical && usesGlass ? .glass : .solid)
        content.setFill(usesGlass ? (physical ? .hitArea : .glass) : .solid)
        (leftPanel.contentView as? IslandMaterialSurface)?.setFill(physical && usesGlass ? .hitArea : .solid)
        (detailPanel.contentView as? IslandMaterialSurface)?.setFill(physical && usesGlass
            ? (detailOffset == .zero ? .hitArea : .glass) : .solid)
        if animationClock == nil && target == 1 {
            widthExtension.snap(to: widthGoal)
            heightExtension.snap(to: heightGoal)
        }
        // One curve in both directions avoids a brightness jump on reversal.
        let alpha = min(1, max(0, (progress - 0.30) / 0.60))
        let opacity = alpha * alpha * (3 - 2 * alpha)
        if detail.alphaValue != opacity { detail.alphaValue = opacity }
        let interactive = progress > 0.52 && !(physical && detailPanel.ignoresMouseEvents)
        if detail.settingsButton.isHidden == interactive {
            detail.settingsButton.isHidden = !interactive
            detail.updateDevices()
        }
        for button in detail.navigationButtons where button.isHidden == interactive {
            button.isHidden = !interactive
        }
        content.exposeCard(!physical && interactive ? detail : nil)
        (detailPanel.contentView as? NotchContent)?.exposeCard(physical && interactive ? detail : nil)
        if placement.left == nil { layoutCapsule(band); return }

        // Paint the entire silhouette, including the physical camera gap, on a
        // click-through surface. Only the two readable regions accept clicks.
        let separateDetail = detailOffset != .zero
        let frame = silhouetteFrame(collapsed: separateDetail)
        let radius: CGFloat = (12 + (separateDetail ? 0 : 6 * progress)) * islandScale
        if surfacePanel.frame != frame { surfacePanel.setFrame(frame, display: false) }
        if usesGlass, let left = placement.left {
            let housing = CGRect(x: left.maxX, y: left.minY,
                                 width: placement.button.minX - left.maxX, height: left.height)
            backdrop?.setCameraHousing(housing.offsetBy(dx: -frame.minX, dy: -frame.minY))
        }
        if let surface = surfacePanel.contentView {
            IslandSilhouette.clip(surface, to: surface.bounds, lowerRadius: radius)
        }
        for wing in [leftPanel, panel] {
            if let view = wing.contentView {
                let localOutline = surfacePanel.frame.offsetBy(dx: -wing.frame.minX, dy: -wing.frame.minY)
                IslandSilhouette.clip(view, to: localOutline, lowerRadius: radius)
            }
        }
        let height = fullCardHeight
        let visible = visibleHeight
        guard visible >= 1 && progress > 0 else {
            if detailPanel.isVisible { detailPanel.orderOut(nil) }
            return
        }
        let width = separateDetail ? fullCardWidth : frame.width
        let detailFrame = NSRect(x: separateDetail ? compact.midX - width/2 + detailOffset.x : surfacePanel.frame.minX,
                                 y: compact.minY - visible + detailOffset.y, width: width, height: visible)
        if detailPanel.frame != detailFrame { detailPanel.setFrame(detailFrame, display: false) }
        if let view = detailPanel.contentView {
            let outline = separateDetail ? view.bounds : surfacePanel.frame.offsetBy(dx: -detailPanel.frame.minX, dy: -detailPanel.frame.minY)
            IslandSilhouette.clip(view, to: outline, lowerRadius: radius)
        }
        layoutCard(in: NSRect(x: 0, y: visible - height, width: width, height: height))
        if !detailPanel.isVisible {
            detailPanel.orderFrontRegardless()
        }
    }

    func update(color: NSColor, details: IslandDetails) {
        guard detail.data != details || detail.tint != color else { return }
        detail.data = details
        detail.tint = color
        let description = [details.state, details.activity, details.period, details.remaining.map { "\($0)%" },
                           details.cached ? "缓存" : nil, details.reset, details.forecast, details.balance.map { "DeepSeek " + $0 }]
            .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: "，")
        content.setAccessibilityHelp(description)
        detailPanel.contentView?.setAccessibilityLabel(description)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private lazy var monitors = IslandMonitorStore()
    private var mobileMonitor: MobileMonitor?
    private let modules = IslandModulePreferences()
    private let islandAppearance = IslandAppearancePreferences()
    private lazy var settingsModel = IslandSettingsModel(
        modules: modules, monitors: monitors, appearance: islandAppearance,
        chooseDisplay: { [weak self] key in self?.setIslandDisplay(key) },
        refreshQuota: { [weak self] in self?.refresh() })
    private var settingsController: IslandSettingsWindow?
    private var islands: [String: MacNotch] = [:]
    private weak var activeIsland: MacNotch?
    private let approvalPreview = NSPopover()
    private var previewedApprovalID: String?
    private var displayedApprovals: [NeedsYouItem] = []
    private var readingNeedsYou = false
    private let displayPreference = "preferredIslandDisplay"
    private let displayPicker = NSPopUpButton()
    private var openOverviewWhenVisible = false
    private var presentationObserver: NSKeyValueObservation?
    private let accountReader = AccountUsageReader()
    private let reader = CodexUsageReader()
    private let dailyReader = DailyTokenReader()
    private let needsYouReader: NeedsYouReader
    private var dailyLoading = false
    private var latestDailyTokens = DailyTokenUsage.empty()
    private let deepSeekReader = DeepSeekBalanceReader()
    private var deepSeekBalance: DeepSeekBalance?
    private var deepSeekError: String? = DeepSeekBalanceReader.configuredKey().isEmpty ? "未配置 API Key" : "正在查询"
    private var deepSeekUpdatedAt: Date?
    private var latestSnapshot: AppSnapshot?
    private var needsYouSnapshot: NeedsYouSnapshot?
    private var needsYouError: String?
    private var deepSeekLoading = false
    private var accountLoading = false
    private var timer: Timer?
    private var needsYouTimer: Timer?
    private var widgetError: String?
    #if WIDGET_SUPPORT
    private let widgetWrites = DispatchQueue(label: "local.codex.usagebar.widget", qos: .utility)
    #endif
    init(needsYouReader: NeedsYouReader = NeedsYouReader()) {
        self.needsYouReader = needsYouReader
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        mobileMonitor = try? MobileMonitor(store: monitors)
        NSApp.setActivationPolicy(.accessory)
        configureNotchActions()
        islandAppearance.onChange = { [weak self] in self?.updateAppearance() }
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(updateAppearance),
                                                         name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil)
        monitors.onSample = { [weak self] in
            self?.updateRibbon()
            self?.updateHoverCards()
        }
        monitors.wirelessPins.onChange = { [weak self] in
            self?.updateRibbon()
            self?.updateHoverCards()
        }
        modules.onChange = { [weak self] in
            self?.updateSampling()
            self?.updateRibbon()
            self?.updateHoverCards()
        }
        NotificationCenter.default.addObserver(self, selector: #selector(routeDisplay), name: NSApplication.didChangeScreenParametersNotification, object: nil)
        for event in [NSWorkspace.activeSpaceDidChangeNotification, NSWorkspace.didWakeNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(routeDisplay), name: event, object: nil)
        }
        presentationObserver = NSApp.observe(\.currentSystemPresentationOptions, options: [.new]) { [weak self] _, _ in
            DispatchQueue.main.async { self?.routeDisplay() }
        }
        routeDisplay()
        refresh()
        refreshNeedsYou()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.refresh()
        }
        needsYouTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            self?.refreshNeedsYou()
        }
    }

    private func configureNotchActions() {
        approvalPreview.delegate = self
        approvalPreview.behavior = .transient
        approvalPreview.appearance = NSAppearance(named: .darkAqua)
    }

    private func closeIslandPopovers() {
        if approvalPreview.isShown {
            let panel = approvalPreview
            let wasAnimated = panel.animates
            panel.animates = false
            panel.close()
            panel.animates = wasAnimated
        }
    }

    private func focusIsland(_ island: MacNotch) {
        guard activeIsland !== island else { return }
        closeIslandPopovers()
        activeIsland = island
    }

    private func makeIsland() -> MacNotch {
        let island = MacNotch()
        configureQuota(for: island)
        island.bindDevices(pins: monitors.wirelessPins, modules: modules)
        applyAppearance(to: island)
        island.onHoverPageChanged = { [weak self] in
            guard let self else { return }
            monitors.setHoverPages(Set(islands.values.compactMap(\.hoverPage)))
            updateHoverCards()
        }
        island.onSettings = { [weak self, weak island] in
            guard let self, let island else { return }
            focusIsland(island)
            showSettings()
        }
        island.onClick = { [weak self, weak island] in
            guard let self, let island else { return }
            focusIsland(island)
            openNotch()
        }
        island.settingsMenu = { [weak self, weak island] in
            guard let self, let island else { return NSMenu() }
            focusIsland(island)
            return makeIslandMenu()
        }
        island.holdOpen = { [weak self, weak island] in
            guard let self, let island, activeIsland === island else { return false }
            return approvalPreview.isShown
        }
        return island
    }

    private func activeDisplays() -> [IslandDisplay] {
        let closed = IslandDisplay.lidClosed
        return IslandDisplay.connected.filter { !closed || !$0.builtIn }
    }

    private func fullscreenHidesIsland(on screen: NSScreen, count: Int) -> Bool {
        guard NSApp.currentSystemPresentationOptions.contains(.fullScreen) else { return false }
        guard count > 1, NSScreen.screensHaveSeparateSpaces else { return true }
        guard let target = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber,
              let owner = NSWorkspace.shared.frontmostApplication?.processIdentifier,
              let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]]
        else { return NSScreen.main == screen }
        let bounds = CGDisplayBounds(target.uint32Value).insetBy(dx: 2, dy: 2)
        return windows.contains { row in
            guard row[kCGWindowOwnerPID as String] as? Int32 == owner,
                  row[kCGWindowLayer as String] as? Int == 0,
                  let rect = row[kCGWindowBounds as String] as? NSDictionary else { return false }
            return CGRect(dictionaryRepresentation: rect)?.contains(bounds) == true
        }
    }

    @objc private func routeDisplay() {
        let displays = activeDisplays()
        let preferred = UserDefaults.standard.string(forKey: displayPreference)
        updateDisplayPicker(displays, preferred: preferred)
        let targets = IslandDisplay.targets(from: displays, preferred: preferred)
        let visible = targets.filter { !fullscreenHidesIsland(on: $0.screen, count: displays.count) }
        showIslands(on: visible)
        updateSampling()
        updateNotch()
        if openOverviewWhenVisible && !visible.isEmpty {
            openOverviewWhenVisible = false
            revealQuota()
        }
    }

    private func updateSampling() {
        let performance = [IslandModule.cpu, .gpu, .memory].contains(where: modules.isShown)
        monitors.setRibbonVisible(!islands.isEmpty, performance: performance,
                                  battery: modules.isShown(.battery), macBattery: modules.isShown(.macBattery))
    }

    private func updateHoverCards() {
        let visible = islands.values.filter { island in
            guard let page = island.hoverPage else { return false }
            return page != .quota
        }
        guard !visible.isEmpty else { return }
        let snapshot = monitors.hoverOverview
        for island in visible { island.updateHoverOverview(snapshot) }
    }

    private func showIslands(on displays: [IslandDisplay]) {
        let keys = Set(displays.map(\.key))
        for key in islands.keys.filter({ !keys.contains($0) }) {
            if let removed = islands.removeValue(forKey: key) {
                if activeIsland === removed {
                    closeIslandPopovers()
                    activeIsland = nil
                }
                removed.hide()
            }
        }
        for display in displays {
            let island = islands[display.key] ?? makeIsland()
            islands[display.key] = island
            if activeIsland === island && island.placement != IslandPlacement(on: display.screen) {
                closeIslandPopovers()
            }
            island.show(on: display.screen)
            if activeIsland == nil { activeIsland = island }
        }
    }

    private func updateDisplayPicker(_ displays: [IslandDisplay], preferred: String?) {
        var choices = [("", "自动（优先内屏）"), (IslandDisplay.allScreens, "所有屏幕")] + displays.map { ($0.key, $0.screen.localizedName) }
        let disconnected = preferred.map { key in key != IslandDisplay.allScreens && !displays.contains { $0.key == key } } ?? false
        if disconnected, let preferred { choices.append((preferred, "所选屏幕离线 · 暂用自动")) }
        if displayPicker.itemArray.map({ $0.representedObject as? String }) != choices.map({ $0.0 }) ||
           displayPicker.itemTitles != choices.map({ $0.1 }) {
            displayPicker.removeAllItems()
            for (key, title) in choices {
                let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
                item.representedObject = key
                displayPicker.menu?.addItem(item)
            }
        }
        displayPicker.selectItem(at: choices.firstIndex { $0.0 == (preferred ?? "") } ?? 0)
        for island in islands.values { syncPicker(island.quota.displayPicker) }
        let options = choices.map { SettingsDisplayChoice(id: $0.0, title: $0.1) }
        if settingsModel.displays != options { settingsModel.displays = options }
        let selection = preferred ?? ""
        if settingsModel.selectedDisplay != selection { settingsModel.selectedDisplay = selection }
    }

    private func makeIslandMenu() -> NSMenu {
        let menu = NSMenu()
        let settings = menu.addItem(withTitle: "码伴设置…", action: #selector(showSettings), keyEquivalent: ",")
        settings.target = self
        settings.image = NSImage(systemSymbolName: "gearshape", accessibilityDescription: nil)
        menu.addItem(.separator())
        let display = NSMenuItem(title: "显示在哪个屏幕", action: nil, keyEquivalent: "")
        let choices = NSMenu()
        for source in displayPicker.itemArray {
            let item = NSMenuItem(title: source.title, action: #selector(selectDisplayMenu(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = source.representedObject
            item.state = source === displayPicker.selectedItem ? .on : .off
            choices.addItem(item)
        }
        display.submenu = choices
        menu.addItem(display)
        menu.addItem(modules.menuItem())
        menu.addItem(monitors.wirelessPins.menuItem(report: monitors.wireless))
        return menu
    }

    @objc private func showSettings() {
        closeIslandPopovers()
        NSObject.cancelPreviousPerformRequests(withTarget: self, selector: #selector(releaseSettings), object: nil)
        if settingsController == nil {
            settingsController = IslandSettingsWindow(model: settingsModel, screen: activeIsland?.panel.screen) { [weak self] in
                self?.perform(#selector(AppDelegate.releaseSettings), with: nil, afterDelay: 45)
            }
        }
        settingsController?.present()
        // Start the collapse clock after the initial SwiftUI layout.
        activeIsland?.setExpanded(false)
    }

    @objc private func releaseSettings() {
        guard let window = settingsController?.window, !window.isVisible, !window.isMiniaturized else { return }
        settingsController = nil
    }

    private func applyAppearance(to island: MacNotch) {
        island.setIslandScale(CGFloat(islandAppearance.scalePercent) / 100)
        island.setGlassEnabled(islandAppearance.glassEnabled)
        island.applyAppearance(hoverEnabled: islandAppearance.hoverEnabled, flatShape: islandAppearance.flatShape)
    }

    @objc private func updateAppearance() {
        for island in islands.values { applyAppearance(to: island) }
        settingsController?.applyTheme(islandAppearance.theme)
    }

    @objc private func selectDisplayMenu(_ item: NSMenuItem) {
        if let key = item.representedObject as? String { setIslandDisplay(key) }
    }
    @objc private func changeIslandDisplay(_ sender: NSPopUpButton) {
        if let key = sender.selectedItem?.representedObject as? String { setIslandDisplay(key) }
    }
    private func setIslandDisplay(_ key: String) {
        if key.isEmpty { UserDefaults.standard.removeObject(forKey: displayPreference) }
        else { UserDefaults.standard.set(key, forKey: displayPreference) }
        routeDisplay()
    }

    private func updateNotch() {
        let account = latestSnapshot?.accountUsage
        let weekly = account?.windows.first { $0.durationMinutes == 10080 }
        let window = weekly ?? account?.windows.first
        let cached = latestSnapshot?.accountError != nil
        let tasks = needsYouSnapshot.flatMap { $0.isStale ? nil : $0 }
        if approvalPreview.isShown {
            let items = currentApprovals
            if items.isEmpty || previewedApprovalID.map({ id in !items.contains { $0.id == id } }) == true {
                approvalPreview.close()
                activeIsland?.setExpanded(false)
            } else if items != displayedApprovals {
                renderApprovals(items, selected: previewedApprovalID)
            }
        }
        var details = IslandDetails()
        details.state = tasks?.label ?? "任务待同步"
        if let tasks, tasks.state != "idle" {
            details.activity = tasks.state == "running" && tasks.runningCount > 0 ? "\(tasks.runningCount) 项任务" : tasks.detailText
        }
        details.remaining = window?.remainingPercent
        details.period = window.map { "Codex · " + ($0.windowLabel == "1周" ? "7 天额度" : $0.windowLabel + "额度") } ?? "Codex 额度"
        details.cached = cached
        if let window, let reset = window.resetsAt, let account {
            details.reset = QuotaTimestamp.label(reset) + " 重置"
            details.forecast = window.forecast(observed: account.lastSuccessAt, now: Date(), cached: cached)
        }
        if let balance = deepSeekBalance, deepSeekError == nil {
            details.balance = balance.orderedEntries.map(\.display).joined(separator: "  /  ")
        } else if let error = deepSeekError, error != "未配置 API Key" { details.balance = "余额待同步" }
        let codexValue = window.map { "\($0.windowLabel)剩余 \($0.remainingPercent)%" + (cached ? " · 缓存" : "") }
            ?? (cached ? "额度暂不可用" : "正在读取")
        let deepSeekValue = details.balance ?? (deepSeekError == "未配置 API Key" ? "未配置 API Key" : "正在读取")
        if settingsModel.codexText != codexValue { settingsModel.codexText = codexValue }
        if settingsModel.deepSeekText != deepSeekValue { settingsModel.deepSeekText = deepSeekValue }
        for island in islands.values { island.update(color: tasks?.color ?? .systemGray, details: details) }
        updateRibbon()
    }

    private func updateRibbon() {
        let account = latestSnapshot?.accountUsage
        let quota = account?.windows.first { $0.durationMinutes == 10080 } ?? account?.windows.first
        let cached = latestSnapshot?.accountError != nil
        let tasks = needsYouSnapshot.flatMap { $0.isStale ? nil : $0 }
        var available: [IslandModule: [RibbonSlot]] = [:]
        if let count = tasks?.approvalCount, count > 0 {
            available[.approval] = [RibbonSlot(.gauge("!"), String(count), .systemOrange, progress: 1,
                                              label: "待审批", reservedText: "88")]
        }
        available[.codex] = [RibbonSlot(.gauge("C"), cached ? "缓存" : quota.map { "\($0.remainingPercent)%" } ?? "—", .systemBlue,
                                       progress: quota.flatMap { cached ? nil : Double($0.remainingPercent)/100 },
                                       label: "Codex 剩余", page: .quota, reservedText: "100%")]
        if deepSeekError == nil, let balance = deepSeekBalance,
           let entry = balance.balance_infos.first(where: { $0.currency == "CNY" }) ?? balance.balance_infos.first {
            available[.deepSeek] = [RibbonSlot(.deepSeek, entry.display, .systemBlue,
                                              label: "DeepSeek 余额", page: .quota, reservedText: "¥88.88")]
        }
        let style: [(IslandModule, PerformanceChannel, String, NSColor)] = [
            (.cpu, .cpu, "C", .systemTeal), (.gpu, .gpu, "G", .systemPurple), (.memory, .memory, "M", .systemOrange)
        ]
        for (module, channel, mark, tint) in style {
            let metric = monitors.metrics.first { $0.id == channel.rawValue }
            available[module] = [RibbonSlot(.gauge(mark), metric?.value ?? "—", tint, progress: metric?.fraction,
                                            label: channel.rawValue, page: .performance, metric: channel, reservedText: "100%")]
        }
        available[.battery] = monitors.wirelessPins.slots(report: monitors.wireless)
        if let charge = monitors.macBattery {
            available[.macBattery] = [RibbonSlot(.device(.laptop), "\(charge)%", charge <= 15 ? .systemOrange : .systemBlue,
                                                label: "笔记本电量", page: .wireless, reservedText: "100%")]
        }
        let order = modules.arranged(available)
        let left = order.leading.flatMap { $0 }
        let right = order.trailing.flatMap { $0 }
        for island in islands.values { island.updateRibbon(leading: left, trailing: right) }
    }

    private var currentApprovals: [NeedsYouItem] {
        guard let tasks = needsYouSnapshot, !tasks.isStale, tasks.approvalCount > 0 else { return [] }
        return tasks.items.filter { $0.kind == "approval" }
    }

    private func openNotch() {
        guard let notch = activeIsland else { return }
        if approvalPreview.isShown { approvalPreview.performClose(nil); return }
        let items = currentApprovals
        guard !items.isEmpty else { return }
        notch.preparePopover()
        renderApprovals(items, selected: items.count == 1 ? items[0].id : nil)
        approvalPreview.show(relativeTo: notch.content.bounds, of: notch.content, preferredEdge: .minY)
    }

    @objc private func selectApproval(_ sender: NSButton) {
        let items = currentApprovals
        guard let id = sender.identifier?.rawValue, items.contains(where: { $0.id == id }) else {
            updateNotch()
            return
        }
        renderApprovals(items, selected: id)
    }

    @objc private func backToApprovals() {
        let items = currentApprovals
        if items.isEmpty { approvalPreview.close() }
        else { renderApprovals(items, selected: nil) }
    }

    private func renderApprovals(_ items: [NeedsYouItem], selected: String?) {
        previewedApprovalID = selected
        displayedApprovals = items
        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 12
        stack.wantsLayer = true
        stack.appearance = NSAppearance(named: .darkAqua)
        stack.layer?.backgroundColor = IslandStyle.base.cgColor
        stack.edgeInsets = NSEdgeInsets(top: 14, left: 16, bottom: 14, right: 16)
        let selectedItem = items.first { $0.id == selected }
        let title = NSTextField(wrappingLabelWithString: selectedItem?.title ?? "待审批事项")
        title.font = .systemFont(ofSize: 17, weight: .semibold)
        title.textColor = IslandStyle.ink
        if selectedItem == nil {
            let count = NSTextField(labelWithString: "\(items.count) 项")
            count.font = .monospacedDigitSystemFont(ofSize: 12, weight: .medium)
            count.textColor = .systemOrange
            let header = NSStackView(views: [title, NSView(), count])
            header.alignment = .firstBaseline
            header.widthAnchor.constraint(equalToConstant: 280).isActive = true
            stack.addArrangedSubview(header)
        } else {
            stack.addArrangedSubview(title)
        }
        func navigationButton(_ title: String, symbol: String, action: Selector) -> NSButton {
            let button = NSButton(title: title, target: self, action: action)
            button.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
            button.imagePosition = .imageLeading
            button.isBordered = false
            button.font = .systemFont(ofSize: 12, weight: .medium)
            button.contentTintColor = IslandStyle.secondary
            return button
        }
        if let item = selectedItem {
            stack.addArrangedSubview(NSTextField(wrappingLabelWithString: item.summary))
            if items.count > 1 {
                stack.addArrangedSubview(navigationButton("返回事项列表", symbol: "chevron.backward", action: #selector(backToApprovals)))
            }
        } else {
            let rows = NSStackView()
            rows.orientation = .vertical
            rows.alignment = .leading
            rows.spacing = 4
            for item in items {
                let button = IslandApprovalRow(title: item.title, target: self, action: #selector(selectApproval(_:)))
                button.isBordered = false
                button.project = item.project
                button.setAccessibilityHelp(item.project.isEmpty ? item.title : item.project + "，" + item.title)
                button.heightAnchor.constraint(equalToConstant: 48).isActive = true
                button.identifier = NSUserInterfaceItemIdentifier(item.id)
                button.toolTip = item.title
                button.lineBreakMode = .byTruncatingTail
                button.widthAnchor.constraint(equalToConstant: 272).isActive = true
                rows.addArrangedSubview(button)
            }
            let scroll = NSScrollView()
            scroll.hasVerticalScroller = true
            scroll.drawsBackground = false
            scroll.documentView = rows
            rows.frame.size = rows.fittingSize
            scroll.widthAnchor.constraint(equalToConstant: 288).isActive = true
            scroll.heightAnchor.constraint(equalToConstant: min(260, rows.frame.height)).isActive = true
            stack.addArrangedSubview(scroll)
            scroll.contentView.scroll(to: NSPoint(x: 0, y: max(0, rows.frame.height - 260)))
        }
        stack.addArrangedSubview(navigationButton("打开码伴总览", symbol: "rectangle.grid.2x2", action: #selector(openOverview)))
        stack.widthAnchor.constraint(equalToConstant: 320).isActive = true
        let controller = NSViewController()
        controller.view = stack
        approvalPreview.contentViewController = controller
        approvalPreview.contentSize = stack.fittingSize
    }

    @objc private func openOverview() {
        approvalPreview.performClose(nil)
        revealQuota()
    }

    func popoverDidClose(_ notification: Notification) {
        if notification.object as? NSPopover === approvalPreview { previewedApprovalID = nil }
        if let notch = activeIsland, notch.panel.isVisible && !notch.containsPointer {
            notch.setExpanded(false)
        }
    }

    private func refresh() {
        if !settingsModel.quotaRefreshing { settingsModel.quotaRefreshing = true }
        refreshNeedsYou()
        if !dailyLoading {
            dailyLoading = true
            DispatchQueue.global(qos: .utility).async {
                let daily = self.dailyReader.read()
                DispatchQueue.main.async {
                    self.dailyLoading = false
                    self.latestDailyTokens = daily
                    if var snapshot = self.latestSnapshot {
                        snapshot.dailyTokens = daily
                        self.latestSnapshot = snapshot
                        self.updatePanel(snapshot)
                    }
                }
            }
        }
        if !deepSeekLoading {
            deepSeekLoading = true
            deepSeekReader.read { [weak self] balance, error in
                DispatchQueue.main.async {
                    guard let self else { return }
                    self.deepSeekLoading = false
                    self.settingsModel.quotaRefreshing = self.accountLoading
                    self.deepSeekBalance = balance
                    self.deepSeekError = error
                    self.deepSeekUpdatedAt = balance == nil ? nil : Date()
                    if let snapshot = self.latestSnapshot {
                        self.updateIslandAndWidget(snapshot)
                        self.updatePanel(snapshot)
                    }
                }
            }
        }
        guard !accountLoading else { return }
        accountLoading = true
        DispatchQueue.global(qos: .utility).async {
            let threadUsage = self.reader.read()
            let account = self.accountReader.read()
            let snapshot = AppSnapshot(
                accountUsage: account.0,
                threadUsage: threadUsage,
                checkedAt: Date(),
                nextRefreshAt: Date().addingTimeInterval(60),
                accountError: account.1
            )
            DispatchQueue.main.async {
                var snapshot = snapshot
                self.accountLoading = false
                self.settingsModel.quotaRefreshing = self.deepSeekLoading
                snapshot.dailyTokens = self.latestDailyTokens
                self.latestSnapshot = snapshot
                self.updateIslandAndWidget(snapshot)
                self.updatePanel(snapshot)
            }
        }
    }

    private func refreshNeedsYou() {
        guard !readingNeedsYou else { return }
        readingNeedsYou = true
        DispatchQueue.global(qos: .utility).async {
            let result = self.needsYouReader.read()
            DispatchQueue.main.async {
                self.readingNeedsYou = false
                self.needsYouSnapshot = result.0
                self.needsYouError = result.1
                // Task polling does not change any fields of the quota widget.
                self.updateNotch()
                for island in self.islands.values {
                    island.quota.updateTasks(result.0, error: result.1)
                }
            }
        }
    }

    private func updateIslandAndWidget(_ snapshot: AppSnapshot) {
        updateNotch()
        #if WIDGET_SUPPORT
        let widget = WidgetSnapshot(updatedAt: Date(), codexUpdatedAt: snapshot.accountUsage?.lastSuccessAt,
            plan: snapshot.accountUsage?.planLabel ?? "Codex",
            windows: snapshot.accountUsage?.windows.map { .init(label: $0.windowLabel == "5小时" ? "5h" : ($0.windowLabel == "1周" ? "周" : $0.windowLabel), remaining: $0.remainingPercent, resetsAt: $0.resetsAt) } ?? [],
            balances: deepSeekBalance?.balance_infos.map { .init(currency: $0.currency, amount: $0.display) } ?? [],
            codexError: snapshot.accountError, balanceError: deepSeekError,
            resetCredits: snapshot.accountUsage?.resetCredits.map { .init(availableCount: $0.availableCount, expirations: $0.expirations.sorted()) }, recentTokens: snapshot.threadUsage.totalRecentTokens)
        // Serialize writes in snapshot order without blocking the animation clock.
        widgetWrites.async {
            let errorMessage: String?
            do {
                try WidgetSnapshotStore.write(widget)
                errorMessage = nil
                WidgetCenter.shared.reloadAllTimelines()
            } catch {
                errorMessage = "小组件同步失败，请检查共享容器与签名"
            }
            DispatchQueue.main.async {
                guard self.widgetError != errorMessage else { return }
                self.widgetError = errorMessage
                if let latest = self.latestSnapshot { self.updatePanel(latest) }
            }
        }
        #endif
    }

    private func syncPicker(_ picker: NSPopUpButton) {
        picker.menu = displayPicker.menu?.copy() as? NSMenu
        for item in picker.itemArray {
            item.image = NSImage(systemSymbolName: "display", accessibilityDescription: nil)?
                .withSymbolConfiguration(.init(pointSize: 11, weight: .medium))
        }
        picker.selectItem(at: displayPicker.indexOfSelectedItem)
    }

    private func configureQuota(for island: MacNotch) {
        let controller = island.quota
        controller.setActions([
            ("刷新", { [weak self] in self?.manualRefresh() }),
            ("添加小组件", { [weak self, weak island] in island?.setExpanded(false); self?.showWidgetHelp() }),
            ("手机与手表", { [weak self, weak island] in island?.setExpanded(false); self?.showMobileHelp() }),
            ("关于码伴", { [weak self, weak island] in island?.setExpanded(false); self?.showAbout() }),
            ("回到顶部", { [weak controller] in controller?.scrollToTop() }),
            ("退出", { [weak self] in self?.quit() })
        ])
        let picker = controller.displayPicker
        picker.target = self
        picker.action = #selector(changeIslandDisplay(_:))
        syncPicker(picker)
        let now = Date()
        let initial = latestSnapshot ?? AppSnapshot(accountUsage: nil, threadUsage: UsageSnapshot(current: nil, recent: [], totalRecentTokens: 0, checkedAt: now, error: nil), checkedAt: now, nextRefreshAt: now, accountError: "正在读取")
        updateQuota(controller, snapshot: initial)
    }

    private func updatePanel(_ snapshot: AppSnapshot) {
        for island in islands.values { updateQuota(island.quota, snapshot: snapshot) }
    }

    private func updateQuota(_ controller: QuotaPanelController, snapshot: AppSnapshot) {
        controller.update(QuotaDashboardView(
            snapshot: snapshot,
            balance: deepSeekBalance,
            error: deepSeekError,
            date: deepSeekUpdatedAt,
            widgetError: widgetError,
            needsYou: needsYouSnapshot,
            needsYouError: needsYouError
        ))
    }

    private func revealQuota() {
        guard let notch = activeIsland, notch.panel.isVisible else { openOverviewWhenVisible = true; return }
        notch.showQuota()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        refresh()
        revealQuota()
        return false
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        guard urls.contains(where: { $0.scheme == "codexusagebar" && $0.host == "refresh" }) else { return }
        refresh()
        revealQuota()
    }

    @objc private func showWidgetHelp() {
        let alert = NSAlert()
        alert.messageText = "添加码伴余额小组件"
        alert.informativeText = "在桌面右键选择‘编辑小组件’，搜索‘码伴’，选择小号、中号或大号并添加。\n\n码伴运行时每 60 秒同步数据；小组件的实际刷新由 macOS 调度。点击小组件可打开本应用并请求同步。"
        alert.addButton(withTitle: "知道了")
        alert.runModal()
    }

    @objc private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "码伴 · CodeCompanion Mac"
        alert.informativeText = "灵动岛与桌面小组件显示 Codex 额度、DeepSeek 余额和可用重置券。Mac 可独立使用；iPhone 与 Apple Watch 为可选扩展。\n\n余额查询不会调用付费生成模型。DeepSeek 优先复用码伴本地密钥配置。桌面摘要不等于手机服务已部署，连接手机仍需按说明配置。"
        alert.addButton(withTitle: "知道了")
        alert.runModal()
    }

    @objc private func showMobileHelp() {
        NSWorkspace.shared.open(URL(string: "https://github.com/keeencra/codex-quota-watch-plus/blob/main/docs/setup.md")!)
    }

    @objc private func manualRefresh() {
        refresh()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }




}

let app = NSApplication.shared
#if WIDGET_SUPPORT
if CommandLine.arguments.contains("--widget-status") {
    WidgetCenter.shared.getCurrentConfigurations { result in
        switch result {
        case .success(let widgets):
            print("Configured Codex widgets: \(widgets.filter { $0.kind == WidgetSnapshotStore.kind }.count)")
        case .failure(let error): print("Widget configuration query failed: \(error)")
        }
        exit(0)
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 15) { exit(1) }
    app.run()
}
#endif
let delegate = AppDelegate()
app.delegate = delegate
app.run()
