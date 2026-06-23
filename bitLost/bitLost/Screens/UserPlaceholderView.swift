import SwiftUI

struct UserPlaceholderView: View {
    var body: some View {
        VStack(spacing: 0) {
            SectionTitle(title: "You")

            VStack(spacing: 16) {
                Spacer()

                Image("icon-user")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .foregroundStyle(Theme.mocha.opacity(0.3))

                Text("Nothing here yet. Go climb something.")
                    .font(Theme.mono(16))
                    .foregroundStyle(Theme.mocha)
                    .multilineTextAlignment(.center)

                Spacer()
            }
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.chartreuse)
    }
}
