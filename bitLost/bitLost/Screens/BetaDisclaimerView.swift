import SwiftUI

struct BetaDisclaimerView: View {
    @Binding var accepted: Bool
    @State private var appeared = false

    private let horizontalMargin: CGFloat = 28

    var body: some View {
        ZStack {
            Theme.mocha
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 24)

                header

                divider
                    .padding(.vertical, 28)

                VStack(alignment: .leading, spacing: 18) {
                    disclaimer("This app is in beta. The data comes from public sources, a spreadsheet, and varying degrees of optimism.")

                    disclaimer("Grades may be wrong. Coordinates may be approximate. Some blocks might not exist anymore. We are not responsible for you wandering into a forest looking for a boulder that moved.")

                    disclaimer("If something looks off, it probably is.")
                }
                .padding(.horizontal, horizontalMargin)

                Spacer(minLength: 24)

                footer
                    .padding(.horizontal, horizontalMargin)
                    .padding(.bottom, 40)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 16)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                appeared = true
            }
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 30))
                .foregroundStyle(Theme.chartreuse)

            VStack(spacing: 4) {
                Text("LEGAL DEPARTMENT")
                    .font(Theme.ojuju(24))
                    .foregroundStyle(Theme.chartreuse)

                Text("(just kidding, it's one person)")
                    .font(Theme.mono(11))
                    .foregroundStyle(Theme.chartreuse.opacity(0.4))
            }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Theme.chartreuse.opacity(0.18))
            .frame(height: 1)
            .padding(.horizontal, horizontalMargin)
    }

    private var footer: some View {
        VStack(spacing: 14) {
            Button {
                withAnimation(.easeInOut(duration: 0.3)) {
                    accepted = true
                }
            } label: {
                Text("I'LL TAKE MY CHANCES")
                    .font(Theme.ojuju(17))
                    .foregroundStyle(Theme.mocha)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Theme.chartreuse)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(ScaleButtonStyle())

            Text("By tapping, you accept that rocks are dangerous\nand spreadsheets occasionally lie.")
                .font(Theme.mono(10))
                .foregroundStyle(Theme.chartreuse.opacity(0.3))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
        }
    }

    private func disclaimer(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("›")
                .font(Theme.mono(13, weight: .bold))
                .foregroundStyle(Theme.chartreuse)

            Text(text)
                .font(Theme.mono(13))
                .foregroundStyle(Theme.chartreuse.opacity(0.75))
                .lineSpacing(3)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
    }
}
