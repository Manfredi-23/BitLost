import Foundation
import CoreLocation

enum AmenityType: String, CaseIterable {
    case toilet
    case parking
    case bar
    case water

    var iconName: String {
        switch self {
        case .toilet:  return "icon-toilet"
        case .parking: return "icon-parking"
        case .bar:     return "icon-beer"
        case .water:   return "icon-water"
        }
    }
}

struct AmenityPin: Identifiable {
    let id = UUID()
    let type: AmenityType
    let name: String
    let coordinate: CLLocationCoordinate2D
    let keywords: [String]
}
