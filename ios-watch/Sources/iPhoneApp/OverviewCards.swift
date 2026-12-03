import SwiftUI

extension View {
    func phoneCard(_ tint: Color = .secondary, padding: CGFloat = 15) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .islandSurface(tint)
    }
}

struct DisclosureArrow: View {
    var body: some View {
        Image(systemName: "chevron.right").font(.caption.weight(.semibold))
            .foregroundStyle(.secondary).accessibilityHidden(true)
    }
}

struct PhoneInboxCard: View {
    let status: NeedsYouSnapshot
    let connecting: Bool

    var body: some View {
        HStack(spacing: 12) {
            if connecting {
                ProgressView().controlSize(.small)
            } else {
                NeedsYouStatusLight(state: status.state)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(connecting ? "正在连接 Mac" : status.label).font(.headline)
                Text(connecting ? "等待读取任务状态" : status.detailText)
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            DisclosureArrow()
        }
        .phoneCard(connecting ? .secondary : status.state.tint)
        .accessibilityElement(children: .combine)
    }
}

struct PhoneTaskTile: View {
    let title: String
    let count: Int?
    let caption: String
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Image(systemName: symbol).foregroundStyle(tint).accessibilityHidden(true)
                Text(title).font(.subheadline.weight(.semibold))
                Spacer(minLength: 0)
                DisclosureArrow()
            }
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                Text(count.map(String.init) ?? "—")
                    .font(.system(.title2, design: .rounded, weight: .bold)).monospacedDigit()
                Text(caption).font(.caption).foregroundStyle(.secondary)
            }
        }
        .phoneCard(tint)
        .accessibilityElement(children: .combine)
    }
}

struct PhoneQuotaCard: View {
    let snapshot: WatchSnapshot
    let failed: Bool
    let now: Date
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let provider = snapshot.codex
        let selection = WatchDisplayData.codexWindows(from: provider.buckets)
        let bucket = selection.sevenDay ?? selection.fiveHour ?? selection.otherWindows.first
        let summary = WatchComplicationSummary(snapshot: snapshot, failed: failed, now: now)
        let configured = provider.status != "not_configured"
        let window = bucket?.window ?? provider.window
        let period = QuotaDisplayText.windowTitle(window)
        let percent = configured ? QuotaDisplayText.remainingPercent(bucket: bucket, fallback: provider) : nil
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(spacing: 22))
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "terminal.fill").foregroundStyle(CompanionPalette.violet)
                Text("Codex").font(.headline)
                Spacer(minLength: 0)
                if configured, provider.planLabel != "套餐未知" {
                    Text(provider.planLabel).font(.subheadline.weight(.semibold)).foregroundStyle(CompanionPalette.violet)
                }
                DisclosureArrow()
            }
            layout {
                CompanionQuotaRing(percent: percent, cached: summary.cached)
                VStack(alignment: .leading, spacing: 6) {
                    Text(period == "额度" || !configured ? "剩余额度" : period + "额度").font(.title3.weight(.semibold))
                    if configured {
                        Text(QuotaDisplayText.windowResetLabel(bucket: bucket, snapshot: snapshot, now: now))
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    if summary.cached && configured {
                        Label("上次同步的额度", systemImage: "clock").font(.caption).foregroundStyle(.secondary)
                    } else if configured, let bucket {
                        Text(QuotaDisplayText.runway(bucket: bucket, provider: provider, now: now).displayLabel)
                            .font(.footnote).foregroundStyle(CompanionPalette.violet)
                    } else if !configured {
                        Text(failed ? "额度同步失败" : "等待 Mac 同步").font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }
            Divider()
            ViewThatFits(in: .horizontal) {
                HStack { secondaryQuota(selection); Spacer(minLength: 10); updateLabel(configured) }
                VStack(alignment: .leading, spacing: 5) { secondaryQuota(selection); updateLabel(configured) }
            }
            .font(.caption).foregroundStyle(.secondary)
        }
        .phoneCard(CompanionPalette.violet, padding: 17)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func secondaryQuota(_ selection: CodexWindowSelection) -> some View {
        if selection.sevenDay != nil, let short = selection.fiveHour {
            Text("5 小时剩余 " + NumberFormatters.percent(short.remainingPercent)).monospacedDigit()
        } else {
            Text("额度详情")
        }
    }

    private func updateLabel(_ configured: Bool) -> Text {
        Text(configured ? QuotaDisplayText.watchUpdateLabel(snapshot: snapshot) : "等待同步")
    }
}
