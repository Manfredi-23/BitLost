import Foundation
import CoreLocation

struct AmenityStore {
    static let amenities: [AmenityPin] = [
        AmenityPin(
            type: .toilet,
            name: "Toilet",
            coordinate: CLLocationCoordinate2D(latitude: 46.430771, longitude: 8.845493),
            keywords: ["toilet", "toilets", "wc", "bathroom", "restroom", "restrooms", "public toilet", "loo", "lavatory", "pee", "piss"]
        ),
        AmenityPin(
            type: .parking,
            name: "Parking 1",
            coordinate: CLLocationCoordinate2D(latitude: 46.430817, longitude: 8.845644),
            keywords: ["parking", "park", "parking spot", "car park", "parking lot", "park here", "leave car", "where to park", "park car"]
        ),
        AmenityPin(
            type: .parking,
            name: "Parking 2",
            coordinate: CLLocationCoordinate2D(latitude: 46.432434, longitude: 8.848264),
            keywords: ["parking", "park", "parking spot", "car park", "parking lot", "park here", "leave car", "where to park", "park car"]
        ),
        AmenityPin(
            type: .bar,
            name: "Bar",
            coordinate: CLLocationCoordinate2D(latitude: 46.424064, longitude: 8.844438),
            keywords: ["bar", "bars", "pub", "pubs", "drinks", "drink", "beer", "beers", "alcohol", "get a beer", "grab a drink"]
        ),
        AmenityPin(
            type: .water,
            name: "Water",
            coordinate: CLLocationCoordinate2D(latitude: 46.424321, longitude: 8.844384),
            keywords: ["water", "drinking water", "refill", "refill bottle", "water fountain", "fountain", "tap water", "potable water"]
        ),
    ]

    static func search(query: String) -> [AmenityPin] {
        let lowered = query.lowercased().trimmingCharacters(in: .whitespaces)
        guard !lowered.isEmpty else { return [] }
        return amenities.filter { pin in
            pin.keywords.contains { keyword in
                keyword.contains(lowered) || lowered.contains(keyword)
            }
        }
    }
}
