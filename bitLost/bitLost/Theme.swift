import SwiftUI

enum Theme {
    static let chartreuse = Color("NeonChartreuse")
    static let mocha = Color("DeepMocha")

    static func ojuju(_ size: CGFloat) -> Font {
        .custom("Ojuju-Bold", size: size)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let name = weight == .bold ? "IBMPlexMono-Bold" : "IBMPlexMono-Regular"
        return .custom(name, size: size)
    }

    // Motion vocabulary: navigation is calm (sheetSpring, pillSpring),
    // payoffs celebrate with a touch of overshoot (payoffSpring).
    static let sheetSpring = Animation.spring(response: 0.5, dampingFraction: 0.78)
    static let pillSpring = Animation.spring(response: 0.35, dampingFraction: 0.8)
    static let payoffSpring = Animation.spring(response: 0.45, dampingFraction: 0.6)

    /// Staggered spring for items cascading into view (menu bar icons).
    static func cascade(_ index: Int) -> Animation {
        .spring(response: 0.45, dampingFraction: 0.7).delay(0.05 + Double(index) * 0.05)
    }
    static let cornerRadius: CGFloat = 24
    static let mapMinHeightFraction: CGFloat = 0.33
    static let menuBarHeight: CGFloat = 56
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
