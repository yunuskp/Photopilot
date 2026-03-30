import Foundation

struct ReviewListHeaderCopy {
    let helperTitle: String
    let helperSupportText: String
    let categorySecondLineText: String?
    let categoryThirdLineText: String?
    let categoryFourthLineText: String?
    let categoryHintText: String?
}

struct ReviewListSelectionCopy {
    let navigationTitleText: String
    let largeVideoRowTitle: String
    let selectionButtonTitle: String
    let deleteSelectedButtonTitle: String
    let deleteSelectedCompactButtonTitle: String
    let deleteSelectedCountBadgeText: String
    let selectionConfirmationMessage: String
    let selectedItemSummaryText: String
}

struct ReviewListCopyBuilder {
    let kind: ReviewCategoryKind

    func headerCopy(
        itemsCount: Int,
        similarGroupsCount: Int,
        similarPageIndex: Int,
        similarPageSize: Int,
        similarAnalysisScope: SimilarAnalysisScope?,
        hasOlderSimilarPhotoBatch: Bool,
        isUsingMostRecentSimilarPhotoBatch: Bool,
        isRunningSimilarHeaderAction: Bool,
        hasNextSimilarPage: Bool,
        lastSimilarScanMode: SimilarScanMode,
        hasExtendedScanResults: Bool,
        isRunningExtendedSimilarScan: Bool,
        shouldPreferExtendedSimilarResults: Bool
    ) -> ReviewListHeaderCopy {
        ReviewListHeaderCopy(
            helperTitle: helperTitle,
            helperSupportText: helperSupportText(
                itemsCount: itemsCount,
                similarGroupsCount: similarGroupsCount,
                similarAnalysisScope: similarAnalysisScope,
                lastSimilarScanMode: lastSimilarScanMode
            ),
            categorySecondLineText: categorySecondLineText(
                itemsCount: itemsCount,
                similarGroupsCount: similarGroupsCount,
                similarPageIndex: similarPageIndex,
                similarPageSize: similarPageSize,
                similarAnalysisScope: similarAnalysisScope,
                lastSimilarScanMode: lastSimilarScanMode
            ),
            categoryThirdLineText: categoryThirdLineText(
                itemsCount: itemsCount,
                similarAnalysisScope: similarAnalysisScope,
                lastSimilarScanMode: lastSimilarScanMode,
                hasExtendedScanResults: hasExtendedScanResults,
                shouldPreferExtendedSimilarResults: shouldPreferExtendedSimilarResults
            ),
            categoryFourthLineText: categoryFourthLineText(
                similarAnalysisScope: similarAnalysisScope,
                isUsingMostRecentSimilarPhotoBatch: isUsingMostRecentSimilarPhotoBatch,
                lastSimilarScanMode: lastSimilarScanMode
            ),
            categoryHintText: categoryHintText(
                hasOlderSimilarPhotoBatch: hasOlderSimilarPhotoBatch,
                isUsingMostRecentSimilarPhotoBatch: isUsingMostRecentSimilarPhotoBatch,
                isRunningSimilarHeaderAction: isRunningSimilarHeaderAction,
                hasNextSimilarPage: hasNextSimilarPage,
                isRunningExtendedSimilarScan: isRunningExtendedSimilarScan,
                hasExtendedScanResults: hasExtendedScanResults,
                shouldPreferExtendedSimilarResults: shouldPreferExtendedSimilarResults,
                lastSimilarScanMode: lastSimilarScanMode
            )
        )
    }

    func selectionCopy(selectedItemCount: Int, isSelectionMode: Bool) -> ReviewListSelectionCopy {
        ReviewListSelectionCopy(
            navigationTitleText: kind == .largeVideos ? "Videos" : kind.title,
            largeVideoRowTitle: "Video",
            selectionButtonTitle: isSelectionMode ? "Cancel" : "Select",
            deleteSelectedButtonTitle: selectedItemCount == 1 ? "Delete 1 item" : "Delete \(selectedItemCount) items",
            deleteSelectedCompactButtonTitle: "Delete",
            deleteSelectedCountBadgeText: selectedItemCount.formatted(),
            selectionConfirmationMessage: kind == .similar
                ? "This will move the selected similar items to Recently Deleted in Photos."
                : "This will move the selected items to Recently Deleted in Photos.",
            selectedItemSummaryText: selectedItemCount == 1 ? "1 item selected" : "\(selectedItemCount) items selected"
        )
    }

    private var helperTitle: String {
        switch kind {
        case .similar:
            return "Similar moments"
        case .screenshots:
            return "Screenshots"
        case .largeVideos:
            return "Videos"
        case .storageFocus:
            return "Free up space"
        }
    }

    private func helperSupportText(itemsCount: Int, similarGroupsCount: Int, similarAnalysisScope: SimilarAnalysisScope?, lastSimilarScanMode: SimilarScanMode) -> String {
        switch kind {
        case .similar:
            return similarAnalysisSummaryText(
                similarGroupsCount: similarGroupsCount,
                similarAnalysisScope: similarAnalysisScope,
                lastSimilarScanMode: lastSimilarScanMode
            ) ?? "Nothing grouped yet"
        case .screenshots:
            return itemsCount == 0 ? "No screenshots found" : "\(itemsCount.formatted()) screenshots found"
        case .largeVideos:
            return itemsCount == 0 ? "No videos surfaced" : "\(itemsCount.formatted()) video candidates surfaced"
        case .storageFocus:
            return itemsCount == 0 ? "No cleanup picks ready" : "\(itemsCount.formatted()) high-impact picks surfaced"
        }
    }

    private func categorySecondLineText(itemsCount: Int, similarGroupsCount: Int, similarPageIndex: Int, similarPageSize: Int, similarAnalysisScope: SimilarAnalysisScope?, lastSimilarScanMode: SimilarScanMode) -> String? {
        switch kind {
        case .similar:
            return similarGroupsRangeText(
                similarGroupsCount: similarGroupsCount,
                similarPageIndex: similarPageIndex,
                similarPageSize: similarPageSize,
                similarAnalysisScope: similarAnalysisScope,
                lastSimilarScanMode: lastSimilarScanMode
            )
        case .screenshots:
            return itemsCount == 0 ? nil : "You’re seeing all screenshot items detected in your library"
        case .largeVideos:
            return itemsCount == 0 ? nil : "You’re seeing surfaced candidates, not every video in your library"
        case .storageFocus:
            return itemsCount == 0 ? nil : "You’re seeing a curated shortlist, not every possible cleanup item"
        }
    }

    private func categoryThirdLineText(itemsCount: Int, similarAnalysisScope: SimilarAnalysisScope?, lastSimilarScanMode: SimilarScanMode, hasExtendedScanResults: Bool, shouldPreferExtendedSimilarResults: Bool) -> String? {
        switch kind {
        case .similar:
            return similarLibraryContextText(
                similarAnalysisScope: similarAnalysisScope,
                lastSimilarScanMode: lastSimilarScanMode,
                hasExtendedScanResults: hasExtendedScanResults,
                shouldPreferExtendedSimilarResults: shouldPreferExtendedSimilarResults
            )
        case .screenshots:
            return itemsCount == 0 ? nil : "If your phone has \(itemsCount.formatted()) screenshots, all \(itemsCount.formatted()) appear here"
        case .largeVideos:
            return itemsCount == 0 ? nil : "Chosen from your library using duration and resolution signals"
        case .storageFocus:
            return itemsCount == 0 ? nil : "Picked from PhotoPilot’s highest-impact storage signals"
        }
    }

    private func categoryFourthLineText(similarAnalysisScope: SimilarAnalysisScope?, isUsingMostRecentSimilarPhotoBatch: Bool, lastSimilarScanMode: SimilarScanMode) -> String? {
        guard kind == .similar else { return nil }

        if lastSimilarScanMode == .extendedCloudPreview {
            return "Latest result used the deeper Similar scan, which may check cloud-backed previews for missing local items."
        }

        guard hasSimilarAnalysisTruncation(similarAnalysisScope: similarAnalysisScope) else { return nil }

        if isUsingMostRecentSimilarPhotoBatch {
            return "PhotoPilot does not scan your full history at once so Similar stays fast."
        }

        return "You’re viewing an older slice of your library. Switch back anytime to the most recent photos."
    }

    private func categoryHintText(
        hasOlderSimilarPhotoBatch: Bool,
        isUsingMostRecentSimilarPhotoBatch: Bool,
        isRunningSimilarHeaderAction: Bool,
        hasNextSimilarPage: Bool,
        isRunningExtendedSimilarScan: Bool,
        hasExtendedScanResults: Bool,
        shouldPreferExtendedSimilarResults: Bool,
        lastSimilarScanMode: SimilarScanMode
    ) -> String? {
        guard kind == .similar else { return nil }

        if isRunningExtendedSimilarScan {
            return "Running the deeper Similar scan now. This can take longer on iCloud-heavy libraries."
        }

        if isRunningSimilarHeaderAction {
            return "Scanning older photos now. This can take a moment on large libraries."
        }

        if hasNextSimilarPage {
            return "Skipped groups stay available in this session. Use Next 50 to review more."
        }

        if hasOlderSimilarPhotoBatch {
            return "Want more? Scan an older set of eligible photos."
        }

        if hasExtendedScanResults && !shouldPreferExtendedSimilarResults {
            return "Need a deeper pass? Run Deeper scan to allow cloud-backed previews for Similar only."
        }

        if lastSimilarScanMode == .fastLocal {
            return "Fast scan uses local previews only."
        }

        if !isUsingMostRecentSimilarPhotoBatch {
            return "You’re not on the newest photo range right now."
        }

        return nil
    }

    private func similarGroupsRangeText(similarGroupsCount: Int, similarPageIndex: Int, similarPageSize: Int, similarAnalysisScope: SimilarAnalysisScope?, lastSimilarScanMode: SimilarScanMode) -> String? {
        guard kind == .similar, let similarAnalysisScope else { return nil }

        let modePrefix = lastSimilarScanMode == .extendedCloudPreview ? "Deeper scan" : "Fast scan"
        if similarGroupsCount == 0 {
            return "\(modePrefix) checked photos \(similarAnalysisScope.analyzedPhotoStartIndex + 1)–\(similarAnalysisScope.analyzedPhotoEndIndex) of \(similarAnalysisScope.totalEligiblePhotoCount.formatted()) eligible"
        }

        let start = min(similarPageIndex * similarPageSize, similarGroupsCount)
        let end = min(start + similarPageSize, similarGroupsCount)
        guard start < end else { return nil }
        return "Showing groups \(start + 1)–\(end) from photos \(similarAnalysisScope.analyzedPhotoStartIndex + 1)–\(similarAnalysisScope.analyzedPhotoEndIndex)"
    }

    private func similarAnalysisSummaryText(similarGroupsCount: Int, similarAnalysisScope: SimilarAnalysisScope?, lastSimilarScanMode: SimilarScanMode) -> String? {
        guard kind == .similar, similarAnalysisScope != nil else { return nil }

        let prefix = lastSimilarScanMode == .extendedCloudPreview ? "Deeper scan" : "Fast scan"
        if similarGroupsCount == 0 {
            return "\(prefix) found no similar groups in this photo range"
        }

        return "\(prefix) found \(similarGroupsCount.formatted()) similar group\(similarGroupsCount == 1 ? "" : "s") in the current photo range"
    }

    private func similarLibraryContextText(similarAnalysisScope: SimilarAnalysisScope?, lastSimilarScanMode: SimilarScanMode, hasExtendedScanResults: Bool, shouldPreferExtendedSimilarResults: Bool) -> String? {
        guard kind == .similar, let similarAnalysisScope else { return nil }

        let modeSentence = lastSimilarScanMode == .extendedCloudPreview
            ? "Latest result came from the deeper scan."
            : "Latest result came from the fast local scan."
        let preferenceSentence = hasExtendedScanResults && shouldPreferExtendedSimilarResults
            ? " You’re currently viewing deeper-scan results."
            : ""
        return "\(modeSentence) Showing the most recent \(similarAnalysisScope.analyzedPhotoCount.formatted()) of \(similarAnalysisScope.totalEligiblePhotoCount.formatted()) eligible photos.\(preferenceSentence)"
    }

    private func hasSimilarAnalysisTruncation(similarAnalysisScope: SimilarAnalysisScope?) -> Bool {
        guard let similarAnalysisScope else { return false }
        return similarAnalysisScope.totalEligiblePhotoCount > similarAnalysisScope.analyzedPhotoCount || similarAnalysisScope.analyzedPhotoStartIndex > 0
    }
}
