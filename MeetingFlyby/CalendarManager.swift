import EventKit
import Foundation

class CalendarManager {
    private let store = EKEventStore()
    private var timer: Timer?
    private let onUpcomingMeeting: (MeetingEvent) -> Void
    private var shownEventIDs: Set<String> = []

    /// How many minutes before a meeting to trigger the banner
    var notifyMinutesBefore: Int {
        didSet { shownEventIDs.removeAll() }  // reset so events can re-fire at new timing
    }

    init(notifyMinutesBefore: Int = 10, onUpcomingMeeting: @escaping (MeetingEvent) -> Void) {
        self.notifyMinutesBefore = notifyMinutesBefore
        self.onUpcomingMeeting = onUpcomingMeeting
    }

    func requestAccessAndStart() {
        // Use async/await to avoid blocking — required on macOS 14+ / Swift 6
        Task {
            await requestAndStart()
        }
    }

    @MainActor
    private func requestAndStart() async {
        do {
            let granted: Bool
            if #available(macOS 14.0, *) {
                granted = try await store.requestFullAccessToEvents()
            } else {
                granted = try await store.requestAccess(to: .event)
            }
            if granted {
                startPolling()
            }
        } catch {
            // Permission denied or not available — silently skip calendar
            print("MeetingFlyby: Calendar access not granted — \(error.localizedDescription)")
        }
    }

    /// Manually trigger an immediate calendar check (called from "Check Now" menu item)
    func checkNow() {
        Task { @MainActor in
            self.checkForUpcomingMeetings()
        }
    }

    @MainActor
    private func startPolling() {
        checkForUpcomingMeetings()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.checkForUpcomingMeetings()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    @MainActor
    private func checkForUpcomingMeetings() {
        let now = Date()
        let window = Double(notifyMinutesBefore) * 60 + 30   // e.g. 10 mins + 30s buffer
        let windowEnd = now.addingTimeInterval(window)

        let predicate = store.predicateForEvents(withStart: now, end: windowEnd, calendars: nil)
        let events = store.events(matching: predicate)

        for ekEvent in events {
            guard !shownEventIDs.contains(ekEvent.eventIdentifier) else { continue }
            guard let startDate = ekEvent.startDate else { continue }

            let minutesAway = startDate.timeIntervalSinceNow / 60
            guard minutesAway >= 0 && minutesAway <= Double(notifyMinutesBefore) + 0.5 else { continue }

            shownEventIDs.insert(ekEvent.eventIdentifier)

            let meetingURL = extractMeetingURL(from: ekEvent)
            let event = MeetingEvent(
                title: ekEvent.title ?? "Upcoming Meeting",
                startDate: startDate,
                meetingURL: meetingURL
            )
            onUpcomingMeeting(event)
        }

        // Prune IDs for events that have already started
        shownEventIDs = shownEventIDs.filter { id in
            let pred = store.predicateForEvents(
                withStart: now.addingTimeInterval(-3600), end: now, calendars: nil)
            return !store.events(matching: pred).map(\.eventIdentifier).contains(id)
        }
    }

    private func extractMeetingURL(from event: EKEvent) -> URL? {
        let searchText = [event.url?.absoluteString, event.notes, event.location]
            .compactMap { $0 }.joined(separator: " ")

        let patterns = [
            "https://[^\\s]+\\.zoom\\.us/[^\\s]+",
            "https://meet\\.google\\.com/[^\\s]+",
            "https://teams\\.microsoft\\.com/[^\\s]+",
            "https://[^\\s]+\\.webex\\.com/[^\\s]+",
        ]

        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern),
               let match = regex.firstMatch(
                   in: searchText, range: NSRange(searchText.startIndex..., in: searchText)),
               let range = Range(match.range, in: searchText) {
                return URL(string: String(searchText[range]))
            }
        }
        return event.url
    }
}
