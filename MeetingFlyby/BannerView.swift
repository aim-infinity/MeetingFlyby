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

// MARK: - Shared pill layout constants (Figma 1204:5334 / 1210:5405)
//
// Both themes share the same pill structure:
//   Pill (Frame 10):  w=467, h=69
//   Frame 8 (clip):  x=79, w=380
//   Top pills (F4):  y=8.5, h=14, widths=[64,48,102,53,30,86,86], gap=6
//   Mid pills (F3):  x=37, y=30.5, h=8, widths=[48,19,127,48,21,68,26], gap=6
//   Bot pills (F5):  y=47, h=14 (same widths as top)
//   Text:            x=106 (79+27), y=25

private let topWidths: [CGFloat] = [64, 48, 102, 53, 30, 86, 86]
private let midWidths: [CGFloat] = [48, 19, 127, 48, 21, 68, 26]
private let pillGap:   CGFloat   = 6

private func stripWidth(_ w: [CGFloat]) -> CGFloat {
    w.reduce(0, +) + CGFloat(w.count) * pillGap
}

// MARK: - Banner View

struct BannerView: View {
    let event: MeetingEvent
    let theme: BannerTheme
    let onTap: () -> Void

    @State private var topOffset: CGFloat = -511
    @State private var midOffset: CGFloat = -399
    @State private var botOffset: CGFloat = -511

    var body: some View {
        Button(action: onTap) {
            Group {
                if theme == .breakingNews {
                    breakingNewsLayer
                } else {
                    ZStack(alignment: theme.mascotAbove > 0 ? .bottomLeading : .topLeading) {
                        pillLayer
                        mascotLayer
                    }
                }
            }
            .frame(width: theme.totalWidth, height: theme.totalHeight)
        }
        .buttonStyle(.plain)
        .onHover { inside in
            if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
        }
        .onAppear { startAnimations() }
    }

    // MARK: - Breaking News (single image background + dynamic text)

    private var breakingNewsLayer: some View {
        ZStack(alignment: .topLeading) {
            Image("BreakingNewsBanner")
                .resizable()
                .frame(width: theme.totalWidth, height: BannerTheme.pillHeight)

            // Animated ticker pills — drawn on top of the static baked-in ones.
            // Clipped to the pill area (x=0..467) so they don't overlap the badge.
            ZStack(alignment: .topLeading) {
                tickerRow(widths: topWidths, offset: topOffset, height: 14,
                          clipW: BannerTheme.pillWidth, opacity: 0.32)
                    .offset(x: 0, y: 8.5)

                tickerRow(widths: midWidths, offset: midOffset, height: 8,
                          clipW: 393, opacity: 0.22)
                    .offset(x: 37, y: 30.5)

                tickerRow(widths: topWidths, offset: botOffset, height: 14,
                          clipW: BannerTheme.pillWidth, opacity: 0.26)
                    .offset(x: 0, y: 47)
            }
            .frame(width: BannerTheme.pillWidth, height: BannerTheme.pillHeight,
                   alignment: .topLeading)
            .clipped()

            // Dynamic text — overlays the baked "7 mins" text in the image perfectly
            (
                Text("Meeting is going to start in next ")
                    .font(.system(size: 14, weight: .regular))
                +
                Text("\(event.minutesUntilStart) mins")
                    .font(.system(size: 14, weight: .bold))
            )
            .foregroundColor(.white)
            .lineLimit(1)
            .frame(width: 294, height: 19, alignment: .leading)
            .offset(x: 106, y: 25)
        }
        .frame(width: theme.totalWidth, height: BannerTheme.pillHeight)
        .mask(
            // Apply left-edge transparency to the ENTIRE composition (image + pills + text)
            LinearGradient(
                stops: [
                    .init(color: .clear,               location: 0.00),
                    .init(color: .clear,               location: 0.04),
                    .init(color: .black.opacity(0.45), location: 0.07),
                    .init(color: .black,               location: 0.11),
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }

    // MARK: - Pill

    private var pillLayer: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 10)
                .fill(theme.gradient)

            // Ambient glow — offset downward so it never bleeds above the pill
            RoundedRectangle(cornerRadius: 10)
                .fill(theme.gradient)
                .blur(radius: 14)
                .opacity(0.45)
                .offset(y: 20)
                .clipped()

            contentLayer
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .frame(width: BannerTheme.pillWidth, height: BannerTheme.pillHeight)
        // Left-edge mask: 5% clear notch, opaque by 12% — text at 22.7% is fully visible
        .mask(
            LinearGradient(
                stops: [
                    .init(color: .clear,               location: 0.00),
                    .init(color: .clear,               location: 0.05),
                    .init(color: .black.opacity(0.45), location: 0.08),
                    .init(color: .black,               location: 0.12),
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }

    // MARK: - Content (pill rows + text)

    private var contentLayer: some View {
        ZStack(alignment: .topLeading) {
            // TOP pill row — y=8.5, h=14
            tickerRow(widths: topWidths, offset: topOffset, height: 14,
                      clipW: BannerTheme.pillWidth, opacity: 0.32)
                .offset(x: 0, y: 8.5)

            // TEXT — x=106, y=25 — Figma copy exact
            (
                Text("Meeting is going to start in next ")
                    .font(.system(size: 13, weight: .regular))
                +
                Text("\(event.minutesUntilStart) mins")
                    .font(.system(size: 13, weight: .bold))
            )
            .foregroundColor(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .truncationMode(.tail)
            .frame(width: 280, height: 19, alignment: .leading)  // fits well before badge
            .offset(x: 106, y: 25)

            // MID pill row — x=37, y=30.5, h=8
            tickerRow(widths: midWidths, offset: midOffset, height: 8,
                      clipW: 393, opacity: 0.22)
                .offset(x: 37, y: 30.5)

            // BOTTOM pill row — y=47, h=14
            tickerRow(widths: topWidths, offset: botOffset, height: 14,
                      clipW: BannerTheme.pillWidth, opacity: 0.26)
                .offset(x: 0, y: 47)
        }
        .frame(width: BannerTheme.pillWidth, height: BannerTheme.pillHeight,
               alignment: .topLeading)
    }

    // MARK: - Ticker row

    private func tickerRow(widths: [CGFloat], offset: CGFloat,
                           height: CGFloat, clipW: CGFloat, opacity: Double) -> some View {
        let doubled = widths + widths
        return HStack(spacing: pillGap) {
            ForEach(doubled.indices, id: \.self) { i in
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(Color.white.opacity(opacity))
                    .frame(width: doubled[i], height: height)
            }
        }
        .fixedSize()
        .offset(x: offset)
        .frame(width: clipW, height: height, alignment: .leading)
        .clipped()
    }

    private func startAnimations() {
        withAnimation(.linear(duration: 1.8).repeatForever(autoreverses: false)) {
            topOffset = 0
        }
        withAnimation(.linear(duration: 2.2).repeatForever(autoreverses: false)) {
            midOffset = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                self.botOffset = 0
            }
        }
    }

    // MARK: - Mascot

    @ViewBuilder
    private var mascotLayer: some View {
        switch theme {
        case .mojoJo:
            // Floats above + to the right of the pill
            Image(theme.mascotImageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: theme.totalHeight)
                .frame(maxWidth: theme.totalWidth, alignment: .trailing)
                .offset(y: 30)

        case .superman:
            // Flat — x=357 in 612pt frame, w=255, h=69 (Figma 1210:5432)
            Image(theme.mascotImageName)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 255, height: BannerTheme.pillHeight)
                .frame(maxWidth: theme.totalWidth, alignment: .trailing)

        case .breakingNews:
            // Use HStack so SwiftUI does the math explicitly:
            //   flexible Spacer | badge (~170pt) | 25pt right margin = 612pt total
            //   badge left edge lands at ≈415pt, overlapping the pill (467pt wide)
            HStack(spacing: 0) {
                Spacer()
                Image(theme.mascotImageName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: BannerTheme.pillHeight)
                Spacer().frame(width: 25)
            }
        }
    }
}
