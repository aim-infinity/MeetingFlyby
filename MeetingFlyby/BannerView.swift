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

// MARK: - Layout constants (match Figma node 1197:2644, ratio ≈ 1×)

enum BannerLayout {
    static let pillWidth:     CGFloat = 560
    static let pillHeight:    CGFloat = 68
    /// How much the mascot extends ABOVE the pill
    static let mascotAbove:   CGFloat = 108
    /// Total window height = pill + mascot extension above
    static let totalHeight:   CGFloat = pillHeight + mascotAbove
    static let cornerRadius:  CGFloat = 12
    static let mascotWidth:   CGFloat = 118
}

// MARK: - Banner View

struct BannerView: View {
    let event: MeetingEvent
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottomLeading) {
                // ── Mascot (right side, extends above pill) ──────────────
                mascotLayer
                    .frame(
                        width: BannerLayout.mascotWidth,
                        height: BannerLayout.totalHeight
                    )
                    .frame(
                        maxWidth: BannerLayout.pillWidth,
                        maxHeight: BannerLayout.totalHeight,
                        alignment: .bottomTrailing
                    )

                // ── Pill (bottom of the view) ─────────────────────────────
                pillLayer
                    .frame(
                        width: BannerLayout.pillWidth,
                        height: BannerLayout.pillHeight
                    )
            }
            .frame(
                width: BannerLayout.pillWidth,
                height: BannerLayout.totalHeight
            )
        }
        .buttonStyle(.plain)
        .onHover { inside in
            if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
        }
    }

    // MARK: Pill

    private var pillLayer: some View {
        ZStack {
            // Outer glow — blurred copy, slightly expanded
            RoundedRectangle(cornerRadius: BannerLayout.cornerRadius)
                .fill(pillGradient)
                .blur(radius: 22)
                .opacity(0.55)
                .padding(.horizontal, -10)
                .padding(.vertical, -6)

            // Main pill body
            RoundedRectangle(cornerRadius: BannerLayout.cornerRadius)
                .fill(pillGradient)

            // Subtle top-edge glass highlight
            RoundedRectangle(cornerRadius: BannerLayout.cornerRadius)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.35),
                            Color.white.opacity(0.05),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )

            // Text content
            pillText
        }
    }

    private var pillGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(red: 0.16, green: 0.05, blue: 0.38), location: 0.00), // deep purple
                .init(color: Color(red: 0.48, green: 0.19, blue: 0.75), location: 0.42), // mid purple
                .init(color: Color(red: 0.91, green: 0.12, blue: 0.57), location: 1.00), // hot pink
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    private var pillText: some View {
        HStack(spacing: 0) {
            // Left padding mirrors Figma (x=118 in 568-wide pill ≈ 21%)
            Spacer().frame(width: BannerLayout.pillWidth * 0.20)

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
            // Right gap keeps text clear of mascot overlap
            Spacer().frame(width: BannerLayout.mascotWidth * 0.5)
        }
    }

    // MARK: Mascot

    private var mascotLayer: some View {
        Group {
            if let img = NSImage(named: "Mascot") {
                // Drop your mascot PNG into Assets.xcassets → New Image Set → name it "Mascot"
                Image(nsImage: img)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else {
                // Placeholder until the real mascot image is added
                placeholderMascot
            }
        }
    }

    private var placeholderMascot: some View {
        ZStack(alignment: .bottom) {
            // Mimics the character silhouette shape from the design
            Ellipse()
                .fill(Color(red: 0.18, green: 0.05, blue: 0.30))
                .frame(width: 72, height: 80)

            // Wing
            Ellipse()
                .fill(Color(red: 0.22, green: 0.06, blue: 0.40))
                .frame(width: 44, height: 90)
                .rotationEffect(.degrees(-35))
                .offset(x: -22, y: -28)

            // Eyes
            HStack(spacing: 8) {
                eyeView
                eyeView
            }
            .offset(y: -22)

            // Shell swirl
            Circle()
                .strokeBorder(Color.white.opacity(0.5), lineWidth: 2)
                .frame(width: 28, height: 28)
                .offset(y: -10)
        }
        .frame(width: BannerLayout.mascotWidth, height: BannerLayout.totalHeight, alignment: .bottom)
    }

    private var eyeView: some View {
        ZStack {
            Circle().fill(Color.white).frame(width: 14, height: 14)
            Circle().fill(Color(red: 0.4, green: 0.1, blue: 0.7)).frame(width: 8, height: 8)
            Circle().fill(Color.black).frame(width: 5, height: 5)
        }
    }
}
