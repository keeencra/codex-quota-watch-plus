import AppKit
import IOKit.ps

enum RibbonMark: Equatable {
    case gauge(String)
    case deepSeek
    case device(DeviceIcon)
}

struct RibbonSlot: Equatable {
    let mark: RibbonMark
    let text: String
    let tint: NSColor
    let fraction: Double?
    let description: String
    let page: IslandPage?
    let metric: PerformanceChannel?
    let reservedText: String

    init(_ mark: RibbonMark, _ text: String, _ tint: NSColor, progress: Double? = nil,
         label: String, page: IslandPage? = nil,
         metric: PerformanceChannel? = nil, reservedText: String = "") {
        self.page = page
        self.metric = metric
        self.reservedText = reservedText
        self.mark = mark
        self.text = text
        self.tint = tint
        self.fraction = progress
        self.description = label + " " + text
    }
}

/// AppKit draws the same two groups on either side of the camera or in one flat-screen window.
final class IslandRibbon: NSView {
    static let whale = Bundle.main.url(forResource: "DeepSeekWhale", withExtension: "svg")
        .flatMap { NSImage(contentsOf: $0) }
    var slots: [RibbonSlot] = [] {
        didSet {
            slotWidths = measureSlots()
            needsDisplay = true
        }
    }
    private let font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .semibold)
    override var isFlipped: Bool { true }

    private var slotWidths: [CGFloat] = []
    private func measureSlots() -> [CGFloat] {
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        return slots.map {
            let value = ($0.text as NSString).size(withAttributes: attributes).width
            let reserved = ($0.reservedText as NSString).size(withAttributes: attributes).width
            return 19 + ceil(max(value, reserved))
        }
    }

    var preferredWidth: CGFloat {
        guard !slots.isEmpty else { return 0 }
        return 4 + slotWidths.reduce(0, +) + CGFloat(slots.count - 1) * 10
    }

    private struct Item {
        let slot: RibbonSlot
        let left: CGFloat
        let scale: CGFloat
        let target: NSRect
    }

    private func items() -> [Item] {
        guard !slots.isEmpty, bounds.width > 4 else { return [] }
        let widths = slotWidths
        let total = widths.reduce(0, +)
        let gap = min(10, max(2, (bounds.width - total - 4) / CGFloat(max(1, widths.count - 1))))
        let width = total + gap * CGFloat(widths.count - 1)
        let scale = min(1, (bounds.width - 4) / width)
        var left = (bounds.width - width * scale)/2
        return zip(slots, widths).map { slot, w in
            let advance = (w + gap) * scale
            let item = Item(slot: slot, left: left, scale: scale,
                            target: NSRect(x: left - gap*scale/2, y: 0, width: advance, height: bounds.height))
            left += advance
            return item
        }
    }

    func slot(at point: NSPoint) -> RibbonSlot? { items().first { $0.target.contains(point) }?.slot }
    func page(at point: NSPoint) -> IslandPage? { slot(at: point)?.page }

    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.white]
        for item in items() {
            let slot = item.slot
            context.saveGState()
            context.translateBy(x: item.left, y: bounds.midY)
            context.scaleBy(x: item.scale, y: item.scale)
            let icon = NSRect(x: 0, y: -8, width: 16, height: 16)
            switch slot.mark {
            case .gauge(let initial):
                let track = NSBezierPath(ovalIn: icon.insetBy(dx: 1, dy: 1))
                track.lineWidth = 1.8
                slot.tint.withAlphaComponent(0.27).setStroke()
                track.stroke()
                if let fraction = slot.fraction, fraction > 0 {
                    let arc = NSBezierPath()
                    arc.appendArc(withCenter: NSPoint(x: icon.midX, y: 0), radius: 7,
                                  startAngle: -90, endAngle: -90 + 360 * min(1, fraction))
                    arc.lineWidth = 1.8
                    arc.lineCapStyle = .round
                    slot.tint.setStroke()
                    arc.stroke()
                }
                let tiny: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 8, weight: .bold), .foregroundColor: slot.tint]
                let letter = initial as NSString
                let size = letter.size(withAttributes: tiny)
                letter.draw(at: NSPoint(x: icon.midX - size.width/2, y: -size.height/2), withAttributes: tiny)
            case .deepSeek:
                drawGlyph(Self.whale, in: icon.insetBy(dx: -1, dy: 0))
            case .device(let device):
                let symbol = NSImage(systemSymbolName: device.rawValue, accessibilityDescription: nil)
                drawGlyph(symbol?.withSymbolConfiguration(.init(paletteColors: [slot.tint])), in: icon)
            }
            let string = slot.text as NSString
            string.draw(at: NSPoint(x: 19, y: -string.size(withAttributes: attrs).height/2), withAttributes: attrs)
            context.restoreGState()
        }
    }

    private func drawGlyph(_ image: NSImage?, in bounds: NSRect) {
        guard let image, image.size.width > 0, image.size.height > 0 else { return }
        let scale = min(bounds.width / image.size.width, bounds.height / image.size.height)
        let width = image.size.width * scale, height = image.size.height * scale
        let fitted = NSRect(x: bounds.midX - width / 2, y: bounds.midY - height / 2, width: width, height: height)
        image.draw(in: fitted, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
    }

    static func battery() -> Int? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else { return nil }
        for source in sources {
            guard let value = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                  value["Type"] as? String == "InternalBattery", value["Is Present"] as? Bool != false,
                  let current = value["Current Capacity"] as? Int, let maximum = value["Max Capacity"] as? Int,
                  maximum > 0, current >= 0 && current <= maximum else { continue }
            return Int((100 * Double(current) / Double(maximum)).rounded())
        }
        return nil
    }
}
