import SwiftUI

struct ReviewListRow: View {
    let kind: ReviewCategoryKind
    let item: ReviewItem
    let isSelectionMode: Bool
    let isSelected: Bool
    let shouldShowListDetailText: Bool
    let title: String
    let emphasisText: String?
    let onSelect: () -> Void
    let destination: AnyView

    var body: some View {
        Group {
            if isSelectionMode {
                Button(action: onSelect) {
                    rowContent(showsSelectionIndicator: true)
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                NavigationLink {
                    destination
                } label: {
                    rowContent(showsSelectionIndicator: false)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private func largeVideoMetadata() -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if let durationText = item.durationText {
                Text(durationText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }

            if let fileSizeText = item.fileSizeText {
                Text(fileSizeText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
        }
    }

    private func rowContent(showsSelectionIndicator: Bool) -> some View {
        HStack(alignment: kind == .largeVideos ? .center : .top, spacing: 12) {
            ZStack(alignment: .topTrailing) {
                PhotoThumbnailView(
                    localIdentifier: item.localIdentifier,
                    size: kind == .largeVideos ? CGSize(width: 76, height: 76) : CGSize(width: 72, height: 72),
                    cornerRadius: 16
                )

                if showsSelectionIndicator {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(isSelected ? Color.accentColor : .white)
                        .padding(6)
                }
            }
            .overlay {
                if showsSelectionIndicator {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.black.opacity(isSelected ? 0.16 : 0.06))
                }
            }

            VStack(alignment: .leading, spacing: kind == .largeVideos ? 4 : 6) {
                HStack(alignment: .top, spacing: 8) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(kind == .largeVideos ? 1 : 2)
                        .minimumScaleFactor(kind == .largeVideos ? 0.95 : 0.82)
                        .fixedSize(horizontal: false, vertical: true)

                    if let emphasisText {
                        AccentBadge(text: emphasisText, compact: true)
                    }
                }

                Text(item.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.92)

                if kind == .largeVideos {
                    largeVideoMetadata()
                } else if shouldShowListDetailText {
                    Text(item.detailText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if kind != .largeVideos, let durationText = item.durationText {
                Text(durationText)
                    .font(.caption.weight(.semibold))
                    .multilineTextAlignment(.trailing)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color(uiColor: .secondarySystemBackground))
                    .clipShape(Capsule())
            }
        }
    }
}
