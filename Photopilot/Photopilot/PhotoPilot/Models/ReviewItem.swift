import Foundation
import CoreGraphics

struct SimilarRecommendationContext: Hashable, Codable {
    let creationDate: Date?
    let pixelWidth: Int
    let pixelHeight: Int

    var pixelArea: Int64 {
        Int64(pixelWidth) * Int64(pixelHeight)
    }
}

enum SimilarRecommendationRole: String, Hashable, Codable {
    case keepCandidate
    case reviewCandidate
    case none
}

enum SimilarRecommendationReason: String, Hashable, Codable {
    case higherResolution
    case lowerResolutionAlternate
}

struct SimilarItemRecommendation: Hashable, Codable {
    let role: SimilarRecommendationRole
    let reason: SimilarRecommendationReason?
}

struct ReviewItem: Identifiable, Hashable {
    enum MediaKind: String, Hashable {
        case image
        case video

        var title: String {
            switch self {
            case .image:
                return "Image"
            case .video:
                return "Video"
            }
        }
    }

    enum ReviewReason: Hashable {
        case similar(groupTitle: String)
        case screenshot
        case largeVideo
        case storageFocus(source: ReviewCategoryKind)
    }

    enum GuidanceTone: Hashable {
        case quickWin
        case compareSet
        case storageImpact
    }

    let id: String
    let localIdentifier: String
    let title: String
    let subtitle: String
    let createdAt: Date
    let mediaKind: MediaKind
    let duration: TimeInterval?
    let durationText: String?
    let fileSizeText: String?
    let impactScore: Double?
    let detailText: String
    let reviewReason: ReviewReason
    let emphasisText: String?
    let similarRecommendation: SimilarItemRecommendation?
    let similarRecommendationContext: SimilarRecommendationContext?
    let similarGroupPreferredLocalIdentifier: String?

    var similarRecommendationRole: SimilarRecommendationRole {
        similarRecommendation?.role ?? .none
    }

    var isSimilarKeepCandidate: Bool {
        similarRecommendationRole == .keepCandidate
    }

    var isSimilarReviewCandidate: Bool {
        similarRecommendationRole == .reviewCandidate
    }

    var hasSimilarRecommendation: Bool {
        similarRecommendation != nil && similarRecommendationRole != .none
    }

    var similarPixelArea: Int64? {
        similarRecommendationContext?.pixelArea
    }

    var preferredSimilarKeepIdentifier: String? {
        similarGroupPreferredLocalIdentifier
    }

    var shouldAppearFirstInSimilarSet: Bool {
        guard let preferredSimilarKeepIdentifier else { return false }
        return localIdentifier == preferredSimilarKeepIdentifier
    }

    var similarRecommendationBadgeText: String? {
        switch similarRecommendationRole {
        case .reviewCandidate:
            return "Recommended to review"
        case .keepCandidate:
            return "Best match in set"
        case .none:
            return nil
        }
    }

    var similarRecommendationDetailText: String? {
        guard let similarRecommendation else { return nil }

        switch similarRecommendation.role {
        case .reviewCandidate:
            return "Suggested to review first because it appears to be a lower-resolution alternate in this similar set."
        case .keepCandidate:
            return "This looks like the strongest match in the set based on simple on-device metadata, mainly resolution."
        case .none:
            return nil
        }
    }

    var similarRecommendationReasonText: String? {
        guard let reason = similarRecommendation?.reason else { return nil }

        switch reason {
        case .higherResolution:
            return "Higher resolution than the other shots in this set."
        case .lowerResolutionAlternate:
            return "Lower resolution than the other shots in this set."
        }
    }

    var similarRecommendationMetadataText: String? {
        guard hasSimilarRecommendation else { return nil }
        return "Suggestions use similarity and simple metadata from the same moment, not visual perfection analysis."
    }

    var similarRecommendationAccessoryText: String? {
        guard hasSimilarRecommendation else { return nil }

        let width = similarRecommendationContext?.pixelWidth ?? 0
        let height = similarRecommendationContext?.pixelHeight ?? 0
        guard width > 0, height > 0 else { return similarRecommendationReasonText }

        if let reasonText = similarRecommendationReasonText {
            return "\(width)×\(height) • \(reasonText)"
        }

        return "\(width)×\(height)"
    }

    var reviewReasonText: String {
        reviewReason.text.detailText
    }

    var infoTitle: String {
        reviewReason.text.title
    }

    var guidanceTone: GuidanceTone {
        switch reviewReason {
        case .similar:
            return .compareSet
        case .screenshot:
            return .quickWin
        case .largeVideo, .storageFocus:
            return .storageImpact
        }
    }

    var guidanceLabel: String {
        guidanceTone.labelText
    }

    var categoryReasonText: String {
        reviewReason.text.detailText
    }
}

enum ReviewSortOption: String, CaseIterable, Identifiable {
    case newestFirst
    case oldestFirst
    case longestFirst
    case largestGroupFirst

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newestFirst:
            return "Newest first"
        case .oldestFirst:
            return "Oldest first"
        case .longestFirst:
            return "Longest first"
        case .largestGroupFirst:
            return "Largest set"
        }
    }

    static func options(for kind: ReviewCategoryKind) -> [ReviewSortOption] {
        switch kind {
        case .similar:
            return [.largestGroupFirst, .newestFirst]
        case .screenshots:
            return [.newestFirst, .oldestFirst]
        case .largeVideos, .storageFocus:
            return [.longestFirst]
        }
    }
}

extension ReviewCategoryKind {
    var defaultSortOption: ReviewSortOption {
        switch self {
        case .similar:
            return .largestGroupFirst
        case .screenshots:
            return .newestFirst
        case .largeVideos, .storageFocus:
            return .longestFirst
        }
    }
}

extension ReviewItem.ReviewReason {
    static func from(kind: ReviewCategoryKind, groupTitle: String? = nil) -> Self {
        switch kind {
        case .similar:
            return .similar(groupTitle: groupTitle ?? "this similar set")
        case .screenshots:
            return .screenshot
        case .largeVideos:
            return .largeVideo
        case .storageFocus:
            return .storageFocus(source: .largeVideos)
        }
    }

    var storageContextKind: ReviewCategoryKind {
        switch self {
        case .similar:
            return .similar
        case .screenshot:
            return .screenshots
        case .largeVideo:
            return .largeVideos
        case .storageFocus(let source):
            return source
        }
    }
}

extension ReviewItem {
    static func emphasis(for kind: ReviewCategoryKind, duration: TimeInterval?) -> String? {
        switch kind {
        case .similar:
            return "Compare and keep the best shot"
        case .screenshots:
            return "Fastest to review"
        case .largeVideos:
            if let duration, duration >= 120 {
                return "High impact"
            }
            return "Longer video"
        case .storageFocus:
            if let duration, duration >= 120 {
                return "Storage win"
            }
            return "Higher impact"
        }
    }

    static func applySort(_ option: ReviewSortOption, to items: [ReviewItem]) -> [ReviewItem] {
        switch option {
        case .newestFirst:
            return items.sorted { $0.createdAt > $1.createdAt }
        case .oldestFirst:
            return items.sorted { $0.createdAt < $1.createdAt }
        case .longestFirst:
            return items.sorted {
                if ($0.impactScore ?? 0) == ($1.impactScore ?? 0) {
                    if ($0.duration ?? 0) == ($1.duration ?? 0) {
                        return $0.createdAt > $1.createdAt
                    }
                    return ($0.duration ?? 0) > ($1.duration ?? 0)
                }
                return ($0.impactScore ?? 0) > ($1.impactScore ?? 0)
            }
        case .largestGroupFirst:
            return items.sorted { $0.createdAt > $1.createdAt }
        }
    }
}

extension SimilarPhotoGroup {
    var itemCountText: String {
        "\(items.count) photos"
    }

    var guidanceText: String {
        if hasRecommendation {
            return "Review the suggested lower-priority shots first. Final choice stays yours."
        }
        return "Review this set together and keep the clearest or most meaningful shot."
    }

    var recommendationBadgeText: String? {
        guard hasRecommendation else { return nil }
        return suggestedReviewCount == 1 ? "1 suggested" : "\(suggestedReviewCount) suggested"
    }

    func sorted(using option: ReviewSortOption) -> SimilarPhotoGroup {
        let sortedItems = ReviewItem.applySort(option, to: items)

        if option == .largestGroupFirst, hasRecommendation {
            return SimilarPhotoGroup(
                id: orderedItems[0].id,
                title: title,
                subtitle: subtitle,
                items: orderedItems,
                recommendation: recommendation
            )
        }

        return SimilarPhotoGroup(
            id: sortedItems[0].id,
            title: title,
            subtitle: subtitle,
            items: sortedItems,
            recommendation: recommendation
        )
    }
}

extension Array where Element == SimilarPhotoGroup {
    func sorted(using option: ReviewSortOption) -> [SimilarPhotoGroup] {
        switch option {
        case .largestGroupFirst:
            return sorted {
                if $0.items.count == $1.items.count {
                    return ($0.items.first?.createdAt ?? .distantPast) > ($1.items.first?.createdAt ?? .distantPast)
                }
                return $0.items.count > $1.items.count
            }
        case .newestFirst:
            return sorted { ($0.items.first?.createdAt ?? .distantPast) > ($1.items.first?.createdAt ?? .distantPast) }
        case .oldestFirst:
            return sorted { ($0.items.first?.createdAt ?? .distantPast) < ($1.items.first?.createdAt ?? .distantPast) }
        case .longestFirst:
            return self
        }
    }
}
