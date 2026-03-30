import Foundation

struct StorageFocusSeedItem {
    let localIdentifier: String
    let createdAt: Date
    let groupSize: Int
}

struct StorageFocusBuilder {
    let summaryBuilder: MediaSummaryBuilder
    let similarPhotoGroupingService: SimilarPhotoGroupingService
    let reviewItemFactory: ReviewItemFactory

    private let screenshotLimit = 3
    private let videoLimit = 3
    private let similarGroupLimit = 3

    func buildSimilarGroups(forceRefresh: Bool) async throws -> [SimilarPhotoGroup] {
        let similarGroups = try await similarPhotoGroupingService.loadSimilarPhotoGroups(forceRefresh: forceRefresh, reviewItemFactory: reviewItemFactory)
        let rankedSeedItems = Self.rankSimilarSeedItems(Self.makeSeedItems(from: similarGroups), limit: similarGroupLimit)

        return rankedSeedItems.compactMap { seedItem in
            similarGroups.first(where: { $0.items.first?.localIdentifier == seedItem.localIdentifier })
        }
    }

    func buildPrimaryItems(forceRefresh: Bool) async throws -> [ReviewItem] {
        let screenshotItems = summaryBuilder.fetchScreenshotAssets().prefix(screenshotLimit).map {
            reviewItemFactory.makeReviewItem(from: $0, kind: .storageFocus, source: .standard)
        }

        let videoItems = summaryBuilder.fetchLargeVideoCandidates().prefix(videoLimit).map { candidate in
            reviewItemFactory.makeReviewItem(from: candidate.asset, kind: .storageFocus, source: .largeVideo(score: candidate.score))
        }

        let similarGroups = try await buildSimilarGroups(forceRefresh: forceRefresh)
        let similarItems = similarGroups.compactMap { group in
            group.items.first.map { item in
                ReviewItem(
                    id: item.id,
                    localIdentifier: item.localIdentifier,
                    title: item.title,
                    subtitle: item.subtitle,
                    createdAt: item.createdAt,
                    mediaKind: item.mediaKind,
                    duration: item.duration,
                    durationText: item.durationText,
                    fileSizeText: item.fileSizeText,
                    impactScore: Double(group.items.count * 25),
                    detailText: item.detailText,
                    reviewReason: .storageFocus(source: .similar),
                    emphasisText: "Bigger set",
                    similarRecommendation: nil,
                    similarRecommendationContext: nil,
                    similarGroupPreferredLocalIdentifier: nil
                )
            }
        }

        return Self.deduplicate(screenshotItems + videoItems + similarItems)
    }

    static func rankSimilarSeedItems(_ items: [StorageFocusSeedItem], limit: Int) -> [StorageFocusSeedItem] {
        items
            .sorted {
                if $0.groupSize == $1.groupSize {
                    return $0.createdAt > $1.createdAt
                }
                return $0.groupSize > $1.groupSize
            }
            .prefix(limit)
            .map { $0 }
    }

    static func deduplicate(_ items: [ReviewItem]) -> [ReviewItem] {
        var seen = Set<String>()
        return items.filter { seen.insert($0.localIdentifier).inserted }
    }

    static func makeSeedItems(from groups: [SimilarPhotoGroup]) -> [StorageFocusSeedItem] {
        groups.compactMap { group in
            guard let first = group.items.first else { return nil }
            return StorageFocusSeedItem(
                localIdentifier: first.localIdentifier,
                createdAt: first.createdAt,
                groupSize: group.items.count
            )
        }
    }

    func buildItems(forceRefresh: Bool) async throws -> [ReviewItem] {
        try await buildPrimaryItems(forceRefresh: forceRefresh)
    }
}
