import XCTest
@testable import PhotoPilot

final class ReviewItemSortTests: XCTestCase {
    func testNewestFirstSortOrdersByDescendingDate() {
        let older = makeItem(id: "1", date: .distantPast)
        let newer = makeItem(id: "2", date: .now)

        let sorted = ReviewItem.applySort(.newestFirst, to: [older, newer])

        XCTAssertEqual(sorted.map(\.id), ["2", "1"])
    }

    func testOldestFirstSortOrdersByAscendingDate() {
        let older = makeItem(id: "1", date: .distantPast)
        let newer = makeItem(id: "2", date: .now)

        let sorted = ReviewItem.applySort(.oldestFirst, to: [newer, older])

        XCTAssertEqual(sorted.map(\.id), ["1", "2"])
    }

    func testLongestFirstSortUsesImpactThenDurationThenDate() {
        let lowImpact = makeItem(id: "1", date: .now, duration: 300, impact: 100)
        let highImpactShort = makeItem(id: "2", date: .distantPast, duration: 10, impact: 200)
        let highImpactLong = makeItem(id: "3", date: .now, duration: 400, impact: 200)

        let sorted = ReviewItem.applySort(.longestFirst, to: [lowImpact, highImpactShort, highImpactLong])

        XCTAssertEqual(sorted.map(\.id), ["3", "2", "1"])
    }

    private func makeItem(id: String, date: Date, duration: TimeInterval? = nil, impact: Double? = nil) -> ReviewItem {
        ReviewItem(
            id: id,
            localIdentifier: id,
            title: "Title",
            subtitle: "Subtitle",
            createdAt: date,
            mediaKind: duration == nil ? .image : .video,
            duration: duration,
            durationText: nil,
            fileSizeText: nil,
            impactScore: impact,
            detailText: "Detail",
            reviewReason: .screenshot,
            emphasisText: nil,
            similarRecommendation: nil,
            similarRecommendationContext: nil,
            similarGroupPreferredLocalIdentifier: nil
        )
    }
}
