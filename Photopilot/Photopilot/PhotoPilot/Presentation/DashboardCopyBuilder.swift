import Foundation

struct DashboardCopyBuilder {
    let summary: MediaSummary
    let similarDiagnostics: SimilarAnalysisDiagnostics?

    private var similarStatusText: String? {
        guard summary.similarCount == 0, let similarDiagnostics else { return nil }

        switch similarDiagnostics.outcome {
        case .insufficientUsableCandidates:
            return "Similar is still waiting on enough usable recent previews."
        case .noStrongMatches:
            return "Similar finished this recent photo range with no strong matches."
        case .groupsFound, .noEligibleCandidates:
            return nil
        }
    }

    private var similarSupportingText: String? {
        guard summary.similarCount == 0, let similarDiagnostics else { return nil }
        guard similarDiagnostics.outcome == .insufficientUsableCandidates else { return nil }
        return "Recent non-screenshot photos may not all be available on device yet."
    }

    private var similarShouldOverrideZeroState: Bool {
        summary.similarCount == 0 && similarDiagnostics != nil
    }

    var heroEyebrowText: String {
        "Library overview"
    }

    var heroSubtitleText: String {
        summary.totalItemCount == 0
            ? "PhotoPilot will surface your next cleanup opportunities here."
            : "Your library is ready for a lighter, more focused review."
    }

    var monthlyInsightText: String? {
        let priorities = [
            summary.monthlyScreenshotCount > 0 ? "\(summary.monthlyScreenshotCount) new screenshots" : nil,
            summary.monthlyLargeVideoCount > 0 ? "\(summary.monthlyLargeVideoCount) large videos" : nil,
            summary.monthlySimilarCount > 0 ? "\(summary.monthlySimilarCount) similar shots" : nil
        ].compactMap { $0 }

        guard let lead = priorities.first else { return nil }
        return "This month: \(lead)"
    }

    var storageValueText: String? {
        guard let sizeText = summary.estimatedReclaimableSizeText else { return nil }
        return "Free up \(sizeText)"
    }

    var bestPlaceToStartText: String? {
        guard let bestCategory = summary.bestCategoryToStart else { return nil }
        return "Best place to start: \(dashboardLabel(for: bestCategory))"
    }

    var topOpportunitiesText: String? {
        guard let topKind = summary.topOpportunityKinds.first else { return nil }
        return "Top opportunity: \(dashboardLabel(for: topKind))"
    }

    var primaryActionTitle: String {
        storageValueText ?? "Free Up Space"
    }

    var primaryActionSubtitle: String {
        bestPlaceToStartText
        ?? topOpportunitiesText
        ?? "Start with PhotoPilot’s highest-impact cleanup picks."
    }

    var heroSupportingText: String? {
        guard similarShouldOverrideZeroState else { return nil }
        return similarSupportingText
    }

    var heroStatusText: String? {
        if similarShouldOverrideZeroState, let similarStatusText {
            return similarStatusText
        }

        if primaryActionSubtitle == bestPlaceToStartText {
            return topOpportunitiesText ?? monthlyInsightText
        }

        if primaryActionSubtitle == topOpportunitiesText {
            return monthlyInsightText
        }

        return nil
    }

    var loadErrorMessage: String {
        "Unable to load your library right now."
    }

    private func dashboardLabel(for kind: ReviewCategoryKind) -> String {
        switch kind {
        case .screenshots:
            return "Screenshots"
        case .largeVideos:
            return "Videos"
        case .similar:
            return "Similar"
        case .storageFocus:
            return "Free Up Space"
        }
    }
}
