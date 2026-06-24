import MapKit

class BlockAnnotation: MKPointAnnotation {
    var blockId: UUID?
    var blockNumber: String = ""
    var climbNames: [String] = []
}

class AmenityAnnotation: MKPointAnnotation {
    var amenityType: AmenityType = .water
}
