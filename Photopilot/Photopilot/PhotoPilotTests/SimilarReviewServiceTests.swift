import XCTest
@testable import PhotoPilot

final class SimilarReviewServiceTests: XCTestCase {
    func testLoadSimilarPhotoGroupsDelegatesToGroupingService() async throws {
        let groupingService = MockSimilarPhotoGroupingService()
        let expectedGroups = [makeSimilarGroup(id: "a")]
        groupingService.loadSimilarPhotoGroupsResult = expectedGroups
        let sut = makeSUT(groupingService: groupingService)

        let groups = try await sut.loadSimilarPhotoGroups(forceRefresh: false)

        XCTAssertEqual(groups, expectedGroups)
        XCTAssertEqual(groupingService.loadCallCount, 1)
        XCTAssertEqual(groupingService.loadForceRefreshValues, [false])
    }

    func testLoadSimilarAnalysisScopeDelegatesToGroupingService() async throws {
        let groupingService = MockSimilarPhotoGroupingService()
        groupingService.analysisScopeResult = SimilarAnalysisScope(
            libraryTotalItemCount: 100,
            totalEligiblePhotoCount: 80,
            analyzedPhotoCount: 50,
            candidateLimit: 450,
            analyzedPhotoStartIndex: 0,
            scanMode: .fastLocal
        )
        let sut = makeSUT(groupingService: groupingService)

        let scope = try await sut.loadSimilarAnalysisScope()

        XCTAssertEqual(scope.analyzedPhotoCount, 50)
        XCTAssertEqual(groupingService.analysisScopeCallCount, 1)
    }

    func testLoadOlderSimilarPhotoGroupsDelegatesToGroupingService() async throws {
        let groupingService = MockSimilarPhotoGroupingService()
        groupingService.scanOlderPhotoGroupsResult = [makeSimilarGroup(id: "older")]
        let sut = makeSUT(groupingService: groupingService)

        let groups = try await sut.loadOlderSimilarPhotoGroups()

        XCTAssertEqual(groups.map(\.id), ["older"])
        XCTAssertEqual(groupingService.scanOlderPhotoGroupsCallCount, 1)
    }

    func testResetAndLoadMostRecentSimilarPhotoGroupsDelegatesToGroupingService() async throws {
        let groupingService = MockSimilarPhotoGroupingService()
        groupingService.resetAndLoadMostRecentPhotoGroupsResult = [makeSimilarGroup(id: "recent")]
        let sut = makeSUT(groupingService: groupingService)

        let groups = try await sut.resetAndLoadMostRecentSimilarPhotoGroups()

        XCTAssertEqual(groups.map(\.id), ["recent"])
        XCTAssertEqual(groupingService.resetAndLoadMostRecentPhotoGroupsCallCount, 1)
    }

    func testHasOlderSimilarPhotoBatchDelegatesToGroupingService() async throws {
        let groupingService = MockSimilarPhotoGroupingService()
        groupingService.hasOlderCandidateBatchResult = true
        let sut = makeSUT(groupingService: groupingService)

        let result = try await sut.hasOlderSimilarPhotoBatch()

        XCTAssertTrue(result)
        XCTAssertEqual(groupingService.hasOlderCandidateBatchCallCount, 1)
    }

    func testIsUsingMostRecentSimilarPhotoBatchDelegatesToGroupingService() async throws {
        let groupingService = MockSimilarPhotoGroupingService()
        groupingService.isUsingMostRecentCandidateBatchResult = false
        let sut = makeSUT(groupingService: groupingService)

        let result = try await sut.isUsingMostRecentSimilarPhotoBatch()

        XCTAssertFalse(result)
        XCTAssertEqual(groupingService.isUsingMostRecentCandidateBatchCallCount, 1)
    }

    func testInvalidateSimilarPhotoGroupsCacheDelegatesToGroupingService() {
        let groupingService = MockSimilarPhotoGroupingService()
        let sut = makeSUT(groupingService: groupingService)

        sut.invalidateSimilarPhotoGroupsCache()

        XCTAssertEqual(groupingService.invalidateCacheCallCount, 1)
    }

    func testLoadExtendedSimilarPhotoGroupsDelegatesToGroupingServiceWithExtendedMode() async throws {
        let groupingService = MockSimilarPhotoGroupingService()
        groupingService.loadSimilarPhotoGroupsResult = [makeSimilarGroup(id: "extended")]
        let sut = makeSUT(groupingService: groupingService)

        let groups = try await sut.loadExtendedSimilarPhotoGroups(forceRefresh: true)

        XCTAssertEqual(groups.map(\.id), ["extended"])
        XCTAssertEqual(groupingService.loadCallCount, 1)
        XCTAssertEqual(groupingService.loadForceRefreshValues, [true])
        XCTAssertEqual(groupingService.loadScanModeValues, [.extendedCloudPreview])
    }

    func testLoadLastSimilarScanModeDelegatesToGroupingService() async throws {
        let groupingService = MockSimilarPhotoGroupingService()
        groupingService.latestScanModeUsedResult = .extendedCloudPreview
        let sut = makeSUT(groupingService: groupingService)

        let mode = try await sut.loadLastSimilarScanMode()

        XCTAssertEqual(mode, .extendedCloudPreview)
        XCTAssertEqual(groupingService.latestScanModeUsedCallCount, 1)
    }

    func testLoadSimilarAnalysisDiagnosticsDelegatesToGroupingService() async throws {
        let groupingService = MockSimilarPhotoGroupingService()
        groupingService.latestAnalysisDiagnosticsResult = SimilarAnalysisDiagnostics.empty
        let sut = makeSUT(groupingService: groupingService)

        _ = try await sut.loadSimilarAnalysisDiagnostics()

        XCTAssertEqual(groupingService.latestAnalysisDiagnosticsCallCount, 1)
        XCTAssertEqual(groupingService.latestAnalysisDiagnosticsScanModeValues, [.fastLocal])
    }

    func testLoadExtendedSimilarAnalysisDiagnosticsDelegatesToGroupingService() async throws {
        let groupingService = MockSimilarPhotoGroupingService()
        groupingService.latestAnalysisDiagnosticsResult = SimilarAnalysisDiagnostics.empty
        let sut = makeSUT(groupingService: groupingService)

        _ = try await sut.loadExtendedSimilarAnalysisDiagnostics()

        XCTAssertEqual(groupingService.latestAnalysisDiagnosticsCallCount, 1)
        XCTAssertEqual(groupingService.latestAnalysisDiagnosticsScanModeValues, [.extendedCloudPreview])
    }

    func testLoadExtendedSimilarAnalysisScopeDelegatesToGroupingService() async throws {
        let groupingService = MockSimilarPhotoGroupingService()
        groupingService.analysisScopeResult = SimilarAnalysisScope(
            libraryTotalItemCount: 20,
            totalEligiblePhotoCount: 10,
            analyzedPhotoCount: 8,
            candidateLimit: 450,
            analyzedPhotoStartIndex: 0,
            scanMode: .extendedCloudPreview
        )
        let sut = makeSUT(groupingService: groupingService)

        let scope = try await sut.loadExtendedSimilarAnalysisScope()

        XCTAssertEqual(scope.scanMode, .extendedCloudPreview)
        XCTAssertEqual(groupingService.analysisScopeCallCount, 1)
        XCTAssertEqual(groupingService.analysisScopeScanModeValues, [.extendedCloudPreview])
    }

    private func makeSUT(groupingService: MockSimilarPhotoGroupingService = MockSimilarPhotoGroupingService()) -> SimilarReviewService {
        SimilarReviewService(
            similarPhotoGroupingService: groupingService,
            reviewItemFactory: ReviewItemFactory(largeVideoScorer: LargeVideoScorer())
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

private final class MockSimilarPhotoGroupingService: SimilarPhotoGroupingServicing {
    var loadSimilarPhotoGroupsResult: [SimilarPhotoGroup] = []
    var analysisScopeResult = SimilarAnalysisScope(
        libraryTotalItemCount: 0,
        totalEligiblePhotoCount: 0,
        analyzedPhotoCount: 0,
        candidateLimit: 0,
        analyzedPhotoStartIndex: 0,
        scanMode: .fastLocal
    )
    var latestAnalysisDiagnosticsResult = SimilarAnalysisDiagnostics.empty
    var latestScanModeUsedResult: SimilarScanMode = .fastLocal
    var scanOlderPhotoGroupsResult: [SimilarPhotoGroup] = []
    var resetAndLoadMostRecentPhotoGroupsResult: [SimilarPhotoGroup] = []
    var hasOlderCandidateBatchResult = false
    var isUsingMostRecentCandidateBatchResult = true

    private(set) var loadCallCount = 0
    private(set) var loadForceRefreshValues: [Bool] = []
    private(set) var loadScanModeValues: [SimilarScanMode] = []
    private(set) var analysisScopeCallCount = 0
    private(set) var analysisScopeScanModeValues: [SimilarScanMode?] = []
    private(set) var latestAnalysisDiagnosticsCallCount = 0
    private(set) var latestAnalysisDiagnosticsScanModeValues: [SimilarScanMode?] = []
    private(set) var latestScanModeUsedCallCount = 0
    private(set) var scanOlderPhotoGroupsCallCount = 0
    private(set) var resetAndLoadMostRecentPhotoGroupsCallCount = 0
    private(set) var hasOlderCandidateBatchCallCount = 0
    private(set) var isUsingMostRecentCandidateBatchCallCount = 0
    private(set) var invalidateCacheCallCount = 0

    func loadSimilarPhotoGroups(
        forceRefresh: Bool,
        scanMode: SimilarScanMode,
        reviewItemFactory: ReviewItemFactory
    ) async throws -> [SimilarPhotoGroup] {
        loadCallCount += 1
        loadForceRefreshValues.append(forceRefresh)
        loadScanModeValues.append(scanMode)
        return loadSimilarPhotoGroupsResult
    }

    func analysisScope(scanMode: SimilarScanMode?) -> SimilarAnalysisScope {
        analysisScopeCallCount += 1
        analysisScopeScanModeValues.append(scanMode)
        return analysisScopeResult
    }

    func latestAnalysisDiagnostics(scanMode: SimilarScanMode?) -> SimilarAnalysisDiagnostics {
        latestAnalysisDiagnosticsCallCount += 1
        latestAnalysisDiagnosticsScanModeValues.append(scanMode)
        return latestAnalysisDiagnosticsResult
    }

    func latestScanModeUsed() -> SimilarScanMode {
        latestScanModeUsedCallCount += 1
        return latestScanModeUsedResult
    }

    func scanOlderPhotoGroups(reviewItemFactory: ReviewItemFactory) async throws -> [SimilarPhotoGroup] {
        scanOlderPhotoGroupsCallCount += 1
        return scanOlderPhotoGroupsResult
    }

    func resetAndLoadMostRecentPhotoGroups(reviewItemFactory: ReviewItemFactory) async throws -> [SimilarPhotoGroup] {
        resetAndLoadMostRecentPhotoGroupsCallCount += 1
        return resetAndLoadMostRecentPhotoGroupsResult
    }

    func hasOlderCandidateBatch() -> Bool {
        hasOlderCandidateBatchCallCount += 1
        return hasOlderCandidateBatchResult
    }

    func isUsingMostRecentCandidateBatch() -> Bool {
        isUsingMostRecentCandidateBatchCallCount += 1
        return isUsingMostRecentCandidateBatchResult
    }

    func invalidateCache() {
        invalidateCacheCallCount += 1
    }
}
