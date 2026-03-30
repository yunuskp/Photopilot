import XCTest
@testable import PhotoPilot

@MainActor
final class RootViewModelTests: XCTestCase {
    func testLoadRoutesToDashboardWhenAccessAllowed() {
        let service = MockPhotoLibraryService(authorizationStatus: .authorized)
        let viewModel = RootViewModel(photoLibraryService: service)

        viewModel.load()

        switch viewModel.destination {
        case .dashboard:
            break
        default:
            XCTFail("Expected dashboard destination")
        }
        XCTAssertEqual(viewModel.authorizationStatus, .authorized)
    }

    func testLoadRoutesToOnboardingWhenAccessDenied() {
        let service = MockPhotoLibraryService(authorizationStatus: .denied)
        let viewModel = RootViewModel(photoLibraryService: service)

        viewModel.load()

        switch viewModel.destination {
        case .onboarding:
            break
        default:
            XCTFail("Expected onboarding destination")
        }
        XCTAssertEqual(viewModel.authorizationStatus, .denied)
    }

    func testRecoverFromLaunchStallRoutesToDashboardWhenAccessAllowed() {
        let service = MockPhotoLibraryService(authorizationStatus: .authorized)
        let viewModel = RootViewModel(photoLibraryService: service)

        viewModel.recoverFromLaunchStall()

        switch viewModel.destination {
        case .dashboard:
            break
        default:
            XCTFail("Expected dashboard destination after recovery")
        }
    }

    func testRecoverFromLaunchStallRoutesToOnboardingWhenAccessDenied() {
        let service = MockPhotoLibraryService(authorizationStatus: .denied)
        let viewModel = RootViewModel(photoLibraryService: service)

        viewModel.recoverFromLaunchStall()

        switch viewModel.destination {
        case .onboarding:
            break
        default:
            XCTFail("Expected onboarding destination after recovery")
        }
    }
}

private struct MockPhotoLibraryService: PhotoLibraryServicing {
    var authorizationStatus: PhotoLibraryAuthorizationStatus

    func requestAuthorization() async -> PhotoLibraryAuthorizationStatus { authorizationStatus }
    func loadSummary(forceRefresh: Bool) async throws -> MediaSummary { fatalError("unused") }
    func loadSummaryStages(
        forceRefresh: Bool,
        onFastSummary: @MainActor @escaping (MediaSummary) -> Void
    ) async throws -> MediaSummary { fatalError("unused") }
    func loadReviewItems(for kind: ReviewCategoryKind) async throws -> [ReviewItem] { fatalError("unused") }
    func loadSimilarPhotoGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup] { fatalError("unused") }
    func loadExtendedSimilarPhotoGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup] { fatalError("unused") }
    func deleteAssets(localIdentifiers: [String]) async throws -> DeletionSummary { fatalError("unused") }
    func loadLastSimilarScanMode() async throws -> SimilarScanMode { fatalError("unused") }
    func openPhotosApp() {}
    func makePostDeleteExperience(for summary: DeletionSummary, context: ReviewCategoryKind?) -> PostDeleteExperience? { nil }
    func storageFocusedItems(forceRefresh: Bool) async throws -> [ReviewItem] { fatalError("unused") }
    func storageFocusedSimilarGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup] { fatalError("unused") }
    func storageFocusedPreviewLocalIdentifier(forceRefresh: Bool) async throws -> String? { fatalError("unused") }
    func loadSimilarAnalysisScope() async throws -> SimilarAnalysisScope { fatalError("unused") }
    func loadExtendedSimilarAnalysisScope() async throws -> SimilarAnalysisScope { fatalError("unused") }
    func loadSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics { fatalError("unused") }
    func loadExtendedSimilarAnalysisDiagnostics() async throws -> SimilarAnalysisDiagnostics { fatalError("unused") }
    func loadOlderSimilarPhotoGroups() async throws -> [SimilarPhotoGroup] { fatalError("unused") }
    func resetAndLoadMostRecentSimilarPhotoGroups() async throws -> [SimilarPhotoGroup] { fatalError("unused") }
    func hasOlderSimilarPhotoBatch() async throws -> Bool { fatalError("unused") }
    func isUsingMostRecentSimilarPhotoBatch() async throws -> Bool { fatalError("unused") }
    func invalidateSimilarPhotoGroupsCache() {}
}
