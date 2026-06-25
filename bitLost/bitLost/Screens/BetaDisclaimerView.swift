import SwiftUI

struct BetaDisclaimerView: View {
    @Binding var accepted: Bool
    @State private var appeared = false

    var body: some View {
        ZStack {
            Theme.mocha
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 24) {
                    VStack(spacing: 4) {
                        Text("LEGAL DEPARTMENT")
                            .font(Theme.ojuju(22))
                            .foregroundStyle(Theme.chartreuse)

                        Text("(just kidding, it's one person)")
                            .font(Theme.mono(11))
                            .foregroundStyle(Theme.chartreuse.opacity(0.4))
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        disclaimer("This app is in beta. The data comes from public sources, a spreadsheet, and varying degrees of optimism.")

                        disclaimer("Grades may be wrong. Coordinates may be approximate. Some blocks might not exist anymore. We are not responsible for you wandering into a forest looking for a boulder that moved.")

                        disclaimer("If something looks off, it probably is.")
                    }
                    .padding(.horizontal, 8)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)

                Spacer()

                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        accepted = true
                    }
                } label: {
                    Text("I'LL TAKE MY CHANCES")
                        .font(Theme.ojuju(16))
                        .foregroundStyle(Theme.mocha)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Theme.chartreuse)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(ScaleButtonStyle())
                .padding(.horizontal, 40)
                .opacity(appeared ? 1 : 0)

                Spacer()
                    .frame(height: 60)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                appeared = true
            }
        }
    }

    private func disclaimer(_ text: String) -> some View {
        Text(text)
            .font(Theme.mono(13))
            .foregroundStyle(Theme.chartreuse.opacity(0.7))
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}
