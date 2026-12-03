import SwiftUI
import UIKit
import ActivityKit

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var dashboard = TaskDashboardModel()
    @AppStorage(AppConstants.macURLKey, store: UserDefaults(suiteName: AppConstants.appGroupID))
    private var macURL: String = "http://127.0.0.1:8787"

    @AppStorage(AppConstants.autoRefreshKey, store: UserDefaults(suiteName: AppConstants.appGroupID))
    private var autoRefreshEnabled: Bool = true

    @State private var snapshot: WatchSnapshot = SharedUsageStore.shared.load()
    @AppStorage(TaskStatusActivity.preference) private var liveStatusEnabled = false
    @State private var isLoading = false
    @State private var statusText = "等待同步"
    @State private var errorText: String?
    @State private var tokenInput = ""
    @State private var barkAddress = ""
    @State private var isSavingBark = false
    @State private var barkStatus: String?
    @State private var autoRefreshTask: Task<Void, Never>?
    @State private var isShowingPairingScanner = false
    @State private var watchConnectivityStatus = "unknown"

    private let autoRefreshIntervalSeconds: UInt64 = 300

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 11) {
                    if tokenInput.isEmpty {
                        NavigationLink { settings } label: {
                            HStack(spacing: 12) {
                                CompanionSymbol(name: "link", tint: CompanionPalette.violet)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("连接 Mac").font(.headline)
                                    Text("扫描配对码，同步任务和额度").font(.subheadline).foregroundStyle(.secondary)
                                }
                                Spacer()
                                DisclosureArrow()
                            }
                            .phoneCard()
                        }
                    } else {
                        NavigationLink {
                            NeedsYouInboxView(model: dashboard, base: macURL, token: tokenInput)
                        } label: {
                            PhoneInboxCard(status: dashboard.needsYou,
                                           connecting: dashboard.snapshot == nil && dashboard.taskError == nil && dashboard.approvalCount == nil)
                        }
                    }

                    NavigationLink { quotaDetails } label: {
                        TimelineView(.periodic(from: .now, by: 60)) { context in
                            PhoneQuotaCard(snapshot: snapshot, failed: !tokenInput.isEmpty && errorText != nil, now: context.date)
                        }
                    }

                    if snapshot.showsDeepSeek {
                        NavigationLink { DeepSeekBalanceView(balance: snapshot.deepseek) } label: {
                            DeepSeekBalanceCard(balance: snapshot.deepseek)
                        }
                    }
                    taskLinks
                    MacStatusLink(base: macURL, token: tokenInput)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 18).padding(.bottom, 24)
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            .background(CompanionPalette.base)
            .navigationTitle("码伴")
            .navigationBarTitleDisplayMode(.inline)
            .refreshable { await refreshOverview() }
            .toolbar {
                Button { Task { await refreshOverview() } } label: { Label("刷新", systemImage: "arrow.clockwise") }
                NavigationLink { settings } label: { Label("设置", systemImage: "gearshape") }
            }
        }
        .tint(CompanionPalette.violet)
        .task(id: macURL + tokenInput + String(describing: scenePhase) + String(liveStatusEnabled)) {
            guard scenePhase == .active else { return }
            await TaskStatusActivity.reconcile(nil, allowStart: false)
            while !Task.isCancelled {
                await dashboard.refresh(base: macURL, token: tokenInput)
                if !Task.isCancelled, liveStatusEnabled, dashboard.taskError == nil {
                    await TaskStatusActivity.reconcile(dashboard.snapshot?.needsYou, allowStart: true)
                }
                do { try await Task.sleep(nanoseconds: 10_000_000_000) } catch { return }
            }
        }
        .onAppear {
            _ = PhoneConnectivity.shared
            loadToken()
            refreshDiagnostics()
            startAutoRefreshIfNeeded()
            BackgroundRefreshService.scheduleIfEnabled()
        }
        .onDisappear {
            stopAutoRefresh()
        }
        .onChange(of: autoRefreshEnabled) { _, _ in
            startAutoRefreshIfNeeded()
            if autoRefreshEnabled {
                BackgroundRefreshService.scheduleIfEnabled()
            } else {
                BackgroundRefreshService.cancel()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            PhoneConnectivity.shared.resendLatestSnapshot()
            refreshDiagnostics()
        }
        .onReceive(NotificationCenter.default.publisher(for: PhoneConnectivity.refreshRequestNotification)) { notification in
            applyWatchRefreshResult(notification.object)
        }
    }

    @Environment(\.dynamicTypeSize) private var typeSize

    private var taskLinks: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 10))
        return layout {
            NavigationLink { TaskListView(model: dashboard, base: macURL, token: tokenInput) } label: {
                PhoneTaskTile(title: "任务", count: dashboard.taskError == nil ? dashboard.snapshot?.runningCount : nil,
                              caption: tokenInput.isEmpty ? "等待连接" : dashboard.taskError != nil ? "连接失败" : "运行中",
                              symbol: "bolt.fill", tint: CompanionPalette.cyan)
            }
            NavigationLink { ApprovalInboxView(base: macURL, token: tokenInput) } label: {
                PhoneTaskTile(title: "待审批", count: dashboard.approvalCount, caption: tokenInput.isEmpty ? "等待连接" : dashboard.approvalMessage,
                              symbol: "hand.raised.fill", tint: CompanionPalette.amber)
            }
        }
    }

    @MainActor
    private func refreshOverview() async {
        async let tasks: () = dashboard.refresh(base: macURL, token: tokenInput)
        await fetch()
        await tasks
    }

    private var settings: some View {
        Form {
            Section("连接与同步") {
                DisclosureGroup("Mac 连接设置") {
                    TextField("Mac 服务地址", text: $macURL)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                    SecureField("WATCH_TOKEN", text: tokenBinding)
                    Button {
                        isShowingPairingScanner = true
                    } label: {
                        Label("扫描配对二维码", systemImage: "qrcode.viewfinder")
                    }
                }
                Button(isLoading ? "正在同步…" : "刷新并同步数据") {
                    Task { await fetch() }
                }
                .disabled(isLoading)
                Toggle("自动刷新额度", isOn: $autoRefreshEnabled)
                Text("手机可独立查看额度、任务与审批；已连接手表时会自动同步。任务与审批每 10 秒更新。")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(statusText)
                    .font(.footnote)
                    .foregroundStyle(errorText == nil ? Color.secondary : Color.red)
            }

            Section("任务提醒") {
                Toggle("锁屏与灵动岛显示任务状态", isOn: $liveStatusEnabled)
                if liveStatusEnabled {
                    if !ActivityAuthorizationInfo().areActivitiesEnabled {
                        Text("请在系统设置中允许码伴使用实时活动。").font(.caption)
                    }
                    Text("显示状态、数量和最近同步时间。锁屏后由系统安排刷新；数据过期后，系统刷新卡片时显示“等待同步”。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                DisclosureGroup("通知设置与状态") {
                    if let config = snapshot.notifications, config.enabled {
                        Label(config.provider == "bark" ? "Bark 推送已启用" : "ntfy 推送已启用", systemImage: "bell.badge")
                        if config.provider != "bark" {
                            Text("在 ntfy 添加订阅：服务器使用 ntfy.sh，主题粘贴下方复制的内容。")
                                .font(.footnote).foregroundStyle(.secondary)
                            Button("复制订阅主题") {
                                UIPasteboard.general.string = config.topic
                            }
                            Text(config.topic).font(.caption.monospaced()).textSelection(.enabled)
                            Text("允许 ntfy 通知即可在手机接收提醒；如有手表，可在 Watch App → 通知中开启 ntfy 镜像。")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                        if let delivered = config.lastDeliveryAt {
                            row("最近提交到推送服务", NumberFormatters.compactDate(delivered))
                        }
                        if config.pendingCount > 0 {
                            row("等待发送", String(config.pendingCount))
                        }
                    } else {
                        Text("Mac 尚未配置推送，或需要先同步。")
                            .foregroundStyle(.secondary)
                    }
                    SecureField("粘贴 Bark 推送地址", text: $barkAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    Button(isSavingBark ? "正在保存…" : "保存 Bark 配置") {
                        Task { await saveBark() }
                    }
                    .disabled(isSavingBark || barkAddress.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    if let barkStatus {
                        Text(barkStatus).font(.footnote)
                    }
                    Text("从 Bark 首页复制 api.day.app 的推送地址，粘贴后保存。允许 Bark 通知即可在手机接收提醒；如有手表，可在 Watch App → 通知中开启 Bark 镜像。")
                        .font(.footnote).foregroundStyle(.secondary)
                    Link("安装 Bark－给你的手机发推送", destination: URL(string: "https://apps.apple.com/app/id1403753865")!)
                    Text("推送只包含状态，不发送原始任务、命令和文件路径。")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }

            Section("实验性接入") {
                NavigationLink("Antigravity") {
                    AntigravityStatusView(base: macURL, token: tokenInput)
                }
            }
            Section("更多") {
                NavigationLink {
                    List {
                        Section {
                            HStack(spacing: 14) {
                                Image("BrandIcon").resizable().frame(width: 64, height: 64)
                                    .clipShape(RoundedRectangle(cornerRadius: 15))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("码伴 · CodeCompanion").font(.headline)
                                    Text("随身的 AI 开发助手").foregroundStyle(.secondary)
                                }
                            }.padding(.vertical, 8)
                        }
                        Section("手机即可使用") {
                            Label("按项目查看任务与进展", systemImage: "folder")
                            Label("查看并处理远程审批", systemImage: "checkmark.shield")
                            Label("Codex 额度与可选 DeepSeek 余额", systemImage: "chart.pie")
                            Label("桌面小组件与任务提醒", systemImage: "bell")
                        }
                        Section("Apple Watch 可选") {
                            Text("没有手表也能使用上述手机功能。有手表时，可增加抬腕查看、通知镜像和快速审批。")
                        }
                        Section("连接要求") {
                            Text("需要运行本项目服务的 Mac 在线提供数据。配置 HTTPS 后可外出访问；任务提醒需要配置 Bark 或 ntfy。")
                        }
                        Section("项目与致谢") {
                            Text("由 keeencra 持续维护，原名 Codex Quota Watch Plus。保留所用开源代码的许可证、版权和上游致谢。")
                            Link("项目源码与许可证", destination: URL(string: "https://github.com/keeencra/codex-quota-watch-plus")!)
                        }
                    }.companionListSurface().navigationTitle("关于码伴")
                } label: {
                    Label("关于码伴", systemImage: "info.circle")
                }
                DisclosureGroup("连接诊断") {
                    row("Mac URL", DiagnosticsText.macURLStatus(macURL))
                    row("Token", DiagnosticsText.tokenStatus(tokenInput))
                    row("最近同步", NumberFormatters.compactDate(snapshot.updatedAt))
                    row("自动刷新", autoRefreshEnabled ? "已开启" : "已关闭")
                    row("Watch", watchConnectivityStatus)
                    row("最近请求", diagnosticFetchStatus)
                    Button {
                        refreshDiagnostics()
                    } label: {
                        Label("刷新诊断", systemImage: "stethoscope")
                    }
                }
            }

            if let errorText {
                Section("同步错误") {
                    Text(errorText).foregroundStyle(.red)
                }
            }
        }
        .companionListSurface()
        .navigationTitle("设置")
        .sheet(isPresented: $isShowingPairingScanner) {
            PairingScannerSheet(
                onPairing: apply(pairing:),
                onError: { message in
                    errorText = message
                    statusText = message
                }
            )
        }
    }

    @MainActor
    private func saveBark() async {
        isSavingBark = true
        barkStatus = nil
        defer { isSavingBark = false }
        do {
            try await UsageClient().configureBark(macAgentBaseURL: macURL, token: tokenInput, address: barkAddress)
            barkAddress = ""
            barkStatus = "Bark 配置已保存。手机可直接接收提醒；测试手表镜像时请锁定手机并佩戴手表。"
            await fetch()
        } catch {
            barkStatus = "保存失败，请检查 Bark 地址和 Mac 连接后重试。"
        }
    }

    private func applyWatchRefreshResult(_ object: Any?) {
        refreshDiagnostics()
        guard let result = object as? BackgroundRefreshResult else {
            snapshot = SharedUsageStore.shared.load()
            statusText = "手表已请求刷新"
            return
        }

        switch result {
        case .success(let updatedSnapshot):
            snapshot = updatedSnapshot
            errorText = nil
            statusText = "已同步 · \(NumberFormatters.compactDate(updatedSnapshot.updatedAt))"
        case .failure(let message):
            snapshot = SharedUsageStore.shared.load()
            errorText = message
            statusText = message
        }
    }

    private var tokenBinding: Binding<String> {
        Binding(
            get: { tokenInput },
            set: { newValue in
                tokenInput = newValue
                if newValue.isEmpty {
                    WatchTokenStore.delete()
                } else if let token = WatchToken.sanitize(newValue) {
                    tokenInput = token
                    _ = WatchTokenStore.save(token)
                }
            }
        )
    }

    private var diagnosticFetchStatus: String {
        if isLoading { return "loading" }
        if errorText != nil { return "error" }
        return statusText
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).monospacedDigit().foregroundStyle(.secondary)
        }
    }

    private var quotaDetails: some View {
        let buckets = snapshot.codex.buckets ?? []
        let selection = WatchDisplayData.codexWindows(from: buckets)
        let windows = selection.windows
        let additional = buckets.filter { !windows.contains($0) }
        return List {
            Section {
                bucketRows(windows)
                if snapshot.codex.status == "ok" {
                    if selection.fiveHour == nil && selection.sevenDay != nil {
                        Text("本次同步未返回这组额度的 5 小时窗口。").font(.footnote).foregroundStyle(.secondary)
                    } else if selection.sevenDay == nil && selection.fiveHour != nil {
                        Text("本次同步未返回这组额度的 7 天窗口。").font(.footnote).foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text("官方额度与续航估算")
            } footer: {
                Text("按本窗口开始以来的平均消耗速度估算。接下来的使用强度会影响结果。")
            }
            if !additional.isEmpty {
                Section("其他额度窗口") { bucketRows(additional, showSource: true) }
            }
            Section("今日用量") { row("Tokens", NumberFormatters.compactTokens(snapshot.codex.todayTokens)) }
            Text(TaskTime.label(snapshot.updatedAt)).font(.caption).foregroundStyle(.secondary)
        }.companionListSurface().navigationTitle("剩余额度")
    }

    @ViewBuilder
    private func bucketRows(_ buckets: [QuotaBucket], showSource: Bool = false) -> some View {
        if !buckets.isEmpty {
            ForEach(Array(buckets.enumerated()), id: \.offset) { _, bucket in
                let supportsForecast = bucket.window == "5h" || bucket.window == "7d"
                let windowTitle = QuotaDisplayText.windowTitle(bucket.window)
                let title = supportsForecast && !showSource ? windowTitle : (bucket.label ?? bucket.window ?? bucket.id ?? windowTitle)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 18) {
                        CompanionQuotaRing(percent: bucket.remainingPercent, cached: quotaCached)
                        quotaWindowInfo(bucket, title: title, supportsForecast: supportsForecast)
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        CompanionQuotaRing(percent: bucket.remainingPercent, cached: quotaCached)
                        quotaWindowInfo(bucket, title: title, supportsForecast: supportsForecast)
                    }
                }
                .padding(.vertical, 8)
            }
        } else {
            Text("暂无官方额度窗口，请刷新后查看。").foregroundStyle(.secondary)
        }
    }

    private var quotaCached: Bool {
        WatchComplicationSummary(snapshot: snapshot, failed: errorText != nil).cached
    }

    private func quotaWindowInfo(_ bucket: QuotaBucket, title: String, supportsForecast: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(QuotaDisplayText.windowResetLabel(bucket: bucket, snapshot: snapshot, now: Date()))
                .font(.subheadline).foregroundStyle(.secondary)
            if quotaCached {
                Label("上次同步的额度", systemImage: "clock").font(.caption).foregroundStyle(.secondary)
            } else if supportsForecast {
                TimelineView(.periodic(from: .now, by: 60)) { context in
                    Text(QuotaDisplayText.runway(bucket: bucket, provider: snapshot.codex, now: context.date).displayLabel)
                        .font(.caption).foregroundStyle(CompanionPalette.violet)
                }
            }
        }
    }

    @MainActor
    private func fetch(reason: String? = nil) async {
        guard !isLoading else { return }
        isLoading = true
        statusText = reason ?? "正在向 Mac 请求额度…"
        errorText = nil
        do {
            let result = try await BackgroundRefreshService.fetchAndSync(macURL: macURL, token: tokenInput)
            snapshot = result
            BackgroundRefreshService.scheduleIfEnabled()
            refreshDiagnostics()
            statusText = "已同步 · \(NumberFormatters.compactDate(result.updatedAt))"
        } catch {
            errorText = error.localizedDescription
            refreshDiagnostics()
            statusText = error.localizedDescription
        }
        isLoading = false
    }

    private func startAutoRefreshIfNeeded() {
        stopAutoRefresh()
        guard autoRefreshEnabled else {
            statusText = "已关闭自动刷新"
            return
        }
        autoRefreshTask = Task {
            await fetch(reason: "正在自动刷新…")
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: autoRefreshIntervalSeconds * 1_000_000_000)
                if Task.isCancelled { return }
                await fetch(reason: "正在自动刷新…")
            }
        }
    }

    private func stopAutoRefresh() {
        autoRefreshTask?.cancel()
        autoRefreshTask = nil
    }

    private func refreshDiagnostics() {
        watchConnectivityStatus = PhoneConnectivity.shared.diagnosticsStatus
    }

    private func loadToken() {
        let defaults = UserDefaults(suiteName: AppConstants.appGroupID) ?? .standard
        tokenInput = WatchTokenStore.migrateLegacyTokenIfNeeded(defaults: defaults)
    }

    @MainActor
    private func apply(pairing: PairingPayload) {
        macURL = pairing.macURL
        tokenInput = pairing.token
        _ = WatchTokenStore.save(pairing.token)
        statusText = "Mac 已配对"
        errorText = nil
        Task { await fetch(reason: "已配对，正在同步…") }
    }
}
