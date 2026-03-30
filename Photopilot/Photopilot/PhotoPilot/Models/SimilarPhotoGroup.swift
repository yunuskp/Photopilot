struct SimilarGroupRecommendation: Hashable, Codable {
    let preferredKeepLocalIdentifier: String?
    let suggestedReviewCount: Int

    var hasConfidentRecommendation: Bool {
        preferredKeepLocalIdentifier != nil && suggestedReviewCount > 0
    }
}

struct SimilarPhotoGroup: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let items: [ReviewItem]
    let recommendation: SimilarGroupRecommendation?

    var preferredKeepLocalIdentifier: String? {
        recommendation?.preferredKeepLocalIdentifier
    }

    var hasRecommendation: Bool {
        recommendation?.hasConfidentRecommendation ?? false
    }

    var suggestedReviewCount: Int {
        recommendation?.suggestedReviewCount ?? 0
    }

    var orderedItems: [ReviewItem] {
        guard let preferredKeepLocalIdentifier else { return items }

        return items.sorted { lhs, rhs in
            let lhsIsPreferred = lhs.localIdentifier == preferredKeepLocalIdentifier
            let rhsIsPreferred = rhs.localIdentifier == preferredKeepLocalIdentifier

            if lhsIsPreferred != rhsIsPreferred {
                return lhsIsPreferred
            }

            if lhs.isSimilarReviewCandidate != rhs.isSimilarReviewCandidate {
                return !lhs.isSimilarReviewCandidate
            }

            return lhs.createdAt > rhs.createdAt
        }
    }

    var coverItem: ReviewItem {
        orderedItems[0]
    }

    func withUpdatedItems(_ items: [ReviewItem]) -> SimilarPhotoGroup {
        SimilarPhotoGroup(
            id: items[0].id,
            title: title,
            subtitle: subtitle,
            items: items,
            recommendation: recommendation
        )
    }

    func removingItem(withLocalIdentifier localIdentifier: String) -> SimilarPhotoGroup? {
        removingItems(withLocalIdentifiers: [localIdentifier])
    }

    func removingItems(withLocalIdentifiers localIdentifiers: Set<String>) -> SimilarPhotoGroup? {
        let remainingItems = items.filter { !localIdentifiers.contains($0.localIdentifier) }
        guard remainingItems.count >= 2 else { return nil }

        return SimilarPhotoGroup(
            id: remainingItems[0].id,
            title: title,
            subtitle: subtitle,
            items: remainingItems,
            recommendation: recommendation
        )
    }

    func removingItems(withLocalIdentifiers localIdentifiers: [String]) -> SimilarPhotoGroup? {
        removingItems(withLocalIdentifiers: Set(localIdentifiers))
    }
}
