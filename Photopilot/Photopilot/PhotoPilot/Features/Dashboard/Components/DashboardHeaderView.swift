import SwiftUI

struct DashboardHeaderView: View {
    var body: some View {
        HStack(spacing: 14) {
            PhotoPilotLogoMark()
                .frame(width: 38, height: 38)

            VStack(alignment: .leading, spacing: 2) {
                Text("PhotoPilot")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                Text("Smart library cleanup")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 2)
    }
}
