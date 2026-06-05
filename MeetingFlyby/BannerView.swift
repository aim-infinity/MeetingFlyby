import SwiftUI

struct MeetingEvent {
    let title: String
    let startDate: Date
    let meetingURL: URL?

    var minutesUntilStart: Int {
        max(0, Int(startDate.timeIntervalSinceNow / 60))
    }
}

struct BannerView: View {
    let event: MeetingEvent
    let onTap: () -> Void

    private var minutesText: String {
        let mins = event.minutesUntilStart
        return mins == 1 ? "1 min" : "\(mins) mins"
    }

    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Outer glow
                RoundedRectangle(cornerRadius: 50)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.55, green: 0.36, blue: 0.96),
                                Color(red: 0.93, green: 0.29, blue: 0.60),
                                Color(red: 0.98, green: 0.60, blue: 0.20),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .blur(radius: 12)
                    .opacity(0.6)
                    .padding(-8)

                // Main pill
                RoundedRectangle(cornerRadius: 50)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.42, green: 0.20, blue: 0.88),
                                Color(red: 0.72, green: 0.18, blue: 0.58),
                                Color(red: 0.90, green: 0.42, blue: 0.12),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 50)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.9),
                                        .white.opacity(0.3),
                                        .white.opacity(0.6),
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )

                // Content row
                HStack(spacing: 12) {
                    // Calendar icon badge
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: "calendar")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                    }

                    // Text
                    VStack(alignment: .leading, spacing: 1) {
                        Text(event.title)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white.opacity(0.85))
                            .lineLimit(1)

                        Group {
                            Text("Meeting starts in ")
                                .font(.system(size: 15, weight: .regular))
                                .foregroundStyle(.white)
                            +
                            Text(minutesText)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }

                    Spacer()

                    // Mascot / action area
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.12))
                            .frame(width: 52, height: 52)

                        Text("🚀")
                            .font(.system(size: 28))
                    }
                    .padding(.trailing, 4)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
            }
            .frame(width: 560, height: 80)
        }
        .buttonStyle(.plain)
        .cursor(.pointingHand)
    }
}

private extension View {
    func cursor(_ cursor: NSCursor) -> some View {
        self.onHover { inside in
            if inside { cursor.push() } else { NSCursor.pop() }
        }
    }
}

#Preview {
    BannerView(
        event: MeetingEvent(
            title: "Design Sync",
            startDate: Date().addingTimeInterval(8 * 60),
            meetingURL: nil
        ),
        onTap: {}
    )
    .padding(20)
    .background(Color.gray.opacity(0.3))
}
