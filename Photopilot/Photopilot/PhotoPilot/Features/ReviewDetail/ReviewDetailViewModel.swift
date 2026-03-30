import Foundation
import Observation

@MainActor
@Observable
final class ReviewDetailViewModel {
    let item: ReviewItem

    private let photoLibraryService: PhotoLibraryServicing

    var postDeleteExperience: PostDeleteExperience?

    init(item: ReviewItem, photoLibraryService: PhotoLibraryServicing) {
        self.item = item
        self.photoLibraryService = photoLibraryService
    }

    convenience init(item: ReviewItem) {
        self.init(item: item, photoLibraryService: PhotoLibraryService())
    }

    func delete() async throws -> DeletionSummary {
        try await photoLibraryService.deleteAssets(localIdentifiers: [item.localIdentifier])
    }

    func makePostDeleteExperience(for summary: DeletionSummary) -> PostDeleteExperience? {
        photoLibraryService.makePostDeleteExperience(for: summary, context: item.reviewReason.storageContextKind)
    }

    func openInPhotos() {
        photoLibraryService.openPhotosApp()
    }

    private var copy: ReviewDetailCopyBuilder {
        ReviewDetailCopyBuilder(item: item)
    }

    var isVideo: Bool {
        item.mediaKind == .video
    }

    var deleteButtonTitle: String {
        copy.deleteButtonTitle
    }

    var deleteConfirmationTitle: String {
        copy.deleteConfirmationTitle
    }

    var deleteConfirmationMessage: String {
        copy.deleteConfirmationMessage
    }

    var deleteErrorMessage: String {
        copy.deleteErrorMessage
    }

    var createdAtText: String {
        copy.createdAtText
    }

    var categoryReasonText: String {
        copy.categoryReasonText
    }

    var primaryActionTitle: String {
        copy.primaryActionTitle
    }

    var primaryActionSubtitle: String {
        copy.primaryActionSubtitle
    }

    var primaryActionSystemImage: String {
        copy.primaryActionSystemImage
    }

    var reviewReasonSectionTitle: String {
        copy.reviewReasonSectionTitle
    }

    var mediaSummaryTitle: String {
        copy.mediaSummaryTitle
    }

    var mediaSummarySubtitle: String {
        copy.mediaSummarySubtitle
    }

    var destructiveHintText: String {
        copy.destructiveHintText
    }
}
