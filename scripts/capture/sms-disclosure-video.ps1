<#
.SYNOPSIS
  Drives TrekUI Messages' SMS flow on a running emulator, for the video Play's SMS and Call Log permissions
  declaration asks for (default SMS handler). TU-T18.

.DESCRIPTION
  The flow: home, open TrekUI Messages (not the default SMS app: Android's own prompts for contacts,
  notifications and phone, then the in-app notice "TrekUI Messages is not your default SMS app...", held for
  reading), SET DEFAULT > Android's "Set TrekUI Messages as your default SMS app?" > TrekUI Messages > Set as
  default, then what the SMS access is for: a text arrives (notification and conversation list), the
  conversation opens and a reply is sent.

  Record it with the emulator's own recorder:
    adb -s emulator-5600 install -r dist/<version>/TrekUI-Messages-<version>-production-release.apk
    adb -s emulator-5600 emu screenrecord start --time-limit 180 <abs path>\assets\video\sms.webm
    powershell -NoProfile -File scripts/capture/sms-disclosure-video.ps1
    adb -s emulator-5600 emu screenrecord stop
    ffmpeg -i sms.webm -c:v libx264 -crf 20 -pix_fmt yuv420p -an -movflags +faststart sms.mp4

  -Reset only puts the emulator back (Google Messages the default, TrekUI Messages cleared): run it before
  starting the recorder, so the video doesn't open on the reset. -ShotDir saves a screenshot per step and
  -Upto <n> stops after step n: test with those before recording.
#>
param([string]$Serial = 'emulator-5600', [string]$ShotDir = '', [int]$Upto = 99, [switch]$Reset)
$adb = 'D:\Android\Sdk\platform-tools\adb.exe'
$M = 'com.mindattic.trekui.messages'
$Sender = '5551234'
function Sh([string]$c) { (& $adb -s $Serial shell $c 2>&1) -join "`n" }
function Log($m) { Write-Host ("[{0:HH:mm:ss}] {1}" -f (Get-Date), $m) }
function Snap([string]$name) {
    if (-not $ShotDir) { return }
    # exec-out straight to the file: a screencap to /data/local/tmp can fail quietly and leave an old s.png to pull.
    cmd /c "`"$adb`" -s $Serial exec-out screencap -p > `"$(Join-Path $ShotDir "$name.png")`""
}
function Find([string]$pattern) {
    # A fresh dump each time: a failed dump (the screen still animating) must not leave the last one to be read.
    $xml = Sh 'rm -f /data/local/tmp/u.xml; uiautomator dump /data/local/tmp/u.xml >/dev/null 2>&1; cat /data/local/tmp/u.xml'
    $m = [regex]::Match($xml, "(?:text|content-desc)=`"(?:$pattern)`"[^>]*?bounds=`"\[(\d+),(\d+)\]\[(\d+),(\d+)\]`"")
    if (-not $m.Success) { return $null }
    @([int]((([int]$m.Groups[1].Value + [int]$m.Groups[3].Value) / 2)), [int]((([int]$m.Groups[2].Value + [int]$m.Groups[4].Value) / 2)))
}
function Tap([string]$pattern, [double]$after = 2, [int]$tries = 6) {
    for ($i = 0; $i -lt $tries; $i++) {
        $p = Find $pattern
        if ($p) { Sh "input tap $($p[0]) $($p[1])" | Out-Null; Start-Sleep -Milliseconds ([int]($after * 1000)); Log "tapped /$pattern/"; return }
        Start-Sleep -Milliseconds 800
    }
    throw "not on screen: /$pattern/"
}

# Start state: Google Messages is the default SMS app, TrekUI Messages fresh (no permissions, no settings).
Sh 'input keyevent 224' | Out-Null; Sh 'wm dismiss-keyguard' | Out-Null
Sh 'cmd role add-role-holder android.app.role.SMS com.google.android.apps.messaging' | Out-Null
Sh "pm clear $M" | Out-Null
# An empty inbox (texts from earlier runs would show in the video). Needs adbd as root: Google APIs images allow it.
& $adb -s $Serial root 2>&1 | Out-Null; Start-Sleep 3; & $adb -s $Serial wait-for-device
Sh 'content delete --uri content://sms' | Out-Null; Sh 'content delete --uri content://mms' | Out-Null
Sh 'am force-stop com.google.android.apps.messaging' | Out-Null
Sh 'input keyevent 3' | Out-Null; Start-Sleep 2
if ($Reset) { Log "reset: SMS role $(Sh 'cmd role get-role-holders android.app.role.SMS')"; return }
Start-Sleep 2
Log 'home'; Snap '01-home'; if ($Upto -le 1) { return }

Sh "am start -W -n $M/.ConversationListActivity" | Out-Null; Start-Sleep 3
# Android's own runtime prompts (contacts, notifications, phone): each held a moment, then allowed.
for ($i = 0; $i -lt 4; $i++) {
    $p = Find 'Allow'
    if (-not $p) { break }
    Start-Sleep 2; Snap ("02-prompt-$i"); Sh "input tap $($p[0]) $($p[1])" | Out-Null; Log 'allowed a permission'; Start-Sleep 2
}
if ($Upto -le 2) { return }
if (-not (Find 'TrekUI Messages is not your default SMS app[^"]*')) { throw 'the not-default notice is not on screen' }
Log 'not-default notice'; Snap '03-notice'; Start-Sleep 6   # let the viewer read it
if ($Upto -le 3) { return }

Tap 'SET DEFAULT' 3
Log 'default SMS app dialog'; Snap '04-role'; Start-Sleep 3
if ($Upto -le 4) { return }
Tap 'TrekUI Messages' 1.5
Tap 'Set as default' 3
Log "SMS role: $(Sh 'cmd role get-role-holders android.app.role.SMS')"; Snap '05-default'; Start-Sleep 3
if ($Upto -le 5) { return }

# What it is for: a text arrives, is read and answered.
& $adb -s $Serial emu sms send $Sender 'Are we still on for 7?' | Out-Null
Start-Sleep 5
Log 'text received'; Snap '06-received'; Start-Sleep 3
if ($Upto -le 6) { return }
Tap "$Sender, unread[^`"]*" 3
Log 'conversation'; Snap '07-thread'; Start-Sleep 2
Tap 'Message' 1.5
Sh 'input text "Yes,%sstill%son%sfor%s7.%sSee%syou%sthere!"' | Out-Null; Start-Sleep 2
Snap '08-typed'
Tap 'SEND' 4
Log 'reply sent'; Snap '09-sent'; Start-Sleep 4
