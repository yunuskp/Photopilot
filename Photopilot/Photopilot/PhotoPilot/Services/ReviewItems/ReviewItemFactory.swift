import Foundation
import Photos

struct ReviewItemFactory {
    let largeVideoScorer: LargeVideoScorer

    private let fileSizeFormatter: ByteCountFormatter = {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useGB]
        formatter.countStyle = .file
        formatter.includesUnit = true
        formatter.isAdaptive = true
        return formatter
    }()

    private let largeVideoHeroThreshold: Double = 340
    private let largeVideoPremiumThreshold: Double = 235
    private let strongResolutionThreshold = 4_000_000
    private let ultraResolutionThreshold = 8_000_000
    private let heroDurationThreshold: TimeInterval = 5 * 60
    private let premiumDurationThreshold: TimeInterval = 2 * 60

    func makeReviewItem(
        from asset: PHAsset,
        kind: ReviewCategoryKind,
        groupTitle: String? = nil,
        source: ReviewSource
    ) -> ReviewItem {
        makeReviewItem(
            from: asset,
            kind: kind,
            metadata: nil,
            similarRecommendation: nil,
            preferredSimilarKeepIdentifier: nil,
            groupTitle: groupTitle,
            source: source
        )
    }

    func makeReviewItem(
        from asset: PHAsset,
        kind: ReviewCategoryKind,
        metadata: SimilarReviewMetadataSnapshot?,
        similarRecommendation: SimilarItemRecommendation? = nil,
        preferredSimilarKeepIdentifier: String? = nil,
        groupTitle: String? = nil,
        source: ReviewSource
    ) -> ReviewItem {
        let createdAt = metadata?.creationDate ?? asset.creationDate ?? .distantPast
        let duration = asset.mediaType == .video ? asset.duration : nil
        let durationText = duration.flatMap(formatDuration)
        let fileSizeText = asset.mediaType == .video ? fileSizeText(for: asset) : nil

        switch kind {
        case .similar:
            let groupSize = source.groupSize
            return ReviewItem(
                id: asset.localIdentifier,
                localIdentifier: asset.localIdentifier,
                title: groupSize ?? 0 >= 4 ? "Compare Similar Photos" : "Similar Photo",
                subtitle: subtitle(createdAt: metadata?.creationDate ?? asset.creationDate),
                createdAt: createdAt,
                mediaKind: .image,
                duration: nil,
                durationText: nil,
                fileSizeText: nil,
                impactScore: nil,
                detailText: similarPhotoDetailText(
                    width: metadata?.pixelWidth ?? asset.pixelWidth,
                    height: metadata?.pixelHeight ?? asset.pixelHeight
                ),
                reviewReason: .from(kind: .similar, groupTitle: groupTitle),
                emphasisText: similarPhotoEmphasisText(groupSize: groupSize),
                similarRecommendation: similarRecommendation,
                similarRecommendationContext: metadata?.recommendationContext,
                similarGroupPreferredLocalIdentifier: preferredSimilarKeepIdentifier
            )
        case .screenshots:
            return ReviewItem(
                id: asset.localIdentifier,
                localIdentifier: asset.localIdentifier,
                title: "Screenshot",
                subtitle: subtitle(createdAt: asset.creationDate),
                createdAt: createdAt,
                mediaKind: .image,
                duration: nil,
                durationText: nil,
                fileSizeText: nil,
                impactScore: nil,
                detailText: screenshotDetailText(for: asset),
                reviewReason: .from(kind: .screenshots),
                emphasisText: screenshotEmphasisText(),
                similarRecommendation: nil,
                similarRecommendationContext: nil,
                similarGroupPreferredLocalIdentifier: nil
            )
        case .largeVideos:
            let score = source.largeVideoScore ?? largeVideoScorer.estimatedScore(for: asset)
            return ReviewItem(
                id: asset.localIdentifier,
                localIdentifier: asset.localIdentifier,
                title: largeVideoTitle(for: asset, score: score),
                subtitle: subtitle(createdAt: asset.creationDate),
                createdAt: createdAt,
                mediaKind: .video,
                duration: duration,
                durationText: durationText,
                fileSizeText: largeVideoInfoLine(for: asset, fileSizeText: fileSizeText),
                impactScore: score,
                detailText: largeVideoDetailText(for: asset, score: score, fileSizeText: fileSizeText),
                reviewReason: .from(kind: .largeVideos),
                emphasisText: largeVideoEmphasisText(for: asset, score: score),
                similarRecommendation: nil,
                similarRecommendationContext: nil,
                similarGroupPreferredLocalIdentifier: nil
            )
        case .storageFocus:
            let score = source.largeVideoScore ?? largeVideoScorer.estimatedScore(for: asset)
            let baseKind: ReviewCategoryKind
            if asset.mediaType == .video {
                baseKind = .largeVideos
            } else if asset.mediaSubtypes.contains(.photoScreenshot) {
                baseKind = .screenshots
            } else {
                baseKind = .similar
            }

            let baseItem = makeReviewItem(
                from: asset,
                kind: baseKind,
                metadata: metadata,
                similarRecommendation: similarRecommendation,
                preferredSimilarKeepIdentifier: preferredSimilarKeepIdentifier,
                groupTitle: groupTitle,
                source: source
            )

            return ReviewItem(
                id: baseItem.id,
                localIdentifier: baseItem.localIdentifier,
                title: baseItem.title,
                subtitle: baseItem.subtitle,
                createdAt: baseItem.createdAt,
                mediaKind: baseItem.mediaKind,
                duration: baseItem.duration,
                durationText: baseItem.durationText,
                fileSizeText: baseItem.fileSizeText,
                impactScore: score,
                detailText: baseItem.detailText,
                reviewReason: .storageFocus(source: baseKind),
                emphasisText: storageFocusEmphasisText(for: baseKind),
                similarRecommendation: nil,
                similarRecommendationContext: nil,
                similarGroupPreferredLocalIdentifier: nil
            )
        }
    }

    private func subtitle(createdAt: Date?) -> String {
        if let createdAt {
            return createdAt.formatted(date: .abbreviated, time: .omitted)
        }
        return "Unknown date"
    }

    private func screenshotDetailText(for asset: PHAsset) -> String {
        "\(Int(asset.pixelWidth))×\(Int(asset.pixelHeight)) • Detected directly as a screenshot"
    }

    private func similarPhotoDetailText(width: Int, height: Int) -> String {
        "\(width)×\(height) • Compared with nearby shots on device"
    }

    private func screenshotEmphasisText() -> String {
        "Quickest to clear"
    }

    private func storageFocusEmphasisText(for kind: ReviewCategoryKind) -> String {
        switch kind {
        case .screenshots:
            return "Quick win"
        case .largeVideos:
            return "Storage win"
        case .similar:
            return "Bigger set"
        case .storageFocus:
            return "Storage win"
        }
    }

    private func similarPhotoEmphasisText(groupSize: Int?) -> String {
        if let groupSize, groupSize >= 4 {
            return "Larger compare set"
        }
        return "Compare and keep the best shot"
    }

    private func largeVideoEmphasisText(for asset: PHAsset, score: Double) -> String {
        if score >= largeVideoHeroThreshold || score >= largeVideoPremiumThreshold {
            return "Storage win"
        }
        if asset.duration >= premiumDurationThreshold || asset.pixelWidth * asset.pixelHeight >= strongResolutionThreshold {
            return "High impact"
        }
        return "Review"
    }

    private func largeVideoTitle(for asset: PHAsset, score: Double) -> String {
        if score >= largeVideoHeroThreshold || asset.duration >= heroDurationThreshold {
            return "Video"
        }
        if score >= largeVideoPremiumThreshold || asset.pixelWidth * asset.pixelHeight >= ultraResolutionThreshold {
            return "Video"
        }
        return "Video"
    }

    private func formatDuration(_ duration: TimeInterval) -> String? {
        guard duration > 0 else { return nil }

        let totalSeconds = Int(duration.rounded())
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }

        return String(format: "%d:%02d", minutes, seconds)
    }

    private func fileSizeText(for asset: PHAsset) -> String? {
        let resources = PHAssetResource.assetResources(for: asset)
        guard let resource = resources.first else { return nil }
        guard let fileSize = resource.value(forKey: "fileSize") as? CLong else { return nil }
        guard fileSize > 0 else { return nil }
        return fileSizeFormatter.string(fromByteCount: Int64(fileSize))
    }

    private func roundedImpactScore(_ score: Double) -> Int {
        Int((score / 5).rounded() * 5)
    }

    private func largeVideoDetailText(for asset: PHAsset, score: Double, fileSizeText: String?) -> String {
        let width = Int(asset.pixelWidth)
        let height = Int(asset.pixelHeight)
        var parts = ["\(width)×\(height)"]

        if let fileSizeText {
            parts.append(fileSizeText)
        }

        if let durationText = formatDuration(asset.duration) {
            parts.append(durationText)
        }

        parts.append("Impact score \(roundedImpactScore(score))")

        if asset.mediaSubtypes.contains(.videoHighFrameRate) {
            parts.append("High frame rate")
        } else if asset.pixelHeight > asset.pixelWidth {
            parts.append("Portrait video")
        } else if asset.pixelWidth * asset.pixelHeight >= ultraResolutionThreshold {
            parts.append("High resolution")
        }

        parts.append("Estimated from duration and resolution")
        return parts.joined(separator: " • ")
    }

    private func largeVideoInfoLine(for asset: PHAsset, fileSizeText: String?) -> String {
        let dimensionsText = "\(Int(asset.pixelWidth))×\(Int(asset.pixelHeight))"
        if let fileSizeText {
            return "\(dimensionsText) • \(fileSizeText)"
        }
        return dimensionsText
    }
}

enum ReviewSource {
    case standard
    case similar(groupSize: Int)
    case largeVideo(score: Double)

    var groupSize: Int? {
        switch self {
        case .similar(let groupSize):
            return groupSize
        default:
            return nil
        }
    }

    var largeVideoScore: Double? {
        switch self {
        case .largeVideo(let score):
            return score
        default:
            return nil
        }
    }
}
