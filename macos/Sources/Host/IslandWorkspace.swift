import Foundation
import AppKit
import SwiftUI
import IOKit.ps

// Display quota timestamps in the Gregorian calendar, regardless of system calendar.
enum QuotaTimestamp {
    private static let formatters = NSCache<NSTimeZone, DateFormatter>()

    static func label(_ date: Date?, timeZone: TimeZone = .current) -> String {
        guard let date else { return "待更新" }
        let zone = timeZone as NSTimeZone
        if let cached = formatters.object(forKey: zone) { return cached.string(from: date) }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = timeZone
        formatter.dateFormat = "MM-dd HH:mm"
        formatters.setObject(formatter, forKey: zone)
        return formatter.string(from: date)
    }
}

enum IslandPage: Int, CaseIterable {
    case quota, performance, wireless

    var title: String {
        switch self {
        case .quota: return "AI 额度"
        case .performance: return "系统性能"
        case .wireless: return "无线设备"
        }
    }
}

struct HoverHardwareReadings {
    var cores: [Double?] = []
    var frequency: String?
    var gpuCelsius: Double?
    var sampled = false

    var frequencyLabel: String { frequency ?? (sampled ? "—" : "采样中") }
    var temperatureLabel: String {
        gpuCelsius.map { String(format: "%.1f °C", $0) } ?? (sampled ? "未提供" : "采样中")
    }
}

struct IslandHoverOverview {
    var hardware = HoverHardwareReadings()
    var ranking = ProcessRanking()
    var metrics: [MonitorMetric] = []
    var history = PerformanceHistory()
    var wireless = WirelessReport(status: "正在读取无线设备…")
    var macBattery: Int?
    var wirelessUpdatedAt: Date?
    var batteryUpdatedAt: Date?
}

@preconcurrency @MainActor
final class IslandMonitorStore: ObservableObject {
    let wirelessPins = WirelessRibbonPreferences()
    @Published private(set) var selectedPerformance: PerformanceChannel = .cpu
    private(set) var history = PerformanceHistory()
    @Published private(set) var metrics: [MonitorMetric] = []
    @Published private(set) var wireless = WirelessReport(status: "正在读取无线设备…")
    private var monitor: Task<Void, Never>?
    private var nextWirelessRead: Timer?
    private var readingWireless = false
    private var wirelessUpdatedAt: Date?
    private var batteryUpdatedAt: Date?
    private var performanceOnRibbon = false
    private var batteryOnRibbon = false
    private var macBatteryOnRibbon = false
    private var powerSource: CFRunLoopSource?
    private let readMacBattery: @MainActor () -> Int?
    private let readWireless: @Sendable () -> WirelessReport
    @Published private(set) var macBattery: Int?
    var onSample: (() -> Void)?
    private var currentPage: IslandPage?
    private var ranking = ProcessRanking()
    private var hardware = HoverHardwareReadings()
    private var hoverMonitor: Task<Void, Never>?
    private var hoverPages: Set<IslandPage> = []
    private var settingsWirelessVisible = false
    private var mobileViewTimeout: Task<Void, Never>?
    init(readWireless: @escaping @Sendable () -> WirelessReport = { WirelessReport.read() },
         readMacBattery: @escaping @MainActor () -> Int? = { IslandRibbon.battery() }) {
        self.readWireless = readWireless
        self.readMacBattery = readMacBattery
    }

    deinit {
        monitor?.cancel()
        hoverMonitor?.cancel()
        nextWirelessRead?.invalidate()
        if let powerSource { CFRunLoopSourceInvalidate(powerSource) }
    }

    var hoverOverview: IslandHoverOverview {
        let now = Date()
        let metricsAreRecent = history.readings.last.map {
            (0...PerformanceHistory.maximumGap).contains(now.timeIntervalSinceReferenceDate - $0.time)
        } ?? false
        let wirelessIsRecent = wirelessUpdatedAt.map { (0...Self.ribbonWirelessInterval).contains(now.timeIntervalSince($0)) } ?? false
        return IslandHoverOverview(hardware: hardware, ranking: ranking, metrics: metricsAreRecent ? metrics : [], history: history,
                                   wireless: wirelessIsRecent ? wireless : WirelessReport(status: "正在读取无线设备…"),
                                   macBattery: macBattery, wirelessUpdatedAt: wirelessIsRecent ? wirelessUpdatedAt : nil,
                                   batteryUpdatedAt: batteryUpdatedAt)
    }

    func setHoverPages(_ pages: Set<IslandPage>) {
        guard hoverPages != pages else { return }
        hoverPages = pages
        scheduleHoverHardware(pages.contains(.performance) || mobileViewTimeout != nil)
        scheduleSamples()
    }

    // Both mobile clients share the island's samplers. Expire demand even if
    // a device goes offline or sleeps without sending a close event.
    func mobileOverview() -> IslandHoverOverview {
        let wasActive = mobileViewTimeout != nil
        mobileViewTimeout?.cancel()
        mobileViewTimeout = Task { [weak self] in
            do { try await Task.sleep(nanoseconds: 20_000_000_000) } catch { return }
            guard let self, !Task.isCancelled else { return }
            mobileViewTimeout = nil
            scheduleHoverHardware(hoverPages.contains(.performance))
            scheduleSamples()
        }
        if !wasActive {
            scheduleHoverHardware(true)
            scheduleSamples()
        }
        return hoverOverview
    }

    private func scheduleHoverHardware(_ visible: Bool) {
        guard visible else {
            hoverMonitor?.cancel()
            hoverMonitor = nil
            hardware = HoverHardwareReadings()
            ranking = ProcessRanking()
            return
        }
        guard hoverMonitor == nil else { return }
        hoverMonitor = Task.detached(priority: .utility) { [weak self] in
            let frequency = CPUFrequency()
            var previous: LogicalCoreLoad?
            var lastSample: Date?
            while !Task.isCancelled {
                let now = Date()
                if let lastSample, !(0...PerformanceHistory.maximumGap).contains(now.timeIntervalSince(lastSample)) {
                    previous = nil
                }
                let cores = LogicalCoreLoad.read()
                let sample = HoverHardwareReadings(cores: cores?.fractions(since: previous) ?? [],
                                                  frequency: frequency.read(), gpuCelsius: GPUTemperature.read(), sampled: true)
                let local = await self?.hoverPages.contains(.performance) == true
                let ranking = local ? ProcessRanking.read() : ProcessRanking()
                guard !Task.isCancelled else { return }
                await self?.acceptHardware(sample, ranking: ranking)
                lastSample = now
                previous = cores
                try? await Task.sleep(nanoseconds: 2_000_000_000)
            }
        }
    }

    private func acceptHardware(_ sample: HoverHardwareReadings, ranking: ProcessRanking) {
        guard !Task.isCancelled, hoverPages.contains(.performance) || mobileViewTimeout != nil else { return }
        hardware = sample
        self.ranking = ranking
        if hoverPages.contains(.performance) { onSample?() }
    }

    func selectPerformance(_ channel: PerformanceChannel) {
        if selectedPerformance != channel { selectedPerformance = channel }
    }

    func setRibbonVisible(_ visible: Bool, performance: Bool = true, battery: Bool = true, macBattery: Bool = true) {
        let needsPerformance = visible && performance
        let needsBattery = visible && battery
        let needsMacBattery = visible && macBattery
        guard performanceOnRibbon != needsPerformance || batteryOnRibbon != needsBattery || macBatteryOnRibbon != needsMacBattery else { return }
        performanceOnRibbon = needsPerformance
        batteryOnRibbon = needsBattery
        macBatteryOnRibbon = needsMacBattery
        scheduleSamples()
    }

    func show(_ page: IslandPage?) {
        guard page != currentPage else { return }
        currentPage = page
        scheduleSamples()
    }

    func setSettingsWirelessVisible(_ visible: Bool) {
        guard settingsWirelessVisible != visible else { return }
        settingsWirelessVisible = visible
        scheduleSamples()
    }

    private var needsPerformanceDetails: Bool { currentPage == .performance || hoverPages.contains(.performance) || mobileViewTimeout != nil }
    private var needsWirelessDetails: Bool { currentPage == .wireless || settingsWirelessVisible || hoverPages.contains(.wireless) || mobileViewTimeout != nil }
    private static let ribbonWirelessInterval: TimeInterval = 120

    private func scheduleSamples() {
        // Ribbons, hover cards, the overview and settings share one sampler per source.
        observeMacBattery(macBatteryOnRibbon || needsWirelessDetails)
        if performanceOnRibbon || needsPerformanceDetails {
            if monitor == nil {
                monitor = Task { @MainActor [weak self] in
                    var previous: MacMetrics?
                    while !Task.isCancelled {
                        let full = self?.needsPerformanceDetails == true
                        let now = await Task.detached(priority: .utility) {
                            MacMetrics(includeStorageAndNetwork: full)
                        }.value
                        guard !Task.isCancelled, self != nil else { return }
                        let stamp = Date().timeIntervalSinceReferenceDate
                        let elapsed = stamp - (self?.history.readings.last?.time ?? stamp)
                        let rows = now.rows(since: (0...PerformanceHistory.maximumGap).contains(elapsed) ? previous : nil)
                        self?.history.record(rows, at: stamp)
                        self?.metrics = rows
                        self?.onSample?()
                        previous = now
                        try? await Task.sleep(nanoseconds: full ? 2_000_000_000 : 4_000_000_000)
                    }
                }
            }
        } else {
            monitor?.cancel()
            monitor = nil
        }
        scheduleWirelessRead()
    }

    private func scheduleWirelessRead() {
        nextWirelessRead?.invalidate()
        nextWirelessRead = nil
        guard batteryOnRibbon || needsWirelessDetails, !readingWireless else { return }
        let interval = needsWirelessDetails ? 30 : Self.ribbonWirelessInterval
        if let last = wirelessUpdatedAt, (0..<interval).contains(Date().timeIntervalSince(last)) {
            let timer = Timer(fire: last.addingTimeInterval(interval), interval: 0, repeats: false) { [weak self] _ in
                MainActor.assumeIsolated { self?.scheduleWirelessRead() }
            }
            nextWirelessRead = timer
            RunLoop.main.add(timer, forMode: .common)
            return
        }
        // A system_profiler read can outlive a quick page change. Share that read
        // until it completes, then schedule the next one using the current demand.
        readingWireless = true
        let read = readWireless
        Task { [weak self] in
            guard self?.batteryOnRibbon == true || self?.needsWirelessDetails == true else {
                self?.readingWireless = false
                return
            }
            let report = await Task.detached(priority: .utility) { read() }.value
            guard let self else { return }
            readingWireless = false
            wirelessUpdatedAt = Date()
            wirelessPins.rememberDevices(in: report)
            wireless = report
            scheduleWirelessRead()
            onSample?()
        }
    }

    private func observeMacBattery(_ needed: Bool) {
        if !needed {
            if let powerSource { CFRunLoopSourceInvalidate(powerSource) }
            powerSource = nil
            return
        }
        guard powerSource == nil else { return }
        let source = IOPSNotificationCreateRunLoopSource({ context in
            guard let context else { return }
            let store = Unmanaged<IslandMonitorStore>.fromOpaque(context).takeUnretainedValue()
            MainActor.assumeIsolated { store.refreshMacBattery() }
        }, Unmanaged.passUnretained(self).toOpaque())?.takeRetainedValue()
        if let source {
            powerSource = source
            CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        }
        refreshMacBattery()
    }

    private func refreshMacBattery() {
        let percent = readMacBattery()
        batteryUpdatedAt = Date()
        guard macBattery != percent else { return }
        macBattery = percent
        onSample?()
    }
}

struct MonitorPage: View {
    let page: IslandPage
    @ObservedObject var store: IslandMonitorStore
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                if page == .performance {
                    PerformanceDashboard(store: store)
                } else {
                    if !store.wireless.status.isEmpty {
                        Label(store.wireless.status, systemImage: "antenna.radiowaves.left.and.right")
                            .font(.callout).foregroundStyle(.secondary).padding(.vertical, 10)
                    }
                    ForEach(store.wireless.devices) { device in
                        WirelessDeviceCard(device: device, pins: store.wirelessPins)
                    }
                    if let battery = store.macBattery {
                        HStack {
                            Label("Mac 电池", systemImage: "laptopcomputer")
                            Spacer()
                            Text("\(battery)%").monospacedDigit()
                        }
                        .font(.callout)
                        .padding(12).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 12).padding(.vertical, 5)
        }.preferredColorScheme(.dark)
    }
}
