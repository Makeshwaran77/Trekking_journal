import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class DashboardViewModel {
    func totalDistance(_ treks: [Trek]) -> Double {
        treks.reduce(0) { $0 + $1.distance }
    }

    func toughest(_ treks: [Trek]) -> Trek? {
        treks.max { rank($0.difficulty) < rank($1.difficulty) }
    }

    func highestAltitude(_ treks: [Trek]) -> Int {
        treks.map(\.altitude).max() ?? 0
    }

    func count(_ difficulty: Difficulty, in treks: [Trek]) -> Int {
        treks.filter { $0.difficulty == difficulty }.count
    }

    private func rank(_ difficulty: Difficulty) -> Int {
        Difficulty.allCases.firstIndex(of: difficulty) ?? 0
    }
}

@MainActor
@Observable
final class TrekListViewModel {
    var searchText = ""
    var selectedDifficulty: Difficulty?
    var selectedYear: Int?

    func filtered(_ treks: [Trek]) -> [Trek] {
        treks.filter { trek in
            let matchesText = searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                trek.name.localizedCaseInsensitiveContains(searchText) ||
                trek.location.localizedCaseInsensitiveContains(searchText)
            let matchesDifficulty = selectedDifficulty == nil || trek.difficulty == selectedDifficulty
            let matchesYear = selectedYear == nil || Calendar.current.component(.year, from: trek.date) == selectedYear
            return matchesText && matchesDifficulty && matchesYear
        }.sorted { $0.date > $1.date }
    }
}

@MainActor
@Observable
final class TrekFormViewModel {
    var errorMessage: String?

    func save(
        name: String,
        location: String,
        date: Date,
        distance: String,
        duration: String,
        altitude: String,
        members: String,
        notes: String,
        difficulty: Difficulty,
        existingTrek: Trek?,
        context: ModelContext
    ) -> Bool {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanLocation = location.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanName.isEmpty, !cleanLocation.isEmpty else {
            errorMessage = "Enter both the trek name and location."
            return false
        }
        guard let km = Double(distance), km.isFinite, (0.1...10000).contains(km),
              let hours = Double(duration), hours.isFinite, (0.1...1000).contains(hours),
              let meters = Int(altitude), (0...10000).contains(meters) else {
            errorMessage = "Enter valid values: distance 0.1–10,000 km, duration 0.1–1,000 hours and altitude 0–10,000 m."
            return false
        }
        guard date <= Calendar.current.startOfDay(for: .now).addingTimeInterval(86_399) else {
            errorMessage = "Trek date cannot be in the future."
            return false
        }

        if let existingTrek {
            existingTrek.name = cleanName
            existingTrek.location = cleanLocation
            existingTrek.date = date
            existingTrek.distance = km
            existingTrek.durationHours = hours
            existingTrek.altitude = meters
            existingTrek.members = members.trimmingCharacters(in: .whitespacesAndNewlines)
            existingTrek.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
            existingTrek.difficulty = difficulty
        } else {
            context.insert(Trek(
                name: cleanName,
                location: cleanLocation,
                date: date,
                distance: km,
                durationHours: hours,
                altitude: meters,
                members: members.trimmingCharacters(in: .whitespacesAndNewlines),
                notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
                difficulty: difficulty
            ))
        }

        do {
            try context.save()
            errorMessage = nil
            return true
        } catch {
            context.rollback()
            errorMessage = "Could not save this trek. Please try again."
            return false
        }
    }
}
