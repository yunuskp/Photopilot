import SwiftUI

struct DashboardCategoryCard: View {
    let category: ReviewCategory

    var body: some View {
        DashboardContentCard {
            HStack(spacing: 10) {
                categoryPreview

                VStack(alignment: .leading, spacing: 2) {
                    Text(category.dashboardCardTitle)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Text(category.dashboardCardSubtitle)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    DashboardCompactInfo(text: category.guidanceDescription)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .trailing, spacing: 6) {
                    DashboardStatBadge(value: category.itemCount.formatted())
                    DashboardActionChevron()
                }
            }
        }
    }

    @ViewBuilder
    private var categoryPreview: some View {
        DashboardCategoryPreviewTile(content: AnyView(previewContent))
            .frame(width: 44, height: 44)
            .clipped()
    }

    @ViewBuilder
    private var previewContent: some View {
        if let localIdentifier = category.previewLocalIdentifier {
            switch category.kind {
            case .screenshots:
                screenshotPreview(localIdentifier: localIdentifier)
            case .largeVideos:
                videoPreview(localIdentifier: localIdentifier)
            case .similar:
                similarPreview(localIdentifier: localIdentifier)
            case .storageFocus:
                storageFocusPreview(localIdentifier: localIdentifier)
            }
        } else {
            fallbackPreview
        }
    }

    private func screenshotPreview(localIdentifier: String) -> some View {
        PhotoThumbnailView(
            localIdentifier: localIdentifier,
            size: CGSize(width: 50, height: 50),
            cornerRadius: 12
        )
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        }
    }

    private func videoPreview(localIdentifier: String) -> some View {
        PhotoThumbnailView(
            localIdentifier: localIdentifier,
            size: CGSize(width: 50, height: 50),
            cornerRadius: 12
        )
        .overlay(alignment: .bottomTrailing) {
            ZStack {
                Circle()
                    .fill(.black.opacity(0.72))
                Image(systemName: "play.fill")
                    .font(.system(size: 7, weight: .bold))
                    .foregroundStyle(.white)
                    .offset(x: 0.5)
            }
            .frame(width: 16, height: 16)
            .padding(5)
        }
    }

    private func similarPreview(localIdentifier: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.accentColor.opacity(0.12))
                .frame(width: 38, height: 38)
                .offset(x: -4, y: -4)

            PhotoThumbnailView(
                localIdentifier: localIdentifier,
                size: CGSize(width: 56, height: 56),
                cornerRadius: 14
            )
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(.white.opacity(0.08), lineWidth: 1)
            }
        }
    }

    private func storageFocusPreview(localIdentifier: String) -> some View {
        ZStack(alignment: .bottomTrailing) {
            PhotoThumbnailView(
                localIdentifier: localIdentifier,
                size: CGSize(width: 56, height: 56),
                cornerRadius: 14
            )
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(.white.opacity(0.08), lineWidth: 1)
            }

            Image(systemName: "externaldrive.fill.badge.minus")
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(.white)
                .padding(5)
                .background(.black.opacity(0.72), in: Circle())
                .padding(5)
        }
    }

    private var fallbackPreview: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.accentColor.opacity(0.08))
                .frame(width: 44, height: 44)

            Image(systemName: category.systemImageName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.accentColor)
        }
    }
}
