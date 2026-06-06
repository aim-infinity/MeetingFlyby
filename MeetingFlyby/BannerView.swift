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

enum BannerLayout {
    static let pillWidth:      CGFloat = 500
    static let pillHeight:     CGFloat = 68
    static let mascotAbove:    CGFloat = 148
    static let totalHeight:    CGFloat = pillHeight + mascotAbove      // 216
    // Natural width at totalHeight: 216 × (122/223) ≈ 118pt
    static let mascotWidth:    CGFloat = 118
    // Figma: mascot starts at 87% of pill width (x=495 in 568-wide pill).
    // It overlaps the last ~68pt of the pill, and extends ~50pt beyond the right edge.
    // totalWidth = pillWidth + mascot-overhang-beyond-pill + small-pad
    //            = 500 + 50 + 10 = 560
    static let mascotRightPad: CGFloat = 10
    static let totalWidth:     CGFloat = 560
    static let cornerRadius:   CGFloat = 12
}

// MARK: - Banner View

struct BannerView: View {
    let event: MeetingEvent
    let onTap: () -> Void

    @State private var shimmerOffset: CGFloat = -200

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
        .onAppear { startShimmer() }
    }

    // MARK: - Pill

    private var pillLayer: some View {
        ZStack {
            // Pill body
            RoundedRectangle(cornerRadius: BannerLayout.cornerRadius)
                .fill(pillGradient)
                .shadow(color: Color(red: 0.55, green: 0.08, blue: 0.72).opacity(0.7),
                        radius: 16, x: 0, y: 20)
                .shadow(color: Color(red: 0.88, green: 0.10, blue: 0.52).opacity(0.4),
                        radius: 9,  x: 0, y: 14)

            // Animated shimmer sweep
            shimmerOverlay

            // Glass sheen
            RoundedRectangle(cornerRadius: BannerLayout.cornerRadius)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.28), Color.white.opacity(0.03)],
                        startPoint: .top, endPoint: .bottom
                    ),
                    lineWidth: 1
                )

            pillText
        }
        .frame(width: BannerLayout.pillWidth, height: BannerLayout.pillHeight)
        // Left-edge dissolve — clear for first 15%, soft ramp up
        .mask(
            LinearGradient(
                stops: [
                    .init(color: .clear,              location: 0.00),
                    .init(color: .black.opacity(0.25), location: 0.05),
                    .init(color: .black.opacity(0.75), location: 0.10),
                    .init(color: .black,               location: 0.16),
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }

    // Shimmer: a narrow bright band that sweeps left → right repeatedly
    private var shimmerOverlay: some View {
        GeometryReader { geo in
            LinearGradient(
                colors: [.clear, .white.opacity(0.22), .clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: geo.size.width * 0.28)
            .offset(x: shimmerOffset)
        }
        .clipShape(RoundedRectangle(cornerRadius: BannerLayout.cornerRadius))
        .allowsHitTesting(false)
    }

    private func startShimmer() {
        shimmerOffset = -BannerLayout.pillWidth * 0.3
        withAnimation(
            .linear(duration: 2.4).repeatForever(autoreverses: false)
        ) {
            shimmerOffset = BannerLayout.pillWidth * 1.2
        }
    }

    private var pillGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(red: 0.16, green: 0.04, blue: 0.38), location: 0.00),
                .init(color: Color(red: 0.47, green: 0.18, blue: 0.74), location: 0.40),
                .init(color: Color(red: 0.91, green: 0.11, blue: 0.56), location: 1.00),
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    private var pillText: some View {
        HStack(spacing: 0) {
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
            // Keep text clear of mascot
            Spacer().frame(width: BannerLayout.mascotWidth * 0.6)
        }
    }

    // MARK: - Mascot
    // Sits at the trailing edge of the window, full height.
    // mascotRightPad keeps it from being clipped at the window edge.
    private var mascotLayer: some View {
        Image("Mascot")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(height: BannerLayout.totalHeight)
            .padding(.trailing, BannerLayout.mascotRightPad)
            .frame(maxWidth: BannerLayout.totalWidth, alignment: .trailing)
    }
}
