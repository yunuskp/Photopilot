import Foundation
import Observation

@MainActor
@Observable
final class SettingsViewModel {
    private let photoLibraryService: PhotoLibraryServicing

    var authorizationStatus: PhotoLibraryAuthorizationStatus
    var similarAnalysisScope: SimilarAnalysisScope?
    var similarDiagnostics: SimilarAnalysisDiagnostics?
    var extendedSimilarAnalysisScope: SimilarAnalysisScope?
    var extendedSimilarDiagnostics: SimilarAnalysisDiagnostics?
    var lastSimilarScanMode: SimilarScanMode = .fastLocal
    private var similarScopeState = AsyncViewState()
    var statusMessage: String?
    var isRunningExtendedSimilarScan = false

    var isSimilarAnalysisDegraded: Bool {
        similarDiagnostics?.isDegradedOrInconclusive == true
    }

    var similarDiagnosticStatusText: String? {
        guard let similarDiagnostics else { return nil }
        switch similarDiagnostics.outcome {
        case .insufficientUsableCandidates:
            return "Similar is waiting on more usable local previews."
        case .noStrongMatches:
            return "Similar finished this range with no strong matches."
        case .groupsFound, .noEligibleCandidates:
            return nil
        }
    }

    var isRefreshingScope: Bool {
        similarScopeState.isLoading
    }

    init(photoLibraryService: PhotoLibraryServicing) {
        self.photoLibraryService = photoLibraryService
        self.authorizationStatus = photoLibraryService.authorizationStatus
    }

    private var copy: SettingsCopyBuilder {
        SettingsCopyBuilder(
            authorizationStatus: authorizationStatus,
            similarAnalysisScope: similarAnalysisScope,
            similarDiagnostics: similarDiagnostics,
            extendedSimilarAnalysisScope: extendedSimilarAnalysisScope,
            extendedSimilarDiagnostics: extendedSimilarDiagnostics,
            lastSimilarScanMode: lastSimilarScanMode
        )
    }

    var authorizationTitle: String {
        copy.authorization.title
    }

    var authorizationMessage: String {
        copy.authorization.message
    }

    var authorizationButtonTitle: String {
        copy.authorization.buttonTitle
    }

    var similarScopeTitle: String {
        copy.similarScope.title
    }

    var similarScopeMessage: String {
        copy.similarScope.message
    }

    var similarScopeFootnote: String? {
        copy.similarScope.footnote
    }

    var deepScanTitle: String {
        copy.deepScan.title
    }

    var deepScanMessage: String {
        copy.deepScan.message
    }

    var deepScanFootnote: String? {
        copy.deepScan.footnote
    }

    var deepScanButtonTitle: String {
        copy.deepScan.buttonTitle
    }

    func load() async {
        authorizationStatus = photoLibraryService.authorizationStatus
        await refreshSimilarAnalysisScope()
    }

    func requestOrRefreshAccess() async {
        statusMessage = nil
        let status = await photoLibraryService.requestAuthorization()
        authorizationStatus = status
        await refreshSimilarAnalysisScope()

        statusMessage = copy.accessStatusMessage(for: status)
    }

    func clearSimilarCache() async {
        photoLibraryService.invalidateSimilarPhotoGroupsCache()
        lastSimilarScanMode = .fastLocal
        extendedSimilarAnalysisScope = nil
        extendedSimilarDiagnostics = nil
        statusMessage = copy.clearedSimilarCacheMessage
        await refreshSimilarAnalysisScope()
    }

    func runExtendedSimilarScan() async {
        guard !isRunningExtendedSimilarScan else { return }
        isRunningExtendedSimilarScan = true
        statusMessage = nil
        defer { isRunningExtendedSimilarScan = false }

        do {
            _ = try await photoLibraryService.loadExtendedSimilarPhotoGroups(forceRefresh: true)
            extendedSimilarAnalysisScope = try await photoLibraryService.loadExtendedSimilarAnalysisScope()
            extendedSimilarDiagnostics = try await photoLibraryService.loadExtendedSimilarAnalysisDiagnostics()
            lastSimilarScanMode = .extendedCloudPreview
            similarScopeState.clearError()
            statusMessage = "Deeper Similar scan finished. Latest Similar result now reflects cloud-backed preview recovery when available."
        } catch {
            statusMessage = "Unable to run the deeper Similar scan right now."
        }
    }

    func refreshSimilarAnalysisScope() async {
        guard similarScopeState.beginLoading(clearError: false) else { return }
        defer { similarScopeState.finishLoading() }

        do {
            similarAnalysisScope = try await photoLibraryService.loadSimilarAnalysisScope()
            similarDiagnostics = try await photoLibraryService.loadSimilarAnalysisDiagnostics()
            extendedSimilarAnalysisScope = try await photoLibraryService.loadExtendedSimilarAnalysisScope()
            extendedSimilarDiagnostics = try await photoLibraryService.loadExtendedSimilarAnalysisDiagnostics()
            lastSimilarScanMode = try await photoLibraryService.loadLastSimilarScanMode()
            similarScopeState.clearError()
        } catch {
            similarAnalysisScope = nil
            similarDiagnostics = nil
            if lastSimilarScanMode != .extendedCloudPreview {
                extendedSimilarAnalysisScope = nil
                extendedSimilarDiagnostics = nil
            }
            similarScopeState.fail(with: error.localizedDescription)
        }
    }
}
