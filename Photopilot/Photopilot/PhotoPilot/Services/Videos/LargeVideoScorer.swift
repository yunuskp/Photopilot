import Foundation
import Photos

struct LargeVideoCandidate {
    let asset: PHAsset
    let score: Double
}

struct LargeVideoScoreInput {
    let pixelWidth: Int
    let pixelHeight: Int
    let duration: TimeInterval
    let creationDate: Date?
    let hasHighFrameRate: Bool
}

struct LargeVideoScorer {
    private let maximumLargeVideoCount = 80
    private let largeVideoMinimumDuration: TimeInterval = 35
    private let largeVideoMinimumPixels = 1_200_000
    private let largeVideoImpactThreshold: Double = 150
    private let largeVideoDurationWeight: Double = 72
    private let largeVideoResolutionWeight: Double = 92
    private let largeVideoHighFrameRateBonus: Double = 18
    private let largeVideoPortraitBonus: Double = 12
    private let largeVideoRecentBonus: Double = 10
    private let largeVideoVeryRecentBonus: Double = 8
    private let largeVideoRecentWindow: TimeInterval = 60 * 60 * 24 * 45
    private let largeVideoVeryRecentWindow: TimeInterval = 60 * 60 * 24 * 14

    func fetchCandidates() -> [LargeVideoCandidate] {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: #keyPath(PHAsset.creationDate), ascending: false)]
        options.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.video.rawValue)

        let fetchResult = PHAsset.fetchAssets(with: options)
        var candidates: [LargeVideoCandidate] = []
        candidates.reserveCapacity(min(fetchResult.count, maximumLargeVideoCount))

        fetchResult.enumerateObjects { asset, _, _ in
            let pixelCount = asset.pixelWidth * asset.pixelHeight
            let qualifiesAsCandidate = asset.duration >= largeVideoMinimumDuration || pixelCount >= largeVideoMinimumPixels
            guard qualifiesAsCandidate else { return }

            let score = estimatedScore(for: asset)
            guard score >= largeVideoImpactThreshold else { return }
            candidates.append(LargeVideoCandidate(asset: asset, score: score))
        }

        candidates.sort {
            if $0.score == $1.score {
                return ($0.asset.creationDate ?? .distantPast) > ($1.asset.creationDate ?? .distantPast)
            }
            return $0.score > $1.score
        }

        return Array(candidates.prefix(maximumLargeVideoCount))
    }

    func estimatedScore(for asset: PHAsset) -> Double {
        estimatedScore(
            for: LargeVideoScoreInput(
                pixelWidth: asset.pixelWidth,
                pixelHeight: asset.pixelHeight,
                duration: asset.duration,
                creationDate: asset.creationDate,
                hasHighFrameRate: asset.mediaSubtypes.contains(.videoHighFrameRate)
            )
        )
    }

    func estimatedScore(for input: LargeVideoScoreInput) -> Double {
        let megapixels = Double(input.pixelWidth * input.pixelHeight) / 1_000_000
        let durationMinutes = max(input.duration / 60, 0)
        var score = durationMinutes * largeVideoDurationWeight
        score += megapixels * largeVideoResolutionWeight

        if input.hasHighFrameRate {
            score += largeVideoHighFrameRateBonus
        }

        if input.pixelHeight > input.pixelWidth {
            score += largeVideoPortraitBonus
        }

        if let creationDate = input.creationDate {
            let age = Date().timeIntervalSince(creationDate)
            if age <= largeVideoVeryRecentWindow {
                score += largeVideoVeryRecentBonus
            } else if age <= largeVideoRecentWindow {
                score += largeVideoRecentBonus
            }
        }

        return score
    }
}
