import MapKit

class BlockAnnotation: MKPointAnnotation {
    var blockId: UUID?
    var blockNumber: String = ""
    var climbNames: [String] = []
    var hasFavorite: Bool = false
    var hasSent: Bool = false
}

class AmenityAnnotation: MKPointAnnotation {
    var amenityType: AmenityType = .water
}
