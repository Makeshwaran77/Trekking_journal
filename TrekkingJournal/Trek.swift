import Foundation
import SwiftData

enum Difficulty: String, CaseIterable, Codable, Identifiable {
    case easy = "Easy", moderate = "Moderate", hard = "Hard", extreme = "Extreme"
    var id: String { rawValue }
    var colorName: String {
        switch self {
        case .easy: "green"
        case .moderate: "blue"
        case .hard: "orange"
        case .extreme: "red"
        }
    }
}

@Model
final class Trek {
    var id: UUID
    var name: String
    var location: String
    var date: Date
    var distance: Double
    var durationHours: Double
    var altitude: Int
    var members: String
    var notes: String
    var difficultyRaw: String
    var imageURL: String

    var difficulty: Difficulty {
        get { Difficulty(rawValue: difficultyRaw) ?? .moderate }
        set { difficultyRaw = newValue.rawValue }
    }

    init(name: String, location: String, date: Date = .now, distance: Double,
         durationHours: Double, altitude: Int, members: String, notes: String,
         difficulty: Difficulty = .moderate, imageURL: String = "") {
        self.id = UUID()
        self.name = name
        self.location = location
        self.date = date
        self.distance = distance
        self.durationHours = durationHours
        self.altitude = altitude
        self.members = members
        self.notes = notes
        self.difficultyRaw = difficulty.rawValue
        self.imageURL = imageURL
    }
}