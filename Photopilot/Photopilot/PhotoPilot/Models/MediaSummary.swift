import Foundation

struct MediaSummary: Equatable {
    let totalItemCount: Int
    let screenshotCount: Int
    let largeVideoCount: Int
    let similarCount: Int
    let monthlyScreenshotCount: Int
    let monthlyLargeVideoCount: Int
    let monthlySimilarCount: Int
    let storageCandidateCount: Int
    let previewLocalIdentifiers: [String]
    let screenshotPreviewLocalIdentifier: String?
    let videoPreviewLocalIdentifier: String?
    let similarPreviewLocalIdentifier: String?
    let storagePreviewLocalIdentifier: String?
    let estimatedReclaimableByteCount: Int64
    let bestCategoryToStart: ReviewCategoryKind?
    let topOpportunityKinds: [ReviewCategoryKind]

    var estimatedReclaimableSizeText: String? {
        guard estimatedReclaimableByteCount > 0 else { return nil }

        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useGB]
        formatter.countStyle = .file
        formatter.includesUnit = true
        formatter.isAdaptive = true
        return formatter.string(fromByteCount: estimatedReclaimableByteCount)
    }
}
