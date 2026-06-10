import SwiftUI

// MARK: - Theme definition

enum BannerTheme: String, CaseIterable, Identifiable {
    case mojoJo      = "Mojo-Jo"
    case superman    = "Superman"
    case breakingNews = "Breaking News"

    var id: String { rawValue }

    // MARK: Gradient
    // Mojo-Jo: transparent/white → pink → magenta → orange  (Figma 1205:5335)
    // Superman: transparent/white → vivid red → deep crimson (Figma 1210:5407)

    var gradient: LinearGradient {
        switch self {
        case .mojoJo:
            return LinearGradient(
                stops: [
                    .init(color: Color(red: 1.00, green: 0.87, blue: 0.95).opacity(0.10), location: 0.00),
                    .init(color: Color(red: 0.98, green: 0.65, blue: 0.90).opacity(0.72), location: 0.12),
                    .init(color: Color(red: 0.94, green: 0.38, blue: 0.78).opacity(0.88), location: 0.30),
                    .init(color: Color(red: 0.92, green: 0.28, blue: 0.72).opacity(0.90), location: 0.55),
                    .init(color: Color(red: 1.00, green: 0.48, blue: 0.38).opacity(0.90), location: 0.78),
                    .init(color: Color(red: 1.00, green: 0.60, blue: 0.20).opacity(0.92), location: 1.00),
                ],
                startPoint: .leading, endPoint: .trailing
            )
        case .superman:
            return LinearGradient(
                stops: [
                    .init(color: Color(red: 1.00, green: 0.90, blue: 0.88).opacity(0.10), location: 0.00),
                    .init(color: Color(red: 0.88, green: 0.12, blue: 0.10).opacity(0.72), location: 0.12),
                    .init(color: Color(red: 0.80, green: 0.07, blue: 0.07).opacity(0.88), location: 0.32),
                    .init(color: Color(red: 0.72, green: 0.06, blue: 0.06).opacity(0.92), location: 0.60),
                    .init(color: Color(red: 0.60, green: 0.04, blue: 0.04).opacity(0.90), location: 1.00),
                ],
                startPoint: .leading, endPoint: .trailing
            )
        case .breakingNews:
            // Figma 1230:7167 — transparent white → orange-red → deep red
            return LinearGradient(
                stops: [
                    .init(color: Color(red: 1.00, green: 0.95, blue: 0.90).opacity(0.10), location: 0.00),
                    .init(color: Color(red: 0.95, green: 0.30, blue: 0.10).opacity(0.72), location: 0.12),
                    .init(color: Color(red: 0.88, green: 0.12, blue: 0.08).opacity(0.88), location: 0.35),
                    .init(color: Color(red: 0.75, green: 0.06, blue: 0.05).opacity(0.92), location: 0.65),
                    .init(color: Color(red: 0.55, green: 0.03, blue: 0.03).opacity(0.95), location: 1.00),
                ],
                startPoint: .leading, endPoint: .trailing
            )
        }
    }

    // MARK: Mascot image name (must match Assets.xcassets imageset name)

    var mascotImageName: String {
        switch self {
        case .mojoJo:      return "Mascot"
        case .superman:    return "SupermanMascot"
        case .breakingNews: return "BreakingNewsMascot"
        }
    }

    // MARK: Music (optional — nil = no music)

    var musicResource: String? {
        switch self {
        case .mojoJo:      return "mojo-jojo-theme"
        case .superman:    return "superman-theme"
        case .breakingNews: return "aaj-tak-theme"
        }
    }

    // MARK: Layout
    //
    // Mojo-Jo  — character floats ABOVE the pill (mascotAbove = 196pt)
    //   totalHeight = pillHeight(69) + mascotAbove(196) = 265
    //   totalWidth  = 516
    //   mascot: trailing-aligned, fills totalHeight, offset y+30
    //
    // Superman — character is FLAT alongside the pill (mascotAbove = 0)
    //   totalHeight = pillHeight(69)
    //   totalWidth  = 612  (pill 467 + mascot overhang 145)
    //   mascot: x=357 in frame, w=255, h=69

    static let pillWidth:  CGFloat = 467
    static let pillHeight: CGFloat = 69

    var mascotAbove: CGFloat {
        switch self {
        case .mojoJo:      return 196
        case .superman:    return 0
        case .breakingNews: return 0
        }
    }

    var totalHeight: CGFloat { Self.pillHeight + mascotAbove }

    var totalWidth: CGFloat {
        switch self {
        case .mojoJo:      return 516
        case .superman:    return 612
        case .breakingNews: return 612
        }
    }

    // MARK: Menu bar icon tint

    var accentColor: Color {
        switch self {
        case .mojoJo:      return Color(red: 0.85, green: 0.30, blue: 0.70)
        case .superman:    return Color(red: 0.80, green: 0.08, blue: 0.08)
        case .breakingNews: return Color(red: 0.88, green: 0.12, blue: 0.08)
        }
    }
}
