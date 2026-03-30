import Photos

struct PhotoLibraryAssetFetcher {
    func fetchScreenshotAssets() -> PHFetchResult<PHAsset> {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: #keyPath(PHAsset.creationDate), ascending: false)]
        options.predicate = NSPredicate(
            format: "(mediaType == %d) AND ((mediaSubtype & %d) != 0)",
            PHAssetMediaType.image.rawValue,
            PHAssetMediaSubtype.photoScreenshot.rawValue
        )
        return PHAsset.fetchAssets(with: options)
    }

    func fetchScreenshotAssetsArray() -> [PHAsset] {
        array(from: fetchScreenshotAssets())
    }

    func fetchSummaryPreviewLocalIdentifiers(limit: Int) -> [String] {
        guard limit > 0 else { return [] }

        let options = PHFetchOptions()
        options.fetchLimit = limit
        options.sortDescriptors = [NSSortDescriptor(key: #keyPath(PHAsset.creationDate), ascending: false)]
        options.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)

        let assets = PHAsset.fetchAssets(with: options)
        return array(from: assets).map(\.localIdentifier)
    }

    func fetchSimilarPhotoAssets() -> PHFetchResult<PHAsset> {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: #keyPath(PHAsset.creationDate), ascending: false)]
        options.predicate = NSPredicate(
            format: "(mediaType == %d) AND ((mediaSubtype & %d) == 0)",
            PHAssetMediaType.image.rawValue,
            PHAssetMediaSubtype.photoScreenshot.rawValue
        )
        return PHAsset.fetchAssets(with: options)
    }

    func fetchSimilarPhotoAssetArray() -> [PHAsset] {
        array(from: fetchSimilarPhotoAssets())
    }

    func array(from fetchResult: PHFetchResult<PHAsset>) -> [PHAsset] {
        var result: [PHAsset] = []
        result.reserveCapacity(fetchResult.count)
        fetchResult.enumerateObjects { asset, _, _ in
            result.append(asset)
        }
        return result
    }
}
