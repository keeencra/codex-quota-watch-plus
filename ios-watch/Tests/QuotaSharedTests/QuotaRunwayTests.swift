import XCTest
@testable import QuotaShared

final class QuotaRunwayTests: XCTestCase {
    let observed = Date(timeIntervalSince1970: 1_800_000_000)

    func estimate(_ remaining: Double, window: String = "5h", untilReset: Double = 14400,
                  age: Double = 0, hasDate: Bool = true) -> QuotaRunway {
        var usage = ProviderUsage.placeholder(status: "ok")
        usage.quotaUpdatedAt = hasDate ? ISO8601DateFormatter().string(from: observed) : nil
        let bucket = QuotaBucket(remainingPercent: remaining, resetAt: observed.timeIntervalSince1970 + untilReset,
                                 window: window, status: "ok")
        return QuotaDisplayText.runway(bucket: bucket, provider: usage, now: observed.addingTimeInterval(age))
    }

    func testCycleAverageIsAnchoredToObservation() {
        XCTAssertEqual(estimate(50, age: 60), .runsOut(observed.addingTimeInterval(3600)))
        XCTAssertEqual(estimate(80), .lastsUntilReset)
        XCTAssertEqual(estimate(90, window: "7d", untilReset: 6 * 86400), .lastsUntilReset)
        XCTAssertEqual(estimate(0), .exhausted)
    }

    func testOldMissingAndInsufficientData() {
        XCTAssertEqual(estimate(50, age: 901), .needsRefresh)
        XCTAssertEqual(estimate(0, untilReset: 30, age: 45), .needsRefresh)
        XCTAssertEqual(estimate(1, age: 120), .needsRefresh)
        XCTAssertEqual(estimate(100), .measuring)
        XCTAssertEqual(estimate(98, untilReset: 17900), .measuring)
        XCTAssertEqual(estimate(50, untilReset: 18100), .insufficientData)
        XCTAssertEqual(estimate(50, window: "other"), .insufficientData)
        XCTAssertEqual(estimate(50, hasDate: false), .insufficientData)
    }
}
