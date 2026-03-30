import Foundation
import CoreGraphics

struct SimilarPhotoThresholds {
    let targetSize = CGSize(width: 220, height: 220)
    let strictSimilarityThreshold: Float = 15.0
    let mediumSimilarityThreshold: Float = 16.2
    let relaxedSimilarityThreshold: Float = 16.9
    let pairRelaxedSimilarityThreshold: Float = 15.8
    let burstSimilarityThreshold: Float = 18.0
    let candidateTimeWindow: TimeInterval = 8 * 60
    let burstTimeWindow: TimeInterval = 120
    let pixelTolerance = 220
    let aspectRatioTolerance: CGFloat = 0.05
    let dimensionSimilarityFloor: CGFloat = 0.82
    let burstPixelTolerance = 300
    let burstAspectRatioTolerance: CGFloat = 0.08
    let burstDimensionSimilarityFloor: CGFloat = 0.76
    let maximumCandidateCount = 600
    let maximumWindowSize = 32
    let minimumGroupCount = 2
    let rapidSequenceTimeWindow: TimeInterval = 25
    let rapidSequenceThreshold: Float = 17.4
    let rapidSequenceCoverageFloor = 0.4
    let burstCoverageFloor = 0.5
    let groupConsistencyThreshold: Float = 16.2
    let fallbackGroupConsistencyThreshold: Float = 11.8
}

struct SimilarFallbackThresholds {
    let targetSize = CGSize(width: 220, height: 220)
    let similarityThreshold: Float = 12.0
    let bridgeThreshold: Float = 13.2
    let pairSimilarityThreshold: Float = 11.0
    let timeWindow: TimeInterval = 2 * 60
    let pixelTolerance = 140
    let aspectRatioTolerance: CGFloat = 0.05
    let dimensionSimilarityFloor: CGFloat = 0.84
    let fallbackGroupConsistencyThreshold: Float = 11.8
}
