import Foundation
import Photos
import Vision
import CoreGraphics
#if os(iOS)
import UIKit
#endif

struct SimilarFallbackGrouping {
    struct CandidateLoadResult {
        let candidates: [SimilarFallbackCandidate]
        let extractionDiagnostics: SimilarFeatureExtractionDiagnostics
    }

    struct Result {
        let groups: [[PHAsset]]
        let diagnostics: SimilarAnalysisDiagnostics
    }

    let thresholds: SimilarFallbackThresholds
    let imageManager: PHCachingImageManager

    init(thresholds: SimilarFallbackThresholds = SimilarFallbackThresholds(), imageManager: PHCachingImageManager = PHCachingImageManager()) {
        self.thresholds = thresholds
        self.imageManager = imageManager
    }

    func buildGroups(from assets: [PHAsset], analyzer: SimilarPhotoAnalyzer, scanMode: SimilarScanMode) async -> Result {
        let loadResult = await loadCandidates(from: assets, analyzer: analyzer, scanMode: scanMode)
        guard !loadResult.candidates.isEmpty else {
            return Result(
                groups: [],
                diagnostics: analyzer.makeDiagnostics(
                    requestedAssets: assets.count,
                    usableAssets: 0,
                    extractionDiagnostics: loadResult.extractionDiagnostics,
                    fallbackRan: true,
                    fallbackUsableCandidateCount: 0,
                    groupCount: 0,
                    scanMode: scanMode
                )
            )
        }

        var consumedIDs = Set<String>()
        var groups: [[SimilarFallbackCandidate]] = []

        for candidate in loadResult.candidates {
            guard !consumedIDs.contains(candidate.asset.localIdentifier) else { continue }

            var group: [SimilarFallbackCandidate] = [candidate]
            var weakestAcceptedDistance: Float?
            consumedIDs.insert(candidate.asset.localIdentifier)

            for other in loadResult.candidates {
                guard other.asset.localIdentifier != candidate.asset.localIdentifier else { continue }
                guard !consumedIDs.contains(other.asset.localIdentifier) else { continue }
                guard candidate.isComparable(
                    to: other.snapshot,
                    timeWindow: thresholds.timeWindow,
                    pixelTolerance: thresholds.pixelTolerance,
                    aspectRatioTolerance: thresholds.aspectRatioTolerance,
                    dimensionSimilarityFloor: thresholds.dimensionSimilarityFloor
                ) else { continue }
                guard let distance = candidate.distance(to: other) else { continue }

                let pairThreshold = group.count == 1 ? thresholds.pairSimilarityThreshold : thresholds.similarityThreshold

                if distance <= pairThreshold || (group.count > 1 && distance <= thresholds.bridgeThreshold) {
                    group.append(other)
                    weakestAcceptedDistance = max(weakestAcceptedDistance ?? distance, distance)
                    consumedIDs.insert(other.asset.localIdentifier)
                }
            }

            let isAcceptedGroup: Bool
            if group.count == 2 {
                isAcceptedGroup = (weakestAcceptedDistance ?? .greatestFiniteMagnitude) <= thresholds.pairSimilarityThreshold
            } else {
                isAcceptedGroup = group.count >= 2 && fallbackConsistencyAccepted(group)
            }

            if isAcceptedGroup {
                groups.append(group)
            } else {
                for member in group {
                    consumedIDs.remove(member.asset.localIdentifier)
                }
            }
        }

        let sortedGroups = groups
            .sorted { lhs, rhs in
                if lhs.count == rhs.count {
                    return (lhs.first?.snapshot.creationDate ?? .distantPast) > (rhs.first?.snapshot.creationDate ?? .distantPast)
                }
                return lhs.count > rhs.count
            }
            .map { $0.map(\.asset) }

        return Result(
            groups: sortedGroups,
            diagnostics: analyzer.makeDiagnostics(
                requestedAssets: assets.count,
                usableAssets: analyzer.lastDiagnostics.usableCandidateCount,
                extractionDiagnostics: analyzer.lastDiagnostics.asExtractionDiagnostics,
                fallbackRan: true,
                fallbackUsableCandidateCount: loadResult.candidates.count,
                groupCount: sortedGroups.count,
                scanMode: scanMode
            )
        )
    }

    private func fallbackConsistencyAccepted(_ group: [SimilarFallbackCandidate]) -> Bool {
        guard group.count > 2 else { return true }

        for candidate in group {
            let consistentNeighborCount = group.reduce(into: 0) { partialResult, other in
                guard other.asset.localIdentifier != candidate.asset.localIdentifier else { return }
                guard let distance = candidate.distance(to: other) else { return }
                if distance <= thresholds.fallbackGroupConsistencyThreshold {
                    partialResult += 1
                }
            }

            if consistentNeighborCount == 0 {
                return false
            }
        }

        return true
    }

    private func loadCandidates(from assets: [PHAsset], analyzer: SimilarPhotoAnalyzer, scanMode: SimilarScanMode) async -> CandidateLoadResult {
        var candidates: [SimilarFallbackCandidate] = []
        candidates.reserveCapacity(assets.count)
        var diagnostics = SimilarFeatureExtractionDiagnostics.zero

        for asset in assets {
            let result = await analyzer.featureExtractionResult(for: asset, targetSize: thresholds.targetSize, scanMode: scanMode)
            diagnostics = diagnostics.appending(result)
            guard case let .usable(observation) = result else { continue }
            candidates.append(SimilarFallbackCandidate(asset: asset, observation: observation))
        }

        return CandidateLoadResult(candidates: candidates, extractionDiagnostics: diagnostics)
    }
}

struct SimilarFallbackCandidate {
    let asset: PHAsset
    let snapshot: SimilarPhotoAssetSnapshot
    let observation: VNFeaturePrintObservation

    init(asset: PHAsset, observation: VNFeaturePrintObservation) {
        self.asset = asset
        self.snapshot = SimilarPhotoAssetSnapshot(asset: asset)
        self.observation = observation
    }

    func distance(to other: SimilarFallbackCandidate) -> Float? {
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
}

private extension SimilarAnalysisDiagnostics {
    var asExtractionDiagnostics: SimilarFeatureExtractionDiagnostics {
        SimilarFeatureExtractionDiagnostics(
            imageRequestFailureCount: imageRequestFailureCount,
            nilImageCount: nilImageCount,
            visionFailureCount: visionFailureCount
        )
    }
}
