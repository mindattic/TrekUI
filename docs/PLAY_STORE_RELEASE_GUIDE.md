# Releasing an Android app on Google Play: the complete guide

This guide covers getting any Android app from a finished build to Google Play. It is written for MindAttic's
products and learned on TrekUI, but nothing in it is specific to TrekUI; the TrekUI notes are marked as
examples.

Google changes Play Console often. Where a rule matters a lot, the guide names Google's help page so you can
check it is still current. The rules here were checked in December 2026.

**Contents**

1. [The decisions you cannot undo](#1-the-decisions-you-cannot-undo)
2. [Developer account](#2-developer-account)
3. [Before the first upload: the project](#3-before-the-first-upload-the-project)
4. [Signing](#4-signing)
5. [Pricing and how you get paid](#5-pricing-and-how-you-get-paid)
6. [Testing tracks and the 12-tester rule](#6-testing-tracks-and-the-12-tester-rule)
7. [Store listing: text](#7-store-listing-text)
8. [Store listing: graphics](#8-store-listing-graphics)
9. [App content: the policy forms](#9-app-content-the-policy-forms)
10. [Sensitive permissions and declarations](#10-sensitive-permissions-and-declarations)
11. [Large screens and foldables](#11-large-screens-and-foldables)
12. [Creating the release](#12-creating-the-release)
13. [Review, production access and launch](#13-review-production-access-and-launch)
14. [Automating releases after the first one](#14-automating-releases-after-the-first-one)
15. [After launch](#15-after-launch)
16. [Checklists](#16-checklists)
17. [Using Claude in Chrome for Play Console](#17-using-claude-in-chrome-for-play-console)

---

## 1. The decisions you cannot undo

Settle these before you touch Play Console. Every other choice can be changed later; these cannot.

| Decision | Why it is permanent | What to do |
|---|---|---|
| **Package name** (application ID), e.g. `com.mindattic.trekui.launcher` | It identifies the app on Play forever and cannot be reused, even after you delete the app. | Use your own domain reversed, then the product, then the app: `com.mindattic.<product>.<app>`. Never a personal or temporary name. |
| **Free or paid** | Google: *"Once your app has been offered for free, the app can't be changed to paid."* ([pricing help](https://support.google.com/googleplay/android-developer/answer/6334373)) | If there is any chance you will charge up front, create the app as **Paid**. A paid app can go free later; a free app can never go paid. Section 5 covers selling inside a free app instead. |
| **Upload key** | Every update must be signed with it. If you lose it, Google can reset it, but only after an identity check that takes days. | Back it up in two places away from the PC (section 4). |
| **Developer account type** (personal or organization) | It decides the testing rules and the name shown on the store. Moving an app to another account is a separate, slow process. | Use an organization account for a company (section 2). |

**TrekUI example.** The first Play drafts used `com.gungreeneyes.trekui` and one was created as Free. The
project moved to `com.mindattic.trekui.*` before anything was published, which was the last cheap moment to
do it.

## 2. Developer account

- **Sign up** at <https://play.google.com/console/signup>. There is a one-time $25 fee and identity
  verification (ID, and for organizations a D-U-N-S number).
- **Personal vs organization:**
  - A *personal* account shows your own name as the developer.
  - An *organization* account shows the company (e.g. "MindAttic LLC") and needs a D-U-N-S number. D&B gives
    one free, but it can take a couple of weeks.
- **The 12-tester rule** (section 6) applies, in Google's words, to *"developers with personal accounts created
  after November 13, 2023"*. Google's page doesn't mention organization accounts at all.
- **Payments profile** (Setup > Payments profile): you need one before you can sell a paid app or in-app
  products. It holds your bank and tax details; set it up yourself, never through an assistant.
- **Contact details:** the developer email is shown on the store. Use a product or company address, not a
  personal one.
- **Two-step verification** is required. Keep the recovery options current.

## 3. Before the first upload: the project

- **Target API level:** new apps and updates must target an Android version no more than about a year old.
  Google raises the minimum every August. The current number is on the
  [target API page](https://developer.android.com/google/play/requirements/target-sdk).
- **Minimum API level: `minSdk` 24 (Android 7.0) or higher.** Play's automatic protection refuses a bundle
  whose `minSdk` is below 24, and the upload fails. TrekUI learned this when release 53 (minSdk 23) was
  rejected; release 54 raised it to 24 (TU-T14). Set `minSdk` to at least 24 before the first upload, and
  guard anything newer with `Build.VERSION.SDK_INT` checks.
- **Version code** (`versionCode`) must go up with every upload, on every track. TrekUI uses one number for
  both versionCode and versionName (48, 49, ...), the same for all its apps.
- **App Bundle:** Play takes `.aab` files, not APKs: `./gradlew bundleProductionRelease`.
- **R8 / minify:** keep it on for release builds. Keep the `mapping.txt` it writes and upload it with each
  release, so crash reports show real method names.
- **16 KB pages:** if the app has native code (`.so` libraries), it must support 16 KB memory pages (a Play
  requirement for apps targeting Android 15+). Pure Kotlin or Java apps are unaffected.
- **Privacy policy:** every app needs a public URL with one, reachable without signing in. A GitHub Pages
  page generated from `PRIVACY.md` works well (TrekUI: <https://mindattic.github.io/TrekUI/privacy.html>). It
  must name the app, say what data it handles and why, and give a contact.
- **No copyrighted material** you do not own: audio, logos, fonts, characters. Policy reviews do check
  screenshots and descriptions for this.

## 4. Signing

Play uses two keys:

| Key | Who holds it | Used for |
|---|---|---|
| **Upload key** | You (a `.jks` keystore) | Signing the `.aab` you upload |
| **App signing key** | Google (Play App Signing) | Signing what users actually install |

- **Accept Play App Signing** when the first release asks; it is the default. Google keeps the app signing
  key safe, and a lost upload key can be reset.
- **Create the upload key once** (TrekUI: `scripts/release/create-upload-key.*`) and keep it with its
  passwords in a password manager **and** an offline backup. Never commit it; `.gitignore` the `signing/`
  folder.
- **CI signing:** store the keystore as a base64 secret plus its alias and passwords as secrets
  (`TREKUI_KEYSTORE_BASE64`, `TREKUI_KEY_ALIAS`, `TREKUI_KEY_PASSWORD`, `TREKUI_STORE_PASSWORD`). If the repo
  moves, set them again on the new repo; secrets don't move with it.
- **Several apps from one company** can share one upload key. That is also what lets apps check each
  other's signature, as TrekUI's suite permission does.

## 5. Pricing and how you get paid

There are three models. Pick one per app before creating it.

| Model | Store shows | Can change later? | Testing (section 6) |
|---|---|---|---|
| **Paid up front** | "$0.99" | Can become free, never back | Closed testers must **buy** the app |
| **Free** | "Free" | Can **never** become paid | Easy: anyone can install |
| **Free + in-app purchase** (unlock, subscription) | "Free, in-app purchases" | Prices can change any time | Licence testers buy in-app items free |

Things that catch people out:
- **"$0.00 paid" doesn't exist.** Setting the price to zero makes the app free, permanently.
- **A $0 sale is the exception.** Monetize with Play > Products > App pricing > **Sales** > Create sale
  shows the app at $0 for up to about 7 days. The app stays paid, and the price returns by itself.
  - After a sale ends, you must wait about 30 days before the next one.
  - Use it to let testers install a paid app free (section 6), or for a promotion.
  - Never confuse it with "Make your app free", which is permanent.
- **Prices per country:** set one default price and accept Play's converted local prices, or set them by
  hand. Taxes are added or included automatically depending on the country.
- **Google's fee:** 15% of the first $1M of earnings each year, then 30%. Payouts reach the payments
  profile's bank account monthly.
- **No other payment methods:** for digital content sold in the app, Google Play Billing is required.
  Never link to a website to pay for it.

**TrekUI example:** all four apps are paid at $0.99 with nothing sold inside.

## 6. Testing tracks and the 12-tester rule

| Track | Who | Review | Counts toward the 12-tester rule? | Paid apps |
|---|---|---|---|---|
| **Internal testing** | Up to 100 emails you list | None, available in minutes | No | Testers install free |
| **Closed testing** (Alpha, or tracks you create) | Email lists or Google Groups | Reviewed | **Yes** | Testers must **buy** |
| **Open testing** | Anyone who opts in | Reviewed | No | Testers must buy |
| **Production** | Everyone | Reviewed | n/a | Customers buy |

**The 12-tester rule** ([Google](https://support.google.com/googleplay/android-developer/answer/14151465)):
on a personal account created after November 13, 2023, an app can't apply for production until a **closed
test** has had **at least 12 testers opted in continuously for 14 days**. It applies to each app separately.
After the 14 days, Dashboard > **Apply for production** asks about 10 questions about the test.

**Finding 12 testers:**
- Friends and family each need an Android phone and a Google account, and must stay opted in for all 14
  days.
- A testing service such as **Testers Community** (<https://www.testerscommunity.com/>):
  - Plans are paid once per app (Starter $15 for 15 testers, Pro $25 for 25).
  - Their dashboard gives a **Google Group address** to add on the closed track's Testers tab.
  - You give them the **opt-in link** and **Play link**. Testers join within hours, and there is
    nothing more to do.
  - Uploading new versions during the test is fine and does not reset the 14 days.
- **Paid apps and testers:** Google says *"Testers must purchase paid apps when participating in open or
  closed tests."*
  - For a paid app, run a **$0 sale** (section 5) when the testers join, so they install free. The sale ends
    by itself.
  - Licence testers (Setup > License testing) get **in-app** purchases free. They do not get the app's own
    price waived.

**A good sequence for a new app:**
1. **Internal test** with your own devices. It's instant and needs no review.
2. **Closed test** with the 12+ testers. Start this as early as possible: it is the 14-day critical path.
3. **Fix what testers find** and upload updates to the closed track.
4. **Apply for production**, then roll out in stages (section 13).

## 7. Store listing: text

| Field | Limit | Tips |
|---|---|---|
| App name | 30 characters | Name plus a hint of what it is ("TrekUI Launcher"). No "best", "free", prices or emoji. |
| Short description | 80 characters | One line saying what it does and why it's different. It shows on search results. |
| Full description | 4000 characters | Plain text with short sections in capitals. Mention key features early. No keyword stuffing, no testimonials you can't back up, no other apps' trademarks. |
| Release notes ("What's new") | 500 characters per language | What changed for the user, not commit messages. |

**Where to keep the text:**
- Keep all text in the repo: `fastlane/metadata/<app>/android/en-US/title.txt`, `short_description.txt`,
  `full_description.txt` and `changelogs/<versionCode>.txt`.
- One generated document ([STORE_LISTINGS.md](STORE_LISTINGS.md)) then shows everything for review, and
  fastlane can upload it.
- Credit collaborators in the description and in the app itself (TrekUI: GunGreenEyes, who created it, and
  MindAttic LLC).

**Store settings:** category, tags, contact email, website and phone (optional).

## 8. Store listing: graphics

**Use PNG everywhere.** PNG works for every slot; JPEG works for most but loses detail on UI.

| Asset | Required | Size | Rules |
|---|---|---|---|
| App icon | Yes | **512 x 512** PNG, 32-bit, up to 1 MB | Full square; Play rounds the corners itself. No badges like "free". |
| Feature graphic | Yes | **1024 x 500** PNG (no transparency) or JPEG | Shown at the top of the listing and in features. Keep text away from the edges. |
| Phone screenshots | 2 to 8 | Each side 320 to 3840 px; long side at most **2x** the short side | Tall 20:9 phones exceed 2:1, so pad them (TrekUI pads to 1:1.95 with the app's black background). |
| 7-inch tablet screenshots | Needed to appear as tablet-ready | Same limits | Real tablet captures, e.g. a 1200 x 1920 emulator. |
| 10-inch tablet screenshots | Needed to appear as tablet-ready | Same limits | E.g. Pixel Tablet, 2560 x 1600. |
| Foldable screenshots | 3 to 8 recommended | Each side 960 to 3840 px | At least one **1:1** unfolded inner screen, one **4:3 landscape** inner screen and one **10:16 portrait** outer (folded) screen. Capture with the "Foldable" emulators. |
| Chromebook, TV, Wear, Auto | Only if you ship for them | See Play Console | |
| Promo video | Optional | YouTube URL | No ads or age restriction on the video. |

**Making screenshots:** the step-by-step method, with the pitfalls that spoiled the first release 52 runs, is
in [Taking Play Store screenshots on emulators](STORE_SCREENSHOTS_GUIDE.md).
- Capture them from real builds on emulators, never mock-ups that differ from the app.
- Use the production build, so no "Dev" labels or debug banners appear.
- Use demo mode for a clean status bar: 10:47, full battery, full signal.
- Use invented demo data, never real people's messages or numbers.
- TrekUI's scripts:
  - `scripts/capture/store-shots.ps1` boots each emulator, seeds demo data and opens each screen by intent.
  - `scripts/release/build-store-assets.py --fastlane` pads the captures to Play's ratios and files them
    under `fastlane/metadata/<app>/android/en-US/images/`.
- Check every image before uploading. Look for:
  - features that no longer exist;
  - old version numbers;
  - notifications covering the app.

## 9. App content: the policy forms

These are under Policy and programs > **App content**, also listed on the Dashboard's "Set up your app". Every
form must be complete before the first review.

| Form | What it asks | Notes |
|---|---|---|
| Privacy policy | URL | Public, app-specific. |
| Ads | Does the app show ads? | Answer truthfully. Ad SDKs are detected automatically. |
| App access | Can reviewers reach every feature? | If something needs a login, give test credentials. |
| Content rating | Questionnaire that produces IARC ratings | Answer truthfully. "Digital purchases" means buying things *inside* the app. A paid-up-front app with nothing sold inside answers No. |
| Target audience | Age groups | Choosing under-13 brings the Families policy and its extra rules. 18+ avoids them if the app isn't aimed at children. |
| Data safety | What data is collected or shared, why, and how it is protected | Must match the privacy policy and the app's real behaviour, including SDKs. "Collected" means it leaves the device. On-device-only processing isn't collection. |
| News, government, financial features, health, COVID-19 | Declarations | Usually "No" for utility apps. |
| Advertising ID | Does the app use it? | No if no ads or analytics SDK. |

## 10. Sensitive permissions and declarations

Some permissions need a declaration form, and sometimes a **video** showing the feature in use:

| Permission | When it is allowed | Declaration |
|---|---|---|
| SMS and call log (`READ_SMS`, `SEND_SMS`, `READ_CALL_LOG`, ...) | Only for the default SMS, phone or assistant handler, or a few listed exceptions | Form plus video. TrekUI Messages declares "Default SMS handler". TrekUI's launcher only reads the call log in develop builds. |
| Accessibility service (`BIND_ACCESSIBILITY_SERVICE`) | For accessibility tools, or a clear, disclosed feature | Form plus a **prominent-disclosure video** (required: the form will not save without the link). Describe exactly what the service does and that it reads nothing it doesn't need. See [below](#the-accessibility-disclosure-video). |
| `QUERY_ALL_PACKAGES` | Launchers, device search and similar | Declare the use case. |
| Background location | Only for core features that need it | Form plus video. Avoid if possible. |
| All files access, exact alarms, foreground service types | Specific uses only | Each has its own form. |

Make the in-app explanation match the declaration word for word, and ask for each permission only when the
feature is first used.

**Errors when you create the release.** A release that adds a permission needing a declaration stops at
Next with "This release includes permissions that haven't been declared." Each error links to the form to
fill in.

### The accessibility disclosure video

Any app whose manifest has an `AccessibilityService` (`BIND_ACCESSIBILITY_SERVICE`) and is not an
accessibility tool must fill in **App content > Accessibility services**. That form needs a link to a video
showing the prominent disclosure. Save stays greyed out until a link is entered, and the release cannot go
ahead until the form is saved. TrekUI Launcher's release 54 was held for this (TU-T16).

**What the video must show:**
1. The in-app disclosure: what the service does and what it does not do (TrekUI: it only locks the screen
   from a tile, element or gesture assigned to LOCK SCREEN, and reads no screen content).
2. The user agreeing to it.
3. The user turning the service on in Android's Accessibility settings, including Android's own "full
   control" dialog.
4. Ideally, the feature in use (TrekUI: LOCK SCREEN assigned to a gesture, which locks the screen).

**How:**
- Keep it **under 3 minutes**. Upload it to YouTube as **unlisted** (public also works), not made for kids,
  with no ads or age restriction.
- Record it from the **production** build, so it shows the version under review.
- TrekUI records it on the Pixel 7 emulator with `scripts/capture/a11y-disclosure-video.ps1`, which drives
  the whole flow by on-screen text. Its header has the recording commands.
  - Use the emulator's own recorder, `adb emu screenrecord start|stop`. `adb shell screenrecord` produces
    an empty file once the screen locks or sleeps.
  - Convert the `.webm` to MP4 with ffmpeg before uploading.
- On the form: tick **App functionality**, answer what the app's data-safety sheet says about sensitive
  data (TrekUI: No), paste the video link, tick the video acknowledgement and save. Then run the release
  check again.

### The SMS permissions video (TrekUI Messages)

TrekUI Messages declares **Default SMS handler** on **App content > Permissions declaration (SMS and Call
Log)**. The video is optional on that form, but it makes approval more likely. TU-T18 made one for v54,
`assets/video/trekui-messages-sms-disclosure-v54.mp4` (1:39, git-ignored like the other videos).

**What it shows:** Messages opening while it is not the default SMS app, with Android's own prompts
(contacts, notifications, phone, SMS) and the in-app notice "TrekUI Messages is not your default SMS app...";
SET DEFAULT and Android's "Set TrekUI Messages as your default SMS app?" dialog; then what the access is
for: a text arrives (notification and conversation list), the conversation opens and a reply is sent and
delivered.

**How:** `scripts/capture/sms-disclosure-video.ps1` on the Pixel 7 emulator, recorded with
`adb emu screenrecord` (its header has the commands). Run it with `-Reset` before starting the recorder: that
makes Google Messages the default again, clears TrekUI Messages and empties the SMS store (as root, which the
Google APIs emulator images allow). The incoming text is the emulator's own `adb emu sms send`. Upload to
YouTube as unlisted, like the accessibility video.

## 11. Large screens and foldables

Google grades apps against its [adaptive app quality guidelines](https://developer.android.com/docs/quality-guidelines/large-screen-app-quality).
Meeting Tier 2 and Tier 1 earns better placement and a large-screen badge (applied for through a form on that
page).

**Tier 3, the baseline:**
- **No letterboxing:** the app fills the window in every orientation, in split screen, and on the unfolded
  inner screen.
- **State survives:** scroll position, typed text and playback survive rotation, fold and unfold, and window
  resizing.
- **Chained changes work,** e.g. resize then rotate, or fold then rotate.
- **Multi-window:** the app is fully usable in split screen in every fold state, and keeps updating while
  another app has focus.
- **Input:** external keyboard, mouse or trackpad (click, scroll, select), and stylus all work.

**Android 16 and later:** for apps targeting API 36+, Android *ignores* `screenOrientation`,
`resizeableActivity="false"` and aspect-ratio limits on screens at least 600 dp wide. Design for every shape
from the start.

**Tier 1 (foldables):**
- Tabletop and book postures (Jetpack WindowManager `FoldingFeature`).
- Correct camera preview on both screens.
- Picture-in-picture.
- Several instances in separate windows.

**Testing:**
- Use the Pixel Fold, the "Foldable (1:1 inner display)" and "(4:3 inner display)" profiles, a 7-inch and a
  10-inch tablet, and a desktop window.
- Use split screen and rotation on each.
- On an emulator, fold with `adb emu fold` and unfold with `adb emu unfold`.

**TrekUI example:**
- Every activity is resizable with no orientation locks.
- Every activity handles size and fold changes in place.
- Sizing goes through `ScreenMetrics`.
- The instrumented scenarios run on Pixel Fold and Pixel Tablet emulators in CI.

## 12. Creating the release

1. **Create the app:** All apps > Create app, then name, language, app or game, free or paid, and the
   declarations.
2. **Finish App content** (section 9) and the **store listing** (sections 7 and 8).
3. **Set the price** (section 5).
4. **Choose the track** (section 6). Set its countries (usually all) and its testers.
5. **Create a release:**
   - Upload the `.aab`.
   - Check the package name and version code Play shows.
   - Name the release after the version.
   - Paste the notes in `<en-US> ... </en-US>` form.
6. **Fix errors** (they block); read the **warnings** (usually fine, such as a missing mapping file or
   unused permissions).
7. **Publishing overview > Send changes for review.**
   - Turn on **Managed publishing** if you want to choose the moment an approved change goes live.

The first upload of every app must be done by hand in Play Console. The Play Developer API can't create an
app's first release.

## 13. Review, production access and launch

- **Review times:** the first review of a new app often takes several days, and up to a week or more.
  Updates usually take hours to a couple of days. Plan for it.
- **Rejections** come by email and in the Inbox, with the policy and the screen in question. Fix the
  problem, upload a new version code, and appeal only if the reviewer was wrong.
- **Production access** (personal accounts): after the 14-day closed test, the Dashboard offers "Apply for
  production". Answer honestly:
  - who tested;
  - how you recruited them;
  - what feedback you got;
  - what you changed.
- **Staged rollout:**
  - Start production at 10 to 20%.
  - Watch crashes and ANRs in Android vitals for a day or two, then go to 100%.
  - You can halt a rollout; you can't take back installs already made.
- **Pre-launch report:** Play runs every release on real devices and reports crashes, accessibility and
  security issues. Read it before you go to production.

## 14. Automating releases after the first one

After the first manual upload, everything can come from CI:

1. **Service account:**
   - Google Cloud > a project > IAM > service account > JSON key.
   - Play Console > Users and permissions > invite the service account's email with release rights for the
     apps.
   - Store the JSON as a secret (TrekUI: `PLAY_SERVICE_ACCOUNT_JSON`).
2. **Upload:** fastlane `supply`, or the Gradle Play Publisher, uploads the bundle, notes and listing.
   - TrekUI's `.github/workflows/release.yml` does this for all four apps on the track you choose.
3. **One command:** TrekUI's `scripts/release/ship.sh --track internal` bumps the version, writes the notes,
   tags, pushes and starts the pipeline.
   - Production waits for a human approval (a GitHub environment with required reviewers).
4. **Keep the tests in the pipeline:** unit tests and an emulator matrix (phone, foldable, tablet, several
   API levels) gate every upload.

## 15. After launch

- **Android vitals:** crash rate and ANR rate. Google lowers the visibility of apps above its thresholds.
- **Reviews:** reply politely and fix what they point out. Replies are public.
- **Policy emails:** Google announces policy changes with deadlines (target API every August, new
  declarations). Each one goes on the ticket list straight away.
- **Yearly:** raise `targetSdk` before Google's August deadline, re-check Data safety, and renew the
  D-U-N-S and identity details if Google asks.
- **Keep the store text and screenshots current** whenever the UI changes. Out-of-date screenshots are a
  common reason for bad reviews.

## 16. Checklists

**Before creating a new app**
- [ ] Package name final (`com.mindattic.<product>.<app>`)
- [ ] Free or paid decided (paid if you might ever charge up front)
- [ ] Upload key created and backed up twice
- [ ] Privacy policy published at a public URL
- [ ] Target API current and `minSdk` at least 24; release build signed, minified, mapping kept

**Store listing**
- [ ] Name (≤30), short (≤80), full (≤4000) in `fastlane/metadata`; credits included
- [ ] Icon 512 x 512 PNG, feature graphic 1024 x 500 PNG
- [ ] Phone, 7-inch, 10-inch and foldable screenshots, PNG, from the production build, checked by eye
- [ ] Category, contact email, website

**App content**
- [ ] Privacy policy, ads, app access, content rating, target audience, data safety, other declarations
- [ ] Sensitive permission declarations (and videos) if any

**Release**
- [ ] Price set (or $0 sale planned for testers of a paid app)
- [ ] Payments profile done (paid apps)
- [ ] Closed track: all countries, testers (Google Group), feedback URL
- [ ] Bundle uploaded, version code checked, notes added, sent for review
- [ ] 12+ testers opted in; date noted; 14 days later apply for production
- [ ] Staged rollout, vitals watched, then 100%

## 17. Using Claude in Chrome for Play Console

**What it does well:**
- Play Console is mostly long forms, which suits Claude in Chrome.
- Give it one prompt with every answer, every text and the full path of every file. It types and clicks;
  you attach files and confirm the irreversible steps.
- TrekUI's prompt is generated for each release: [PLAY_CONSOLE_PROMPT.md](PLAY_CONSOLE_PROMPT.md), from
  `tools/make-play-docs.py`.

**Rules to put in every such prompt:**
- Never pay, accept terms, change account or payment settings, or delete anything without asking.
- Never "Make your app free".
- Stop and ask at any form, error or video request the prompt doesn't cover.
- Never send for review until you say "go".
- It can't attach files: it must name the exact path and wait.

**At the end,** have it produce a status table per app, so you know exactly what's left.
