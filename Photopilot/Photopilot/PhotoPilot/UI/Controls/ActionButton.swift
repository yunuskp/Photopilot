import SwiftUI

struct ActionButton: View {
    enum Style {
        case primary
        case destructive
    }

    let title: String
    let systemImage: String?
    let style: Style
    let isLoading: Bool
    let action: () -> Void

    init(
        title: String,
        systemImage: String? = nil,
        style: Style = .primary,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.style = style
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack {
                Spacer()
                if isLoading {
                    ProgressView()
                        .tint(foregroundColor)
                } else {
                    if let systemImage {
                        Image(systemName: systemImage)
                    }
                    Text(title)
                        .fontWeight(.semibold)
                }
                Spacer()
            }
            .padding(.vertical, 18)
            .background(backgroundColor)
            .foregroundStyle(foregroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var backgroundColor: Color {
        switch style {
        case .primary:
            return .accentColor
        case .destructive:
            return .red.opacity(0.12)
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary:
            return .white
        case .destructive:
            return .red
        }
    }
}
