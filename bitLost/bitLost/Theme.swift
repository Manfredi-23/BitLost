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

    static let cornerRadius: CGFloat = 24
    static let mapMinHeightFraction: CGFloat = 0.33
    static let menuBarHeight: CGFloat = 56
}
