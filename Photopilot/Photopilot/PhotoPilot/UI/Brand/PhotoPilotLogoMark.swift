import SwiftUI

struct PhotoPilotLogoMark: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(PhotoPilotTheme.logoTileGradient)

            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(.white.opacity(0.18), lineWidth: 1)
                .padding(4)

            VStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(.white.opacity(0.92))
                    .frame(width: 16, height: 5)
                    .overlay(alignment: .trailing) {
                        Circle()
                            .fill(PhotoPilotTheme.logoAccent)
                            .frame(width: 5, height: 5)
                            .offset(x: 2)
                    }

                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(.white.opacity(0.88))
                        .frame(width: 8, height: 12)

                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(PhotoPilotTheme.logoAccent.opacity(0.95))
                        .frame(width: 8, height: 16)

                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(.white.opacity(0.58))
                        .frame(width: 8, height: 10)
                }
            }
        }
        .compositingGroup()
        .shadow(color: .black.opacity(0.10), radius: 8, y: 4)
        .accessibilityHidden(true)
    }
}

#Preview {
    PhotoPilotLogoMark()
        .frame(width: 34, height: 34)
        .padding()
        .background(Color.black.opacity(0.08))
}
