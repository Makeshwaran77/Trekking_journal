import Foundation
import SwiftData
import SwiftUI

@MainActor
@Observable
final class TrekStore {
    var searchText = ""
    var selectedDifficulty: Difficulty?
    var selectedYear: Int?

    func filtered(_ treks: [Trek]) -> [Trek] {
        treks.filter { trek in
            let matchesText = searchText.isEmpty ||
                trek.name.localizedCaseInsensitiveContains(searchText) ||
                trek.location.localizedCaseInsensitiveContains(searchText)
            let matchesDifficulty = selectedDifficulty == nil || trek.difficulty == selectedDifficulty
            let matchesYear = selectedYear == nil || Calendar.current.component(.year, from: trek.date) == selectedYear
            return matchesText && matchesDifficulty && matchesYear
        }.sorted { $0.date > $1.date }
    }

    func totalDistance(_ treks: [Trek]) -> Double {
        treks.reduce(0) { $0 + $1.distance }
    }

    func toughest(_ treks: [Trek]) -> Trek? {
        treks.max { rank($0.difficulty) < rank($1.difficulty) }
    }

    private func rank(_ difficulty: Difficulty) -> Int {
        Difficulty.allCases.firstIndex(of: difficulty) ?? 0
    }
}