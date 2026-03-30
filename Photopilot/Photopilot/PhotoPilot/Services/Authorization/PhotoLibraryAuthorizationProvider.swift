import Photos

struct PhotoLibraryAuthorizationProvider {
    var authorizationStatus: PhotoLibraryAuthorizationStatus {
        PhotoLibraryAuthorizationStatus(photoKitStatus: PHPhotoLibrary.authorizationStatus(for: .readWrite))
    }

    func requestAuthorization() async -> PhotoLibraryAuthorizationStatus {
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        return PhotoLibraryAuthorizationStatus(photoKitStatus: status)
    }
}
