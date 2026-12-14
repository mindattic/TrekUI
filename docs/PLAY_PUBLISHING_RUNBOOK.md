# Google Play publishing runbook: TrekUI suite

How the four TrekUI apps went from "draft in Play Console" to "closed test running with Testers Community", written up from the session on **13–14 Dec 2026** (release **54**). It records every step that was needed, every error Play showed and how it was fixed, and the exact answers given, so the next release (or the next app) can follow it without rediscovering anything (TU-T21).

This repo is public: account details (the Google accounts, the developer ID, the app and track IDs, payment details) are left out. Find them in Play Console's address bar and the owner's own notes.

See also: [LAUNCH_STATUS.md](LAUNCH_STATUS.md) (where things stand and the test log), [STORE_LISTINGS.md](STORE_LISTINGS.md) (listing text and data-safety answers), [RELEASE.md](RELEASE.md) (building and shipping bundles).

---

## 1. Where things stand (14 Dec 2026)

| App | Package | Closed test | Release | $0 sale | Testers Community |
|---|---|---|---|---|---|
| TrekUI Launcher | `com.mindattic.trekui.launcher` | Live (approved 13 Dec) | 54 (54) | Dec 15 – Dec 28 | Submitted 14 Dec, Day 0/16 |
| TrekUI Keyboard | `com.mindattic.trekui.keyboard` | Live (approved 13 Dec) | 54 (54) | Dec 15 – Dec 28 | Submitted 14 Dec, Day 0/16 |
| TrekUI Lock Screen | `com.mindattic.trekui.lockscreen` | Live (approved 13 Dec) | 54 (54) | Dec 15 – Dec 28 | Submitted 14 Dec, Day 0/16 |
| TrekUI Messages | `com.mindattic.trekui.messages` | Live (approved 13 Dec) | 54 (54) | Dec 15 – Dec 28 | Submitted 14 Dec, Day 0/16 |

- All four: paid at **US$0.99**, Closed testing - Alpha, **173 countries / regions**, testers = Google Group `testers-community@googlegroups.com`, feedback = `https://github.com/mindattic/TrekUI/issues`, Managed publishing **off**.
- Contacts permission declarations (Launcher, Messages) were sent for review on 14 Dec; deadline was 28 Jan 2027.
- Testers Community credits left: **2** (Starter).

### Timeline from here

| When | What |
|---|---|
| Dec 14 | Testers opt in (opting in is free; Google's 14-day clock runs once 12 testers are in). |
| Dec 15 | $0 sales start; testers install for free. |
| ~Dec 28 | 14 days done. On each app's **Dashboard → Apply for production** (Testers Community supplies draft answers). |
| Dec 28 | $0 sales end automatically; price goes back to US$0.99. |
| +up to ~7 days | Google reviews the production-access application, then the production release itself. |

Jan 1 2027 is a best case, not a certainty: production access and the production release are two separate Google reviews over the holidays.

---

## 2. Account and links

- Play Console: the MindAttic Interactive developer account (a personal account). Its base URL is `https://play.google.com/console/u/<n>/developers/<developer id>/`; each app has an app ID and its closed track a track ID, both visible in the address bar.
- Testers Community: https://www.testerscommunity.com/dashboard, signed in with the owner's account.

Useful direct URLs (from the base URL; replace `<app>` and `<track>`):

- Dashboard: `.../app/<app>/app-dashboard`
- Publishing overview: `.../app/<app>/publishing`
- Store listing: `.../app/<app>/store-listings/default/edit`
- App content: `.../app/<app>/app-content/overview`
- Closed track: `.../app/<app>/tracks/<track>` (add `?tab=testers` for testers)
- Release draft: `.../app/<app>/tracks/<track>/releases/1/prepare` (review page: `/review`)
- App pricing: `.../app/<app>/paid-app` · create a sale: `.../app/<app>/sales/create`
- Payments profile: `.../paymentssettings`

Opt-in links (shown on the track's Testers tab under "How testers join your test"):

- Web: `https://play.google.com/apps/testing/<package>`
- Android: `https://play.google.com/store/apps/details?id=<package>`

---

## 3. Build requirement found this time: minSdk 24

Play rejected the first upload (version 53):

> Play automatic protection requires a minimum SDK version of 24 or higher. The uploaded App Bundle has a minimum SDK version of 23. Update the minSdkVersion in your app's Android manifest or build.gradle file.

All four apps were rebuilt with **minSdk 24** as **version 54** (target SDK 37). The `dist/51/` bundles listed in the old app sheets cannot be uploaded.

Also:
- Every upload uses up its version code, even a failed or duplicate one ("Version code 54 has already been used. Try another version code."). Bump the version code for every new build.
- Play renames the release from the bundle (e.g. "TrekUI Launcher v54"); set **Release name** back to the plain version number (`54`).

---

## 4. Per-app procedure

Do these in order for each app. Save after every page.

### 4.1 Create the app
All apps → Create app → name exactly as on the app sheet, English (United States) – en-US, App, **Paid**, tick the Developer Program Policies and US export laws boxes.

Never use **Make your app free**: a free app can never become paid again.

### 4.2 App content
Fill in everything on the Dashboard's "Let us know about the content of your app" list (privacy policy `https://mindattic.github.io/TrekUI/privacy.html`, sign-in details, ads = none, content rating, target audience 18+, data safety, government, financial, health) using the answers in STORE_LISTINGS.md. These were all done before this session.

Extra declarations Play asks for, depending on the app's permissions:

#### Accessibility API (Launcher: `BIND_ACCESSIBILITY_SERVICE`)
Shows up as a release error: *"This release includes permissions that haven't been declared."* → Go to Sensitive app permissions → **Accessibility services** form.

- Usage: **App functionality**
- Sensitive data collected/shared via the API: **No**
- **Prominent disclosure video: required.** Save stays disabled until a link is entered. It must be a public or unlisted YouTube link (a Shorts link was accepted: `https://youtube.com/shorts/HDrik4-1do4`), ideally under 3 minutes, showing the in-app disclosure, the user agreeing, and the service being turned on. Recorded with `scripts/capture/a11y-disclosure-video.ps1` (TU-T16).
- Tick "I acknowledge that my video meets the video requirements" → Save.

#### SMS and Call log permissions (Messages)
Release error: *"Check for errors on the Permissions Declaration Form."* → Go to Sensitive app permissions.

- Core functionality: **Default SMS handler**
- **Instructions for review: maximum 500 characters.** The app-sheet text is too long; this 469-character version was used:
  > TrekUI Messages is a full SMS/MMS app that users choose as their default SMS handler (Android role request on first use). SEND_SMS, RECEIVE_SMS, READ_SMS, RECEIVE_MMS and RECEIVE_WAP_PUSH send, receive, store and show the user's messages, its core function. Messages stay in the system SMS/MMS store; the app has no internet permission and sends nothing to any server. To test: install, accept the default-SMS prompt, then send and receive an SMS and a picture message.
- Video instructions: optional on this form, but supplied (`https://www.youtube.com/shorts/ooawFTbs_kE`): install, default-SMS prompt, send/receive SMS and picture message, inline reply. `scripts/capture/sms-disclosure-video.ps1` records a version of this flow (TU-T18).
- Four declaration boxes (accurate info; only approved uses; data only used for app functionality; clear disclosure and consent) → tick all → Save.

#### Contacts permission (`READ_CONTACTS`: Launcher and Messages)
Appears under **App content → Need attention** (not as a release error) with a compliance deadline (28 Jan 2027 this time). Start declaration:

- Launcher: feature **Dialing or SMS sending**. Why the Android contact picker isn't enough:
  > TrekUI Launcher includes a built-in dialer that matches the digits the user types against all of their contacts as they type, and shows contact names in the recents list. The Android contact picker can only return a single contact the user picks, so it cannot support live matching while dialing or naming recent callers. Contacts are read on the device only and nothing about them is sent to any server.
- Messages: feature **Dialing or SMS sending**:
  > As the default SMS handler, TrekUI Messages shows the contact name next to every phone number in the conversation list and in each thread, and matches names when the user starts a new message. The Android contact picker can only return a contact the user picks, so it cannot supply names for incoming messages from arbitrary numbers. Contacts are read on the device only; the app has no internet permission and sends nothing to any server.

Saving puts a "'Contacts permissions' declaration updated" item into Publishing overview; it still has to be **sent for review** (see 4.8 about review restarts).

Keyboard and Lock Screen needed no extra declarations.

### 4.3 Store listing
Grow users → Store presence → Main store listing (`store-listings/default/edit`).

1. **Text:** app name, short description, full description exactly as on the app sheet. Check character for character; the Launcher's full description had an old "PRIVATE BY DESIGN" paragraph (without the daily sound-effects update check) and had to be fixed.
2. **Graphics**, one group at a time (icon 512×512, feature graphic 1024×500, phone, foldable, 7-inch tablet, 10-inch tablet; tablet groups are under the collapsed "Tablet assets" section). Release 54 used **8 screenshots per group** for all four apps.
3. **Screenshot order:** uploads don't necessarily keep file-name order. Fix by dragging: drop a screenshot onto the **top half** of the one it should go above (dropping on the middle does nothing). Check each group reads 01, 02, 03… before saving.
4. **Save as draft**, then **Next → Review step**. The Review step asks an **AI asset declaration** ("Don't label assets" / "Label assets as created or edited using AI"). Answer it and **Save**.
   - Until the Review step is saved, the listing stays **Draft**, and the release check shows *"Add a full description to save"* and *"Your app cannot be published yet. Complete the steps listed on the Dashboard."* even though the description is filled in. When it's done, Store listings shows **"Ready to send for review"**.
5. **Store settings:** category (Personalization / Communication) and contact email (done earlier).

Known warning (doesn't block anything): Messages' short description triggers *"Your app may not be promoted on Google Play because your short description does not meet the following guidelines: Should not use keywords that indicate price or promotion"*, probably because of "no ads".

### 4.4 Price
Monetize with Play → Products → **App pricing** (`/paid-app`) → Pricing tab: Paid, US$0.99 default, Play's converted local prices. Requires a merchant (payments) profile, which the owner sets up. No in-app products.

### 4.5 Closed testing track
Test and release → Testing → Closed testing → **Closed testing - Alpha** → Manage track.

- **Countries / regions** tab → Add countries / regions → tick the header box (all) → Save (173 targeted).
- **Testers** tab → **Google Groups** (not Email lists) → `testers-community@googlegroups.com` (Enter) → Feedback URL `https://github.com/mindattic/TrekUI/issues` → Save. The address must match the one on Testers Community's **Submit App → Setup Guide** page.
- Lock Screen and Messages had neither set; leaving them out produces *"No countries or regions have been selected for this track"* and *"This release will not be available to any users because you haven't specified any testers"*.

### 4.6 Release
Same track → **Create new release** (or Edit release on the existing draft).

1. Accept Play App Signing (Google manages the signing key; the bundle is signed with the upload key).
2. Upload the `.aab`. Check the bundle row: **version 54 (54), API 24+, target 37**. (Play only accepts bundles whose package matches the app.)
3. Release name: `54`.
4. Release notes from the app sheet, wrapped exactly as
   ```
   <en-US>
   • ...
   </en-US>
   ```
5. Save as draft → **Next**. Expand "Show more" under *Errors, warnings and messages* and fix everything (sections 4.2, 4.3, 4.5). When it shows **"Ready to release"** with no errors, click **Save**. This puts the release in Publishing overview; it does not send anything.

### 4.7 Send for review
Publishing overview → **Submit N changes for review** (14 changes per new app this time) → **Send changes for review**.

- Play first runs "quick checks for commonly found issues" (up to ~15 minutes), then sends the changes to Google automatically.
- With Managed publishing **off**, the closed test goes live as soon as it is approved. All four apps were approved the same evening (13 Dec), including Messages with its SMS declaration.

### 4.8 Don't send new changes while a review is running
Clicking Send for review on a later change while the app already has changes in review shows:

> Do you want to restart your review? You've had a review in progress since December 13. Sending this now will cancel and restart this review, which adds to your wait time.

Cancel, and send the new change once the first review has finished (the Messages Contacts declaration was held back until Messages was approved, then sent).

---

## 5. The $0 sale (paid apps in closed testing)

Closed testers have to **buy** a paid app. A temporary $0 sale lets them install it for free.

Monetize with Play → Products → App pricing → **Sales** tab → **Create sale** (or go straight to `.../app/<app>/sales/create`).

| Field | Value | Notes |
|---|---|---|
| Sale name | `Testers Community 54` | Max 30 characters, not shown to users. |
| Discount type | **Fixed price** | **Percentage can't be 100%** ("Enter a smaller number"). Pick the discount type first: cancelling the selection mode can clear the form. |
| Sale duration | Dec 15, 2026 – Dec 28, 2026 | **Max 14 days** ("Sale can run for up to 14 days"; Dec 14–28 is too long). **Start must be in the future** ("Select a future start date"), so a sale can't start today. Typing dates into the Start/End boxes (MM/DD/YYYY) is more reliable than clicking the calendar. |
| Availability and pricing | Set pricing → tick header box (all 174 countries / regions) → Continue → **0** USD → Apply | Every row should show a sale price of 0.00. |

Save → a "Create sale?" dialog warns that:
- *"Once the sale starts, you'll need to wait 30 days before running another sale"* (the Sales tab later shows "There must be 30 days between the end date of one sale and the start date of another sale"), so there is **no second sale before ~27 Jan 2027**.
- In 5 countries users won't see strikethrough pricing because of local rules.

→ **Create anyway**. The sale shows as **Scheduled**, then runs, then ends by itself, and the price returns to US$0.99. Never use "Make your app free" instead.

Timing: the sale must cover the testers' **installs**. Testers Community testers arrive within ~6 hours of submission; opting in is free and starts the clock, installing needs the sale. Make sure the sale ends **before** the public launch, or the app launches free.

---

## 6. Testers Community

https://www.testerscommunity.com: Starter plan, $15 per app (1 credit), 15 testers, 14-day test, production-access guarantee, feedback reports and draft answers for Google's production-access form.

**Submit App** (one app per submission):

1. **Setup Guide:** shows the Google Group (`testers-community@googlegroups.com`) to put on the track's Testers tab under Google Groups, with all countries selected. → Continue to App Details.
2. **App Details:**
   - App name (as on Google Play)
   - Plan: Starter – $15 (uses 1 credit)
   - Testing URL: `https://play.google.com/apps/testing/<package>`
   - **App icon (required upload):** `fastlane/metadata/<app>/android/en-US/images/icon.png` (the owner attaches it; PNG/JPEG/WebP, max 5 MB)
   - Test credentials (optional): used for notes to testers, see below
   - Continue → a **Quick check** pop-up asks *"Was your app built using PWABuilder or Bubblewrap?"* → **No, it was not** (TrekUI is native Android; they don't accept TWA apps).
3. **Review & Submit:** check the summary ("Ready to submit · 1 credit is needed") → **Submit App**. The dashboard then shows the app as *Private Testing · Starter · Day 0 / 16*.

Notes used (example: Launcher; each app adds its own setup line):

> No login needed. This is a PAID app (US$0.99). It is FREE to install from Dec 15 to Dec 28, 2026 via a $0 sale on Google Play: please opt in now and install from Dec 15 (do not pay). It is a home-screen launcher: after installing, set TrekUI Launcher as the default home app when Android asks.

- Keyboard: "…turn it on in Android Settings > System > Keyboard (or the app's own setup screen) and switch to it."
- Lock Screen: "…open it and turn on notification access and 'display over other apps' when asked; it then shows when you wake a locked phone. Unlocking still uses your own PIN/fingerprint."
- Messages: "…choose TrekUI Messages as the default SMS app when it asks (you can switch back to your usual app at any time)."

During the 14 days: leave the testers opted in, don't remove the Google Group, don't pause the track.

---

## 7. After the test: production

1. When Testers Community shows the test complete (and the 14 days have passed since the 12th tester opted in): Play Console → app **Dashboard → Apply for production**. It asks who tested, what feedback came in and what changed; use Testers Community's draft answers.
2. Once production access is granted, ship to production with `scripts/release/ship.sh --track production` (the owner must say "production"; see RELEASE.md).
3. The production release gets its own review.

---

## 8. Account housekeeping found during the audit

- **Payments:** a 10 Dec notification said *"there's an urgent issue with your payments account that requires your attention"*. On 14 Dec the payments profile showed no error. Check payments.google.com if it comes back; sales and paid apps depend on it.
- **15% service fee:** Payments profile → *Enroll for the 15% service fee* → Manage account group. Not done yet.
- **Identity:** verified (Nov 18).
- **Policy status:** 0 apps with policy tasks.

---

## 9. Changes needed in `tools/make-play-docs.py` / the Claude in Chrome prompt

So the next generated prompt matches reality:

1. Version 51 → current version; bundle paths `dist/<ver>/…`; release name = version; check "version code = <ver>".
2. Require **minSdk ≥ 24** before upload (Play automatic protection).
3. Screenshot counts are now **8 per group** for all four apps (the sheets said 4–5 for three of them).
4. Store listing: add the **Review step + AI asset declaration**, and explain that the listing stays Draft (and the release shows "Add a full description to save") until it's saved.
5. Screenshot ordering: say how to drag (drop onto the top half of the target).
6. Track setup (countries + Google Group + feedback URL) must be done for **every** app, not assumed.
7. SMS declaration: the review instructions box is limited to **500 characters**; ship a short version. Video is optional on the form.
8. Accessibility declaration: the video **link is required** to save.
9. Add the **Contacts permission (READ_CONTACTS)** declaration for Launcher and Messages, with the answers above.
10. Warn about the **review-restart** dialog: don't send extra changes while a review is in progress.
11. $0 sale: **Fixed price 0**, not percentage; **max 14 days**; **start date must be tomorrow or later**; **30 days between sales**; end before public launch. (The old prompt said "start now, 7 days".)
12. Testers Community: the form needs an **icon upload** and has a **PWABuilder/Bubblewrap quick check** (answer No); put the "free from <sale start>" note in Test credentials.
13. Optional: drop "no ads" from short descriptions to avoid the promotion warning.
