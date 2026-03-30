import AVKit
import Combine
import Photos
import SwiftUI
#if os(iOS)
import UIKit
#endif

#if os(iOS)
typealias PreviewImage = UIImage
#else
typealias PreviewImage = NSImage
#endif

#if os(iOS)
typealias PlatformApplication = UIApplication
#endif

struct MediaPreview: View {
    let item: ReviewItem

    @StateObject private var loader = MediaPreviewLoader()

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color(.secondarySystemBackground))

            switch loader.state {
            case .idle, .loading:
                ProgressView()
                    .controlSize(.large)
            case .image(let image):
                #if os(iOS)
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                #else
                Image(nsImage: image)
                    .resizable()
                    .scaledToFit()
                #endif
            case .video(let player):
                VideoPlayer(player: player)
                    .onAppear { player.play() }
                    .onDisappear { player.pause() }
            case .failed:
                VStack(spacing: 12) {
                    Image(systemName: item.mediaKind == .video ? "video.slash" : "photo.badge.exclamationmark")
                        .font(.title2)
                    Text("Preview unavailable")
                        .font(.headline)
                        .foregroundStyle(.primary)
                }
                .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 360)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .task(id: item.id) {
            await loader.load(item: item)
        }
        .onDisappear {
            loader.reset()
        }
    }
}

@MainActor
final class MediaPreviewLoader: ObservableObject {
    enum State {
        case idle
        case loading
        case image(PreviewImage)
        case video(AVPlayer)
        case failed
    }

    @Published private(set) var state: State = .idle

    private let imageManager = PHCachingImageManager()
    private var imageRequestID: PHImageRequestID?
    private var videoRequestID: PHImageRequestID?

    func load(item: ReviewItem) async {
        reset()
        state = .loading

        let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [item.localIdentifier], options: nil)
        guard let asset = fetchResult.firstObject else {
            state = .failed
            return
        }

        switch item.mediaKind {
        case .image:
            loadImage(asset: asset)
        case .video:
            loadVideo(asset: asset)
        }
    }

    func reset() {
        if let imageRequestID {
            imageManager.cancelImageRequest(imageRequestID)
            self.imageRequestID = nil
        }

        if let videoRequestID {
            imageManager.cancelImageRequest(videoRequestID)
            self.videoRequestID = nil
        }

        if case .video(let player) = state {
            player.pause()
        }

        state = .idle
    }

    private func loadImage(asset: PHAsset) {
        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = true

        imageRequestID = imageManager.requestImage(
            for: asset,
            targetSize: CGSize(width: 1400, height: 1400),
            contentMode: .aspectFit,
            options: options
        ) { [weak self] image, info in
            guard let self else { return }

            let isCancelled = (info?[PHImageCancelledKey] as? Bool) ?? false
            let hasError = info?[PHImageErrorKey] != nil
            let isDegraded = (info?[PHImageResultIsDegradedKey] as? Bool) ?? false

            guard !isCancelled, !hasError, !isDegraded, let image else {
                if !isCancelled, !hasError, !isDegraded, image == nil {
                    self.state = .failed
                }
                return
            }

            self.state = .image(image)
        }
    }

    private func loadVideo(asset: PHAsset) {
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

            guard let playerItem else {
                return
            }

            didFinish = true
            Task { @MainActor in
                self.state = .video(AVPlayer(playerItem: playerItem))
            }
        }
    }
}
