import SwiftUI

@main
struct PhotoPilotApp: App {
    private let photoLibraryService = PhotoLibraryService()

    var body: some Scene {
        WindowGroup {
            RootView(viewModel: RootViewModel(photoLibraryService: photoLibraryService))
        }
    }
}
