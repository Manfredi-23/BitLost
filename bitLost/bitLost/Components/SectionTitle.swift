import SwiftUI

struct SectionTitle: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(Theme.ojuju(22))
                .foregroundStyle(Theme.mocha)
                .textCase(.uppercase)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 8)

            Divider()
                .frame(height: 2)
                .overlay(Theme.mocha)
        }
        .background(Theme.chartreuse)
    }
}
