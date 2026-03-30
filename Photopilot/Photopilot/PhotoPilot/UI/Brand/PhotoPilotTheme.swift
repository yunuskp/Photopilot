import SwiftUI

#if os(iOS)
import UIKit
#endif

enum PhotoPilotTheme {
    static let heroGradient = LinearGradient(
        colors: [Color(red: 0.15, green: 0.21, blue: 0.34), Color(red: 0.07, green: 0.09, blue: 0.14)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardGradient = LinearGradient(
        colors: [Color.white.opacity(0.12), Color.white.opacity(0.02)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let logoTileGradient = LinearGradient(
        colors: [Color(red: 0.18, green: 0.25, blue: 0.40), Color(red: 0.09, green: 0.11, blue: 0.18)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let logoAccent = Color(red: 0.69, green: 0.85, blue: 1.0)

    static let iconBackgroundLight = Color(red: 0.95, green: 0.97, blue: 1.0)
    static let iconBackgroundDark = Color(red: 0.09, green: 0.11, blue: 0.17)
    static let iconTintedBackground = Color(red: 0.84, green: 0.91, blue: 1.0)
    static let iconShadow = Color.black.opacity(0.12)


    static var surfaceColor: Color {
        #if os(iOS)
        Color(uiColor: .secondarySystemBackground)
        #else
        Color(nsColor: .windowBackgroundColor)
        #endif
    }

    static var tertiarySurfaceColor: Color {
        #if os(iOS)
        Color(uiColor: .tertiarySystemBackground)
        #else
        Color(nsColor: .controlBackgroundColor)
        #endif
    }
}
