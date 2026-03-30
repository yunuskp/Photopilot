import SwiftUI

struct RootView: View {
    @State private var viewModel: RootViewModel
    @State private var hasTriggeredLaunchRecovery = false

    init(viewModel: RootViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            switch viewModel.destination {
            case .loading:
                NavigationStack {
                    launchLoadingView
                }
            case .onboarding:
                NavigationStack {
                    OnboardingView(viewModel: viewModel.makeOnboardingViewModel())
                }
            case .dashboard:
                MainTabView(
                    dashboardViewModel: viewModel.makeDashboardViewModel(),
                    videoReviewViewModel: viewModel.makeReviewListViewModel(for: .largeVideos),
                    screenshotReviewViewModel: viewModel.makeReviewListViewModel(for: .screenshots),
                    similarReviewViewModel: viewModel.makeReviewListViewModel(for: .similar),
                    settingsViewModel: viewModel.makeSettingsViewModel()
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .task {
            viewModel.load()
        }
        .task(id: viewModel.destination) {
            hasTriggeredLaunchRecovery = false
        }
        .task {
            try? await Task.sleep(for: .seconds(1.5))
            guard viewModel.destination == .loading, !hasTriggeredLaunchRecovery else { return }
            hasTriggeredLaunchRecovery = true
            viewModel.recoverFromLaunchStall()
        }
        .id(viewModel.navigationRootID)
    }

    private var launchLoadingView: some View {
        ZStack {
            Color(uiColor: .systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 14) {
                ProgressView()
                    .controlSize(.large)

                Text("Opening PhotoPilot…")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
