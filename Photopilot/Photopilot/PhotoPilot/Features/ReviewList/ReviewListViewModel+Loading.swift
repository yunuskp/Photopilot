import Foundation

@MainActor
extension ReviewListViewModel {
    func load(forceRefresh: Bool = false) async {
        guard loadState.beginLoading() else { return }
        defer { loadState.finishLoading() }

        deletionSummaryMessage = nil
        similarStatusMessage = nil

        do {
            if kind == .similar {
                similarPageIndex = 0
                let useExtendedResults = shouldPreferExtendedSimilarResults && hasExtendedScanResults
                if useExtendedResults {
                    similarGroups = try await photoLibraryService.loadExtendedSimilarPhotoGroups(forceRefresh: forceRefresh)
                    similarAnalysisScope = try await photoLibraryService.loadExtendedSimilarAnalysisScope()
                    lastSimilarScanMode = .extendedCloudPreview
                } else {
                    similarGroups = try await photoLibraryService.loadSimilarPhotoGroups(forceRefresh: forceRefresh)
                    similarAnalysisScope = try await photoLibraryService.loadSimilarAnalysisScope()
                    lastSimilarScanMode = .fastLocal
                }
                hasExtendedScanResults = try await photoLibraryService.loadLastSimilarScanMode() == .extendedCloudPreview || hasExtendedScanResults
                try await refreshSimilarBatchState()
                storageFocusSimilarGroups = []
                items = similarGroups.flatMap(\.items)
            } else if kind == .storageFocus {
                resetNonSimilarState()
                storageFocusSimilarGroups = try await photoLibraryService.storageFocusedSimilarGroups(forceRefresh: forceRefresh)
                items = try await photoLibraryService.loadReviewItems(for: kind)
            } else {
                resetNonSimilarState()
                items = try await photoLibraryService.loadReviewItems(for: kind)
                similarGroups = []
                storageFocusSimilarGroups = []
            }

            selectedLocalIdentifiers = selectedLocalIdentifiers.intersection(Set(items.map(\.localIdentifier)))
            syncSimilarPaginationState()
            if isSelectionMode && selectedLocalIdentifiers.isEmpty {
                isSelectionMode = false
            }
        } catch {
            loadState.fail(with: "Unable to load this review right now.")
        }
    }

    func refresh() async {
        if kind == .similar {
            await load(forceRefresh: true)
        } else {
            await load()
        }
    }

    fileprivate func resetNonSimilarState() {
        similarAnalysisScope = nil
        hasOlderSimilarPhotoBatch = false
        isUsingMostRecentSimilarPhotoBatch = true
    }
}
