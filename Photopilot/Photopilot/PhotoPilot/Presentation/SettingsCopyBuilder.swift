import Foundation

struct SettingsAuthorizationCopy {
    let title: String
    let message: String
    let buttonTitle: String
}

struct SimilarScopeCopy {
    let title: String
    let message: String
    let footnote: String?
}

struct SimilarDeepScanCopy {
    let title: String
    let message: String
    let footnote: String?
    let buttonTitle: String
}

struct SettingsCopyBuilder {
    let authorizationStatus: PhotoLibraryAuthorizationStatus
    let similarAnalysisScope: SimilarAnalysisScope?
    let similarDiagnostics: SimilarAnalysisDiagnostics?
    let extendedSimilarAnalysisScope: SimilarAnalysisScope?
    let extendedSimilarDiagnostics: SimilarAnalysisDiagnostics?
    let lastSimilarScanMode: SimilarScanMode

    private func diagnosticsMessage(for diagnostics: SimilarAnalysisDiagnostics?) -> String? {
        guard let diagnostics else { return nil }

        switch diagnostics.outcome {
        case .groupsFound:
            return "\(diagnostics.scanMode.title) found \(diagnostics.groupCount.formatted()) group\(diagnostics.groupCount == 1 ? "" : "s") from the current photo range."
        case .noStrongMatches:
            return "\(diagnostics.scanMode.title) finished this photo range and did not find a strong enough match to show."
        case .insufficientUsableCandidates:
            let previewText = diagnostics.scanMode == .extendedCloudPreview ? "device or cloud" : "local"
            return "\(diagnostics.scanMode.title) could only compare \(diagnostics.usableCandidateCount.formatted()) of \(diagnostics.requestedCandidateCount.formatted()) recent candidates because enough usable \(previewText) previews were not ready yet."
        case .noEligibleCandidates:
            return "Similar did not have eligible recent non-screenshot photos ready to analyze yet."
        }
    }

    private func diagnosticsFootnote(for diagnostics: SimilarAnalysisDiagnostics?) -> String? {
        guard let diagnostics else { return nil }
        guard diagnostics.outcome == .insufficientUsableCandidates else { return nil }

        let unavailableCount = diagnostics.unavailablePreviewCount
        if unavailableCount > 0 {
            if diagnostics.scanMode == .extendedCloudPreview {
                return "This often means some photos are still unavailable even after allowing cloud-backed previews. Unavailable previews in this pass: \(unavailableCount.formatted())."
            }
            return "This often happens when recent photos are iCloud-only, not downloaded yet, or your Photos access is limited. Unavailable previews in this pass: \(unavailableCount.formatted())."
        }

        return diagnostics.scanMode == .extendedCloudPreview
            ? "Some recent photos were still not fully available for deeper Similar comparison yet."
            : "This often happens when recent photos are not fully available for on-device comparison yet."
    }

    var authorization: SettingsAuthorizationCopy {
        switch authorizationStatus {
        case .authorized:
            return SettingsAuthorizationCopy(
                title: "Full Photos access",
                message: "PhotoPilot can review your full permitted library on device.",
                buttonTitle: "Refresh access"
            )
        case .limited:
            return SettingsAuthorizationCopy(
                title: "Limited Photos access",
                message: "PhotoPilot only sees the items you allowed in Photos access settings.",
                buttonTitle: "Refresh access"
            )
        case .denied:
            return SettingsAuthorizationCopy(
                title: "Photos access denied",
                message: "PhotoPilot cannot review your library until Photos access is granted again.",
                buttonTitle: "Grant access"
            )
        case .notDetermined:
            return SettingsAuthorizationCopy(
                title: "Photos access not set",
                message: "Grant Photos access to start reviewing screenshots, videos, and similar photos.",
                buttonTitle: "Grant access"
            )
        }
    }

    var similarScope: SimilarScopeCopy {
        guard let similarAnalysisScope else {
            return SimilarScopeCopy(
                title: "Similar analysis scope unavailable",
                message: "Open this screen after library access is available to see how Similar currently scopes analysis.",
                footnote: diagnosticsMessage(for: similarDiagnostics)
            )
        }

        let title: String
        if let similarDiagnostics, similarDiagnostics.outcome == .insufficientUsableCandidates {
            title = "Fast Similar scan needs more usable previews"
        } else {
            title = "Fast Similar scan reviews the most recent \(similarAnalysisScope.analyzedPhotoCount.formatted()) eligible photos"
        }

        let message = diagnosticsMessage(for: similarDiagnostics)
            ?? "Fast Similar stays local-first. Library total: \(similarAnalysisScope.libraryTotalItemCount.formatted()) items • Eligible non-screenshot photos: \(similarAnalysisScope.totalEligiblePhotoCount.formatted())"

        let scopeFootnote: String?
        if similarAnalysisScope.totalEligiblePhotoCount > similarAnalysisScope.analyzedPhotoCount {
            scopeFootnote = "Only the most recent \(similarAnalysisScope.analyzedPhotoCount.formatted()) eligible photos are analyzed in the fast Similar pass right now."
        } else {
            scopeFootnote = nil
        }

        let footnote = [scopeFootnote, diagnosticsFootnote(for: similarDiagnostics)]
            .compactMap { $0 }
            .joined(separator: " ")

        return SimilarScopeCopy(
            title: title,
            message: message,
            footnote: footnote.isEmpty ? nil : footnote
        )
    }

    var deepScan: SimilarDeepScanCopy {
        let title: String
        if lastSimilarScanMode == .extendedCloudPreview {
            title = "Latest Similar result came from the deeper scan"
        } else {
            title = "Run a deeper Similar scan"
        }

        let message = diagnosticsMessage(for: extendedSimilarDiagnostics)
            ?? "This manual pass keeps normal Similar fast, but can allow cloud-backed previews for Similar analysis when local previews are missing."

        let scopeFootnote: String?
        if let extendedSimilarAnalysisScope {
            scopeFootnote = "Deeper scan checks the same \(extendedSimilarAnalysisScope.analyzedPhotoCount.formatted())-photo window, but may recover more usable candidates when some items are only in iCloud."
        } else {
            scopeFootnote = nil
        }

        let footnote = [scopeFootnote, diagnosticsFootnote(for: extendedSimilarDiagnostics)]
            .compactMap { $0 }
            .joined(separator: " ")

        return SimilarDeepScanCopy(
            title: title,
            message: message,
            footnote: footnote.isEmpty ? nil : footnote,
            buttonTitle: lastSimilarScanMode == .extendedCloudPreview ? "Run deeper scan again" : "Run deeper scan"
        )
    }

    func accessStatusMessage(for status: PhotoLibraryAuthorizationStatus) -> String? {
        switch status {
        case .authorized:
            return "Full Photos access is active."
        case .limited:
            return "Limited Photos access is active."
        case .denied:
            return "Photos access is still denied."
        case .notDetermined:
            return nil
        }
    }

    var clearedSimilarCacheMessage: String {
        "Similar cache cleared. Both fast and deeper Similar scans will recalculate on next load."
    }
}
