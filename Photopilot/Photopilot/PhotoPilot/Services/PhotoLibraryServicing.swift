protocol PhotoLibraryServicing {
    var authorizationStatus: PhotoLibraryAuthorizationStatus { get }

    func requestAuthorization() async -> PhotoLibraryAuthorizationStatus
    func loadSummary(forceRefresh: Bool) async throws -> MediaSummary
    func loadSummaryStages(
        forceRefresh: Bool,
        onFastSummary: @MainActor @escaping (MediaSummary) -> Void
    ) async throws -> MediaSummary
    func loadReviewItems(for kind: ReviewCategoryKind) async throws -> [ReviewItem]
    func loadSimilarPhotoGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup]
    func loadExtendedSimilarPhotoGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup]
    func deleteAssets(localIdentifiers: [String]) async throws -> DeletionSummary
    func loadLastSimilarScanMode() async throws -> SimilarScanMode
    func openPhotosApp()
    func makePostDeleteExperience(for summary: DeletionSummary, context: ReviewCategoryKind?) -> PostDeleteExperience?
    func storageFocusedItems(forceRefresh: Bool) async throws -> [ReviewItem]
    func storageFocusedSimilarGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup]
    func storageFocusedPreviewLocalIdentifier(forceRefresh: Bool) async throws -> String?
    func loadSimilarAnalysisScope() async throws -> SimilarAnalysisScope
    func loadExtendedSimilarAnalysisScope() async throws -> SimilarAnalysisScope
    func loadSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics
    func loadExtendedSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics
    func loadOlderSimilarPhotoGroups() async throws -> [SimilarPhotoGroup]
    func resetAndLoadMostRecentSimilarPhotoGroups() async throws -> [SimilarPhotoGroup]
    func hasOlderSimilarPhotoBatch() async throws -> Bool
    func isUsingMostRecentSimilarPhotoBatch() async throws -> Bool
    func invalidateSimilarPhotoGroupsCache()
}
