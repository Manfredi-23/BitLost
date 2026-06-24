import SwiftUI

struct SectionTitle: View {
    let title: String
    @State private var dividerWidth: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(Theme.ojuju(22))
                .foregroundStyle(Theme.mocha)
                .textCase(.uppercase)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 8)

            GeometryReader { geo in
                Theme.mocha
                    .frame(width: dividerWidth, height: 2)
                    .onAppear {
                        withAnimation(.easeOut(duration: 0.4)) {
                            dividerWidth = geo.size.width
                        }
                    }
            }
            .frame(height: 2)
        }
        .background(Theme.chartreuse)
    }
}
