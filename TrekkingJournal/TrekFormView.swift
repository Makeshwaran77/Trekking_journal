import SwiftUI
import SwiftData

struct TrekFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    var trek: Trek?
    @State private var name = ""
    @State private var location = ""
    @State private var date = Date.now
    @State private var distance = ""
    @State private var duration = ""
    @State private var altitude = ""
    @State private var members = ""
    @State private var notes = ""
    @State private var difficulty: Difficulty = .moderate
    @State private var viewModel = TrekFormViewModel()

    init(trek: Trek? = nil) {
        self.trek = trek
        _name = State(initialValue: trek?.name ?? "")
        _location = State(initialValue: trek?.location ?? "")
        _date = State(initialValue: trek?.date ?? .now)
        _distance = State(initialValue: trek.map { String($0.distance) } ?? "")
        _duration = State(initialValue: trek.map { String($0.durationHours) } ?? "")
        _altitude = State(initialValue: trek.map { String($0.altitude) } ?? "")
        _members = State(initialValue: trek?.members ?? "")
        _notes = State(initialValue: trek?.notes ?? "")
        _difficulty = State(initialValue: trek?.difficulty ?? .moderate)
    }

    var body: some View {
        Form {
            Section("TREK INFORMATION") {
                TextField("Trek name", text: $name)
                TextField("Location", text: $location)
                DatePicker("Date completed", selection: $date, displayedComponents: .date)
                TextField("Distance (km)", text: $distance).keyboardType(.decimalPad)
                TextField("Duration (hours)", text: $duration).keyboardType(.decimalPad)
                TextField("Highest altitude (m)", text: $altitude).keyboardType(.numberPad)
            }
            Section("DIFFICULTY") {
                Picker("Trail grade", selection: $difficulty) {
                    ForEach(Difficulty.allCases) { grade in Text(grade.rawValue).tag(grade) }
                }
            }
            Section("THE CREW & MEMORIES") {
                TextField("Group members", text: $members, axis: .vertical)
                TextField("Notes and memories", text: $notes, axis: .vertical).lineLimit(4...8)
            }
            if let errorMessage = viewModel.errorMessage { Section { Text(errorMessage).foregroundStyle(.red) } }
            Section {
                Button(trek == nil ? "Save adventure" : "Update adventure", action: save)
                    .font(.headline).frame(maxWidth: .infinity)
            }
        }
        .navigationTitle(trek == nil ? "New trek" : "Edit trek")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } } }
    }

    private func save() {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorText = "Please enter both a trek name and location."; return
        }
        guard let km = Double(distance), km > 0,
              let hours = Double(duration), hours > 0,
              let meters = Int(altitude), meters > 0 else {
            errorText = "Enter valid positive distance, duration and altitude values."; return
        }
        if let trek {
            trek.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
            trek.location = location.trimmingCharacters(in: .whitespacesAndNewlines)
            trek.date = date
            trek.distance = km
            trek.durationHours = hours
            trek.altitude = meters
            trek.members = members
            trek.notes = notes
            trek.difficulty = difficulty
        } else {
            context.insert(Trek(name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                location: location.trimmingCharacters(in: .whitespacesAndNewlines), date: date,
                distance: km, durationHours: hours, altitude: meters, members: members,
                notes: notes, difficulty: difficulty))
        }
        do { try context.save(); dismiss() }
        catch { errorText = "Could not save this trek. Please try again." }
    }
}