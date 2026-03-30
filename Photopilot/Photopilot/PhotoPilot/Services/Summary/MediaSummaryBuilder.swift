import Foundation
import Photos

struct MediaSummaryBuilder {
    struct Snapshot {
        let totalItemCount: Int
        let screenshotFetchResult: PHFetchResult<PHAsset>
        let screenshotAssets: [PHAsset]
        let largeVideoCandidates: [LargeVideoCandidate]
        let now: Date
        let calendar: Calendar

        var monthlyScreenshotCount: Int {
            screenshotAssets.count {
                guard let creationDate = $0.creationDate else { return false }
                return calendar.isDate(creationDate, equalTo: now, toGranularity: .month)
            }
        }

        var monthlyLargeVideoCount: Int {
            largeVideoCandidates.count {
                guard let creationDate = $0.asset.creationDate else { return false }
                return calendar.isDate(creationDate, equalTo: now, toGranularity: .month)
            }
        }
    }

    let assetFetcher: PhotoLibraryAssetFetcher
    let similarPhotoGroupingService: SimilarPhotoGroupingService
    let largeVideoScorer: LargeVideoScorer

    func buildSimilarAnalysisScope() -> SimilarAnalysisScope {
        similarPhotoGroupingService.analysisScope()
    }

    func makeSnapshot() -> Snapshot {
        let screenshotFetchResult = assetFetcher.fetchScreenshotAssets()
        return Snapshot(
            totalItemCount: PHAsset.fetchAssets(with: nil).count,
            screenshotFetchResult: screenshotFetchResult,
            screenshotAssets: assetFetcher.array(from: screenshotFetchResult),
            largeVideoCandidates: fetchLargeVideoCandidates(),
            now: Date(),
            calendar: .current
        )
    }

    func buildFastSummary(from snapshot: Snapshot) -> MediaSummary {
        let rankedKinds = rankedOpportunityKinds(
            screenshotCount: snapshot.screenshotAssets.count,
            largeVideoCandidates: snapshot.largeVideoCandidates,
            similarGroups: [],
            storageItemCount: 0
        )

        return MediaSummary(
            totalItemCount: snapshot.totalItemCount,
            screenshotCount: snapshot.screenshotFetchResult.count,
            largeVideoCount: snapshot.largeVideoCandidates.count,
            similarCount: 0,
            monthlyScreenshotCount: snapshot.monthlyScreenshotCount,
            monthlyLargeVideoCount: snapshot.monthlyLargeVideoCount,
            monthlySimilarCount: 0,
            storageCandidateCount: 0,
            previewLocalIdentifiers: summaryPreviewLocalIdentifiers(
                screenshotAssets: snapshot.screenshotAssets,
                largeVideoCandidates: snapshot.largeVideoCandidates,
                similarGroups: []
            ),
            screenshotPreviewLocalIdentifier: snapshot.screenshotFetchResult.firstObject?.localIdentifier,
            videoPreviewLocalIdentifier: snapshot.largeVideoCandidates.first?.asset.localIdentifier,
            similarPreviewLocalIdentifier: nil,
            storagePreviewLocalIdentifier: nil,
            estimatedReclaimableByteCount: estimatedReclaimableByteCount(
                screenshotCount: snapshot.screenshotAssets.count,
                largeVideoCandidates: snapshot.largeVideoCandidates,
                similarGroups: []
            ),
            bestCategoryToStart: rankedKinds.first,
            topOpportunityKinds: Array(rankedKinds.prefix(3))
        )
    }

    func buildSummary(forceRefresh: Bool) async throws -> MediaSummary {
        try await buildSummary(forceRefresh: forceRefresh, snapshot: makeSnapshot())
    }

    func buildSummary(forceRefresh: Bool, snapshot: Snapshot) async throws -> MediaSummary {
        let reviewItemFactory = ReviewItemFactory(largeVideoScorer: largeVideoScorer)
        let similarGroups = try await similarPhotoGroupingService.loadSimilarPhotoGroups(
            forceRefresh: forceRefresh,
            reviewItemFactory: reviewItemFactory
        )
        let storageBuilder = StorageFocusBuilder(
            summaryBuilder: self,
            similarPhotoGroupingService: similarPhotoGroupingService,
            reviewItemFactory: reviewItemFactory
        )
        let storageItems = try await storageBuilder.buildPrimaryItems(forceRefresh: forceRefresh)
        let rankedKinds = rankedOpportunityKinds(
            screenshotCount: snapshot.screenshotAssets.count,
            largeVideoCandidates: snapshot.largeVideoCandidates,
            similarGroups: similarGroups,
            storageItemCount: storageItems.count
        )

        let monthlySimilarCount = similarGroups.reduce(into: 0) { partialResult, group in
            partialResult += group.items.count {
                snapshot.calendar.isDate($0.createdAt, equalTo: snapshot.now, toGranularity: .month)
            }
        }

        return MediaSummary(
            totalItemCount: snapshot.totalItemCount,
            screenshotCount: snapshot.screenshotFetchResult.count,
            largeVideoCount: snapshot.largeVideoCandidates.count,
            similarCount: similarGroups.reduce(0) { $0 + $1.items.count },
            monthlyScreenshotCount: snapshot.monthlyScreenshotCount,
            monthlyLargeVideoCount: snapshot.monthlyLargeVideoCount,
            monthlySimilarCount: monthlySimilarCount,
            storageCandidateCount: storageItems.count,
            previewLocalIdentifiers: summaryPreviewLocalIdentifiers(
                screenshotAssets: snapshot.screenshotAssets,
                largeVideoCandidates: snapshot.largeVideoCandidates,
                similarGroups: similarGroups
            ),
            screenshotPreviewLocalIdentifier: snapshot.screenshotFetchResult.firstObject?.localIdentifier,
            videoPreviewLocalIdentifier: snapshot.largeVideoCandidates.first?.asset.localIdentifier,
            similarPreviewLocalIdentifier: similarPhotoGroupingService.previewLocalIdentifier ?? assetFetcher.fetchSimilarPhotoAssets().firstObject?.localIdentifier,
            storagePreviewLocalIdentifier: storageItems.first?.localIdentifier,
            estimatedReclaimableByteCount: estimatedReclaimableByteCount(
                screenshotCount: snapshot.screenshotAssets.count,
                largeVideoCandidates: snapshot.largeVideoCandidates,
                similarGroups: similarGroups
            ),
            bestCategoryToStart: rankedKinds.first,
            topOpportunityKinds: Array(rankedKinds.prefix(3))
        )
    }

    private func rankedOpportunityKinds(
        screenshotCount: Int,
        largeVideoCandidates: [LargeVideoCandidate],
        similarGroups: [SimilarPhotoGroup],
        storageItemCount: Int
    ) -> [ReviewCategoryKind] {
        let largeVideoWeight = largeVideoCandidates.reduce(0.0) { $0 + $1.score }
        let similarWeight = similarGroups.reduce(0.0) { $0 + Double($1.items.count * max($1.items.count - 1, 1) * 20) }
        let screenshotWeight = Double(min(screenshotCount, 120)) * 8
        let storageWeight = Double(storageItemCount) * 25

        var weightedKinds: [(ReviewCategoryKind, Double)] = [
            (.largeVideos, largeVideoWeight),
            (.similar, similarWeight),
            (.screenshots, screenshotWeight),
            (.storageFocus, storageWeight)
        ]

        weightedKinds.removeAll { $0.1 <= 0 }
        weightedKinds.sort {
            if $0.1 == $1.1 { return $0.0.rawValue < $1.0.rawValue }
            return $0.1 > $1.1
        }
        return weightedKinds.map { $0.0 }
    }

    private func summaryPreviewLocalIdentifiers(
        screenshotAssets: [PHAsset],
        largeVideoCandidates: [LargeVideoCandidate],
        similarGroups: [SimilarPhotoGroup]
    ) -> [String] {
        let identifiers = [
            screenshotAssets.first?.localIdentifier,
            largeVideoCandidates.first?.asset.localIdentifier,
            similarGroups.first?.items.first?.localIdentifier
        ].compactMap { $0 }

        if identifiers.isEmpty {
            return assetFetcher.fetchSummaryPreviewLocalIdentifiers(limit: 3)
        }

        return Array(identifiers.prefix(3))
    }

    private func estimatedReclaimableByteCount(
        screenshotCount: Int,
        largeVideoCandidates: [LargeVideoCandidate],
        similarGroups: [SimilarPhotoGroup]
    ) -> Int64 {
        let estimatedScreenshotBytes = Int64(min(screenshotCount, 20)) * 1_500_000
        let estimatedVideoBytes = largeVideoCandidates.reduce(into: Int64(0)) { partialResult, candidate in
            let exactBytes = estimatedByteCount(for: candidate.asset)
            if exactBytes > 0 {
                partialResult += exactBytes
            } else {
                partialResult += Int64(candidate.asset.duration * 2_000_000)
            }
        }
        let estimatedSimilarBytes = similarGroups.prefix(12).reduce(into: Int64(0)) { partialResult, group in
            let removableCount = max(group.items.count - 1, 0)
            partialResult += Int64(removableCount) * 3_000_000
        }

        return estimatedScreenshotBytes + estimatedVideoBytes + estimatedSimilarBytes
    }

    private func estimatedByteCount(for asset: PHAsset) -> Int64 {
        PHAssetResource.assetResources(for: asset)
            .compactMap { $0.value(forKey: "fileSize") as? CLong }
            .map(Int64.init)
            .reduce(0, +)
    }

    func fetchLargeVideoCandidates() -> [LargeVideoCandidate] {
        largeVideoScorer.fetchCandidates()
    }

    func fetchScreenshotAssets() -> [PHAsset] {
        assetFetcher.fetchScreenshotAssetsArray()
    }
}
