import Photos

enum PhotoLibraryAuthorizationStatus: Equatable {
    case notDetermined
    case denied
    case limited
    case authorized

    init(photoKitStatus: PHAuthorizationStatus) {
        switch photoKitStatus {
        case .notDetermined:
            self = .notDetermined
        case .restricted, .denied:
            self = .denied
        case .limited:
            self = .limited
        case .authorized:
            self = .authorized
        @unknown default:
            self = .denied
        }
    }

    var allowsLibraryAccess: Bool {
        switch self {
        case .limited, .authorized:
            return true
        case .notDetermined, .denied:
            return false
        }
    }
}
