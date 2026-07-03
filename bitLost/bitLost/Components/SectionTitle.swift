import SwiftUI

struct SectionTitle: View {
    let title: String
    var subtitle: String? = nil
    @State private var dividerWidth: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text(title)
                    .font(Theme.ojuju(22))
                    .foregroundStyle(Theme.mocha)
                    .textCase(.uppercase)

                if let subtitle {
                    Spacer(minLength: 8)
                    Text(subtitle)
                        .font(Theme.mono(12))
                        .foregroundStyle(Theme.mocha.opacity(0.5))
                        .lineLimit(1)
                }
            }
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
