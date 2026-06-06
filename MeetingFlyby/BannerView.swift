import SwiftUI
import AppKit

// MARK: - Model

struct MeetingEvent {
    let title: String
    let startDate: Date
    let meetingURL: URL?

    var minutesUntilStart: Int {
        max(0, Int(startDate.timeIntervalSinceNow / 60))
    }
}

// MARK: - Layout constants
//
// Derived from Figma node 1197:2644 (617 × 223 frame):
//   Pill  → y=126, w=568, h=69
//   Mascot→ x=495, y=0,   w=122, h=223  (exported @2x = 244×446px)
//
// We keep pill at ~1× and scale mascot proportionally.

enum BannerLayout {
    static let pillWidth:    CGFloat = 548
    static let pillHeight:   CGFloat = 68
    // Mascot fills the full window height; extends this far above the pill.
    // Figma ratio: mascotAbove/pillHeight = (223-69)/69 ≈ 2.23 — we use a
    // slightly tighter value so the window doesn't reach the menu bar.
    static let mascotAbove:  CGFloat = 105
    // Natural mascot width at totalHeight: 223pt tall → 122/223 * totalHeight
    static let totalHeight:  CGFloat = pillHeight + mascotAbove      // 173
    static let mascotWidth:  CGFloat = (122.0 / 223.0) * totalHeight // ≈ 95
    // A little breathing room so the mascot doesn't hard-clip at the window edge
    static let rightPad:     CGFloat = 12
    static let totalWidth:   CGFloat = pillWidth + rightPad          // 560
    static let cornerRadius: CGFloat = 12
}

// MARK: - Banner View

struct BannerView: View {
    let event: MeetingEvent
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottomLeading) {
                pillLayer
                mascotLayer
            }
            .frame(width: BannerLayout.totalWidth, height: BannerLayout.totalHeight)
        }
        .buttonStyle(.plain)
        .onHover { inside in
            if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
        }
    }

    // MARK: - Pill

    private var pillLayer: some View {
        ZStack {
            // Main pill — shadows act as the glow.
            // Positive y-offset shifts the shadow centre DOWN inside the pill so
            // it cannot escape above the pill's top edge (no upward bleed).
            RoundedRectangle(cornerRadius: BannerLayout.cornerRadius)
                .fill(pillGradient)
                .shadow(
                    color: Color(red: 0.55, green: 0.08, blue: 0.72).opacity(0.75),
                    radius: 16, x: 0, y: 20
                )
                .shadow(
                    color: Color(red: 0.88, green: 0.10, blue: 0.52).opacity(0.45),
                    radius: 9, x: 0, y: 14
                )

            // Glass top-edge sheen
            RoundedRectangle(cornerRadius: BannerLayout.cornerRadius)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.28), Color.white.opacity(0.03)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )

            pillText
        }
        .frame(width: BannerLayout.pillWidth, height: BannerLayout.pillHeight)
        // Left-edge fade: pill dissolves into transparency over the first ~7%
        .mask(
            LinearGradient(
                stops: [
                    .init(color: .clear,              location: 0.00),
                    .init(color: .black.opacity(0.4), location: 0.03),
                    .init(color: .black,              location: 0.08),
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }

    private var pillGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(red: 0.16, green: 0.04, blue: 0.38), location: 0.00), // deep purple
                .init(color: Color(red: 0.47, green: 0.18, blue: 0.74), location: 0.40), // mid purple
                .init(color: Color(red: 0.91, green: 0.11, blue: 0.56), location: 1.00), // hot pink
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    private var pillText: some View {
        // From Figma: text x=118 in a 568-wide pill ≈ 20.8% from left
        HStack(spacing: 0) {
            Spacer().frame(width: BannerLayout.pillWidth * 0.205)

            (
                Text("Meeting is going to start in next ")
                    .font(.system(size: 14, weight: .regular))
                +
                Text("\(event.minutesUntilStart) mins")
                    .font(.system(size: 14, weight: .bold))
            )
            .foregroundColor(.white)
            .lineLimit(1)

            Spacer()

            // Keep text clear of mascot overlap (mascot covers ~last 20% of pill)
            Spacer().frame(width: BannerLayout.pillWidth * 0.18)
        }
    }

    // MARK: - Mascot
    //
    // Positioned at the trailing edge of the view, full height.
    // The mascot naturally overlaps the right portion of the pill —
    // matching the Figma layout where the character sits on top of the banner.

    private var mascotLayer: some View {
        Image("Mascot")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(height: BannerLayout.totalHeight)
            .frame(maxWidth: BannerLayout.totalWidth, alignment: .trailing)
    }
}
