import Foundation
import SwiftData

@Model
final class Block {
    @Attribute(.unique) var id: UUID
    var number: String
    var name: String?
    var region: String
    var latitude: Double
    var longitude: Double
    @Relationship(deleteRule: .cascade, inverse: \Climb.block)
    var climbs: [Climb] = []

    init(id: UUID = UUID(), number: String, name: String? = nil, region: String = "", latitude: Double, longitude: Double) {
        self.id = id
        self.number = number
        self.name = name
        self.region = region
        self.latitude = latitude
        self.longitude = longitude
    }
}
