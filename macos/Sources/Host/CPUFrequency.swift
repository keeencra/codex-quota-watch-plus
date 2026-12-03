import Foundation
import IOKit

/// Mean operating-state frequency across active core time during the last sampling interval.
/// Each hover session owns its own baseline. Called on the serial hardware sampler queue.
final class CPUFrequency {
    #if arch(arm64)
    private lazy var report = CoreFrequencyReport()
    #endif

    func read() -> String? {
        #if arch(arm64)
        guard let ghz = report?.activeGHz() else { return nil }
        return String(format: "%.2f GHz", ghz)
        #else
        return nil
        #endif
    }
}

#if arch(arm64)
private final class CoreFrequencyReport {
    // IOReport is optional. Resolve its read-only interfaces at runtime so an OS
    // without these symbols can still run the rest of the performance dashboard.
    private static let library = dlopen("/usr/lib/libIOReport.dylib", RTLD_LAZY | RTLD_LOCAL)
    private static func symbol<T>(_ name: String, _: T.Type) -> T? {
        guard let library, let pointer = dlsym(library, name) else { return nil }
        return unsafeBitCast(pointer, to: T.self)
    }

    typealias CopyGroup = @convention(c) (CFString, CFString, UInt64, UInt64, UInt64) -> Unmanaged<CFDictionary>?
    typealias Subscribe = @convention(c) (UnsafeRawPointer?, CFDictionary, UnsafeMutablePointer<Unmanaged<CFDictionary>?>, UInt64, CFTypeRef?) -> Unmanaged<CFTypeRef>?
    typealias Sample = @convention(c) (CFTypeRef, CFDictionary, CFTypeRef?) -> Unmanaged<CFDictionary>?
    typealias Delta = @convention(c) (CFDictionary, CFDictionary, CFTypeRef?) -> Unmanaged<CFDictionary>?
    typealias ChannelName = @convention(c) (CFDictionary) -> Unmanaged<CFString>?
    typealias StateCount = @convention(c) (CFDictionary) -> Int32
    typealias StateName = @convention(c) (CFDictionary, Int32) -> Unmanaged<CFString>?
    typealias Residency = @convention(c) (CFDictionary, Int32) -> Int64

    private let subscription: CFTypeRef
    private let channels: CFDictionary
    private let sample: Sample
    private let delta: Delta
    private let channelName: ChannelName
    private let stateCount: StateCount
    private let stateName: StateName
    private let residency: Residency
    private let tables: [String: [Double]]
    private var baseline: CFDictionary?
    private var baselineTime = 0.0

    init?() {
        guard let copyGroup = Self.symbol("IOReportCopyChannelsInGroup", CopyGroup.self),
              let subscribe = Self.symbol("IOReportCreateSubscription", Subscribe.self),
              let sample = Self.symbol("IOReportCreateSamples", Sample.self),
              let delta = Self.symbol("IOReportCreateSamplesDelta", Delta.self),
              let channelName = Self.symbol("IOReportChannelGetChannelName", ChannelName.self),
              let stateCount = Self.symbol("IOReportStateGetCount", StateCount.self),
              let stateName = Self.symbol("IOReportStateGetNameForIndex", StateName.self),
              let residency = Self.symbol("IOReportStateGetResidency", Residency.self),
              let tables = Self.frequencyTables(),
              let requested = copyGroup("CPU Stats" as CFString, "CPU Core Performance States" as CFString, 0, 0, 0)?.takeRetainedValue() else { return nil }
        var actual: Unmanaged<CFDictionary>?
        let subscription = subscribe(nil, requested, &actual, 0, nil)?.takeRetainedValue()
        guard let channels = actual?.takeRetainedValue(), let subscription else { return nil }
        self.channels = channels
        self.subscription = subscription
        self.tables = tables
        self.sample = sample
        self.delta = delta
        self.channelName = channelName
        self.stateCount = stateCount
        self.stateName = stateName
        self.residency = residency
    }

    private static func frequencyTables() -> [String: [Double]]? {
        let entry = IORegistryEntryFromPath(kIOMainPortDefault, "IODeviceTree:/arm-io/pmgr")
        guard entry != 0 else { return nil }
        defer { IOObjectRelease(entry) }

        var tables = [String: [Double]]()
        for (family, key) in [("ECPU", "voltage-states1-sram"), ("PCPU", "voltage-states5-sram")] {
            guard let data = IORegistryEntryCreateCFProperty(entry, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Data,
                  !data.isEmpty, data.count % 8 == 0 else { return nil }
            // Each record is a little-endian frequency/voltage pair. Older SoCs
            // use Hz and newer ones kHz. Accept only plausible, ordered GHz tables.
            let rates = data.withUnsafeBytes { bytes in
                stride(from: 0, to: bytes.count, by: 8).map {
                    Double(UInt32(littleEndian: bytes.loadUnaligned(fromByteOffset: $0, as: UInt32.self)))
                }
            }
            let divisor = rates[0] > 100_000_000 ? 1e9 : 1e6
            let ghz = rates.map { $0 / divisor }
            guard ghz.allSatisfy({ (0.1...10).contains($0) }),
                  zip(ghz, ghz.dropFirst()).allSatisfy({ $0 <= $1 }) else { return nil }
            tables[family] = ghz
        }
        return tables
    }

    func activeGHz() -> Double? {
        let now = ProcessInfo.processInfo.systemUptime
        let current = sample(subscription, channels, nil)?.takeRetainedValue()
        defer { baseline = current; baselineTime = now }
        guard let baseline, let current, now > baselineTime, now - baselineTime < 15,
              let diff = delta(baseline, current, nil)?.takeRetainedValue(),
              let entries = (diff as NSDictionary)["IOReportChannels"] as? [NSDictionary],
              entries.count == ProcessInfo.processInfo.processorCount else { return nil }

        var weightedGHz = 0.0, activeTime = 0.0
        for entry in entries {
            let channel = entry as CFDictionary
            guard let name = channelName(channel)?.takeUnretainedValue() as String?,
                  let table = tables[String(name.prefix(4))] else { return nil }
            let count = stateCount(channel)
            guard count > 0, count < 128 else { return nil }
            var activeIndex = 0
            for i in 0..<count {
                guard let state = stateName(channel, i)?.takeUnretainedValue() as String? else { return nil }
                if state == "IDLE" || state == "OFF" || state == "DOWN" { continue }
                guard activeIndex < table.count, state.hasPrefix("V\(activeIndex)P") else { return nil }
                let time = Double(residency(channel, i))
                guard time >= 0 else { return nil }
                activeTime += time
                weightedGHz += time * table[activeIndex]
                activeIndex += 1
            }
            guard activeIndex == table.count else { return nil }
        }
        return activeTime > 0 ? weightedGHz / activeTime : nil
    }
}
#endif
