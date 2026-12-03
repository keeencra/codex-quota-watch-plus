import AppKit
import SwiftUI

private struct SupportCode: Identifiable {
    let name: String
    let image: NSImage
    var id: String { name }
}

private struct AuthorSupport {
    static let bundled = AuthorSupport(bundle: .main)
    let codes: [SupportCode]
    let link: URL?

    init(bundle: Bundle) {
        codes = [("wechat", "微信"), ("alipay", "支付宝")].compactMap { filename, name in
            guard let url = bundle.url(forResource: filename, withExtension: "png", subdirectory: "AuthorSupport"),
                  let image = NSImage(contentsOf: url), image.isValid else { return nil }
            return SupportCode(name: name, image: image)
        }
        if let file = bundle.url(forResource: "link", withExtension: "txt", subdirectory: "AuthorSupport"),
           let content = try? String(contentsOf: file, encoding: .utf8),
           let candidate = URL(string: content.trimmingCharacters(in: .whitespacesAndNewlines)),
           candidate.scheme?.lowercased() == "https", candidate.host?.isEmpty == false,
           candidate.user == nil, candidate.password == nil {
            link = candidate
        } else {
            link = nil
        }
    }
}

struct AuthorSupportButton: View {
    @State private var showingSupport = false

    var body: some View {
        Button {
            showingSupport = true
        } label: {
            Label("打赏支持", systemImage: "cup.and.saucer")
        }
        .accessibilityIdentifier("IslandAuthorSupport")
        .sheet(isPresented: $showingSupport) { AuthorSupportSheet(support: .bundled) }
    }
}

private struct AuthorSupportSheet: View {
    let support: AuthorSupport
    @State private var selection = 0
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("支持码伴", systemImage: "cup.and.saucer")
                .font(.title2.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            if support.codes.isEmpty && support.link == nil {
                Text("赞赏方式准备中").foregroundStyle(.secondary)
            } else {
                if !support.codes.isEmpty {
                    if support.codes.count > 1 {
                        Picker("赞赏方式", selection: $selection) {
                            ForEach(Array(support.codes.enumerated()), id: \.element.id) { index, code in
                                Text(code.name).tag(index)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                    }
                    let code = support.codes[selection]
                    VStack(spacing: 8) {
                        Image(nsImage: code.image)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 230, height: 230)
                            .padding(10)
                            .background(.white, in: RoundedRectangle(cornerRadius: 10))
                            .accessibilityLabel("\(code.name)赞赏码")
                        Text("用\(code.name)扫一扫，查看赞赏信息。")
                            .font(.callout).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
                if let link = support.link {
                    Link(destination: link) {
                        Label("打开作者的赞赏页", systemImage: "arrow.up.right")
                    }
                }
            }
            HStack {
                Spacer()
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .accessibilityIdentifier("IslandAuthorSupportClose")
            }
        }
        .padding(22)
        .frame(width: 340)
    }
}
