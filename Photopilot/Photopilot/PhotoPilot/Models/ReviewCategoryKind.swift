enum ReviewCategoryKind: String, CaseIterable, Hashable, Identifiable {
    case similar
    case screenshots
    case largeVideos
    case storageFocus

    var id: String { rawValue }

    var title: String { text.title }

    var subtitle: String { text.subtitle }

    var guidanceLabel: String { text.guidanceLabel }

    var guidanceDescription: String { text.guidanceDescription }

    var dashboardLeadText: String { text.dashboardLeadText }

    var selectionDescription: String { text.selectionDescription }

    var emptyStateMessage: String { text.emptyStateMessage }

    var systemImageName: String { text.systemImageName }

    var emptyTitle: String { text.emptyTitle }
}
