import Combine
import SwiftUI
import WatchKit
import WidgetKit

private struct WatchLayoutMetricsEnvironmentKey: EnvironmentKey {
    static let defaultValue = WatchLayoutMetrics(width: 198, height: 242)
}

extension EnvironmentValues {
    var watchLayoutMetrics: WatchLayoutMetrics {
        get { self[WatchLayoutMetricsEnvironmentKey.self] }
        set { self[WatchLayoutMetricsEnvironmentKey.self] = newValue }
    }
}

extension WatchLayoutMetrics {
    var cgScale: CGFloat {
        CGFloat(scale)
    }

    var cgOuterHorizontalPadding: CGFloat {
        CGFloat(outerHorizontalPadding)
    }

    var cgOuterVerticalPadding: CGFloat {
        CGFloat(outerVerticalPadding)
    }

    var cgStackSpacing: CGFloat {
        CGFloat(stackSpacing)
    }

    func font(_ size: CGFloat) -> CGFloat {
        max(8, CGFloat((Double(size) * scale).rounded()))
    }

    func space(_ size: CGFloat) -> CGFloat {
        max(1, size * cgScale)
    }
}

struct WatchContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var receiver = WatchConnectivityReceiver.shared
    @StateObject private var dashboard = TaskDashboardModel()
    @AppStorage("watchTaskHaptics") private var taskHaptics = false
    @State private var homePage = 0
    private let foregroundRefreshTimer = Timer.publish(
        every: WatchRefreshPolicy.foregroundRefreshIntervalSeconds,
        on: .main,
        in: .common
    ).autoconnect()

    private var refreshFailed: Bool {
        if case .directFailed = receiver.refreshRoute { return true }
        return false
    }

    var body: some View {
        GeometryReader { proxy in
            let metrics = WatchLayoutMetrics(width: Double(proxy.size.width), height: Double(proxy.size.height))

            NavigationStack {
                TabView(selection: $homePage) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                if let path = Bundle.main.path(forResource: "Icon-Watch-50x50@2x", ofType: "png"),
                                   let logo = UIImage(contentsOfFile: path) {
                                    Image(uiImage: logo).resizable().frame(width: 22, height: 22).clipShape(Circle())
                                }
                                Text("码伴").font(.headline)
                                Spacer()
                                Text(receiver.snapshot.codex.planLabel).font(.caption2).foregroundStyle(.secondary)
                            }.padding(.horizontal, 4)
                            let config = WatchAgentConfigStore().load()
                            let links = config.map { TaskOverviewLinks(model: dashboard, base: $0.macURL, token: $0.token) }
                            if let links {
                                links.inboxLink
                            } else {
                                Label("请先在 iPhone 配对并同步", systemImage: "iphone")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }
                            NavigationLink {
                                CodexQuotaPage(snapshot: receiver.snapshot, failed: refreshFailed)
                            } label: {
                                TimelineView(.periodic(from: .now, by: 60)) { context in
                                    let selection = WatchDisplayData.codexWindows(from: receiver.snapshot.codex.buckets)
                                    WatchQuotaRow(snapshot: receiver.snapshot, bucket: selection.sevenDay ?? selection.fiveHour ?? selection.otherWindows.first,
                                                 now: context.date, failed: refreshFailed, overview: true)
                                }
                            }.buttonStyle(.plain)
                            if receiver.snapshot.showsDeepSeek {
                                NavigationLink {
                                    DeepSeekBalanceView(balance: receiver.snapshot.deepseek)
                                } label: {
                                    DeepSeekBalanceCard(balance: receiver.snapshot.deepseek)
                                }.buttonStyle(.plain)
                            }
                            if let links { links.activityLinks }
                            MacStatusLink(base: config?.macURL ?? "", token: config?.token ?? "")
                            NavigationLink("Antigravity · 实验性") {
                                AntigravityStatusView(base: config?.macURL ?? "", token: config?.token ?? "")
                            }
                            Toggle("前台待处理触感", isOn: $taskHaptics)
                                .font(.caption)
                        }.padding(.horizontal, 5).padding(.bottom, 20)
                    }
                    .tag(0)
                    CodexQuotaPage(snapshot: receiver.snapshot, failed: refreshFailed, showsReturnButton: false)
                        .tag(1)
                    LocalTodayPage(usage: receiver.snapshot.codex)
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
            }
            .environment(\.watchLayoutMetrics, metrics)
        }
        .background(Color.black.ignoresSafeArea())
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            var previous: WatchTaskStatus?
            var lastConfig: WatchAgentConfig?
            while !Task.isCancelled {
                if let config = WatchAgentConfigStore().load() {
                    if config != lastConfig { previous = nil; lastConfig = config }
                    await dashboard.refresh(base: config.macURL, token: config.token)
                    guard !Task.isCancelled else { return }
                    let now = Date()
                    if let status = WatchTaskStatus(dashboard.snapshot?.needsYou, now: now),
                       dashboard.taskError == nil, status.isCurrent(at: now) {
                        if previous.map({ status.sampledAt > $0.sampledAt }) ?? true {
                            if previous?.state != status.state || previous?.count != status.count {
                                WidgetCenter.shared.reloadTimelines(ofKind: WatchTaskStatus.widgetKind)
                            }
                            if taskHaptics && status.shouldNotify(after: previous, now: now) {
                                WKInterfaceDevice.current().play(.notification)
                            }
                            previous = status
                        }
                    } else {
                        previous = nil
                    }
                }
                do { try await Task.sleep(nanoseconds: 10_000_000_000) } catch { return }
            }
        }
        .onAppear {
            if WatchRefreshPolicy.refreshesOnAppear {
                receiver.requestRefresh()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active && WatchRefreshPolicy.refreshesOnAppear {
                receiver.requestRefresh()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: WKExtension.applicationDidBecomeActiveNotification)) { _ in
            if WatchRefreshPolicy.refreshesOnAppear {
                receiver.requestRefresh()
            }
        }
        .onReceive(foregroundRefreshTimer) { _ in
            guard scenePhase == .active else { return }
            receiver.requestRefresh()
        }
    }
}

private struct CodexQuotaPage: View {
    let snapshot: WatchSnapshot
    var failed = false
    var showsReturnButton = true

    var body: some View {
        let selection = WatchDisplayData.codexWindows(from: snapshot.codex.buckets)
        let windows = [selection.sevenDay, selection.fiveHour].compactMap { $0 } + selection.otherWindows
        ScrollView {
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Label("Codex", systemImage: "terminal").font(.headline)
                    Spacer(minLength: 3)
                    if snapshot.codex.planLabel != "套餐未知" {
                        Text(snapshot.codex.planLabel).font(.caption).foregroundStyle(CompanionPalette.violet)
                    }
                }
                TimelineView(.periodic(from: .now, by: 60)) { context in
                    if windows.isEmpty {
                        WatchQuotaRow(snapshot: snapshot, bucket: nil, now: context.date, failed: failed)
                    } else {
                        ForEach(Array(windows.enumerated()), id: \.offset) { _, bucket in
                            WatchQuotaRow(snapshot: snapshot, bucket: bucket, now: context.date, failed: failed)
                        }
                    }
                }
                Text(QuotaDisplayText.codexFooterModelLabel(selection: selection, fallback: snapshot.codex))
                    .font(.footnote.weight(.medium))
                Text(QuotaDisplayText.watchUpdateLabel(snapshot: snapshot))
                    .font(.caption2).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 5).padding(.bottom, 18)
        }
        .watchReturnButton(enabled: showsReturnButton)
    }
}

private struct WatchQuotaRow: View {
    let snapshot: WatchSnapshot
    let bucket: QuotaBucket?
    let now: Date
    let failed: Bool
    var overview = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let configured = snapshot.codex.status != "not_configured"
        let percent = configured ? QuotaDisplayText.remainingPercent(bucket: bucket, fallback: snapshot.codex) : nil
        let cached = configured && WatchComplicationSummary(snapshot: snapshot, failed: failed, now: now).cached
        let window = QuotaDisplayText.windowTitle(bucket?.window ?? snapshot.codex.window)
        let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 9))
        VStack(alignment: .leading, spacing: 7) {
            layout {
                CompanionQuotaRing(percent: percent, cached: cached)
                VStack(alignment: .leading, spacing: 3) {
                    Text(configured && window != "额度" ? window + "额度" : "剩余额度").font(.headline)
                    if configured {
                        Text(QuotaDisplayText.windowResetLabel(bucket: bucket, snapshot: snapshot, now: now))
                            .font(.caption2).foregroundStyle(.secondary)
                            .lineLimit(typeSize >= .xxLarge ? nil : 1).minimumScaleFactor(0.82)
                    } else {
                        Text("等待同步").font(.caption2).foregroundStyle(.secondary)
                    }
                    if cached {
                        Label("缓存", systemImage: "clock").font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
            if !overview, configured {
                if let used = QuotaDisplayText.usedPercent(bucket: bucket, fallback: snapshot.codex) {
                    Text("已用 " + NumberFormatters.percent(used)).font(.caption2).foregroundStyle(.secondary)
                }
                if !cached, let bucket, ["7d", "5h"].contains(bucket.window) {
                    Text(QuotaDisplayText.runway(bucket: bucket, provider: snapshot.codex, now: now).displayLabel)
                        .font(.caption2).foregroundStyle(CompanionPalette.violet)
                }
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .islandSurface(CompanionPalette.violet)
        .accessibilityElement(children: .combine)
    }
}

private struct LocalTodayPage: View {
    @Environment(\.watchLayoutMetrics) private var metrics
    let usage: ProviderUsage

    private var bins: [TwoHourTokenBin] {
        WatchDisplayData.hourlyTokenBins(from: usage.hourly, throughHour: currentHour)
    }

    private var currentHour: Int {
        Calendar.current.component(.hour, from: Date())
    }

    private var maxTokens: Int {
        max(bins.map(\.tokens).max() ?? 0, 1)
    }

    private var peakHour: Int? {
        bins.max { lhs, rhs in lhs.tokens < rhs.tokens }?.startHour
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 9) {
                Text("今日用量").font(.headline)
                VStack(alignment: .leading, spacing: 3) {
                    Text(NumberFormatters.compactTokens(usage.todayTokens))
                        .font(.title.bold()).monospacedDigit()
                    Text("tokens").font(.caption2).foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 5) {
                    Text("24 小时分布").font(.footnote.weight(.semibold))
                    HourlyHistogram(bins: bins, maxTokens: maxTokens)
                        .frame(height: metrics.space(70))
                    HStack {
                        Text("0h")
                        Spacer()
                        Text(peakLabel)
                        Spacer()
                        Text("现在")
                    }
                    .font(.caption2).foregroundStyle(.secondary)
                }
                .padding(8)
                .islandSurface(CompanionPalette.violet)
                TokenTotalsRow(usage: usage)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 5).padding(.bottom, 18)
        }
    }

    private var peakLabel: String {
        guard let peakHour else { return "\u{5cf0}\u{503c} --" }
        return "\u{5cf0}\u{503c} \(String(format: "%02d:00", peakHour))"
    }
}

private struct HourlyHistogram: View {
    @Environment(\.watchLayoutMetrics) private var metrics
    let bins: [TwoHourTokenBin]
    let maxTokens: Int

    private var renderedBins: [TwoHourTokenBin] {
        bins
    }

    private var peakTokens: Int {
        renderedBins.map(\.tokens).max() ?? 0
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: CGFloat(metrics.hourlyHistogramSpacing(forBinCount: renderedBins.count))) {
            ForEach(renderedBins) { bin in
                let level = bin.intensity(maxTokens: maxTokens)
                RoundedRectangle(cornerRadius: 2.5)
                    .fill(bin.tokens == peakTokens && peakTokens > 0 ? CompanionPalette.violet : CompanionPalette.violet.opacity(0.48))
                    .frame(maxWidth: .infinity)
                    .frame(height: metrics.space(8 + CGFloat(level) * 58))
                    .opacity(bin.tokens == 0 ? 0.22 : 1)
                    .accessibilityLabel("\(bin.startHour):00 \(NumberFormatters.compactTokens(bin.tokens)) tokens")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

private struct TokenTotalsRow: View {
    @Environment(\.watchLayoutMetrics) private var metrics
    let usage: ProviderUsage

    var body: some View {
        HStack(spacing: 0) {
            TokenTotal(label: "in", value: usage.todayInputTokens ?? 0, color: CompanionPalette.violet)
            TokenTotal(label: "out", value: usage.todayOutputTokens ?? 0, color: CompanionPalette.cyan)
            TokenTotal(label: "cache", value: usage.todayCacheTokens ?? 0, color: CompanionPalette.mint)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}

private struct TokenTotal: View {
    @Environment(\.watchLayoutMetrics) private var metrics
    let label: String
    let value: Int
    let color: Color

    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            Text(label)
                .font(.system(size: metrics.font(12), weight: .heavy, design: .rounded))
                .foregroundStyle(color)
            Text(NumberFormatters.compactTokens(value))
                .font(.system(size: metrics.font(10), weight: .bold, design: .rounded))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}


private struct TaskHistoryPage: View {
    let events: [CodexTaskEvent]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("最近任务").font(.headline)
                if events.isEmpty {
                    Text("暂无任务记录")
                        .foregroundStyle(.secondary)
                }
                ForEach(events.prefix(5)) { event in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(event.statusLabel)
                            .font(.subheadline.bold())
                            .foregroundStyle(["needs_approval", "needs_input", "stalled"].contains(event.status) ? Color.orange : Color.green)
                        Text(event.project).font(.caption).lineLimit(2)
                        Text(NumberFormatters.compactDate(event.updatedAt))
                            .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                    }
                    Divider()
                }
                Text("同步时更新 · 提醒由手机通知镜像推送")
                    .font(.caption2).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 10)
        }
    }
}
