import Foundation
import Photos

struct PhotoLibraryDeletionService {
    func deleteAssets(localIdentifiers: [String]) async throws -> DeletionSummary {
        let uniqueIdentifiers = Array(Set(localIdentifiers))
        guard !uniqueIdentifiers.isEmpty else {
            return DeletionSummary(deletedCount: 0, reclaimedByteCount: 0)
        }

        let assets = PHAsset.fetchAssets(withLocalIdentifiers: uniqueIdentifiers, options: nil)
        guard assets.count > 0 else {
            return DeletionSummary(deletedCount: 0, reclaimedByteCount: 0)
        }

        let reclaimedByteCount = estimatedByteCount(for: assets)
        let deletedCount = assets.count

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.deleteAssets(assets)
            } completionHandler: { success, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                if success {
                    continuation.resume(returning: ())
                } else {
                    continuation.resume(throwing: NSError(domain: "PhotoLibraryService", code: 1, userInfo: [NSLocalizedDescriptionKey: "Delete operation failed."]))
                }
            }
        }

        return DeletionSummary(deletedCount: deletedCount, reclaimedByteCount: reclaimedByteCount)
    }

    private func estimatedByteCount(for assets: PHFetchResult<PHAsset>) -> Int64 {
        var total: Int64 = 0
        assets.enumerateObjects { asset, _, _ in
            total += estimatedByteCount(for: asset)
        }
        return total
    }

    private func estimatedByteCount(for asset: PHAsset) -> Int64 {
        PHAssetResource.assetResources(for: asset)
            .compactMap { $0.value(forKey: "fileSize") as? CLong }
            .map(Int64.init)
            .reduce(0, +)
    }
}
