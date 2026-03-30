import SwiftUI

struct DashboardSummaryCard: View {
    let summary: MediaSummary
    let heroEyebrowText: String
    let heroSubtitleText: String
    let monthlyInsightText: String?
    let heroSupportingText: String?
    let primaryActionTitle: String
    let primaryActionSubtitle: String
    let primaryActionDestination: ReviewCategoryKind
    let statusMessage: String?
    let heroStatusText: String?
    let isLoading: Bool
    let isInsightLoading: Bool
    let errorMessage: String?

    private var shouldShowLoadingFooter: Bool {
        isLoading && heroSupportingText == nil
    }

    private var shouldShowInsightStatus: Bool {
        isInsightLoading && statusMessage != nil
    }

    private var overviewStats: [(String, String)] {
        [
            ("Screenshots", summary.screenshotCount.formatted()),
            ("Videos", summary.largeVideoCount.formatted()),
            ("Similar", summary.similarCount.formatted())
        ]
    }

    var body: some View {
        DashboardSummarySurface {
            VStack(alignment: .leading, spacing: 16) {
                heroContent
                overviewStrip
                actionBand
                supportBlock
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .padding(.vertical, -2)
    }

    private var overviewStatPairs: [(title: String, value: String)] {
        overviewStats.map { (title: $0.0, value: $0.1) }
    }

    private var overviewStatLayout: some View {
        VStack(spacing: 0) {
            ForEach(Array(overviewStatPairs.enumerated()), id: \.offset) { index, item in
                overviewStatRow(title: item.title, value: item.value)

                if index < overviewStatPairs.count - 1 {
                    Divider()
                        .overlay(.white.opacity(0.08))
                        .padding(.vertical, 2)
                }
            }
        }
    }

    private func overviewStatRow(title: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.72))
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 9)
    }

    private var overviewTitleText: String {
        "Across your cleanup categories"
    }

    private var overviewSubtitleText: String {
        "A quick read on where PhotoPilot found the most review volume."
    }

    private var overviewCompactSummaryText: String {
        "Screenshots, videos, and similar picks at a glance"
    }

    private var heroContent: some View {
        DashboardHeroTopRow {
            VStack(alignment: .leading, spacing: 9) {
                DashboardHeroBadge(text: heroEyebrowText)

                Text(summary.totalItemCount.formatted())
                    .font(.system(size: 45, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.84)

                Text(heroSubtitleText)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)

                if let monthlyInsightText {
                    DashboardMonthlyInsight(text: monthlyInsightText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 2)
            .padding(.leading, 2)
        } trailing: {
            summaryPreviewStack
                .padding(.top, 10)
        }
    }

    private var overviewStrip: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(overviewTitleText)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)

                ViewThatFits(in: .vertical) {
                    Text(overviewSubtitleText)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.62))
                        .fixedSize(horizontal: false, vertical: true)

                    Text(overviewCompactSummaryText)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.62))
                        .lineLimit(2)
                }
            }

            overviewStatLayout
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        }
    }

    private var actionBand: some View {
        NavigationLink(value: primaryActionDestination) {
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Next best action")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text(primaryActionTitle)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    Text(primaryActionSubtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.primary)
                    .padding(14)
                    .background(Color.primary.opacity(0.06), in: Circle())
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 18)
            .background(PhotoPilotTheme.surfaceColor, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.primary.opacity(0.06), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var supportBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let heroSupportingText {
                DashboardHeroFooter(message: heroSupportingText)
            }

            if let heroStatusText, heroStatusText != heroSupportingText {
                DashboardStatusMessage(message: heroStatusText)
            }

            if shouldShowLoadingFooter {
                DashboardLoadingFooter()
            }

            if shouldShowInsightStatus,
               let statusMessage,
               statusMessage != heroSupportingText,
               statusMessage != heroStatusText {
                DashboardStatusMessage(message: statusMessage)
            }

            if let errorMessage {
                DashboardErrorFooter(message: errorMessage)
            }
        }
    }

    private var summaryPreviewStack: some View {
        DashboardPreviewStackCard {
            ZStack {
                if summary.previewLocalIdentifiers.isEmpty {
                    DashboardPreviewPlaceholder(systemImage: "photo.stack.fill")
                } else {
                    ForEach(Array(summary.previewLocalIdentifiers.prefix(3).enumerated()), id: \.element) { index, localIdentifier in
                        PhotoThumbnailView(
                            localIdentifier: localIdentifier,
                            size: CGSize(width: 50, height: 66),
                            cornerRadius: 14
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(.white.opacity(0.18), lineWidth: 1)
                        }
                        .rotationEffect(.degrees(index == 0 ? -9 : (index == 1 ? -1 : 8)))
                        .offset(x: index == 0 ? -14 : (index == 1 ? 0 : 14), y: index == 1 ? 5 : 0)
                        .shadow(color: .black.opacity(0.18), radius: 7, y: 4)
                    }
                }
            }
        }
        .scaleEffect(1.02)
        .padding(.trailing, 8)
    }
}
