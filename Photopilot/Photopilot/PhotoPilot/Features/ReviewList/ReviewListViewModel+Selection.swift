import Foundation

@MainActor
extension ReviewListViewModel {
    var selectedItems: [ReviewItem] {
        if kind == .similar {
            return displayedSimilarGroups
                .flatMap(\.items)
                .filter { selectedLocalIdentifiers.contains($0.localIdentifier) }
        }

        return displayedItems.filter { selectedLocalIdentifiers.contains($0.localIdentifier) }
    }

    var selectedItemCount: Int {
        selectedLocalIdentifiers.count
    }

    var hasSelectedItems: Bool {
        !selectedLocalIdentifiers.isEmpty
    }

    var selectionButtonTitle: String {
        selectionPresentation.selectionButtonTitle
    }

    var deleteSelectedButtonTitle: String {
        selectionPresentation.deleteSelectedButtonTitle
    }

    var deleteSelectedCompactButtonTitle: String {
        selectionPresentation.deleteSelectedCompactButtonTitle
    }

    var deleteSelectedCountBadgeText: String {
        selectionPresentation.deleteSelectedCountBadgeText
    }

    var selectionConfirmationMessage: String {
        selectionPresentation.selectionConfirmationMessage
    }

    var selectedItemSummaryText: String {
        selectionPresentation.selectedItemSummaryText
    }

    var shouldShowSelectionBar: Bool {
        isSelectionMode
    }

    func toggleSelectionMode() {
        isSelectionMode.toggle()
        if !isSelectionMode {
            clearSelection()
        }
    }

    func clearSelection() {
        selectedLocalIdentifiers.removeAll()
    }

    func toggleSelection(for item: ReviewItem) {
        guard isSelectionMode else { return }

        if selectedLocalIdentifiers.contains(item.localIdentifier) {
            selectedLocalIdentifiers.remove(item.localIdentifier)
        } else {
            selectedLocalIdentifiers.insert(item.localIdentifier)
        }
    }

    func isItemSelected(_ item: ReviewItem) -> Bool {
        selectedLocalIdentifiers.contains(item.localIdentifier)
    }

    func deleteSelectedItems() async {
        let selectedItems = selectedItems
        guard !selectedItems.isEmpty else { return }
        await delete(items: selectedItems)
    }
}
