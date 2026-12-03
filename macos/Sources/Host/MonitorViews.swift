import SwiftUI

extension PerformanceChannel {
    var tint: Color {
        switch self {
        case .cpu: return .teal
        case .gpu: return .purple
        case .memory: return .orange
        }
    }
}

struct PerformanceDashboard: View {
    @ObservedObject var store: IslandMonitorStore

    var body: some View {
        let channel = store.selectedPerformance
        let metric = store.metrics.first { $0.id == channel.rawValue }
        Picker("性能指标", selection: Binding(get: { channel }, set: store.selectPerformance)) {
            ForEach(PerformanceChannel.allCases, id: \.self) { Text($0.rawValue).tag($0) }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .accessibilityLabel("性能指标")

        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(channel.rawValue + " 使用率").font(.headline)
                Spacer()
                Text(metric?.value ?? "—").font(.system(size: 22, weight: .semibold)).monospacedDigit()
            }
            Text(metric?.detail ?? "正在采样…").font(.caption).foregroundStyle(.secondary)
            PerformanceTrace(history: store.history, channel: channel)
        }
        .padding(12)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))

        ForEach(store.metrics.filter { PerformanceChannel(rawValue: $0.id) == nil }) { metric in
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(metric.id).font(.headline)
                    Spacer()
                    Text(metric.value).monospacedDigit()
                }
                if let fraction = metric.fraction { ProgressView(value: fraction).tint(.blue) }
                Text(metric.detail).font(.caption).foregroundStyle(.secondary)
            }
            .padding(12).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
        }
    }
}

private struct PerformanceTrace: View {
    let history: PerformanceHistory
    let channel: PerformanceChannel
    @State private var hoverFraction: Double?

    var body: some View {
        let end = Date().timeIntervalSinceReferenceDate
        let duration = PerformanceHistory.duration
        let start = end - duration
        let segments = history.segments(for: channel, endingAt: end)
        let points = segments.flatMap { $0 }
        let peak = points.map(\.fraction).max()
        let selected = hoverFraction.flatMap { position -> PerformanceHistory.Point? in
            let time = start + position * duration
            let nearest = points.min { abs($0.time - time) < abs($1.time - time) }
            return nearest.flatMap { abs($0.time - time) <= PerformanceHistory.maximumGap / 2 ? $0 : nil }
        }
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("最近 60 秒")
                Spacer()
                if let selected {
                    Text(Date(timeIntervalSinceReferenceDate: selected.time), format: .dateTime.hour().minute().second())
                    Text(percent(selected.fraction))
                } else if hoverFraction != nil {
                    Text("该时段无采样")
                } else if let peak {
                    Text("峰值 " + percent(peak))
                }
            }
            .font(.caption).monospacedDigit().foregroundStyle(.secondary)

            HStack(spacing: 4) {
                trendPlot(segments: segments, start: start, duration: duration, selected: selected)
                VStack(alignment: .trailing) {
                    Text("100%")
                    Spacer()
                    Text("0%")
                }
                .font(.system(size: 9).monospacedDigit())
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            }
            .frame(height: 82)
            HStack { Text("−60 s"); Spacer(); Text("现在") }
                .font(.caption2).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(channel.rawValue) 最近 60 秒使用率")
        .accessibilityValue(peak.map { "峰值 " + percent($0) } ?? "暂无样本")
    }

    private func trendPlot(segments: [[PerformanceHistory.Point]], start: TimeInterval, duration: TimeInterval,
                           selected: PerformanceHistory.Point?) -> some View {
        GeometryReader { geometry in
            Canvas { context, size in
                func position(_ point: PerformanceHistory.Point) -> CGPoint {
                    CGPoint(x: (point.time - start) / duration * size.width,
                            y: 3 + (1 - point.fraction) * (size.height - 6))
                }
                for level in [0.0, 0.5, 1.0] {
                    var grid = Path()
                    let y = 3 + level * (size.height - 6)
                    grid.move(to: CGPoint(x: 0, y: y))
                    grid.addLine(to: CGPoint(x: size.width, y: y))
                    context.stroke(grid, with: .color(.secondary.opacity(0.25)), style: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                }
                for segment in segments {
                    guard let first = segment.first, let last = segment.last else { continue }
                    var line = Path()
                    line.move(to: position(first))
                    for sample in segment.dropFirst() { line.addLine(to: position(sample)) }
                    if segment.count > 1 {
                        var fill = line
                        fill.addLine(to: CGPoint(x: position(last).x, y: size.height))
                        fill.addLine(to: CGPoint(x: position(first).x, y: size.height))
                        fill.closeSubpath()
                        context.fill(fill, with: .linearGradient(Gradient(colors: [channel.tint.opacity(0.30), .clear]),
                                     startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
                        context.stroke(line, with: .color(channel.tint), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    } else {
                        let p = position(first)
                        context.fill(Path(ellipseIn: CGRect(x: p.x - 2, y: p.y - 2, width: 4, height: 4)), with: .color(channel.tint))
                    }
                }
                if let selected {
                    let p = position(selected)
                    var marker = Path()
                    marker.move(to: CGPoint(x: p.x, y: 0))
                    marker.addLine(to: CGPoint(x: p.x, y: size.height))
                    context.stroke(marker, with: .color(.secondary), lineWidth: 1)
                    context.fill(Path(ellipseIn: CGRect(x: p.x - 3, y: p.y - 3, width: 6, height: 6)), with: .color(channel.tint))
                }
            }
            .contentShape(Rectangle())
            .onContinuousHover { phase in
                switch phase {
                case .active(let p): hoverFraction = max(0, min(1, p.x / max(1, geometry.size.width)))
                case .ended: hoverFraction = nil
                }
            }
        }
    }

    private func percent(_ value: Double) -> String { "\(Int((value * 100).rounded()))%" }
}

struct WirelessDeviceCard: View {
    let device: WirelessAccessory
    @ObservedObject var pins: WirelessRibbonPreferences
    var body: some View {
        let deviceBattery = device.batteries.count == 1 && device.batteries[0].label == "设备" ? device.batteries[0] : nil
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Label(device.name, systemImage: device.symbol).font(.headline)
                Spacer()
                if let deviceBattery {
                    Text("\(deviceBattery.percent)%").font(.headline).monospacedDigit()
                }
                if !device.receiver {
                    let pinned = pins.contains(device)
                    let enabled = pins.canToggle(device)
                    let label = pinned ? "取消固定" : "固定到横条"
                    Button { pins.toggle(device) } label: {
                        Image(systemName: pinned ? "pin.fill" : "pin")
                            .foregroundStyle(pinned ? Color.mint : Color.secondary)
                    }
                    .buttonStyle(.borderless)
                    .disabled(!enabled)
                    .accessibilityLabel(label + " " + device.name)
                    .help(enabled ? label : "已固定两个设备，可先取消一个")
                }
            }
            if let deviceBattery {
                meter(deviceBattery.percent)
            } else if device.batteries.isEmpty {
                Text(device.detail).font(.callout).foregroundStyle(.secondary)
            } else {
                HStack(spacing: 10) {
                    ForEach(device.batteries) { battery in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(battery.label).font(.caption).foregroundStyle(.secondary)
                            Text("\(battery.percent)%").font(.headline).monospacedDigit()
                            meter(battery.percent)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
    }

    private func meter(_ percent: Int) -> some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.10))
                Capsule().fill(percent <= 15 ? Color.orange : Color.mint)
                    .frame(width: geometry.size.width * Double(percent) / 100)
            }
        }
        .frame(height: 4)
        .accessibilityHidden(true)
    }
}
