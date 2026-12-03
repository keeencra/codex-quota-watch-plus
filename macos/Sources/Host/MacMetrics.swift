import Foundation
import Darwin
import IOKit

struct MonitorMetric: Identifiable {
    let id: String
    let value: String
    let detail: String
    var fraction: Double? = nil
    var bytes: UInt64?
    var throughput: Double?
}

private func byteLabel(_ value: UInt64) -> String {
    ByteCountFormatter.string(fromByteCount: Int64(clamping: value), countStyle: .decimal)
}

// CPU, VM and interface counters are kernel snapshots. Rates use two samples
// from the same monotonic clock and discard disappeared or reset interfaces.
struct MacMetrics {
    var cpu: (busy: UInt64, total: UInt64)?
    var network: [String: (received: UInt64, sent: UInt64)] = [:]
    let time = ProcessInfo.processInfo.systemUptime
    var memory: UInt64?
    let totalMemory = ProcessInfo.processInfo.physicalMemory
    var disk: (used: UInt64, total: UInt64)?
    private var storageBytes: [UInt64: (read: UInt64, written: UInt64)] = [:]
    var gpu: Double?
    private var gpuMemory: UInt64?

    init(includeStorageAndNetwork: Bool = true) {
        let host = mach_host_self()
        defer { mach_port_deallocate(mach_task_self_, host) }
        var ticks = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout.size(ofValue: ticks) / MemoryLayout<integer_t>.size)
        let cpuResult = withUnsafeMutablePointer(to: &ticks) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { host_statistics(host, HOST_CPU_LOAD_INFO, $0, &count) }
        }
        if cpuResult == KERN_SUCCESS {
            let t = ticks.cpu_ticks
            let busy = UInt64(t.0) + UInt64(t.1) + UInt64(t.3)
            cpu = (busy, busy + UInt64(t.2))
        }

        var vm = vm_statistics64()
        count = mach_msg_type_number_t(MemoryLayout.size(ofValue: vm) / MemoryLayout<integer_t>.size)
        let vmResult = withUnsafeMutablePointer(to: &vm) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { host_statistics64(host, HOST_VM_INFO64, $0, &count) }
        }
        if vmResult == KERN_SUCCESS {
            let app = vm.internal_page_count - min(vm.internal_page_count, vm.purgeable_count)
            memory = (UInt64(app) + UInt64(vm.wire_count) + UInt64(vm.compressor_page_count)) * UInt64(vm_kernel_page_size)
        }
        if includeStorageAndNetwork {
            var iterator: io_iterator_t = 0
            if IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOBlockStorageDriver"), &iterator) == KERN_SUCCESS {
                defer { IOObjectRelease(iterator) }
                while case let service = IOIteratorNext(iterator), service != 0 {
                    defer { IOObjectRelease(service) }
                    var id: UInt64 = 0
                    guard IORegistryEntryGetRegistryEntryID(service, &id) == KERN_SUCCESS,
                          let stats = IORegistryEntryCreateCFProperty(service, "Statistics" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? [String: NSNumber],
                          let read = stats["Bytes (Read)"], let written = stats["Bytes (Write)"] else { continue }
                    storageBytes[id] = (read.uint64Value, written.uint64Value)
                }
            }
            if let volume = try? FileManager.default.homeDirectoryForCurrentUser.resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey]),
               let total = volume.volumeTotalCapacity, let free = volume.volumeAvailableCapacity, total > 0, (0...total).contains(free) {
                disk = (UInt64(total - free), UInt64(total))
            }

            var addresses: UnsafeMutablePointer<ifaddrs>?
            if getifaddrs(&addresses) == 0 {
                defer { freeifaddrs(addresses) }
                var current = addresses
                while let item = current?.pointee {
                    current = item.ifa_next
                    guard item.ifa_addr?.pointee.sa_family == UInt8(AF_LINK), item.ifa_flags & UInt32(IFF_UP) != 0,
                          let raw = item.ifa_data else { continue }
                    let name = String(cString: item.ifa_name)
                    guard name.hasPrefix("en"), Int(name.dropFirst(2)) != nil else { continue }
                    let data = raw.assumingMemoryBound(to: if_data.self).pointee
                    network[name] = (UInt64(data.ifi_ibytes), UInt64(data.ifi_obytes))
                }
            }
        }
        let accelerators = registryValues("IOAccelerator", key: "PerformanceStatistics")
        if accelerators.count == 1, let stats = accelerators.first as? [String: Any],
           let used = stats["In use system memory"] as? NSNumber, used.uint64Value <= totalMemory {
            gpuMemory = used.uint64Value
        }
        gpu = accelerators.compactMap { ($0 as? [String: Any])?["Device Utilization %"] as? NSNumber }
            .map(\.doubleValue).filter { (0...100).contains($0) }.max()
    }

    func rows(since last: Self?) -> [MonitorMetric] {
        func metric(_ title: String, _ percent: Double?, _ detail: String) -> MonitorMetric {
            MonitorMetric(id: title, value: percent.map { String(Int($0.rounded())) + "%" } ?? "—",
                          detail: detail, fraction: percent.map { $0 / 100 })
        }
        var percent: Double?
        if let old = last?.cpu, let cpu, cpu.total > old.total, cpu.busy >= old.busy {
            percent = min(100, 100 * Double(cpu.busy - old.busy) / Double(cpu.total - old.total))
        }
        var rows = [metric("CPU", percent, "所有核心 · 使用率"),
                    metric("GPU", gpu, gpu == nil ? "此机型未报告利用率" : "图形处理器 · 使用率")]
        rows.append(metric("内存", memory.flatMap { totalMemory > 0 ? min(100, 100 * Double($0) / Double(totalMemory)) : nil },
                           memory.map { byteLabel($0) + " / " + byteLabel(totalMemory) } ?? "无法读取"))
        rows[1].bytes = gpuMemory
        rows[2].bytes = memory
        rows.append(metric("磁盘", disk.map { 100 * Double($0.used) / Double($0.total) },
                           disk.map { "用户所在卷 · 可用 " + byteLabel($0.total - $0.used) } ?? "无法读取"))
        func transfer(_ id: String, _ labels: (String, String), _ detail: String,
                      _ deltas: (UInt64, UInt64)?) -> MonitorMetric {
            guard let deltas, let last, time > last.time else {
                return MonitorMetric(id: id, value: "—", detail: detail)
            }
            let first = Double(deltas.0) / (time - last.time)
            let second = Double(deltas.1) / (time - last.time)
            func rate(_ bytes: Double) -> String {
                if bytes < 1000 { return String(format: "%.0f B/s", bytes) }
                if bytes < 1e6 { return String(format: "%.0f KB/s", bytes / 1e3) }
                if bytes < 1e9 { return String(format: "%.1f MB/s", bytes / 1e6) }
                return String(format: "%.1f GB/s", bytes / 1e9)
            }
            let text = labels.0 + " " + rate(first) + "    " + labels.1 + " " + rate(second)
            return MonitorMetric(id: id, value: text, detail: detail, throughput: first + second)
        }
        var storageDelta: (UInt64, UInt64)?
        if let last, time > last.time {
            var read: UInt64 = 0, written: UInt64 = 0, count = 0
            for (id, now) in storageBytes {
                guard let old = last.storageBytes[id], now.read >= old.read, now.written >= old.written else { continue }
                read += now.read - old.read
                written += now.written - old.written
                count += 1
            }
            if count > 0 { storageDelta = (read, written) }
        }
        rows.append(transfer("磁盘 I/O", ("读", "写"), "存储驱动器合计", storageDelta))
        var networkDelta: (UInt64, UInt64)?
        if let last, time > last.time {
            var rx = UInt64(0), tx = UInt64(0), interfaces = 0
            for (name, now) in network {
                guard let old = last.network[name], now.received >= old.received, now.sent >= old.sent else { continue }
                rx += now.received - old.received
                tx += now.sent - old.sent
                interfaces += 1
            }
            if interfaces > 0 { networkDelta = (rx, tx) }
        }
        rows.append(transfer("网络", ("↓", "↑"), "Wi-Fi 与以太网 · 收发速率", networkDelta))
        return rows
    }
}

func registryValues(_ service: String, key: String) -> [Any] {
    var iterator: io_iterator_t = 0
    guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching(service), &iterator) == KERN_SUCCESS else { return [] }
    defer { IOObjectRelease(iterator) }
    var values: [Any] = []
    while true {
        let item = IOIteratorNext(iterator)
        guard item != 0 else { break }
        if let value = IORegistryEntryCreateCFProperty(item, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() { values.append(value) }
        IOObjectRelease(item)
    }
    return values
}

struct AccessoryBattery: Identifiable {
    let label: String
    let percent: Int
    var id: String { label }
}

enum DeviceIcon: String, CaseIterable {
    case mouse = "computermouse.fill"
    case keyboard = "keyboard"
    case trackpad = "rectangle.and.hand.point.up.left"
    case headphones = "headphones"
    case earbuds = "earbuds"
    case speaker = "hifispeaker.fill"
    case controller = "gamecontroller.fill"
    case wireless = "antenna.radiowaves.left.and.right"
    case receiver = "cable.connector"
    case laptop = "laptopcomputer"

    static func identify(_ value: String) -> DeviceIcon? {
        let text = value.lowercased()
        if text.contains("trackpad") || text.contains("touchpad") || text.contains("触控板") { return .trackpad }
        if text.contains("keyboard") || text.contains("键盘") { return .keyboard }
        if text.contains("mouse") || text.contains("鼠标") { return .mouse }
        if text.contains("airpods max") { return .headphones }
        if text.contains("airpods") || text.contains("buds") || text.contains("耳塞") { return .earbuds }
        if text.contains("headphone") || text.contains("headset") || text.contains("耳机") { return .headphones }
        if text.contains("speaker") || text.contains("音箱") || text.contains("扬声器") { return .speaker }
        if text.contains("gamepad") || text.contains("controller") || text.contains("joystick") || text.contains("手柄") {
            return .controller
        }
        return nil
    }
}

struct WirelessAccessory: Identifiable {
    let id: String
    let name: String
    let detail: String
    let receiver: Bool
    var batteryPercent: Int? = nil
    var batteries: [AccessoryBattery] = []
    var kind: String = ""

    var icon: DeviceIcon {
        if id == "internal-battery" { return .laptop }
        if receiver { return .receiver }
        if batteries.contains(where: { $0.label == "左耳" || $0.label == "右耳" || $0.label == "充电盒" }) {
            return .earbuds
        }
        if let reported = DeviceIcon.identify(kind) {
            // Bluetooth often classifies in-ear models as headphones.
            if reported == .headphones && DeviceIcon.identify(name) == .earbuds { return .earbuds }
            return reported
        }
        return DeviceIcon.identify(name) ?? .wireless
    }

    var symbol: String { icon.rawValue }
}

struct WirelessReport {
    var devices: [WirelessAccessory] = []
    var status = ""

    static func parse(_ data: Data, usbNames: [String]) -> Self {
        var report = Self()
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let controllers = root["SPBluetoothDataType"] as? [[String: Any]], !controllers.isEmpty else {
            report.status = "无法读取蓝牙状态"
            report.addReceivers(usbNames)
            return report
        }
        for controller in controllers {
            let props = controller["controller_properties"] as? [String: Any]
            if props?["controller_state"] as? String == "attrib_off" { report.status = "蓝牙已关闭" }
            let connected = controller["device_connected"] as? [[String: [String: Any]]] ?? []
            for item in connected {
                for (name, values) in item {
                    if isEarbudAlias(values, named: name, in: connected) { continue }
                    var levels: [AccessoryBattery] = []
                    var main: Int?
                    var earbuds: [Int] = []
                    for (key,label) in [("device_batteryLevelMain","设备"),("device_batteryLevelLeft","左耳"),("device_batteryLevelRight","右耳"),("device_batteryLevelCase","充电盒")] {
                        guard let raw = values[key],
                              let n = Int(String(describing: raw).trimmingCharacters(in: CharacterSet(charactersIn: "% "))),
                              (0...100).contains(n) else { continue }
                        if key == "device_batteryLevelMain" { main = n }
                        if key == "device_batteryLevelLeft" || key == "device_batteryLevelRight" { earbuds.append(n) }
                        levels.append(AccessoryBattery(label: label, percent: n))
                    }
                    let id = values["device_address"] as? String ?? name
                    report.devices.append(.init(id: "bt:" + id, name: name, detail: levels.isEmpty ? "已连接 · 未上报电量" : levels.map { ($0.label == "设备" ? "" : $0.label + " ") + "\($0.percent)%" }.joined(separator: "  ·  "), receiver: false, batteryPercent: main ?? earbuds.min(), batteries: levels, kind: values["device_minorType"] as? String ?? ""))
                }
            }
        }
        report.addReceivers(usbNames)
        if report.devices.isEmpty && report.status.isEmpty { report.status = "当前没有已连接的无线设备" }
        return report
    }

    // While pairing, macOS may list one ear and the case under a second address.
    // Suppress only an anonymous, redundant reading with one matching full pair.
    private static func isEarbudAlias(_ values: [String: Any], named name: String,
                                      in connected: [[String: [String: Any]]]) -> Bool {
        let left = "device_batteryLevelLeft", right = "device_batteryLevelRight"
        guard values["device_minorType"] == nil, values["device_serialNumber"] == nil,
              values["device_productID"] == nil, values["device_batteryLevelMain"] == nil,
              (values[left] != nil) != (values[right] != nil),
              (values["device_services"] as? String)?.contains("< BLE >") == true else { return false }
        let peers = connected.compactMap { $0[name] }.filter {
            $0["device_minorType"] != nil && $0[left] != nil && $0[right] != nil
                && ($0["device_services"] as? String)?.contains("AACP") == true
        }
        guard peers.count == 1, let full = peers.first else { return false }
        return [left, right, "device_batteryLevelCase"].allSatisfy { key in
            guard let part = values[key] else { return true }
            return full[key].map { String(describing: $0) == String(describing: part) } ?? false
        }
    }

    private mutating func addReceivers(_ names: [String]) {
        for name in Set(names).sorted() {
            let label = name.lowercased()
            guard label.contains("receiver") || label.contains("接收器") else { continue }
            guard ["wireless", "2.4", "unifying", "lightspeed", "logi bolt", "nano receiver"].contains(where: label.contains) else { continue }
            devices.append(.init(id: "usb:" + name, name: name, detail: "USB 接收器已接入 · 外设电量未知", receiver: true))
        }
        devices.sort { ($0.receiver ? 1 : 0, $0.name, $0.id) < ($1.receiver ? 1 : 0, $1.name, $1.id) }
    }

    static func read() -> Self {
        let usb = registryValues("IOUSBHostDevice", key: "USB Product Name").compactMap { $0 as? String }
        let process = Process(), output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/system_profiler")
        process.arguments = ["SPBluetoothDataType", "-json", "-timeout", "8"]
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice
        do { try process.run() } catch { return parse(Data(), usbNames: usb) }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return parse(process.terminationStatus == 0 ? data : Data(), usbNames: usb)
    }
}
