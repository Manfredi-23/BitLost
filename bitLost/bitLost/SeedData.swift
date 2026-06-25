import Foundation
import SwiftData

struct SeedData {
    static func seedIfNeeded(context: ModelContext) {
        var didSeed = false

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
            didSeed = true
        }

        if didSeed {
            try? context.save()
        }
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
