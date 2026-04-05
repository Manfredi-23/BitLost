import Foundation
import SwiftData

@Model
final class Pin {
    var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var pinDescription: String?

    init(id: UUID = UUID(), name: String, latitude: Double, longitude: Double, pinDescription: String? = nil) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.pinDescription = pinDescription
    }
}
