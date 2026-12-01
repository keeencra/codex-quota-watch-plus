import ActivityKit
import BackgroundTasks
import SwiftUI
import WidgetKit

@main
struct QuotaPhoneApp: App {
    init() {
        RemoteEndpointMigration.applyBundled(key: AppConstants.macURLKey)
        _ = PhoneConnectivity.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .backgroundTask(.appRefresh(AppConstants.backgroundRefreshTaskID)) {
            await BackgroundRefreshService.runScheduledRefresh()
        }
    }
}

enum BackgroundRefreshResult {
    case success(WatchSnapshot)
    case failure(String)
}

enum BackgroundRefreshService {
    private static let refreshInterval: TimeInterval = 15 * 60

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: AppConstants.appGroupID) ?? .standard
    }

    private static var storedMacURL: String {
        defaults.string(forKey: AppConstants.macURLKey) ?? "http://127.0.0.1:8787"
    }

    private static var storedToken: String {
        WatchTokenStore.migrateLegacyTokenIfNeeded(defaults: defaults)
    }

    static func scheduleIfEnabled() {
        let enabled = defaults.object(forKey: AppConstants.autoRefreshKey) as? Bool ?? true
        guard enabled else {
            BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: AppConstants.backgroundRefreshTaskID)
            return
        }

        let request = BGAppRefreshTaskRequest(identifier: AppConstants.backgroundRefreshTaskID)
        request.earliestBeginDate = Date(timeIntervalSinceNow: refreshInterval)
        try? BGTaskScheduler.shared.submit(request)
    }

    static func cancel() {
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: AppConstants.backgroundRefreshTaskID)
    }

    static func fetchAndSync(macURL: String, token: String) async throws -> WatchSnapshot {
        let result = try await UsageClient().fetchCompact(macAgentBaseURL: macURL, token: token)
        await MainActor.run {
            SharedUsageStore.shared.save(result)
            WidgetCenter.shared.reloadAllTimelines()
            PhoneConnectivity.shared.send(snapshot: result, macURL: macURL, token: token)
        }
        return result
    }

    static func runWatchRequestedRefresh() async -> BackgroundRefreshResult {
        scheduleIfEnabled()
        do {
            let snapshot = try await fetchAndSync(macURL: storedMacURL, token: storedToken)
            return .success(snapshot)
        } catch {
            return .failure(error.localizedDescription)
        }
    }

    static func runScheduledRefresh() async {
        scheduleIfEnabled()
        if UserDefaults.standard.bool(forKey: TaskStatusActivity.preference),
           !Activity<TaskActivityAttributes>.activities.isEmpty {
            let snapshot = try? await ApprovalClient.tasks(base: storedMacURL, token: storedToken)
            if !Task.isCancelled { await TaskStatusActivity.reconcile(snapshot?.needsYou, allowStart: false) }
        }
        _ = try? await fetchAndSync(macURL: storedMacURL, token: storedToken)
    }
}

@MainActor
enum TaskStatusActivity {
    nonisolated static let preference = "taskStatusLiveActivityEnabled"
    private static var latestSnapshotDate: Date?
    private static var pending: Task<Void, Never>?

    static func reconcile(_ snapshot: NeedsYouSnapshot?, allowStart: Bool) async {
        // Serialize ActivityKit operations across foreground and background refreshes.
        let previous = pending
        let work = Task { @MainActor in
            await previous?.value
            let activities = Activity<TaskActivityAttributes>.activities
            guard UserDefaults.standard.bool(forKey: preference),
                  ActivityAuthorizationInfo().areActivitiesEnabled else {
                latestSnapshotDate = nil
                for activity in activities { await activity.end(nil, dismissalPolicy: .immediate) }
                return
            }
            let now = Date()
            guard let snapshot, let sampled = TaskTime.date(snapshot.updatedAt),
                  sampled > now.addingTimeInterval(-60), sampled <= now.addingTimeInterval(30),
                  latestSnapshotDate.map({ sampled >= $0 }) ?? true else { return }
            latestSnapshotDate = sampled
            guard let state = TaskActivityState(snapshot) else {
                for activity in activities { await activity.end(nil, dismissalPolicy: .immediate) }
                return
            }
            let content = ActivityContent(state: state, staleDate: min(now, sampled).addingTimeInterval(60))
            if let existing = activities.first {
                await existing.update(content)
                for extra in activities.dropFirst() { await extra.end(nil, dismissalPolicy: .immediate) }
            } else if allowStart && UIApplication.shared.applicationState == .active {
                _ = try? Activity.request(attributes: TaskActivityAttributes(), content: content, pushType: nil)
            }
        }
        pending = work
        await work.value
    }
}
