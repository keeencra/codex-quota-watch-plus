import Foundation

public final class UsageClient {
    public static let watchRequestTimeoutSeconds: TimeInterval = 20

    public init() {}

    public func configureBark(macAgentBaseURL: String, token: String, address: String) async throws {
        guard var components = URLComponents(string: macAgentBaseURL.trimmingCharacters(in: .whitespacesAndNewlines)),
              components.scheme == "https", components.host != nil,
              components.user == nil, components.password == nil else {
            throw UsageClientError.invalidURL
        }
        guard !token.isEmpty else { throw UsageClientError.emptyToken }
        components.path = "/notifications/bark"
        components.query = nil
        components.fragment = nil
        guard let url = components.url else { throw UsageClientError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.setValue(token, forHTTPHeaderField: "x-watch-token")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(["address": address])
        let (_, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw UsageClientError.badResponse((response as? HTTPURLResponse)?.statusCode ?? 0)
        }
    }

    public static func watchURL(macAgentBaseURL: String, forceRefresh: Bool = true) -> URL? {
        var base = macAgentBaseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        if base.hasSuffix("/") { base.removeLast() }
        guard var components = URLComponents(string: base + "/watch") else { return nil }
        if forceRefresh {
            components.queryItems = (components.queryItems ?? []) + [URLQueryItem(name: "force", value: "1")]
        }
        return components.url
    }

    public func fetchCompact(
        macAgentBaseURL: String,
        token: String?,
        timeoutSeconds: TimeInterval = watchRequestTimeoutSeconds,
        forceRefresh: Bool = true
    ) async throws -> WatchSnapshot {
        guard let url = Self.watchURL(macAgentBaseURL: macAgentBaseURL, forceRefresh: forceRefresh) else {
            throw UsageClientError.invalidURL
        }
        guard let token, !token.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw UsageClientError.emptyToken
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = timeoutSeconds
        request.setValue(token, forHTTPHeaderField: "x-watch-token")
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch let error as URLError {
            throw UsageClientError.network(error.localizedDescription, code: error.errorCode)
        } catch {
            throw UsageClientError.network(error.localizedDescription, code: nil)
        }
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw UsageClientError.badResponse(http.statusCode)
        }
        do {
            return try JSONDecoder().decode(WatchSnapshot.self, from: data)
        } catch {
            throw UsageClientError.invalidPayload(error.localizedDescription)
        }
    }
}

/// Fetches independently of the iPhone foreground lifecycle, preserving the last
/// successful snapshot (and its timestamp) when the network is unavailable.
public enum WidgetSnapshotFetcher {
    public struct Result {
        public let snapshot: WatchSnapshot?
        public let failed: Bool
    }

    public static func refresh(
        store: SharedUsageStore = .shared,
        fetch: () async throws -> WatchSnapshot
    ) async -> Result {
        do {
            let snapshot = try await fetch()
            store.save(snapshot)
            return Result(snapshot: snapshot, failed: false)
        } catch {
            return Result(snapshot: store.loadOptional(), failed: true)
        }
    }
}

private final class ApprovalNoRedirect: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        completionHandler(nil)
    }
}

public enum ApprovalClient {
    private static func isConversationPath(_ path: String) -> Bool {
        path.range(of: "^/tasks/[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}/(replies|messages(/[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12})?)$", options: .regularExpression) != nil
    }
    private static func isReviewPath(_ path: String) -> Bool {
        let parts = path.components(separatedBy: "/")
        return parts.count == 6 && parts[0].isEmpty && parts[1] == "tasks" && UUID(uuidString: parts[2]) != nil && parts[3] == "turns" && UUID(uuidString: parts[4]) != nil && parts[5] == "review"
    }

    static func review(base: String, token: String, id: String, turn: String) async throws -> TurnReview {
        let path = "/tasks/" + id + "/turns/" + turn + "/review"
        guard isReviewPath(path) else { throw UsageClientError.invalidURL }
        let result = try JSONDecoder().decode(TurnReview.self, from: await send(base: base, token: token, path: path))
        guard result.threadID == id, result.turnID == turn else { throw UsageClientError.badResponse(409) }
        return result
    }
    public static func replies(base: String, token: String, id: String) async throws -> ConversationReplies {
        let path = "/tasks/" + id + "/replies"
        guard isConversationPath(path) else { throw UsageClientError.invalidURL }
        let result = try JSONDecoder().decode(ConversationReplies.self, from: await send(base: base, token: token, path: path))
        guard result.threadID == id else { throw UsageClientError.badResponse(409) }
        return result
    }

    public static func sendMessage(base: String, token: String, id: String, requestID: String, text: String) async throws -> ConversationReceipt {
        let path = "/tasks/" + id + "/messages"
        guard isConversationPath(path), UUID(uuidString: requestID) != nil else { throw UsageClientError.invalidURL }
        let result = try JSONDecoder().decode(ConversationReceipt.self, from: await send(base: base, token: token, path: path, body: ["request_id": requestID, "text": text]))
        guard result.threadID == id, result.requestID == requestID else { throw UsageClientError.badResponse(409) }
        return result
    }
    public static func messageStatus(base: String, token: String, id: String, requestID: String) async throws -> ConversationReceipt {
        let path = "/tasks/" + id + "/messages/" + requestID
        guard isConversationPath(path) else { throw UsageClientError.invalidURL }
        let result = try JSONDecoder().decode(ConversationReceipt.self, from: await send(base: base, token: token, path: path))
        guard result.threadID == id, result.requestID == requestID else { throw UsageClientError.badResponse(409) }
        return result
    }
    public static func endpoint(base: String, path: String) -> URL? {
        guard var parts = URLComponents(string: base.trimmingCharacters(in: .whitespacesAndNewlines)),
              parts.scheme == "https", let host = parts.host, !host.isEmpty,
              parts.user == nil, parts.password == nil,
              (path.hasPrefix("/approvals") || path == "/tasks" || isConversationPath(path) || isReviewPath(path) || path == "/antigravity" || path == "/mac-status") else { return nil }
        parts.path = path
        parts.query = nil
        parts.fragment = nil
        return parts.url
    }

    private static func send(base: String, token: String, path: String, body: [String: String]? = nil) async throws -> Data {
        guard let url = endpoint(base: base, path: path) else { throw UsageClientError.invalidURL }
        guard !token.isEmpty else { throw UsageClientError.emptyToken }
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 12)
        request.setValue(token, forHTTPHeaderField: "x-watch-token")
        if let body {
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)
        }
        let session = URLSession(configuration: .ephemeral, delegate: ApprovalNoRedirect(), delegateQueue: nil)
        defer { session.finishTasksAndInvalidate() }
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw UsageClientError.badResponse((response as? HTTPURLResponse)?.statusCode ?? 0)
        }
        return data
    }

    public static func list(base: String, token: String) async throws -> RemoteApprovalList {
        try JSONDecoder().decode(RemoteApprovalList.self, from: await send(base: base, token: token, path: "/approvals"))
    }
    public static func antigravity(base: String, token: String) async throws -> AntigravitySnapshot {
        try JSONDecoder().decode(AntigravitySnapshot.self, from: await send(base: base, token: token, path: "/antigravity"))
    }
    public static func tasks(base: String, token: String) async throws -> TaskDashboardSnapshot {
        try JSONDecoder().decode(TaskDashboardSnapshot.self, from: await send(base: base, token: token, path: "/tasks"))
    }
    static func macStatus(base: String, token: String) async throws -> MacStatus {
        try JSONDecoder().decode(MacStatus.self, from: await send(base: base, token: token, path: "/mac-status"))
    }
    public static func status(base: String, token: String, id: String) async throws -> RemoteApproval {
        guard id.range(of: "^[A-Za-z0-9_-]{32}$", options: .regularExpression) != nil else { throw UsageClientError.invalidURL }
        return try JSONDecoder().decode(RemoteApproval.self, from: await send(base: base, token: token, path: "/approvals/" + id))
    }
    public static func decide(base: String, token: String, request: RemoteApproval, allow: Bool) async throws {
        guard request.canDecide(), request.id.range(of: "^[A-Za-z0-9_-]{32}$", options: .regularExpression) != nil else { throw UsageClientError.badResponse(409) }
        _ = try await send(base: base, token: token, path: "/approvals/" + request.id + "/decision", body: [
            "nonce": request.nonce, "fingerprint": request.fingerprint, "decision": allow ? "allow" : "deny"
        ])
    }
}

#if canImport(SwiftUI)
import SwiftUI

#if os(watchOS)
private struct WatchReturnButtonModifier: ViewModifier {
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .accessibilityLabel("返回上一页")
                }
            }
    }
}
#endif

extension View {
    @ViewBuilder
    func watchReturnButton(enabled: Bool = true) -> some View {
        #if os(watchOS)
        if enabled {
            modifier(WatchReturnButtonModifier())
        } else {
            self
        }
        #else
        self
        #endif
    }
}

public struct ApprovalInboxView: View {
    let base: String
    let token: String
    @State private var requests: [RemoteApproval] = []
    @State private var message = "正在连接 Mac…"
    @State private var loading = false

    public init(base: String, token: String) { self.base = base; self.token = token }

    public var body: some View {
        List {
            Section {
                Label("逐项确认", systemImage: "checkmark.shield")
                    .font(.headline).foregroundStyle(.orange)
                Text("只批准你正在查看的这一次操作。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if requests.isEmpty {
                Text(message).font(.callout)
            }
            ForEach(requests) { request in
                NavigationLink {
                    ApprovalDetailView(base: base, token: token, initial: request)
                } label: {
                    #if os(iOS) || os(watchOS)
                    HStack(spacing: 12) {
                        CompanionSymbol(name: "hand.raised.fill", tint: CompanionPalette.amber)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(request.project).font(.headline)
                            Text(request.tool).font(.subheadline.monospaced()).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 5)
                    #else
                    VStack(alignment: .leading, spacing: 5) {
                        Text(request.project).font(.headline)
                        Label(request.tool, systemImage: "hand.raised.fill")
                            .font(.caption).foregroundStyle(.orange)
                        Text("查看操作详情").font(.caption2).foregroundStyle(.secondary)
                    }
                    #endif
                }
            }
            Button("刷新") { Task { await refresh() } }.disabled(loading)
            Text("Bark 提醒后，请打开本页。未出现在这里的授权或提问，请在 Mac 处理。")
                .font(.caption2).foregroundStyle(.secondary)
        }
        .companionListSurface()
        .navigationTitle("待审批")
        .watchReturnButton()
        .task {
            while !Task.isCancelled {
                await refresh()
                do { try await Task.sleep(nanoseconds: 5_000_000_000) } catch { return }
            }
        }
    }

    @MainActor private func refresh() async {
        guard !loading else { return }
        loading = true
        defer { loading = false }
        do {
            let result = try await ApprovalClient.list(base: base, token: token)
            requests = result.requests
            message = result.enabled ? "当前没有待审批操作" : "Mac 尚未启用远程审批"
        } catch {
            requests = []
            message = "连接失败，请检查网络后刷新。"
        }
    }
}

private struct ApprovalDetailView: View {
    let base: String
    let token: String
    let initial: RemoteApproval
    @State private var current: RemoteApproval?
    @State private var busy = false
    @State private var confirmation = false
    @State private var message: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                #if os(iOS) || os(watchOS)
                HStack(spacing: 12) {
                    CompanionSymbol(name: "hand.raised.fill", tint: CompanionPalette.amber)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(initial.project).font(.title3.bold())
                        Text(initial.tool).font(.subheadline.monospaced()).foregroundStyle(.secondary)
                    }
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("操作详情").font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
                    Text(initial.details)
                        #if os(iOS)
                        .font(.callout.monospaced()).textSelection(.enabled)
                        #else
                        .font(.caption.monospaced())
                        #endif
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding().frame(maxWidth: .infinity, alignment: .leading)
                .islandSurface(CompanionPalette.amber)
                #else
                Text(initial.project).font(.headline)
                Label(initial.tool, systemImage: "terminal").font(.subheadline)
                Text("操作详情").font(.caption).foregroundStyle(.secondary)
                Text(initial.details).font(.system(.caption, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                #endif
                if let current {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(current.statusLabel(at: context.date)).font(.footnote).foregroundStyle(.orange)
                        if current.canDecide(at: context.date) {
                            Text("剩余 \(max(0, Int(current.expires - context.date.timeIntervalSince1970))) 秒")
                                .font(.caption).monospacedDigit()
                            #if os(iOS) || os(watchOS)
                            Button { confirmation = true } label: {
                                Label("批准本次", systemImage: "checkmark").foregroundStyle(CompanionPalette.base)
                                    .frame(maxWidth: .infinity, minHeight: 36)
                            }
                            .buttonStyle(.borderedProminent).tint(CompanionPalette.mint).disabled(busy)
                            Button(role: .destructive) { Task { await decide(false) } } label: {
                                Text("拒绝本次").frame(maxWidth: .infinity, minHeight: 36)
                            }
                            .buttonStyle(.bordered).tint(CompanionPalette.destructive).disabled(busy)
                            #else
                            Button("批准本次") { confirmation = true }
                                .buttonStyle(.borderedProminent).tint(.green).disabled(busy)
                            Button("拒绝本次", role: .destructive) { Task { await decide(false) } }
                                .buttonStyle(.bordered).disabled(busy)
                            #endif
                        }
                    }
                }
                if let message { Text(message).font(.caption).foregroundStyle(.secondary) }
                Button("核对最新状态") { Task { await refresh() } }.disabled(busy)
                Text("决定交回 Codex 后，仍由 Codex 检查其他规则并执行。")
                    .font(.caption2).foregroundStyle(.secondary)
            }
            #if os(watchOS)
            .padding(.horizontal, 4).padding(.bottom, 12)
            #else
            .padding()
            #endif
        }
        #if os(iOS) || os(watchOS)
        .background(CompanionPalette.base)
        #endif
        .navigationTitle("确认操作")
        .watchReturnButton()
        .confirmationDialog("允许上方完整操作执行一次？", isPresented: $confirmation, titleVisibility: .visible) {
            Button("确认批准本次") { Task { await decide(true) } }
            Button("取消", role: .cancel) {}
        }
        .task(id: confirmation ? current?.expires : nil) {
            guard confirmation else { return }
            if let current, current.canDecide() {
                let remaining = current.expires - Date().timeIntervalSince1970
                do { try await Task.sleep(for: .seconds(max(0, remaining))) }
                catch { return }
            }
            confirmation = false
        }
        .task { await refresh() }
    }

    @MainActor private func refresh() async {
        do {
            let result = try await ApprovalClient.status(base: base, token: token, id: initial.id)
            guard result.fingerprint == initial.fingerprint else { current = nil; message = "请求已变化，请返回列表重新查看。"; return }
            current = result
        } catch { current = nil; message = "无法核对请求，请连接后重试。" }
    }

    @MainActor private func decide(_ allow: Bool) async {
        guard !busy, let request = current, request.canDecide() else { return }
        busy = true
        defer { busy = false }
        do {
            try await ApprovalClient.decide(base: base, token: token, request: request, allow: allow)
            current = nil
            message = "决定已提交，正在核对 Mac 回执…"
            for _ in 0..<8 {
                let result = try await ApprovalClient.status(base: base, token: token, id: request.id)
                current = result
                if result.status != "submitted" { message = nil; return }
                try await Task.sleep(nanoseconds: 500_000_000)
            }
            message = "尚未确认 Mac 已接收，请核对最新状态。"
        } catch {
            current = nil
            message = "尚不能确认结果，请核对最新状态；不会自动重发批准。"
        }
    }
}
#endif

#if canImport(SwiftUI)
/// Same read-only surface on phone and watch; demo never enters shared caches.
public struct AntigravityStatusView: View {
    let base: String
    let token: String
    @State private var snapshot: AntigravitySnapshot?
    @State private var demo = false
    @State private var loading = false
    @State private var message = "尚未读取"

    public init(base: String, token: String, demo: Bool = false) {
        self.base = base; self.token = token; self._demo = State(initialValue: demo)
    }

    public var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                #if os(watchOS)
                Text(demo ? "演示数据 · 全部虚构" : "实验性 · 只读状态")
                    .font(.caption2).foregroundStyle(.orange)
                #else
                Text(demo ? "离线演示 · 全部数据虚构" : "实验性 · Antigravity CLI")
                    .font(.headline).foregroundStyle(.orange)
                Text("模型额度与最近会话状态。真实环境尚待验收；不提供现金余额、回复或远程审批。")
                    .font(.caption)
                #endif
                Toggle("离线演示", isOn: $demo)
                }
            }
            if demo {
                sessions(AntigravitySnapshot.demo().sessions)
            } else if let snapshot, !snapshot.sessions.isEmpty {
                sessions(snapshot.sessions)
            } else {
                Text(message).font(.callout)
            }
            if !demo {
                Button(loading ? "读取中…" : "刷新状态") { Task { await refresh() } }
                    .disabled(loading)
                Text("刷新读取 Mac 最近收到的状态，不会向 Google 查询新额度。超过 15 分钟未更新会标记过期。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("任务操作") {
                Text("等待确认时，请回到 Antigravity。码伴暂不发送回复、批准或拒绝，也不发送 Antigravity 的 Bark 提醒。")
                    .font(.caption)
                #if os(iOS)
                Link("打开官方远程控制网页", destination: URL(string: "https://antigravity.google.com")!)
                Text("需另行登录并在 Antigravity 启用远程控制；与码伴的配对无关。")
                    .font(.caption).foregroundStyle(.secondary)
                #endif
            }
        }
        .navigationTitle("Antigravity")
        .watchReturnButton()
        .task(id: demo) { await refresh() }
        .refreshable { if !demo { await refresh() } }
    }

    @ViewBuilder private func sessions(_ rows: [AntigravitySession]) -> some View {
        ForEach(Array(rows.enumerated()), id: \.element.id) { index, session in
            Section("会话 \(index + 1)") {
                VStack(alignment: .leading, spacing: 8) {
                Text(session.model.isEmpty ? "模型未知" : session.model).font(.headline)
                TimelineView(.periodic(from: .now, by: 30)) { context in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(session.stateLabel(at: context.date)).font(.caption)
                            .foregroundStyle(session.isStale(at: context.date) ? Color.secondary : Color.primary)
                        ForEach(Array(session.quotas.enumerated()), id: \.offset) { _, quota in
                            VStack(alignment: .leading, spacing: 3) {
                                Text(quota.name).font(.caption)
                                Text("\(session.isStale(at: context.date) ? "上次剩余" : "剩余") \(quota.percentLabel)")
                                    .font(.headline).monospacedDigit()
                                if let date = quota.resetDate {
                                    Text("重置：\(date.formatted(date: .abbreviated, time: .shortened))")
                                        .font(.caption2)
                                }
                            }
                        }
                    }
                }
                if session.quotas.isEmpty { Text("未提供模型额度").font(.caption) }
                Text(Date(timeIntervalSince1970: session.observedAt), style: .relative)
                    .font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
    }

    @MainActor private func refresh() async {
        guard !loading, !demo else { return }
        loading = true
        defer { loading = false }
        do {
            let result = try await ApprovalClient.antigravity(base: base, token: token)
            snapshot = result
            message = result.status == "unavailable" ? "Mac 无法读取接入数据，请检查本地采集配置。" :
                "尚未连接 Antigravity CLI。请在 Mac 配置状态采集，也可以先开启离线演示。"
        } catch {
            snapshot = nil
            message = "连接失败或 Mac 服务尚未更新。请检查码伴配对；离线演示仍可使用。"
        }
    }
}
#endif
