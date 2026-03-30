import Foundation

@MainActor
extension ReviewListViewModel {
    var displayedSimilarGroups: [SimilarPhotoGroup] {
        let sortedGroups = similarGroups
            .sorted(using: selectedSortOption)
            .map { $0.sorted(using: selectedSortOption) }

        let startIndex = min(similarPageIndex * similarPageSize, sortedGroups.count)
        let endIndex = min(startIndex + similarPageSize, sortedGroups.count)
        guard startIndex < endIndex else { return [] }
        return Array(sortedGroups[startIndex..<endIndex])
    }

    var shouldShowHeaderAction: Bool {
        kind == .similar && (hasNextSimilarPage || hasOlderSimilarPhotoBatch || !isUsingMostRecentSimilarPhotoBatch || isRunningSimilarHeaderAction || isRunningExtendedSimilarScan || !hasExtendedScanResults)
    }

    var headerActionTitle: String {
        if isRunningExtendedSimilarScan {
            return "Scanning…"
        }

        if isRunningSimilarHeaderAction {
            return hasOlderSimilarPhotoBatch ? "Scanning…" : "Loading…"
        }

        if hasNextSimilarPage {
            return "Next 50"
        }

        if hasOlderSimilarPhotoBatch {
            return "Scan older photos"
        }

        if !isUsingMostRecentSimilarPhotoBatch {
            return "Show recent photos"
        }

        return hasExtendedScanResults && shouldPreferExtendedSimilarResults ? "Rerun deeper scan" : "Run deeper scan"
    }

    var isHeaderActionDisabled: Bool {
        isRunningSimilarHeaderAction || isRunningExtendedSimilarScan
    }

    var shouldShowHeaderActionProgress: Bool {
        isRunningSimilarHeaderAction || isRunningExtendedSimilarScan
    }

    var helperTitle: String {
        headerCopy.helperTitle
    }

    var helperSupportText: String {
        headerCopy.helperSupportText
    }

    var categorySecondLineText: String? {
        headerCopy.categorySecondLineText
    }

    var categoryThirdLineText: String? {
        headerCopy.categoryThirdLineText
    }

    var categoryFourthLineText: String? {
        headerCopy.categoryFourthLineText
    }

    var categoryHintText: String? {
        headerCopy.categoryHintText
    }

    var hasNextSimilarPage: Bool {
        ((similarPageIndex + 1) * similarPageSize) < similarGroups.count
    }
}
