import XCTest
@testable import PhotoPilot

final class LargeVideoScorerTests: XCTestCase {
    func testHighFrameRateVideoScoresHigherThanStandardVideo() {
        let scorer = LargeVideoScorer()
        let baseDate = Date()

        let standard = LargeVideoScoreInput(
            pixelWidth: 1920,
            pixelHeight: 1080,
            duration: 120,
            creationDate: baseDate,
            hasHighFrameRate: false
        )
        let highFrameRate = LargeVideoScoreInput(
            pixelWidth: 1920,
            pixelHeight: 1080,
            duration: 120,
            creationDate: baseDate,
            hasHighFrameRate: true
        )

        XCTAssertGreaterThan(scorer.estimatedScore(for: highFrameRate), scorer.estimatedScore(for: standard))
    }

    func testRecentVideoScoresHigherThanOlderVideo() {
        let scorer = LargeVideoScorer()
        let recent = LargeVideoScoreInput(
            pixelWidth: 1920,
            pixelHeight: 1080,
            duration: 120,
            creationDate: Date(),
            hasHighFrameRate: false
        )
        let old = LargeVideoScoreInput(
            pixelWidth: 1920,
            pixelHeight: 1080,
            duration: 120,
            creationDate: Calendar.current.date(byAdding: .day, value: -120, to: Date()),
            hasHighFrameRate: false
        )

        XCTAssertGreaterThan(scorer.estimatedScore(for: recent), scorer.estimatedScore(for: old))
    }

    func testPortraitVideoGetsPortraitBonus() {
        let scorer = LargeVideoScorer()
        let landscape = LargeVideoScoreInput(
            pixelWidth: 1920,
            pixelHeight: 1080,
            duration: 90,
            creationDate: nil,
            hasHighFrameRate: false
        )
        let portrait = LargeVideoScoreInput(
            pixelWidth: 1080,
            pixelHeight: 1920,
            duration: 90,
            creationDate: nil,
            hasHighFrameRate: false
        )

        XCTAssertGreaterThan(scorer.estimatedScore(for: portrait), scorer.estimatedScore(for: landscape))
    }
}
