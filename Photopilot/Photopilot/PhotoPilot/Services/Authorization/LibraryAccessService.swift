protocol LibraryAccessServicing {
    var authorizationStatus: PhotoLibraryAuthorizationStatus { get }
    func requestAuthorization() async -> PhotoLibraryAuthorizationStatus
}

struct LibraryAccessService: LibraryAccessServicing {
    private let authorizationProvider: PhotoLibraryAuthorizationProvider

    init(authorizationProvider: PhotoLibraryAuthorizationProvider) {
        self.authorizationProvider = authorizationProvider
    }

    var authorizationStatus: PhotoLibraryAuthorizationStatus {
        authorizationProvider.authorizationStatus
    }

    func requestAuthorization() async -> PhotoLibraryAuthorizationStatus {
        await authorizationProvider.requestAuthorization()
    }
}
