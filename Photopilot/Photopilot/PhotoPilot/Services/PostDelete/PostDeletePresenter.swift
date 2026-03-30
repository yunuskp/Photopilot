struct PostDeletePresenter {
    func makeExperience(for summary: DeletionSummary, context: ReviewCategoryKind?) -> PostDeleteExperience? {
        guard summary.deletedCount > 0 else { return nil }

        let itemLabel = summary.deletedCount == 1 ? "item" : "items"
        let title = summary.deletedCount == 1 ? "Deleted" : "Deleted \(summary.deletedCount) items"
        let message: String

        if let reclaimedSizeText = summary.reclaimedSizeText {
            message = "Deleted \(summary.deletedCount) \(itemLabel) • Freed about \(reclaimedSizeText)"
        } else {
            message = "Deleted \(summary.deletedCount) \(itemLabel)"
        }

        let recoveryMessage: String
        switch context {
        case .screenshots:
            recoveryMessage = "The screenshot moved to Recently Deleted in Photos. You can recover it there if needed."
        case .largeVideos:
            recoveryMessage = "The video moved to Recently Deleted in Photos. You can recover it there if needed."
        case .similar:
            recoveryMessage = summary.deletedCount == 1
                ? "The photo moved to Recently Deleted in Photos. You can recover it there if needed."
                : "The photos moved to Recently Deleted in Photos. You can recover them there if needed."
        case .storageFocus:
            recoveryMessage = summary.deletedCount == 1
                ? "This cleanup candidate moved to Recently Deleted in Photos. You can recover it there if needed."
                : "These cleanup candidates moved to Recently Deleted in Photos. You can recover them there if needed."
        case .none:
            recoveryMessage = "The item moved to Recently Deleted in Photos. You can recover it there if needed."
        }

        return PostDeleteExperience(
            title: title,
            message: message,
            recoveryMessage: recoveryMessage,
            openPhotosTitle: "Open Photos",
            continueTitle: "Continue Reviewing"
        )
    }
}
