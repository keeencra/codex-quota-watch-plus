import AppKit
import QuartzCore

/// A running reveal follows its island's display until it settles or is cancelled.
final class IslandAnimationClock {
    // AppKit retains the selector target. Keep it independent of the clock so
    // releasing the clock can still invalidate the run-loop source.
    private final class Target: NSObject {
        let tick: () -> Void

        init(_ tick: @escaping () -> Void) { self.tick = tick }

        @objc func frame(_ sender: AnyObject) { tick() }
    }

    private var invalidate: (() -> Void)?

    init(screen: NSScreen?, tick: @escaping () -> Void) {
        precondition(Thread.isMainThread)
        let target = Target(tick)
        if #available(macOS 14, *), let screen {
            let link = screen.displayLink(target: target, selector: #selector(Target.frame(_:)))
            let maximum = Float(screen.maximumFramesPerSecond)
            if maximum > 0 {
                link.preferredFrameRateRange = CAFrameRateRange(
                    minimum: min(60, maximum), maximum: maximum, preferred: maximum)
            }
            invalidate = link.invalidate
            link.add(to: .main, forMode: .common)
        } else {
            let timer = Timer(timeInterval: 1.0 / 60.0, target: target, selector: #selector(Target.frame(_:)),
                              userInfo: nil, repeats: true)
            invalidate = timer.invalidate
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    func stop() {
        invalidate?()
        invalidate = nil
    }

    deinit { stop() }
}

/// Independent axes keep their velocity when hovering, reversing or changing pages.
struct IslandSpring {
    private(set) var value = 0.0
    private var velocity = 0.0

    mutating func snap(to goal: Double) {
        value = goal
        velocity = 0
    }

    /// Exact solution of the damped oscillator over one display interval.
    mutating func advance(to goal: Double, stiffness: Double, damping: Double, dt: Double,
                          tolerance: Double = 0.25) -> Bool {
        let rate = sqrt(stiffness) * damping
        let frequency = sqrt(max(0, stiffness - rate * rate))
        let phase = frequency * dt
        let sine = frequency > 0 ? sin(phase) / frequency : dt
        let cosine = cos(phase)
        let decay = exp(-rate * dt)
        let offset = value - goal
        value = goal + decay * (offset * cosine + (velocity + rate * offset) * sine)
        velocity = decay * (velocity * cosine - (rate * velocity + stiffness * offset) * sine)
        if abs(value - goal) < tolerance && abs(velocity) < 20 * tolerance {
            snap(to: goal)
            return true
        }
        return false
    }
}
