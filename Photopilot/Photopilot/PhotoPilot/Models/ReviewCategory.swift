struct ReviewCategory: Identifiable, Hashable {
    let kind: ReviewCategoryKind
    let itemCount: Int
    let previewLocalIdentifier: String?

    var id: ReviewCategoryKind { kind }
    var title: String { kind.title }
    var subtitle: String { kind.subtitle }
    var systemImageName: String { kind.systemImageName }
    var guidanceLabel: String { kind.guidanceLabel }
    var guidanceDescription: String { kind.guidanceDescription }
    var dashboardLeadText: String { kind.dashboardLeadText }
    var selectionDescription: String { kind.selectionDescription }
    var emptyStateMessage: String { kind.emptyStateMessage }

    var dashboardCardTitle: String {
        switch kind {
        case .similar:
            return "Similar"
        case .screenshots:
            return "Screenshots"
        case .largeVideos:
            return "Large Videos"
        case .storageFocus:
            return "Free Up Space"
        }
    }

    var dashboardCardSubtitle: String {
        switch kind {
        case .similar:
            return "Review lookalike shots"
        case .screenshots:
            return "Clear out saved captures"
        case .largeVideos:
            return "Check bigger clips first"
        case .storageFocus:
            return "Start with highest-impact picks"
        }
    }
}
