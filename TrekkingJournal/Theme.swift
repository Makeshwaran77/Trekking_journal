import SwiftUI

enum TrailTheme {
    static let ink = Color(red: 0.10, green: 0.17, blue: 0.15)
    static let forest = Color(red: 0.13, green: 0.36, blue: 0.28)
    static let lime = Color(red: 0.78, green: 0.91, blue: 0.43)
    static let canvas = Color(red: 0.96, green: 0.97, blue: 0.93)
    static let muted = Color(red: 0.43, green: 0.49, blue: 0.45)
}

struct TrailBackground: ViewModifier {
    func body(content: Content) -> some View {
        content.background(TrailTheme.canvas.ignoresSafeArea())
    }
}

extension View {
    func trailBackground() -> some View { modifier(TrailBackground()) }
}

struct MountainHero: View {
    var height: CGFloat = 210
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [TrailTheme.forest, .teal, TrailTheme.lime.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .overlay(alignment: .topTrailing) {
                    Image(systemName: "mountain.2.fill")
                        .font(.system(size: 76))
                        .foregroundStyle(.white.opacity(0.16))
                        .padding(24)
                }
                .frame(height: height)
            LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 5) {
                Text("THE OUTDOORS IS CALLING").font(.caption2.bold()).tracking(2)
                Text("Find your\nnext summit.").font(.system(size: 32, weight: .bold, design: .rounded))
            }.foregroundStyle(.white).padding(20)
        }.frame(height: height).clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

struct DifficultyPill: View {
    let difficulty: Difficulty
    var body: some View {
        Text(difficulty.rawValue.uppercased())
            .font(.system(size: 10, weight: .bold))
            .tracking(0.8)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(color.opacity(0.13), in: Capsule())
            .foregroundStyle(color)
    }
    private var color: Color {
        switch difficulty {
        case .easy: .green
        case .moderate: .blue
        case .hard: .orange
        case .extreme: .red
        }
    }
}