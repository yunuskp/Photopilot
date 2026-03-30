import SwiftUI

struct MediaHeroPreview: View {
    let item: ReviewItem

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            MediaPreview(item: item)
                .frame(height: 420)
                .overlay {
                    LinearGradient(
                        colors: [.black.opacity(0.02), .black.opacity(0.42)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }

            VStack(alignment: .leading, spacing: 10) {
                ReviewMediaTypeBadge(text: item.mediaKind.title)

                if let emphasisText = item.emphasisText {
                    AccentBadge(text: emphasisText)
                }

                Text(item.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(2)

                Text(item.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.82))
                    .lineLimit(2)
            }
            .padding(24)
        }
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: .black.opacity(0.14), radius: 20, y: 10)
    }
}

struct ReviewReasonCard: View {
    let title: String
    let message: String

    var body: some View {
        PremiumSectionCard {
            VStack(alignment: .leading, spacing: 14) {
                SectionEyebrow(title: title, subtitle: "Why PhotoPilot suggested this", systemImage: "sparkles")

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct DetailMetadataCard: View {
    let rows: [(String, String)]

    var body: some View {
        PremiumSectionCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionEyebrow(title: "Details", subtitle: "Quick reference", systemImage: "info.circle.fill")

                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    MetadataRow(label: row.0, value: row.1)

                    if index < rows.count - 1 {
                        Divider()
                    }
                }
            }
        }
    }
}

struct DetailActionsCard<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        PremiumSectionCard {
            VStack(alignment: .leading, spacing: 14) {
                SectionEyebrow(title: "Actions", subtitle: "Keep full control in Photos", systemImage: "hand.tap.fill")
                content()
            }
        }
    }
}

struct DetailActionRow: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let tint: Color

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(tint.opacity(0.12))
                    .frame(width: 42, height: 42)

                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tint)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
    }
}

struct ReviewMediaTypeBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.black.opacity(0.22))
            .clipShape(Capsule())
    }
}

struct DetailSummaryStrip: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        PremiumSectionCard(padding: 18, cornerRadius: 22) {
            HStack(spacing: 14) {
                HeroIconTile(systemImage: systemImage)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct DetailPrimaryActionCard<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        PremiumSectionCard {
            VStack(alignment: .leading, spacing: 14) {
                SectionEyebrow(title: "Delete", subtitle: "Use only when you are sure", systemImage: "trash")
                content()
            }
        }
    }
}

struct ReviewDetailSectionSpacing: View {
    var body: some View {
        Color.clear.frame(height: 2)
    }
}

struct ReviewDetailActionDescription: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
    }
}

struct ReviewDetailSecondaryText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }
}

struct ReviewDetailSupportCard: View {
    let title: String
    let message: String
    let systemImage: String

    var body: some View {
        PremiumSectionCard(padding: 18, cornerRadius: 22) {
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

struct DetailActionCard<Content: View>: View {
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

struct DetailPanel<Content: View>: View {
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

struct ReviewDetailPanel<Content: View>: View {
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

struct DetailSurface<Content: View>: View {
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

struct ReviewDetailBodyText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.body)
            .foregroundStyle(.secondary)
    }
}

struct ReviewDetailReasonCardView: View {
    let title: String
    let message: String

    var body: some View {
        ReviewReasonCard(title: title, message: message)
    }
}
