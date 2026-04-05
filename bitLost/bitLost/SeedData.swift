import Foundation
import SwiftData

struct SeedData {
    static func seedIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<Pin>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else { return }

        let pins = [
            Pin(name: "Bridge", latitude: 46.453, longitude: 8.812, pinDescription: "Historic stone bridge over the river"),
            Pin(name: "Church", latitude: 46.455, longitude: 8.816, pinDescription: "Village church of Chironico"),
            Pin(name: "Trailhead", latitude: 46.457, longitude: 8.810, pinDescription: "Start of the mountain hiking trail"),
            Pin(name: "Parking Lot", latitude: 46.452, longitude: 8.818, pinDescription: "Main parking area for visitors"),
            Pin(name: "Viewpoint", latitude: 46.458, longitude: 8.814, pinDescription: "Panoramic viewpoint over the valley"),
        ]

        for pin in pins {
            context.insert(pin)
        }

        try? context.save()
    }
}
