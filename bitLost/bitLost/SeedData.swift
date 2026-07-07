import Foundation
import SwiftData

enum SeedData {
    // Bump when the bundled CSVs change for already-seeded areas, so existing
    // installs pick up the corrections instead of keeping stale data forever.
    // v3: Murgtal Zahlstelle #6 (Kobold) and #9 (21 Jump Street) moved off the
    // sector centroid to their OSM-confirmed coordinates.
    // v4: cross-area cleanup pass — 4 internally-split blocks collapsed to their
    // majority coordinate (Brione #99, Cresciano Danilo, Murgtal Purity #2/#6).
    // NB: this refresh only moves block coordinates; the name/grade/de-dup edits
    // in the same pass reach existing installs only on a fresh (re)install.
    private static let bundledDataVersion = 4
    private static let dataVersionKey = "seededDataVersion"

    static func seedIfNeeded(context: ModelContext) {
        var didChange = false

        // Seed per-region so newly added areas load on upgrade, not only on a
        // fresh install. Each area is checked independently: existing areas keep
        // their data (and any favorites/ascents), missing areas get imported.
        for area in BoulderingArea.all {
            let regionID = area.id
            var descriptor = FetchDescriptor<Block>(predicate: #Predicate { $0.region == regionID })
            descriptor.fetchLimit = 1
            let existingCount = (try? context.fetchCount(descriptor)) ?? 0
            guard existingCount == 0 else { continue }

            loadCSV(named: area.csvName, region: area.id, context: context)
            didChange = true
        }

        // The v3.10 field survey moved every block by ~1m; blocks and climbs
        // are otherwise unchanged. Refresh coordinates in place so favorites
        // and ascents stay attached.
        if UserDefaults.standard.integer(forKey: dataVersionKey) < bundledDataVersion {
            if refreshBlockCoordinates(context: context) {
                didChange = true
            }
            UserDefaults.standard.set(bundledDataVersion, forKey: dataVersionKey)
        }

        if didChange {
            try? context.save()
        }
    }

    /// Re-reads each area's CSV and updates stored block coordinates to match.
    /// Blocks are matched by sector + block number; the few split boulders that
    /// share a number resolve to the nearest candidate (they sit 15m+ apart,
    /// far beyond any survey correction). Returns true if anything moved.
    private static func refreshBlockCoordinates(context: ModelContext) -> Bool {
        var didMove = false

        for area in BoulderingArea.all {
            guard let url = Bundle.main.url(forResource: area.csvName, withExtension: "csv"),
                  let content = try? String(contentsOf: url, encoding: .utf8) else {
                continue
            }

            var coordinates: [String: [(latitude: Double, longitude: Double)]] = [:]
            for line in content.components(separatedBy: .newlines).dropFirst() {
                let fields = parseCSVLine(line)
                guard fields.count >= 6 else { continue }

                let latitude = Double(fields[4]) ?? 0
                let longitude = Double(fields[5]) ?? 0
                guard !fields[3].isEmpty, latitude != 0 else { continue }

                let key = "\(fields[2])|\(fields[3])"
                var known = coordinates[key] ?? []
                if !known.contains(where: { $0.latitude == latitude && $0.longitude == longitude }) {
                    known.append((latitude, longitude))
                    coordinates[key] = known
                }
            }

            let regionID = area.id
            let descriptor = FetchDescriptor<Block>(predicate: #Predicate { $0.region == regionID })
            guard let blocks = try? context.fetch(descriptor) else { continue }

            for block in blocks {
                let candidates = coordinates["\(block.name ?? "")|\(block.number)"] ?? []
                let nearest = candidates.min { lhs, rhs in
                    let lhsDistance = pow(lhs.latitude - block.latitude, 2) + pow(lhs.longitude - block.longitude, 2)
                    let rhsDistance = pow(rhs.latitude - block.latitude, 2) + pow(rhs.longitude - block.longitude, 2)
                    return lhsDistance < rhsDistance
                }
                guard let nearest else { continue }

                if block.latitude != nearest.latitude || block.longitude != nearest.longitude {
                    block.latitude = nearest.latitude
                    block.longitude = nearest.longitude
                    didMove = true
                }
            }
        }

        return didMove
    }

    private static func loadCSV(named name: String, region: String, context: ModelContext) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "csv"),
              let content = try? String(contentsOf: url, encoding: .utf8) else {
            return
        }

        var blockCache: [String: Block] = [:]
        let lines = content.components(separatedBy: .newlines)

        for line in lines.dropFirst() {
            let fields = parseCSVLine(line)
            guard fields.count >= 6 else { continue }

            let climbName = fields[0]
            let grade = fields[1]
            let area = fields[2]
            let blockNumber = fields[3]
            let latitude = Double(fields[4]) ?? 0
            let longitude = Double(fields[5]) ?? 0

            guard !climbName.isEmpty, !blockNumber.isEmpty, latitude != 0 else { continue }

            let blockKey = "\(region)_\(blockNumber)_\(latitude)_\(longitude)"

            if blockCache[blockKey] == nil {
                let block = Block(number: blockNumber, name: area, region: region, latitude: latitude, longitude: longitude)
                context.insert(block)
                blockCache[blockKey] = block
            }

            let verified = fields.count > 6 ? fields[6].lowercased() != "false" : true
            let climb = Climb(name: climbName, grade: grade, isVerified: verified)
            climb.block = blockCache[blockKey]
            context.insert(climb)
        }
    }

    private static func parseCSVLine(_ line: String) -> [String] {
        var fields: [String] = []
        var current = ""
        var inQuotes = false

        for char in line {
            if char == "\"" {
                inQuotes.toggle()
            } else if char == "," && !inQuotes {
                fields.append(current.trimmingCharacters(in: .whitespaces))
                current = ""
            } else {
                current.append(char)
            }
        }
        fields.append(current.trimmingCharacters(in: .whitespaces))
        return fields
    }
}
