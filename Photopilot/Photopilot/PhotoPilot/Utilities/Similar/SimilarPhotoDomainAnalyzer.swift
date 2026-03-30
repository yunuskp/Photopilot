import Photos
import Vision
import CoreGraphics
#if os(iOS)
import UIKit
#endif

final class SimilarPhotoAnalyzer {
    struct Summary {
        let totalAssets: Int
        let requestedAssets: Int
        let analyzedAssets: Int
        let groupCount: Int
        let diagnostics: SimilarAnalysisDiagnostics

        static let empty = Summary(
            totalAssets: 0,
            requestedAssets: 0,
            analyzedAssets: 0,
            groupCount: 0,
            diagnostics: .empty
        )
    }

    struct CandidateLoadResult {
        let candidates: [SimilarPhotoCandidate]
        let extractionDiagnostics: SimilarFeatureExtractionDiagnostics
    }

    private let imageManager: PHCachingImageManager
    private let thresholds: SimilarPhotoThresholds
    private let groupingStrategy: SimilarPhotoGroupingStrategy

    private(set) var lastSummary = Summary.empty

    init(
        imageManager: PHCachingImageManager = PHCachingImageManager(),
        thresholds: SimilarPhotoThresholds = SimilarPhotoThresholds(),
        groupingStrategy: SimilarPhotoGroupingStrategy? = nil
    ) {
        self.imageManager = imageManager
        self.thresholds = thresholds
        self.groupingStrategy = groupingStrategy ?? SimilarPhotoGroupingStrategy(thresholds: thresholds)
    }

    var lastDiagnostics: SimilarAnalysisDiagnostics {
        lastSummary.diagnostics
    }

    func resetSummary(totalAssets: Int) {
        lastSummary = Summary(
            totalAssets: totalAssets,
            requestedAssets: 0,
            analyzedAssets: 0,
            groupCount: 0,
            diagnostics: .empty
        )
    }

    var analysisSummaryText: String {
        guard lastSummary.totalAssets > 0 else {
            return "PhotoPilot compares small previews on device and groups likely alternate shots from the same moment."
        }

        switch lastSummary.diagnostics.outcome {
        case .groupsFound:
            let groupCount = lastSummary.groupCount
            return "PhotoPilot checked \(lastSummary.analyzedAssets) recent photo candidates on device and built \(groupCount) group\(groupCount == 1 ? "" : "s") of likely alternate shots."
        case .noStrongMatches:
            return "PhotoPilot checked \(lastSummary.analyzedAssets) recent photo candidates on device but did not find a strong enough group to show yet."
        case .insufficientUsableCandidates:
            return "PhotoPilot checked \(lastSummary.requestedAssets) recent photo candidates, but only \(lastSummary.diagnostics.usableCandidateCount) usable \(lastSummary.diagnostics.scanMode == .extendedCloudPreview ? "device or cloud" : "local") previews were ready to compare yet."
        case .noEligibleCandidates:
            return "PhotoPilot only reviews non-screenshot photos and did not have any eligible recent candidates to analyze yet."
        }
    }

    var emptyStateExplanation: String {
        switch lastSummary.diagnostics.outcome {
        case .groupsFound, .noStrongMatches:
            return "PhotoPilot compared \(lastSummary.analyzedAssets) recent non-screenshot photos and none formed a strong enough set of visually related shots to show yet."
        case .insufficientUsableCandidates:
            return "PhotoPilot found recent non-screenshot photo candidates, but too few usable \(lastSummary.diagnostics.scanMode == .extendedCloudPreview ? "device or cloud" : "local") previews were available to make Similar conclusive yet."
        case .noEligibleCandidates:
            return "PhotoPilot only reviews non-screenshot photos and compares small previews on device. There were no candidates ready to analyze yet."
        }
    }

    func buildGroups(from assets: [PHAsset], scanMode: SimilarScanMode) async -> [[PHAsset]] {
        let filteredAssets = Array(assets.prefix(thresholds.maximumCandidateCount))
        let loadResult = await loadCandidates(from: filteredAssets, scanMode: scanMode)

        guard !loadResult.candidates.isEmpty else {
            let diagnostics = makeDiagnostics(
                requestedAssets: filteredAssets.count,
                usableAssets: 0,
                extractionDiagnostics: loadResult.extractionDiagnostics,
                fallbackRan: false,
                fallbackUsableCandidateCount: 0,
                groupCount: 0,
                scanMode: scanMode
            )
            updateSummary(
                totalAssets: assets.count,
                requestedAssets: filteredAssets.count,
                analyzedAssets: 0,
                groupCount: 0,
                diagnostics: diagnostics
            )
            return []
        }

        let groups = groupingStrategy.buildGroups(
            from: loadResult.candidates,
            within: filteredAssets.map(SimilarPhotoAssetSnapshot.init)
        )
        let diagnostics = makeDiagnostics(
            requestedAssets: filteredAssets.count,
            usableAssets: loadResult.candidates.count,
            extractionDiagnostics: loadResult.extractionDiagnostics,
            fallbackRan: false,
            fallbackUsableCandidateCount: 0,
            groupCount: groups.count,
            scanMode: scanMode
        )
        updateSummary(
            totalAssets: assets.count,
            requestedAssets: filteredAssets.count,
            analyzedAssets: loadResult.candidates.count,
            groupCount: groups.count,
            diagnostics: diagnostics
        )
        return groups
    }

    func loadCandidates(from assets: [PHAsset], scanMode: SimilarScanMode) async -> CandidateLoadResult {
        var candidates: [SimilarPhotoCandidate] = []
        candidates.reserveCapacity(assets.count)
        var diagnostics = SimilarFeatureExtractionDiagnostics.zero

        for asset in assets {
            let result = await featureExtractionResult(for: asset, scanMode: scanMode)
            diagnostics = diagnostics.appending(result)
            guard case let .usable(observation) = result else { continue }
            candidates.append(SimilarPhotoCandidate(asset: asset, observation: observation))
        }

        return CandidateLoadResult(candidates: candidates, extractionDiagnostics: diagnostics)
    }

    func featureExtractionResult(for asset: PHAsset, scanMode: SimilarScanMode) async -> SimilarFeatureExtractionResult {
        await SimilarFeatureExtractor(
            imageManager: imageManager,
            targetSize: thresholds.targetSize,
            isNetworkAccessAllowed: scanMode.isNetworkAccessAllowed
        ).extractFeaturePrint(for: asset)
    }

    func featureExtractionResult(for asset: PHAsset, targetSize: CGSize, scanMode: SimilarScanMode) async -> SimilarFeatureExtractionResult {
        await SimilarFeatureExtractor(
            imageManager: imageManager,
            targetSize: targetSize,
            isNetworkAccessAllowed: scanMode.isNetworkAccessAllowed
        ).extractFeaturePrint(for: asset)
    }

    func metadataSnapshot(for asset: PHAsset) -> SimilarReviewMetadataSnapshot {
        SimilarReviewMetadataSnapshot(assetSnapshot: SimilarPhotoAssetSnapshot(asset: asset))
    }

    func metadataSnapshots(for assets: [PHAsset]) -> [String: SimilarReviewMetadataSnapshot] {
        Dictionary(uniqueKeysWithValues: assets.map { asset in
            (asset.localIdentifier, SimilarReviewMetadataSnapshot(assetSnapshot: SimilarPhotoAssetSnapshot(asset: asset)))
        })
    }

    func makeDiagnostics(
        requestedAssets: Int,
        usableAssets: Int,
        extractionDiagnostics: SimilarFeatureExtractionDiagnostics,
        fallbackRan: Bool,
        fallbackUsableCandidateCount: Int,
        groupCount: Int,
        scanMode: SimilarScanMode
    ) -> SimilarAnalysisDiagnostics {
        SimilarAnalysisDiagnostics.make(
            requestedCandidateCount: requestedAssets,
            usableCandidateCount: usableAssets,
            extractionDiagnostics: extractionDiagnostics,
            fallbackRan: fallbackRan,
            fallbackUsableCandidateCount: fallbackUsableCandidateCount,
            groupCount: groupCount,
            scanMode: scanMode
        )
    }

    func updateSummary(
        totalAssets: Int,
        requestedAssets: Int,
        analyzedAssets: Int,
        groupCount: Int,
        diagnostics: SimilarAnalysisDiagnostics
    ) {
        lastSummary = Summary(
            totalAssets: totalAssets,
            requestedAssets: requestedAssets,
            analyzedAssets: analyzedAssets,
            groupCount: groupCount,
            diagnostics: diagnostics
        )
    }
}
