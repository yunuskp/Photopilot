import Foundation

@MainActor
extension ReviewListViewModel {
    func handleHeaderAction() async {
        guard kind == .similar else { return }
        guard !isRunningSimilarHeaderAction else { return }
        guard !isRunningExtendedSimilarScan else { return }

        if hasNextSimilarPage {
            similarPageIndex += 1
            clearSelection()
            isSelectionMode = false
            return
        }

        if hasOlderSimilarPhotoBatch || !isUsingMostRecentSimilarPhotoBatch {
            isRunningSimilarHeaderAction = true
            defer { finishSimilarHeaderAction() }

            do {
                if hasOlderSimilarPhotoBatch {
                    similarGroups = try await photoLibraryService.loadOlderSimilarPhotoGroups()
                    lastSimilarScanMode = .fastLocal
                    shouldPreferExtendedSimilarResults = false
                } else if !isUsingMostRecentSimilarPhotoBatch {
                    similarGroups = try await photoLibraryService.resetAndLoadMostRecentSimilarPhotoGroups()
                    lastSimilarScanMode = .fastLocal
                    shouldPreferExtendedSimilarResults = false
                }

                resetSimilarResultsState()
                try await refreshSimilarBatchState()
                syncSimilarPaginationState()
            } catch {
                loadState.fail(with: isSimilarBatchScanAction ? "Unable to scan more similar photos right now." : "Unable to load more similar photos right now.")
            }
            return
        }

        await runExtendedSimilarScan()
    }

    func runExtendedSimilarScan() async {
        guard kind == .similar else { return }
        guard !isRunningExtendedSimilarScan else { return }
        guard !isRunningSimilarHeaderAction else { return }

        isRunningExtendedSimilarScan = true
        similarStatusMessage = nil
        defer { isRunningExtendedSimilarScan = false }

        do {
            similarGroups = try await photoLibraryService.loadExtendedSimilarPhotoGroups(forceRefresh: true)
            similarAnalysisScope = try await photoLibraryService.loadExtendedSimilarAnalysisScope()
            lastSimilarScanMode = .extendedCloudPreview
            hasExtendedScanResults = true
            shouldPreferExtendedSimilarResults = true
            resetSimilarResultsState()
            try await refreshSimilarBatchState()
            syncSimilarPaginationState()
            similarStatusMessage = "Deeper Similar scan finished. Results may include cloud-backed previews."
        } catch {
            loadState.fail(with: "Unable to run the deeper Similar scan right now.")
        }
    }

    func clearSimilarTransientState() {
        isRunningSimilarHeaderAction = false
        isRunningExtendedSimilarScan = false
    }

    func invalidateSimilarCache() {
        guard kind == .similar else { return }
        photoLibraryService.invalidateSimilarPhotoGroupsCache()
        hasExtendedScanResults = false
        shouldPreferExtendedSimilarResults = false
        lastSimilarScanMode = .fastLocal
    }

    func syncSimilarStateFromCache() {
        guard kind == .similar else { return }
        selectedLocalIdentifiers = selectedLocalIdentifiers.intersection(Set(items.map(\.localIdentifier)))
        syncSimilarPaginationState()
        if isSelectionMode && selectedLocalIdentifiers.isEmpty {
            isSelectionMode = false
        }
    }

    var isSimilarBatchScanAction: Bool {
        !hasNextSimilarPage && (hasOlderSimilarPhotoBatch || !isUsingMostRecentSimilarPhotoBatch)
    }

    func finishSimilarHeaderAction() {
        isRunningSimilarHeaderAction = false
    }

    func refreshSimilarBatchState() async throws {
        if shouldPreferExtendedSimilarResults && hasExtendedScanResults {
            similarAnalysisScope = try await photoLibraryService.loadExtendedSimilarAnalysisScope()
            lastSimilarScanMode = .extendedCloudPreview
        } else {
            similarAnalysisScope = try await photoLibraryService.loadSimilarAnalysisScope()
            if !hasExtendedScanResults {
                lastSimilarScanMode = .fastLocal
            }
        }
        hasOlderSimilarPhotoBatch = try await photoLibraryService.hasOlderSimilarPhotoBatch()
        isUsingMostRecentSimilarPhotoBatch = try await photoLibraryService.isUsingMostRecentSimilarPhotoBatch()
    }

    func resetSimilarResultsState() {
        similarPageIndex = 0
        storageFocusSimilarGroups = []
        items = similarGroups.flatMap(\.items)
        clearSelection()
        isSelectionMode = false
    }

    func syncSimilarPaginationState() {
        guard kind == .similar else { return }
        let maxPageIndex = max((max(similarGroups.count - 1, 0) / similarPageSize), 0)
        similarPageIndex = min(similarPageIndex, maxPageIndex)
    }
}
