import SwiftUI

struct PostDeleteExperienceCard: View {
    let experience: PostDeleteExperience
    let onOpenPhotos: () -> Void
    let onContinue: () -> Void

    var body: some View {
        PremiumSectionCard(padding: 18, cornerRadius: 22) {
            VStack(alignment: .leading, spacing: 12) {
                SectionEyebrow(title: experience.title, subtitle: experience.message, systemImage: "checkmark.circle.fill")

                Text(experience.recoveryMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    Button(experience.openPhotosTitle, action: onOpenPhotos)
                        .buttonStyle(.borderedProminent)

                    Button(experience.continueTitle, action: onContinue)
                        .buttonStyle(.bordered)
                }
            }
        }
    }
}

struct PostDeleteInlineCard: View {
    let experience: PostDeleteExperience
    let onOpenPhotos: () -> Void
    let onContinue: () -> Void

    var body: some View {
        PostDeleteExperienceCard(
            experience: experience,
            onOpenPhotos: onOpenPhotos,
            onContinue: onContinue
        )
    }
}
