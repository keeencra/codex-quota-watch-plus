import XCTest
@testable import QuotaShared

final class WatchTaskStatusTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func sample(_ state: NeedsYouState, _ count: Int, offset: TimeInterval = 0) -> WatchTaskStatus? {
        let date = ISO8601DateFormatter().string(from: now.addingTimeInterval(offset))
        let snapshot = NeedsYouSnapshot(state: state, count: count, approvalCount: 0, inputCount: 0,
                                        attentionCount: 0, runningCount: 0, updatedAt: date, items: [])
        return WatchTaskStatus(snapshot, now: now)
    }

    func testIdleIsDifferentFromMissingAndExpiredData() throws {
        let idle = try XCTUnwrap(sample(.idle, 0))
        XCTAssertEqual(idle.label, "当前空闲")
        XCTAssertTrue(idle.isCurrent(at: now))
        XCTAssertFalse(idle.isCurrent(at: now.addingTimeInterval(60)))
        XCTAssertNil(WatchTaskStatus(nil, now: now))
        XCTAssertNil(sample(.running, 0))
        XCTAssertNil(sample(.idle, 3))
        XCTAssertNil(sample(.needsYou, 1, offset: 31))
    }

    func testHapticOnlyOnFreshTransitionToNeedsYou() throws {
        let direct = try XCTUnwrap(sample(.needsYou, 1))
        let running = sample(.running, 1, offset: -1)
        XCTAssertTrue(direct.shouldNotify(after: running, now: now))
        XCTAssertFalse(direct.shouldNotify(after: sample(.running, 1, offset: -61), now: now))
        XCTAssertFalse(direct.shouldNotify(after: sample(.running, 1, offset: 1), now: now))
        XCTAssertFalse(direct.shouldNotify(after: nil, now: now))
        XCTAssertFalse(direct.shouldNotify(after: sample(.needsYou, 1, offset: -1), now: now))
        XCTAssertFalse(direct.shouldNotify(after: running, now: direct.expiresAt))
        XCTAssertFalse(try XCTUnwrap(sample(.attention, 1)).shouldNotify(after: running, now: now))
    }
}
