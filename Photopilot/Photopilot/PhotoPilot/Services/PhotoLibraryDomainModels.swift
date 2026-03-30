import Foundation

extension Notification.Name {
    static let photoLibraryDidChange = Notification.Name("photoLibraryDidChange")
}

struct DeletionSummary {
    let deletedCount: Int
    let reclaimedByteCount: Int64

    var reclaimedSizeText: String? {
        guard reclaimedByteCount > 0 else { return nil }

        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useGB]
        formatter.countStyle = .file
        formatter.includesUnit = true
        formatter.isAdaptive = true
        return formatter.string(fromByteCount: reclaimedByteCount)
    }
}

struct PostDeleteExperience: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let recoveryMessage: String
    let openPhotosTitle: String
    let continueTitle: String
}

enum SimilarScanMode: String, Codable {
    case fastLocal
    case extendedCloudPreview

    var title: String {
        switch self {
        case .fastLocal:
            return "Fast scan"
        case .extendedCloudPreview:
            return "Deeper scan"
        }
    }

    var shortDescription: String {
        switch self {
        case .fastLocal:
            return "Local previews only"
        case .extendedCloudPreview:
            return "Allows cloud-backed previews"
        }
    }

    var userDescription: String {
        switch self {
        case .fastLocal:
            return "Fast local scan using previews already available on this device."
        case .extendedCloudPreview:
            return "Manual deeper scan that can use cloud-backed previews for Similar analysis only."
        }
    }

    var isNetworkAccessAllowed: Bool {
        switch self {
        case .fastLocal:
            return false
        case .extendedCloudPreview:
            return true
        }
    }
}

struct SimilarAnalysisScope {
    let libraryTotalItemCount: Int
    let totalEligiblePhotoCount: Int
    let analyzedPhotoCount: Int
    let candidateLimit: Int
    let analyzedPhotoStartIndex: Int
    let scanMode: SimilarScanMode

    var analyzedPhotoEndIndex: Int {
        min(analyzedPhotoStartIndex + analyzedPhotoCount, totalEligiblePhotoCount)
    }
}
