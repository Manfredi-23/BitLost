import Foundation
import SwiftData

enum SendStyle: String, CaseIterable, Codable {
    case flash = "Flash"
    case redpoint = "Redpoint"
    case project = "Project"

    var icon: String {
        switch self {
        case .flash: return "bolt.fill"
        case .redpoint: return "checkmark.circle.fill"
        case .project: return "arrow.trianglehead.counterclockwise"
        }
    }
}

@Model
final class Ascent {
    @Attribute(.unique) var id: UUID
    var date: Date
    var style: String
    var attempts: Int
    var notes: String
    var climb: Climb?

    var sendStyle: SendStyle {
        get { SendStyle(rawValue: style) ?? .redpoint }
        set { style = newValue.rawValue }
    }

    init(id: UUID = UUID(), date: Date = .now, style: SendStyle = .redpoint, attempts: Int = 1, notes: String = "") {
        self.id = id
        self.date = date
        self.style = style.rawValue
        self.attempts = attempts
        self.notes = notes
    }
}
