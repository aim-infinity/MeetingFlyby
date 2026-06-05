import SwiftUI
import AppKit

@main
struct MeetingFlybyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // No main window — pure menu bar app
        Settings { EmptyView() }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var bannerController: BannerWindowController?
    var calendarManager: CalendarManager?

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
        bannerController = BannerWindowController()
        calendarManager = CalendarManager { [weak self] event in
            self?.bannerController?.show(for: event)
        }
        calendarManager?.requestAccessAndStart()
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "calendar.badge.clock", accessibilityDescription: "MeetingFlyby")
            button.action = #selector(statusBarButtonClicked)
            button.target = self
        }
    }

    @objc private func statusBarButtonClicked() {
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Test Banner", action: #selector(testBanner), keyEquivalent: "t"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit MeetingFlyby", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem?.menu = menu
        statusItem?.button?.performClick(nil)
        statusItem?.menu = nil
    }

    @objc private func testBanner() {
        let testEvent = MeetingEvent(
            title: "Design Sync",
            startDate: Date().addingTimeInterval(8 * 60),
            meetingURL: nil
        )
        bannerController?.show(for: testEvent)
    }
}
