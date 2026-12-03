import AppKit
import SwiftUI

final class IslandSettingsWindow: NSWindowController, NSWindowDelegate {
    private let onClose: () -> Void
    private let monitors: IslandMonitorStore
    private var wirelessSelected = false

    init(model: IslandSettingsModel, screen: NSScreen?, onClose: @escaping () -> Void) {
        self.onClose = onClose
        monitors = model.monitors
        let size = NSSize(width: 800, height: 560)
        let window = NSWindow(contentRect: NSRect(origin: .zero, size: size),
                              styleMask: [.titled, .closable, .miniaturizable, .resizable],
                              backing: .buffered, defer: true)
        super.init(window: window)
        window.title = "码伴设置"
        window.isReleasedWhenClosed = false
        window.animationBehavior = .utilityWindow
        let settings = IslandSettingsView(model: model) { [weak self] selected in
            guard let self else { return }
            wirelessSelected = selected
            monitors.setSettingsWirelessVisible(selected && self.window?.isVisible == true)
        }
        window.contentMinSize = NSSize(width: 660, height: 440)
        window.setContentSize(size)
        window.delegate = self
        let frameName = "CodeCompanionIslandSettings"
        if !window.setFrameUsingName(frameName), let area = (screen ?? NSScreen.main)?.visibleFrame {
            let frame = window.frame
            window.setFrameOrigin(NSPoint(x: area.midX - frame.width / 2, y: area.midY - frame.height / 2))
        }
        window.setFrameAutosaveName(frameName)
        applyTheme(model.appearance.theme)
        // The window owns sizing. Avoid asking SwiftUI to measure minimum,
        // ideal and maximum content sizes before laying out the saved frame.
        let host = NSHostingView(rootView: settings)
        host.sizingOptions = []
        window.contentView = host
    }

    required init?(coder: NSCoder) { nil }

    func applyTheme(_ theme: IslandSettingsTheme) {
        switch theme {
        case .system: window?.appearance = nil
        case .light: window?.appearance = NSAppearance(named: .aqua)
        case .dark: window?.appearance = NSAppearance(named: .darkAqua)
        }
    }

    func present() {
        if window?.isMiniaturized == true { window?.deminiaturize(nil) }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
        monitors.setSettingsWirelessVisible(wirelessSelected)
    }

    func windowDidMiniaturize(_ notification: Notification) { monitors.setSettingsWirelessVisible(false) }
    func windowDidDeminiaturize(_ notification: Notification) { monitors.setSettingsWirelessVisible(wirelessSelected) }
    func windowWillClose(_ notification: Notification) {
        monitors.setSettingsWirelessVisible(false)
        onClose()
    }
}
