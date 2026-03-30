import SwiftUI

struct DashboardSettingsCard: View {
    var body: some View {
        DashboardContentCard {
            HStack(spacing: 10) {
                HeroIconTile(systemImage: "gearshape.fill")

                VStack(alignment: .leading, spacing: 2) {
                    Text("Settings")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text("Privacy, product details, and how PhotoPilot works")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                Spacer(minLength: 6)

                DashboardActionChevron()
            }
        }
    }
}
