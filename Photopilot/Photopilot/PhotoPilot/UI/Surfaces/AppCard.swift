import SwiftUI
#if os(iOS)
import UIKit
#endif

struct AppCard<Content: View>: View {
    private let padding: CGFloat
    private let cornerRadius: CGFloat
    @ViewBuilder private let content: () -> Content

    init(
        padding: CGFloat = 18,
        cornerRadius: CGFloat = 22,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(PhotoPilotTheme.surfaceColor)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.primary.opacity(0.05), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}
