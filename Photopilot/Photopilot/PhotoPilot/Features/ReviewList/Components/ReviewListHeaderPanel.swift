import SwiftUI

struct ReviewListHeaderPanel: View {
    let helperTitle: String
    let helperSupportText: String
    let selectionButtonTitle: String
    let availableSortOptions: [ReviewSortOption]
    @Binding var selectedSortOption: ReviewSortOption
    let shouldShowSelectionBar: Bool
    let selectedItemSummaryText: String
    let deleteSelectedCompactButtonTitle: String
    let deleteSelectedCountBadgeText: String
    let hasSelectedItems: Bool
    let categorySecondLineText: String?
    let categoryThirdLineText: String?
    let categoryFourthLineText: String?
    let categoryHintText: String?
    let shouldShowHeaderAction: Bool
    let headerActionTitle: String
    let isHeaderActionDisabled: Bool
    let shouldShowHeaderActionProgress: Bool
    let onToggleSelectionMode: () -> Void
    let onDeleteSelected: () -> Void
    let onHeaderAction: () -> Void

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(helperTitle)
                            .font(.headline)
                        Text(helperSupportText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button(selectionButtonTitle, action: onToggleSelectionMode)
                        .font(.subheadline.weight(.semibold))
                }

                Picker("Sort", selection: $selectedSortOption) {
                    ForEach(availableSortOptions) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                if let categorySecondLineText {
                    Text(categorySecondLineText)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                }

                if let categoryThirdLineText {
                    Text(categoryThirdLineText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                }

                if let categoryFourthLineText {
                    Text(categoryFourthLineText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                }

                if let categoryHintText {
                    HStack(spacing: 10) {
                        Text(categoryHintText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                            .minimumScaleFactor(0.85)

                        Spacer(minLength: 8)

                        if shouldShowHeaderAction {
                            Button(action: onHeaderAction) {
                                HStack(spacing: 6) {
                                    if shouldShowHeaderActionProgress {
                                        ProgressView()
                                            .controlSize(.small)
                                    }
                                    Text(headerActionTitle)
                                }
                                .font(.caption.weight(.semibold))
                            }
                            .disabled(isHeaderActionDisabled)
                        }
                    }
                } else if shouldShowHeaderAction {
                    HStack {
                        Spacer()
                        Button(action: onHeaderAction) {
                            HStack(spacing: 6) {
                                if shouldShowHeaderActionProgress {
                                    ProgressView()
                                        .controlSize(.small)
                                }
                                Text(headerActionTitle)
                            }
                            .font(.caption.weight(.semibold))
                        }
                        .disabled(isHeaderActionDisabled)
                    }
                }

                if shouldShowSelectionBar {
                    HStack(spacing: 12) {
                        Text(selectedItemSummaryText)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)

                        Spacer(minLength: 8)

                        Button(role: .destructive, action: onDeleteSelected) {
                            HStack(spacing: 8) {
                                Image(systemName: "trash")
                                    .font(.subheadline.weight(.semibold))
                                Text(deleteSelectedCompactButtonTitle)
                                    .font(.subheadline.weight(.semibold))
                                    .lineLimit(1)
                                Text(deleteSelectedCountBadgeText)
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.white.opacity(0.18))
                                    .clipShape(Capsule())
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                        .fixedSize(horizontal: true, vertical: false)
                        .disabled(!hasSelectedItems)
                    }
                }
            }
        }
    }
}
