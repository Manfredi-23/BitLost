import SwiftUI

struct UserPlaceholderView: View {
    var body: some View {
        VStack(spacing: 0) {
            SectionTitle(title: "User (you)")

            VStack(spacing: 16) {
                Spacer()

                Text("This would be your page...\nwe're still thinking\nif to include it or not.")
                    .font(Theme.mono(14))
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
