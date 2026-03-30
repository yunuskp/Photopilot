import SwiftUI

struct MainTabView: View {
    @State private var selection: Tab = .home

    private let dashboardViewModel: DashboardViewModel
    private let videoReviewViewModel: ReviewListViewModel
    private let screenshotReviewViewModel: ReviewListViewModel
    private let similarReviewViewModel: ReviewListViewModel
    private let settingsViewModel: SettingsViewModel

    init(
        dashboardViewModel: DashboardViewModel,
        videoReviewViewModel: ReviewListViewModel,
        screenshotReviewViewModel: ReviewListViewModel,
        similarReviewViewModel: ReviewListViewModel,
        settingsViewModel: SettingsViewModel
    ) {
        self.dashboardViewModel = dashboardViewModel
        self.videoReviewViewModel = videoReviewViewModel
        self.screenshotReviewViewModel = screenshotReviewViewModel
        self.similarReviewViewModel = similarReviewViewModel
        self.settingsViewModel = settingsViewModel
    }

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack {
                DashboardView(viewModel: dashboardViewModel)
            }
            .tabItem {
                Label("Ana ekran", systemImage: "house.fill")
            }
            .tag(Tab.home)

            NavigationStack {
                ReviewListView(kind: .largeVideos, viewModel: videoReviewViewModel)
            }
            .tabItem {
                Label("Video", systemImage: "video.fill")
            }
            .tag(Tab.video)

            NavigationStack {
                ReviewListView(kind: .screenshots, viewModel: screenshotReviewViewModel)
            }
            .tabItem {
                Label("Screenshot", systemImage: "camera.viewfinder")
            }
            .tag(Tab.screenshot)

            NavigationStack {
                ReviewListView(kind: .similar, viewModel: similarReviewViewModel)
            }
            .tabItem {
                Label("Similar", systemImage: "square.stack.3d.up.fill")
            }
            .tag(Tab.similar)

            NavigationStack {
                SettingsView(viewModel: settingsViewModel)
            }
            .tabItem {
                Label("Ayarlar", systemImage: "gearshape.fill")
            }
            .tag(Tab.settings)
        }
    }
}

private extension MainTabView {
    enum Tab: Hashable {
        case home
        case video
        case screenshot
        case similar
        case settings
    }
}
