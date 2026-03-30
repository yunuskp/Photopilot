protocol SimilarReviewServicing {
    func loadSimilarPhotoGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup]
    func loadExtendedSimilarPhotoGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup]
    func invalidateSimilarPhotoGroupsCache()
    func loadSimilarAnalysisScope() async throws -> SimilarAnalysisScope
    func loadExtendedSimilarAnalysisScope() async throws -> SimilarAnalysisScope
    func loadSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics
    func loadExtendedSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics
    func loadLastSimilarScanMode() async throws -> SimilarScanMode
    func loadOlderSimilarPhotoGroups() async throws -> [SimilarPhotoGroup]
    func resetAndLoadMostRecentSimilarPhotoGroups() async throws -> [SimilarPhotoGroup]
    func hasOlderSimilarPhotoBatch() async throws -> Bool
    func isUsingMostRecentSimilarPhotoBatch() async throws -> Bool
}

protocol SimilarPhotoGroupingServicing {
    func loadSimilarPhotoGroups(forceRefresh: Bool, scanMode: SimilarScanMode, reviewItemFactory: ReviewItemFactory) async throws -> [SimilarPhotoGroup]
    func invalidateCache()
    func analysisScope(scanMode: SimilarScanMode?) -> SimilarAnalysisScope
    func latestAnalysisDiagnostics(scanMode: SimilarScanMode?) -> SimilarAnalysisDiagnostics
    func latestScanModeUsed() -> SimilarScanMode
    func scanOlderPhotoGroups(reviewItemFactory: ReviewItemFactory) async throws -> [SimilarPhotoGroup]
    func resetAndLoadMostRecentPhotoGroups(reviewItemFactory: ReviewItemFactory) async throws -> [SimilarPhotoGroup]
    func hasOlderCandidateBatch() -> Bool
    func isUsingMostRecentCandidateBatch() -> Bool
}

extension SimilarPhotoGroupingService: SimilarPhotoGroupingServicing {}

struct SimilarReviewService: SimilarReviewServicing {
    private let similarPhotoGroupingService: SimilarPhotoGroupingServicing
    private let reviewItemFactory: ReviewItemFactory

    init(
        similarPhotoGroupingService: SimilarPhotoGroupingServicing,
        reviewItemFactory: ReviewItemFactory
    ) {
        self.similarPhotoGroupingService = similarPhotoGroupingService
        self.reviewItemFactory = reviewItemFactory
    }

    func loadSimilarPhotoGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup] {
        try await similarPhotoGroupingService.loadSimilarPhotoGroups(
            forceRefresh: forceRefresh,
            scanMode: .fastLocal,
            reviewItemFactory: reviewItemFactory
        )
    }

    func loadExtendedSimilarPhotoGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup] {
        try await similarPhotoGroupingService.loadSimilarPhotoGroups(
            forceRefresh: forceRefresh,
            scanMode: .extendedCloudPreview,
            reviewItemFactory: reviewItemFactory
        )
    }

    func invalidateSimilarPhotoGroupsCache() {
        similarPhotoGroupingService.invalidateCache()
    }

    func loadSimilarAnalysisScope() async throws -> SimilarAnalysisScope {
        similarPhotoGroupingService.analysisScope(scanMode: .fastLocal)
    }

    func loadExtendedSimilarAnalysisScope() async throws -> SimilarAnalysisScope {
        similarPhotoGroupingService.analysisScope(scanMode: .extendedCloudPreview)
    }

    func loadSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics {
        similarPhotoGroupingService.latestAnalysisDiagnostics(scanMode: .fastLocal)
    }

    func loadExtendedSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics {
        similarPhotoGroupingService.latestAnalysisDiagnostics(scanMode: .extendedCloudPreview)
    }

    func loadLastSimilarScanMode() async throws -> SimilarScanMode {
        similarPhotoGroupingService.latestScanModeUsed()
    }

    func loadOlderSimilarPhotoGroups() async throws -> [SimilarPhotoGroup] {
        try await similarPhotoGroupingService.scanOlderPhotoGroups(reviewItemFactory: reviewItemFactory)
    }

    func resetAndLoadMostRecentSimilarPhotoGroups() async throws -> [SimilarPhotoGroup] {
        try await similarPhotoGroupingService.resetAndLoadMostRecentPhotoGroups(reviewItemFactory: reviewItemFactory)
    }

    func hasOlderSimilarPhotoBatch() async throws -> Bool {
        similarPhotoGroupingService.hasOlderCandidateBatch()
    }

    func isUsingMostRecentSimilarPhotoBatch() async throws -> Bool {
        similarPhotoGroupingService.isUsingMostRecentCandidateBatch()
    }
}
