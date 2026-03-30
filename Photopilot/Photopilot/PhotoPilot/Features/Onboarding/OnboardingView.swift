import SwiftUI

struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel

    init(viewModel: OnboardingViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        FullScreenContainer {
            VStack(alignment: .leading, spacing: 12) {
                Text("Review your library with clarity")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.primary)

                Text("PhotoPilot helps you start with the easiest parts of your library, beginning with screenshots and large videos, entirely on your device.")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 12)

            VStack(spacing: 14) {
                OnboardingValueCard(
                    title: "Private by design",
                    subtitle: "Your analysis stays on your iPhone. Nothing leaves your photo library.",
                    systemImageName: "lock.shield"
                )
                OnboardingValueCard(
                    title: "Review before deleting",
                    subtitle: "Look through each item first, then decide what still belongs in your library.",
                    systemImageName: "eye"
                )
                OnboardingValueCard(
                    title: "Start with easy wins",
                    subtitle: "Begin with categories that are usually the fastest and easiest to review.",
                    systemImageName: "sparkles"
                )
            }
            .padding(.top, 8)

            if viewModel.authorizationStatus == .denied {
                AppCard(cornerRadius: 20) {
                    Text("Photo access is currently denied. Enable access in Settings, then return to continue reviewing your library with PhotoPilot.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            ActionButton(
                title: viewModel.authorizationStatus == .denied ? "Try access again" : "Start reviewing",
                style: .primary,
                isLoading: viewModel.isRequestingAccess
            ) {
                Task {
                    await viewModel.requestAccess()
                }
            }
            .padding(.top, 12)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct OnboardingValueCard: View {
    let title: String
    let subtitle: String
    let systemImageName: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: systemImageName)
                .font(.title3)
                .foregroundStyle(Color.accentColor)
                .frame(width: 24, height: 24)
                .padding(10)
                .background(Color.gray.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
