import AppKit

@main
struct WirelessPinsTests {
    @MainActor
    static func main() {
        _ = NSApplication.shared
        let suite = "wireless-pin-tests-" + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let mouse = WirelessAccessory(id: "bt:mouse", name: "测试鼠标", detail: "", receiver: false, batteryPercent: 63)
        let keyboard = WirelessAccessory(id: "bt:keyboard", name: "测试键盘", detail: "", receiver: false, batteryPercent: 17)
        let headphones = WirelessAccessory(id: "bt:headphones", name: "测试耳机", detail: "", receiver: false)
        let receiver = WirelessAccessory(id: "usb:receiver", name: "测试接收器", detail: "", receiver: true)
        let report = WirelessReport(devices: [headphones, mouse, receiver, keyboard])
        var preferences = WirelessRibbonPreferences(defaults: defaults)

        func menu(_ current: WirelessReport = report) -> NSMenu {
            preferences.menuItem(report: current).submenu!
        }
        func click(_ title: String, in menu: NSMenu) {
            let index = menu.indexOfItem(withTitle: title)
            precondition(index >= 0 && menu.items[index].isEnabled, title)
            menu.performActionForItem(at: index)
        }
        func readings(_ current: WirelessReport = report) -> [String] {
            let slots = preferences.slots(report: current)
            precondition(slots.allSatisfy { $0.page == .wireless && $0.fraction == nil })
            return slots.map(\.text)
        }

        precondition(readings() == ["17%"])
        precondition(preferences.slots(report: report).first?.mark == .device(.keyboard))
        for icon in DeviceIcon.allCases {
            precondition(NSImage(systemSymbolName: icon.rawValue, accessibilityDescription: nil) != nil)
        }
        let raw = Data(#"{"SPBluetoothDataType":[{"device_connected":[{"My Mouse":{"device_minorType":"Keyboard"}},{"Pair":{"device_batteryLevelLeft":"62%","device_batteryLevelRight":"41%"}},{"AirPods Max":{"device_minorType":"Headset"}},{"Unknown":{}}]}]}"#.utf8)
        let parsed = WirelessReport.parse(raw, usbNames: [])
        precondition(parsed.devices.map(\.icon) == [.headphones, .keyboard, .earbuds, .wireless])
        precondition(preferences.slots(report: parsed).first?.mark == .device(.earbuds))
        precondition(readings(parsed) == ["41%"])
        var drainedKeyboard = keyboard
        drainedKeyboard.batteryPercent = 0
        precondition(readings(WirelessReport(devices: [headphones, mouse, drainedKeyboard])) == ["0%"])
        let unreported = WirelessReport(devices: [receiver, headphones])
        precondition(readings(unreported) == ["—"])
        precondition(preferences.slots(report: unreported).first?.description.contains(headphones.name) == true)
        precondition(readings(WirelessReport()).isEmpty && readings(WirelessReport(devices: [receiver])).isEmpty)
        precondition(menu().item(withTitle: "Mac 电池") == nil)
        precondition(menu().item(withTitle: receiver.name) == nil && !preferences.canToggle(receiver))
        preferences.toggle(receiver)
        precondition(!preferences.contains(receiver))

        var updates = 0
        preferences.onChange = { updates += 1 }
        click(mouse.name, in: menu())
        click(headphones.name, in: menu())
        precondition(updates == 2 && readings() == ["63%", "—"])
        precondition(!preferences.canToggle(keyboard) && !menu().item(withTitle: keyboard.name)!.isEnabled)
        preferences.toggle(keyboard)
        precondition(updates == 2 && !preferences.contains(keyboard))
        preferences = WirelessRibbonPreferences(defaults: UserDefaults(suiteName: suite)!)
        precondition(readings() == ["63%", "—"])

        let disconnected = WirelessReport(devices: [keyboard])
        let offlineRows = preferences.slots(report: disconnected)
        precondition(offlineRows.map(\.mark) == [.device(.mouse), .device(.headphones)])
        precondition(offlineRows.map(\.text) == ["—", "—"] && offlineRows[0].description.contains(mouse.name))
        let unavailableItem = menu(disconnected).item(withTitle: mouse.name)!
        precondition(unavailableItem.state == .on && unavailableItem.isEnabled)
        var reconnected = mouse
        reconnected.batteryPercent = 4
        precondition(readings(WirelessReport(devices: [reconnected])) == ["4%", "—"])
        click(mouse.name, in: menu(disconnected))
        click(headphones.name, in: menu(disconnected))
        precondition(readings(disconnected) == ["17%"] && menu().items.first!.state == .on)

        let pinsKey = "islandRibbonPinnedDevices"
        let retiredPin = ["id": "internal-battery", "name": "Mac 电池"]
        let keptPin = ["id": mouse.id, "name": mouse.name]
        defaults.set([retiredPin, keptPin], forKey: pinsKey)
        preferences = WirelessRibbonPreferences(defaults: defaults)
        let migrated = defaults.array(forKey: pinsKey) as? [[String: String]]
        precondition(migrated?.count == 1 && migrated?.first?["id"] == mouse.id && migrated?.first?["name"] == mouse.name)
        precondition(readings() == ["63%"] && menu().item(withTitle: "Mac 电池") == nil)
        click(keyboard.name, in: menu())
        precondition(readings() == ["63%", "17%"])
        click("自动选取低电量设备", in: menu(disconnected))
        defaults.set([retiredPin], forKey: pinsKey)
        preferences = WirelessRibbonPreferences(defaults: defaults)
        precondition(defaults.object(forKey: pinsKey) == nil && menu().items.first!.state == .on && readings() == ["17%"])
        let choices = preferences.choices(report: report)
        let mouseChoice = choices.first { $0.id == mouse.id }!
        precondition(choices.count == 3 && preferences.isAutomatic)
        preferences.setPinned(true, choice: mouseChoice)
        preferences.setPinned(true, choice: mouseChoice)
        precondition(menu().item(withTitle: mouse.name)?.state == .on)
        let offline = preferences.choices(report: disconnected).first { $0.id == mouse.id }!
        precondition(!offline.connected && offline.isPinned && preferences.canToggle(offline))
        preferences.setPinned(false, choice: offline)
        preferences.setPinned(true, choice: offline)
        precondition(preferences.isAutomatic && defaults.object(forKey: pinsKey) == nil)
        let renamed = parsed.devices.first { $0.name == "My Mouse" }!
        defaults.set([["id": renamed.id, "name": renamed.name]], forKey: pinsKey)
        preferences = WirelessRibbonPreferences(defaults: defaults)
        preferences.rememberDevices(in: parsed)
        preferences = WirelessRibbonPreferences(defaults: defaults)
        precondition(preferences.slots(report: WirelessReport()).first?.mark == .device(.keyboard))
        print("PASS automatic selection, missing readings, offline pins, two-device limit, legacy pin migration and device icons")
    }
}
