import AppKit

@main
struct IslandModulePreferencesTests {
    @MainActor
    static func main() {
        _ = NSApplication.shared
        let suite = "island-module-tests-" + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let slots = Dictionary(uniqueKeysWithValues: IslandModule.allCases.map { ($0, $0) })
        let preferences = IslandModulePreferences(defaults: defaults)
        var changes = 0
        preferences.onChange = { changes += 1 }

        func menu() -> NSMenu { preferences.menuItem().submenu! }
        func click(_ title: String, in menu: NSMenu) {
            let index = menu.indexOfItem(withTitle: title)
            precondition(index >= 0 && menu.items[index].isEnabled, title)
            menu.performActionForItem(at: index)
        }

        precondition(preferences.arranged(slots).leading == [.approval, .codex, .deepSeek])
        precondition(!menu().item(withTitle: "向左移动")!.submenu!.item(withTitle: "CPU")!.isEnabled)
        click("GPU", in: menu())
        precondition(!preferences.isShown(.gpu) && preferences.isShown(.memory))
        click("内存", in: menu().item(withTitle: "向左移动")!.submenu!)
        precondition(changes == 2 && menu().item(withTitle: "GPU")!.state == .off)
        precondition(preferences.arranged(slots).trailing == [.memory, .cpu, .battery, .macBattery])

        let reopened = IslandModulePreferences(defaults: UserDefaults(suiteName: suite)!)
        precondition(reopened.arranged(slots).trailing == [.memory, .cpu, .battery, .macBattery])
        precondition(reopened.arranged([.cpu: 17]).trailing == [17])
        click("笔记本电量", in: menu())
        precondition(!preferences.isShown(.macBattery) && preferences.isShown(.battery))
        for title in ["CPU", "内存", "无线设备电量", "待审批数量", "Codex 额度", "DeepSeek 余额"] {
            click(title, in: menu())
        }
        let empty = preferences.arranged(slots)
        precondition(empty.leading.isEmpty && empty.trailing.isEmpty)
        click("恢复默认", in: menu())
        precondition(preferences.arranged(slots).trailing == [.cpu, .gpu, .memory, .battery, .macBattery])
        precondition(defaults.object(forKey: IslandModulePreferences.defaultsKey) == nil)

        let beforeSettings = changes
        var viewUpdates = 0
        let watched = preferences.objectWillChange.sink { viewUpdates += 1 }
        preferences.setShown(false, for: .codex)
        preferences.setShown(false, for: .codex)
        precondition(!preferences.isDefaultLayout && menu().item(withTitle: "Codex 额度")!.state == .off)
        precondition(!preferences.canMove(.codex, step: 1))
        preferences.move(.gpu, step: -1)
        precondition(preferences.orderedModules.filter { !$0.isLeading }.first == .gpu)
        click("Codex 额度", in: menu())
        precondition(preferences.isShown(.codex) && changes == beforeSettings + 3 && viewUpdates == 3)
        watched.cancel()
        preferences.resetLayout()
        precondition(preferences.isDefaultLayout)

        preferences.setShown(false, for: .gpu)
        preferences.setShown(false, for: .battery)
        let beforeDragging = changes
        preferences.move(.macBattery, to: .cpu)
        precondition(preferences.orderedModules.filter { !$0.isLeading } == [.macBattery, .gpu, .cpu, .battery, .memory])
        precondition(IslandModulePreferences(defaults: defaults).arranged(slots).trailing == [.macBattery, .cpu, .memory])
        preferences.move(.macBattery, to: .memory)
        precondition(preferences.orderedModules == IslandModule.allCases)
        preferences.move(.gpu, to: .cpu)
        preferences.move(.cpu, to: .battery)
        preferences.move(.cpu, to: .codex)
        preferences.move(.cpu, to: .cpu)
        precondition(changes == beforeDragging + 2 && preferences.orderedModules == IslandModule.allCases)
        print("PASS drag moves in either direction in one update and preserves hidden slots and group boundaries")

        defaults.set(["order": ["memory", "codex", "battery", "memory", "obsolete"], "hidden": ["cpu", "battery", "obsolete"]],
                     forKey: IslandModulePreferences.defaultsKey)
        let migrated = IslandModulePreferences(defaults: defaults).arranged(slots)
        precondition(migrated.leading == [.codex, .approval, .deepSeek])
        precondition(migrated.trailing == [.memory, .gpu, .macBattery])
        print("PASS module menu actions, group boundaries, persistence, missing data, all hidden, reset and independent laptop battery migration")
    }
}
