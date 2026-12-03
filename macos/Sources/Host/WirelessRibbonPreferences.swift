import AppKit
import Combine

struct WirelessRibbonChoice: Identifiable, Equatable {
    let id: String
    let name: String
    let icon: DeviceIcon
    let connected: Bool
    let isPinned: Bool
}

/// Device choices stay on this Mac. The two display surfaces share the same selection.
final class WirelessRibbonPreferences: NSObject, ObservableObject {
    let objectWillChange = ObservableObjectPublisher()
    private struct Pin: Equatable {
        let id: String
        let name: String
        let icon: DeviceIcon
    }

    private let defaults: UserDefaults
    private static let key = "islandRibbonPinnedDevices"
    private var pins: [Pin] = []
    var onChange: (() -> Void)?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.array(forKey: Self.key) as? [[String: String]] ?? []
        for row in stored {
            guard let id = row["id"], let name = row["name"], !name.isEmpty,
                  id.hasPrefix("bt:"), !pins.contains(where: { $0.id == id }) else { continue }
            let icon = row["icon"].flatMap(DeviceIcon.init(rawValue:)) ?? DeviceIcon.identify(name) ?? .wireless
            pins.append(Pin(id: id, name: name, icon: icon))
            if pins.count == 2 { break }
        }
        super.init()
        // The Mac battery now has its own module. Keep any Bluetooth pins in their original order.
        if stored.contains(where: { $0["id"] == "internal-battery" }) { persistPins() }
    }

    func contains(_ device: WirelessAccessory) -> Bool { pins.contains { $0.id == device.id } }

    var isAutomatic: Bool { pins.isEmpty }

    private func choice(for device: WirelessAccessory) -> WirelessRibbonChoice {
        WirelessRibbonChoice(id: device.id, name: device.name, icon: device.icon, connected: true, isPinned: contains(device))
    }

    func choices(report: WirelessReport) -> [WirelessRibbonChoice] {
        var list = report.devices.filter { !$0.receiver }.map(choice(for:))
        let connected = Set(list.map(\.id))
        list += pins.filter { !connected.contains($0.id) }.map {
            WirelessRibbonChoice(id: $0.id, name: $0.name, icon: $0.icon, connected: false, isPinned: true)
        }
        return list
    }

    func canToggle(_ choice: WirelessRibbonChoice) -> Bool {
        choice.id.hasPrefix("bt:") && (pins.contains { $0.id == choice.id } || (choice.connected && pins.count < 2))
    }

    func canToggle(_ device: WirelessAccessory) -> Bool { !device.receiver && canToggle(choice(for: device)) }

    func setPinned(_ pinned: Bool, choice: WirelessRibbonChoice) {
        guard canToggle(choice), pins.contains(where: { $0.id == choice.id }) != pinned else { return }
        if pinned { save(pins + [Pin(id: choice.id, name: choice.name, icon: choice.icon)]) }
        else { save(pins.filter { $0.id != choice.id }) }
    }

    func toggle(_ device: WirelessAccessory) {
        guard !device.receiver else { return }
        setPinned(!contains(device), choice: choice(for: device))
    }

    private func save(_ next: [Pin]) {
        guard next != pins else { return }
        objectWillChange.send()
        pins = next
        persistPins()
        onChange?()
    }

    private func persistPins() {
        if pins.isEmpty { defaults.removeObject(forKey: Self.key) }
        else { defaults.set(pins.map { ["id": $0.id, "name": $0.name, "icon": $0.icon.rawValue] }, forKey: Self.key) }
    }

    // Upgrade older pins and remember renamed devices when a new report arrives.
    func rememberDevices(in report: WirelessReport) {
        let updated = pins.map { pin in
            guard let device = report.devices.first(where: { $0.id == pin.id }) else { return pin }
            let icon = device.icon
            return Pin(id: pin.id, name: device.name, icon: icon == .wireless ? pin.icon : icon)
        }
        guard pins != updated else { return }
        pins = updated
        persistPins()
    }

    @objc func useAutomatic() { save([]) }

    @objc private func toggleMenu(_ sender: NSMenuItem) {
        guard let choice = sender.representedObject as? WirelessRibbonChoice else { return }
        setPinned(!choice.isPinned, choice: choice)
    }

    func menuItem(report: WirelessReport) -> NSMenuItem {
        let item = NSMenuItem(title: "常驻电量设备", action: nil, keyEquivalent: "")
        let menu = NSMenu(title: item.title)
        menu.autoenablesItems = false
        let auto = menu.addItem(withTitle: "自动选取低电量设备", action: #selector(useAutomatic), keyEquivalent: "")
        auto.target = self
        auto.state = isAutomatic ? .on : .off
        menu.addItem(.separator())
        for choice in choices(report: report) {
            let row = menu.addItem(withTitle: choice.name, action: #selector(toggleMenu(_:)), keyEquivalent: "")
            row.target = self
            row.representedObject = choice
            row.image = NSImage(systemSymbolName: choice.icon.rawValue, accessibilityDescription: nil)
            row.state = choice.isPinned ? .on : .off
            row.isEnabled = canToggle(choice)
            if !choice.connected { row.toolTip = "暂未读到设备，可取消固定" }
        }
        item.submenu = menu
        return item
    }

    func slots(report: WirelessReport) -> [RibbonSlot] {
        func battery(_ pct: Int?, name: String, icon: DeviceIcon) -> RibbonSlot {
            let color: NSColor = pct.map { $0 <= 15 ? .systemOrange : .systemGreen } ?? .lightGray
            return RibbonSlot(.device(icon), pct.map { "\($0)%" } ?? "—", color,
                              label: name + (pct == nil ? " · 暂无电量读数" : " · 剩余电量"),
                              page: .wireless, reservedText: "100%")
        }
        if pins.isEmpty {
            let lowest = report.devices.filter { !$0.receiver }.min {
                ($0.batteryPercent ?? Int.max) < ($1.batteryPercent ?? Int.max)
            }
            return lowest.map { [battery($0.batteryPercent, name: $0.name, icon: $0.icon)] } ?? []
        }
        return pins.map { pin in
            let device = report.devices.first { $0.id == pin.id }
            return battery(device?.batteryPercent, name: device?.name ?? pin.name, icon: device?.icon ?? pin.icon)
        }
    }
}
