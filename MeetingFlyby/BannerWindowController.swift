import AppKit
import SwiftUI

class BannerWindowController {
    private var window: NSPanel?
    private var hideTimer: Timer?
    private var isAnimating = false

    private let bannerWidth: CGFloat = 560
    private let bannerHeight: CGFloat = 80
    private let topMargin: CGFloat = 24  // distance from menu bar
    private let animationDuration: TimeInterval = 0.55
    private let displayDuration: TimeInterval = 5.0

    func show(for event: MeetingEvent) {
        guard !isAnimating else { return }

        hideTimer?.invalidate()

        if window == nil {
            buildWindow(for: event)
        } else {
            // Update content
            updateContent(event: event)
        }

        flyIn()
    }

    private func buildWindow(for event: MeetingEvent) {
        guard let screen = NSScreen.main else { return }

        let panel = NSPanel(
            contentRect: offScreenLeftRect(screen: screen),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let hostingView = NSHostingView(
            rootView: BannerView(event: event) { [weak self] in
                self?.handleTap(event: event)
            }
        )
        hostingView.frame = panel.contentView?.bounds ?? .zero
        hostingView.autoresizingMask = [.width, .height]
        panel.contentView = hostingView

        self.window = panel
    }

    private func updateContent(event: MeetingEvent) {
        guard let panel = window else { return }
        let hostingView = NSHostingView(
            rootView: BannerView(event: event) { [weak self] in
                self?.handleTap(event: event)
            }
        )
        hostingView.frame = panel.contentView?.bounds ?? .zero
        hostingView.autoresizingMask = [.width, .height]
        panel.contentView = hostingView
    }

    private func flyIn() {
        guard let panel = window, let screen = NSScreen.main else { return }
        isAnimating = true

        let offLeft = offScreenLeftRect(screen: screen)
        let center = centeredRect(screen: screen)

        panel.setFrame(offLeft, display: false)
        panel.orderFrontRegardless()

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = animationDuration
            ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
            panel.animator().setFrame(center, display: true)
        } completionHandler: { [weak self] in
            self?.isAnimating = false
            self?.scheduleHide()
        }
    }

    private func flyOut() {
        guard let panel = window, let screen = NSScreen.main else { return }
        isAnimating = true

        let offRight = offScreenRightRect(screen: screen)

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = animationDuration
            ctx.timingFunction = CAMediaTimingFunction(name: .easeIn)
            panel.animator().setFrame(offRight, display: true)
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

    private func offScreenLeftRect(screen: NSScreen) -> NSRect {
        let y = screen.frame.maxY - topMargin - bannerHeight - screen.frame.height + screen.visibleFrame.maxY
        let centeredY = visibleCenteredY(screen: screen)
        return NSRect(
            x: screen.frame.minX - bannerWidth - 20,
            y: centeredY,
            width: bannerWidth,
            height: bannerHeight
        )
    }

    private func offScreenRightRect(screen: NSScreen) -> NSRect {
        return NSRect(
            x: screen.frame.maxX + 20,
            y: visibleCenteredY(screen: screen),
            width: bannerWidth,
            height: bannerHeight
        )
    }

    private func centeredRect(screen: NSScreen) -> NSRect {
        let x = screen.frame.midX - bannerWidth / 2
        return NSRect(x: x, y: visibleCenteredY(screen: screen), width: bannerWidth, height: bannerHeight)
    }

    private func visibleCenteredY(screen: NSScreen) -> CGFloat {
        // Place below the menu bar
        screen.visibleFrame.maxY - topMargin - bannerHeight
    }
}
