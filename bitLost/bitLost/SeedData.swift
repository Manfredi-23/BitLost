import Foundation
import SwiftData

struct SeedData {
    static func seedIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<Block>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else { return }

        let blocks: [(number: String, name: String?, lat: Double, lon: Double, climbs: [(String, String)])] = [
            ("01", nil, 46.4530, 8.8120, [
                ("The Aviator", "7b"),
                ("Moonwalk", "6c"),
                ("Silent Runner", "7a+"),
            ]),
            ("02", nil, 46.4540, 8.8135, [
                ("Bella Luna", "7a"),
                ("Dark Star", "6b+"),
            ]),
            ("03", nil, 46.4550, 8.8110, [
                ("Freak Brothers", "7a+"),
                ("Big Paw", "7c"),
                ("Coffee and Cigarettes", "7a"),
            ]),
            ("04", nil, 46.4525, 8.8155, [
                ("Deliverance", "7c+"),
                ("Frontline", "7b"),
            ]),
            ("05", nil, 46.4560, 8.8125, [
                ("Miss Schweiz", "7a+"),
                ("Sugar Ray", "6c+"),
            ]),
            ("06", nil, 46.4535, 8.8100, [
                ("Ghost Rider", "8a"),
                ("Nano", "7b+"),
                ("Crossfire", "6b"),
            ]),
            ("07", nil, 46.4545, 8.8170, [
                ("Bad Boy", "7c"),
                ("Diesel Power", "7b"),
            ]),
            ("08", "Sotto Fico", 46.4520, 8.8140, [
                ("Dreamtime", "8b"),
                ("The Dagger", "7a"),
                ("Pinnacle", "6c"),
                ("Zenith", "7b+"),
            ]),
            ("09", nil, 46.4555, 8.8090, [
                ("Crystal", "6a+"),
                ("Fireball", "7a"),
            ]),
            ("10", nil, 46.4570, 8.8145, [
                ("Godzilla", "7c+"),
                ("Jet Stream", "7b"),
                ("Laser Beam", "6c+"),
            ]),
            ("11", nil, 46.4515, 8.8115, [
                ("Karma", "8a+"),
                ("Lucky Strike", "7a"),
            ]),
            ("12", nil, 46.4548, 8.8160, [
                ("Nirvana", "7c"),
                ("Oxygen", "6b+"),
                ("Painkiller", "7b"),
                ("Quicksilver", "7a+"),
            ]),
        ]

        for data in blocks {
            let block = Block(number: data.number, name: data.name, latitude: data.lat, longitude: data.lon)
            context.insert(block)

            for (climbName, grade) in data.climbs {
                let climb = Climb(name: climbName, grade: grade)
                climb.block = block
                context.insert(climb)
            }
        }

        try? context.save()
    }
}
