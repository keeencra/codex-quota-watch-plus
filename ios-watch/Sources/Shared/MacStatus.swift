#if os(iOS) || os(watchOS)
import SwiftUI

struct MacStatusLink: View {
    let base: String
    let token: String

    var body: some View {
        NavigationLink {
            MacStatusView(base: base, token: token)
                .id(base + token)
        } label: {
            HStack(spacing: 10) {
                CompanionSymbol(name: "desktopcomputer", tint: CompanionPalette.cyan)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Mac 状态").font(.headline)
                    #if os(iOS)
                    Text("系统性能与设备电量").font(.subheadline).foregroundStyle(.secondary)
                    #endif
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.secondary)
            }
            .monitorCard(CompanionPalette.cpu)
        }
        .buttonStyle(.plain)
    }
}

struct MacStatusView: View {
    let base: String
    let token: String
    @Environment(\.scenePhase) private var phase
    @State private var readings: MacStatus?
    @State private var error: String?
    @State private var retry = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if let error {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(error, systemImage: "exclamationmark.circle")
                        if readings != nil { Text("以下为上次读数").foregroundStyle(.secondary) }
                        Button("重新连接") { retry += 1 }.buttonStyle(.bordered)
                    }
                    .font(.footnote)
                    .monitorCard()
                }
                if let readings {
                    MonitorContent(readings: readings)
                        .saturation(error == nil && phase == .active ? 1 : 0)
                } else if error == nil {
                    ProgressView("正在读取 Mac 状态").frame(maxWidth: .infinity).padding(.vertical)
                }
            }
            #if os(iOS)
            .padding(.horizontal, 18)
            .frame(maxWidth: 640)
            #endif
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
            #if os(iOS)
            .padding(.bottom, 10)
            #endif
        }
        #if os(watchOS)
        .contentMargins(.bottom, 0, for: .scrollContent)
        #endif
        .background(CompanionPalette.base)
        .navigationTitle("Mac 状态")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .task(id: phase == .active ? retry : -1) {
            guard phase == .active else { return }
            await monitor()
        }
    }

    @MainActor private func monitor() async {
        guard !token.isEmpty else { error = "请先在 iPhone 配对 Mac"; return }
        guard ApprovalClient.endpoint(base: base, path: "/mac-status") != nil else {
            error = "请在 iPhone 配置 Mac 的 HTTPS 地址"
            return
        }
        var first = true
        while !Task.isCancelled {
            do {
                let next = try await ApprovalClient.macStatus(base: base, token: token)
                guard !Task.isCancelled else { return }
                readings = next
                error = nil
                // Rate counters need two samples. Then poll only while this view is active.
                try await Task.sleep(nanoseconds: first ? 4_000_000_000 : 10_000_000_000)
                first = false
            } catch {
                guard !Task.isCancelled else { return }
                switch error {
                case UsageClientError.badResponse(401):
                    readings = nil
                    self.error = "请在 iPhone 重新配对 Mac"
                case UsageClientError.badResponse(404):
                    self.error = "请升级 Mac 端码伴与连接服务"
                case UsageClientError.badResponse(503):
                    self.error = "请在 Mac 上打开新版码伴"
                default:
                    self.error = "连接中断，请检查 Mac 和网络"
                }
                return
            }
        }
    }
}

private extension View {
    func monitorCard(_ tint: Color = .secondary) -> some View {
        #if os(watchOS)
        let inset: CGFloat = 10
        #else
        let inset: CGFloat = 14
        #endif
        return frame(maxWidth: .infinity, alignment: .leading)
            .padding(inset)
            .islandSurface(tint)
    }
}

private struct MonitorContent: View {
    let readings: MacStatus
    @Environment(\.dynamicTypeSize) private var typeSize

    private func heading(_ title: String, at seconds: TimeInterval?) -> some View {
        HStack {
            Text(title).font(.subheadline.bold())
            Spacer(minLength: 4)
            if let seconds {
                Text(Date(timeIntervalSince1970: seconds), format: .dateTime.hour().minute().second())
                    .monospacedDigit().font(.caption2).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private var metrics: some View {
        Meter(title: "CPU", value: readings.cpu, detail: readings.frequency, tint: CompanionPalette.cpu)
        Meter(title: "GPU", value: readings.gpu, detail: readings.temperature.map { String(format: "%.1f °C", $0) },
              tint: CompanionPalette.gpu)
        Meter(title: "内存", value: readings.memory, detail: nil, tint: CompanionPalette.memory)
    }

    var body: some View {
        heading("系统性能", at: readings.sampledAt)
        if readings.sampledAt == nil { Text("等待 Mac 采样").font(.caption).foregroundStyle(.secondary) }
        #if os(watchOS)
        VStack(spacing: 8) { metrics }.monitorCard()
        #else
        let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        layout { metrics }
        VStack(spacing: 12) {
            info("内存", value: readings.memoryUsage, symbol: "memorychip", tint: CompanionPalette.memory)
            Divider()
            info("磁盘", value: readings.disk, symbol: "internaldrive", tint: .pink)
            Divider()
            info("网络", value: readings.network, symbol: "arrow.up.arrow.down", tint: .blue)
        }.monitorCard()
        #endif

        heading("设备电量", at: readings.wirelessAt).padding(.top, 6)
        VStack(spacing: 9) {
            ForEach(readings.devices.indices, id: \.self) { index in
                if index > 0 { Divider() }
                BatteryRow(battery: readings.devices[index], name: readings.title(at: index))
            }
            if !readings.wirelessStatus.isEmpty {
                Text(readings.wirelessStatus).font(.caption).foregroundStyle(.secondary)
            }
        }.monitorCard()
    }

    private func info(_ name: String, value: String?, symbol: String, tint: Color) -> some View {
        HStack {
            Image(systemName: symbol).foregroundStyle(tint).frame(width: 18).accessibilityHidden(true)
            Text(name).foregroundStyle(.secondary).fixedSize(horizontal: true, vertical: false)
            Spacer(minLength: 8)
            Text(value ?? "—").monospacedDigit().multilineTextAlignment(.trailing)
        }.font(.subheadline)
    }
}

// Match the segmented meters on the Mac without a timer or per-segment views.
private struct LoadMeter: View {
    let value: Double?
    let tint: Color
    var vertical = false

    var body: some View {
        Canvas { context, size in
            let count = vertical ? 12 : 24
            let step = (vertical ? size.height : size.width) / CGFloat(count)
            var ticks = Path()
            for index in 0..<count {
                let offset = CGFloat(index) * step
                let rect = vertical
                    ? CGRect(x: 0, y: offset + step * 0.25, width: size.width, height: step * 0.75)
                    : CGRect(x: offset, y: 0, width: step * 0.75, height: size.height)
                ticks.addRoundedRect(in: rect, cornerSize: CGSize(width: 1, height: 1))
            }
            context.fill(ticks, with: .color(tint.opacity(0.18)))
            guard let value, value > 0 else { return }
            let fraction = min(value, 1)
            let fill = vertical
                ? CGRect(x: 0, y: (1 - fraction) * size.height, width: size.width, height: fraction * size.height)
                : CGRect(x: 0, y: 0, width: size.width * fraction, height: size.height)
            context.clip(to: Path(fill))
            context.fill(ticks, with: .color(tint))
        }
        .accessibilityHidden(true)
    }
}

private struct Meter: View {
    let title: String
    let value: Double?
    let detail: String?
    let tint: Color

    private var label: String {
        value.map { String(format: "%.0f%%", $0 * 100) } ?? "—"
    }

    var body: some View {
        #if os(watchOS)
        VStack(spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(title).font(.caption.bold()).foregroundStyle(tint)
                Spacer(minLength: 0)
                if let detail { Text(detail).font(.caption2).foregroundStyle(.secondary).minimumScaleFactor(0.75) }
                Text(label).font(.headline).monospacedDigit()
            }.lineLimit(1)
            LoadMeter(value: value, tint: tint).frame(height: 5)
        }.accessibilityElement(children: .combine)
        #else
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Circle().fill(tint).frame(width: 6, height: 6)
                Text(title).font(.subheadline.bold())
            }
            HStack(spacing: 4) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(label).font(.system(.title2, design: .rounded, weight: .bold))
                        .minimumScaleFactor(0.66)
                    Text(detail ?? (title == "内存" ? "已用" : "—"))
                        .font(.caption).foregroundStyle(.secondary).minimumScaleFactor(0.7)
                }
                .monospacedDigit().lineLimit(1)
                Spacer(minLength: 0)
                LoadMeter(value: value, tint: tint, vertical: true)
                    .frame(width: 10, height: 52)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 11).padding(.vertical, 15)
        .islandSurface(tint)
        .accessibilityElement(children: .combine)
        #endif
    }
}

private struct BatteryRow: View {
    let battery: MacStatus.Battery
    let name: String

    private var detail: String {
        if battery.detail.isEmpty { return "未上报电量" }
        #if os(watchOS)
        return battery.detail.replacingOccurrences(of: " · 充电盒", with: "\n充电盒")
        #else
        return battery.detail
        #endif
    }

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let tint = CompanionPalette.batteryTint(battery.percent)
        let layout = typeSize >= .xxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 3))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 4))
        let hasDetail = !battery.detail.isEmpty || battery.percent == nil
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                deviceRing(tint)
                VStack(alignment: .leading, spacing: 3) {
                    layout {
                        Text(name).font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(battery.percent.map { "\($0)%" } ?? "—")
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .monospacedDigit().foregroundStyle(tint).lineLimit(1).minimumScaleFactor(0.72)
                            .layoutPriority(1)
                    }
                    #if os(iOS)
                    if hasDetail { detailLabel }
                    #endif
                }
            }
            #if os(watchOS)
            if hasDetail { detailLabel }
            #endif
        }
        .accessibilityElement(children: .combine)
    }

    private var detailLabel: some View {
        Text(detail)
            #if os(watchOS)
            .font(.caption2)
            #else
            .font(.caption)
            #endif
            .monospacedDigit().foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func deviceRing(_ tint: Color) -> some View {
        #if os(watchOS)
        let size: CGFloat = 33
        #else
        let size: CGFloat = 44
        #endif
        return ZStack {
            Circle().fill(tint.opacity(0.07))
            Circle().stroke(tint.opacity(0.19), lineWidth: 3)
            if let percent = battery.percent, percent > 0 {
                Circle().trim(from: 0, to: Double(min(100, percent)) / 100)
                    .stroke(tint, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            Image(systemName: battery.symbol)
                .font(.system(size: size * 0.38, weight: .medium))
        }
        .frame(width: size, height: size)
        .padding(2)
        .accessibilityHidden(true)
    }
}
#endif
