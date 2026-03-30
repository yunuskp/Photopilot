import Foundation

@MainActor
extension ReviewListViewModel {
    func delete(item: ReviewItem) async {
        do {
            let summary = try await photoLibraryService.deleteAssets(localIdentifiers: [item.localIdentifier])
            postDeleteExperience = makePostDeleteExperience(for: summary)

            if kind == .similar {
                selectedLocalIdentifiers.remove(item.localIdentifier)
                similarGroups = similarGroups.compactMap {
                    $0.removingItem(withLocalIdentifier: item.localIdentifier)
                }.map(recomputeSimilarRecommendation)
                items = similarGroups.flatMap(\.items)
                syncSimilarPaginationState()
                if isSelectionMode && selectedLocalIdentifiers.isEmpty {
                    isSelectionMode = false
                }
            } else {
                await load()
            }
        } catch {
            loadState.fail(with: "Unable to delete this item right now.")
        }
    }

    func delete(items: [ReviewItem]) async {
        do {
            let identifiers = items.map(\.localIdentifier)
            let summary = try await photoLibraryService.deleteAssets(localIdentifiers: identifiers)

            if kind == .similar {
                let identifierSet = Set(identifiers)
                selectedLocalIdentifiers.subtract(identifierSet)
                similarGroups = similarGroups.compactMap {
                    $0.removingItems(withLocalIdentifiers: identifierSet)
                }.map(recomputeSimilarRecommendation)
                self.items = similarGroups.flatMap(\.items)
                syncSimilarPaginationState()
                if selectedLocalIdentifiers.isEmpty {
                    isSelectionMode = false
                }
            } else {
                await load()
            }

            postDeleteExperience = makePostDeleteExperience(for: summary)
        } catch {
            loadState.fail(with: "Unable to delete these items right now.")
        }
    }
}
