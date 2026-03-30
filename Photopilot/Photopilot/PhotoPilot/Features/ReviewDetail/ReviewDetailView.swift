import AVKit
import Combine
import Photos
import SwiftUI

struct ReviewDetailView: View {
    let item: ReviewItem

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ReviewDetailViewModel
    @State private var isPresentingVideoPlayer = false
    @State private var isShowingDeleteConfirmation = false
    @State private var isDeleting = false
    @State private var deleteErrorMessage: String?
    @State private var postDeleteExperience: PostDeleteExperience?

    init(item: ReviewItem, viewModel: ReviewDetailViewModel) {
        self.item = item
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        FullScreenContainer(showsIndicators: true) {
            MediaHeroPreview(item: item)

            DetailSummaryStrip(
                title: viewModel.mediaSummaryTitle,
                subtitle: viewModel.mediaSummarySubtitle,
                systemImage: item.mediaKind == .video ? "film.stack.fill" : "sparkles"
            )

            ReviewReasonCard(
                title: viewModel.reviewReasonSectionTitle,
                message: item.reviewReasonText
            )

            if let similarRecommendationText = item.similarRecommendationDetailText {
                ReviewReasonCard(
                    title: "Recommendation",
                    message: [similarRecommendationText, item.similarRecommendationMetadataText]
                        .compactMap { $0 }
                        .joined(separator: " ")
                )
            }

            DetailMetadataCard(rows: detailRows)

            DetailActionsCard {
                DetailActionRow(
                    title: viewModel.primaryActionTitle,
                    subtitle: viewModel.primaryActionSubtitle,
                    systemImage: viewModel.primaryActionSystemImage,
                    tint: .accentColor
                )

                ActionButton(
                    title: viewModel.primaryActionTitle,
                    systemImage: viewModel.primaryActionSystemImage
                ) {
                    primaryAction()
                }
            }

            if let deleteErrorMessage {
                InlineErrorView(message: deleteErrorMessage)
            }

            DetailPrimaryActionCard {
                DetailActionRow(
                    title: viewModel.deleteButtonTitle,
                    subtitle: viewModel.destructiveHintText,
                    systemImage: "trash",
                    tint: .red
                )

                ActionButton(
                    title: viewModel.deleteButtonTitle,
                    systemImage: "trash",
                    style: .destructive,
                    isLoading: isDeleting
                ) {
                    isShowingDeleteConfirmation = true
                }
                .disabled(isDeleting)
            }

            if let postDeleteExperience {
                PostDeleteExperienceCard(
                    experience: postDeleteExperience,
                    onOpenPhotos: {
                        viewModel.openInPhotos()
                        dismiss()
                    },
                    onContinue: {
                        self.postDeleteExperience = nil
                        dismiss()
                    }
                )
            }
        }
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $isPresentingVideoPlayer) {
            FullScreenVideoPlayer(localIdentifier: item.localIdentifier)
        }
        .confirmationDialog(viewModel.deleteConfirmationTitle, isPresented: $isShowingDeleteConfirmation, titleVisibility: .visible) {
            Button(viewModel.deleteButtonTitle, role: .destructive) {
                Task {
                    await deleteCurrentItem()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(viewModel.deleteConfirmationMessage)
        }
    }

    private var detailRows: [(String, String)] {
        var rows: [(String, String)] = [("Date", viewModel.createdAtText)]

        if let durationText = item.durationText {
            rows.append((item.mediaKind == .video ? "Length" : "Captured", durationText))
        }

        if let fileSizeText = item.fileSizeText {
            rows.append(("Size", fileSizeText))
        }

        if let impactScoreText {
            rows.append(("Score", impactScoreText))
        }

        if let similarAccessory = item.similarRecommendationAccessoryText,
           item.hasSimilarRecommendation {
            rows.append(("Suggested by", similarAccessory))
        }

        return rows
    }

    private var impactScoreText: String? {
        guard let impactScore = item.impactScore else { return nil }
        return "\(Int((impactScore / 5).rounded() * 5))"
    }

    private func primaryAction() {
        if item.mediaKind == .video {
            isPresentingVideoPlayer = true
        } else {
            viewModel.openInPhotos()
        }
    }

    private func deleteCurrentItem() async {
        guard !isDeleting else { return }
        isDeleting = true
        deleteErrorMessage = nil

        do {
            let summary = try await viewModel.delete()
            postDeleteExperience = viewModel.makePostDeleteExperience(for: summary)

            if postDeleteExperience == nil {
                dismiss()
            }
        } catch {
            deleteErrorMessage = viewModel.deleteErrorMessage
        }

        isDeleting = false
    }
}

private struct FullScreenVideoPlayer: View {
    let localIdentifier: String

    @Environment(\.dismiss) private var dismiss
    @StateObject private var loader = FullScreenVideoPlayerLoader()

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black
                .ignoresSafeArea()

            Group {
                switch loader.state {
                case .idle, .loading:
                    ProgressView()
                        .controlSize(.large)
                        .tint(.white)
                case .ready(let player):
                    VideoPlayer(player: player)
                        .ignoresSafeArea()
                        .onAppear { player.play() }
                case .failed:
                    Text("Video unavailable")
                        .foregroundStyle(.white)
                }
            }

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(20)
            }
            .buttonStyle(.plain)
        }
        .task(id: localIdentifier) {
            await loader.load(localIdentifier: localIdentifier)
        }
        .onDisappear {
            loader.reset()
        }
    }
}

@MainActor
private final class FullScreenVideoPlayerLoader: ObservableObject {
    enum State {
        case idle
        case loading
        case ready(AVPlayer)
        case failed
    }

    @Published private(set) var state: State = .idle

    private let imageManager = PHCachingImageManager()
    private var videoRequestID: PHImageRequestID?

    func load(localIdentifier: String) async {
        reset()
        state = .loading

        let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [localIdentifier], options: nil)
        guard let asset = fetchResult.firstObject else {
            state = .failed
            return
        }

        let options = PHVideoRequestOptions()
        options.deliveryMode = .automatic
        options.isNetworkAccessAllowed = true

        var didFinish = false
        videoRequestID = imageManager.requestPlayerItem(forVideo: asset, options: options) { [weak self] playerItem, info in
            guard let self else { return }
            guard !didFinish else { return }

            let isCancelled = (info?[PHImageCancelledKey] as? Bool) ?? false
            let hasError = info?[PHImageErrorKey] != nil

            if isCancelled || hasError {
                didFinish = true
                Task { @MainActor in
                    self.state = .failed
                }
                return
            }

            guard let playerItem else { return }

            didFinish = true
            Task { @MainActor in
                self.state = .ready(AVPlayer(playerItem: playerItem))
            }
        }
    }

    func reset() {
        if let videoRequestID {
            imageManager.cancelImageRequest(videoRequestID)
            self.videoRequestID = nil
        }

        if case .ready(let player) = state {
            player.pause()
        }

        state = .idle
    }
}
