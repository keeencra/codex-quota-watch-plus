func spin(_ duration: TimeInterval) { RunLoop.main.run(until: Date().addingTimeInterval(duration)) }
func verify(_ value: Bool, _ label: String) {
  print(value ? "PASS" : "FAIL", label)
  if !value { exit(2) }
}
func buttons(_ view: NSView) -> [NSButton] {
  var result = view.subviews.flatMap { buttons($0) }
  if let b = view as? NSButton { result.append(b) }
  return result
}
extension AppDelegate {
  func exercise(_ directory: URL) throws {
    configureNotchActions()
    let card = IslandCard(frame: NSRect(x: 0, y: 0, width: 490, height: 220))
    var fixedDevice: String?
    card.pinState = { ($0.id == fixedDevice, true) }
    card.onPin = { device, on in fixedDevice = on ? device.id : nil }
    card.overview = IslandHoverOverview(wireless: WirelessReport(devices: [
        WirelessAccessory(id: "bt:mock", name: "Mouse", detail: "", receiver: false, batteryPercent: 0),
        WirelessAccessory(id: "usb:mock", name: "Receiver", detail: "", receiver: true)
    ]), macBattery: 85)
    card.selectedPage = .wireless
    guard let pin = card.deviceControls.first as? NSSwitch, let cycle = card.deviceControls.last as? NSButton else {
        verify(false, "wireless card exposes its controls"); return
    }
    pin.state = .on
    pin.sendAction(pin.action, to: pin.target)
    verify(fixedDevice == "bt:mock" && card.pageAccessibilityLabel.contains("0%"), "pin applies to the selected device, including a true zero reading")
    cycle.performClick(nil)
    verify(pin.isHidden && card.pageAccessibilityLabel.contains("未上报电量"), "receiver has no fabricated charge or pin")
    cycle.performClick(nil)
    verify(!pin.isHidden && card.pageAccessibilityLabel.contains("85%"), "device switch reaches the Mac battery")
    card.selectedPage = .quota
    verify(card.deviceControls.isEmpty, "device controls are hidden on other hover pages")
    let snapshotFile = directory.appendingPathComponent(
      "Library/Application Support/CodexQuotaWatch/needs-you-snapshot.json")
    try FileManager.default.createDirectory(
      at: snapshotFile.deletingLastPathComponent(), withIntermediateDirectories: true)
    func refreshFixture(_ ids: [String], age: Double = 0) throws {
      let stamp = ISO8601DateFormatter().string(from: Date().addingTimeInterval(-age))
      let items = ids.map { id in
        [
          "id": id, "kind": "approval", "title": "测试项目 · 操作 " + id, "project": "测试项目",
          "status": "needs_approval", "summary": "隔离测试 " + id, "updated_at": stamp,
        ]
      }
      let data: [String: Any] = [
        "state": ids.isEmpty ? "idle" : "needs_you", "count": ids.count,
        "approval_count": ids.count, "input_count": 0, "attention_count": 0, "running_count": 0,
        "updated_at": stamp, "items": items,
      ]
      try JSONSerialization.data(withJSONObject: data).write(to: snapshotFile, options: .atomic)
      refreshNeedsYou()
      spin(0.15)
    }
    let displays = activeDisplays()
    let all = IslandDisplay.targets(from: displays, preferred: IslandDisplay.allScreens)
    verify(all.map(\.key) == displays.map(\.key), "all screens selects every connected display")
    updateDisplayPicker(displays, preferred: IslandDisplay.allScreens)
    verify(displayPicker.selectedItem?.title == "所有屏幕" && displayPicker.itemArray.count == displays.count + 2,
           "all screens is selectable without an offline warning")
    showIslands(on: all)
    if all.count >= 2 {
      let first = islands[all[0].key]!, second = islands[all[1].key]!
      try refreshFixture(["Display A", "Display B"])
      for (display, island) in [(all[0], first), (all[1], second)] {
        _ = island.content.accessibilityPerformPress()
        spin(0.35)
        verify(approvalPreview.isShown && approvalPreview.contentViewController?.view.window?.screen == display.screen,
               "approval picker follows the clicked ribbon")
      }
      showIslands(on: [all[0]])
      spin(0.25)
      verify(!approvalPreview.isShown && !second.panel.isVisible && first.panel.isVisible, "removing the anchor closes only its island and picker")
      showIslands(on: all)
      verify(islands.count == all.count && islands[all[0].key] === first, "reconnecting restores every island without duplicating survivors")
      try refreshFixture([])
      for display in all.prefix(2) {
        let island = islands[display.key]!
        island.setExpanded(true)
        spin(0.35)
        verify(island.hoverPage == .quota && island.quota.view.window?.title == "码伴灵动岛" && island.quota.view.window?.screen == display.screen,
               "each screen has its own quota hover page")
      }
      closeIslandPopovers()
    }
    showIslands(on: [])
    let notch = makeIsland()
    islands["fixture"] = notch
    activeIsland = notch
    if let flat = displays.first(where: { !$0.builtIn && $0.screen.safeAreaInsets.top == 0 }) {
      verify(IslandDisplay.selected(from: [flat], preferred: nil)?.key == flat.key,
             "external-only routing selects the available flat screen")
      verify(IslandDisplay.selected(from: displays, preferred: flat.key)?.key == flat.key,
             "an explicit choice selects the external screen with the lid open")
      let host = notch.panel
      notch.show(on: flat.screen)
      let compact = host.frame
      verify(flat.screen.frame.contains(compact) && abs(flat.screen.frame.maxY - compact.maxY) <= 1 && abs(compact.midX - flat.screen.frame.midX) <= 1,
             "external ribbon sits flush with the top at the horizontal center")
      let topCorner = NSPoint(x: 5, y: compact.height - 0.5)
      func coversTopCorner() -> Bool {
        (notch.content.layer?.mask as? CAShapeLayer)?.path?.contains(topCorner) == true
      }
      verify(coversTopCorner(), "default notch shoulders fill the top edge")
      let transparencyAllowed = !NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency
      notch.setGlassEnabled(true)
      let externalGlass = notch.content.subviews.compactMap { $0 as? NSVisualEffectView }.first
      verify(transparencyAllowed ? externalGlass?.blendingMode == .behindWindow && externalGlass?.maskImage != nil : externalGlass == nil,
             "flat-screen glass uses a shaped behind-window material when transparency is allowed")
      notch.setGlassEnabled(false)
      verify(notch.content.subviews.allSatisfy { !($0 is NSVisualEffectView) },
             "returning to solid removes the composited material")
      notch.applyAppearance(hoverEnabled: true, flatShape: .capsule)
      verify(!coversTopCorner(), "capsule rounds the external ribbon's upper corners")
      notch.applyAppearance(hoverEnabled: true, flatShape: .notch)
      let gear = buttons(notch.content).first { $0.identifier?.rawValue == "IslandSettingsButton" }
      verify(gear?.isHidden == true, "compact island hides its settings button")
      notch.updateRibbon(leading: [], trailing: [])
      let emptyWidth = host.frame.width
      verify(emptyWidth >= 36, "an empty ribbon still offers a context-menu target")
      notch.updateRibbon(leading: [RibbonSlot(.gauge("C"),"50%",.systemBlue, label: "Codex", page: .quota)],
                         trailing: [RibbonSlot(.gauge("C"),"12%",.systemTeal, label: "CPU", page: .performance)])
      verify(host.frame.width > emptyWidth, "compact width follows the displayed modules")
      host.display()
      let groups = notch.content.subviews.compactMap { $0 as? IslandRibbon }
      verify(groups.count == 2 && groups.contains { $0.page(at: CGPoint(x: $0.bounds.midX, y: $0.bounds.midY)) == .performance },
             "the compact CPU ring has a direct performance-page hit target")
      try refreshFixture(["X", "Y"])
      let occupied = host.frame
      notch.setExpanded(true)
      spin(0.66)
      verify(host === notch.panel && host.frame.width >= occupied.width && host.frame.height > occupied.height &&
             abs(host.frame.maxY - occupied.maxY) <= 1, "the same external window expands from its top edge")
      verify(NSApp.windows.filter { $0.isVisible && $0.title == host.title }.count == 1,
             "only one island window is visible on a flat screen")
      guard let gear else { verify(false, "expanded card has a native settings button"); return }
      host.contentView?.layoutSubtreeIfNeeded()
      let gearCenter = gear.convert(NSPoint(x: gear.bounds.midX, y: gear.bounds.midY), to: notch.content)
      verify(!gear.isHidden && notch.content.hitTest(gearCenter) === gear &&
             (notch.content.accessibilityChildren() as? [NSView])?.contains(gear) == true,
             "visible gear accepts pointer and accessibility input")
      guard let previous = buttons(notch.content).first(where: { $0.identifier?.rawValue == "IslandHoverPrevious" }),
            let next = buttons(notch.content).first(where: { $0.identifier?.rawValue == "IslandHoverNext" }) else {
        verify(false, "hover card exposes both page controls"); return
      }
      let expandedFrame = host.frame
      for (button, page) in [(previous, IslandPage.wireless), (next, .quota), (next, .performance)] {
        let center = button.convert(NSPoint(x: button.bounds.midX, y: button.bounds.midY), to: notch.content)
        verify(notch.content.hitTest(center) === button && !button.isHidden, "page arrow is clickable")
        _ = button.accessibilityPerformPress()
        spin(0.6)
        verify(notch.hoverPage == page && (notch.content.accessibilityValue() as? String)?.hasPrefix(page.title) == true &&
               host.frame.maxY == expandedFrame.maxY && (page == .quota ? host.frame.height == expandedFrame.height : host.frame.height != expandedFrame.height) && !approvalPreview.isShown,
               "turning a hover page keeps the card open and wraps in either direction")
      }
      let body = NSPoint(x: notch.content.bounds.midX, y: 40)
      verify(notch.content.onPressAt?(body) == true && notch.hoverPage == .performance,
             "clicking the performance page keeps it selected")
      _ = previous.accessibilityPerformPress()
      var settingsPresses = 0
      notch.onSettings = { settingsPresses += 1 }
      _ = gear.accessibilityPerformPress()
      verify(settingsPresses == 1, "settings press fires without opening quota or approvals")
      for scale: CGFloat in [0.8, 1.4, 1] {
        notch.setIslandScale(scale)
        host.contentView?.layoutSubtreeIfNeeded()
        let enlargedGear = gear.convert(gear.bounds, to: notch.content)
        let center = NSPoint(x: enlargedGear.midX, y: enlargedGear.midY)
        verify(abs(host.frame.maxY - flat.screen.frame.maxY) <= 1 && abs(host.frame.midX - flat.screen.frame.midX) <= 1 &&
               abs(enlargedGear.width - 30 * scale) <= 1 && notch.content.bounds.contains(enlargedGear) &&
               notch.content.hitTest(center) === gear,
               "external expanded card and gear keep their scaled size and hit target at \(scale)")
      }
      notch.content.menuDidClose(NSMenu())
      spin(0.45)
      verify(host.frame == occupied, "dismissing the context menu collapses the external preview")
      for scale: CGFloat in [0.8, 1.4, 1] {
        notch.setIslandScale(scale)
        let current = host.frame
        let ribbon = groups[0]
        let drawnWidth = ribbon.convert(ribbon.bounds, to: notch.content).width
        verify(abs(current.height - round(occupied.height * scale)) <= 1 &&
               abs(current.width - occupied.width * scale) <= 2 && abs(drawnWidth - ribbon.bounds.width * scale) <= 1,
               "external compact ribbon scales its text, width and height at \(scale)")
      }
      notch.setExpanded(true)
      spin(0.45)
      notch.applyAppearance(hoverEnabled: false, flatShape: .notch)
      spin(0.45)
      verify(host.frame == occupied && gear.isHidden && notch.content.settingsMenu?() != nil,
             "disabling hover collapses the external island and preserves context settings")
      notch.applyAppearance(hoverEnabled: true, flatShape: .notch)
      _ = notch.content.accessibilityPerformPress()
      spin(0.25)
      verify(approvalPreview.isShown && approvalPreview.contentViewController?.view.window?.screen == flat.screen,
             "click opens the approval selector on the external display")
      try refreshFixture([])
      spin(0.45)
      // Visiting wireless can make battery readings available between samples.
      // Compare with the compact frame of the modules that are now present.
      let currentGroups = groups.sorted { $0.frame.minX < $1.frame.minX }
      let expectedCompact = IslandPlacement(on: flat.screen).band(leading: currentGroups[0].preferredWidth,
                                                                  trailing: currentGroups[1].preferredWidth, scale: 1).frame
      verify(!approvalPreview.isShown && notch.hoverPage == nil && host.frame == expectedCompact,
             "expired external approval returns to compact island")
      notch.hide()
    }
    guard let screen = NSScreen.screens.first(where: { $0.auxiliaryTopLeftArea != nil }) else {
      print("SKIP: this interaction test requires a Mac with an active built-in notch display")
      return
    }
    guard let builtIn = displays.first(where: { $0.builtIn && $0.screen == screen }) else {
      print("SKIP: the camera housing is not on an active built-in display")
      return
    }
    verify(IslandDisplay.selected(from: displays, preferred: nil)?.key == builtIn.key,
           "automatic placement uses the physical notch with the current displays")
    verify(IslandDisplay.selected(from: [builtIn], preferred: nil)?.key == builtIn.key,
           "automatic placement still uses the same physical notch on a single display")
    notch.show(on: screen)
    guard let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea,
          let shoulder = notch.placement?.left else {
      verify(false, "camera housing exposes both shoulders")
      return
    }
    verify(abs(shoulder.maxX - left.maxX) <= 1 && abs(notch.panel.frame.minX - right.minX) <= 1,
           "status and quota sit flush against the two sides of the physical camera housing")
    guard let surface = NSApp.windows.first(where: { $0.title == "码伴刘海外形" && $0.isVisible && $0.screen == screen }),
          let path = (surface.contentView?.layer?.mask as? CAShapeLayer)?.path else {
      verify(false, "built-in screen draws a continuous silhouette")
      return
    }
    let cameraCenter = NSPoint(x: (left.maxX + right.minX) / 2, y: notch.panel.frame.midY)
    notch.setGlassEnabled(true)
    if !NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency {
      let sharedGlass = surface.contentView?.subviews.compactMap { $0 as? NSVisualEffectView }.first
      verify(sharedGlass?.maskImage != nil && surface.ignoresMouseEvents &&
             notch.content.subviews.allSatisfy { !($0 is NSVisualEffectView) },
             "notched screen shares a click-through material below its interactive shoulders")
    }
    notch.setGlassEnabled(false)
    notch.applyAppearance(hoverEnabled: true, flatShape: .capsule)
    verify(surface.ignoresMouseEvents && surface.frame.contains(cameraCenter) &&
           path == (surface.contentView?.layer?.mask as? CAShapeLayer)?.path &&
           path.contains(surface.convertPoint(fromScreen: cameraCenter)),
           "a single click-through black surface covers the gap between both shoulders")
    notch.updateRibbon(leading: [RibbonSlot(.gauge("C"), "50%", .systemBlue, label: "Codex", page: .quota)],
                       trailing: [RibbonSlot(.gauge("G"), "20%", .systemPurple, label: "GPU", page: .performance, metric: .gpu)])
    let defaultRightWidth = notch.panel.frame.width
    for scale: CGFloat in [0.8, 1.4, 1] {
      notch.setIslandScale(scale)
      let target = notch.content.bounds
      let hit = notch.content.onPressAt?(NSPoint(x: target.midX, y: target.midY))
      verify(abs(notch.panel.frame.minX - right.minX) <= 1 &&
             abs(notch.panel.frame.height - screen.safeAreaInsets.top) <= 1 &&
             abs(notch.panel.frame.width - defaultRightWidth * scale) <= 1 &&
             surface.ignoresMouseEvents && surface.frame.contains(cameraCenter) && hit == true,
             "physical notch retains its camera gap, fixed height and scaled GPU click target at \(scale)")
    }
    try refreshFixture(["A", "B", "C"])
    notch.setExpanded(true)
    spin(0.09)
    func height() -> CGFloat {
      max(0, surface.frame.height - notch.panel.frame.height)
    }
    let first = height()
    notch.setExpanded(false)
    spin(0.08)
    let second = height()
    notch.setExpanded(true)
    spin(0.4)
    let final = height()
    if !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
      verify(
        first > 0 && second < first && second > 0 && final > first,
        "mid-animation reversal and settling")
    }
    openNotch()
    spin(0.3)
    verify(approvalPreview.isShown && previewedApprovalID == nil, "multiple requests show picker")
    let choose = buttons(approvalPreview.contentViewController!.view).first {
      $0.identifier?.rawValue == "B"
    }
    verify(choose != nil, "second row present")
    choose!.performClick(nil)
    spin(0.2)
    verify(previewedApprovalID == "B" && approvalPreview.isShown, "selected second request by ID")
    try refreshFixture(["C", "A", "B"])
    verify(
      previewedApprovalID == "B" && approvalPreview.isShown, "refresh reorder preserves selection")
    try refreshFixture(["C", "A"])
    spin(0.45)
    verify(
      !approvalPreview.isShown && height() == 0,
      "removing selected request collapses details and island")
    try refreshFixture(["C"])
    openNotch()
    spin(0.15)
    verify(previewedApprovalID == "C" && approvalPreview.isShown, "one request opens directly")
    try refreshFixture(["C"], age: 180)
    spin(0.45)
    verify(!approvalPreview.isShown && height() == 0, "stale snapshot dismisses open request")
    try refreshFixture(["A", "B"])
    openNotch()
    spin(0.15)
    try refreshFixture([])
    spin(0.4)
    verify(!approvalPreview.isShown, "empty queue closes picker")
    notch.hide()
  }
}
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let fixture = URL(fileURLWithPath: CommandLine.arguments[1])
let driver = AppDelegate(needsYouReader: NeedsYouReader(home: fixture))
try driver.exercise(fixture)
