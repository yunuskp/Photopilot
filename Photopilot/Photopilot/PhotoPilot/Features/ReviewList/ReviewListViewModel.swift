import Foundation
import Observation

@MainActor
@Observable
final class ReviewListViewModel {
    let kind: ReviewCategoryKind

    let photoLibraryService: PhotoLibraryServicing
    let similarPageSize = 50

    var items: [ReviewItem] = []
    var similarAnalysisScope: SimilarAnalysisScope?
    var similarGroups: [SimilarPhotoGroup] = []
    var hasOlderSimilarPhotoBatch = false
    var isUsingMostRecentSimilarPhotoBatch = true
    var isRunningSimilarHeaderAction = false
    var isRunningExtendedSimilarScan = false
    var storageFocusSimilarGroups: [SimilarPhotoGroup] = []
    var deletionSummaryMessage: String?
    var postDeleteExperience: PostDeleteExperience?
    var selectedSortOption: ReviewSortOption
    var isSelectionMode = false
    var selectedLocalIdentifiers: Set<String> = []
    var lastSimilarScanMode: SimilarScanMode = .fastLocal
    var hasExtendedScanResults = false
    var similarStatusMessage: String?
    var shouldPreferExtendedSimilarResults = false

    var loadState = AsyncViewState()
    var similarPageIndex = 0

    var storageFocusPrimaryItems: [ReviewItem] {
        items.filter {
            if case .storageFocus(source: .similar) = $0.reviewReason {
                return false
            }
            return true
        }
    }

    var shouldShowStorageFocusSimilarGroups: Bool {
        kind == .storageFocus && !storageFocusSimilarGroups.isEmpty
    }

    var isLoading: Bool {
        loadState.isLoading
    }

    var errorMessage: String? {
        loadState.errorMessage
    }

    var availableSortOptions: [ReviewSortOption] {
        ReviewSortOption.options(for: kind)
    }

    var displayedItems: [ReviewItem] {
        ReviewItem.applySort(selectedSortOption, to: items)
    }

    var emptyMessage: String {
        kind.emptyStateMessage
    }

    var emptyTitle: String {
        kind.emptyTitle
    }

    var similarEmptyTitle: String {
        "No similar moments ready yet"
    }

    private var copyBuilder: ReviewListCopyBuilder {
        ReviewListCopyBuilder(kind: kind)
    }

    private var selectionCopy: ReviewListSelectionCopy {
        copyBuilder.selectionCopy(selectedItemCount: selectedItemCount, isSelectionMode: isSelectionMode)
    }

    var shouldShowHeaderPanel: Bool {
        true
    }

    var shouldShowListDetailText: Bool {
        kind != .largeVideos && kind != .storageFocus
    }

    var supportsSwipeActions: Bool {
        !isSelectionMode
    }

    var navigationTitleText: String {
        selectionCopy.navigationTitleText
    }

    var largeVideoRowTitle: String {
        selectionCopy.largeVideoRowTitle
    }

    var headerCopy: ReviewListHeaderCopy {
        copyBuilder.headerCopy(
            itemsCount: items.count,
            similarGroupsCount: similarGroups.count,
            similarPageIndex: similarPageIndex,
            similarPageSize: similarPageSize,
            similarAnalysisScope: similarAnalysisScope,
            hasOlderSimilarPhotoBatch: hasOlderSimilarPhotoBatch,
            isUsingMostRecentSimilarPhotoBatch: isUsingMostRecentSimilarPhotoBatch,
            isRunningSimilarHeaderAction: isRunningSimilarHeaderAction,
            hasNextSimilarPage: hasNextSimilarPage,
            lastSimilarScanMode: lastSimilarScanMode,
            hasExtendedScanResults: hasExtendedScanResults,
            isRunningExtendedSimilarScan: isRunningExtendedSimilarScan,
            shouldPreferExtendedSimilarResults: shouldPreferExtendedSimilarResults
        )
    }

    var selectionPresentation: ReviewListSelectionCopy {
        selectionCopy
    }

    init(kind: ReviewCategoryKind, photoLibraryService: PhotoLibraryServicing) {
        self.kind = kind
        self.photoLibraryService = photoLibraryService
        self.selectedSortOption = kind.defaultSortOption
    }

    func makeDetailViewModel(for item: ReviewItem) -> ReviewDetailViewModel {
        ReviewDetailViewModel(item: item, photoLibraryService: photoLibraryService)
    }

    func makePostDeleteExperience(for summary: DeletionSummary) -> PostDeleteExperience? {
        photoLibraryService.makePostDeleteExperience(for: summary, context: kind)
    }

    func openPhotosApp() {
        photoLibraryService.openPhotosApp()
    }

    func clearPostDeleteExperience() {
        postDeleteExperience = nil
    }

    func recomputeSimilarRecommendation(for group: SimilarPhotoGroup) -> SimilarPhotoGroup {
        guard group.items.count >= 2 else { return group }

        let metadataPairs: [(String, SimilarReviewMetadataSnapshot)] = group.items.compactMap { item in
            guard let context = item.similarRecommendationContext else { return nil }
            return (
                item.localIdentifier,
                SimilarReviewMetadataSnapshot(
                    creationDate: context.creationDate,
                    pixelWidth: context.pixelWidth,
                    pixelHeight: context.pixelHeight
                )
            )
        }
        let metadataByIdentifier = Dictionary(uniqueKeysWithValues: metadataPairs)

        guard metadataByIdentifier.count == group.items.count else { return group }

        let decision = SimilarGroupRecommendationEngine().recommendGroup(using: metadataByIdentifier)
        let updatedItems = group.items.map { item in
            ReviewItem(
                id: item.id,
                localIdentifier: item.localIdentifier,
                title: item.title,
                subtitle: item.subtitle,
                createdAt: item.createdAt,
                mediaKind: item.mediaKind,
                duration: item.duration,
                durationText: item.durationText,
                fileSizeText: item.fileSizeText,
                impactScore: item.impactScore,
                detailText: item.detailText,
                reviewReason: item.reviewReason,
                emphasisText: item.emphasisText,
                similarRecommendation: decision.recommendationsByIdentifier[item.localIdentifier],
                similarRecommendationContext: item.similarRecommendationContext,
                similarGroupPreferredLocalIdentifier: decision.preferredKeepLocalIdentifier
            )
        }

        let finalItems: [ReviewItem]
        if decision.groupRecommendation == nil {
            finalItems = updatedItems
        } else {
            finalItems = updatedItems.sorted { lhs, rhs in
                let lhsIsPreferred = lhs.localIdentifier == decision.preferredKeepLocalIdentifier
                let rhsIsPreferred = rhs.localIdentifier == decision.preferredKeepLocalIdentifier
                if lhsIsPreferred != rhsIsPreferred {
                    return lhsIsPreferred
                }
                if lhs.isSimilarReviewCandidate != rhs.isSimilarReviewCandidate {
                    return !lhs.isSimilarReviewCandidate
                }
                return lhs.createdAt > rhs.createdAt
            }
        }

        return SimilarPhotoGroup(
            id: finalItems[0].id,
            title: group.title,
            subtitle: group.subtitle,
            items: finalItems,
            recommendation: decision.groupRecommendation
        )
    }
}
