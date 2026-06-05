import EventKit
import Foundation

class CalendarManager {
    private let store = EKEventStore()
    private var timer: Timer?
    private let onUpcomingMeeting: (MeetingEvent) -> Void
    private var shownEventIDs: Set<String> = []

    init(onUpcomingMeeting: @escaping (MeetingEvent) -> Void) {
        self.onUpcomingMeeting = onUpcomingMeeting
    }

    func requestAccessAndStart() {
        if #available(macOS 14.0, *) {
            store.requestFullAccessToEvents { [weak self] granted, _ in
                if granted { self?.startPolling() }
            }
        } else {
            store.requestAccess(to: .event) { [weak self] granted, _ in
                if granted { self?.startPolling() }
            }
        }
    }

    private func startPolling() {
        checkForUpcomingMeetings()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.checkForUpcomingMeetings()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    private func checkForUpcomingMeetings() {
        let now = Date()
        let windowEnd = now.addingTimeInterval(10 * 60 + 30) // 10.5 min window

        let predicate = store.predicateForEvents(withStart: now, end: windowEnd, calendars: nil)
        let events = store.events(matching: predicate)

        for ekEvent in events {
            guard !shownEventIDs.contains(ekEvent.eventIdentifier) else { continue }
            guard let startDate = ekEvent.startDate else { continue }

            let minutesAway = startDate.timeIntervalSinceNow / 60
            guard minutesAway >= 0 && minutesAway <= 10.5 else { continue }

            shownEventIDs.insert(ekEvent.eventIdentifier)

            let meetingURL = extractMeetingURL(from: ekEvent)
            let event = MeetingEvent(
                title: ekEvent.title ?? "Upcoming Meeting",
                startDate: startDate,
                meetingURL: meetingURL
            )

            DispatchQueue.main.async { [weak self] in
                self?.onUpcomingMeeting(event)
            }
        }

        // Clear old IDs for events that have passed
        shownEventIDs = shownEventIDs.filter { id in
            let pred = store.predicateForEvents(withStart: now.addingTimeInterval(-3600), end: now, calendars: nil)
            return !store.events(matching: pred).map(\.eventIdentifier).contains(id)
        }
    }

    private func extractMeetingURL(from event: EKEvent) -> URL? {
        let searchTargets = [event.url?.absoluteString, event.notes, event.location]
            .compactMap { $0 }
            .joined(separator: " ")

        let patterns = [
            "https://[^\\s]+\\.zoom\\.us/[^\\s]+",
            "https://meet\\.google\\.com/[^\\s]+",
            "https://teams\\.microsoft\\.com/[^\\s]+",
            "https://[^\\s]+\\.webex\\.com/[^\\s]+",
        ]

        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern),
               let match = regex.firstMatch(in: searchTargets, range: NSRange(searchTargets.startIndex..., in: searchTargets)),
               let range = Range(match.range, in: searchTargets) {
                return URL(string: String(searchTargets[range]))
            }
        }

        return event.url
    }
}
