protocol ReviewLoadingServicing {
    func loadReviewItems(for kind: ReviewCategoryKind) async throws -> [ReviewItem]
    func storageFocusedItems(forceRefresh: Bool) async throws -> [ReviewItem]
    func storageFocusedSimilarGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup]
    func storageFocusedPreviewLocalIdentifier(forceRefresh: Bool) async throws -> String?
}

struct ReviewLoadingService: ReviewLoadingServicing {
    private let assetFetcher: PhotoLibraryAssetFetcher
    private let reviewItemFactory: ReviewItemFactory
    private let summaryBuilder: MediaSummaryBuilder
    private let storageFocusBuilder: StorageFocusBuilder
    private let similarReviewService: SimilarReviewService

    init(
        assetFetcher: PhotoLibraryAssetFetcher,
        reviewItemFactory: ReviewItemFactory,
        summaryBuilder: MediaSummaryBuilder,
        storageFocusBuilder: StorageFocusBuilder,
        similarReviewService: SimilarReviewService
    ) {
        self.assetFetcher = assetFetcher
        self.reviewItemFactory = reviewItemFactory
        self.summaryBuilder = summaryBuilder
        self.storageFocusBuilder = storageFocusBuilder
        self.similarReviewService = similarReviewService
    }

    func loadReviewItems(for kind: ReviewCategoryKind) async throws -> [ReviewItem] {
        switch kind {
        case .similar:
            return try await similarReviewService.loadSimilarPhotoGroups(forceRefresh: false).flatMap(\.items)
        case .screenshots:
            return assetFetcher.fetchScreenshotAssetsArray().map {
                reviewItemFactory.makeReviewItem(from: $0, kind: .screenshots, source: .standard)
            }
        case .largeVideos:
            return summaryBuilder.fetchLargeVideoCandidates().map { candidate in
                reviewItemFactory.makeReviewItem(from: candidate.asset, kind: .largeVideos, source: .largeVideo(score: candidate.score))
            }
        case .storageFocus:
            return try await storageFocusedItems(forceRefresh: false)
        }
    }

    func storageFocusedItems(forceRefresh: Bool) async throws -> [ReviewItem] {
        try await storageFocusBuilder.buildPrimaryItems(forceRefresh: forceRefresh)
    }

    func storageFocusedSimilarGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup] {
        try await storageFocusBuilder.buildSimilarGroups(forceRefresh: forceRefresh)
    }

    func storageFocusedPreviewLocalIdentifier(forceRefresh: Bool) async throws -> String? {
        try await storageFocusBuilder.buildItems(forceRefresh: forceRefresh).first?.localIdentifier
    }
}
