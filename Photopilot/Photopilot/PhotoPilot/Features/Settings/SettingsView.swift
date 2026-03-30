import SwiftUI

struct SettingsView: View {
    @State private var viewModel: SettingsViewModel

    init(viewModel: SettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        FullScreenContainer {
            settingsSection(title: "Photos access", symbol: "lock.shield.fill") {
                settingsCompactInfo("Manage access and keep PhotoPilot synced with your library.")

                settingsActionCard(
                    title: viewModel.authorizationTitle,
                    message: viewModel.authorizationMessage,
                    buttonTitle: viewModel.authorizationButtonTitle,
                    buttonRole: nil,
                    action: {
                        Task {
                            await viewModel.requestOrRefreshAccess()
                        }
                    }
                )
            }

            settingsSection(title: "Similar", symbol: "square.stack.3d.up.fill") {
                settingsCompactInfo("Review the current Similar scope, or run a deeper manual pass for iCloud-heavy libraries.")

                settingsActionCard(
                    title: viewModel.similarScopeTitle,
                    message: viewModel.similarScopeMessage,
                    footnote: viewModel.similarScopeFootnote,
                    buttonTitle: "Refresh Similar scope",
                    buttonRole: nil,
                    action: {
                        Task {
                            await viewModel.refreshSimilarAnalysisScope()
                            viewModel.statusMessage = "Similar scope refreshed."
                        }
                    }
                )

                settingsActionCard(
                    title: viewModel.deepScanTitle,
                    message: viewModel.deepScanMessage,
                    footnote: viewModel.deepScanFootnote,
                    buttonTitle: viewModel.isRunningExtendedSimilarScan ? "Scanning…" : viewModel.deepScanButtonTitle,
                    buttonRole: nil,
                    isButtonDisabled: viewModel.isRunningExtendedSimilarScan,
                    action: {
                        Task {
                            await viewModel.runExtendedSimilarScan()
                        }
                    }
                )

                settingsActionCard(
                    title: "Clear Similar cache",
                    message: "Use this if you want PhotoPilot to recompute both fast and deeper Similar results from scratch the next time Similar opens.",
                    buttonTitle: "Clear cache",
                    buttonRole: .destructive,
                    action: {
                        Task {
                            await viewModel.clearSimilarCache()
                        }
                    }
                )
            }

            settingsSection(title: "How it works", symbol: "info.circle.fill") {
                settingsCompactInfo("Short product notes for the parts that are active today.")

                infoCard(
                    title: "On-device review",
                    message: "PhotoPilot analyzes your permitted library locally and keeps you in control before anything moves to Photos."
                )

                infoCard(
                    title: "Similar is scoped",
                    message: "Similar does not scan your entire history at once. It focuses on a recent non-screenshot window so review stays fast and understandable."
                )
            }

            if let statusMessage = viewModel.statusMessage {
                AppCard(padding: 14, cornerRadius: 18) {
                    Text(statusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load()
        }
        .onReceive(NotificationCenter.default.publisher(for: .photoLibraryDidChange)) { _ in
            Task {
                await viewModel.load()
            }
        }
    }

    private func settingsSection<Content: View>(title: String, symbol: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.accentColor.opacity(0.12))
                        .frame(width: 28, height: 28)

                    Image(systemName: symbol)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                }

                Text(title)
                    .font(.title3.weight(.semibold))
            }

            content()
        }
    }

    private func settingsCompactInfo(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 2)
    }

    private func settingsActionCard(
        title: String,
        message: String,
        footnote: String? = nil,
        buttonTitle: String,
        buttonRole: ButtonRole?,
        isButtonDisabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        AppCard(padding: 14, cornerRadius: 18) {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let footnote {
                    Text(footnote)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Button(buttonTitle, role: buttonRole, action: action)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                    .disabled(isButtonDisabled)
            }
        }
    }

    private func infoCard(title: String, message: String) -> some View {
        AppCard(padding: 14, cornerRadius: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
