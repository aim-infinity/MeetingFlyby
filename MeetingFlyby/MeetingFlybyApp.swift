import SwiftUI
import AppKit

@main
struct MeetingFlybyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings { EmptyView() }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    var statusItem: NSStatusItem?
    var bannerController: BannerWindowController?
    var calendarManager: CalendarManager?

    // The menu lives permanently on the status item.
    // NSMenuDelegate.menuWillOpen rebuilds it fresh before every open.
    private var statusMenu = NSMenu()

    // Persisted notify-ahead setting (minutes before meeting)
    static let notifyOptions: [Int] = [2, 5, 10, 15, 20, 30]

    var notifyMinutesBefore: Int {
        get {
            let v = UserDefaults.standard.integer(forKey: "notifyMinutesBefore")
            return v > 0 ? v : 10
        }
        set { UserDefaults.standard.set(newValue, forKey: "notifyMinutesBefore") }
    }

    var selectedTheme: BannerTheme {
        get {
            let raw = UserDefaults.standard.string(forKey: "selectedTheme") ?? BannerTheme.mojoJo.rawValue
            return BannerTheme(rawValue: raw) ?? .mojoJo
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: "selectedTheme")
            updateStatusBarIcon()
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
        bannerController = BannerWindowController()
        calendarManager = CalendarManager(notifyMinutesBefore: notifyMinutesBefore) { [weak self] event in
            guard let self else { return }
            self.bannerController?.show(for: event, theme: self.selectedTheme)
        }
        calendarManager?.requestAccessAndStart()
    }

    // MARK: - Menu bar setup

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        updateStatusBarIcon()

        // Attach a persistent menu with self as delegate.
        // menuWillOpen() rebuilds items fresh each time — no button action / performClick needed.
        statusMenu.delegate = self
        statusItem?.menu = statusMenu
    }

    private func updateStatusBarIcon() {
        let symbolName: String
        switch selectedTheme {
        case .mojoJo:       symbolName = "calendar.badge.clock"
        case .superman:     symbolName = "bolt.fill"
        case .breakingNews: symbolName = "antenna.radiowaves.left.and.right"
        }
        statusItem?.button?.image = NSImage(systemSymbolName: symbolName,
                                             accessibilityDescription: "MeetingFlyby")
    }

    // MARK: - NSMenuDelegate

    func menuWillOpen(_ menu: NSMenu) {
        menu.removeAllItems()

        // Actions
        let testItem = NSMenuItem(title: "🚀 Test Banner", action: #selector(testBanner), keyEquivalent: "t")
        testItem.target = self
        menu.addItem(testItem)

        let checkItem = NSMenuItem(title: "🔍 Check Meetings Now", action: #selector(checkNow), keyEquivalent: "r")
        checkItem.target = self
        menu.addItem(checkItem)

        menu.addItem(.separator())

        // Notify timing submenu
        let notifyItem = NSMenuItem(title: "⏰ Notify \(notifyMinutesBefore) mins before",
                                    action: nil, keyEquivalent: "")
        let notifySubmenu = NSMenu()
        for mins in AppDelegate.notifyOptions {
            let item = NSMenuItem(title: "\(mins) minutes before",
                                  action: #selector(selectNotifyTime(_:)),
                                  keyEquivalent: "")
            item.representedObject = mins
            item.state = (mins == notifyMinutesBefore) ? .on : .off
            item.target = self
            notifySubmenu.addItem(item)
        }
        notifyItem.submenu = notifySubmenu
        menu.addItem(notifyItem)

        menu.addItem(.separator())

        // Theme picker
        let themeHeader = NSMenuItem(title: "THEME", action: nil, keyEquivalent: "")
        themeHeader.isEnabled = false
        menu.addItem(themeHeader)

        for theme in BannerTheme.allCases {
            let item = NSMenuItem(title: "  \(theme.rawValue)",
                                  action: #selector(selectTheme(_:)),
                                  keyEquivalent: "")
            item.representedObject = theme.rawValue
            item.state = (theme == selectedTheme) ? .on : .off
            item.target = self
            menu.addItem(item)
        }

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit MeetingFlyby",
                                action: #selector(NSApplication.terminate(_:)),
                                keyEquivalent: "q"))
    }

    // MARK: - Actions

    @objc private func selectTheme(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let theme = BannerTheme(rawValue: raw) else { return }
        bannerController?.stopIfAnimating()
        selectedTheme = theme
    }

    @objc private func selectNotifyTime(_ sender: NSMenuItem) {
        guard let mins = sender.representedObject as? Int else { return }
        notifyMinutesBefore = mins
        calendarManager?.notifyMinutesBefore = mins
    }

    @objc private func checkNow() {
        calendarManager?.checkNow()
    }

    @objc private func testBanner() {
        let testEvent = MeetingEvent(
            title: "Design Sync",
            startDate: Date().addingTimeInterval(8 * 60),
            meetingURL: nil
        )
        bannerController?.show(for: testEvent, theme: selectedTheme)
    }
}
