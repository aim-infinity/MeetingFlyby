# MeetingFlyby

A macOS menu bar app that flies a beautiful animated banner across your screen before a meeting starts — so you never miss one again.

---

## Download

👉 **[Download the latest release](../../releases/latest)**

Unzip and move `MeetingFlyby.app` to your **Applications** folder.

---

## First Launch (important)

Because this app is not from the Mac App Store, macOS will block it by default. Run this one-time command in Terminal after moving the app to Applications:

```bash
xattr -cr /Applications/MeetingFlyby.app
```

Then double-click to open normally. You won't need to do this again.

> **Why?** Apple requires a $99/year developer certificate to bypass this warning. This is a side project — we skip the fee and ask you to run one command instead.

---

## Setup (3 minutes)

### Step 1 — Sync your calendar to the macOS Calendar app

MeetingFlyby reads from the macOS Calendar app, which can sync with Google, Outlook, or iCloud.

```
Apple menu () → System Settings → Internet Accounts
→ Add Account → Google (or Outlook / Exchange / iCloud)
→ Sign in → make sure "Calendars" is toggled ON ✓
```

Open the **Calendar** app to confirm your meetings appear there.

### Step 2 — Allow Calendar access

On first launch, macOS will ask:
> *"MeetingFlyby would like to access your Calendars"*

Click **Allow**. If you missed it:
```
System Settings → Privacy & Security → Calendars → MeetingFlyby ✓
```

### Step 3 — Done

MeetingFlyby runs silently in the menu bar. It checks your calendar every 60 seconds and fires the banner when a meeting is coming up.

---

## Themes

Pick your vibe from the menu bar icon. Each theme has its own music and visual style.

| Theme | Style | Music |
|---|---|---|
| **Mojo-Jo** | Pink → Magenta → Orange gradient, character floats above | Mojo-Jo theme |
| **Superman** | Red → Crimson gradient, Superman at the right edge | Superman theme |
| **Breaking News** | Aaj Tak-style full-image banner with animated ticker | Aaj Tak theme |

Switching themes mid-flyby instantly stops the current banner.

---

## Menu bar

Click the icon in your menu bar (top-right of screen):

| Option | What it does |
|---|---|
| 🚀 Test Banner | Preview the banner immediately |
| 🔍 Check Meetings Now | Scan calendar right now |
| ⏰ Notify X mins before | Set alert timing: 2 / 5 / 10 / 15 / 20 / 30 mins |
| Theme | Switch between Mojo-Jo, Superman, Breaking News |
| Quit | Exit the app |

---

## How it works

```
Google Calendar / Outlook / iCloud
        ↓  syncs automatically
  macOS Calendar app
        ↓  EventKit API
  MeetingFlyby scans every 60 seconds
        ↓  meeting found within X mins
  Animated banner flies across screen 🚀
        ↓  tap the banner
  Meeting link opens in browser
```

Supported meeting link types: Google Meet, Zoom, Microsoft Teams, Webex.

---

## Troubleshooting

**"MeetingFlyby can't be opened because Apple cannot check it for malicious software"**
Run in Terminal:
```bash
xattr -cr /Applications/MeetingFlyby.app
```

**Banner not showing automatically?**
- Open Calendar app — do your meetings appear there? If not, re-check Step 1.
- Check: System Settings → Privacy & Security → Calendars → MeetingFlyby ✓
- Use **🔍 Check Meetings Now** to trigger an immediate scan.
- Make sure the meeting falls within your notify window (default: 10 mins).

**No sound?**
Check Mac volume and System Settings → Sound → MeetingFlyby is not muted.

---

## Requirements

- macOS 13 Ventura or later
- Any calendar synced to the macOS Calendar app (Google, Outlook, iCloud, Exchange)
