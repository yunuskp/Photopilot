import XCTest
@testable import PhotoPilot

final class StorageFocusBuilderTests: XCTestCase {
    func testRankSimilarSeedItemsPrefersLargerGroupsThenNewerDates() {
        let olderLarge = StorageFocusSeedItem(localIdentifier: "1", createdAt: .distantPast, groupSize: 5)
        let newerSmall = StorageFocusSeedItem(localIdentifier: "2", createdAt: .now, groupSize: 2)
        let newerLarge = StorageFocusSeedItem(localIdentifier: "3", createdAt: .now, groupSize: 5)

        let ranked = StorageFocusBuilder.rankSimilarSeedItems([newerSmall, olderLarge, newerLarge], limit: 3)

        XCTAssertEqual(ranked.map(\.localIdentifier), ["3", "1", "2"])
    }

    func testDeduplicateKeepsFirstOccurrenceByLocalIdentifier() {
        let first = makeItem(id: "1", localIdentifier: "same", createdAt: .distantPast)
        let duplicate = makeItem(id: "2", localIdentifier: "same", createdAt: .now)
        let unique = makeItem(id: "3", localIdentifier: "other", createdAt: .now)

        let deduplicated = StorageFocusBuilder.deduplicate([first, duplicate, unique])

        XCTAssertEqual(deduplicated.map(\.id), ["1", "3"])
    }

    private func makeItem(id: String, localIdentifier: String, createdAt: Date) -> ReviewItem {
        ReviewItem(
            id: id,
            localIdentifier: localIdentifier,
            title: "Title",
            subtitle: "Subtitle",
            createdAt: createdAt,
            mediaKind: .image,
            duration: nil,
            durationText: nil,
            fileSizeText: nil,
            impactScore: nil,
            detailText: "Detail",
            reviewReason: .screenshot,
            emphasisText: nil,
            similarRecommendation: nil,
            similarRecommendationContext: nil,
            similarGroupPreferredLocalIdentifier: nil
        )
    }
}
