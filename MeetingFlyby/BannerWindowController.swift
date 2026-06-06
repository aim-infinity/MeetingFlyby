import AppKit
import SwiftUI

class BannerWindowController {
    private var window: NSPanel?
    private var isAnimating = false

    private let windowWidth:  CGFloat    = BannerLayout.totalWidth   // 623
    private let windowHeight: CGFloat    = BannerLayout.totalHeight  // 173
    private let topMargin:    CGFloat    = 8     // pts below menu bar

    // Flyby timing
    // Phase 1 — fast entry: banner rockets in from the left until half-on-screen
    private let entryDuration: TimeInterval = 0.45
    // Phase 2 — slow cruise: banner glides across the full screen and exits right
    private let cruiseDuration: TimeInterval = 6.0

    // MARK: - Public

    func show(for event: MeetingEvent) {
        guard !isAnimating else { return }
        isAnimating = true

        if window == nil {
            buildWindow(for: event)
        } else {
            replaceContent(event: event)
        }

        flyAcross()
    }

    // MARK: - Window

    private func buildWindow(for event: MeetingEvent) {
        guard let screen = NSScreen.main else { return }
        let panel = NSPanel(
            contentRect: offScreenLeft(screen: screen),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level             = .statusBar
        panel.isOpaque          = false
        panel.backgroundColor   = .clear
        panel.hasShadow         = false
        panel.ignoresMouseEvents = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.contentView = makeHostingView(event: event)
        self.window = panel
    }

    private func replaceContent(event: MeetingEvent) {
        window?.contentView = makeHostingView(event: event)
    }

    private func makeHostingView(event: MeetingEvent) -> NSView {
        let view = NSHostingView(
            rootView: BannerView(event: event) { [weak self] in
                self?.handleTap(event: event)
            }
        )
        view.frame = NSRect(origin: .zero, size: CGSize(width: windowWidth, height: windowHeight))
        view.autoresizingMask = [.width, .height]
        return view
    }

    // MARK: - Animation
    //
    // Two-phase flyby:
    //   Phase 1 (fast, 0.45s): Rockets in from off-left until the leading
    //           edge of the window just crosses the screen's left boundary.
    //           This gives the impression of the mascot bursting in.
    //
    //   Phase 2 (slow, 6.0s): Linear cruise from screen-left all the way
    //           off-screen-right. No pause — just a clean flyby.

    private func flyAcross() {
        guard let panel = window, let screen = NSScreen.main else {
            isAnimating = false
            return
        }

        // Start fully off-screen left
        panel.setFrame(offScreenLeft(screen: screen), display: false)
        panel.orderFrontRegardless()

        // Phase 1 — entry burst
        let entryFrame = NSRect(
            x: screen.frame.minX,          // window left edge = screen left edge
            y: windowOriginY(screen: screen),
            width: windowWidth,
            height: windowHeight
        )

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration       = entryDuration
            ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
            panel.animator().setFrame(entryFrame, display: true)
        } completionHandler: { [weak self] in
            guard let self = self else { return }

            // Phase 2 — slow cruise off to the right
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration       = self.cruiseDuration
                ctx.timingFunction = CAMediaTimingFunction(name: .linear)
                panel.animator().setFrame(self.offScreenRight(screen: screen), display: true)
            } completionHandler: { [weak self] in
                self?.isAnimating = false
                panel.orderOut(nil)
            }
        }
    }

    private func handleTap(event: MeetingEvent) {
        if let url = event.meetingURL {
            NSWorkspace.shared.open(url)
        }
        // Dismiss immediately on tap with a quick exit
        guard let panel = window, let screen = NSScreen.main else { return }
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration       = 0.35
            ctx.timingFunction = CAMediaTimingFunction(name: .easeIn)
            panel.animator().setFrame(offScreenRight(screen: screen), display: true)
        } completionHandler: { [weak self] in
            self?.isAnimating = false
            panel.orderOut(nil)
        }
    }

    // MARK: - Frame helpers
    //
    // macOS: y=0 at screen bottom, increases upward.
    // We want the pill (bottom 68pt of window) just below the menu bar.
    //   window.maxY = visibleFrame.maxY − topMargin
    //   window.minY = window.maxY − windowHeight

    private func windowOriginY(screen: NSScreen) -> CGFloat {
        screen.visibleFrame.maxY - topMargin - windowHeight
    }

    private func offScreenLeft(screen: NSScreen) -> NSRect {
        NSRect(
            x: screen.frame.minX - windowWidth - 40,
            y: windowOriginY(screen: screen),
            width: windowWidth,
            height: windowHeight
        )
    }

    private func offScreenRight(screen: NSScreen) -> NSRect {
        NSRect(
            x: screen.frame.maxX + 40,
            y: windowOriginY(screen: screen),
            width: windowWidth,
            height: windowHeight
        )
    }
}
