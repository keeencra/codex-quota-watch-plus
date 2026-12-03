import AppKit
import Combine

enum IslandModule: String, CaseIterable {
    case approval, codex, deepSeek, cpu, gpu, memory, battery, macBattery

    var title: String {
        switch self {
        case .approval: return "待审批数量"
        case .codex: return "Codex 额度"
        case .deepSeek: return "DeepSeek 余额"
        case .cpu: return "CPU"
        case .gpu: return "GPU"
        case .memory: return "内存"
        case .battery: return "无线设备电量"
        case .macBattery: return "笔记本电量"
        }
    }

    var isLeading: Bool {
        switch self {
        case .approval, .codex, .deepSeek: return true
        case .cpu, .gpu, .memory, .battery, .macBattery: return false
        }
    }
}

/// One preferences object supplies both wings of every visible island.
final class IslandModulePreferences: NSObject, ObservableObject {
    static let defaultsKey = "islandRibbonModules"
    let objectWillChange = ObservableObjectPublisher()
    var onChange: (() -> Void)?

    private let defaults: UserDefaults
    private(set) var orderedModules: [IslandModule]
    private var hidden: Set<IslandModule>

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.dictionary(forKey: Self.defaultsKey)
        let storedOrder = stored?["order"] as? [String] ?? []
        var seen = Set<IslandModule>()
        // Append newly introduced modules; ignore unknown or duplicate identifiers.
        orderedModules = (storedOrder.compactMap(IslandModule.init(rawValue:)) + IslandModule.allCases)
            .filter { seen.insert($0).inserted }
        let hiddenKeys = stored?["hidden"] as? [String] ?? []
        hidden = Set(hiddenKeys.compactMap(IslandModule.init(rawValue:)))
        super.init()
    }

    func isShown(_ module: IslandModule) -> Bool { !hidden.contains(module) }

    var isDefaultLayout: Bool { hidden.isEmpty && orderedModules == IslandModule.allCases }

    func setShown(_ shown: Bool, for module: IslandModule) {
        guard isShown(module) != shown else { return }
        objectWillChange.send()
        if shown { hidden.remove(module) } else { hidden.insert(module) }
        save()
    }

    func canMove(_ module: IslandModule, step: Int) -> Bool { neighbor(of: module, step: step) != nil }

    func move(_ module: IslandModule, step: Int) {
        if let target = neighbor(of: module, step: step) { move(module, to: target) }
    }

    func move(_ module: IslandModule, to target: IslandModule) {
        guard module != target else { return }
        // Reorder only visible slots on this side. Hidden slots retain their exact positions.
        let indices = orderedModules.indices.filter {
            orderedModules[$0].isLeading == module.isLeading && isShown(orderedModules[$0])
        }
        var visible = indices.map { orderedModules[$0] }
        guard let from = visible.firstIndex(of: module), let to = visible.firstIndex(of: target) else { return }
        visible.remove(at: from)
        visible.insert(module, at: to)
        objectWillChange.send()
        for (index, item) in zip(indices, visible) { orderedModules[index] = item }
        save()
    }

    func arranged<Value>(_ available: [IslandModule: Value]) -> (leading: [Value], trailing: [Value]) {
        let shown = orderedModules.filter(isShown)
        return (shown.filter(\.isLeading).compactMap { available[$0] },
                shown.filter { !$0.isLeading }.compactMap { available[$0] })
    }

    func menuItem() -> NSMenuItem {
        let root = NSMenuItem(title: "常驻模块", action: nil, keyEquivalent: "")
        let menu = NSMenu(title: root.title)
        menu.autoenablesItems = false
        addGroups(to: menu) { module in
            let item = self.actionItem(module, #selector(self.toggle(_:)))
            item.state = self.isShown(module) ? .on : .off
            return item
        }
        menu.addItem(.separator())
        menu.addItem(moveMenuItem("向左移动", step: -1))
        menu.addItem(moveMenuItem("向右移动", step: 1))
        menu.addItem(.separator())
        let resetItem = menu.addItem(withTitle: "恢复默认", action: #selector(resetLayout), keyEquivalent: "")
        resetItem.target = self
        resetItem.isEnabled = !isDefaultLayout
        root.submenu = menu
        return root
    }

    private func addGroups(to menu: NSMenu, item: (IslandModule) -> NSMenuItem) {
        for leading in [true, false] {
            if !leading { menu.addItem(.separator()) }
            let title = leading ? "左侧 · 额度与审批" : "右侧 · 性能与电量"
            let header = menu.addItem(withTitle: title, action: nil, keyEquivalent: "")
            header.isEnabled = false
            for module in orderedModules where module.isLeading == leading { menu.addItem(item(module)) }
        }
    }

    private func actionItem(_ module: IslandModule, _ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: module.title, action: action, keyEquivalent: "")
        item.target = self
        item.representedObject = module.rawValue
        return item
    }

    private func moveMenuItem(_ title: String, step: Int) -> NSMenuItem {
        let root = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        let menu = NSMenu(title: title)
        menu.autoenablesItems = false
        addGroups(to: menu) { module in
            let item = self.actionItem(module, #selector(self.moveFromMenu(_:)))
            item.tag = step
            item.isEnabled = self.canMove(module, step: step)
            return item
        }
        root.submenu = menu
        return root
    }

    private func neighbor(of module: IslandModule, step: Int) -> IslandModule? {
        guard step == -1 || step == 1 else { return nil }
        let wing = orderedModules.filter { $0.isLeading == module.isLeading && isShown($0) }
        guard let index = wing.firstIndex(of: module), wing.indices.contains(index + step) else { return nil }
        return wing[index + step]
    }

    @objc private func toggle(_ sender: NSMenuItem) {
        guard let key = sender.representedObject as? String, let module = IslandModule(rawValue: key) else { return }
        setShown(!isShown(module), for: module)
    }

    @objc private func moveFromMenu(_ sender: NSMenuItem) {
        guard let key = sender.representedObject as? String, let module = IslandModule(rawValue: key) else { return }
        move(module, step: sender.tag)
    }

    private func save() {
        defaults.set(["order": orderedModules.map(\.rawValue),
                      "hidden": orderedModules.filter(hidden.contains).map(\.rawValue)], forKey: Self.defaultsKey)
        onChange?()
    }

    @objc func resetLayout() {
        guard !isDefaultLayout else { return }
        objectWillChange.send()
        orderedModules = IslandModule.allCases
        hidden.removeAll()
        defaults.removeObject(forKey: Self.defaultsKey)
        onChange?()
    }
}
