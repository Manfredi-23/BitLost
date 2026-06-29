import Foundation
import SwiftData

@Model
final class Climb {
    @Attribute(.unique) var id: UUID
    var name: String
    var grade: String
    var isFavorite: Bool
    var isVerified: Bool
    var block: Block?
    @Relationship(deleteRule: .cascade, inverse: \Ascent.climb)
    var ascents: [Ascent] = []

    var isSent: Bool { !ascents.isEmpty }

    var blockNumber: String {
        block?.number ?? "–"
    }

    init(id: UUID = UUID(), name: String, grade: String, isFavorite: Bool = false, isVerified: Bool = true) {
        self.id = id
        self.name = name
        self.grade = grade
        self.isFavorite = isFavorite
        self.isVerified = isVerified
    }
}
