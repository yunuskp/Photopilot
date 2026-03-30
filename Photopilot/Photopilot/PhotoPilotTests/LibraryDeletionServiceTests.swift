import XCTest
@testable import PhotoPilot

final class LibraryDeletionServiceTests: XCTestCase {
    func testDeleteAssetsRunsInvalidationBeforeDeletion() async throws {
        let recorder = CallOrderRecorder()
        let deletionService = MockPhotoLibraryDeletionService(recorder: recorder)
        deletionService.deleteAssetsResult = DeletionSummary(deletedCount: 1, reclaimedByteCount: 1_024)
        let sut = makeSUT(deletionService: deletionService) {
            recorder.record("invalidate")
        }

        _ = try await sut.deleteAssets(localIdentifiers: ["a", "b"])

        XCTAssertEqual(recorder.events, ["invalidate", "delete"])
    }

    func testDeleteAssetsPostsNotificationWhenDeletedCountIsGreaterThanZero() async throws {
        let notificationCenter = NotificationCenter()
        let deletionService = MockPhotoLibraryDeletionService()
        deletionService.deleteAssetsResult = DeletionSummary(deletedCount: 2, reclaimedByteCount: 2_048)
        let sut = makeSUT(deletionService: deletionService, notificationCenter: notificationCenter)
        let expectation = expectation(forNotification: .photoLibraryDidChange, object: nil)

        _ = try await sut.deleteAssets(localIdentifiers: ["a", "b"])

        await fulfillment(of: [expectation], timeout: 1.0)
    }

    func testDeleteAssetsDoesNotPostNotificationWhenDeletedCountIsZero() async throws {
        let notificationCenter = NotificationCenter()
        let deletionService = MockPhotoLibraryDeletionService()
        deletionService.deleteAssetsResult = DeletionSummary(deletedCount: 0, reclaimedByteCount: 0)
        let sut = makeSUT(deletionService: deletionService, notificationCenter: notificationCenter)
        var receivedNotifications = 0
        let token = notificationCenter.addObserver(
            forName: .photoLibraryDidChange,
            object: nil,
            queue: nil
        ) { _ in
            receivedNotifications += 1
        }
        defer { notificationCenter.removeObserver(token) }

        _ = try await sut.deleteAssets(localIdentifiers: ["a"])

        XCTAssertEqual(receivedNotifications, 0)
    }

    func testMakePostDeleteExperienceReturnsPresenterResult() {
        let presenter = MockPostDeletePresenter()
        let expectedExperience = PostDeleteExperience(
            title: "Deleted",
            message: "Removed 2 items",
            recoveryMessage: "Recover in Photos",
            openPhotosTitle: "Open Photos",
            continueTitle: "Continue"
        )
        presenter.makeExperienceResult = expectedExperience
        let sut = makeSUT(postDeletePresenter: presenter)
        let summary = DeletionSummary(deletedCount: 2, reclaimedByteCount: 500)

        let experience = sut.makePostDeleteExperience(for: summary, context: .similar)

        XCTAssertEqual(experience?.title, expectedExperience.title)
        XCTAssertEqual(experience?.message, expectedExperience.message)
        XCTAssertEqual(experience?.recoveryMessage, expectedExperience.recoveryMessage)
        XCTAssertEqual(experience?.openPhotosTitle, expectedExperience.openPhotosTitle)
        XCTAssertEqual(experience?.continueTitle, expectedExperience.continueTitle)
        XCTAssertEqual(presenter.makeExperienceArguments.count, 1)
        XCTAssertEqual(presenter.makeExperienceArguments.first?.summary.deletedCount, 2)
        XCTAssertEqual(presenter.makeExperienceArguments.first?.context, .similar)
    }

    private func makeSUT(
        deletionService: MockPhotoLibraryDeletionService = MockPhotoLibraryDeletionService(),
        postDeletePresenter: MockPostDeletePresenter = MockPostDeletePresenter(),
        invalidationHandler: @escaping () -> Void = {},
        notificationCenter: NotificationCenter = NotificationCenter()
    ) -> LibraryDeletionService {
        LibraryDeletionService(
            deletionService: deletionService,
            postDeletePresenter: postDeletePresenter,
            invalidationHandler: invalidationHandler,
            notificationCenter: notificationCenter
        )
    }
}

private final class MockPhotoLibraryDeletionService: PhotoLibraryDeleting {
    var deleteAssetsResult = DeletionSummary(deletedCount: 0, reclaimedByteCount: 0)

    private let recorder: CallOrderRecorder?
    private(set) var deleteAssetsArguments: [[String]] = []

    init(recorder: CallOrderRecorder? = nil) {
        self.recorder = recorder
    }

    func deleteAssets(localIdentifiers: [String]) async throws -> DeletionSummary {
        recorder?.record("delete")
        deleteAssetsArguments.append(localIdentifiers)
        return deleteAssetsResult
    }
}

private final class MockPostDeletePresenter: PostDeletePresenting {
    var makeExperienceResult: PostDeleteExperience?
    private(set) var makeExperienceArguments: [(summary: DeletionSummary, context: ReviewCategoryKind?)] = []

    func makeExperience(for summary: DeletionSummary, context: ReviewCategoryKind?) -> PostDeleteExperience? {
        makeExperienceArguments.append((summary: summary, context: context))
        return makeExperienceResult
    }
}

private final class CallOrderRecorder {
    private(set) var events: [String] = []

    func record(_ event: String) {
        events.append(event)
    }
}
