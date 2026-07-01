import MapKit

class BlockAnnotation: MKPointAnnotation {
    var blockId: UUID?
    var blockNumber: String = ""
    var climbNames: [String] = []
    var hasFavorite: Bool = false
    /// True when the block has climbs and every one of them has been logged.
    /// Used to dim the pin (a fully-ticked block), not to draw a badge.
    var allSent: Bool = false
}

class AmenityAnnotation: MKPointAnnotation {
    var amenityType: AmenityType = .water
}
