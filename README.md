# Windows Toast Notification Script

A lightweight PowerShell script that triggers a Windows 10/11 toast notification with a clickable action button. The notification opens a configurable URL when clicked.

Originally built as a punch-in reminder, generalised here for any "click-to-open" notification use case - IT alerts, deadline reminders, internal portal links, training nudges, daily check-ins, etc.

## Features

- Native Windows toast notification (modern Action Center style)
- Custom title, body, action button, and target URL
- Friendly app name shown on the toast (e.g. "General Alert") instead of a long PowerShell COM string
- Reminder sound
- BalloonTip fallback for older Windows builds
- No admin rights required
- No external dependencies - pure PowerShell 5.1+

## Requirements

- Windows 10 or Windows 11
- PowerShell 5.1 or later (ships with Windows by default)

## Quick Start

1. Download `Notify.ps1` to a local folder (e.g. `C:\Projects\`).
2. Open `Notify.ps1` in a text editor and edit the **CONFIGURATION** block at the top:

   ```powershell
   $TargetUrl      = "https://your-url-here.com"
   $StartupDelay   = 0
   $Title          = "Notification"
   $Body           = "This is your reminder. Click below to continue."
   $ButtonText     = "Open"
   $Source         = "Reminder"
   $AppDisplayName = "General Alert"
   $AppId          = "General.Alert.Notifier"
   ```

3. Run the script:

   ```powershell
   powershell.exe -ExecutionPolicy Bypass -File "C:\Projects\Notify.ps1"
   ```

The toast should appear within a second or two. Clicking the toast body or the action button opens the configured URL in the default browser.

## Configuration Reference

| Setting | Purpose |
|---|---|
| `$TargetUrl` | The URL that opens when the notification is clicked |
| `$StartupDelay` | Seconds to wait before showing the toast (`0` = immediate) |
| `$Title` | Headline shown at the top of the toast |
| `$Body` | Main message text |
| `$ButtonText` | Label on the primary action button |
| `$Source` | Attribution line at the bottom of the toast |
| `$AppDisplayName` | Friendly name shown in the toast header and in Windows Settings (e.g. "General Alert") |
| `$AppId` | Internal unique identifier (only change if you want a separate entry in the notifications list) |

## Troubleshooting

### Tip 1: Execution policy blocks the script

If you see:

> *File ...\Notify.ps1 cannot be loaded. The file is not digitally signed.*

Your PowerShell execution policy (likely from a Group Policy at work) is preventing unsigned scripts from running. Three ways around it:

**One-time bypass (recommended):**
```powershell
powershell.exe -ExecutionPolicy Bypass -File "C:\Projects\Notify.ps1"
```

**For the current PowerShell session only:**
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\Notify.ps1
```

**Permanent (per user, no admin needed):**
```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

If you're running the script from a UNC path like `\\server\share\Notify.ps1` and the bypass still fails, copy it locally first:

```powershell
Copy-Item "\\server\share\Notify.ps1" "$env:USERPROFILE\Desktop\Notify.ps1"
powershell.exe -ExecutionPolicy Bypass -File "$env:USERPROFILE\Desktop\Notify.ps1"
```

### Tip 2: Notification title shows a long character string

If your toast appears with a title like `{1AC14E77-02C3-4G1D-B744-2IB1VE5108B7}\WindowsPowerShell\v1.0\powershell.exe` instead of a clean app name, it means PowerShell isn't registered as a proper notification source on your machine.

The script handles this automatically by registering a custom **AppID** under `HKCU:\Software\Classes\AppUserModelId\` on first run. This:

- Writes only to the current user's registry hive — no admin rights required
- Sets the friendly name from `$AppDisplayName` (default: "General Alert")
- Makes the app appear separately in **Settings → System → Notifications**

To change the displayed name later, just edit `$AppDisplayName` and run the script once. The registry entry is overwritten each run.

If you want completely separate entries for different notification types (e.g. one for "IT Alerts" and another for "HR Reminders"), give each script its own unique `$AppId` value.

### Tip 3: Script runs successfully but no toast appears

If you run the script and the console output looks like this:

```
[1] Script started
[2] PowerShell version: 5.1.26100.7462
[3] Windows version: 10.0.26100.0
[4] Running as: yourusername
[6] Attempting to load WinRT toast assemblies...
[7] Toast assemblies loaded OK
[8] XML parsed OK
[9] Toast object created
[10] Notifier created with AppID: ...
[11] Toast Show() called successfully
```

…but you don't see a pop-up on screen, then the script worked perfectly - Windows just suppressed the visual banner. Check in this order:

1. **Press `Win + N`** to open Action Center. If your toast is sitting there, the script is firing correctly and Windows simply didn't pop it on screen.

2. **Do Not Disturb / Focus Assist is on.** Click the date/time in the bottom-right of the screen. Make sure Do Not Disturb (Windows 11) or Focus Assist (Windows 10) is **off**.

3. **Notifications are globally off.** Go to **Settings → System → Notifications** and make sure the top toggle is **On**.

4. **Notification banners are off for this app specifically.** In the same Settings page, scroll to "Notifications from apps and other senders," find your app (e.g. "General Alert"), and confirm that **"Show notification banners"** is checked. If only "Show notifications in notification center" is on, your toast will arrive silently in Action Center without ever popping on screen - this is the most common cause.

5. **Running PowerShell as Administrator.** Elevated PowerShell sessions often can't deliver toasts to the regular user session. Run the script from a non-elevated PowerShell window.

## A Debug Version

If you want step-by-step diagnostics like the output shown in Tip 3 above, use `Notify-Debug.ps1` (included in this repo). It prints each stage with coloured output so you can see exactly where any failure occurs.

```powershell
powershell.exe -ExecutionPolicy Bypass -File "C:\Projects\Notify-Debug.ps1"
```

## How It Works

1. **Registers an AppID** under `HKCU:\Software\Classes\AppUserModelId\` so Windows displays a friendly app name on the toast.
2. **Loads WinRT assemblies** (`Windows.UI.Notifications` and `Windows.Data.Xml.Dom`) — these ship with modern Windows and don't require any installation.
3. **Builds the toast XML** with the configured title, body, attribution, action button, and reminder sound.
4. **Shows the toast** via the registered notifier.
5. **Falls back to a `NotifyIcon` BalloonTip** if WinRT isn't available (old systems or restricted environments).

## License

MIT — use, modify, and share freely.
