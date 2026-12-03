import Combine
import Foundation

struct SettingsDisplayChoice: Identifiable, Equatable {
    let id: String
    let title: String
}

enum IslandSettingsTheme: String, CaseIterable {
    case system, light, dark
}

enum IslandFlatShape: String, CaseIterable {
    case notch, capsule
}

final class IslandAppearancePreferences: ObservableObject {
    static let scaleRange = 80...140
    static let scaleStep = 5
    static let defaultScalePercent = 100

    private let defaults: UserDefaults
    var onChange: (() -> Void)?

    @Published var theme: IslandSettingsTheme {
        didSet {
            guard oldValue != theme else { return }
            defaults.set(theme.rawValue, forKey: "islandSettingsTheme")
            onChange?()
        }
    }
    @Published var flatShape: IslandFlatShape {
        didSet {
            guard oldValue != flatShape else { return }
            defaults.set(flatShape.rawValue, forKey: "islandExternalShape")
            onChange?()
        }
    }
    @Published var hoverEnabled: Bool {
        didSet {
            guard oldValue != hoverEnabled else { return }
            defaults.set(hoverEnabled, forKey: "islandHoverEnabled")
            onChange?()
        }
    }

    @Published var glassEnabled: Bool {
        didSet {
            guard oldValue != glassEnabled else { return }
            defaults.set(glassEnabled, forKey: "islandGlassEnabled")
            onChange?()
        }
    }

    @Published private var storedScalePercent: Int
    var scalePercent: Int {
        get { storedScalePercent }
        set {
            let value = Self.normalizedScale(newValue)
            guard value != storedScalePercent else { return }
            storedScalePercent = value
            defaults.set(value, forKey: "islandScalePercent")
            onChange?()
        }
    }

    private static func normalizedScale(_ value: Int) -> Int {
        let bounded = min(max(value, scaleRange.lowerBound), scaleRange.upperBound)
        return (bounded + scaleStep / 2) / scaleStep * scaleStep
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        theme = defaults.string(forKey: "islandSettingsTheme").flatMap(IslandSettingsTheme.init(rawValue:)) ?? .system
        flatShape = defaults.string(forKey: "islandExternalShape").flatMap(IslandFlatShape.init(rawValue:)) ?? .notch
        hoverEnabled = defaults.object(forKey: "islandHoverEnabled") as? Bool ?? true
        glassEnabled = defaults.object(forKey: "islandGlassEnabled") as? Bool ?? false
        if let number = defaults.object(forKey: "islandScalePercent") as? NSNumber,
           CFGetTypeID(number) != CFBooleanGetTypeID(), let value = number as? Int {
            storedScalePercent = Self.normalizedScale(value)
        } else {
            storedScalePercent = Self.defaultScalePercent
        }
    }
}

@preconcurrency @MainActor
final class IslandSettingsModel: ObservableObject {
    @Published var displays: [SettingsDisplayChoice] = []
    @Published var selectedDisplay = ""
    @Published var codexText = "正在读取"
    @Published var deepSeekText = "正在读取"
    @Published var quotaRefreshing = false

    let modules: IslandModulePreferences
    let monitors: IslandMonitorStore
    var pins: WirelessRibbonPreferences { monitors.wirelessPins }
    let appearance: IslandAppearancePreferences
    let chooseDisplay: (String) -> Void
    let refreshQuota: () -> Void

    init(modules: IslandModulePreferences, monitors: IslandMonitorStore, appearance: IslandAppearancePreferences,
         chooseDisplay: @escaping (String) -> Void, refreshQuota: @escaping () -> Void) {
        self.modules = modules
        self.monitors = monitors
        self.appearance = appearance
        self.chooseDisplay = chooseDisplay
        self.refreshQuota = refreshQuota
    }
}
