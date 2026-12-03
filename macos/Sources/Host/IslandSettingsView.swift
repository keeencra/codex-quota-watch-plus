import SwiftUI
import UniformTypeIdentifiers

private enum SettingsPage: String, CaseIterable {
    case general = "通用", appearance = "外观", position = "位置", modules = "常驻模块"
    case quota = "AI 额度", performance = "系统性能", wireless = "无线设备"
    case about = "关于"

    var symbol: String {
        switch self {
        case .general: return "gearshape.fill"
        case .appearance: return "circle.lefthalf.filled"
        case .position: return "display"
        case .modules: return "square.grid.2x2.fill"
        case .quota: return "gauge.with.dots.needle.50percent"
        case .performance: return "waveform.path.ecg"
        case .wireless: return DeviceIcon.wireless.rawValue
        case .about: return "info"
        }
    }

    var color: Color {
        switch self {
        case .general: return .gray
        case .appearance: return .purple
        case .position: return .blue
        case .modules: return .indigo
        case .quota: return .green
        case .performance: return .teal
        case .wireless: return .cyan
        case .about: return .gray
        }
    }
}

struct IslandSettingsView: View {
    let model: IslandSettingsModel
    let onWirelessSelection: (Bool) -> Void
    @State private var page: SettingsPage = .modules

    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                List(selection: $page) {
                    Section("灵动岛") { destinations([.general, .appearance, .position, .modules]) }
                    Section("功能") { destinations([.quota, .performance, .wireless]) }
                }
                .listStyle(.sidebar)
                .accessibilityLabel("设置分类")

                Divider().padding(.horizontal, 12)
                Button {
                    page = .about
                } label: {
                    sidebarLabel(.about)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                        .background(page == .about ? Color.primary.opacity(0.10) : .clear,
                                    in: RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("IslandSettingsAbout")
                .accessibilityAddTraits(page == .about ? .isSelected : [])
                .padding(8)
            }
            .frame(width: 160)
            Divider()
            VStack(alignment: .leading, spacing: 14) {
                Text(page.rawValue)
                    .font(.system(size: 24, weight: .bold))
                    .padding(.horizontal, 25)
                    .padding(.top, 22)
                    .accessibilityAddTraits(.isHeader)
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        switch page {
                        case .general:
                            GeneralSettings(preferences: model.appearance)
                        case .appearance:
                            AppearanceSettings(preferences: model.appearance)
                        case .position:
                            PositionSettings(model: model)
                        case .modules:
                            ModuleSettings(modules: model.modules)
                        case .quota:
                            QuotaSettings(model: model, modules: model.modules)
                        case .performance:
                            PerformanceSettings(modules: model.modules)
                        case .wireless:
                            WirelessSettings(modules: model.modules, pins: model.pins, monitors: model.monitors)
                        case .about:
                            AboutSettings()
                        }
                    }
                    .padding(.horizontal, 25)
                    .padding(.top, 2)
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .id(page)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .onChange(of: page) { _, selected in onWirelessSelection(selected == .wireless) }
    }

    @ViewBuilder private func destinations(_ pages: [SettingsPage]) -> some View {
        ForEach(pages, id: \.self) { item in
            sidebarLabel(item).tag(item)
        }
    }

    private func sidebarLabel(_ item: SettingsPage) -> some View {
        Label {
            Text(item.rawValue)
        } icon: {
            Image(systemName: item.symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(item.color, in: RoundedRectangle(cornerRadius: 6))
        }
        .padding(.vertical, 2)
    }
}

struct SettingsGroup<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(.headline).foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 0) { content }
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.primary.opacity(0.07)))
        }
    }
}

private struct SettingsRow<Control: View>: View {
    let title: String
    var detail: String? = nil
    var icon: DeviceIcon? = nil
    @ViewBuilder var control: Control

    var body: some View {
        HStack(spacing: 14) {
            if let icon {
                Image(systemName: icon.rawValue)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 25)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.body.weight(.medium))
                if let detail {
                    Text(detail).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            control
        }
        .padding(.vertical, 11)
        .frame(minHeight: 40)
    }
}

private struct GeneralSettings: View {
    @ObservedObject var preferences: IslandAppearancePreferences

    var body: some View {
        SettingsGroup(title: "鼠标交互") {
            SettingsRow(title: "悬停展开", detail: "将指针停在横条上，查看任务状态和剩余额度。") {
                Toggle("悬停展开", isOn: $preferences.hoverEnabled)
                    .labelsHidden().toggleStyle(.switch)
                    .accessibilityLabel("悬停展开")
            }
        }
    }
}

private struct AppearanceSettings: View {
    @ObservedObject var preferences: IslandAppearancePreferences
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        SettingsGroup(title: "设置窗口") {
            SettingsRow(title: "主题") {
                Picker("主题", selection: $preferences.theme) {
                    Text("跟随系统").tag(IslandSettingsTheme.system)
                    Text("浅色").tag(IslandSettingsTheme.light)
                    Text("深色").tag(IslandSettingsTheme.dark)
                }
                .labelsHidden().pickerStyle(.segmented).fixedSize()
                .accessibilityLabel("设置窗口主题")
            }
        }
        SettingsGroup(title: "屏幕顶部横条") {
            SettingsRow(title: "无刘海屏幕的外形", detail: "MacBook 内屏沿用实体刘海轮廓。") {
                Picker("横条外形", selection: $preferences.flatShape) {
                    Text("刘海").tag(IslandFlatShape.notch)
                    Text("胶囊").tag(IslandFlatShape.capsule)
                }
                .labelsHidden().pickerStyle(.segmented).fixedSize()
                .accessibilityLabel("无刘海屏幕的外形")
            }
            Divider()
            SettingsRow(title: "毛玻璃背景",
                        detail: reduceTransparency ? "系统已开启「减少透明度」，岛体当前使用实色背景。" : "模糊岛体后方的桌面和窗口。") {
                Toggle("毛玻璃背景", isOn: $preferences.glassEnabled)
                    .labelsHidden().toggleStyle(.switch)
                    .accessibilityLabel("毛玻璃背景")
                    .accessibilityIdentifier("IslandGlassToggle")
            }
            Divider()
            scaleControls
        }
    }

    private var scaleControls: some View {
        let range = IslandAppearancePreferences.scaleRange
        let step = IslandAppearancePreferences.scaleStep
        let original = IslandAppearancePreferences.defaultScalePercent
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Text("灵动岛大小").font(.body.weight(.medium))
                Spacer()
                Text("\(preferences.scalePercent)%").monospacedDigit()
                Button("恢复 100%") { preferences.scalePercent = original }
                    .controlSize(.small)
                    .disabled(preferences.scalePercent == original)
                    .accessibilityIdentifier("IslandScaleReset")
            }
            HStack(spacing: 8) {
                scaleButton(symbol: "minus", label: "缩小灵动岛", step: -step, limit: range.lowerBound)
                Slider(value: Binding(get: { Double(preferences.scalePercent) },
                                      set: { preferences.scalePercent = Int($0.rounded()) }),
                       in: Double(range.lowerBound)...Double(range.upperBound), step: Double(step)) {
                    Text("灵动岛大小")
                }
                .labelsHidden()
                .accessibilityLabel("灵动岛大小")
                .accessibilityValue("\(preferences.scalePercent)%")
                .accessibilityIdentifier("IslandScaleSlider")
                scaleButton(symbol: "plus", label: "放大灵动岛", step: step, limit: range.upperBound)
            }
        }
        .padding(.vertical, 11)
    }

    private func scaleButton(symbol: String, label: String, step: Int, limit: Int) -> some View {
        Button {
            preferences.scalePercent += step
        } label: {
            Image(systemName: symbol).frame(width: 14, height: 16)
        }
        .controlSize(.small)
        .disabled(preferences.scalePercent == limit)
        .help(label)
        .accessibilityLabel(label)
    }
}

private struct PositionSettings: View {
    @ObservedObject var model: IslandSettingsModel

    var body: some View {
        SettingsGroup(title: "显示器") {
            SettingsRow(title: "显示在哪个屏幕") {
                Picker("显示在哪个屏幕", selection: Binding(get: { model.selectedDisplay }, set: model.chooseDisplay)) {
                    ForEach(model.displays, id: \.id) { choice in Text(choice.title).tag(choice.id) }
                }
                .labelsHidden().frame(maxWidth: 290)
                .accessibilityLabel("显示在哪个屏幕")
            }
        }
        Text("选择「所有屏幕」可同时显示。指定的屏幕断开时，码伴会暂时移到可用屏幕，重新连接后回到原位。")
            .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
}

private struct ModuleDrag: Codable, Transferable {
    let key: String
    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: UTType(exportedAs: "local.codex.usagebar.ribbon-module"))
    }
}

private struct ModuleSettings: View {
    @ObservedObject var modules: IslandModulePreferences
    @State private var dropTarget: IslandModule?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("常驻顺序").font(.headline).foregroundStyle(.secondary)
                Spacer()
                Button("恢复默认", action: modules.resetLayout)
                    .controlSize(.small).disabled(modules.isDefaultLayout)
            }
            ViewThatFits(in: .horizontal) {
                preview(showsNames: true).fixedSize()
                preview(showsNames: false)
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Color(white: 0.085), in: RoundedRectangle(cornerRadius: 12))
            .accessibilityElement(children: .contain)
            .accessibilityLabel("常驻顺序预览")
            Text("拖动图标可调整同侧顺序。").font(.caption).foregroundStyle(.secondary)
        }
        wing("左侧 · 额度与审批", leading: true)
        wing("右侧 · 性能与电量", leading: false)
    }

    private func preview(showsNames: Bool) -> some View {
        HStack(spacing: 6) {
            previewWing(leading: true, showsNames: showsNames)
            Rectangle().fill(Color.white.opacity(0.22)).frame(width: 1, height: 16)
            previewWing(leading: false, showsNames: showsNames)
        }
    }

    @ViewBuilder private func previewWing(leading: Bool, showsNames: Bool) -> some View {
        let shown = modules.orderedModules.filter { $0.isLeading == leading && modules.isShown($0) }
        if shown.isEmpty {
            Text("已隐藏").font(.caption).foregroundStyle(.white.opacity(0.5))
        } else {
            HStack(spacing: 1) {
                ForEach(shown, id: \.self) { module in
                    HStack(spacing: 3) {
                        ModuleGlyph(module: module)
                        if showsNames { Text(module.shortTitle).font(.caption.weight(.medium)).foregroundStyle(.white) }
                    }
                    .padding(.horizontal, 4)
                    .frame(minWidth: 24, minHeight: 30)
                    .background(.white.opacity(dropTarget == module ? 0.20 : 0.0), in: RoundedRectangle(cornerRadius: 6))
                    .contentShape(Rectangle())
                    .help(module.title)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(module.title)
                    .draggable(ModuleDrag(key: module.rawValue))
                    .dropDestination(for: ModuleDrag.self) { items, _ in
                        guard items.count == 1, let key = items.first?.key,
                              let origin = IslandModule(rawValue: key), origin != module,
                              origin.isLeading == module.isLeading, modules.isShown(origin) else { return false }
                        modules.move(origin, to: module)
                        return true
                    } isTargeted: { active in
                        if active { dropTarget = module }
                        else if dropTarget == module { dropTarget = nil }
                    }
                }
            }
        }
    }

    private func wing(_ title: String, leading: Bool) -> some View {
        let items = modules.orderedModules.filter { $0.isLeading == leading }
        return SettingsGroup(title: title) {
            ForEach(items, id: \.self) { module in
                if module != items.first { Divider() }
                HStack(spacing: 10) {
                    ModuleGlyph(module: module).frame(width: 20)
                    Text(module.title)
                    Spacer()
                    ForEach([-1, 1], id: \.self) { step in
                        let action = module.title + (step < 0 ? "向左移动" : "向右移动")
                        Button {
                            modules.move(module, step: step)
                        } label: {
                            Image(systemName: step < 0 ? "chevron.left" : "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .frame(width: 20, height: 22)
                        }
                        .buttonStyle(.borderless)
                        .disabled(!modules.canMove(module, step: step))
                        .help(action).accessibilityLabel(action)
                    }
                    ModuleSwitch(module: module, modules: modules)
                }
                .frame(minHeight: 38)
            }
        }
    }
}

private extension IslandModule {
    var shortTitle: String {
        switch self {
        case .approval: return "审批"
        case .codex: return "Codex"
        case .deepSeek: return "DeepSeek"
        case .cpu: return "CPU"
        case .gpu: return "GPU"
        case .memory: return "内存"
        case .battery: return "外设"
        case .macBattery: return "Mac"
        }
    }

    var settingsColor: Color {
        switch self {
        case .approval, .memory: return .orange
        case .codex, .deepSeek, .macBattery: return .blue
        case .cpu: return .teal
        case .gpu: return .purple
        case .battery: return .green
        }
    }
}

private struct ModuleGlyph: View {
    let module: IslandModule
    private static let whale = Bundle.main.url(forResource: "DeepSeekWhale", withExtension: "svg")
        .flatMap { NSImage(contentsOf: $0) }

    var body: some View {
        Group {
            switch module {
            case .deepSeek:
                if let image = Self.whale {
                    Image(nsImage: image).resizable().scaledToFit()
                } else {
                    Image(systemName: "yensign.circle")
                }
            case .battery:
                Image(systemName: DeviceIcon.wireless.rawValue)
            case .macBattery:
                Image(systemName: "laptopcomputer")
            default:
                ZStack {
                    Circle().strokeBorder(module.settingsColor.opacity(0.28), lineWidth: 1.7)
                    Circle().trim(from: 0, to: 0.70).stroke(style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                        .rotationEffect(.degrees(-90)).padding(1)
                    Text(module == .approval ? "!" : module == .memory ? "M" : module == .gpu ? "G" : "C")
                        .font(.system(size: 8, weight: .bold))
                }
            }
        }
        .frame(width: 16, height: 16)
        .foregroundStyle(module.settingsColor)
        .accessibilityHidden(true)
    }
}

private struct ModuleSwitch: View {
    let module: IslandModule
    @ObservedObject var modules: IslandModulePreferences

    var body: some View {
        Toggle(module.title, isOn: Binding(get: { modules.isShown(module) }, set: { modules.setShown($0, for: module) }))
            .labelsHidden().toggleStyle(.switch)
            .accessibilityLabel(module.title)
    }
}

private struct QuotaSettings: View {
    @ObservedObject var model: IslandSettingsModel
    @ObservedObject var modules: IslandModulePreferences

    var body: some View {
        SettingsGroup(title: "常驻显示") {
            SettingsRow(title: "Codex 额度", detail: model.codexText) {
                ModuleSwitch(module: .codex, modules: modules)
            }
            Divider()
            SettingsRow(title: "DeepSeek 余额", detail: model.deepSeekText) {
                ModuleSwitch(module: .deepSeek, modules: modules)
            }
        }
        HStack {
            Button(action: model.refreshQuota) {
                Label(model.quotaRefreshing ? "正在刷新…" : "刷新额度", systemImage: "arrow.clockwise")
            }
            .disabled(model.quotaRefreshing)
            Spacer()
        }
    }
}

private struct PerformanceSettings: View {
    @ObservedObject var modules: IslandModulePreferences

    var body: some View {
        SettingsGroup(title: "常驻性能圆环") {
            ForEach([IslandModule.cpu, .gpu, .memory], id: \.self) { module in
                if module != .cpu { Divider() }
                SettingsRow(title: module.title, detail: module == .cpu ? "处理器使用率" : module == .gpu ? "图形处理器使用率" : "已用内存占比") {
                    ModuleSwitch(module: module, modules: modules)
                }
            }
        }
        Text("悬停横条，切到「系统性能」查看最近 60 秒的曲线。")
            .font(.callout).foregroundStyle(.secondary)
    }
}

private struct WirelessSettings: View {
    @ObservedObject var modules: IslandModulePreferences
    @ObservedObject var pins: WirelessRibbonPreferences
    @ObservedObject var monitors: IslandMonitorStore

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SettingsGroup(title: "常驻电量") {
                SettingsRow(title: "无线设备电量") { ModuleSwitch(module: .battery, modules: modules) }
                Divider()
                SettingsRow(title: "笔记本电量", detail: monitors.macBattery.map { "当前电量 \($0)%" } ?? "有内建电池时显示。") {
                    ModuleSwitch(module: .macBattery, modules: modules)
                }
            }
            deviceList
        }
    }

    private var deviceList: some View {
        let devices = pins.choices(report: monitors.wireless)
        return SettingsGroup(title: "常驻设备") {
            SettingsRow(title: pins.isAutomatic ? "自动显示电量最低的设备" : "已固定 \(devices.filter(\.isPinned).count) / 2 台",
                        detail: "可从下方固定最多两台设备。") {
                if !pins.isAutomatic { Button("恢复自动", action: pins.useAutomatic).controlSize(.small) }
            }
            ForEach(devices, id: \.id) { choice in
                Divider()
                SettingsRow(title: choice.name, detail: choice.connected ? "已连接" : "未连接", icon: choice.icon) {
                    Toggle("固定 " + choice.name, isOn: Binding(get: { choice.isPinned }, set: { pins.setPinned($0, choice: choice) }))
                        .labelsHidden().toggleStyle(.switch)
                        .disabled(!pins.canToggle(choice))
                        .accessibilityLabel("固定 " + choice.name)
                }
            }
            if devices.isEmpty {
                Divider()
                Text(monitors.wireless.status.isEmpty ? "没有可固定的蓝牙设备" : monitors.wireless.status)
                    .font(.callout).foregroundStyle(.secondary).padding(.vertical, 12)
            }
        }
    }
}
