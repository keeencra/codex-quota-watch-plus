import Foundation

enum PerformanceChannel: String, CaseIterable {
    case cpu = "CPU"
    case gpu = "GPU"
    case memory = "内存"
}

struct PerformanceHistory {
    struct Reading {
        let time: TimeInterval
        let fractions: [PerformanceChannel: Double]
        let rates: [String: Double]
    }

    static let duration: TimeInterval = 60
    // Detail sampling is 2 s, and the compact ribbon samples every 4 s.
    static let maximumGap: TimeInterval = 6.5
    private(set) var readings: [Reading] = []

    mutating func record(_ rows: [MonitorMetric], at time: TimeInterval) {
        if let last = readings.last, time < last.time { readings.removeAll() }
        if readings.last?.time == time { readings.removeLast() }
        let start = time - Self.duration
        readings.removeAll { $0.time < start }
        var values: [PerformanceChannel: Double] = [:]
        var rates: [String: Double] = [:]
        for row in rows {
            if let rate = row.throughput, rate.isFinite, rate >= 0 { rates[row.id] = rate }
            if let channel = PerformanceChannel(rawValue: row.id), let value = row.fraction, (0...1).contains(value) {
                values[channel] = value
            }
        }
        readings.append(Reading(time: time, fractions: values, rates: rates))
    }

    struct Point {
        let time: TimeInterval
        let fraction: Double
    }

    func segments(for channel: PerformanceChannel, endingAt end: TimeInterval) -> [[Point]] {
        segments(endingAt: end) { $0.fractions[channel] }
    }

    func transferSegments(for id: String, endingAt end: TimeInterval) -> [[Point]] {
        let window = (end - Self.duration)...end
        let peak = readings.filter { window.contains($0.time) }.compactMap { $0.rates[id] }.max() ?? 0
        return segments(endingAt: end) { reading in reading.rates[id].map { $0 / max(peak, 1) } }
    }

    private func segments(endingAt end: TimeInterval, value: (Reading) -> Double?) -> [[Point]] {
        var segments: [[Point]] = []
        var last: TimeInterval?
        for reading in readings where (end - Self.duration...end).contains(reading.time) {
            guard let value = value(reading) else { last = nil; continue }
            if last.map({ reading.time - $0 > Self.maximumGap }) ?? true { segments.append([]) }
            segments[segments.count - 1].append(Point(time: reading.time, fraction: value))
            last = reading.time
        }
        return segments
    }
}
