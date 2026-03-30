import Foundation
import Observation

@MainActor
@Observable
final class RootViewModel {
    private enum StartupLog {
        static func message(_ text: String) {
            #if DEBUG
            print("[RootViewModel] \(text)")
            #endif
        }
    }

    enum Destination {
        case loading
        case onboarding
        case dashboard
    }

    private let photoLibraryService: PhotoLibraryServicing

    var authorizationStatus: PhotoLibraryAuthorizationStatus
    var destination: Destination = .loading
    private(set) var navigationRootID = UUID()

    private var resolvedDestination: Destination {
        authorizationStatus.allowsLibraryAccess ? .dashboard : .onboarding
    }

    private func updateDestination(_ newDestination: Destination) {
        guard destination != newDestination else {
            StartupLog.message("Destination unchanged: \(String(describing: newDestination))")
            return
        }
        StartupLog.message("Destination changed from \(String(describing: destination)) to \(String(describing: newDestination))")
        destination = newDestination
        navigationRootID = UUID()
    }

    private func refreshNavigationRoot() {
        navigationRootID = UUID()
    }

    init(photoLibraryService: PhotoLibraryServicing) {
        self.photoLibraryService = photoLibraryService
        self.authorizationStatus = photoLibraryService.authorizationStatus
    }

    func load() {
        StartupLog.message("load() started")
        authorizationStatus = photoLibraryService.authorizationStatus
        StartupLog.message("Authorization status on launch: \(String(describing: authorizationStatus))")
        updateDestination(resolvedDestination)
        StartupLog.message("Resolved launch destination: \(String(describing: destination))")
    }

    func recoverFromLaunchStall() {
        StartupLog.message("Recovering from launch stall")
        authorizationStatus = photoLibraryService.authorizationStatus
        destination = resolvedDestination
        navigationRootID = UUID()
    }

    func refreshAuthorization() {
        let previousDestination = destination
        authorizationStatus = photoLibraryService.authorizationStatus
        let newDestination = resolvedDestination

        if previousDestination == newDestination {
            refreshNavigationRoot()
        } else {
            updateDestination(newDestination)
        }
    }

    func makeOnboardingViewModel() -> OnboardingViewModel {
        OnboardingViewModel(
            photoLibraryService: photoLibraryService,
            initialStatus: authorizationStatus,
            onAuthorized: refreshAuthorization
        )
    }

    func makeDashboardViewModel() -> DashboardViewModel {
        DashboardViewModel(photoLibraryService: photoLibraryService)
    }

    func makeReviewListViewModel(for kind: ReviewCategoryKind) -> ReviewListViewModel {
        ReviewListViewModel(kind: kind, photoLibraryService: photoLibraryService)
    }

    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(photoLibraryService: photoLibraryService)
    }
}
