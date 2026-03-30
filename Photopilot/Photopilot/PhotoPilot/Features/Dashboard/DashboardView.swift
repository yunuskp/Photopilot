import SwiftUI

struct DashboardView: View {
    @State private var viewModel: DashboardViewModel

    init(viewModel: DashboardViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        FullScreenContainer {
            DashboardHeaderView()

            DashboardSummaryCard(
                summary: viewModel.summary,
                heroEyebrowText: viewModel.heroEyebrowText,
                heroSubtitleText: viewModel.heroSubtitleText,
                monthlyInsightText: viewModel.monthlyInsightText,
                heroSupportingText: viewModel.heroSupportingText,
                primaryActionTitle: viewModel.primaryActionTitle,
                primaryActionSubtitle: viewModel.primaryActionSubtitle,
                primaryActionDestination: .storageFocus,
                statusMessage: viewModel.stagedStatusMessage,
                heroStatusText: viewModel.heroStatusText,
                isLoading: viewModel.isLoading,
                isInsightLoading: viewModel.isInsightLoading,
                errorMessage: viewModel.errorMessage
            )
            .padding(.top, -4)
            .padding(.bottom, 8)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: ReviewCategoryKind.self) { kind in
            ReviewListView(
                kind: kind,
                viewModel: ReviewListViewModel(kind: kind, photoLibraryService: viewModel.makePhotoLibraryService())
            )
        }
        .task {
            viewModel.scheduleInitialLoad()
        }
        .refreshable {
            await viewModel.refresh()
        }
        .onReceive(NotificationCenter.default.publisher(for: .photoLibraryDidChange)) { _ in
            viewModel.handleLibraryChange()
        }
    }

}
