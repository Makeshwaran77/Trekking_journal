import SwiftUI
import SwiftData

struct DashboardView: View {
    @Query(sort: \Trek.date, order: .reverse) private var treks: [Trek]
    @State private var viewModel = DashboardViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("GOOD TO SEE YOU").font(.caption.bold()).tracking(1.8).foregroundStyle(TrailTheme.muted)
                        Text("Your adventures").font(.system(size: 28, weight: .bold, design: .rounded)).foregroundStyle(TrailTheme.ink)
                    }
                    Spacer()
                    Image(systemName: "leaf.fill").font(.title2).foregroundStyle(TrailTheme.forest)
                        .padding(13).background(.white, in: Circle())
                }
                MountainHero(height: 190)
                HStack(spacing: 12) {
                    StatCard(title: "TOTAL TREKS", value: "\(treks.count)", icon: "figure.hiking", tint: .green)
                    StatCard(title: "DISTANCE", value: String(format: "%.1f km", viewModel.totalDistance(treks)), icon: "point.topleft.down.to.point.bottomright.curvepath", tint: .orange)
                }
                HStack(spacing: 12) {
                    StatCard(title: "TOUGHEST", value: viewModel.toughest(treks)?.difficulty.rawValue ?? "—", icon: "mountain.2.fill", tint: .purple)
                    StatCard(title: "ALTITUDE", value: "\(viewModel.highestAltitude(treks)) m", icon: "arrow.up", tint: .blue)
                }
                HStack {
                    Text("Difficulty breakdown").font(.title3.bold())
                    Spacer()
                    Text("ALL TIME").font(.caption2.bold()).foregroundStyle(TrailTheme.muted)
                }
                VStack(spacing: 13) {
                    ForEach(Difficulty.allCases) { grade in
                        let count = viewModel.count(grade, in: treks)
                        HStack {
                            DifficultyPill(difficulty: grade)
                            GeometryReader { proxy in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(TrailTheme.canvas)
                                    Capsule().fill(gradeColor(grade)).frame(width: proxy.size.width * (treks.isEmpty ? 0 : CGFloat(count) / CGFloat(treks.count)))
                                }
                            }.frame(height: 9)
                            Text("\(count)").font(.caption.bold()).frame(width: 22, alignment: .trailing)
                        }
                    }
                }.padding(16).background(.white, in: RoundedRectangle(cornerRadius: 20))
                HStack {
                    Text("Recent adventures").font(.title3.bold())
                    Spacer()
                    NavigationLink("See all") { TrekListView() }.font(.subheadline.bold())
                }
                if treks.isEmpty {
                    ContentUnavailableView("No treks yet", systemImage: "mountain.2", description: Text("Log your first adventure to see it here."))
                } else {
                    ForEach(treks.prefix(3)) { trek in TrekRowCard(trek: trek) }
                }
            }.padding(20)
        }
        .trailBackground()
        .toolbar(.hidden, for: .navigationBar)
    }

    private func gradeColor(_ grade: Difficulty) -> Color {
        switch grade { case .easy: .green; case .moderate: .blue; case .hard: .orange; case .extreme: .red }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let tint: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon).font(.title3).foregroundStyle(tint)
            Text(value).font(.system(size: 23, weight: .bold, design: .rounded)).foregroundStyle(TrailTheme.ink).lineLimit(1).minimumScaleFactor(0.7)
            Text(title).font(.caption2.bold()).tracking(1).foregroundStyle(TrailTheme.muted)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(16).background(.white, in: RoundedRectangle(cornerRadius: 20))
    }
}