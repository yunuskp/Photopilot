protocol LibrarySummaryServicing {
    func loadSummary(forceRefresh: Bool) async throws -> MediaSummary
    func loadSummaryStages(
        forceRefresh: Bool,
        onFastSummary: @MainActor @escaping (MediaSummary) -> Void
    ) async throws -> MediaSummary
}

struct LibrarySummaryService: LibrarySummaryServicing {
    private let summaryBuilder: MediaSummaryBuilder

    init(summaryBuilder: MediaSummaryBuilder) {
        self.summaryBuilder = summaryBuilder
    }

    func loadSummary(forceRefresh: Bool) async throws -> MediaSummary {
        try await summaryBuilder.buildSummary(forceRefresh: forceRefresh)
    }

    func loadSummaryStages(
        forceRefresh: Bool,
        onFastSummary: @MainActor @escaping (MediaSummary) -> Void
    ) async throws -> MediaSummary {
        let snapshot = summaryBuilder.makeSnapshot()
        let fastSummary = summaryBuilder.buildFastSummary(from: snapshot)
        onFastSummary(fastSummary)
        return try await summaryBuilder.buildSummary(forceRefresh: forceRefresh, snapshot: snapshot)
    }
}
