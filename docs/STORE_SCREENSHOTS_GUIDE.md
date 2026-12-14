# Taking Play Store screenshots on emulators

> Written while making release 52's screenshots: 128 images, four apps across Play's four screenshot
> sections (TU-T11, TU-T15). This copy is the original. The MindAttic-wide copy goes in MindAttic.Docs'
> `docs/guides/` (MAD-T33), so update both together. The scripts are `scripts/capture/store-shots.ps1` and
> `scripts/release/build-store-assets.py`. What Play requires for each slot is in
> [Releasing an Android app on Google Play](PLAY_STORE_RELEASE_GUIDE.md#8-store-listing-graphics). This guide
> is about producing those images reliably.

**Contents**

1. [The rule that saves the most time](#1-the-rule-that-saves-the-most-time)
2. [What you end up with](#2-what-you-end-up-with)
3. [One emulator per Play section](#3-one-emulator-per-play-section)
4. [Setting up the device for a clean shot](#4-setting-up-the-device-for-a-clean-shot)
5. [Opening each screen](#5-opening-each-screen)
6. [Taking a shot](#6-taking-a-shot)
7. [Checking the shots](#7-checking-the-shots)
8. [Padding to Play's sizes and filing them](#8-padding-to-plays-sizes-and-filing-them)
9. [Pitfalls we hit, and the fix for each](#9-pitfalls-we-hit-and-the-fix-for-each)
10. [The commands](#10-the-commands)

## 1. The rule that saves the most time

**Test one section before you take a whole set.** A full run of four apps on one emulator takes about 10
minutes, and four emulators take most of an hour. A bug in the script spoils every image of every run, and
you will not see it until the end.

- Run **one section on an emulator that is already running**, with no boot and no wipe:
  `store-shots.ps1 -Attach -Only <section>`. It takes 1 to 2 minutes.
- Look at that section's images.
- Do the full runs only when every section looks right.
- Even during a full run, look at the first shot of each section as soon as it is written. Stop the run if
  the shot is wrong.

The first full runs for release 52 saved 60 wrong images before anyone looked at them. Testing one section at
a time is what found the real cause ([pitfall 1](#9-pitfalls-we-hit-and-the-fix-for-each)).

## 2. What you end up with

Keep the three stages apart, so each one can be redone on its own:

| Stage | Where | Committed? |
|---|---|---|
| Raw emulator captures | `assets/captures/<app>/<section>/NN-<name>.png` | No (gitignored) |
| Upload-ready images, padded to Play's ratios | `assets/store/<app>/<section>/NN-<name>.png` | No (gitignored) |
| Icon and feature graphic | `assets/brand/<app>/` | No (gitignored) |
| The listing images that fastlane uploads | `fastlane/metadata/<app>/android/en-US/images/<kind>Screenshots/NN.png` | Yes |

- `<app>` is `launcher`, `messages`, `keyboard` or `lockscreen`.
- `<section>` is Play Console's section: `phone`, `foldable`, `tablet-7in` or `tablet-10in`.
- `NN` is the upload order. Play shows the first two or three in search, so put the best screens first.
- Use eight shots per section, which is Play's maximum. Show the main screens first, then the same screens in
  the other interfaces.
- Use PNG only.

## 3. One emulator per Play section

| Section | `-Avd` | `-Kind` | Notes |
|---|---|---|---|
| Phone | `trekui_pixel_7_api37.0` | `phone` | 1080 x 2400, padded to 9:16 |
| Foldable | `trekui_pixel_fold_api37.0` | `fold` | The inner screen, plus the folded outer screen (`adb emu fold`) |
| 7-inch tablet | `trekui_tablet_7in_api37.0` | `tablet7` | 1200 x 1920 |
| 10-inch tablet | `trekui_pixel_tablet_api37.0` | `tablet10` | 2560 x 1600 |

- **Use a `google_apis` system image, not `google_apis_playstore`.** The script needs `adb root` to write
  each app's settings and the demo data.
- **Use a different `-Port` for each emulator** so two can run at once (5600 and 5610). Two emulators on
  the same port take turns answering adb.
- **Two at a time is the most to run.** Each emulator needs about 3 GB of RAM, and tablets are slower than
  phones. Run phone and fold together, then the two tablets together.
- **Full runs boot headless with wiped data,** so every run starts from the same state.
- **The emulator is stopped when the run ends, even if it fails,** unless you pass `-KeepRunning`.

## 4. Setting up the device for a clean shot

The script does all of this after boot. Each step is a plain `adb shell` command:

- **Animations off:** set `window_animation_scale`, `transition_animation_scale` and
  `animator_duration_scale` to 0.
- **Screen stays on:** `svc power stayon true`, and a long `screen_off_timeout`.
- **No error dialogs or heads-up popups:** `settings put global hide_error_dialogs 1` and
  `settings put global heads_up_notifications_enabled 0`.
- **A clean status bar (demo mode):**
  - Turn it on with `settings put global sysui_demo_allowed 1`.
  - Then send the `com.android.systemui.demo` broadcasts: `enter`, `clock -e hhmm 1047`, battery 100,
    full signal, `notifications -e visible false`.
- **The device's own clock set to the same time:** `settings put global auto_time 0`, then
  `date MMddhhmmYYYY.ss`. Demo mode only changes the status bar. The home clock, message times and
  notification times read the real device clock.
- **Install the production release APKs** (`adb install -r -g`), so the screens show the store names and
  no "Dev" label. Build them first ([the commands](#10-the-commands)).
- **Give the apps their roles and permissions** with shell commands rather than taps:
  - `cmd role add-role-holder android.app.role.HOME` for the launcher;
  - `android.app.role.SMS` for Messages;
  - `ime enable` and `ime set`, plus the secure input-method settings, for the Keyboard;
  - `cmd notification allow_listener` and `appops set ... SYSTEM_ALERT_WINDOW allow` for Lock Screen.
- **Seed invented demo data** through the content providers. Never use real people's names, numbers or
  messages.
  - Contacts: `content insert --uri content://com.android.contacts/raw_contacts`, then add a name row and a
    phone row.
  - Text history: `content insert --uri content://sms`, stamped from the device's clock.
  - Live incoming texts, which arrive unread and raise a notification: `adb emu sms send <number> <text>`.
- **Mark the launcher's first-run tour and welcome as seen** (`tourSeen`, `welcomed`), so they never cover
  a shot.

## 5. Opening each screen

- **Open screens by intent, never by tapping coordinates.** For example:
  - `am start -W -n <pkg>/<full.Activity.Name>`
  - `am start -a android.intent.action.SENDTO -d smsto:<number> -p <pkg>`

  Intents work on every screen size. Coordinates break as soon as the layout changes.
- **The launcher's classes are not under its application ID.** The classes live in `com.mindattic.trekui`,
  but the application ID is `com.mindattic.trekui.launcher`. So `$T/.SettingsActivity` fails with
  "Error type 3", while `$T/com.mindattic.trekui.SettingsActivity` works.
- **When there is no intent, find the control by its text or content description** in a `uiautomator dump`
  and tap the centre of its bounds. The app drawer opens from the "All apps" grid button, which has no text,
  only a `content-desc`.
- **Change an interface by writing the app's `trekui` SharedPreferences file as root,** then restart the app.
  - Copy the file into `/data/data/<pkg>/shared_prefs/`, `chown` it to the app's uid, run `restorecon`,
    then `am force-stop`.
  - Read the file back to make sure the change stuck ([pitfall 2](#9-pitfalls-we-hit-and-the-fix-for-each)).
  - The companion apps follow the launcher's interface, so a companion's look is written to the launcher as
    well.

## 6. Taking a shot

Each shot (`Shot` in the script) does these four things in order:

1. **Dismiss any "isn't responding" dialog.** Slow emulators show one. The script finds "Wait" in a
   `uiautomator dump` and taps it.
2. **Send the demo-mode broadcasts again.** SystemUI drops demo mode now and then, most often on tablets,
   and the real time comes back.
3. **Wait until the screen stops changing.** Take a `screencap` every 1.2 seconds and compare its `md5sum`
   with the previous one. Stop when two in a row match, or after about 10 seconds. A fixed pause catches
   threads that are still loading and splash screens on slow emulators.
4. **Pull the last capture** to `assets/captures/<app>/<section>/NN-<name>.png`.

## 7. Checking the shots

Look at every image before it goes anywhere.

- **Make a contact sheet per app and section,** all eight on one image. With Pillow this is a few lines:
  thumbnail each image and paste it into a grid with the filename above it. Problems show up much faster
  on a sheet than one image at a time.
- **Check each image for:**
  - TrekUI on the home screens, not the system launcher;
  - the interface each file is named for (`05-list-imperial` must be Imperial);
  - every clock reading 10:47, including the status bar, the home clock, the wake clock and notification
    times;
  - message times that make sense ("4 min. ago", not "In 7 hr.");
  - the screen fully loaded, not a splash screen and not an empty thread;
  - nothing covering the app, such as the tour, a dialog or a notification;
  - no features that no longer exist, and no old version numbers.

## 8. Padding to Play's sizes and filing them

- `python scripts/release/build-store-assets.py` pads the captures into `assets/store/` and writes the
  brand art into `assets/brand/`. Add `--fastlane` to also copy them into
  `fastlane/metadata/<app>/android/en-US/images/` as `01.png` to `08.png`.
- **It pads and never crops,** using black, the TrekUI background:
  - phone and tablet shots are padded to exactly 9:16 or 16:9;
  - unfolded inner screens alternate between 1:1 and 4:3;
  - the folded outer screens (`9x-outer*`) are padded to 10:16 portrait.
- **Commit the fastlane images.** The release run's fastlane upload sends them to Play. Without the Play
  service account, upload them in Play Console by hand from `assets/store/`.

## 9. Pitfalls we hit, and the fix for each

All of these happened on the release 52 run. Each looked like a different problem at first.

1. **PowerShell variable names ignore case.**
   - The demo-data loop used `foreach ($t in $thread)`, and `$T` held the launcher's package name. The loop
     overwrote it.
   - Every launcher command after seeding went to a text message:
     `cmd role add-role-holder ... HOME 1 5550111 Your yearly checkup...`.
   - Android's only complaint was "flags is invalid". TrekUI never became home, and every
     other-interface companion shot came out in Command.
   - **Fix:** the loop variable is now `$sms`. Never give two variables in a script names that differ only
     in case.
2. **Android restarts the home app as soon as you stop it.**
   - The new copy can write its old settings back over the new file.
   - **Fix:** copy the file first, then stop the app, then read the file back and retry if it changed.
3. **Demo mode does not change the device clock.**
   - The status bar read 10:47 while the wake screen read 10:53, or 2:55 PM. Texts were stamped with the
     computer's time, hours away from 10:47.
   - **Fix:** set the device clock before seeding data, and stamp the texts from `date +%s` on the device.
     The home and wake shots set the clock again just before they are taken.
4. **Setting the clock back can put texts in the future.**
   - A text that arrives at 10:47:20, followed by a reset to 10:47:00, shows "In 0 min.".
   - **Fix:** set the clock to 10:47:00 just before a live text is sent (`Set-DemoClock '00'`), and to
     10:47:30 for shots.
5. **A fixed pause is not enough on slow emulators.**
   - The 10-inch tablet caught Lock Screen's splash screen and a thread before it loaded.
   - **Fix:** wait until the screen stops changing ([section 6](#6-taking-a-shot)).
6. **A section that is skipped no longer resets what it used to reset.**
   - Running only `outer` left the Next Console interface from the Lock Screen section.
   - **Fix:** each section sets the interfaces it depends on at its start.
7. **A setting that looks wrong can come from somewhere else.**
   - The companions take their interface from the launcher's suite provider.
   - When one did not change, `adb shell content query --uri content://com.mindattic.trekui.launcher.suite/theme`
     showed what the companion was actually reading.
8. **On a wiped device, roles may not be ready right after boot.**
   - **Fix:** `Set-HomeRole` retries until `get-role-holders` lists TrekUI. `Open-Home` stops the run if
     TrekUI never comes up as home. It is better for the run to stop than to save a set of wrong images.

## 10. The commands

```powershell
# 1. Production release APKs of all four apps
.\gradlew.bat :app:assembleProductionRelease :messages:assembleProductionRelease :keyboard:assembleProductionRelease :lockscreen:assembleProductionRelease

# 2. Test one section first, on an emulator that is already running (no boot, no wipe; the demo data is reseeded)
powershell -NoProfile -Command "& ./scripts/capture/store-shots.ps1 -Avd trekui_pixel_7_api37.0 -Kind phone -Port 5600 -Attach -Only launcher"
#    Sections: messages, keyboard, lockscreen, launcher, outer (the folded screens, fold only).
#    Several at once only through -Command (-Only launcher,outer); -File passes the list as one string.
#    -KeepRunning leaves a freshly booted emulator up for further -Attach runs.

# 3. Full runs, two emulators at a time
powershell -NoProfile -File scripts/capture/store-shots.ps1 -Avd trekui_pixel_7_api37.0      -Kind phone    -Port 5600
powershell -NoProfile -File scripts/capture/store-shots.ps1 -Avd trekui_pixel_fold_api37.0   -Kind fold     -Port 5610
powershell -NoProfile -File scripts/capture/store-shots.ps1 -Avd trekui_tablet_7in_api37.0   -Kind tablet7  -Port 5600
powershell -NoProfile -File scripts/capture/store-shots.ps1 -Avd trekui_pixel_tablet_api37.0 -Kind tablet10 -Port 5610

# 4. Pad to Play's sizes (assets/store, assets/brand) and file into fastlane/metadata
python scripts/release/build-store-assets.py --fastlane
```

The script logs a warning wherever a shot could come out wrong. Search its output for "kept its old
interface", "launcher reports", "home is not TrekUI" or "no '...' on screen" before trusting a run.
