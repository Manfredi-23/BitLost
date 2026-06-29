import SwiftUI

struct TopoCreditView: View {
    let area: BoulderingArea
    @Binding var acknowledged: Bool
    @State private var appeared = false

    private let horizontalMargin: CGFloat = 28

    var body: some View {
        ZStack {
            Theme.chartreuse
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 24)

                header

                divider
                    .padding(.vertical, 28)

                VStack(alignment: .leading, spacing: 18) {
                    line("BitLost gets you near the rock.")
                    line("The topo tells you which bit you are actually meant to climb.")
                    line("Buy it. Use it. Supporting the people behind an area is part of the deal.")
                }
                .padding(.horizontal, horizontalMargin)

                creditCard
                    .padding(.horizontal, horizontalMargin)
                    .padding(.top, 28)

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
            Image(systemName: "book.closed.fill")
                .font(.system(size: 28))
                .foregroundStyle(Theme.mocha)

            Text("TOPO DEPARTMENT")
                .font(Theme.ojuju(24))
                .foregroundStyle(Theme.mocha)
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Theme.mocha.opacity(0.18))
            .frame(height: 1)
            .padding(.horizontal, horizontalMargin)
    }

    private var creditCard: some View {
        VStack(spacing: 8) {
            Text("TOPO CREDIT")
                .font(Theme.mono(11, weight: .bold))
                .tracking(2)
                .foregroundStyle(Theme.mocha.opacity(0.5))

            Text(area.topoTitle)
                .font(Theme.mono(15, weight: .bold))
                .foregroundStyle(Theme.mocha)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text(area.topoCredit)
                .font(Theme.mono(12))
                .foregroundStyle(Theme.mocha.opacity(0.6))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Theme.mocha.opacity(0.35), lineWidth: 1.5)
        )
    }

    private var footer: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.3)) {
                acknowledged = true
            }
        } label: {
            Text("FAIR ENOUGH. LET'S GO.")
                .font(Theme.ojuju(17))
                .foregroundStyle(Theme.chartreuse)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(Theme.mocha)
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private func line(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("›")
                .font(Theme.mono(13, weight: .bold))
                .foregroundStyle(Theme.mocha)

            Text(text)
                .font(Theme.mono(13))
                .foregroundStyle(Theme.mocha.opacity(0.8))
                .lineSpacing(3)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
    }
}
