import XCTest
@testable import PhotoPilot

final class ReviewItemFactoryTests: XCTestCase {
    func testReviewSourceExposesGroupSize() {
        let source = ReviewSource.similar(groupSize: 4)

        XCTAssertEqual(source.groupSize, 4)
        XCTAssertNil(source.largeVideoScore)
    }

    func testReviewSourceExposesLargeVideoScore() {
        let source = ReviewSource.largeVideo(score: 215)

        XCTAssertEqual(source.largeVideoScore, 215)
        XCTAssertNil(source.groupSize)
    }
}
