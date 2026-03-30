import SwiftUI

struct SimilarPhotoGroupCard: View {
    let group: SimilarPhotoGroup
    let isSelectionMode: Bool
    let isItemSelected: (ReviewItem) -> Bool
    let onToggleSelection: (ReviewItem) -> Void
    let onDeleteItem: (ReviewItem) -> Void
    let onDeleteGroup: () -> Void
    let destination: (ReviewItem) -> AnyView

    var body: some View {
        AppCard(cornerRadius: 24) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    Text(group.title)
                        .font(.headline)
                    AccentBadge(text: group.itemCountText)
                    if let recommendationBadgeText = group.recommendationBadgeText {
                        AccentBadge(text: recommendationBadgeText)
                    }
                    Spacer()
                    if !isSelectionMode {
                        Button(role: .destructive, action: onDeleteGroup) {
                            Image(systemName: "trash")
                                .foregroundStyle(.red)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text(group.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if group.hasRecommendation {
                    Text(group.guidanceText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(group.orderedItems) { item in
                            VStack(alignment: .leading, spacing: 8) {
                                thumbnail(for: item)

                                if let badgeText = item.similarRecommendationBadgeText {
                                    AccentBadge(text: badgeText, compact: true)
                                }

                                Text(item.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)

                                if let accessoryText = item.similarRecommendationAccessoryText {
                                    Text(accessoryText)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            }
                            .frame(width: 150, alignment: .leading)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func thumbnail(for item: ReviewItem) -> some View {
        ZStack(alignment: .topTrailing) {
            if isSelectionMode {
                Button {
                    onToggleSelection(item)
                } label: {
                    PhotoThumbnailView(
                        localIdentifier: item.localIdentifier,
                        size: CGSize(width: 150, height: 170),
                        cornerRadius: 18
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(.black.opacity(isItemSelected(item) ? 0.22 : 0.08))
                    }
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: isItemSelected(item) ? "checkmark.circle.fill" : "circle")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(isItemSelected(item) ? Color.accentColor : .white)
                            .padding(10)
                    }
                }
                .buttonStyle(.plain)
            } else {
                NavigationLink {
                    destination(item)
                } label: {
                    PhotoThumbnailView(
                        localIdentifier: item.localIdentifier,
                        size: CGSize(width: 150, height: 170),
                        cornerRadius: 18
                    )
                }
                .buttonStyle(.plain)

                Button(role: .destructive) {
                    onDeleteItem(item)
                } label: {
                    Image(systemName: "trash.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(9)
                        .background(.black.opacity(0.6))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .padding(10)
            }
        }
    }
}
