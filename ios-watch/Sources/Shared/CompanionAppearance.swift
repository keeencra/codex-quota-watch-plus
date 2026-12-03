#if os(iOS) || os(watchOS)
import SwiftUI
#if os(iOS)
import UIKit
#else
import WatchKit
#endif

/// Basalt surfaces, violet quota and mint balance match the Mac island in dark mode.
enum CompanionPalette {
    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        #if os(iOS)
        Color(uiColor: UIColor { traits in
            let rgb = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((rgb >> 16) & 255) / 255,
                           green: CGFloat((rgb >> 8) & 255) / 255,
                           blue: CGFloat(rgb & 255) / 255, alpha: 1)
        })
        #else
        Color(red: Double((dark >> 16) & 255) / 255, green: Double((dark >> 8) & 255) / 255,
              blue: Double(dark & 255) / 255)
        #endif
    }

    static let base = adaptive(light: 0xF3F2F7, dark: 0x0E0E12)
    static let surface = adaptive(light: 0xFFFFFF, dark: 0x1B1A21)
    static let violet = adaptive(light: 0x6343A0, dark: 0xC2A6FF)
    static let mint = adaptive(light: 0x176B58, dark: 0x87E0C9)
    static let destructive = adaptive(light: 0xA52338, dark: 0xFF969B)
    static let amber = adaptive(light: 0x935000, dark: 0xFFAD52)
    static let cyan = adaptive(light: 0x006780, dark: 0x65D9EF)
    static let cpu = adaptive(light: 0x08756E, dark: 0x5CE3D9)
    static let gpu = adaptive(light: 0x5942B4, dark: 0xB5ADFF)
    static let memory = adaptive(light: 0x925500, dark: 0xFFCF7A)
    static let charge = adaptive(light: 0x137043, dark: 0x3DDE87)

    static func batteryTint(_ percent: Int?) -> Color {
        guard let percent else { return .secondary }
        if percent <= 10 { return destructive }
        return percent <= 20 ? amber : charge
    }

    static func quotaTint(percent: Double?, cached: Bool) -> Color {
        guard !cached, let percent else { return .secondary }
        if percent <= 10 { return .red }
        if percent <= 50 { return amber }
        return violet
    }
}

extension View {
    func islandSurface(_ tint: Color = .secondary) -> some View {
        #if os(watchOS)
        let radius: CGFloat = 15
        #else
        let radius: CGFloat = 19
        #endif
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return background {
            shape.fill(CompanionPalette.surface)
                .overlay(shape.fill(LinearGradient(colors: [tint.opacity(0.09), .clear],
                                                   startPoint: .topLeading, endPoint: .bottomTrailing)))
                .overlay(shape.strokeBorder(tint.opacity(0.24), lineWidth: 0.8))
        }
        .contentShape(shape)
    }
}

struct DeepSeekMark: View {
    private static let whale = Bundle.main.path(forResource: "DeepSeekWhale", ofType: "png")
        .flatMap { UIImage(contentsOfFile: $0) }

    var body: some View {
        if let whale = Self.whale {
            Image(uiImage: whale)
                .renderingMode(.original).resizable().scaledToFit()
                .frame(width: 24, height: 22)
                .accessibilityHidden(true)
        }
    }
}

struct CompanionSymbol: View {
    let name: String
    let tint: Color

    var body: some View {
        Image(systemName: name)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(tint)
            #if os(watchOS)
            .frame(width: 26, height: 26)
            #else
            .frame(width: 34, height: 34)
            #endif
            .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
            .accessibilityHidden(true)
    }
}

struct CompanionQuotaRing: View {
    let percent: Double?
    let cached: Bool
    #if os(watchOS)
    @ScaledMetric(relativeTo: .headline) private var diameter = 52.0
    private let lineWidth: CGFloat = 3
    #else
    @ScaledMetric(relativeTo: .headline) private var diameter = 86.0
    private let lineWidth: CGFloat = 5
    #endif

    var body: some View {
        let tint = CompanionPalette.quotaTint(percent: percent, cached: cached)
        ZStack {
            Circle().fill(tint.opacity(0.06))
            Circle().stroke(tint.opacity(0.20), lineWidth: lineWidth)
            if let percent, percent > 0 {
                Circle().trim(from: 0, to: min(1, percent / 100))
                    .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            VStack(spacing: 0) {
                Text("剩余").font(.caption2).foregroundStyle(.secondary)
                Text(percent.map { NumberFormatters.percent($0) } ?? "—")
                    #if os(watchOS)
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    #else
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    #endif
                    .monospacedDigit().lineLimit(1).minimumScaleFactor(0.65)
                    .padding(.horizontal, 4)
                    .foregroundStyle(percent == 0 ? tint : .primary)
            }
        }
        .frame(width: diameter, height: diameter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("剩余额度")
        .accessibilityValue(percent.map { NumberFormatters.percent($0) } ?? "等待同步")
    }
}

#endif
