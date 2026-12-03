import AppKit
import SwiftUI

struct AboutSettings: View {
    private static let repository = URL(string: "https://github.com/keeencra/codex-quota-watch-plus")!

    private var version: String {
        let info = Bundle.main.infoDictionary ?? [:]
        let product = info["CodeCompanionDisplayVersion"] as? String ?? "版本未知"
        guard let build = info["CFBundleVersion"] as? String else { return product }
        return "\(product) · Mac 构建 \(build)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                Image(nsImage: NSApplication.shared.applicationIconImage)
                    .resizable()
                    .frame(width: 58, height: 58)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("码伴").font(.title.weight(.bold))
                        Text("CodeCompanion").foregroundStyle(.secondary)
                    }
                    Text(version).font(.callout).foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
            }
            Text("在屏幕顶部查看 Codex 任务和额度、DeepSeek 余额、系统性能及设备电量。")
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                Link(destination: Self.repository.appendingPathComponent("releases")) {
                    Label("查看发布记录", systemImage: "arrow.up.right")
                }
                AuthorSupportButton()
            }
            .buttonStyle(.bordered)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.primary.opacity(0.07)))

        SettingsGroup(title: "项目信息") {
            projectLink("项目主页", detail: "由 keeencra 维护", destination: Self.repository)
            Divider()
            projectLink("反馈问题", detail: "查看和提交 GitHub Issues",
                        destination: Self.repository.appendingPathComponent("issues"))
            Divider()
            projectLink("开源许可与致谢", detail: "AGPL-3.0 及上游项目许可",
                        destination: Self.repository.appendingPathComponent("blob/main/THIRD_PARTY_NOTICES.md"))
        }
    }

    private func projectLink(_ title: String, detail: String, destination: URL) -> some View {
        Link(destination: destination) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.body.weight(.medium)).foregroundStyle(.primary)
                    Text(detail).font(.callout).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "arrow.up.right").foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint(detail)
    }
}
