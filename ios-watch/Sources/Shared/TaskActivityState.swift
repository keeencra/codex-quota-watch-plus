import Foundation

// No task identifiers, titles or content leave the dashboard.
struct TaskActivityState: Codable, Hashable {
    let state: NeedsYouState
    let count: Int
    let sampledAt: Date? // Absent in activities started by the previous build.

    init?(_ snapshot: NeedsYouSnapshot) {
        guard snapshot.state != .idle, snapshot.count > 0 else { return nil }
        state = snapshot.state
        count = snapshot.count
        sampledAt = TaskTime.date(snapshot.updatedAt)
    }

    var label: String {
        switch state {
        case .needsYou: return "需要你处理"
        case .attention: return "需要查看"
        case .running: return "运行中"
        case .idle: return "当前空闲"
        }
    }
}

#if os(iOS)
import ActivityKit

struct TaskActivityAttributes: ActivityAttributes {
    typealias ContentState = TaskActivityState
}
#endif
