import AppKit

/// The same corner geometry clips both window contents and the material behind them.
struct IslandMaskCorners: Equatable {
    let capsule: Bool
    let top: CGFloat
    let bottom: CGFloat

    init(rect: CGRect, lowerRadius: CGFloat, capsule: Bool, scale: CGFloat) {
        self.capsule = capsule
        // The spring varies the radius continuously. A displayed pixel is the
        // smallest useful increment for a reusable material mask.
        let radius = (lowerRadius * scale).rounded() / scale
        if capsule {
            let bounded = max(0, min(radius, rect.width / 2, rect.height / 2))
            top = bounded
            bottom = bounded
        } else {
            top = min(6, rect.width / 8, rect.height / 4)
            bottom = max(0, min(radius, rect.height - top, rect.width / 2 - top))
        }
    }

    func path(in rect: CGRect) -> CGPath {
        if capsule {
            return CGPath(roundedRect: rect, cornerWidth: bottom, cornerHeight: bottom, transform: nil)
        }
        let left = rect.minX + top, right = rect.maxX - top
        let path = CGMutablePath()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: left, y: rect.maxY - top), control: CGPoint(x: left, y: rect.maxY))
        path.addLine(to: CGPoint(x: left, y: rect.minY + bottom))
        path.addQuadCurve(to: CGPoint(x: left + bottom, y: rect.minY), control: CGPoint(x: left, y: rect.minY))
        path.addLine(to: CGPoint(x: right - bottom, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: right, y: rect.minY + bottom), control: CGPoint(x: right, y: rect.minY))
        path.addLine(to: CGPoint(x: right, y: rect.maxY - top))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: right, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// The inner display has a single backdrop below its two interactive shoulders.
/// A flat display paints the same material directly behind its controls.
class IslandMaterialSurface: NSView {
    enum Fill { case solid, hitArea, glass }
    private var fill: Fill?
    private var glass: NSVisualEffectView?
    private var camera: CALayer?
    private enum MaterialMask: Equatable {
        case stretch(IslandMaskCorners, CGFloat)
        case exact(IslandMaskCorners, CGRect, CGSize, CGFloat)
    }
    private var maskKey: MaterialMask?

    func setFill(_ next: Fill) {
        guard fill != next else { return }
        fill = next
        glass?.removeFromSuperview()
        glass = nil
        camera = nil
        maskKey = nil
        wantsLayer = true
        switch next {
        case .solid:
            layer?.backgroundColor = NSColor.black.cgColor
        case .hitArea:
            // Transparent windows can pass clicks through empty pixels. Keep the
            // shoulder interactive while allowing the common backdrop to show.
            layer?.backgroundColor = NSColor(white: 0, alpha: 0.01).cgColor
        case .glass:
            layer?.backgroundColor = NSColor.clear.cgColor
            let effect = NSVisualEffectView(frame: bounds)
            effect.blendingMode = .behindWindow
            effect.material = .popover
            effect.appearance = NSAppearance(named: .vibrantDark)
            effect.state = .active
            effect.autoresizingMask = [.width, .height]
            effect.setAccessibilityElement(false)
            addSubview(effect, positioned: .below, relativeTo: nil)

            let shade = NSView(frame: effect.bounds)
            shade.autoresizingMask = [.width, .height]
            shade.setAccessibilityElement(false)
            shade.wantsLayer = true
            shade.layer?.backgroundColor = NSColor(white: 0, alpha: 0.18).cgColor
            effect.addSubview(shade)
            let housing = CALayer()
            housing.backgroundColor = NSColor.black.cgColor
            shade.layer?.addSublayer(housing)
            camera = housing
            glass = effect
        }
    }

    func setCameraHousing(_ frame: CGRect) {
        guard let camera, camera.frame != frame else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        camera.frame = frame
        CATransaction.commit()
    }

    func maskGlass(outline: CGRect, corners: IslandMaskCorners, scale: CGFloat) {
        guard let glass, bounds.width > 0, bounds.height > 0 else { return }
        let side = ceil(corners.capsule ? corners.bottom : corners.top + corners.bottom)
        let insets = NSEdgeInsets(top: ceil(corners.top), left: side,
                                  bottom: ceil(corners.bottom), right: side)
        let template = CGSize(width: 2 * side + 1, height: insets.top + insets.bottom + 1)
        let canStretch = outline == CGRect(origin: .zero, size: bounds.size)
            && template.width <= bounds.width && template.height <= bounds.height
        let key: MaterialMask = canStretch ? .stretch(corners, scale) : .exact(corners, outline, bounds.size, scale)
        guard key != maskKey else { return }
        maskKey = key

        // WindowServer stretches only the middle and the straight edges. The
        // concave shoulders and lower corners retain their exact dimensions.
        let size = canStretch ? template : bounds.size
        let path = corners.path(in: canStretch ? CGRect(origin: .zero, size: size) : outline)
        let image = NSImage(size: size, flipped: false) { _ in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.setFillColor(NSColor.white.cgColor)
            context.addPath(path)
            context.fillPath()
            return true
        }
        if canStretch {
            image.capInsets = insets
            image.resizingMode = .stretch
        }
        glass.maskImage = image
    }
}
