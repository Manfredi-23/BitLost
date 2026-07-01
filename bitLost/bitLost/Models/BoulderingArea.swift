import CoreLocation

struct BoulderingArea: Identifiable, Equatable {
    let id: String
    let name: String
    let tagline: String
    let csvName: String
    let center: CLLocationCoordinate2D
    let span: Double
    let cameraBoundary: Double
    let topoTitle: String
    let topoCredit: String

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
        cameraBoundary: 10000,
        topoTitle: "Chironico Boulder",
        topoCredit: "Ticino Boulder"
    )

    static let murgtal = BoulderingArea(
        id: "murgtal",
        name: "Murgtal",
        tagline: "German names you can't pronounce.\nSwiss grades you can't send.",
        csvName: "climbs_murgtal",
        center: CLLocationCoordinate2D(latitude: 47.0987, longitude: 9.2094),
        span: 5000,
        cameraBoundary: 12000,
        topoTitle: "Murgtal – Bouldern im Tal der unbegrenzten Möglichkeiten",
        topoCredit: "Silvan Dermond · bouldern.ch"
    )

    static let cresciano = BoulderingArea(
        id: "cresciano",
        name: "Cresciano",
        tagline: "1,117 problems. Zero excuses.",
        csvName: "climbs_cresciano",
        center: CLLocationCoordinate2D(latitude: 46.2892, longitude: 9.0049),
        span: 3000,
        cameraBoundary: 8000,
        topoTitle: "Cresciano Boulder",
        topoCredit: "Ticino Boulder"
    )

    static let gotthard = BoulderingArea(
        id: "gotthard",
        name: "Gotthard",
        tagline: "478 problems at the pass.\nAltitude is not an excuse.",
        csvName: "climbs_gotthard",
        center: CLLocationCoordinate2D(latitude: 46.55857, longitude: 8.55474),
        span: 2500,
        cameraBoundary: 6000,
        topoTitle: "Gottardo Boulder",
        topoCredit: "Claudio Cameroni · Progetto Grafico"
    )

    static let brione = BoulderingArea(
        id: "brione",
        name: "Brione",
        tagline: "665 problems in the Valle Verzasca.\nBring tape. And humility.",
        csvName: "climbs_brione",
        center: CLLocationCoordinate2D(latitude: 46.28722, longitude: 8.79685),
        span: 3000,
        cameraBoundary: 14000,
        topoTitle: "Verzasca Boulder",
        topoCredit: "Ticino Boulder"
    )

    static let magicWood = BoulderingArea(
        id: "magicwood",
        name: "Magic Wood",
        tagline: "1,159 problems in the enchanted forest.\nThe magic is mostly bruises.",
        csvName: "climbs_magicwood",
        center: CLLocationCoordinate2D(latitude: 46.56315, longitude: 9.43716),
        span: 2000,
        cameraBoundary: 6000,
        topoTitle: "Magic Wood – Bloc",
        topoCredit: "Ulrich & Harald Röker · GEBRO Verlag"
    )

    static let all: [BoulderingArea] = [.brione, .chironico, .cresciano, .gotthard, .magicWood, .murgtal]
}
