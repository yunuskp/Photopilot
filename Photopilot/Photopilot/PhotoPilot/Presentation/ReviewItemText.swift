struct ReviewReasonText {
    let title: String
    let detailText: String
}

extension ReviewItem.ReviewReason {
    var text: ReviewReasonText {
        switch self {
        case .similar(let groupTitle):
            return ReviewReasonText(
                title: "Similar set",
                detailText: "Shown because it appears in \(groupTitle.lowercased()) with other visually related photos from the same general moment. Similar suggestions use simple on-device metadata and are meant to guide review, not judge image quality."
            )
        case .screenshot:
            return ReviewReasonText(
                title: "Screenshot",
                detailText: "Shown because your photo library identified it as a screenshot, which is usually a fast category to review."
            )
        case .largeVideo:
            return ReviewReasonText(
                title: "High-impact video",
                detailText: "Shown because its duration and resolution suggest it may have more storage impact than an average clip."
            )
        case .storageFocus(let source):
            switch source {
            case .largeVideos:
                return ReviewReasonText(
                    title: "Storage pick",
                    detailText: "Shown because this video looks like one of the stronger opportunities to reclaim space first."
                )
            case .similar:
                return ReviewReasonText(
                    title: "Storage pick",
                    detailText: "Shown because this similar-photo set may let you remove multiple lookalike shots from one moment."
                )
            case .screenshots:
                return ReviewReasonText(
                    title: "Storage pick",
                    detailText: "Shown because this screenshot appears to be one of the bigger cleanup candidates right now."
                )
            case .storageFocus:
                return ReviewReasonText(
                    title: "Storage pick",
                    detailText: "Shown because it stands out as a high-impact cleanup candidate."
                )
            }
        }
    }
}

extension ReviewItem.GuidanceTone {
    var labelText: String {
        switch self {
        case .quickWin:
            return "Quick decision"
        case .compareSet:
            return "Compare this set"
        case .storageImpact:
            return "Review for impact"
        }
    }
}
