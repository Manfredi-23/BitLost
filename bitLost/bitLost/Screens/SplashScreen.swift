import SwiftUI

struct SplashScreen: View {
    @State private var selectedArea: BoulderingArea? = nil
    @State private var animate = false

    private let letters = Array("BitLost")
    private let durations = [1.8, 1.3, 2.1, 1.5, 1.9, 1.4, 1.7]
    private let amplitudes: [CGFloat] = [-3, 4, -2.5, 3.5, -4, 2.5, -3]

    var body: some View {
        if let area = selectedArea {
            MainScreen(area: area)
                .transition(.opacity)
        } else {
            areaPickerView
                .transition(.opacity)
        }
    }

    private var areaPickerView: some View {
        ZStack {
            Theme.chartreuse
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                HStack(spacing: 1) {
                    ForEach(0..<letters.count, id: \.self) { i in
                        Text(String(letters[i]))
                            .font(Theme.ojuju(52))
                            .foregroundStyle(Theme.mocha)
                            .offset(y: animate ? amplitudes[i] : -amplitudes[i])
                            .animation(
                                .easeInOut(duration: durations[i])
                                    .repeatForever(autoreverses: true),
                                value: animate
                            )
                    }
                }
                .padding(.bottom, 12)

                Text("Pick your area.\nThe grades are wrong everywhere equally.")
                    .font(Theme.mono(12))
                    .foregroundStyle(Theme.mocha.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 48)

                VStack(spacing: 10) {
                    ForEach(BoulderingArea.all) { area in
                        Button {
                            withAnimation(.easeInOut(duration: 0.4)) {
                                selectedArea = area
                            }
                        } label: {
                            areaButton(area)
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                }
                .padding(.horizontal, 32)

                Spacer()

                Text("v2.0 — still figuring things out")
                    .font(Theme.mono(10))
                    .foregroundStyle(Theme.mocha.opacity(0.3))
                    .padding(.bottom, 20)
            }
        }
        .onAppear {
            animate = true
        }
    }

    private func areaButton(_ area: BoulderingArea) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(area.name.uppercased())
                .font(Theme.mono(15, weight: .bold))

            Text(area.tagline)
                .font(Theme.mono(10))
                .opacity(0.6)
        }
        .foregroundStyle(Theme.chartreuse)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Theme.mocha)
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}
