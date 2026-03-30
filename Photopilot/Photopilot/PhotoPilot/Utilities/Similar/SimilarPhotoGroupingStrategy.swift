import Foundation
import Photos
import Vision
import CoreGraphics

private let similarCoverageAcceptanceFloor = 0.34

struct SimilarPhotoAssetSnapshot: Hashable {
    let localIdentifier: String
    let creationDate: Date?
    let pixelWidth: Int
    let pixelHeight: Int

    init(asset: PHAsset) {
        localIdentifier = asset.localIdentifier
        creationDate = asset.creationDate
        pixelWidth = asset.pixelWidth
        pixelHeight = asset.pixelHeight
    }

    func isComparable(
        to other: SimilarPhotoAssetSnapshot,
        timeWindow: TimeInterval,
        pixelTolerance: Int,
        aspectRatioTolerance: CGFloat,
        dimensionSimilarityFloor: CGFloat
    ) -> Bool {
        guard let firstDate = creationDate, let secondDate = other.creationDate else {
            return false
        }

        let timeDistance = abs(firstDate.timeIntervalSince(secondDate))
        guard timeDistance <= timeWindow else { return false }

        let widthClose = abs(pixelWidth - other.pixelWidth) <= pixelTolerance
        let heightClose = abs(pixelHeight - other.pixelHeight) <= pixelTolerance

        let firstRatio = CGFloat(pixelWidth) / max(CGFloat(pixelHeight), 1)
        let secondRatio = CGFloat(other.pixelWidth) / max(CGFloat(other.pixelHeight), 1)
        let similarRatio = abs(firstRatio - secondRatio) <= aspectRatioTolerance

        let firstArea = pixelWidth * pixelHeight
        let secondArea = other.pixelWidth * other.pixelHeight
        let smallerArea = CGFloat(min(firstArea, secondArea))
        let largerArea = CGFloat(max(firstArea, secondArea))
        let sizeSimilarity = largerArea > 0 ? smallerArea / largerArea : 0

        return widthClose && heightClose && similarRatio && sizeSimilarity >= dimensionSimilarityFloor
    }

    func isBurstPair(with other: SimilarPhotoAssetSnapshot, timeWindow: TimeInterval) -> Bool {
        guard let firstDate = creationDate, let secondDate = other.creationDate else {
            return false
        }

        return abs(firstDate.timeIntervalSince(secondDate)) <= timeWindow
    }
}

struct SimilarReviewMetadataSnapshot {
    let creationDate: Date?
    let pixelWidth: Int
    let pixelHeight: Int

    var recommendationContext: SimilarRecommendationContext {
        SimilarRecommendationContext(
            creationDate: creationDate,
            pixelWidth: pixelWidth,
            pixelHeight: pixelHeight
        )
    }

    init(assetSnapshot: SimilarPhotoAssetSnapshot) {
        creationDate = assetSnapshot.creationDate
        pixelWidth = assetSnapshot.pixelWidth
        pixelHeight = assetSnapshot.pixelHeight
    }

    init(creationDate: Date?, pixelWidth: Int, pixelHeight: Int) {
        self.creationDate = creationDate
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
    }
}

struct SimilarGroupRecommendationDecision: Codable {
    let preferredKeepLocalIdentifier: String?
    let recommendationsByIdentifier: [String: SimilarItemRecommendation]

    var groupRecommendation: SimilarGroupRecommendation? {
        guard let preferredKeepLocalIdentifier else { return nil }
        let suggestedReviewCount = recommendationsByIdentifier.values.filter { $0.role == .reviewCandidate }.count
        guard suggestedReviewCount > 0 else { return nil }

        return SimilarGroupRecommendation(
            preferredKeepLocalIdentifier: preferredKeepLocalIdentifier,
            suggestedReviewCount: suggestedReviewCount
        )
    }
}

struct SimilarGroupRecommendationEngine {
    private let minimumDominanceRatio: Double = 1.12
    private let minimumPixelAreaDelta: Int64 = 600_000
    private let tieBreakTimeWindow: TimeInterval = 8

    func recommendGroup(using metadataByIdentifier: [String: SimilarReviewMetadataSnapshot]) -> SimilarGroupRecommendationDecision {
        let rankedContexts: [(localIdentifier: String, context: SimilarRecommendationContext)] = metadataByIdentifier
            .map { (localIdentifier: $0.key, context: $0.value.recommendationContext) }
            .sorted { lhs, rhs in
                if lhs.context.pixelArea == rhs.context.pixelArea {
                    let lhsDate = lhs.context.creationDate ?? .distantPast
                    let rhsDate = rhs.context.creationDate ?? .distantPast
                    return lhsDate > rhsDate
                }
                return lhs.context.pixelArea > rhs.context.pixelArea
            }

        guard rankedContexts.count >= 2,
              let winner = rankedContexts.first,
              let runnerUp = rankedContexts.dropFirst().first else {
            return SimilarGroupRecommendationDecision(preferredKeepLocalIdentifier: nil, recommendationsByIdentifier: [:])
        }

        let winnerArea = max(winner.context.pixelArea, 0)
        let runnerUpArea = max(runnerUp.context.pixelArea, 0)
        guard winnerArea > 0 else {
            return SimilarGroupRecommendationDecision(preferredKeepLocalIdentifier: nil, recommendationsByIdentifier: [:])
        }

        let areaDelta = winnerArea - runnerUpArea
        let areaRatio = Double(winnerArea) / Double(max(runnerUpArea, 1))
        let isDominantWinner = areaDelta >= minimumPixelAreaDelta && areaRatio >= minimumDominanceRatio

        let winnerIsStableTieBreak = !isDominantWinner
            && runnerUpArea == winnerArea
            && isCredibleTieBreak(winner: winner.context, runnerUp: runnerUp.context)

        guard isDominantWinner || winnerIsStableTieBreak else {
            return SimilarGroupRecommendationDecision(preferredKeepLocalIdentifier: nil, recommendationsByIdentifier: [:])
        }

        var recommendationsByIdentifier: [String: SimilarItemRecommendation] = [
            winner.localIdentifier: SimilarItemRecommendation(role: .keepCandidate, reason: .higherResolution)
        ]

        for candidate in rankedContexts.dropFirst() {
            recommendationsByIdentifier[candidate.localIdentifier] = SimilarItemRecommendation(
                role: .reviewCandidate,
                reason: .lowerResolutionAlternate
            )
        }

        return SimilarGroupRecommendationDecision(
            preferredKeepLocalIdentifier: winner.localIdentifier,
            recommendationsByIdentifier: recommendationsByIdentifier
        )
    }

    private func isCredibleTieBreak(winner: SimilarRecommendationContext, runnerUp: SimilarRecommendationContext) -> Bool {
        guard winner.pixelArea == runnerUp.pixelArea,
              let winnerDate = winner.creationDate,
              let runnerUpDate = runnerUp.creationDate else {
            return false
        }

        return abs(winnerDate.timeIntervalSince(runnerUpDate)) <= tieBreakTimeWindow
    }
}

extension Array {
    func count(where predicate: (Element) -> Bool) -> Int {
        reduce(into: 0) { partialResult, element in
            if predicate(element) {
                partialResult += 1
            }
        }
    }
}

struct SimilarPhotoGroupingStrategy {
    let thresholds: SimilarPhotoThresholds

    func buildGroups(from candidates: [SimilarPhotoCandidate], within snapshots: [SimilarPhotoAssetSnapshot]) -> [[PHAsset]] {
        var consumedIDs = Set<String>()
        var groups: [[SimilarPhotoCandidate]] = []

        for (index, candidate) in candidates.enumerated() {
            guard !consumedIDs.contains(candidate.asset.localIdentifier) else { continue }

            let windowAssets = comparisonWindow(for: candidate.snapshot, in: snapshots, startingAt: index)
            let allowedIDs = Set(windowAssets.map(\.localIdentifier))
            let possibleMatches = candidates.dropFirst(index + 1).filter {
                allowedIDs.contains($0.asset.localIdentifier) && !consumedIDs.contains($0.asset.localIdentifier)
            }

            var group: [SimilarPhotoCandidate] = [candidate]
            var strongMatches = 0
            var mediumMatches = 0
            var burstMatches = 0
            var weakestAcceptedDistance: Float?

            for other in possibleMatches {
                let standardComparable = candidate.isComparable(
                    to: other.snapshot,
                    timeWindow: thresholds.candidateTimeWindow,
                    pixelTolerance: thresholds.pixelTolerance,
                    aspectRatioTolerance: thresholds.aspectRatioTolerance,
                    dimensionSimilarityFloor: thresholds.dimensionSimilarityFloor
                )
                let burstComparable = candidate.isComparable(
                    to: other.snapshot,
                    timeWindow: thresholds.burstTimeWindow,
                    pixelTolerance: thresholds.burstPixelTolerance,
                    aspectRatioTolerance: thresholds.burstAspectRatioTolerance,
                    dimensionSimilarityFloor: thresholds.burstDimensionSimilarityFloor
                )

                guard standardComparable || burstComparable else { continue }
                guard let distance = candidate.distance(to: other) else { continue }

                let isBurstPair = candidate.isBurstPair(with: other.snapshot, timeWindow: thresholds.burstTimeWindow)
                let isRapidSequencePair = candidate.isBurstPair(with: other.snapshot, timeWindow: thresholds.rapidSequenceTimeWindow)
                let shouldAccept: Bool

                if distance <= thresholds.strictSimilarityThreshold {
                    shouldAccept = true
                    strongMatches += 1
                } else if distance <= thresholds.mediumSimilarityThreshold {
                    shouldAccept = true
                    mediumMatches += 1
                } else if isBurstPair && burstComparable && distance <= thresholds.burstSimilarityThreshold {
                    shouldAccept = true
                    burstMatches += 1
                } else if isRapidSequencePair && burstComparable && distance <= thresholds.rapidSequenceThreshold {
                    shouldAccept = true
                    burstMatches += 1
                } else if standardComparable && (strongMatches >= 1 || mediumMatches >= 1) && distance <= thresholds.relaxedSimilarityThreshold {
                    shouldAccept = true
                } else {
                    shouldAccept = false
                }

                if shouldAccept {
                    group.append(other)
                    weakestAcceptedDistance = max(weakestAcceptedDistance ?? distance, distance)
                }
            }

            let matchCount = group.count - 1
            let coverage = possibleMatches.isEmpty ? 0 : Double(matchCount) / Double(possibleMatches.count)
            let isSmallRapidSequence = possibleMatches.count <= 4
            let isPairGroup = group.count == 2
            let weakestDistance = weakestAcceptedDistance ?? .greatestFiniteMagnitude
            let isBurstAccepted = burstMatches >= 1 && weakestDistance <= thresholds.burstSimilarityThreshold && (group.count >= 3 || coverage >= thresholds.burstCoverageFloor)
            let isStrongAccepted = strongMatches >= 1
            let isMediumAccepted = mediumMatches >= 1 && group.count >= 3
            let isCoverageAccepted = strongMatches >= 1 && matchCount >= 2 && coverage >= similarCoverageAcceptanceFloor
            let isRapidSequenceAccepted = isSmallRapidSequence && strongMatches >= 1 && matchCount >= 1 && coverage >= thresholds.rapidSequenceCoverageFloor
            let isPairAccepted = !isPairGroup || weakestDistance <= thresholds.pairRelaxedSimilarityThreshold

            let passesConsistencyCheck = groupConsistencyAccepted(group)
            let isAcceptedGroup = group.count >= thresholds.minimumGroupCount && isPairAccepted && passesConsistencyCheck && (
                isStrongAccepted ||
                isMediumAccepted ||
                isBurstAccepted ||
                isCoverageAccepted ||
                isRapidSequenceAccepted
            )

            if isAcceptedGroup {
                for member in group {
                    consumedIDs.insert(member.asset.localIdentifier)
                }
                groups.append(group)
            }
        }

        return groups
            .sorted { lhs, rhs in
                if lhs.count == rhs.count {
                    return (lhs.first?.snapshot.creationDate ?? .distantPast) > (rhs.first?.snapshot.creationDate ?? .distantPast)
                }
                return lhs.count > rhs.count
            }
            .map { $0.map(\.asset) }
    }

    private func groupConsistencyAccepted(_ group: [SimilarPhotoCandidate]) -> Bool {
        guard group.count > 2 else { return true }

        for candidate in group {
            let consistentNeighborCount = group.count(where: { other in
                guard other.asset.localIdentifier != candidate.asset.localIdentifier else { return false }
                guard let distance = candidate.distance(to: other) else { return false }
                return distance <= thresholds.groupConsistencyThreshold
            })

            if consistentNeighborCount == 0 {
                return false
            }
        }

        return true
    }

    private func comparisonWindow(
        for asset: SimilarPhotoAssetSnapshot,
        in assets: [SimilarPhotoAssetSnapshot],
        startingAt fallbackIndex: Int
    ) -> ArraySlice<SimilarPhotoAssetSnapshot> {
        let startIndex = assets.firstIndex { $0.localIdentifier == asset.localIdentifier } ?? fallbackIndex

        guard let anchorDate = asset.creationDate else {
            return assets[startIndex..<min(startIndex + thresholds.maximumWindowSize, assets.count)]
        }

        var endIndex = startIndex
        let upperBound = min(startIndex + thresholds.maximumWindowSize, assets.count)

        while endIndex < upperBound {
            let candidate = assets[endIndex]
            guard let candidateDate = candidate.creationDate else {
                endIndex += 1
                continue
            }

            if abs(anchorDate.timeIntervalSince(candidateDate)) > thresholds.candidateTimeWindow {
                break
            }

            endIndex += 1
        }

        if endIndex == startIndex {
            endIndex = min(startIndex + 1, assets.count)
        }

        return assets[startIndex..<endIndex]
    }
}

struct SimilarPhotoCandidate {
    let asset: PHAsset
    let snapshot: SimilarPhotoAssetSnapshot
    let observation: VNFeaturePrintObservation

    init(asset: PHAsset, observation: VNFeaturePrintObservation) {
        self.asset = asset
        self.snapshot = SimilarPhotoAssetSnapshot(asset: asset)
        self.observation = observation
    }

    func distance(to other: SimilarPhotoCandidate) -> Float? {
        var distance: Float = 0

        do {
            try observation.computeDistance(&distance, to: other.observation)
            return distance
        } catch {
            return nil
        }
    }

    func isComparable(
        to other: SimilarPhotoAssetSnapshot,
        timeWindow: TimeInterval,
        pixelTolerance: Int,
        aspectRatioTolerance: CGFloat,
        dimensionSimilarityFloor: CGFloat
    ) -> Bool {
        snapshot.isComparable(
            to: other,
            timeWindow: timeWindow,
            pixelTolerance: pixelTolerance,
            aspectRatioTolerance: aspectRatioTolerance,
            dimensionSimilarityFloor: dimensionSimilarityFloor
        )
    }

    func isBurstPair(with other: SimilarPhotoAssetSnapshot, timeWindow: TimeInterval) -> Bool {
        snapshot.isBurstPair(with: other, timeWindow: timeWindow)
    }
}
