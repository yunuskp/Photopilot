import Foundation
#if os(iOS)
import UIKit
#endif

protocol LibraryDeletionServicing {
    func deleteAssets(localIdentifiers: [String]) async throws -> DeletionSummary
    func openPhotosApp()
    func makePostDeleteExperience(for summary: DeletionSummary, context: ReviewCategoryKind?) -> PostDeleteExperience?
}

protocol PhotoLibraryDeleting {
    func deleteAssets(localIdentifiers: [String]) async throws -> DeletionSummary
}

protocol PostDeletePresenting {
    func makeExperience(for summary: DeletionSummary, context: ReviewCategoryKind?) -> PostDeleteExperience?
}

extension PhotoLibraryDeletionService: PhotoLibraryDeleting {}
extension PostDeletePresenter: PostDeletePresenting {}

struct LibraryDeletionService: LibraryDeletionServicing {
    private let deletionService: PhotoLibraryDeleting
    private let postDeletePresenter: PostDeletePresenting
    private let invalidationHandler: () -> Void
    private let notificationCenter: NotificationCenter

    init(
        deletionService: PhotoLibraryDeleting,
        postDeletePresenter: PostDeletePresenting,
        invalidationHandler: @escaping () -> Void,
        notificationCenter: NotificationCenter = .default
    ) {
        self.deletionService = deletionService
        self.postDeletePresenter = postDeletePresenter
        self.invalidationHandler = invalidationHandler
        self.notificationCenter = notificationCenter
    }

    func deleteAssets(localIdentifiers: [String]) async throws -> DeletionSummary {
        invalidationHandler()
        let summary = try await deletionService.deleteAssets(localIdentifiers: localIdentifiers)
        if summary.deletedCount > 0 {
            notificationCenter.post(name: .photoLibraryDidChange, object: nil)
        }
        return summary
    }

    func openPhotosApp() {
        guard let url = URL(string: "photos-redirect://") else { return }
        #if os(iOS)
        UIApplication.shared.open(url)
        #endif
    }

    func makePostDeleteExperience(for summary: DeletionSummary, context: ReviewCategoryKind?) -> PostDeleteExperience? {
        postDeletePresenter.makeExperience(for: summary, context: context)
    }
}
