import XCTest
@testable import QuotaShared

final class TaskDashboardTests: XCTestCase {
    func testReceiptDoesNotConfuseQueueAcceptanceWithReply() throws {
        func receipt(_ status: String, _ ids: String = "") throws -> ConversationReceipt {
            let json = "{\"request_id\":\"request\",\"thread_id\":\"thread\",\"status\":\"" + status + "\"" + ids + "}"
            return try JSONDecoder().decode(ConversationReceipt.self, from: Data(json.utf8))
        }
        XCTAssertFalse(try receipt("queued").hasReply)
        XCTAssertFalse(try receipt("delivered").hasReply)
        XCTAssertFalse(try receipt("replied").hasReply)
        XCTAssertTrue(try receipt("replied", ",\"turn_id\":\"turn\",\"reply_id\":\"turn:reply\"").hasReply)
        let replied = try receipt("replied", ",\"turn_id\":\"turn\",\"reply_id\":\"reply\"")
        XCTAssertFalse(try receipt("queued").canReplace(replied, pendingID: "request"))
        XCTAssertFalse(replied.canReplace(nil, pendingID: "another-request"))
        XCTAssertFalse(replied.canReplace(nil, pendingID: nil))
        XCTAssertTrue(replied.canReplace(try receipt("queued"), pendingID: "request"))
        XCTAssertEqual(try receipt("queued").label, "已排队，等待桌面处理")
    }

    func testConversationEndpointRejectsPathInjectionAndNonHTTPS() {
        let path = "/tasks/00000000-0000-0000-0000-000000000001/replies"
        XCTAssertNotNil(ApprovalClient.endpoint(base: "https://example.com", path: path))
        XCTAssertNil(ApprovalClient.endpoint(base: "http://example.com", path: path))
        for invalid in ["/tasks/../replies", path + "/send", path + "?other=1", "/tasks/arbitrary/replies"] {
            XCTAssertNil(ApprovalClient.endpoint(base: "https://example.com", path: invalid))
        }
    }
    func testConversationReplyPayloadAndPhaseLabels() throws {
        let json = #"{"thread_id":"demo","replies":[{"id":"turn:item","text":"测试回复","phase":"commentary","truncated":false}],"limited":true,"can_send":false}"#
        let result = try JSONDecoder().decode(ConversationReplies.self, from: Data(json.utf8))
        XCTAssertEqual(result.threadID, "demo")
        XCTAssertEqual(result.replies.first?.label, "进展")
        XCTAssertEqual(result.replies.first?.text, "测试回复")
        XCTAssertTrue(result.limited)
    }

    func testInterruptedAndTerminalStaleTasksDoNotNeedAttention() {
        let snapshot = NeedsYouSnapshot.derived(
            tasks: [task("cancelled", "interrupted"), task("done", "finished", stale: true)],
            approvalCount: 0, approvalEnabled: false, connectionFailed: false)
        XCTAssertEqual(snapshot.state, .idle)
        XCTAssertTrue(snapshot.items.isEmpty)
    }
    func testCountsSeparateRunningWaitingAndStaleTasks() throws {
        let tasks = [
            task("a", "running"), task("b", "needs_approval"),
            task("c", "running", stale: true), task("d", "finished"), task("e", "stalled")
        ]
        let snapshot = TaskDashboardSnapshot(updatedAt: "now", tasks: tasks)
        XCTAssertEqual(snapshot.runningCount, 1)
        XCTAssertEqual(snapshot.attentionCount, 3)
        XCTAssertEqual(tasks[2].statusLabel, "状态待确认")
        XCTAssertEqual(tasks[0].displayTitle, "未命名任务 · a")
    }
    func testPayloadWithNullableTitleAndFractionalTimestamp() throws {
        let json = #"{"updated_at":"2026-09-11T16:00:00.123+00:00","tasks":[{"id":"t","title":null,"project":"Demo","status":"running","phase":"正在执行工具","updated_at":"now","started_at":"then","stale":false,"recent":[{"text":"开始处理","at":"now"}]}]}"#
        let snapshot = try JSONDecoder().decode(TaskDashboardSnapshot.self, from: Data(json.utf8))
        XCTAssertEqual(snapshot.tasks[0].displayTitle, "未命名任务 · t")
        XCTAssertEqual(snapshot.tasks[0].recent.count, 1)
        XCTAssertNotEqual(TaskTime.label(snapshot.updatedAt), "时间未知")
        XCTAssertEqual(TaskTime.label("invalid"), "时间未知")
        XCTAssertNotNil(ApprovalClient.endpoint(base: "https://example.com", path: "/tasks"))
        XCTAssertNil(ApprovalClient.endpoint(base: "https://example.com", path: "/tasks/other"))
    }
    func testProjectGroupsKeepDistinctIDsAndFilterActivity() {
        var a = task("a", "running"); a.projectID = "one"
        var b = task("b", "untracked"); b.projectID = "two"
        var c = task("c", "needs_approval"); c.projectID = "one"
        let snapshot = TaskDashboardSnapshot(updatedAt: "now", tasks: [a, b, c])
        XCTAssertEqual(snapshot.projectGroups(activeOnly: false).map(\.id), ["one", "two"])
        XCTAssertEqual(snapshot.projectGroups(activeOnly: false)[0].tasks.map(\.id), ["a", "c"])
        XCTAssertEqual(snapshot.projectGroups(activeOnly: true).map(\.id), ["one"])
        XCTAssertEqual(snapshot.runningCount, 1)
        XCTAssertEqual(snapshot.attentionCount, 1)
        XCTAssertEqual(b.statusLabel, "尚未监测")
    }
    func testDesktopNamesAndProjectIDDecodeAlongsideLegacyPayloads() throws {
        let json = #"{"updated_at":"now","tasks":[{"id":"abcdef123","title":"侧栏任务标题","project":"项目","project_id":"project-1","status":"untracked","phase":"尚未采集到任务活动","updated_at":"","started_at":"","stale":false,"recent":[]}]}"#
        let snapshot = try JSONDecoder().decode(TaskDashboardSnapshot.self, from: Data(json.utf8))
        XCTAssertEqual(snapshot.tasks[0].displayTitle, "侧栏任务标题")
        XCTAssertEqual(snapshot.tasks[0].projectID, "project-1")
        XCTAssertEqual(snapshot.projectGroups(activeOnly: false)[0].name, "项目")
        XCTAssertTrue(snapshot.projectGroups(activeOnly: true).isEmpty)
        XCTAssertEqual(task("abcdef", "finished").groupingID, "legacy:Project")
    }
    func testDesktopProjectOrderIncludesEmptyProjectsAndSurvivesActivityFilter() {
        var a = task("a", "running"); a.projectID = "one"
        var b = task("b", "running"); b.projectID = "two"
        var snapshot = TaskDashboardSnapshot(updatedAt: "now", tasks: [a, b])
        snapshot.projects = [DashboardProject(id: "two", name: "Second"),
                             DashboardProject(id: "empty", name: "Empty"),
                             DashboardProject(id: "one", name: "First")]
        XCTAssertEqual(snapshot.projectGroups(activeOnly: false).map(\.id), ["two", "empty", "one"])
        XCTAssertTrue(snapshot.projectGroups(activeOnly: false)[1].tasks.isEmpty)
        XCTAssertEqual(snapshot.projectGroups(activeOnly: true).map(\.id), ["two", "one"])
        snapshot.projects?.reverse()
        XCTAssertEqual(snapshot.projectGroups(activeOnly: false).map(\.id), ["one", "empty", "two"])
    }
    func testProjectManifestDecodesAndUnknownGroupsRemainVisible() throws {
        let json = #"{"updated_at":"now","projects":[{"id":"empty","name":"Empty"}],"tasks":[]}"#
        var snapshot = try JSONDecoder().decode(TaskDashboardSnapshot.self, from: Data(json.utf8))
        XCTAssertEqual(snapshot.projectGroups(activeOnly: false).map(\.id), ["empty"])
        snapshot = TaskDashboardSnapshot(updatedAt: "now", tasks: [task("free", "finished")], projects: snapshot.projects)
        XCTAssertEqual(snapshot.projectGroups(activeOnly: false).map(\.id), ["empty", "legacy:Project"])
    }
    func testSidebarSectionsKeepHierarchyMixedOrderAndDirectTasksUnique() throws {
        var a = task("a", "running"); a.projectID = "p"
        var b = task("b", "finished"); b.projectID = "p"
        let json = #"[{"id":"custom","name":"Work","items":[{"kind":"task","id":"a"},{"kind":"project","id":"p"}]},{"id":"threads","name":"项目","items":[{"kind":"project","id":"empty"}]}]"#
        var snapshot = TaskDashboardSnapshot(updatedAt: "now", tasks: [a, b], projects: [
            DashboardProject(id: "p", name: "Project"), DashboardProject(id: "empty", name: "Empty")])
        snapshot.sections = try JSONDecoder().decode([DashboardSection].self, from: Data(json.utf8))
        let sections = snapshot.sidebarSections(activeOnly: false)
        XCTAssertEqual(sections.map(\.name), ["Work", "项目"])
        XCTAssertEqual(sections[0].groups.map(\.id), ["task:a", "project:p"])
        XCTAssertEqual(sections[0].groups[1].tasks.map(\.id), ["b"])
        XCTAssertFalse(sections[0].groups[0].isProject)
        XCTAssertTrue(sections[1].groups[0].tasks.isEmpty)
        let active = snapshot.sidebarSections(activeOnly: true)
        XCTAssertEqual(active.count, 1)
        XCTAssertEqual(active[0].groups.map(\.id), ["task:a"])
    }
    func testSidebarMissingItemsAndLegacyPayloadKeepTasksVisible() throws {
        var snapshot = TaskDashboardSnapshot(updatedAt: "now", tasks: [task("a", "running")])
        XCTAssertEqual(snapshot.sidebarSections(activeOnly: false)[0].id, "legacy")
        let json = #"[{"id":"empty","name":"Empty","items":[{"kind":"project","id":"deleted"},{"kind":"task","id":"deleted"}]}]"#
        snapshot.sections = try JSONDecoder().decode([DashboardSection].self, from: Data(json.utf8))
        XCTAssertEqual(snapshot.sidebarSections(activeOnly: false).map(\.id), ["empty", "fallback"])
        XCTAssertEqual(snapshot.sidebarSections(activeOnly: true)[0].groups[0].tasks.map(\.id), ["a"])
    }
    func testNeedsYouPayloadDecodesAndPrioritizedItemsStayOrdered() throws {
        let json = #"{"updated_at":"now","tasks":[],"needs_you":{"state":"needs_you","count":2,"approval_count":1,"input_count":1,"attention_count":0,"running_count":2,"updated_at":"now","items":[{"id":"approval","kind":"approval","title":"Project · Bash","project":"Project","status":"needs_approval","summary":"等待你查看完整操作并确认","updated_at":"now"},{"id":"input","kind":"task","title":"回答架构问题","project":"Project","status":"needs_input","summary":"等待你的回复","updated_at":"now"}]}}"#
        let snapshot = try JSONDecoder().decode(TaskDashboardSnapshot.self, from: Data(json.utf8))
        let status = try XCTUnwrap(snapshot.needsYou)
        XCTAssertEqual(status.state, .needsYou)
        XCTAssertEqual(status.label, "需要你")
        XCTAssertEqual(status.detailText, "1 待审批 · 1 待回复 · 2 运行中")
        XCTAssertEqual(status.items.map(\.id), ["approval", "input"])
    }
    func testNeedsYouFallbackUsesApprovalInputAttentionAndRunningPriority() {
        let approval = NeedsYouSnapshot.derived(
            tasks: [task("input", "needs_input"), task("run", "running")],
            approvalCount: 1, approvalEnabled: true, connectionFailed: false
        )
        XCTAssertEqual(approval.state, .needsYou)
        XCTAssertEqual(approval.count, 2)
        XCTAssertEqual(approval.detailText, "1 待审批 · 1 待回复 · 1 运行中")

        let attention = NeedsYouSnapshot.derived(
            tasks: [task("stale", "running", stale: true), task("run", "running")],
            approvalCount: 0, approvalEnabled: false, connectionFailed: false
        )
        XCTAssertEqual(attention.state, .attention)
        XCTAssertEqual(attention.attentionCount, 1)

        let running = NeedsYouSnapshot.derived(
            tasks: [task("run", "running"), task("done", "finished")],
            approvalCount: nil, approvalEnabled: nil, connectionFailed: false
        )
        XCTAssertEqual(running.state, .running)
        XCTAssertEqual(running.items.map(\.id), ["run"])

        let idle = NeedsYouSnapshot.derived(
            tasks: [task("done", "finished")],
            approvalCount: 0, approvalEnabled: true, connectionFailed: false
        )
        XCTAssertEqual(idle.state, .idle)
    }
    private func task(_ id: String, _ status: String, stale: Bool = false) -> DashboardTask {
        DashboardTask(id: id, project: "Project", title: nil, status: status, phase: "phase", updatedAt: "now", startedAt: "then", stale: stale, recent: [])
    }
}
