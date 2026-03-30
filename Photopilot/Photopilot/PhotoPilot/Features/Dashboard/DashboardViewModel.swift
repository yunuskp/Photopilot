import Foundation
import Observation

@MainActor
@Observable
final class DashboardViewModel {
    private let photoLibraryService: PhotoLibraryServicing

    var summary = MediaSummary(
        totalItemCount: 0,
        screenshotCount: 0,
        largeVideoCount: 0,
        similarCount: 0,
        monthlyScreenshotCount: 0,
        monthlyLargeVideoCount: 0,
        monthlySimilarCount: 0,
        storageCandidateCount: 0,
        previewLocalIdentifiers: [],
        screenshotPreviewLocalIdentifier: nil,
        videoPreviewLocalIdentifier: nil,
        similarPreviewLocalIdentifier: nil,
        storagePreviewLocalIdentifier: nil,
        estimatedReclaimableByteCount: 0,
        bestCategoryToStart: nil,
        topOpportunityKinds: []
    )

    private var loadState = AsyncViewState()
    private var isLoadingInsights = false
    private var hasScheduledInitialLoad = false
    private var initialLoadTask: Task<Void, Never>?
    private var pendingRefreshTask: Task<Void, Never>?
    private(set) var similarDiagnostics: SimilarAnalysisDiagnostics?

    init(photoLibraryService: PhotoLibraryServicing) {
        self.photoLibraryService = photoLibraryService
    }

    private var copy: DashboardCopyBuilder {
        DashboardCopyBuilder(summary: summary, similarDiagnostics: similarDiagnostics)
    }

    var isLoading: Bool {
        loadState.isLoading
    }

    var isInsightLoading: Bool {
        isLoadingInsights
    }

    var errorMessage: String? {
        loadState.errorMessage
    }

    var stagedStatusMessage: String? {
        guard isInsightLoading, heroSupportingText == nil else { return nil }
        return "Refreshing insights"
    }

    var heroEyebrowText: String {
        copy.heroEyebrowText
    }

    var heroSubtitleText: String {
        copy.heroSubtitleText
    }

    var monthlyInsightText: String? {
        copy.monthlyInsightText
    }

    var storageValueText: String? {
        copy.storageValueText
    }

    var bestPlaceToStartText: String? {
        copy.bestPlaceToStartText
    }

    var topOpportunitiesText: String? {
        copy.topOpportunitiesText
    }

    var primaryActionTitle: String {
        copy.primaryActionTitle
    }

    var primaryActionSubtitle: String {
        copy.primaryActionSubtitle
    }

    var heroSupportingText: String? {
        copy.heroSupportingText
    }

    var heroStatusText: String? {
        copy.heroStatusText
    }

    var shouldShowMonthlyInsight: Bool {
        monthlyInsightText != nil
    }

    var storageFocusCategory: ReviewCategory {
        ReviewCategory(kind: .storageFocus, itemCount: summary.storageCandidateCount, previewLocalIdentifier: summary.storagePreviewLocalIdentifier)
    }

    var categories: [ReviewCategory] {
        [
            ReviewCategory(kind: .screenshots, itemCount: summary.screenshotCount, previewLocalIdentifier: summary.screenshotPreviewLocalIdentifier),
            ReviewCategory(kind: .largeVideos, itemCount: summary.largeVideoCount, previewLocalIdentifier: summary.videoPreviewLocalIdentifier),
            ReviewCategory(kind: .similar, itemCount: summary.similarCount, previewLocalIdentifier: summary.similarPreviewLocalIdentifier)
        ]
    }

    var secondaryCategories: [ReviewCategory] {
        categories
    }

    func makePhotoLibraryService() -> PhotoLibraryServicing {
        photoLibraryService
    }

    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(photoLibraryService: photoLibraryService)
    }

    func load(forceRefresh: Bool = false) async {
        guard loadState.beginLoading() else { return }
        isLoadingInsights = true
        defer {
            loadState.finishLoading()
            isLoadingInsights = false
        }

        do {
            let finalSummary = try await photoLibraryService.loadSummaryStages(forceRefresh: forceRefresh) { [weak self] fastSummary in
                guard let self else { return }
                self.summary = fastSummary
                self.loadState.clearError()
            }
            summary = finalSummary
            similarDiagnostics = try? await photoLibraryService.loadSimilarAnalysisDiagnostics()
        } catch {
            similarDiagnostics = nil
            loadState.fail(with: copy.loadErrorMessage)
        }
    }

    func refresh() async {
        await load(forceRefresh: true)
    }

    func handleLibraryChange() {
        if isLoading {
            guard pendingRefreshTask == nil else { return }
            pendingRefreshTask = Task { @MainActor in
                while self.isLoading {
                    await Task.yield()
                }
                await self.refresh()
                self.pendingRefreshTask = nil
            }
            return
        }

        guard pendingRefreshTask == nil else { return }
        pendingRefreshTask = Task { @MainActor in
            await self.refresh()
            self.pendingRefreshTask = nil
        }
    }

    func scheduleInitialLoad() {
        guard !hasScheduledInitialLoad else { return }
        hasScheduledInitialLoad = true
        initialLoadTask = Task { @MainActor in
            await Task.yield()
            await Task.yield()
            await load()
            initialLoadTask = nil
        }
    }

    func refreshIfNeeded() async {
        guard summary.totalItemCount == 0, errorMessage == nil else { return }
        await load()
    }
}
