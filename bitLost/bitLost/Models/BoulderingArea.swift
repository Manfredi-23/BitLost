import CoreLocation

struct BoulderingArea: Identifiable, Equatable {
    let id: String
    let name: String
    let tagline: String
    let csvName: String
    let center: CLLocationCoordinate2D
    let span: Double
    let cameraBoundary: Double

    static func == (lhs: BoulderingArea, rhs: BoulderingArea) -> Bool {
        lhs.id == rhs.id
    }

    static let chironico = BoulderingArea(
        id: "chironico",
        name: "Chironico",
        tagline: "1,895 ways to question your grade.",
        csvName: "climbs",
        center: CLLocationCoordinate2D(latitude: 46.4217, longitude: 8.8518),
        span: 4000,
        cameraBoundary: 10000
    )

    static let murgtal = BoulderingArea(
        id: "murgtal",
        name: "Murgtal",
        tagline: "German names you can't pronounce.\nSwiss grades you can't send.",
        csvName: "climbs_murgtal",
        center: CLLocationCoordinate2D(latitude: 47.0987, longitude: 9.2094),
        span: 5000,
        cameraBoundary: 12000
    )

    static let cresciano = BoulderingArea(
        id: "cresciano",
        name: "Cresciano",
        tagline: "1,117 problems. Zero excuses.",
        csvName: "climbs_cresciano",
        center: CLLocationCoordinate2D(latitude: 46.2892, longitude: 9.0049),
        span: 3000,
        cameraBoundary: 8000
    )

    static let gotthard = BoulderingArea(
        id: "gotthard",
        name: "Gotthard",
        tagline: "478 problems at the pass.\nAltitude is not an excuse.",
        csvName: "climbs_gotthard",
        center: CLLocationCoordinate2D(latitude: 46.5595, longitude: 8.5571),
        span: 2500,
        cameraBoundary: 6000
    )

    static let all: [BoulderingArea] = [.chironico, .cresciano, .gotthard, .murgtal]
}
