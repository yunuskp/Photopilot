import SwiftUI
#if os(iOS)
import UIKit
#endif

struct LoadingStateView: View {
    var body: some View {
        ZStack(alignment: .top) {
            backgroundColor
                .ignoresSafeArea()

            ProgressView()
                .controlSize(.large)
                .padding(.top, 80)
        }
    }

    private var backgroundColor: Color {
        #if os(iOS)
        Color(uiColor: .systemBackground)
        #else
        Color(nsColor: .windowBackgroundColor)
        #endif
    }
}

struct MessageStateView: View {
    let title: String
    let message: String
    var systemImage: String = "sparkles"

    var body: some View {
        FullScreenContainer {
            PremiumSectionCard(padding: 22, cornerRadius: 28) {
                VStack(alignment: .leading, spacing: 16) {
                    HeroIconTile(systemImage: systemImage)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(title)
                            .font(.title2.weight(.bold))
                        Text(message)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

struct InlineErrorView: View {
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.red)
                .padding(.top, 2)

            Text(message)
                .font(.footnote)
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.opacity(0.08))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.red.opacity(0.12), lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
