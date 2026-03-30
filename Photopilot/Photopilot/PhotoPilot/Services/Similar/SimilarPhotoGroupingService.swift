import Foundation
import Photos

final class SimilarPhotoGroupingService {
    private let minimumSimilarGroupCount = 2
    private let maximumSimilarGroups = 50
    let maximumSimilarCandidates = 450
    private let similarGroupTimeFormatter: Date.FormatStyle = .dateTime.month(.abbreviated).day().hour().minute()

    private let assetFetcher: PhotoLibraryAssetFetcher
    private let similarPhotoAnalyzer: SimilarPhotoAnalyzer
    private let fallbackGrouping: SimilarFallbackGrouping
    private let persistentCache: SimilarGroupsCache
    private let recommendationEngine = SimilarGroupRecommendationEngine()

    private var cacheByMode: [SimilarScanMode: SimilarGroupsCache.Entry] = [:]
    private var candidateAssetsCache: [PHAsset]?
    private var candidateAssetsSignature: String?
    private var candidateAssetsStartIndex = 0
    private var latestDiagnosticsByMode: [SimilarScanMode: SimilarAnalysisDiagnostics] = [:]
    private var latestScanMode: SimilarScanMode = .fastLocal

    init(
        assetFetcher: PhotoLibraryAssetFetcher,
        similarPhotoAnalyzer: SimilarPhotoAnalyzer = SimilarPhotoAnalyzer(),
        fallbackGrouping: SimilarFallbackGrouping = SimilarFallbackGrouping(),
        persistentCache: SimilarGroupsCache = SimilarGroupsCache()
    ) {
        self.assetFetcher = assetFetcher
        self.similarPhotoAnalyzer = similarPhotoAnalyzer
        self.fallbackGrouping = fallbackGrouping
        self.persistentCache = persistentCache
    }

    var previewLocalIdentifier: String? {
        cacheByMode[latestScanMode]?.groups.first?.localIdentifiers.first
    }

    func invalidateCache() {
        cacheByMode = [:]
        candidateAssetsCache = nil
        candidateAssetsSignature = nil
        candidateAssetsStartIndex = 0
        latestDiagnosticsByMode = [:]
        latestScanMode = .fastLocal
        persistentCache.clear()
    }

    func advanceToNextCandidateBatch() {
        let eligibleCount = assetFetcher.fetchSimilarPhotoAssets().count
        let nextStartIndex = candidateAssetsStartIndex + maximumSimilarCandidates
        guard nextStartIndex < eligibleCount else { return }

        cacheByMode = [:]
        candidateAssetsCache = nil
        candidateAssetsSignature = nil
        candidateAssetsStartIndex = nextStartIndex
        latestDiagnosticsByMode = [:]
        latestScanMode = .fastLocal
    }

    func hasOlderCandidateBatch() -> Bool {
        let eligibleCount = assetFetcher.fetchSimilarPhotoAssets().count
        return (candidateAssetsStartIndex + maximumSimilarCandidates) < eligibleCount
    }

    func resetToMostRecentCandidateBatch() {
        guard candidateAssetsStartIndex != 0 else { return }
        cacheByMode = [:]
        candidateAssetsCache = nil
        candidateAssetsSignature = nil
        candidateAssetsStartIndex = 0
        latestDiagnosticsByMode = [:]
        latestScanMode = .fastLocal
    }

    func scanOlderPhotoGroups(reviewItemFactory: ReviewItemFactory) async throws -> [SimilarPhotoGroup] {
        advanceToNextCandidateBatch()
        return try await loadSimilarPhotoGroups(forceRefresh: true, scanMode: .fastLocal, reviewItemFactory: reviewItemFactory)
    }

    func resetAndLoadMostRecentPhotoGroups(reviewItemFactory: ReviewItemFactory) async throws -> [SimilarPhotoGroup] {
        resetToMostRecentCandidateBatch()
        return try await loadSimilarPhotoGroups(forceRefresh: true, scanMode: .fastLocal, reviewItemFactory: reviewItemFactory)
    }

    func isUsingMostRecentCandidateBatch() -> Bool {
        candidateAssetsStartIndex == 0
    }

    func analysisScope(scanMode: SimilarScanMode? = nil) -> SimilarAnalysisScope {
        let resolvedScanMode = scanMode ?? latestScanMode
        let eligibleAssets = assetFetcher.fetchSimilarPhotoAssets()
        let candidateAssets = candidateAssets(forceRefresh: false)
        return SimilarAnalysisScope(
            libraryTotalItemCount: PHAsset.fetchAssets(with: nil).count,
            totalEligiblePhotoCount: eligibleAssets.count,
            analyzedPhotoCount: candidateAssets.count,
            candidateLimit: maximumSimilarCandidates,
            analyzedPhotoStartIndex: candidateAssetsStartIndex,
            scanMode: resolvedScanMode
        )
    }

    func latestAnalysisDiagnostics(scanMode: SimilarScanMode? = nil) -> SimilarAnalysisDiagnostics {
        latestDiagnosticsByMode[scanMode ?? latestScanMode] ?? .empty
    }

    func latestScanModeUsed() -> SimilarScanMode {
        latestScanMode
    }

    func loadSimilarPhotoGroups(
        forceRefresh: Bool,
        scanMode: SimilarScanMode = .fastLocal,
        reviewItemFactory: ReviewItemFactory
    ) async throws -> [SimilarPhotoGroup] {
        let assets = candidateAssets(forceRefresh: forceRefresh)
        let signature = signature(for: assets)
        let startTime = Date()

        if !forceRefresh {
            if let cache = cacheByMode[scanMode], cache.signature == signature, cache.batchStartIndex == candidateAssetsStartIndex {
                applyCachedDiagnostics(from: cache, scanMode: scanMode)
                let groups = restoreGroups(from: cache, reviewItemFactory: reviewItemFactory)
                instrument(startTime: startTime, candidateCount: assets.count, cacheHit: true, groupsReturned: groups.count, scanMode: scanMode)
                return groups
            }

            if let persistedEntry = persistentCache.loadEntry(signature: signature, batchStartIndex: candidateAssetsStartIndex, scanMode: scanMode) {
                cacheByMode[scanMode] = persistedEntry
                applyCachedDiagnostics(from: persistedEntry, scanMode: scanMode)
                let groups = restoreGroups(from: persistedEntry, reviewItemFactory: reviewItemFactory)
                instrument(startTime: startTime, candidateCount: assets.count, cacheHit: true, groupsReturned: groups.count, scanMode: scanMode)
                return groups
            }
        }

        let (groups, diagnostics) = await buildSimilarPhotoGroups(from: assets, scanMode: scanMode, reviewItemFactory: reviewItemFactory)
        latestDiagnosticsByMode[scanMode] = diagnostics
        latestScanMode = scanMode

        let entry = SimilarGroupsCache.Entry(
            signature: signature,
            batchStartIndex: candidateAssetsStartIndex,
            analyzedAssetCount: assets.count,
            createdAt: Date(),
            scanMode: scanMode,
            groups: groups.map(makePayload(from:)),
            analyzerBucketCount: diagnostics.groupCount,
            analyzerLargestBucketSize: groups.map { $0.items.count }.max() ?? 0,
            analyzerAnalyzedCount: diagnostics.usableCandidateCount,
            analyzerFallbackUsed: diagnostics.fallbackRan,
            diagnostics: diagnostics
        )
        cacheByMode[scanMode] = entry
        persistentCache.saveEntry(entry)

        instrument(startTime: startTime, candidateCount: assets.count, cacheHit: false, groupsReturned: groups.count, scanMode: scanMode)
        return groups
    }

    private func applyCachedDiagnostics(from entry: SimilarGroupsCache.Entry, scanMode: SimilarScanMode) {
        latestDiagnosticsByMode[scanMode] = entry.diagnostics
        latestScanMode = scanMode
        similarPhotoAnalyzer.updateSummary(
            totalAssets: entry.analyzedAssetCount,
            requestedAssets: entry.diagnostics.requestedCandidateCount,
            analyzedAssets: entry.diagnostics.usableCandidateCount,
            groupCount: entry.diagnostics.groupCount,
            diagnostics: entry.diagnostics
        )
    }

    private func instrument(startTime: Date, candidateCount: Int, cacheHit: Bool, groupsReturned: Int, scanMode: SimilarScanMode) {
        SimilarAnalysisInstrumentation(
            candidateCount: candidateCount,
            duration: Date().timeIntervalSince(startTime),
            cacheHit: cacheHit,
            groupsReturned: groupsReturned,
            batchStartIndex: candidateAssetsStartIndex,
            diagnostics: latestDiagnosticsByMode[scanMode]
        ).log()
    }

    private func candidateAssets(forceRefresh: Bool) -> [PHAsset] {
        if !forceRefresh, let candidateAssetsCache {
            return candidateAssetsCache
        }

        let assets = Array(
            assetFetcher.fetchSimilarPhotoAssetArray()
                .dropFirst(candidateAssetsStartIndex)
                .prefix(maximumSimilarCandidates)
        )
        candidateAssetsCache = assets
        candidateAssetsSignature = SimilarGroupsCache.signature(for: assets)
        return assets
    }

    private func signature(for assets: [PHAsset]) -> String {
        if let candidateAssetsCache,
           let candidateAssetsSignature,
           candidateAssetsCache.map(\.localIdentifier) == assets.map(\.localIdentifier) {
            return candidateAssetsSignature
        }

        let signature = SimilarGroupsCache.signature(for: assets)
        candidateAssetsSignature = signature
        return signature
    }

    private func buildSimilarPhotoGroups(from assets: [PHAsset], scanMode: SimilarScanMode, reviewItemFactory: ReviewItemFactory) async -> ([SimilarPhotoGroup], SimilarAnalysisDiagnostics) {
        guard !assets.isEmpty else {
            let diagnostics = SimilarAnalysisDiagnostics.make(
                requestedCandidateCount: 0,
                usableCandidateCount: 0,
                extractionDiagnostics: .zero,
                fallbackRan: false,
                fallbackUsableCandidateCount: 0,
                groupCount: 0,
                scanMode: scanMode
            )
            return ([], diagnostics)
        }

        let primaryGroupedAssets = await similarPhotoAnalyzer.buildGroups(from: assets, scanMode: scanMode)
        if !primaryGroupedAssets.isEmpty {
            let groups = primaryGroupedAssets
                .prefix(maximumSimilarGroups)
                .enumerated()
                .compactMap { index, assets in
                    makeSimilarGroup(from: assets, index: index, reviewItemFactory: reviewItemFactory)
                }
            return (groups, similarPhotoAnalyzer.lastDiagnostics)
        }

        let fallbackResult = await fallbackGrouping.buildGroups(from: assets, analyzer: similarPhotoAnalyzer, scanMode: scanMode)
        let groups = fallbackResult.groups
            .prefix(maximumSimilarGroups)
            .enumerated()
            .compactMap { index, assets in
                makeSimilarGroup(from: assets, index: index, reviewItemFactory: reviewItemFactory)
            }

        let primaryDiagnostics = similarPhotoAnalyzer.lastDiagnostics
        let diagnostics = SimilarAnalysisDiagnostics.make(
            requestedCandidateCount: max(primaryDiagnostics.requestedCandidateCount, assets.count),
            usableCandidateCount: primaryDiagnostics.usableCandidateCount,
            extractionDiagnostics: SimilarFeatureExtractionDiagnostics(
                imageRequestFailureCount: primaryDiagnostics.imageRequestFailureCount,
                nilImageCount: primaryDiagnostics.nilImageCount,
                visionFailureCount: primaryDiagnostics.visionFailureCount
            ),
            fallbackRan: true,
            fallbackUsableCandidateCount: fallbackResult.diagnostics.fallbackUsableCandidateCount,
            groupCount: groups.count,
            scanMode: scanMode
        )
        similarPhotoAnalyzer.updateSummary(
            totalAssets: assets.count,
            requestedAssets: diagnostics.requestedCandidateCount,
            analyzedAssets: diagnostics.usableCandidateCount,
            groupCount: diagnostics.groupCount,
            diagnostics: diagnostics
        )
        return (groups, diagnostics)
    }

    private func restoreGroups(from entry: SimilarGroupsCache.Entry, reviewItemFactory: ReviewItemFactory) -> [SimilarPhotoGroup] {
        let assets = candidateAssets(forceRefresh: false)
        let assetsByIdentifier = Dictionary(uniqueKeysWithValues: assets.map { ($0.localIdentifier, $0) })
        let metadataByIdentifier = similarPhotoAnalyzer.metadataSnapshots(for: assets)

        return entry.groups.compactMap { payload in
            let assets = payload.localIdentifiers.compactMap { assetsByIdentifier[$0] }
            guard assets.count >= minimumSimilarGroupCount else { return nil }

            let recommendation = payload.recommendation
            let items = assets.map { asset in
                reviewItemFactory.makeReviewItem(
                    from: asset,
                    kind: .similar,
                    metadata: metadataByIdentifier[asset.localIdentifier],
                    similarRecommendation: recommendation?.recommendationsByIdentifier[asset.localIdentifier],
                    preferredSimilarKeepIdentifier: recommendation?.preferredKeepLocalIdentifier,
                    groupTitle: payload.title,
                    source: .similar(groupSize: assets.count)
                )
            }

            return SimilarPhotoGroup(
                id: items[0].id,
                title: payload.title,
                subtitle: payload.subtitle,
                items: items,
                recommendation: recommendation?.groupRecommendation
            )
        }
    }

    private func makePayload(from group: SimilarPhotoGroup) -> SimilarGroupsCache.GroupPayload {
        SimilarGroupsCache.GroupPayload(
            title: group.title,
            subtitle: group.subtitle,
            localIdentifiers: group.items.map(\.localIdentifier),
            recommendation: SimilarGroupRecommendationDecision(
                preferredKeepLocalIdentifier: group.preferredKeepLocalIdentifier,
                recommendationsByIdentifier: Dictionary(uniqueKeysWithValues: group.items.compactMap { item in
                    guard let recommendation = item.similarRecommendation else { return nil }
                    return (item.localIdentifier, recommendation)
                })
            )
        )
    }

    private func makeSimilarGroup(from assets: [PHAsset], index: Int, reviewItemFactory: ReviewItemFactory) -> SimilarPhotoGroup? {
        guard assets.count >= minimumSimilarGroupCount else { return nil }

        let metadataByIdentifier = similarPhotoAnalyzer.metadataSnapshots(for: assets)
        let recommendationDecision = recommendationEngine.recommendGroup(using: metadataByIdentifier)
        let createdAt = metadataByIdentifier[assets[0].localIdentifier]?.creationDate
        let title = createdAt == nil ? "Similar set \(index + 1)" : "Moment \(index + 1)"
        let reviewItems = assets.map { asset in
            reviewItemFactory.makeReviewItem(
                from: asset,
                kind: .similar,
                metadata: metadataByIdentifier[asset.localIdentifier],
                similarRecommendation: recommendationDecision.recommendationsByIdentifier[asset.localIdentifier],
                preferredSimilarKeepIdentifier: recommendationDecision.preferredKeepLocalIdentifier,
                groupTitle: title,
                source: .similar(groupSize: assets.count)
            )
        }
        let subtitle = makeSimilarGroupSubtitle(for: reviewItems.count, createdAt: createdAt)

        return SimilarPhotoGroup(
            id: reviewItems[0].id,
            title: title,
            subtitle: subtitle,
            items: reviewItems,
            recommendation: recommendationDecision.groupRecommendation
        )
    }

    private func makeSimilarGroupSubtitle(for count: Int, createdAt: Date?) -> String {
        let countText = "\(count) photos"
        if let createdAt {
            return "\(countText) • \(createdAt.formatted(similarGroupTimeFormatter))"
        }
        return countText
    }
}
