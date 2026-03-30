import SwiftUI

struct ReviewListView: View {
    let kind: ReviewCategoryKind

    @State private var viewModel: ReviewListViewModel
    @State private var pendingDeleteItem: ReviewItem?
    @State private var pendingDeleteGroup: SimilarPhotoGroup?
    @State private var isShowingDeleteItemConfirmation = false
    @State private var isShowingDeleteGroupConfirmation = false
    @State private var isShowingDeleteSelectedConfirmation = false

    init(kind: ReviewCategoryKind, viewModel: ReviewListViewModel) {
        self.kind = kind
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            if viewModel.isLoading {
                LoadingStateView()
            } else if let errorMessage = viewModel.errorMessage {
                MessageStateView(title: "Something went wrong", message: errorMessage)
            } else if kind == .similar {
                similarGroupsView
            } else if viewModel.items.isEmpty {
                MessageStateView(title: viewModel.emptyTitle, message: viewModel.emptyMessage)
            } else {
                listView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(uiColor: .systemBackground))
        .navigationTitle(viewModel.navigationTitleText)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.refresh()
        }
        .confirmationDialog("Delete item", isPresented: $isShowingDeleteItemConfirmation, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                guard let item = pendingDeleteItem else { return }
                Task {
                    await viewModel.delete(item: item)
                    pendingDeleteItem = nil
                }
            }
            Button("Cancel", role: .cancel) {
                pendingDeleteItem = nil
            }
        } message: {
            Text("This will move the selected item to Recently Deleted in Photos.")
        }
        .confirmationDialog("Delete group", isPresented: $isShowingDeleteGroupConfirmation, titleVisibility: .visible) {
            Button("Delete all", role: .destructive) {
                guard let group = pendingDeleteGroup else { return }
                Task {
                    await viewModel.delete(items: group.items)
                    pendingDeleteGroup = nil
                }
            }
            Button("Cancel", role: .cancel) {
                pendingDeleteGroup = nil
            }
        } message: {
            Text("This will move the selected items to Recently Deleted in Photos.")
        }
        .confirmationDialog("Delete selected items", isPresented: $isShowingDeleteSelectedConfirmation, titleVisibility: .visible) {
            Button(viewModel.deleteSelectedButtonTitle, role: .destructive) {
                Task {
                    await viewModel.deleteSelectedItems()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(viewModel.selectionConfirmationMessage)
        }
    }

    private func detailView(for item: ReviewItem) -> AnyView {
        AnyView(ReviewDetailView(item: item, viewModel: viewModel.makeDetailViewModel(for: item)))
    }

    private var headerPanel: some View {
        ReviewListHeaderPanel(
            helperTitle: viewModel.helperTitle,
            helperSupportText: viewModel.helperSupportText,
            selectionButtonTitle: viewModel.selectionButtonTitle,
            availableSortOptions: viewModel.availableSortOptions,
            selectedSortOption: $viewModel.selectedSortOption,
            shouldShowSelectionBar: viewModel.shouldShowSelectionBar,
            selectedItemSummaryText: viewModel.selectedItemSummaryText,
            deleteSelectedCompactButtonTitle: viewModel.deleteSelectedCompactButtonTitle,
            deleteSelectedCountBadgeText: viewModel.deleteSelectedCountBadgeText,
            hasSelectedItems: viewModel.hasSelectedItems,
            categorySecondLineText: viewModel.categorySecondLineText,
            categoryThirdLineText: viewModel.categoryThirdLineText,
            categoryFourthLineText: viewModel.categoryFourthLineText,
            categoryHintText: viewModel.categoryHintText,
            shouldShowHeaderAction: viewModel.shouldShowHeaderAction,
            headerActionTitle: viewModel.headerActionTitle,
            isHeaderActionDisabled: viewModel.isHeaderActionDisabled,
            shouldShowHeaderActionProgress: viewModel.shouldShowHeaderActionProgress,
            onToggleSelectionMode: viewModel.toggleSelectionMode,
            onDeleteSelected: { isShowingDeleteSelectedConfirmation = true },
            onHeaderAction: {
                Task {
                    await viewModel.handleHeaderAction()
                }
            }
        )
    }

    private func listRow(for item: ReviewItem) -> some View {
        ReviewListRow(
            kind: kind,
            item: item,
            isSelectionMode: viewModel.isSelectionMode,
            isSelected: viewModel.isItemSelected(item),
            shouldShowListDetailText: viewModel.shouldShowListDetailText,
            title: kind == .largeVideos ? viewModel.largeVideoRowTitle : item.title,
            emphasisText: kind == .largeVideos ? nil : (item.similarRecommendationBadgeText ?? item.emphasisText),
            onSelect: { viewModel.toggleSelection(for: item) },
            destination: detailView(for: item)
        )
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            if viewModel.supportsSwipeActions {
                Button(role: .destructive) {
                    pendingDeleteItem = item
                    isShowingDeleteItemConfirmation = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
        .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
    }

    private var similarGroupsView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let postDeleteExperience = viewModel.postDeleteExperience {
                    PostDeleteInlineCard(
                        experience: postDeleteExperience,
                        onOpenPhotos: viewModel.openPhotosApp,
                        onContinue: viewModel.clearPostDeleteExperience
                    )
                }

                if viewModel.shouldShowHeaderPanel {
                    headerPanel
                }

                if viewModel.displayedSimilarGroups.isEmpty {
                    MessageStateView(title: viewModel.similarEmptyTitle, message: viewModel.emptyMessage)
                } else {
                    ForEach(viewModel.displayedSimilarGroups) { group in
                        SimilarPhotoGroupCard(
                            group: group,
                            isSelectionMode: viewModel.isSelectionMode,
                            isItemSelected: viewModel.isItemSelected,
                            onToggleSelection: viewModel.toggleSelection,
                            onDeleteItem: { item in
                                pendingDeleteItem = item
                                isShowingDeleteItemConfirmation = true
                            },
                            onDeleteGroup: {
                                pendingDeleteGroup = group
                                isShowingDeleteGroupConfirmation = true
                            },
                            destination: detailView(for:)
                        )
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
    }

    private var listView: some View {
        List {
            if let postDeleteExperience = viewModel.postDeleteExperience {
                PostDeleteInlineCard(
                    experience: postDeleteExperience,
                    onOpenPhotos: viewModel.openPhotosApp,
                    onContinue: viewModel.clearPostDeleteExperience
                )
                .listRowInsets(EdgeInsets(top: 12, leading: 20, bottom: 10, trailing: 20))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }

            headerPanel
                .listRowInsets(EdgeInsets(top: 12, leading: 20, bottom: 10, trailing: 20))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)

            if viewModel.shouldShowStorageFocusSimilarGroups {
                Section {
                    ForEach(viewModel.storageFocusSimilarGroups) { group in
                        SimilarPhotoGroupCard(
                            group: group,
                            isSelectionMode: viewModel.isSelectionMode,
                            isItemSelected: viewModel.isItemSelected,
                            onToggleSelection: viewModel.toggleSelection,
                            onDeleteItem: { item in
                                pendingDeleteItem = item
                                isShowingDeleteItemConfirmation = true
                            },
                            onDeleteGroup: {
                                pendingDeleteGroup = group
                                isShowingDeleteGroupConfirmation = true
                            },
                            destination: detailView(for:)
                        )
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                } header: {
                    Text("Similar groups")
                        .textCase(nil)
                }
            }

            ForEach(viewModel.shouldShowStorageFocusSimilarGroups ? viewModel.storageFocusPrimaryItems : viewModel.displayedItems) { item in
                listRow(for: item)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color(uiColor: .systemBackground))
    }
}
