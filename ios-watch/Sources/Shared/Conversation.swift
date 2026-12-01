import Foundation

/// Foreground-only reply text; never added to quota/widget snapshots.
public struct ConversationReplies: Decodable {
    public let threadID: String
    public let replies: [ConversationReply]
    public let limited: Bool
    public let canSend: Bool?
    enum CodingKeys: String, CodingKey {
        case threadID = "thread_id", replies, limited
        case canSend = "can_send"
    }
}

public struct ConversationReply: Decodable, Identifiable {
    public let id: String
    public let text: String
    public let turnID: String?
    enum CodingKeys: String, CodingKey {
        case id, text, phase, truncated
        case turnID = "turn_id"
    }
    public let phase: String
    public let truncated: Bool
    public var label: String {
        switch phase {
        case "final_answer": return "回复"
        case "commentary": return "进展"
        case "partial_answer": return "阶段回复"
        default: return "消息"
        }
    }
}

struct TurnReview: Decodable {
    struct File: Decodable {
        let name, kind, status, diff: String
        let truncated: Bool
    }
    struct Test: Decodable {
        let runner, status: String
        let exitCode: Int?
        let diagnostic: String?
        var isFailure: Bool { exitCode.map { $0 != 0 } ?? (status == "failed") }
        var outcome: String {
            if let code = exitCode {
                return code == 0 ? "成功 · 退出码 0" : "失败 · 退出码 " + String(code)
            }
            switch status {
            case "inProgress": return "执行中"
            case "failed": return "失败"
            case "declined": return "已拒绝"
            default: return "退出码待确认"
            }
        }
    }
    let threadID, turnID: String
    let files: [File]
    let tests: [Test]
    let builds: [Test]?
    let limited: Bool
}

public struct ConversationReceipt: Decodable {
    public let requestID: String
    public let threadID: String
    public let status: String
    public let queueID: String?
    public let turnID: String?
    public let replyID: String?
    enum CodingKeys: String, CodingKey {
        case requestID = "request_id", threadID = "thread_id", status
        case queueID = "queue_id", turnID = "turn_id", replyID = "reply_id"
    }
    public var hasReply: Bool { status == "replied" && turnID != nil && replyID != nil }
    private var progress: Int {
        if hasReply { return 3 }
        switch status {
        case "delivered": return 2
        case "queued": return 1
        default: return 0
        }
    }
    func canReplace(_ previous: ConversationReceipt?, pendingID: String?) -> Bool {
        guard requestID == pendingID else { return false }
        guard let previous, previous.requestID == requestID else { return true }
        return progress >= previous.progress
    }
    public var label: String {
        switch status {
        case "queued": return "已排队，等待桌面处理"
        case "delivered": return "桌面已收到，等待回复"
        case "replied": return hasReply ? "已收到新回复" : "发送结果待确认"
        default: return "发送结果待确认，请勿重复发送"
        }
    }
}

#if canImport(SwiftUI)
import SwiftUI
import CryptoKit

@MainActor final class ConversationModel: ObservableObject {
    let id: String
    let base: String
    let token: String
    private let pendingKey: String
    @Published private(set) var snapshot: ConversationReplies?
    @Published private(set) var receipt: ConversationReceipt?
    @Published private(set) var pendingID: String?
    @Published private(set) var sending = false
    @Published private(set) var loading = false
    @Published private(set) var error: String?
    private var visible = false
    private var generation = 0

    init(id: String, base: String, token: String) {
        self.id = id; self.base = base; self.token = token
        let scope = SHA256.hash(data: Data((base + "\n" + token + "\n" + id).utf8))
            .map { String(format: "%02x", $0) }.joined()
        pendingKey = "conversation.pending." + scope
        pendingID = UserDefaults.standard.string(forKey: pendingKey)
    }
    var canSend: Bool {
        snapshot?.canSend == true && !sending && (pendingID == nil || receipt?.hasReply == true)
    }
    func activate() { visible = true }
    func hide() {
        visible = false
        generation += 1
        snapshot = nil
        error = nil
    }
    func acknowledgeCheckedOnMac() {
        guard !sending else { return }
        pendingID = nil
        receipt = nil
        UserDefaults.standard.removeObject(forKey: pendingKey)
    }
    func send(_ text: String) async {
        guard visible, canSend, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              text.utf8.count <= 8000 else { return }
        sending = true
        defer { sending = false }
        let requestID = UUID().uuidString.lowercased()
        // Save identifiers only, before starting the request. Never persist the prompt.
        pendingID = requestID
        receipt = nil
        UserDefaults.standard.set(requestID, forKey: pendingKey)
        do {
            let result = try await ApprovalClient.sendMessage(base: base, token: token, id: id, requestID: requestID, text: text)
            if result.canReplace(receipt, pendingID: pendingID) { receipt = result }
            error = nil
        } catch {
            self.error = "尚未确认是否送达，请查询发送状态或在 Mac 核对，不要重复提交。"
        }
        await refresh()
    }
    func refresh() async {
        guard visible, !loading else { return }
        loading = true
        let version = generation
        defer { loading = false }
        if let pendingID {
            do {
                let result = try await ApprovalClient.messageStatus(base: base, token: token, id: id, requestID: pendingID)
                guard visible, generation == version, !Task.isCancelled else { return }
                guard result.canReplace(receipt, pendingID: self.pendingID) else { return }
                receipt = result
                error = nil
            } catch {
                guard visible, generation == version, !Task.isCancelled else { return }
                guard self.pendingID == pendingID else { return }
                self.error = "暂时无法核实发送状态；请稍后查询，不要重复发送。"
            }
        }
        do {
            let result = try await ApprovalClient.replies(base: base, token: token, id: id)
            guard visible, generation == version, !Task.isCancelled else { return }
            snapshot = result
            if pendingID == nil { error = nil }
        } catch {
            guard visible, generation == version, !Task.isCancelled else { return }
            snapshot = nil
            self.error = "暂时无法读取回复，请确认 Mac 在线并已启用续聊服务。"
        }
    }
}

#if os(iOS)
private struct TurnReviewView: View {
    let model: ConversationModel
    let turn: String
    @Binding var draft: String
    @Environment(\.dismiss) private var dismiss
    @State private var proposedDraft: String?
    @Environment(\.scenePhase) private var phase
    @State private var review: TurnReview?
    @State private var failed = false
    @State private var attempt = 0
    @ViewBuilder private func commandRow(_ command: TurnReview.Test) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            LabeledContent(command.runner, value: command.outcome)
            if command.isFailure {
                Text(command.diagnostic ?? "请在 Mac 查看完整错误输出。")
                    .font(.caption).foregroundStyle(.secondary)
                Button("起草修复指令") {
                    let message = "请检查轮次 " + turn + " 中失败的 " + command.runner
                        + "（" + command.outcome + "），先说明原因，再修复并重新验证。"
                    if draft.isEmpty {
                        draft = message
                        dismiss()
                    } else {
                        proposedDraft = message
                    }
                }.buttonStyle(.borderless)
            }
        }
    }

    var body: some View {
        List {
            if let review {
                Section("文件变更记录") {
                    if review.files.isEmpty { Text("未读取到文件变更记录") }
                    ForEach(Array(review.files.enumerated()), id: \.offset) { _, file in
                        DisclosureGroup {
                            Text(verbatim: file.diff.isEmpty ? "无可显示的差异" : file.diff)
                                .font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                            if file.truncated { Text("差异已截取").font(.caption) }
                        } label: {
                            VStack(alignment: .leading) {
                                Text(verbatim: file.name)
                                Text(verbatim: file.kind + " · " + file.status).font(.caption)
                            }
                        }
                    }
                }
                Section("测试命令记录") {
                    if review.tests.isEmpty { Text("未识别到测试命令") }
                    ForEach(Array(review.tests.enumerated()), id: \.offset) { _, test in
                        commandRow(test)
                    }
                }
                if let builds = review.builds {
                    Section("构建命令记录") {
                        if builds.isEmpty { Text("未识别到构建命令") }
                        ForEach(Array(builds.enumerated()), id: \.offset) { _, build in
                            commandRow(build)
                        }
                    }
                }
                Button("刷新本轮结果") { attempt += 1 }
                if review.limited { Text("仅显示部分记录，请在 Mac 查看完整轮次。") }
            } else if failed { Button("读取失败，重新加载") { attempt += 1 } }
            else { ProgressView("读取本轮记录") }
        }
        .navigationTitle("本轮结果")
        .confirmationDialog("已有草稿，要追加修复要求吗？", isPresented: Binding(
            get: { proposedDraft != nil }, set: { if !$0 { proposedDraft = nil } }
        ), presenting: proposedDraft) { message in
            Button("追加到草稿") { draft += "\n" + message; dismiss() }
            Button("保留原草稿", role: .cancel) {}
        }
        .task(id: "\(phase)-\(attempt)") {
            review = nil
            failed = false
            guard phase == .active else { return }
            do {
                let result = try await ApprovalClient.review(base: model.base, token: model.token, id: model.id, turn: turn)
                if !Task.isCancelled { review = result }
            } catch { if !Task.isCancelled { failed = true } }
        }
    }
}

struct ConversationView: View {
    let title: String
    @StateObject private var model: ConversationModel
    @Environment(\.scenePhase) private var scenePhase
    @FocusState private var editingDraft: Bool
    @State private var draft = ""
    @State private var confirmChecked = false

    init(id: String, title: String, base: String, token: String) {
        self.title = title
        _model = StateObject(wrappedValue: ConversationModel(id: id, base: base, token: token))
    }
    var body: some View {
        List {
            Section {
                Text(title).font(.headline)
                Text("追加内容进入此聊天的待发送队列，当前任务结束后继续。审批和补充问题请使用各自入口。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if let error = model.error {
                Text(error).font(.callout).foregroundStyle(.orange)
            }
            if model.pendingID != nil {
                Section("本次发送") {
                    Label(model.receipt?.label ?? "正在确认发送结果", systemImage: model.receipt?.hasReply == true ? "checkmark.bubble" : "clock")
                    Button("查询发送状态") { Task { await model.refresh() } }
                        .disabled(model.loading || model.sending)
                    if model.receipt?.hasReply != true {
                        Button("已在 Mac 核对，开始下一条") { confirmChecked = true }
                            .font(.caption).disabled(model.sending)
                    }
                }
            }
            Section("追加指令") {
                TextField("补充要求或下一步指令", text: $draft, axis: .vertical)
                    .lineLimit(3...8).disabled(!model.canSend)
                    .focused($editingDraft)
                    .accessibilityIdentifier("conversation.message")
                Button {
                    let text = draft
                    Task {
                        await model.send(text)
                        if model.receipt?.status != "uncertain", model.receipt != nil { draft = "" }
                    }
                } label: {
                    Label(model.sending ? "提交中" : "发送到此聊天", systemImage: "paperplane.fill")
                }
                .accessibilityIdentifier("conversation.send")
                .disabled(!model.canSend || draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || draft.count > 2000 || draft.utf8.count > 8000)
                if draft.count > 2000 || draft.utf8.count > 8000 {
                    Text("请将本次追加内容缩短至 2000 字以内。")
                        .font(.caption).foregroundStyle(.orange)
                }
                if let snapshot = model.snapshot, snapshot.canSend != true {
                    Text("Mac 尚未启用发送，当前仅查看回复。")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            if model.loading { ProgressView("读取中") }
            if let snapshot = model.snapshot {
                if snapshot.replies.isEmpty {
                    Text("最近活动中暂无可显示的回复。")
                        .foregroundStyle(.secondary)
                }
                ForEach(snapshot.replies) { reply in
                    Section(reply.id == model.receipt?.replyID ? "本次新回复" : reply.label) {
                        Text(verbatim: reply.text).textSelection(.enabled)
                        if let turn = reply.turnID, UUID(uuidString: turn) != nil {
                            NavigationLink("查看本轮结果") { TurnReviewView(model: model, turn: turn, draft: $draft) }
                        }
                        if reply.truncated {
                            Text("长回复已截取，请在 Mac 查看全文。")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                if snapshot.limited {
                    Text("这里只展示最近部分回复，更早内容请在 Mac 查看。")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            Button("刷新回复") { Task { await model.refresh() } }.disabled(model.loading)
        }
        .navigationTitle("回复与续聊")
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完成") { editingDraft = false }
            }
        }
        .confirmationDialog("确认已在 Mac 核实上一条指令？", isPresented: $confirmChecked, titleVisibility: .visible) {
            Button("已核实，开始下一条") { model.acknowledgeCheckedOnMac(); draft = "" }
        } message: {
            Text("此操作只结束手机上的查询，不会取消或重发桌面的指令。")
        }
        .task(id: "\(scenePhase)-\(model.pendingID ?? "")") {
            if scenePhase != .active { model.hide(); draft = ""; return }
            model.activate()
            await model.refresh()
            // Foreground bounded polling only; no background task or timed resubmission.
            for _ in 0..<40 {
                guard model.pendingID != nil, model.receipt?.hasReply != true, !Task.isCancelled else { break }
                do { try await Task.sleep(nanoseconds: 3_000_000_000) } catch { break }
                await model.refresh()
            }
        }
        .onDisappear { model.hide() }
    }
}
#endif
#endif
