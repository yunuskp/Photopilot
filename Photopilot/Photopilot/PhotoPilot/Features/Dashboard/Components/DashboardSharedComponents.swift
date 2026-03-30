import SwiftUI

struct DashboardHeroSurface<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(PhotoPilotTheme.heroGradient)
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(0.08), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: .black.opacity(0.12), radius: 14, y: 8)
    }
}

struct DashboardCountBadge: View {
    let value: String

    var body: some View {
        Text(value)
            .font(.caption.weight(.bold))
            .foregroundStyle(.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.primary.opacity(0.06))
            .clipShape(Capsule())
    }
}

struct DashboardChevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.secondary)
            .padding(10)
            .background(Color.primary.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct DashboardStatusMessage: View {
    let message: String

    var body: some View {
        Label {
            Text(message)
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.76))
                .lineLimit(1)
        } icon: {
            Image(systemName: "sparkles")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white.opacity(0.76))
        }
        .labelStyle(.titleAndIcon)
    }
}

struct DashboardMonthlyInsight: View {
    let text: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "bolt.horizontal.circle.fill")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white.opacity(0.84))

            Text(text)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white.opacity(0.82))
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(.white.opacity(0.08))
        .clipShape(Capsule())
    }
}

struct DashboardSectionHeader: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 18, height: 18)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 2)
    }
}

struct DashboardTrustCard: View {
    let title: String
    let message: String
    let systemImage: String

    var body: some View {
        PremiumSectionCard {
            HStack(alignment: .top, spacing: 14) {
                HeroIconTile(systemImage: systemImage)

                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.headline)
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct DashboardHeroTopRow<Leading: View, Trailing: View>: View {
    @ViewBuilder private let leading: () -> Leading
    @ViewBuilder private let trailing: () -> Trailing

    init(
        @ViewBuilder leading: @escaping () -> Leading,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) {
        self.leading = leading
        self.trailing = trailing
    }

    var body: some View {
        HStack(alignment: .top) {
            leading()
            Spacer(minLength: 16)
            trailing()
        }
    }
}

struct DashboardHeroBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.white.opacity(0.12))
            .clipShape(Capsule())
    }
}

struct DashboardHeroInformation: View {
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 12) {
            HeroIconTile(systemImage: "lock.shield.fill")

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.74))
            }

            Spacer(minLength: 0)
        }
    }
}

struct DashboardContentCard<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        AppCard(padding: 16, cornerRadius: 22) {
            content()
        }
    }
}

struct DashboardCompactInfo: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption2)
            .foregroundStyle(.secondary)
            .minimumScaleFactor(0.85)
    }
}

struct DashboardStatBadge: View {
    let value: String

    var body: some View {
        DashboardCountBadge(value: value)
    }
}

struct DashboardActionChevron: View {
    var body: some View {
        DashboardChevron()
    }
}

struct DashboardCategoryPreviewTile: View {
    let content: AnyView

    var body: some View {
        content
            .frame(width: 54, height: 54)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.primary.opacity(0.06), lineWidth: 1)
            }
    }
}

struct DashboardLoadingFooter: View {
    var body: some View {
        HStack(spacing: 10) {
            ProgressView()
                .controlSize(.small)
            Text("Refreshing your latest library summary")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.78))
        }
    }
}

struct DashboardPreviewPlaceholder: View {
    let systemImage: String

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.1))
                .frame(width: 54, height: 54)
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))
        }
    }
}

struct DashboardPreviewFrame<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.white.opacity(0.08))
            content()
        }
        .frame(width: 74, height: 58)
    }
}

struct DashboardHeroStats: View {
    let items: [(String, String)]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.0)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(item.1)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if index < items.count - 1 {
                    Divider()
                        .overlay(.white.opacity(0.12))
                }
            }
        }
    }
}

struct DashboardSectionContainer<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
    }
}

struct DashboardErrorFooter: View {
    let message: String

    var body: some View {
        InlineErrorView(message: message)
    }
}

struct DashboardPreviewStackCard<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.white.opacity(0.08))
                .frame(width: 94, height: 74)
            content()
        }
    }
}

struct DashboardInfoCallout: View {
    let title: String
    let subtitle: String

    var body: some View {
        DashboardHeroInformation(title: title, subtitle: subtitle)
    }
}

struct DashboardSectionSpacing: View {
    var body: some View {
        Color.clear.frame(height: 2)
    }
}

struct DashboardSectionCard<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        PremiumSectionCard {
            content()
        }
    }
}

struct DashboardInlineMessage: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
    }
}

struct DashboardMiniCaption: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.secondary)
    }
}

struct DashboardSurfaceCaption: View {
    let text: String

    var body: some View {
        DashboardMiniCaption(text: text)
    }
}

struct DashboardFooterNote: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct DashboardDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.06))
            .frame(height: 1)
    }
}

struct DashboardSettingsRow: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
    }
}

struct DashboardHeroFooter: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.footnote)
            .foregroundStyle(.white.opacity(0.78))
    }
}

struct DashboardCalloutCard: View {
    let title: String
    let subtitle: String

    var body: some View {
        DashboardInfoCallout(title: title, subtitle: subtitle)
    }
}

struct DashboardHeaderCopy: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct DashboardHeroPanel<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        DashboardHeroSurface {
            content()
        }
    }
}

struct DashboardSecondarySurface<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        DashboardContentCard {
            content()
        }
    }
}

struct DashboardSummarySurface<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        DashboardHeroSurface {
            content()
        }
    }
}

struct DashboardHeroMetaText: View {
    let title: String
    let subtitle: String

    var body: some View {
        DashboardHeaderCopy(title: title, subtitle: subtitle)
    }
}

struct DashboardContextNote: View {
    let text: String

    var body: some View {
        DashboardInlineMessage(text: text)
    }
}

struct DashboardTrustSurface: View {
    let title: String
    let message: String
    let systemImage: String

    var body: some View {
        DashboardTrustCard(title: title, message: message, systemImage: systemImage)
    }
}

struct DashboardSettingsSurface: View {
    let title: String
    let subtitle: String

    var body: some View {
        DashboardSettingsRow(title: title, subtitle: subtitle)
    }
}
