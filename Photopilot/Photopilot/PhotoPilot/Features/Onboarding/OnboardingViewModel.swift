import Foundation
import Observation

@MainActor
@Observable
final class OnboardingViewModel {
    private let photoLibraryService: PhotoLibraryServicing
    private let onAuthorized: () -> Void

    var authorizationStatus: PhotoLibraryAuthorizationStatus
    var isRequestingAccess = false

    init(
        photoLibraryService: PhotoLibraryServicing,
        initialStatus: PhotoLibraryAuthorizationStatus,
        onAuthorized: @escaping () -> Void
    ) {
        self.photoLibraryService = photoLibraryService
        self.authorizationStatus = initialStatus
        self.onAuthorized = onAuthorized
    }

    func requestAccess() async {
        guard !isRequestingAccess else { return }

        isRequestingAccess = true
        let status = await photoLibraryService.requestAuthorization()
        authorizationStatus = status
        isRequestingAccess = false

        if status.allowsLibraryAccess {
            onAuthorized()
        }
    }
}
