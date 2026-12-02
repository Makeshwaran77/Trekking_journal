import SwiftUI
import SwiftData

struct TrekListView: View {
    @Query(sort: \Trek.date, order: .reverse) private var treks: [Trek]
    @State private var store = TrekStore()
    @State private var showFilters = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                MountainHero(height: 150)
                HStack {
                    VStack(alignment: .leading) {
                        Text("Your trail log").font(.system(size: 27, weight: .bold, design: .rounded))
                        Text("\(treks.count) adventures recorded").font(.subheadline).foregroundStyle(TrailTheme.muted)
                    }
                    Spacer()
                    Button { showFilters.toggle() } label: {
                        Image(systemName: "slider.horizontal.3").font(.title3).padding(12).background(.white, in: Circle())
                    }
                }
                TextField("Search trek or location", text: $store.searchText)
                    .padding(14).background(.white, in: RoundedRectangle(cornerRadius: 14))
                if showFilters {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("DIFFICULTY").font(.caption.bold()).foregroundStyle(TrailTheme.muted)
                        Picker("Difficulty", selection: Binding(get: { store.selectedDifficulty?.rawValue ?? "All" }, set: { store.selectedDifficulty = Difficulty(rawValue: $0) })) {
                            Text("All").tag("All")
                            ForEach(Difficulty.allCases) { Text($0.rawValue).tag($0.rawValue) }
                        }.pickerStyle(.segmented)
                        HStack {
                            Text("YEAR").font(.caption.bold()).foregroundStyle(TrailTheme.muted)
                            Spacer()
                            Picker("Year", selection: Binding(get: { store.selectedYear ?? 0 }, set: { store.selectedYear = $0 == 0 ? nil : $0 })) {
                                Text("All years").tag(0)
                                ForEach(Array(Set(treks.map { Calendar.current.component(.year, from: $0.date) })).sorted(by: >), id: \.self) { year in Text(String(year)).tag(year) }
                            }
                        }
                    }.padding(14).background(.white, in: RoundedRectangle(cornerRadius: 16))
                }
                let results = store.filtered(treks)
                if results.isEmpty {
                    ContentUnavailableView("No matching treks", systemImage: "magnifyingglass", description: Text("Try changing your search or filters."))
                } else {
                    ForEach(results) { trek in TrekRowCard(trek: trek) }
                }
            }.padding(20)
        }
        .trailBackground()
        .navigationTitle("My Treks")
        .toolbar { ToolbarItem(placement: .topBarTrailing) { NavigationLink { TrekFormView() } label: { Image(systemName: "plus").fontWeight(.bold) } } }
    }
}

struct TrekRowCard: View {
    @Bindable var trek: Trek
    var body: some View {
        NavigationLink {
            TrekDetailView(trek: trek)
        } label: {
            HStack(spacing: 14) {
                AsyncImage(url: URL(string: trek.imageURL.isEmpty ? "https://images.unsplash.com/photo-1551632811-561732d1e306?w=300&q=70" : trek.imageURL)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    LinearGradient(colors: [TrailTheme.forest, .teal], startPoint: .topLeading, endPoint: .bottomTrailing)
                        .overlay(Image(systemName: "mountain.2.fill").font(.title).foregroundStyle(.white.opacity(0.8)))
                }.frame(width: 104, height: 112).clipShape(RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 7) {
                    Text(trek.name).font(.headline).foregroundStyle(TrailTheme.ink).lineLimit(1)
                    Label(trek.location, systemImage: "mappin.and.ellipse").font(.caption).foregroundStyle(TrailTheme.muted).lineLimit(1)
                    HStack {
                        Label(String(format: "%.1f km", trek.distance), systemImage: "figure.walk")
                        Spacer()
                        DifficultyPill(difficulty: trek.difficulty)
                    }.font(.caption2)
                    Text(trek.date.formatted(date: .abbreviated, time: .omitted)).font(.caption2).foregroundStyle(TrailTheme.muted)
                }
            }.padding(12).background(.white, in: RoundedRectangle(cornerRadius: 20))
        }.buttonStyle(.plain)
    }
}

struct TrekDetailView: View {
    @Bindable var trek: Trek
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                AsyncImage(url: URL(string: trek.imageURL.isEmpty ? "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=1000&q=75" : trek.imageURL)) { image in
                    image.resizable().scaledToFill()
                } placeholder: { LinearGradient(colors: [TrailTheme.forest, .teal], startPoint: .topLeading, endPoint: .bottomTrailing) }
                    .frame(height: 250).clipped().clipShape(RoundedRectangle(cornerRadius: 22))
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(trek.name).font(.largeTitle.bold())
                        Label(trek.location, systemImage: "mappin.and.ellipse").foregroundStyle(TrailTheme.muted)
                    }
                    Spacer()
                    DifficultyPill(difficulty: trek.difficulty)
                }
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    DetailMetric(title: "DISTANCE", value: String(format: "%.1f km", trek.distance), icon: "figure.walk")
                    DetailMetric(title: "DURATION", value: String(format: "%.1f hrs", trek.durationHours), icon: "clock")
                    DetailMetric(title: "ALTITUDE", value: "\(trek.altitude) m", icon: "arrow.up")
                    DetailMetric(title: "DATE", value: trek.date.formatted(date: .abbreviated, time: .omitted), icon: "calendar")
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("GROUP MEMBERS").font(.caption.bold()).foregroundStyle(TrailTheme.muted)
                    Text(trek.members.isEmpty ? "Solo adventure" : trek.members)
                    Divider()
                    Text("YOUR MEMORIES").font(.caption.bold()).foregroundStyle(TrailTheme.muted)
                    Text(trek.notes.isEmpty ? "No notes added yet." : trek.notes)
                }.padding(18).frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 18))
            }.padding(20)
        }.trailBackground()
        .navigationTitle("Trek details").navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Edit trek", systemImage: "pencil") { editing = true }
                    Button("Delete trek", systemImage: "trash", role: .destructive) { confirmDelete = true }
                } label: { Image(systemName: "ellipsis.circle") }
            }
        }
        .sheet(isPresented: $editing) { NavigationStack { TrekFormView(trek: trek) } }
        .confirmationDialog("Delete this trek?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) { context.delete(trek); dismiss() }
        } message: { Text("This action cannot be undone.") }
    }
}

struct DetailMetric: View {
    let title: String
    let value: String
    let icon: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon).foregroundStyle(TrailTheme.forest)
            Text(value).font(.headline)
            Text(title).font(.caption2.bold()).foregroundStyle(TrailTheme.muted)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(16).background(.white, in: RoundedRectangle(cornerRadius: 16))
    }
}