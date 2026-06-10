import AppKit
import SwiftUI
import AVFoundation

class BannerWindowController {
    private var window: NSPanel?
    private var isAnimating = false
    private var audioPlayer: AVAudioPlayer?
    private var flyCount = 0
    private let maxFlies = 3

    private var windowWidth:  CGFloat { currentTheme.totalWidth }
    private var windowHeight: CGFloat { currentTheme.totalHeight }
    private let topMargin:    CGFloat = 8

    private let entryDuration:  TimeInterval = 0.45
    private let cruiseDuration: TimeInterval = 6.0
    private let pauseBetween:   TimeInterval = 0.15  // brief breath between passes (panel stays off-screen)

    // MARK: - Public

    private var currentTheme: BannerTheme = .mojoJo

    func show(for event: MeetingEvent, theme: BannerTheme = .mojoJo) {
        guard !isAnimating else { return }
        isAnimating = true
        flyCount = 0
        currentTheme = theme

        // Rebuild window if theme changed (different size)
        if window == nil {
            buildWindow(for: event, theme: theme)
        } else {
            replaceContent(event: event, theme: theme)
        }

        playTheme()
        doFly()
    }

    // MARK: - Audio

    private func playTheme() {
        guard let resource = currentTheme.musicResource,
              let url = Bundle.main.url(forResource: resource, withExtension: "mp3") else { return }
        audioPlayer = try? AVAudioPlayer(contentsOf: url)
        audioPlayer?.numberOfLoops = 0
        audioPlayer?.volume = 0.8
        audioPlayer?.play()
    }

    private func stopTheme() {
        audioPlayer?.stop()
        audioPlayer = nil
    }

    // MARK: - Flyby loop

    /// Kick off one fly pass. The panel is NEVER hidden between passes —
    /// position resets happen while the panel is off-screen, so the
    /// instantaneous jump is invisible and there is no OS window animation.
    private func doFly() {
        guard let screen = NSScreen.main, let panel = window else {
            finish(); return
        }

        // Silently snap to off-screen left (no animation, panel already off-screen or hidden)
        panel.setFrame(offScreenLeft(screen: screen), display: false)
        panel.ignoresMouseEvents = false   // accept clicks while banner is on screen
        if !panel.isVisible { panel.orderFrontRegardless() }

        let entryTarget = NSRect(
            x: screen.frame.minX,
            y: windowOriginY(screen: screen),
            width: windowWidth,
            height: windowHeight
        )

        // Phase 1 — fast burst in
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration       = entryDuration
            ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
            panel.animator().setFrame(entryTarget, display: true)
        } completionHandler: { [weak self] in
            guard let self else { return }

            // Phase 2 — slow cruise off to the right
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration       = self.cruiseDuration
                ctx.timingFunction = CAMediaTimingFunction(name: .linear)
                panel.animator().setFrame(self.offScreenRight(screen: screen), display: true)
            } completionHandler: { [weak self] in
                guard let self else { return }
                self.flyCount += 1

                if self.flyCount < self.maxFlies {
                    // Panel is now off-screen right. A tiny pause, then snap to
                    // off-screen left and fly again — no orderOut, no macOS window animation.
                    DispatchQueue.main.asyncAfter(deadline: .now() + self.pauseBetween) {
                        self.doFly()
                    }
                } else {
                    self.finish()
                }
            }
        }
    }

    private func finish() {
        stopTheme()
        isAnimating = false
        window?.ignoresMouseEvents = true  // go inert so it never blocks menu bar clicks
        window?.orderOut(nil)
    }

    /// Called when the user changes theme mid-flight — snap off screen immediately.
    func stopIfAnimating() {
        guard isAnimating else { return }
        flyCount = maxFlies          // prevent doFly() completion handlers starting new passes
        stopTheme()
        if let panel = window, let screen = NSScreen.main {
            // Duration 0 — snaps the window off screen in the current animation context
            NSAnimationContext.beginGrouping()
            NSAnimationContext.current.duration = 0
            panel.animator().setFrame(offScreenRight(screen: screen), display: false)
            NSAnimationContext.endGrouping()
            panel.ignoresMouseEvents = true
        panel.orderOut(nil)
        }
        isAnimating = false
    }

    // MARK: - Tap handler

    private func handleTap(event: MeetingEvent) {
        if let url = event.meetingURL {
            NSWorkspace.shared.open(url)
        }
        // Cancel remaining flybys, exit immediately
        flyCount = maxFlies
        guard let panel = window, let screen = NSScreen.main else { return }
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration       = 0.35
            ctx.timingFunction = CAMediaTimingFunction(name: .easeIn)
            panel.animator().setFrame(offScreenRight(screen: screen), display: true)
        } completionHandler: { [weak self] in
            self?.finish()
        }
    }

    // MARK: - Window builders

    private func buildWindow(for event: MeetingEvent, theme: BannerTheme = .mojoJo) {
        window = nil  // destroy old window if theme/size changed
        guard let screen = NSScreen.main else { return }
        let panel = NSPanel(
            contentRect: offScreenLeft(screen: screen),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        // .floating (3) sits above normal windows but below the menu bar (level 24).
        // .statusBar (25) is ABOVE the menu bar and was intercepting status-item clicks.
        panel.level              = .floating
        panel.isOpaque           = false
        panel.backgroundColor    = .clear
        panel.hasShadow          = false
        panel.ignoresMouseEvents = true    // start inert; enabled only during active flyby
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.animationBehavior  = .none
        panel.contentView = makeHostingView(event: event)
        self.window = panel
    }

    private func replaceContent(event: MeetingEvent, theme: BannerTheme) {
        // Rebuild if window size changed between themes
        if window?.frame.width != CGFloat(theme.totalWidth) ||
           window?.frame.height != CGFloat(theme.totalHeight) {
            window?.close()
            window = nil
            buildWindow(for: event, theme: theme)
            return
        }
        window?.contentView = makeHostingView(event: event)
    }

    private func makeHostingView(event: MeetingEvent) -> NSView {
        let view = NSHostingView(
            rootView: BannerView(event: event, theme: currentTheme) { [weak self] in
                self?.handleTap(event: event)
            }
        )
        view.frame = NSRect(origin: .zero,
                            size: CGSize(width: windowWidth, height: windowHeight))
        view.autoresizingMask = [.width, .height]
        return view
    }

    // MARK: - Frame helpers

    private func windowOriginY(screen: NSScreen) -> CGFloat {
        screen.visibleFrame.maxY - topMargin - windowHeight
    }

    private func offScreenLeft(screen: NSScreen) -> NSRect {
        NSRect(x: screen.frame.minX - windowWidth - 40,
               y: windowOriginY(screen: screen),
               width: windowWidth, height: windowHeight)
    }

    private func offScreenRight(screen: NSScreen) -> NSRect {
        NSRect(x: screen.frame.maxX + 40,
               y: windowOriginY(screen: screen),
               width: windowWidth, height: windowHeight)
    }
}
