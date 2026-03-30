import Foundation

struct ReviewDetailCopyBuilder {
    let item: ReviewItem

    var deleteButtonTitle: String {
        item.mediaKind == .video ? "Delete Video" : "Delete Photo"
    }

    var deleteConfirmationTitle: String {
        item.mediaKind == .video ? "Delete this video?" : "Delete this photo?"
    }

    var deleteConfirmationMessage: String {
        "It will move to Recently Deleted in Photos."
    }

    var deleteErrorMessage: String {
        "Unable to delete this item right now."
    }

    var createdAtText: String {
        item.createdAt.formatted(date: .abbreviated, time: .omitted)
    }

    var categoryReasonText: String {
        item.categoryReasonText
    }

    var primaryActionTitle: String {
        if case .screenshot = item.reviewReason {
            return "Open Screenshot in Photos"
        }

        return item.mediaKind == .video ? "Watch Full Screen" : "Open in Photos"
    }

    var primaryActionSubtitle: String {
        item.mediaKind == .video
            ? "View this video in a distraction-free player."
            : "Jump to Photos and decide what to keep there."
    }

    var primaryActionSystemImage: String {
        item.mediaKind == .video ? "play.rectangle.fill" : "photo.on.rectangle"
    }

    var reviewReasonSectionTitle: String {
        item.infoTitle
    }

    var mediaSummaryTitle: String {
        item.guidanceLabel
    }

    var mediaSummarySubtitle: String {
        switch item.reviewReason {
        case .similar:
            return "Compare this image with the rest of its set before deciding."
        case .screenshot:
            return "Screenshots are often quick to review and easy to clear out."
        case .largeVideo, .storageFocus:
            return "This item stands out as a stronger opportunity to reclaim storage when it is no longer needed."
        }
    }

    var destructiveHintText: String {
        "Deleting here moves the item to Recently Deleted in Photos, where you can recover it later if needed."
    }
}
