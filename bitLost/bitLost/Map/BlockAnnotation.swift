import MapKit

class BlockAnnotation: MKPointAnnotation {
    var blockId: UUID?
    var blockNumber: String = ""
}

class AmenityAnnotation: MKPointAnnotation {
    var amenityType: AmenityType = .water
}
