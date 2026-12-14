<#
.SYNOPSIS
  Drives TrekUI Launcher's LOCK SCREEN accessibility flow on a running emulator, for the prominent-disclosure
  video Play's Accessibility services declaration asks for (BIND_ACCESSIBILITY_SERVICE). TU-T16.

.DESCRIPTION
  The flow: home, CONFIG > GESTURES (service NOT GRANTED), SET UP LOCK SCREEN (the in-app disclosure, held
  for reading), AGREE > Android's Accessibility settings, TrekUI Screen Lock > on > Allow, back to CONFIG
  (GRANTED), then LOCK SCREEN assigned to SWIPE RIGHT and used: the screen locks.

  Record it with the emulator's own recorder (adb screenrecord stops when the screen locks):
    adb -s emulator-5600 install -r -g dist/<version>/TrekUI-<version>-production-release.apk
    adb -s emulator-5600 shell cmd role add-role-holder android.app.role.HOME com.mindattic.trekui.launcher
    adb -s emulator-5600 emu screenrecord start --time-limit 180 <abs path>\assets\video\disclosure.webm
    powershell -NoProfile -File scripts/capture/a11y-disclosure-video.ps1
    adb -s emulator-5600 emu screenrecord stop
    ffmpeg -i disclosure.webm -c:v libx264 -crf 20 -pix_fmt yuv420p -an -movflags +faststart disclosure.mp4

  -ShotDir saves a screenshot per step and -Upto <n> stops after step n: test with those before recording.
#>
param([string]$Serial = 'emulator-5600', [string]$ShotDir = '', [int]$Upto = 99)
# Drives the LOCK SCREEN accessibility disclosure flow on a running emulator, by on-screen text.
$adb = 'D:\Android\Sdk\platform-tools\adb.exe'
$T = 'com.mindattic.trekui.launcher'
function Sh([string]$c) { (& $adb -s $Serial shell $c 2>&1) -join "`n" }
function Log($m) { Write-Host ("[{0:HH:mm:ss}] {1}" -f (Get-Date), $m) }
function Snap([string]$name) {
    if (-not $ShotDir) { return }
    Sh 'screencap -p /data/local/tmp/s.png' | Out-Null
    & $adb -s $Serial pull /data/local/tmp/s.png (Join-Path $ShotDir "$name.png") 2>&1 | Out-Null
}
function Find([string]$pattern) {
    Sh 'uiautomator dump /data/local/tmp/u.xml' | Out-Null
    $xml = Sh 'cat /data/local/tmp/u.xml'
    $m = [regex]::Match($xml, "(?:text|content-desc)=`"(?:$pattern)`"[^>]*?bounds=`"\[(\d+),(\d+)\]\[(\d+),(\d+)\]`"")
    if (-not $m.Success) { return $null }
    @((([int]$m.Groups[1].Value + [int]$m.Groups[3].Value) / 2), (([int]$m.Groups[2].Value + [int]$m.Groups[4].Value) / 2))
}
function Tap([string]$pattern, [int]$scrolls = 0, [double]$after = 2) {
    for ($i = 0; $i -le $scrolls; $i++) {
        $p = Find $pattern
        if ($p) { Sh "input tap $($p[0]) $($p[1])" | Out-Null; Start-Sleep -Milliseconds ([int]($after * 1000)); Log "tapped /$pattern/"; return }
        Sh 'input swipe 540 1700 540 900 600' | Out-Null; Start-Sleep -Milliseconds 900
    }
    throw "not on screen: /$pattern/"
}

Sh 'input keyevent 224' | Out-Null; Sh 'wm dismiss-keyguard' | Out-Null; Start-Sleep 1
Sh "settings put secure enabled_accessibility_services ''" | Out-Null   # start with the service off
Sh "am force-stop $T" | Out-Null
Sh 'am force-stop com.android.settings' | Out-Null   # no Settings pages left over from an earlier run
Sh 'input keyevent 3' | Out-Null; Start-Sleep 3
Log 'home'; Snap '01-home'; if ($Upto -le 1) { return }
Sh "am start -W -n $T/com.mindattic.trekui.SettingsActivity" | Out-Null; Start-Sleep 3
Log 'config'; Snap '02-config'; if ($Upto -le 2) { return }
Tap 'GESTURES' 0 2.5
Tap 'SET UP LOCK SCREEN' 6 3
Log 'disclosure'; Snap '03-disclosure'; if ($Upto -le 3) { return }
Start-Sleep 6   # let the viewer read the disclosure
Tap 'AGREE[^"]*' 2 4
Log 'accessibility settings'; Snap '04-a11y'; if ($Upto -le 4) { return }
Tap 'TrekUI Screen Lock' 8 3
Log 'service page'; Snap '05-service'; if ($Upto -le 5) { return }
Tap 'Use TrekUI Screen Lock|TrekUI Screen Lock shortcut|Use service' 2 3
Log 'permission dialog'; Snap '06-allow'; if ($Upto -le 6) { return }
Start-Sleep 3
Tap 'Allow' 0 3
Log 'service on'; Snap '07-on'; if ($Upto -le 7) { return }
Sh 'input keyevent 4' | Out-Null; Start-Sleep 2   # back to the Accessibility list
Sh 'input keyevent 4' | Out-Null; Start-Sleep 3   # back to TrekUI's CONFIG
Tap 'GESTURES' 2 4
Log 'config shows on'; Snap '08-config-on'; Start-Sleep 3
if ($Upto -le 8) { return }
# Show what it is for: assign LOCK SCREEN to SWIPE RIGHT, then swipe right on the home screen.
$p = Find 'SWIPE RIGHT'
Sh "input tap 930 $($p[1])" | Out-Null; Start-Sleep 2   # that row's ASSIGN button
Tap 'A LAUNCHER FUNCTION[^"]*' 0 2
Tap 'LOCK SCREEN' 6 2
Log 'assigned'; Snap '09-assigned'; Start-Sleep 2
Sh 'input keyevent 3' | Out-Null; Start-Sleep 3
Log 'home before lock'; Snap '10-home'; Start-Sleep 1
Sh 'input swipe 250 450 1000 450 200' | Out-Null; Start-Sleep 4   # across the clock, clear of the tiles
Log "locked: $((Sh 'dumpsys window') -split "`n" | Where-Object { $_ -match 'mDreamingLockscreen|isKeyguardShowing|mShowingLockscreen' } | Select-Object -First 2)"
Snap '11-locked'
Log "service setting: $(Sh 'settings get secure enabled_accessibility_services')"
