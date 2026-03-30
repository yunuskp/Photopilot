struct ReviewCategoryText {
    let title: String
    let subtitle: String
    let guidanceLabel: String
    let guidanceDescription: String
    let dashboardLeadText: String
    let selectionDescription: String
    let emptyStateMessage: String
    let systemImageName: String
    let emptyTitle: String
}

extension ReviewCategoryKind {
    var text: ReviewCategoryText {
        switch self {
        case .similar:
            return ReviewCategoryText(
                title: "Similar Photos",
                subtitle: "Groups likely alternate shots from the same moment so you can keep the strongest one.",
                guidanceLabel: "Compare picks",
                guidanceDescription: "Best when you want help narrowing down bursts, retries, and repeated compositions.",
                dashboardLeadText: "PhotoPilot groups likely alternate shots so you can compare one moment at a time.",
                selectionDescription: "Selected from non-screenshot photos that look visually related and were taken close enough together to review as one moment.",
                emptyStateMessage: "PhotoPilot did not find enough visually related photo sets yet. This category only shows grouped shots that seem worth comparing together.",
                systemImageName: "square.on.square",
                emptyTitle: "No similar photo groups found"
            )
        case .screenshots:
            return ReviewCategoryText(
                title: "Screenshots",
                subtitle: "Usually the fastest category to review because screenshots are easy to recognize and decide on.",
                guidanceLabel: "Fastest to review",
                guidanceDescription: "A quick place to start when you want visible progress without much hesitation.",
                dashboardLeadText: "Start here when you want the clearest and quickest review decisions.",
                selectionDescription: "Selected directly from screenshots detected by your photo library.",
                emptyStateMessage: "Your library does not currently contain screenshots to review.",
                systemImageName: "camera.viewfinder",
                emptyTitle: "No screenshots found"
            )
        case .largeVideos:
            return ReviewCategoryText(
                title: "Videos",
                subtitle: "Surfaces longer or higher-resolution videos that are more likely to have storage impact.",
                guidanceLabel: "Likely storage wins",
                guidanceDescription: "Focus here when you want PhotoPilot to surface videos that may take more space than average.",
                dashboardLeadText: "Use this to review videos that look more likely to matter for storage, not just clips over a fixed length.",
                selectionDescription: "Selected using an on-device impact heuristic based on duration and resolution, rather than exact file size.",
                emptyStateMessage: "PhotoPilot did not find videos that stand out enough on duration and resolution to surface here right now.",
                systemImageName: "video",
                emptyTitle: "No high-impact videos found"
            )
        case .storageFocus:
            return ReviewCategoryText(
                title: "Free Up Space",
                subtitle: "Brings together the review candidates most likely to help you reclaim space first.",
                guidanceLabel: "Highest impact first",
                guidanceDescription: "A focused pass across your highest-impact review candidates so you can clear meaningful space sooner.",
                dashboardLeadText: "Use this mode when your goal is simple: free up space with the strongest candidates first.",
                selectionDescription: "Selected from PhotoPilot’s strongest storage-related signals, combining high-impact videos and larger similar-photo opportunities.",
                emptyStateMessage: "PhotoPilot did not find enough high-impact review candidates to build a focused space-saving pass right now.",
                systemImageName: "externaldrive.fill.badge.minus",
                emptyTitle: "No storage-focused candidates found"
            )
        }
    }
}
