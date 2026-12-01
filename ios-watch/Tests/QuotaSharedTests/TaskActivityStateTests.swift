import XCTest
@testable import QuotaShared

final class TaskActivityStateTests: XCTestCase {
    private func snapshot(_ state: NeedsYouState, count: Int) -> NeedsYouSnapshot {
        NeedsYouSnapshot(state: state, count: count, approvalCount: 0, inputCount: 0,
                         attentionCount: 0, runningCount: 0, updatedAt: TaskTime.now(), items: [])
    }

    func testIdleAndEmptyStatusHaveNoLockScreenContent() {
        XCTAssertNil(TaskActivityState(snapshot(.idle, count: 0)))
        XCTAssertNil(TaskActivityState(snapshot(.running, count: 0)))
    }

    func testLockScreenPayloadContainsOnlyCategoryCountAndSampleTime() throws {
        let state = try XCTUnwrap(TaskActivityState(snapshot(.needsYou, count: 2)))
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as? [String: Any])
        XCTAssertEqual(Set(object.keys), ["state", "count", "sampledAt"])
        XCTAssertNotNil(state.sampledAt)
        let old = try JSONDecoder().decode(TaskActivityState.self, from: Data(#"{"state":"running","count":2}"#.utf8))
        XCTAssertNil(old.sampledAt)
        XCTAssertEqual(object["count"] as? Int, 2)
        XCTAssertEqual(object["state"] as? String, "needs_you")
    }
}
