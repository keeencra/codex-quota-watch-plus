import Foundation

func check(_ value: Bool, _ label: String) {
    precondition(value, label)
    print("PASS " + label)
}

let bluetooth = Data(#"{"SPBluetoothDataType":[{"device_connected":[{"Pods":{"device_batteryLevelLeft":"0%","device_batteryLevelRight":"100%","device_batteryLevelCase":"65%"}},{"Keyboard":{"device_batteryLevelMain":"unknown"}}],"device_not_connected":[{"Past":{"device_batteryLevelMain":"77%"}}]}]}"#.utf8)
let report = WirelessReport.parse(bluetooth, usbNames: ["Logi Bolt Receiver","USB Hub","Logi Bolt Receiver"])
check(report.devices.count == 3, "connected accessories and recognized receiver, deduplicated")
check(report.devices.first { $0.name == "Pods" }?.detail == "左耳 0%  ·  右耳 100%  ·  充电盒 65%", "individual wireless batteries and true zero")
check(report.devices.first { $0.name == "Keyboard" }?.detail.contains("未上报") == true, "connected device without a reading")
check(report.devices.filter(\.receiver).first?.detail.contains("电量未知") == true, "receiver presence does not imply peripheral battery")
check(WirelessReport.parse(Data(), usbNames: []).status.contains("无法读取"), "unavailable is different from empty")
check(WirelessReport.parse(Data(#"{"SPBluetoothDataType":[{}]}"#.utf8), usbNames: []).devices.isEmpty, "no paired-only devices in live list")
check(report.devices.first { $0.name == "Pods" }?.batteries.map(\.percent) == [0, 100, 65],
      "wireless card preserves separate left, right and case readings")
check(report.devices.first { $0.name == "Keyboard" }?.batteries.isEmpty == true,
      "unknown battery is distinct from a discharged device")

let connecting = Data("""
{"SPBluetoothDataType":[{"device_connected":[
  {"Pair":{"device_services":"0x400000 < BLE >","device_firmwareVersion":"B","device_batteryLevelRight":"86%","device_batteryLevelCase":"73%"}},
  {"Pair":{"device_minorType":"Headphones","device_services":"< HFP AACP ACL >","device_firmwareVersion":"A","device_batteryLevelLeft":"82%",
           "device_batteryLevelRight":"86%","device_batteryLevelCase":"73%"}},
  {"Pair":{"device_minorType":"Headphones","device_firmwareVersion":"A","device_batteryLevelRight":"86%"}},
  {"Pointer":{"device_minorType":"Mouse","device_batteryLevelMain":"64%"}}
]}]}
""".utf8)
let accessories = WirelessReport.parse(connecting, usbNames: []).devices
check(accessories.filter { $0.icon == .earbuds }.compactMap(\.batteryPercent).sorted() == [82, 86],
      "remove redundant single-ear advertisement while keeping a second identified pair")
check(accessories.last?.symbol == "computermouse.fill" && accessories.last?.batteryPercent == 64,
      "mouse reported by Bluetooth type retains its symbol and battery")

let baseTicks = LogicalCoreLoad.Ticks(user: 8, system: 2, idle: 10, nice: 0)
let baseline = LogicalCoreLoad(cores: [baseTicks, baseTicks])
let interval = LogicalCoreLoad(cores: [.init(user: 9, system: 4, idle: 16, nice: 1),
                                      .init(user: 8, system: 2, idle: 20, nice: 0)])
check(interval.fractions(since: baseline) == [0.4, 0], "per-core lamps use busy-tick deltas and preserve a truly idle core")
check(baseline.fractions(since: nil) == [nil, nil] && baseline.fractions(since: baseline) == [nil, nil],
      "missing baselines and unchanged counters produce unknown core loads")
check(baseline.fractions(since: interval) == [nil, nil] && baseline.fractions(since: LogicalCoreLoad(cores: [])) == [nil, nil],
      "counter resets and changed core topology discard stale baselines")

var traffic = PerformanceHistory()
for (index, rate) in [0.0, 120, nil, 60].enumerated() {
    traffic.record([MonitorMetric(id: "网络", value: "", detail: "", throughput: rate)], at: Double(index) * 2)
}
check(traffic.transferSegments(for: "网络", endingAt: 6).map { $0.map(\.fraction) } == [[0, 1], [0.5]],
      "throughput trends preserve zero, normalize to the window peak and break on gaps")
check(traffic.transferSegments(for: "磁盘 I/O", endingAt: 6).isEmpty, "network and disk history are independent")

var history = PerformanceHistory()
func record(_ at: TimeInterval, cpu: Double?, gpu: Double? = nil) {
    history.record([MonitorMetric(id: "CPU", value: "", detail: "", fraction: cpu),
                    MonitorMetric(id: "GPU", value: "", detail: "", fraction: gpu)], at: at)
}
record(0, cpu: 0)
record(4, cpu: 1, gpu: 0.10)
record(8, cpu: nil, gpu: 0.20)
record(12, cpu: 0.5, gpu: 1.3)
record(23, cpu: 0.25)
let cpuSegments = history.segments(for: .cpu, endingAt: 23)
check(cpuSegments.map { $0.map(\.fraction) } == [[0, 1], [0.5], [0.25]],
      "zero and peak are plotted while missing readings and long gaps break the trend")
check(history.segments(for: .gpu, endingAt: 23).flatMap { $0 }.map(\.fraction) == [0.1, 0.2],
      "out-of-range and unavailable GPU readings never become zero")
record(23, cpu: 0.7)
check(history.readings.count == 5 && history.readings.last?.fractions[.cpu] == 0.7, "repeated timestamp replaces the previous sample")
record(64, cpu: 0.9)
check(history.readings.first?.time == 4 && history.segments(for: .cpu, endingAt: 130).isEmpty,
      "one-minute history and idle expiry")
record(1, cpu: 0.3)
check(history.readings.count == 1 && history.readings.first?.time == 1, "clock rollback starts a new trace")

MainActor.assumeIsolated {
    var reading: Int? = 0
    var reads = 0
    let store = IslandMonitorStore(readWireless: { WirelessReport() }, readMacBattery: { reads += 1; return reading })
    store.setRibbonVisible(true, performance: false, battery: false, macBattery: true)
    store.setRibbonVisible(true, performance: false, battery: false, macBattery: true)
    check(reads == 1 && store.macBattery == 0, "independent laptop battery starts immediately and shares one reading across ribbons")
    store.setRibbonVisible(false)
    reading = nil
    store.setRibbonVisible(true, performance: false, battery: false, macBattery: true)
    check(reads == 2 && store.macBattery == nil, "resuming with no internal battery removes the laptop reading")
    store.setRibbonVisible(false)
    reading = 64
    store.show(.wireless)
    check(store.macBattery == 64, "wireless details can show the laptop battery with its ribbon disabled")
    store.show(nil)
}

MainActor.assumeIsolated {
    func waitUntil(_ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(3)
        while !condition() && Date() < deadline {
            RunLoop.main.run(until: Date().addingTimeInterval(0.01))
        }
        return condition()
    }
    let started = DispatchSemaphore(value: 0)
    let releaseReader = DispatchSemaphore(value: 0)
    let store = IslandMonitorStore(readWireless: {
        started.signal()
        _ = releaseReader.wait(timeout: .now() + 3)
        return WirelessReport(devices: [WirelessAccessory(id: "fixture", name: "Test mouse",
                              detail: "0%", receiver: false, batteryPercent: 0)])
    }, readMacBattery: { 73 })
    store.setHoverPages([.wireless, .performance])
    check(waitUntil { !store.hoverOverview.metrics.isEmpty }, "hover performance samples with the ribbon and details closed")
    check(started.wait(timeout: .now() + 1) == .success, "hover wireless starts a read with the ribbon closed")
    store.setHoverPages([])
    store.setHoverPages([.wireless])
    store.setSettingsWirelessVisible(true)
    store.show(.wireless)
    releaseReader.signal()
    check(waitUntil { store.hoverOverview.wireless.devices.first?.batteryPercent == 0 },
          "rapidly reopening wireless shares the pending read and preserves a real zero")
    store.setHoverPages([])
    store.show(nil)
    check(store.hoverOverview.macBattery == 73, "wireless settings keep the shared Mac battery sample")
    store.setSettingsWirelessVisible(false)
    store.setHoverPages([.wireless])
    RunLoop.main.run(until: Date().addingTimeInterval(0.04))
    check(started.wait(timeout: .now()) == .timedOut, "reopening a fresh wireless report avoids a second system read")
    store.setHoverPages([])
}

do {
    let suite = "island-appearance-tests-" + UUID().uuidString
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let appearance = IslandAppearancePreferences(defaults: defaults)
    check(appearance.theme == .system && appearance.flatShape == .notch && appearance.hoverEnabled,
          "existing installs keep the original appearance until customized")
    check(!appearance.glassEnabled && appearance.scalePercent == 100, "glass and scale keep the previous default rendering")
    var changed = 0
    appearance.onChange = { changed += 1 }
    appearance.theme = .dark
    appearance.flatShape = .capsule
    appearance.hoverEnabled = false
    appearance.hoverEnabled = false
    let restored = IslandAppearancePreferences(defaults: UserDefaults(suiteName: suite)!)
    check(changed == 3 && restored.theme == .dark && restored.flatShape == .capsule && !restored.hoverEnabled,
          "settings theme, external shape and hover persist independently")
    appearance.glassEnabled = true
    appearance.scalePercent = 107
    appearance.scalePercent = 106
    let saved = IslandAppearancePreferences(defaults: defaults)
    check(saved.glassEnabled && saved.scalePercent == 105 && changed == 5,
          "glass and scale persist and matching scale steps do not reapply")
    appearance.scalePercent = Int.max
    check(appearance.scalePercent == 140, "island scale clamps at 140 percent")
    appearance.scalePercent = Int.min
    check(appearance.scalePercent == 80, "island scale clamps at 80 percent")
    appearance.scalePercent = 100
    check(IslandAppearancePreferences(defaults: defaults).scalePercent == 100 && appearance.glassEnabled,
          "resetting scale preserves the chosen material")
    for invalid: Any in ["broken", true, 93.5] {
        defaults.set(invalid, forKey: "islandScalePercent")
        check(IslandAppearancePreferences(defaults: defaults).scalePercent == 100,
              "invalid stored scale uses the original size")
    }
}
