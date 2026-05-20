<#
.SYNOPSIS
    Generalised Windows Toast Notification Script

.DESCRIPTION
    - Shows a Windows toast notification with a customisable title, body, and action button
    - Clicking the notification (or its action button) opens the configured URL
    - Registers a friendly AppID under HKCU on first run, so the toast shows
      "General Alert" instead of a long PowerShell COM string

.USAGE
    Edit the CONFIGURATION block below, then run:
        powershell.exe -ExecutionPolicy Bypass -File "C:\path\to\Notify.ps1"
#>

# ============================================================
# CONFIGURATION
# ============================================================
$TargetUrl    = "https://greentechnologiestt.com/"
$StartupDelay = 0
$Title        = "Notification"
$Body         = "This is your reminder. Click below to continue."
$ButtonText   = "Open"
$Source       = "Reminder"

# Friendly name shown in the notification header & in Settings > Notifications
$AppDisplayName = "General Alert"
# Unique internal AppID (any string — must be unique per registered app)
$AppId          = "General.Alert.Notifier"

# ============================================================
# REGISTER APP ID (one-time setup, writes to HKCU - no admin needed)
# ============================================================
$regPath = "HKCU:\Software\Classes\AppUserModelId\$AppId"
if (-not (Test-Path $regPath)) {
    New-Item -Path $regPath -Force | Out-Null
}
Set-ItemProperty -Path $regPath -Name "DisplayName" -Value $AppDisplayName -Type String -Force

# ============================================================
# MAIN
# ============================================================
if ($StartupDelay -gt 0) {
    Start-Sleep -Seconds $StartupDelay
}

try {
    [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
    [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null

    $toastXml = @"
<toast activationType="protocol" launch="$TargetUrl" duration="long">
    <visual>
        <binding template="ToastGeneric">
            <text>$Title</text>
            <text>$Body</text>
            <text placement="attribution">$Source</text>
        </binding>
    </visual>
    <actions>
        <action content="$ButtonText" activationType="protocol" arguments="$TargetUrl" />
        <action content="Dismiss" activationType="system" arguments="dismiss" />
    </actions>
    <audio src="ms-winsoundevent:Notification.Reminder"/>
</toast>
"@

    $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
    $xml.LoadXml($toastXml)

    $toast    = [Windows.UI.Notifications.ToastNotification]::new($xml)
    $notifier = [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($AppId)
    $notifier.Show($toast)
}
catch {
    # Fallback for older systems
    try {
        Add-Type -AssemblyName System.Windows.Forms
        Add-Type -AssemblyName System.Drawing
        $notify = New-Object System.Windows.Forms.NotifyIcon
        $notify.Icon = [System.Drawing.SystemIcons]::Information
        $notify.Visible = $true
        $notify.BalloonTipTitle = $Title
        $notify.BalloonTipText  = "$Body`nVisit: $TargetUrl"
        $notify.BalloonTipIcon  = [System.Windows.Forms.ToolTipIcon]::Info
        $notify.ShowBalloonTip(30000)
        Start-Sleep -Seconds 35
        $notify.Dispose()
    } catch { }
}