import XCTest
@testable import PhotoPilot

final class PhotoLibraryServiceFacadeTests: XCTestCase {
    func testLoadSimilarPhotoGroupsDelegatesToSimilarReviewService() async throws {
        let similarReviewService = MockSimilarReviewService()
        let expectedGroups = [makeSimilarGroup(id: "a")]
        similarReviewService.loadSimilarPhotoGroupsResult = expectedGroups
        let sut = makeSUT(similarReviewService: similarReviewService)

        let groups = try await sut.loadSimilarPhotoGroups(forceRefresh: true)

        XCTAssertEqual(groups, expectedGroups)
        XCTAssertEqual(similarReviewService.loadSimilarPhotoGroupsCallCount, 1)
        XCTAssertEqual(similarReviewService.loadSimilarPhotoGroupsForceRefreshValues, [true])
    }

    func testLoadExtendedSimilarPhotoGroupsDelegatesToSimilarReviewService() async throws {
        let similarReviewService = MockSimilarReviewService()
        similarReviewService.loadExtendedSimilarPhotoGroupsResult = [makeSimilarGroup(id: "extended")]
        let sut = makeSUT(similarReviewService: similarReviewService)

        let groups = try await sut.loadExtendedSimilarPhotoGroups(forceRefresh: true)

        XCTAssertEqual(groups.map(\.id), ["extended"])
        XCTAssertEqual(similarReviewService.loadExtendedSimilarPhotoGroupsCallCount, 1)
        XCTAssertEqual(similarReviewService.loadExtendedSimilarPhotoGroupsForceRefreshValues, [true])
    }

    func testLoadSimilarAnalysisScopeDelegatesToSimilarReviewService() async throws {
        let similarReviewService = MockSimilarReviewService()
        similarReviewService.analysisScopeResult = SimilarAnalysisScope(
            libraryTotalItemCount: 100,
            totalEligiblePhotoCount: 80,
            analyzedPhotoCount: 50,
            candidateLimit: 450,
            analyzedPhotoStartIndex: 0,
            scanMode: .fastLocal
        )
        let sut = makeSUT(similarReviewService: similarReviewService)

        let scope = try await sut.loadSimilarAnalysisScope()

        XCTAssertEqual(scope.analyzedPhotoCount, 50)
        XCTAssertEqual(similarReviewService.loadSimilarAnalysisScopeCallCount, 1)
    }

    func testLoadExtendedSimilarAnalysisScopeDelegatesToSimilarReviewService() async throws {
        let similarReviewService = MockSimilarReviewService()
        similarReviewService.extendedAnalysisScopeResult = SimilarAnalysisScope(
            libraryTotalItemCount: 100,
            totalEligiblePhotoCount: 80,
            analyzedPhotoCount: 75,
            candidateLimit: 450,
            analyzedPhotoStartIndex: 0,
            scanMode: .extendedCloudPreview
        )
        let sut = makeSUT(similarReviewService: similarReviewService)

        let scope = try await sut.loadExtendedSimilarAnalysisScope()

        XCTAssertEqual(scope.scanMode, .extendedCloudPreview)
        XCTAssertEqual(similarReviewService.loadExtendedSimilarAnalysisScopeCallCount, 1)
    }

    func testLoadSimilarAnalysisDiagnosticsDelegatesToSimilarReviewService() async throws {
        let similarReviewService = MockSimilarReviewService()
        let sut = makeSUT(similarReviewService: similarReviewService)

        _ = try await sut.loadSimilarAnalysisDiagnostics()

        XCTAssertEqual(similarReviewService.loadSimilarAnalysisDiagnosticsCallCount, 1)
    }

    func testLoadExtendedSimilarAnalysisDiagnosticsDelegatesToSimilarReviewService() async throws {
        let similarReviewService = MockSimilarReviewService()
        let sut = makeSUT(similarReviewService: similarReviewService)

        _ = try await sut.loadExtendedSimilarAnalysisDiagnostics()

        XCTAssertEqual(similarReviewService.loadExtendedSimilarAnalysisDiagnosticsCallCount, 1)
    }

    func testLoadLastSimilarScanModeDelegatesToSimilarReviewService() async throws {
        let similarReviewService = MockSimilarReviewService()
        similarReviewService.lastSimilarScanModeResult = .extendedCloudPreview
        let sut = makeSUT(similarReviewService: similarReviewService)

        let mode = try await sut.loadLastSimilarScanMode()

        XCTAssertEqual(mode, .extendedCloudPreview)
        XCTAssertEqual(similarReviewService.loadLastSimilarScanModeCallCount, 1)
    }

    func testLoadOlderSimilarPhotoGroupsDelegatesToSimilarReviewService() async throws {
        let similarReviewService = MockSimilarReviewService()
        similarReviewService.loadOlderSimilarPhotoGroupsResult = [makeSimilarGroup(id: "older")]
        let sut = makeSUT(similarReviewService: similarReviewService)

        let groups = try await sut.loadOlderSimilarPhotoGroups()

        XCTAssertEqual(groups.map(\.id), ["older"])
        XCTAssertEqual(similarReviewService.loadOlderSimilarPhotoGroupsCallCount, 1)
    }

    func testResetAndLoadMostRecentSimilarPhotoGroupsDelegatesToSimilarReviewService() async throws {
        let similarReviewService = MockSimilarReviewService()
        similarReviewService.resetAndLoadMostRecentSimilarPhotoGroupsResult = [makeSimilarGroup(id: "recent")]
        let sut = makeSUT(similarReviewService: similarReviewService)

        let groups = try await sut.resetAndLoadMostRecentSimilarPhotoGroups()

        XCTAssertEqual(groups.map(\.id), ["recent"])
        XCTAssertEqual(similarReviewService.resetAndLoadMostRecentSimilarPhotoGroupsCallCount, 1)
    }

    func testHasOlderSimilarPhotoBatchDelegatesToSimilarReviewService() async throws {
        let similarReviewService = MockSimilarReviewService()
        similarReviewService.hasOlderSimilarPhotoBatchResult = true
        let sut = makeSUT(similarReviewService: similarReviewService)

        let result = try await sut.hasOlderSimilarPhotoBatch()

        XCTAssertTrue(result)
        XCTAssertEqual(similarReviewService.hasOlderSimilarPhotoBatchCallCount, 1)
    }

    func testIsUsingMostRecentSimilarPhotoBatchDelegatesToSimilarReviewService() async throws {
        let similarReviewService = MockSimilarReviewService()
        similarReviewService.isUsingMostRecentSimilarPhotoBatchResult = false
        let sut = makeSUT(similarReviewService: similarReviewService)

        let result = try await sut.isUsingMostRecentSimilarPhotoBatch()

        XCTAssertFalse(result)
        XCTAssertEqual(similarReviewService.isUsingMostRecentSimilarPhotoBatchCallCount, 1)
    }

    func testInvalidateSimilarPhotoGroupsCacheDelegatesToSimilarReviewService() {
        let similarReviewService = MockSimilarReviewService()
        let sut = makeSUT(similarReviewService: similarReviewService)

        sut.invalidateSimilarPhotoGroupsCache()

        XCTAssertEqual(similarReviewService.invalidateSimilarPhotoGroupsCacheCallCount, 1)
    }

    private func makeSUT(
        accessService: MockLibraryAccessService = MockLibraryAccessService(authorizationStatus: .authorized),
        summaryService: MockLibrarySummaryService = MockLibrarySummaryService(),
        reviewLoadingService: MockReviewLoadingService = MockReviewLoadingService(),
        similarReviewService: MockSimilarReviewService = MockSimilarReviewService(),
        deletionService: MockLibraryDeletionService = MockLibraryDeletionService()
    ) -> PhotoLibraryService {
        PhotoLibraryService(
            accessService: accessService,
            summaryService: summaryService,
            reviewLoadingService: reviewLoadingService,
            similarReviewService: similarReviewService,
            deletionService: deletionService
        )
    }

    private func makeSimilarGroup(id: String) -> SimilarPhotoGroup {
        SimilarPhotoGroup(
            id: id,
            title: "Group \(id)",
            subtitle: "2 photos",
            items: [makeReviewItem(id: id + "-1"), makeReviewItem(id: id + "-2")],
            recommendation: nil
        )
    }

    private func makeReviewItem(id: String) -> ReviewItem {
        ReviewItem(
            id: id,
            localIdentifier: id,
            title: id,
            subtitle: "subtitle",
            createdAt: Date(timeIntervalSince1970: 0),
            mediaKind: .image,
            duration: nil,
            durationText: nil,
            fileSizeText: nil,
            impactScore: 1,
            detailText: "detail",
            reviewReason: .similar(groupTitle: "Group"),
            emphasisText: nil,
            similarRecommendation: nil,
            similarRecommendationContext: nil,
            similarGroupPreferredLocalIdentifier: nil
        )
    }
}

private final class MockLibraryAccessService: LibraryAccessServicing {
    let authorizationStatus: PhotoLibraryAuthorizationStatus

    init(authorizationStatus: PhotoLibraryAuthorizationStatus) {
        self.authorizationStatus = authorizationStatus
    }

    func currentAuthorizationStatus() -> PhotoLibraryAuthorizationStatus {
        authorizationStatus
    }

    func requestAuthorization() async -> PhotoLibraryAuthorizationStatus {
        authorizationStatus
    }
}

private final class MockLibrarySummaryService: LibrarySummaryServicing {
    var loadSummaryResult = MediaSummary.empty
    private(set) var loadSummaryCallCount = 0
    private(set) var loadSummaryStagesCallCount = 0

    func loadSummary(forceRefresh: Bool) async throws -> MediaSummary {
        loadSummaryCallCount += 1
        return loadSummaryResult
    }

    func loadSummaryStages(
        forceRefresh: Bool,
        onFastSummary: @MainActor @escaping (MediaSummary) -> Void
    ) async throws -> MediaSummary {
        loadSummaryStagesCallCount += 1
        onFastSummary(loadSummaryResult)
        return loadSummaryResult
    }
}

private final class MockReviewLoadingService: ReviewLoadingServicing {
    var loadReviewItemsResult: [ReviewItem] = []
    var storageFocusedItemsResult: [ReviewItem] = []
    var storageFocusedSimilarGroupsResult: [SimilarPhotoGroup] = []
    var storageFocusedPreviewLocalIdentifierResult: String?
    private(set) var loadReviewItemsCallCount = 0

    func loadReviewItems(for kind: ReviewCategoryKind) async throws -> [ReviewItem] {
        loadReviewItemsCallCount += 1
        return loadReviewItemsResult
    }

    func storageFocusedItems(forceRefresh: Bool) async throws -> [ReviewItem] {
        storageFocusedItemsResult
    }

    func storageFocusedSimilarGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup] {
        storageFocusedSimilarGroupsResult
    }

    func storageFocusedPreviewLocalIdentifier(forceRefresh: Bool) async throws -> String? {
        storageFocusedPreviewLocalIdentifierResult
    }
}

private final class MockSimilarReviewService: SimilarReviewServicing {
    var loadSimilarPhotoGroupsResult: [SimilarPhotoGroup] = []
    var loadExtendedSimilarPhotoGroupsResult: [SimilarPhotoGroup] = []
    var analysisScopeResult = SimilarAnalysisScope(
        libraryTotalItemCount: 0,
        totalEligiblePhotoCount: 0,
        analyzedPhotoCount: 0,
        candidateLimit: 0,
        analyzedPhotoStartIndex: 0,
        scanMode: .fastLocal
    )
    var extendedAnalysisScopeResult = SimilarAnalysisScope(
        libraryTotalItemCount: 0,
        totalEligiblePhotoCount: 0,
        analyzedPhotoCount: 0,
        candidateLimit: 0,
        analyzedPhotoStartIndex: 0,
        scanMode: .extendedCloudPreview
    )
    var similarAnalysisDiagnosticsResult = SimilarAnalysisDiagnostics.empty
    var extendedSimilarAnalysisDiagnosticsResult = SimilarAnalysisDiagnostics.empty
    var lastSimilarScanModeResult: SimilarScanMode = .fastLocal
    var loadOlderSimilarPhotoGroupsResult: [SimilarPhotoGroup] = []
    var resetAndLoadMostRecentSimilarPhotoGroupsResult: [SimilarPhotoGroup] = []
    var hasOlderSimilarPhotoBatchResult = false
    var isUsingMostRecentSimilarPhotoBatchResult = true

    private(set) var loadSimilarPhotoGroupsCallCount = 0
    private(set) var loadSimilarPhotoGroupsForceRefreshValues: [Bool] = []
    private(set) var loadExtendedSimilarPhotoGroupsCallCount = 0
    private(set) var loadExtendedSimilarPhotoGroupsForceRefreshValues: [Bool] = []
    private(set) var loadSimilarAnalysisScopeCallCount = 0
    private(set) var loadExtendedSimilarAnalysisScopeCallCount = 0
    private(set) var loadSimilarAnalysisDiagnosticsCallCount = 0
    private(set) var loadExtendedSimilarAnalysisDiagnosticsCallCount = 0
    private(set) var loadLastSimilarScanModeCallCount = 0
    private(set) var loadOlderSimilarPhotoGroupsCallCount = 0
    private(set) var resetAndLoadMostRecentSimilarPhotoGroupsCallCount = 0
    private(set) var hasOlderSimilarPhotoBatchCallCount = 0
    private(set) var isUsingMostRecentSimilarPhotoBatchCallCount = 0
    private(set) var invalidateSimilarPhotoGroupsCacheCallCount = 0

    func loadSimilarPhotoGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup] {
        loadSimilarPhotoGroupsCallCount += 1
        loadSimilarPhotoGroupsForceRefreshValues.append(forceRefresh)
        return loadSimilarPhotoGroupsResult
    }

    func loadExtendedSimilarPhotoGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup] {
        loadExtendedSimilarPhotoGroupsCallCount += 1
        loadExtendedSimilarPhotoGroupsForceRefreshValues.append(forceRefresh)
        return loadExtendedSimilarPhotoGroupsResult
    }

    func invalidateSimilarPhotoGroupsCache() {
        invalidateSimilarPhotoGroupsCacheCallCount += 1
    }

    func loadSimilarAnalysisScope() async throws -> SimilarAnalysisScope {
        loadSimilarAnalysisScopeCallCount += 1
        return analysisScopeResult
    }

    func loadExtendedSimilarAnalysisScope() async throws -> SimilarAnalysisScope {
        loadExtendedSimilarAnalysisScopeCallCount += 1
        return extendedAnalysisScopeResult
    }

    func loadSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics {
        loadSimilarAnalysisDiagnosticsCallCount += 1
        return similarAnalysisDiagnosticsResult
    }

    func loadExtendedSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics {
        loadExtendedSimilarAnalysisDiagnosticsCallCount += 1
        return extendedSimilarAnalysisDiagnosticsResult
    }

    func loadLastSimilarScanMode() async throws -> SimilarScanMode {
        loadLastSimilarScanModeCallCount += 1
        return lastSimilarScanModeResult
    }

    func loadOlderSimilarPhotoGroups() async throws -> [SimilarPhotoGroup] {
        loadOlderSimilarPhotoGroupsCallCount += 1
        return loadOlderSimilarPhotoGroupsResult
    }

    func resetAndLoadMostRecentSimilarPhotoGroups() async throws -> [SimilarPhotoGroup] {
        resetAndLoadMostRecentSimilarPhotoGroupsCallCount += 1
        return resetAndLoadMostRecentSimilarPhotoGroupsResult
    }

    func hasOlderSimilarPhotoBatch() async throws -> Bool {
        hasOlderSimilarPhotoBatchCallCount += 1
        return hasOlderSimilarPhotoBatchResult
    }

    func isUsingMostRecentSimilarPhotoBatch() async throws -> Bool {
        isUsingMostRecentSimilarPhotoBatchCallCount += 1
        return isUsingMostRecentSimilarPhotoBatchResult
    }
}

private final class MockLibraryDeletionService: LibraryDeletionServicing {
    var deleteResult = DeletionSummary(deletedCount: 0, reclaimedByteCount: 0)
    private(set) var deleteCallCount = 0

    func deleteAssets(localIdentifiers: [String]) async throws -> DeletionSummary {
        deleteCallCount += 1
        return deleteResult
    }

    func openPhotosApp() {}

    func makePostDeleteExperience(for summary: DeletionSummary, context: ReviewCategoryKind?) -> PostDeleteExperience? {
        nil
    }
}

private extension MediaSummary {
    static let empty = MediaSummary(
        totalItemCount: 0,
        screenshotCount: 0,
        largeVideoCount: 0,
        similarCount: 0,
        monthlyScreenshotCount: 0,
        monthlyLargeVideoCount: 0,
        monthlySimilarCount: 0,
        storageCandidateCount: 0,
        previewLocalIdentifiers: [],
        screenshotPreviewLocalIdentifier: nil,
        videoPreviewLocalIdentifier: nil,
        similarPreviewLocalIdentifier: nil,
        storagePreviewLocalIdentifier: nil,
        estimatedReclaimableByteCount: 0,
        bestCategoryToStart: nil,
        topOpportunityKinds: []
    )
}
