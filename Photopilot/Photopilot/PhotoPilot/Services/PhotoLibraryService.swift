import Foundation

struct PhotoLibraryServiceDependencies {
    let accessService: LibraryAccessServicing
    let summaryService: LibrarySummaryServicing
    let reviewLoadingService: ReviewLoadingServicing
    let similarReviewService: SimilarReviewServicing
    let deletionService: LibraryDeletionServicing
}

final class PhotoLibraryService: PhotoLibraryServicing {
    private let accessService: LibraryAccessServicing
    private let summaryService: LibrarySummaryServicing
    private let reviewLoadingService: ReviewLoadingServicing
    private let similarReviewService: SimilarReviewServicing
    private let deletionService: LibraryDeletionServicing

    convenience init() {
        self.init(dependencies: Self.makeDependencies())
    }

    convenience init(dependencies: PhotoLibraryServiceDependencies) {
        self.init(
            accessService: dependencies.accessService,
            summaryService: dependencies.summaryService,
            reviewLoadingService: dependencies.reviewLoadingService,
            similarReviewService: dependencies.similarReviewService,
            deletionService: dependencies.deletionService
        )
    }

    init(
        accessService: LibraryAccessServicing,
        summaryService: LibrarySummaryServicing,
        reviewLoadingService: ReviewLoadingServicing,
        similarReviewService: SimilarReviewServicing,
        deletionService: LibraryDeletionServicing
    ) {
        self.accessService = accessService
        self.summaryService = summaryService
        self.reviewLoadingService = reviewLoadingService
        self.similarReviewService = similarReviewService
        self.deletionService = deletionService
    }

    var authorizationStatus: PhotoLibraryAuthorizationStatus {
        accessService.authorizationStatus
    }

    func requestAuthorization() async -> PhotoLibraryAuthorizationStatus {
        await accessService.requestAuthorization()
    }

    func loadSummary(forceRefresh: Bool = false) async throws -> MediaSummary {
        try await summaryService.loadSummary(forceRefresh: forceRefresh)
    }

    func loadSummaryStages(
        forceRefresh: Bool = false,
        onFastSummary: @MainActor @escaping (MediaSummary) -> Void
    ) async throws -> MediaSummary {
        try await summaryService.loadSummaryStages(forceRefresh: forceRefresh, onFastSummary: onFastSummary)
    }

    func loadReviewItems(for kind: ReviewCategoryKind) async throws -> [ReviewItem] {
        try await reviewLoadingService.loadReviewItems(for: kind)
    }

    func loadSimilarPhotoGroups(forceRefresh: Bool = false) async throws -> [SimilarPhotoGroup] {
        try await similarReviewService.loadSimilarPhotoGroups(forceRefresh: forceRefresh)
    }

    func loadExtendedSimilarPhotoGroups(forceRefresh: Bool = true) async throws -> [SimilarPhotoGroup] {
        try await similarReviewService.loadExtendedSimilarPhotoGroups(forceRefresh: forceRefresh)
    }

    func invalidateSimilarPhotoGroupsCache() {
        similarReviewService.invalidateSimilarPhotoGroupsCache()
    }

    func deleteAssets(localIdentifiers: [String]) async throws -> DeletionSummary {
        try await deletionService.deleteAssets(localIdentifiers: localIdentifiers)
    }

    func openPhotosApp() {
        deletionService.openPhotosApp()
    }

    func makePostDeleteExperience(for summary: DeletionSummary, context: ReviewCategoryKind?) -> PostDeleteExperience? {
        deletionService.makePostDeleteExperience(for: summary, context: context)
    }

    func storageFocusedItems(forceRefresh: Bool) async throws -> [ReviewItem] {
        try await reviewLoadingService.storageFocusedItems(forceRefresh: forceRefresh)
    }

    func storageFocusedSimilarGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup] {
        try await reviewLoadingService.storageFocusedSimilarGroups(forceRefresh: forceRefresh)
    }

    func storageFocusedPreviewLocalIdentifier(forceRefresh: Bool = false) async throws -> String? {
        try await reviewLoadingService.storageFocusedPreviewLocalIdentifier(forceRefresh: forceRefresh)
    }

    func loadSimilarAnalysisScope() async throws -> SimilarAnalysisScope {
        try await similarReviewService.loadSimilarAnalysisScope()
    }

    func loadExtendedSimilarAnalysisScope() async throws -> SimilarAnalysisScope {
        try await similarReviewService.loadExtendedSimilarAnalysisScope()
    }

    func loadSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics {
        try await similarReviewService.loadSimilarAnalysisDiagnostics()
    }

    func loadExtendedSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics {
        try await similarReviewService.loadExtendedSimilarAnalysisDiagnostics()
    }

    func loadLastSimilarScanMode() async throws -> SimilarScanMode {
        try await similarReviewService.loadLastSimilarScanMode()
    }

    func loadOlderSimilarPhotoGroups() async throws -> [SimilarPhotoGroup] {
        try await similarReviewService.loadOlderSimilarPhotoGroups()
    }

    func resetAndLoadMostRecentSimilarPhotoGroups() async throws -> [SimilarPhotoGroup] {
        try await similarReviewService.resetAndLoadMostRecentSimilarPhotoGroups()
    }

    func hasOlderSimilarPhotoBatch() async throws -> Bool {
        try await similarReviewService.hasOlderSimilarPhotoBatch()
    }

    func isUsingMostRecentSimilarPhotoBatch() async throws -> Bool {
        try await similarReviewService.isUsingMostRecentSimilarPhotoBatch()
    }
}

private extension PhotoLibraryService {
    static func makeDependencies() -> PhotoLibraryServiceDependencies {
        let authorizationProvider = PhotoLibraryAuthorizationProvider()
        let assetFetcher = PhotoLibraryAssetFetcher()
        let largeVideoScorer = LargeVideoScorer()
        let similarPhotoGroupingService = SimilarPhotoGroupingService(assetFetcher: assetFetcher)
        let reviewItemFactory = ReviewItemFactory(largeVideoScorer: largeVideoScorer)
        let summaryBuilder = MediaSummaryBuilder(
            assetFetcher: assetFetcher,
            similarPhotoGroupingService: similarPhotoGroupingService,
            largeVideoScorer: largeVideoScorer
        )
        let storageFocusBuilder = StorageFocusBuilder(
            summaryBuilder: summaryBuilder,
            similarPhotoGroupingService: similarPhotoGroupingService,
            reviewItemFactory: reviewItemFactory
        )
        let similarReviewService = SimilarReviewService(
            similarPhotoGroupingService: similarPhotoGroupingService,
            reviewItemFactory: reviewItemFactory
        )

        return PhotoLibraryServiceDependencies(
            accessService: LibraryAccessService(authorizationProvider: authorizationProvider),
            summaryService: LibrarySummaryService(summaryBuilder: summaryBuilder),
            reviewLoadingService: ReviewLoadingService(
                assetFetcher: assetFetcher,
                reviewItemFactory: reviewItemFactory,
                summaryBuilder: summaryBuilder,
                storageFocusBuilder: storageFocusBuilder,
                similarReviewService: similarReviewService
            ),
            similarReviewService: similarReviewService,
            deletionService: LibraryDeletionService(
                deletionService: PhotoLibraryDeletionService(),
                postDeletePresenter: PostDeletePresenter(),
                invalidationHandler: similarReviewService.invalidateSimilarPhotoGroupsCache
            )
        )
    }
}
