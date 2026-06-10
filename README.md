# MeetingFlyby

A macOS menu bar app that flies a beautiful animated banner across your screen before a meeting starts.

---

## Install

1. Unzip `MeetingFlyby.zip`
2. Move `MeetingFlyby.app` to your **Applications** folder
3. Right-click → **Open** → click **Open** in the dialog  
   *(one-time step — macOS flags apps not from the App Store)*

---

## Setup (takes 3 minutes)

### Step 1 — Sync Google Calendar to Mac

MeetingFlyby reads from the macOS Calendar app, which syncs with Google Calendar.

```
Apple menu () → System Settings → Internet Accounts
→ Add Account → Google
→ Sign in with your Google account
→ Make sure "Calendars" is toggled ON ✓
→ Click Done
```

Open the **Calendar** app to confirm your Google meetings appear there.

> **Using Outlook / Exchange / iCloud?**  
> Same process — just add that account instead. Any calendar that syncs to the macOS Calendar app works automatically.

---

### Step 2 — Allow Calendar Access

The first time you launch MeetingFlyby, macOS will ask:

> *"MeetingFlyby would like to access your Calendars"*

Click **Allow**.

If you accidentally clicked Deny:
```
System Settings → Privacy & Security → Calendars
→ Toggle MeetingFlyby ON ✓
```

---

### Step 3 — That's it

MeetingFlyby runs silently in your menu bar (look for the calendar icon in the top-right of your screen). It checks your calendar every 60 seconds automatically.

---

## How it works

```
Google Calendar / Outlook / iCloud
        ↓  syncs automatically
  macOS Calendar app
        ↓  EventKit
  MeetingFlyby scans every 60 seconds
        ↓  meeting found within X mins
  Banner flies across your screen 🚀
        ↓  click the banner
  Google Meet / Zoom / Teams opens
```

---

## Google Meet link detection

MeetingFlyby automatically finds meeting links from the event description, location, or URL. Supported:

| Service | Detected automatically |
|---|---|
| Google Meet | `meet.google.com/...` |
| Zoom | `*.zoom.us/...` |
| Microsoft Teams | `teams.microsoft.com/...` |
| Webex | `*.webex.com/...` |

Google Calendar adds the Meet link to the event description automatically when you click **"Add Google Meet video conferencing"** while creating an event.

> **Click the flying banner** to open the meeting link directly in your browser.

---

## Menu bar options

Click the calendar icon in your menu bar:

| Option | What it does |
|---|---|
| 🚀 Test Banner | Triggers the banner immediately to preview it |
| 🔍 Check Meetings Now | Scans your calendar right now (don't wait 60 secs) |
| ⏰ Notify X mins before | Choose when to get alerted: 2 / 5 / 10 / 15 / 20 / 30 mins |
| Theme → Mojo-Jo | Pink/orange gradient with the Mojo-Jo character |
| Theme → Superman | Red/crimson gradient with Superman |

---

## Themes

| Mojo-Jo | Superman |
|---|---|
| Pink → Magenta → Orange | Red → Crimson |
| Character floats above the banner | Character sits flat at the right edge |
| Plays Mojo-Jo theme music | Plays Superman theme music |

---

## Troubleshooting

**Banner not showing automatically?**
- Open Calendar app — does your Google meeting appear there?  
  If not, re-check Step 1 (Internet Accounts → Google → Calendars ON)
- Check Calendar access: System Settings → Privacy & Security → Calendars → MeetingFlyby ✓
- Click **🔍 Check Meetings Now** to trigger an immediate scan
- Make sure the meeting is within your notify window (default: 10 mins)

**"MeetingFlyby can't be opened" on first launch?**  
Right-click the app → **Open** → **Open**. Only needed once.

**No sound?**  
Check your Mac volume and that MeetingFlyby is not muted in System Settings → Sound.

**I changed the notify time but the banner already fired for this meeting.**  
Changing the notify time resets the cache — click **🔍 Check Meetings Now** to re-scan.

---

## Requirements

- macOS 13 (Ventura) or later
- Google Calendar, Outlook, iCloud, or any calendar synced to the macOS Calendar app
- Calendar access permission (prompted on first launch)
