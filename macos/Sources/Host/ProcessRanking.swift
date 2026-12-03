import AppKit

struct ProcessRanking {
    struct Entry {
        let name: String
        let cpu: Double
        let residentKB: Int64
        var icon: NSImage?
    }
    var cpu: [Entry] = []
    var memory: [Entry] = []

    private static let icons: NSCache<NSString, NSImage> = {
        let cache = NSCache<NSString, NSImage>()
        cache.countLimit = 48
        return cache
    }()

    static func read() -> Self {
        let task = Process(), pipe = Pipe()
        task.executableURL = URL(fileURLWithPath: "/bin/ps")
        task.arguments = ["-ww", "-axo", "pcpu=,rss=,comm="]
        task.environment = ["LC_ALL": "C"]
        task.standardOutput = pipe
        task.standardError = FileHandle.nullDevice
        do { try task.run() } catch { return Self() }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        task.waitUntilExit()
        guard task.terminationStatus == 0 else { return Self() }
        let entries = String(decoding: data, as: UTF8.self).split(separator: "\n").compactMap { line -> (entry: Entry, path: String)? in
            let parts = line.split(maxSplits: 2, whereSeparator: { $0.isWhitespace })
            guard parts.count == 3, let cpu = Double(parts[0]), let kb = Int64(parts[1]) else { return nil }
            let path = String(parts[2])
            return (Entry(name: (path as NSString).lastPathComponent, cpu: cpu, residentKB: kb), path)
        }
        // Resolve only ranked app bundles, off the drawing thread. Helpers share their parent icon.
        func decorated(_ row: (entry: Entry, path: String)) -> Entry {
            var entry = row.entry
            if row.path.hasPrefix("/"), let suffix = row.path.range(of: ".app/") {
                let path = String(row.path[..<suffix.lowerBound]) + ".app"
                let key = path as NSString
                if let icon = icons.object(forKey: key) {
                    entry.icon = icon
                } else {
                    let icon = NSWorkspace.shared.icon(forFile: path)
                    icons.setObject(icon, forKey: key)
                    entry.icon = icon
                }
            }
            return entry
        }
        return Self(cpu: entries.sorted { $0.entry.cpu > $1.entry.cpu }.prefix(4).map(decorated),
                    memory: entries.sorted { $0.entry.residentKB > $1.entry.residentKB }.prefix(4).map(decorated))
    }
}
