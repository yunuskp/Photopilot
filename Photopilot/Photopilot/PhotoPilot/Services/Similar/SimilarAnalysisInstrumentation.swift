import Foundation
import Photos
import Vision
#if os(iOS)
import UIKit
#endif

struct SimilarFeatureExtractionDiagnostics: Codable {
    let imageRequestFailureCount: Int
    let nilImageCount: Int
    let visionFailureCount: Int

    static let zero = SimilarFeatureExtractionDiagnostics(
        imageRequestFailureCount: 0,
        nilImageCount: 0,
        visionFailureCount: 0
    )

    var unusableCandidateCount: Int {
        imageRequestFailureCount + nilImageCount + visionFailureCount
    }

    func appending(_ result: SimilarFeatureExtractionResult) -> SimilarFeatureExtractionDiagnostics {
        switch result {
        case .usable:
            return self
        case .imageRequestFailed:
            return SimilarFeatureExtractionDiagnostics(
                imageRequestFailureCount: imageRequestFailureCount + 1,
                nilImageCount: nilImageCount,
                visionFailureCount: visionFailureCount
            )
        case .nilImage:
            return SimilarFeatureExtractionDiagnostics(
                imageRequestFailureCount: imageRequestFailureCount,
                nilImageCount: nilImageCount + 1,
                visionFailureCount: visionFailureCount
            )
        case .visionFailure:
            return SimilarFeatureExtractionDiagnostics(
                imageRequestFailureCount: imageRequestFailureCount,
                nilImageCount: nilImageCount,
                visionFailureCount: visionFailureCount + 1
            )
        }
    }
}

enum SimilarAnalysisOutcome: String, Codable {
    case groupsFound
    case noStrongMatches
    case insufficientUsableCandidates
    case noEligibleCandidates
}

struct SimilarAnalysisDiagnostics: Codable {
    let requestedCandidateCount: Int
    let usableCandidateCount: Int
    let imageRequestFailureCount: Int
    let nilImageCount: Int
    let visionFailureCount: Int
    let fallbackRan: Bool
    let fallbackUsableCandidateCount: Int
    let groupCount: Int
    let outcome: SimilarAnalysisOutcome
    let scanMode: SimilarScanMode

    static let empty = SimilarAnalysisDiagnostics(
        requestedCandidateCount: 0,
        usableCandidateCount: 0,
        imageRequestFailureCount: 0,
        nilImageCount: 0,
        visionFailureCount: 0,
        fallbackRan: false,
        fallbackUsableCandidateCount: 0,
        groupCount: 0,
        outcome: .noEligibleCandidates,
        scanMode: .fastLocal
    )

    static func make(
        requestedCandidateCount: Int,
        usableCandidateCount: Int,
        extractionDiagnostics: SimilarFeatureExtractionDiagnostics,
        fallbackRan: Bool,
        fallbackUsableCandidateCount: Int,
        groupCount: Int,
        scanMode: SimilarScanMode
    ) -> SimilarAnalysisDiagnostics {
        let outcome: SimilarAnalysisOutcome
        if groupCount > 0 {
            outcome = .groupsFound
        } else if requestedCandidateCount == 0 {
            outcome = .noEligibleCandidates
        } else if usableCandidateCount < 2 || (extractionDiagnostics.unusableCandidateCount > usableCandidateCount && usableCandidateCount < requestedCandidateCount) {
            outcome = .insufficientUsableCandidates
        } else {
            outcome = .noStrongMatches
        }

        return SimilarAnalysisDiagnostics(
            requestedCandidateCount: requestedCandidateCount,
            usableCandidateCount: usableCandidateCount,
            imageRequestFailureCount: extractionDiagnostics.imageRequestFailureCount,
            nilImageCount: extractionDiagnostics.nilImageCount,
            visionFailureCount: extractionDiagnostics.visionFailureCount,
            fallbackRan: fallbackRan,
            fallbackUsableCandidateCount: fallbackUsableCandidateCount,
            groupCount: groupCount,
            outcome: outcome,
            scanMode: scanMode
        )
    }

    var unavailablePreviewCount: Int {
        imageRequestFailureCount + nilImageCount + visionFailureCount
    }

    var isDegradedOrInconclusive: Bool {
        outcome == .insufficientUsableCandidates
    }
}

enum SimilarFeatureExtractionResult {
    case usable(VNFeaturePrintObservation)
    case imageRequestFailed
    case nilImage
    case visionFailure
}

struct SimilarFeatureExtractor {
    let imageManager: PHCachingImageManager
    let targetSize: CGSize
    let isNetworkAccessAllowed: Bool

    func extractFeaturePrint(for asset: PHAsset) async -> SimilarFeatureExtractionResult {
        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = isNetworkAccessAllowed

        return await withCheckedContinuation { (continuation: CheckedContinuation<SimilarFeatureExtractionResult, Never>) -> Void in
            var didResume = false

            _ = imageManager.requestImage(
                for: asset,
                targetSize: targetSize,
                contentMode: .aspectFit,
                options: options
            ) { image, info in
                let isCancelled = (info?[PHImageCancelledKey] as? Bool) ?? false
                let hasError = info?[PHImageErrorKey] != nil
                let isDegraded = (info?[PHImageResultIsDegradedKey] as? Bool) ?? false

                if isCancelled || hasError {
                    guard !didResume else { return }
                    didResume = true
                    continuation.resume(returning: .imageRequestFailed)
                    return
                }

                guard !isDegraded, let image, let cgImage = image.cgImage else {
                    if !isDegraded, image == nil {
                        guard !didResume else { return }
                        didResume = true
                        continuation.resume(returning: .nilImage)
                    }
                    return
                }

                let request = VNGenerateImageFeaturePrintRequest()
                let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])

                do {
                    try handler.perform([request])
                    guard let observation = request.results?.first as? VNFeaturePrintObservation else {
                        guard !didResume else { return }
                        didResume = true
                        continuation.resume(returning: .visionFailure)
                        return
                    }

                    guard !didResume else { return }
                    didResume = true
                    continuation.resume(returning: .usable(observation))
                } catch {
                    guard !didResume else { return }
                    didResume = true
                    continuation.resume(returning: .visionFailure)
                }
            }
        }
    }
}

struct SimilarAnalysisInstrumentation {
    let candidateCount: Int
    let duration: TimeInterval
    let cacheHit: Bool
    let groupsReturned: Int
    let batchStartIndex: Int
    let diagnostics: SimilarAnalysisDiagnostics?

    func log() {
        let durationText = String(format: "%.3f", duration)
        let diagnosticsText: String
        if let diagnostics {
            diagnosticsText = " mode=\(diagnostics.scanMode.rawValue) usable=\(diagnostics.usableCandidateCount) unavailable=\(diagnostics.unavailablePreviewCount) fallback=\(diagnostics.fallbackRan) outcome=\(diagnostics.outcome.rawValue)"
        } else {
            diagnosticsText = ""
        }

        print("[SimilarAnalysis] candidates=\(candidateCount) duration=\(durationText)s cacheHit=\(cacheHit) groups=\(groupsReturned) batchStart=\(batchStartIndex)\(diagnosticsText)")
    }
}
