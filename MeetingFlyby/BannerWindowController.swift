import AppKit
import SwiftUI

class BannerWindowController {
    private var window: NSPanel?
    private var hideTimer: Timer?
    private var isAnimating = false

    // From BannerLayout — total window is pill + mascot extension above + right pad
    private let windowWidth:  CGFloat = BannerLayout.totalWidth
    private let windowHeight: CGFloat = BannerLayout.totalHeight

    private let topMargin:         CGFloat      = 8    // pts below menu bar bottom
    private let animationDuration: TimeInterval = 0.52
    private let displayDuration:   TimeInterval = 5.5

    // MARK: - Public

    func show(for event: MeetingEvent) {
        guard !isAnimating else { return }
        hideTimer?.invalidate()

        if window == nil {
            buildWindow(for: event)
        } else {
            replaceContent(event: event)
        }

        flyIn()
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
        let hosting = NSHostingView(
            rootView: BannerView(event: event) { [weak self] in
                self?.handleTap(event: event)
            }
        )
        hosting.frame = NSRect(origin: .zero, size: CGSize(width: windowWidth, height: windowHeight))
        hosting.autoresizingMask = [.width, .height]
        return hosting
    }

    // MARK: - Animation

    private func flyIn() {
        guard let panel = window, let screen = NSScreen.main else { return }
        isAnimating = true

        panel.setFrame(offScreenLeft(screen: screen), display: false)
        panel.orderFrontRegardless()

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration       = animationDuration
            ctx.timingFunction = CAMediaTimingFunction(controlPoints: 0.22, 1.0, 0.36, 1.0) // spring-like
            panel.animator().setFrame(centeredFrame(screen: screen), display: true)
        } completionHandler: { [weak self] in
            self?.isAnimating = false
            self?.scheduleHide()
        }
    }

    private func flyOut() {
        guard let panel = window, let screen = NSScreen.main else { return }
        isAnimating = true

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration       = animationDuration
            ctx.timingFunction = CAMediaTimingFunction(name: .easeIn)
            panel.animator().setFrame(offScreenRight(screen: screen), display: true)
        } completionHandler: { [weak self] in
            self?.isAnimating = false
            self?.window?.orderOut(nil)
        }
    }

    private func scheduleHide() {
        hideTimer = Timer.scheduledTimer(withTimeInterval: displayDuration, repeats: false) { [weak self] _ in
            self?.flyOut()
        }
    }

    private func handleTap(event: MeetingEvent) {
        hideTimer?.invalidate()
        if let url = event.meetingURL {
            NSWorkspace.shared.open(url)
        }
        flyOut()
    }

    // MARK: - Frame helpers
    //
    // macOS y-axis: 0 = bottom of screen, increases upward.
    //
    // We want the pill (bottom 68pt of the window) to sit just below the menu bar.
    // So the window origin.y (bottom of window) = visibleFrame.maxY - topMargin - windowHeight
    //   → window top = visibleFrame.maxY - topMargin - windowHeight + windowHeight
    //               = visibleFrame.maxY - topMargin
    //   → pill top (bottom 68pt) starts at window.top - mascotAbove
    //               = visibleFrame.maxY - topMargin - mascotAbove ✓

    private func windowOriginY(screen: NSScreen) -> CGFloat {
        screen.visibleFrame.maxY - CGFloat(topMargin) - windowHeight
    }

    private func centeredFrame(screen: NSScreen) -> NSRect {
        NSRect(
            x: screen.frame.midX - windowWidth / 2,
            y: windowOriginY(screen: screen),
            width: windowWidth,
            height: windowHeight
        )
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
