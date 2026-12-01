import Foundation

/// Only these display values reach the Smart Stack timeline.
struct WatchTaskStatus: Equatable {
    static let widgetKind = "CodeCompanionWatchTasks"
    static let validity: TimeInterval = 60
    let state: NeedsYouState
    let count: Int
    let sampledAt: Date

    init?(_ snapshot: NeedsYouSnapshot?, now: Date) {
        guard let snapshot, let date = TaskTime.date(snapshot.updatedAt),
              date <= now.addingTimeInterval(30), snapshot.count >= 0,
              (snapshot.state == .idle) == (snapshot.count == 0) else { return nil }
        state = snapshot.state
        count = snapshot.count
        sampledAt = date
    }

    var expiresAt: Date { sampledAt.addingTimeInterval(Self.validity) }
    func isCurrent(at date: Date) -> Bool { date < expiresAt }

    var label: String {
        switch state {
        case .needsYou: return "需要你处理"
        case .attention: return "需要查看"
        case .running: return "运行中"
        case .idle: return "当前空闲"
        }
    }

    func shouldNotify(after previous: Self?, now: Date) -> Bool {
        guard let previous, previous.isCurrent(at: now), previous.sampledAt < sampledAt else { return false }
        return isCurrent(at: now) && previous.state != .needsYou && state == .needsYou
    }
}
