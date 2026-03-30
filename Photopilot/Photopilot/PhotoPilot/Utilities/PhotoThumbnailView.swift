import Combine
import Photos
import SwiftUI
#if os(iOS)
import UIKit
#endif

#if os(iOS)
typealias PlatformImage = UIImage
#else
typealias PlatformImage = NSImage
#endif

struct PhotoThumbnailView: View {
    let localIdentifier: String
    let size: CGSize
    let cornerRadius: CGFloat

    @StateObject private var loader = PhotoThumbnailLoader()

    var body: some View {
        Group {
            if let image = loader.image {
                #if os(iOS)
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                #else
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
                #endif
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(Color(.secondarySystemFill))

                    if loader.isLoading {
                        ProgressView()
                            .controlSize(.regular)
                            .tint(.secondary)
                    } else {
                        Image(systemName: loader.didFail ? "icloud.slash" : "photo")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .animation(.default, value: loader.isLoading)
        .animation(.default, value: loader.didFail)
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .task(id: localIdentifier) {
            loader.load(localIdentifier: localIdentifier, targetSize: size)
        }
        .onDisappear {
            loader.cancel()
        }
    }
}

@MainActor
final class PhotoThumbnailLoader: ObservableObject {
    @Published private(set) var image: PlatformImage?
    @Published private(set) var isLoading = false
    @Published private(set) var didFail = false

    #if os(iOS)
    private let displayScale = UIScreen.main.scale
    #else
    private let displayScale: CGFloat = 2
    #endif

    private let imageManager = PHCachingImageManager()
    private var requestID: PHImageRequestID?

    func load(localIdentifier: String, targetSize: CGSize) {
        cancel()
        image = nil
        isLoading = true
        didFail = false

        let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [localIdentifier], options: nil)
        guard let asset = fetchResult.firstObject else {
            isLoading = false
            didFail = true
            return
        }

        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = true

        requestID = imageManager.requestImage(
            for: asset,
            targetSize: CGSize(width: targetSize.width * displayScale, height: targetSize.height * displayScale),
            contentMode: .aspectFill,
            options: options
        ) { [weak self] image, info in
            guard let self else { return }

            let isCancelled = (info?[PHImageCancelledKey] as? Bool) ?? false
            let hasError = info?[PHImageErrorKey] != nil
            let isDegraded = (info?[PHImageResultIsDegradedKey] as? Bool) ?? false
            let isInCloud = (info?[PHImageResultIsInCloudKey] as? Bool) ?? false

            if isCancelled {
                self.isLoading = false
                return
            }

            if hasError {
                self.isLoading = false
                self.didFail = true
                return
            }

            if let image {
                self.image = image
            }

            if !isDegraded {
                self.isLoading = false
                self.didFail = self.image == nil && isInCloud
            }
        }
    }

    func cancel() {
        if let requestID {
            imageManager.cancelImageRequest(requestID)
            self.requestID = nil
        }
        isLoading = false
    }

    deinit {
        if let requestID {
            imageManager.cancelImageRequest(requestID)
        }
    }
}
