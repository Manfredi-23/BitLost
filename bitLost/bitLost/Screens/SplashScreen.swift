import SwiftUI
import UIKit

struct SplashScreen: View {
    @State private var selectedAreaIndex = 0
    @State private var hasSelected = false
    @State private var disclaimerAccepted = false
    @State private var topoAcknowledged = false
    @State private var revealed = false
    @AppStorage("betaDisclaimerAccepted") private var previouslyAccepted = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var jitterX: CGFloat = 0
    @State private var jitterY: CGFloat = 0
    @State private var glitchScaleX: CGFloat = 1
    @State private var glitchOpacity: Double = 1
    @State private var ghostOffset: CGFloat = 0

    private static let taglines = [
        "Where would you like to be humbled today?",
        "Find somewhere beautiful to lose skin (and dignity).",
        "Your next problem is probably nearby.",
        "Where shall we overestimate ourselves today?",
        "Locate the nearest humbling experience.",
        "Find a rock that looks easier in photographs.",
        "Choose a place to question your grade.",
        "Something nearby is about to feel impossible.",
        "Select an elegant way to fall off.",
        "Go outdoors. Make a small, well-documented mistake.",
        "Locate a practical reason to buy tape.",
        "You could have been having brunch…",
        "Padel was so bad, huh?",
        "What are we running from today?",
        "Where are we hiding from responsibilities?",
        "You can't climb it if you can't find it.",
        "Today's character-building event starts here.",
        "Find a reason your shoes are suddenly the problem.",
        "Find a place to improve your relationship with failure.",
        "Maybe today is the day. Statistically, probably not.",
        "Go validate your shoe purchase.",
    ]

    @State private var tagline = Self.taglines.randomElement()!

    let jitterTick = Timer.publish(every: 0.07, on: .main, in: .common).autoconnect()
    let glitchTick = Timer.publish(every: 2.2, on: .main, in: .common).autoconnect()

    private var selectedArea: BoulderingArea {
        BoulderingArea.all[selectedAreaIndex]
    }

    var body: some View {
        if !hasSelected {
            splashView
                .transition(.opacity)
        } else if !previouslyAccepted && !disclaimerAccepted {
            // First launch only: the beta disclaimer is shown once per install.
            BetaDisclaimerView(accepted: $disclaimerAccepted)
                .transition(.opacity)
                .onChange(of: disclaimerAccepted) { _, accepted in
                    if accepted {
                        previouslyAccepted = true
                    }
                }
        } else if !topoAcknowledged {
            // Shown every time an area is entered, since the credit is per-area.
            TopoCreditView(area: selectedArea, acknowledged: $topoAcknowledged)
                .transition(.opacity)
        } else {
            MainScreen(area: selectedArea, onLogoTap: {
                // Back to the picker without replaying the glitch intro —
                // area switching should be fast, not a brand moment.
                withAnimation(.easeInOut(duration: 0.35)) {
                    topoAcknowledged = false
                    hasSelected = false
                    revealed = true
                }
            })
            .transition(.opacity)
        }
    }

    private var splashView: some View {
        ZStack {
            Theme.chartreuse
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                logoView
                    .padding(.bottom, revealed ? 48 : 0)

                if revealed {
                    pickerContent
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                Spacer()

                VStack(spacing: 4) {
                    Text("v3.15 — edge drawers + navigation")
                        .font(Theme.mono(10))
                        .foregroundStyle(Theme.mocha.opacity(0.25))

                    Text("A Racconnsthaus production — no raccoons were harmed")
                        .font(Theme.mono(9))
                        .foregroundStyle(Theme.mocha.opacity(0.2))
                }
                .padding(.bottom, 24)
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(1.2))
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                revealed = true
            }
        }
    }

    private var logoView: some View {
        ZStack {
            Image("logo")
                .resizable()
                .scaledToFit()
                .padding(.horizontal, 60)
                .offset(x: ghostOffset, y: 1)
                .opacity(ghostOffset != 0 ? 0.15 : 0)

            Image("logo")
                .resizable()
                .scaledToFit()
                .padding(.horizontal, 60)
                .offset(x: jitterX, y: jitterY)
                .scaleEffect(x: glitchScaleX, y: 1)
                .opacity(glitchOpacity)
        }
        .animation(nil, value: jitterX)
        .animation(nil, value: jitterY)
        .animation(nil, value: glitchScaleX)
        .animation(nil, value: ghostOffset)
        .onReceive(jitterTick) { _ in
            guard !reduceMotion else { return }
            jitterX = CGFloat.random(in: -0.6...0.6)
            jitterY = CGFloat.random(in: -0.6...0.6)
        }
        .onReceive(glitchTick) { _ in
            guard !reduceMotion else { return }
            let glitchType = Int.random(in: 0...2)

            switch glitchType {
            case 0:
                jitterX = CGFloat.random(in: -6...6)
                jitterY = CGFloat.random(in: -3...3)
                ghostOffset = CGFloat.random(in: -8...8)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) {
                    jitterX = 0; jitterY = 0; ghostOffset = 0
                }
            case 1:
                glitchScaleX = CGFloat.random(in: 0.97...1.04)
                glitchOpacity = 0.6
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    glitchScaleX = 1; glitchOpacity = 1
                }
            default:
                jitterX = CGFloat.random(in: -4...4)
                glitchOpacity = 0
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.03) {
                    glitchOpacity = 1
                    jitterX = CGFloat.random(in: -3...3)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                    jitterX = 0
                }
            }
        }
    }

    private var pickerContent: some View {
        VStack(spacing: 0) {
            Text(tagline)
                .font(Theme.mono(12))
                .foregroundStyle(Theme.mocha.opacity(0.5))
                .multilineTextAlignment(.center)
                .padding(.bottom, 20)

            Picker("Area", selection: $selectedAreaIndex) {
                ForEach(0..<BoulderingArea.all.count, id: \.self) { i in
                    Text(BoulderingArea.all[i].name)
                        .font(Theme.mono(20, weight: .bold))
                        .foregroundStyle(Theme.mocha)
                        .tag(i)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 140)
            .padding(.horizontal, 40)
            .tint(Theme.mocha)

            Button {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                withAnimation(.easeInOut(duration: 0.4)) {
                    hasSelected = true
                }
            } label: {
                Text("LET'S GO")
                    .font(Theme.ojuju(18))
                    .foregroundStyle(Theme.chartreuse)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.mocha)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }
            .buttonStyle(ScaleButtonStyle())
            .padding(.horizontal, 40)
            .padding(.top, 20)
        }
    }
}
