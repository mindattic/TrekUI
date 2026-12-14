# Play launch status

Where the four TrekUI apps stand on Google Play, and what to do next. **As of 2026-12-14** (TU-T19, TU-T20).
Update the date and the table as things change.

**Update 2026-12-14:** all four apps (Messages included: it was approved on 2026-12-13) are live on their closed
tracks and submitted to Testers Community ("Private Testing · Day 0/16", 2 credits left). Each has a
"Testers Community 54" sale at 0.00 in all 174 countries, **Dec 15 - Dec 28**: Play allows a sale to start
tomorrow at the earliest, run at most 14 days, and the next one only 30 days after it ends. The price goes back
to US$0.99 by itself when it ends. The Contacts declarations for Launcher and Messages were sent for review.
Testers opt in now (free, starts Google's 14-day clock once 12 are in) and install free from Dec 15; around
**Dec 28**, Apply for production. The sections below record the plan as it stood on 2026-12-13. The how-to for each step is in [PLAY_STORE.md](PLAY_STORE.md),
[PLAY_STORE_RELEASE_GUIDE.md](PLAY_STORE_RELEASE_GUIDE.md), [PLAY_CONSOLE_PROMPT.md](PLAY_CONSOLE_PROMPT.md) and
[MONETIZATION.md](MONETIZATION.md).

**In short:** Launcher, Keyboard and Lock Screen are approved and their closed tests can start on 2026-12-14.
Messages is still in Google's review. A production launch on **Jan 1 is the best case**, not a safe date.

## The apps

| | Launcher | Keyboard | Lock Screen | Messages |
|---|---|---|---|---|
| Package | `com.mindattic.trekui.launcher` | `com.mindattic.trekui.keyboard` | `com.mindattic.trekui.lockscreen` | `com.mindattic.trekui.messages` |
| Review | Approved, published 2026-12-13 | Approved, published 2026-12-13 | Approved, published 2026-12-13 | **Still in review** (SMS declaration) |
| Closed track | Active, release 54, 173 countries | Same | Same | Waiting on review |
| Testers group | Set | Set | Set | Set |
| Price | Paid, US$0.99 | Paid, US$0.99 | Paid, US$0.99 | Paid, US$0.99 |
| App content | Contacts declaration due **Jan 28** | Complete | Complete | Contacts declaration due **Jan 28** |

The testers group on all four tracks is `testers-community@googlegroups.com`, the address Testers Community's
own setup page gives.

## The account

- **Policy:** no app has a policy task; the developer identity is verified.
- **Testers Community:** 6 Starter credits, enough for all four apps.
- **Payments:** a 2026-12-10 email warned of "an urgent issue with your payments account". The payments profile
  showed no error on 2026-12-13 (bank account ending …788). If anything still shows on payments.google.com, fix
  it before starting the $0 sales.

## Tomorrow (2026-12-14)

1. **Ask Testers Community whether their testers can handle a paid app.** Closed-test testers normally have to
   buy it, which is why the plan uses a **$0 sale** (see [MONETIZATION.md](MONETIZATION.md)).
2. **For each of Launcher, Keyboard and Lock Screen:**
   1. Play Console: **Test and release → Testing → Closed testing → Closed testing - Alpha → Testers**. Copy the
      **Join on the web** link.
   2. Testers Community: **Submit App** with the app name, the package (`com.mindattic.trekui.launcher`,
      `.keyboard` or `.lockscreen`), the join link and
      `https://play.google.com/store/apps/details?id=<package>`. This uses 1 of the 6 credits.
   3. Play Console: **Monetize with Play → Products → App pricing → Sales → Create sale**. Name it
      "Testers Community 54", price 0, all countries, starting now, for the longest duration allowed (at most
      7 days). **Never use "Make your app free"**: a paid app made free can't be made paid again.
   4. Write down the date the test starts in [Test log](#test-log) below.
3. **Wait to submit Messages until Google approves it.** SMS declarations often take longer than other reviews.
   Each app's 14 days start separately, so Messages simply runs later.

## Over the next few days

- Watch for Google's email approving **TrekUI Messages**. When it arrives:
  - send its saved Contacts declaration (**Publishing overview → Send for review**);
  - submit Messages to Testers Community, with its own $0 sale, as in step 2 above.
- Optional: enrol in the **15% service fee** (Payments profile → **Manage account group**).

## During the 14 days

- Leave the testers group and the testers opted in, and don't remove anything from the tracks.
- If a sale ends before every tester has installed, create another one.

## Around 2026-12-28 (Messages later)

- On each app's **Dashboard**, click **Apply for production**. Testers Community gives draft answers for that
  form.
- Once access is granted, release to production. Google's reviews then decide whether Jan 1 holds: treat it as
  the best case, not a promise.

## Test log

| App | Testers Community submitted | $0 sale (start - end) | 14 days end | Applied for production | Production access |
|---|---|---|---|---|---|
| Launcher | 2026-12-14 | Dec 15 - Dec 28 | ~Dec 28 | | |
| Keyboard | 2026-12-14 | Dec 15 - Dec 28 | ~Dec 28 | | |
| Lock Screen | 2026-12-14 | Dec 15 - Dec 28 | ~Dec 28 | | |
| Messages | 2026-12-14 | Dec 15 - Dec 28 | ~Dec 28 | | |

## Timeline to production

| Step | Date (if testers start 2026-12-14) |
|---|---|
| 14-day closed test | ends about 2026-12-28 |
| **Apply for production**, per app | Google can take up to about 7 days to approve |
| Review of the production release | after that |
| Launch | **Jan 1 at best**; little or no slack, over the holidays. Messages later. |

## Contacts declaration (READ_CONTACTS), due Jan 28

Not needed until Jan 28, but quick to do now. Proposed answers (checked against the code: the launcher's dialer
reads contacts in `DialerView.kt`; Messages has no `INTERNET` permission):

- **Launcher**
  - Features: **Dialing or SMS sending**.
  - Why the contact picker isn't enough: "The built-in dialer matches typed digits against all contacts as the
    user types and shows names in recents. The system contact picker can only return one user-chosen contact,
    so it can't support live matching."
- **Messages**
  - Features: **Dialing or SMS sending**.
  - Why the contact picker isn't enough: "As the default SMS handler it shows the contact name next to every
    number in the conversation list and threads, and matches names when the user starts a new message. The
    picker can't supply names for incoming messages from arbitrary numbers. Contacts are read on the device
    only; the app has no internet permission."

## Smaller items

- **15% service fee:** enrol before sales start (Payments profile → **Manage account group**).
- **App sheets** still say version 51; the apps are at 54.
- **SMS declaration video** for Messages: `assets/video/trekui-messages-sms-disclosure-v54.mp4` (TU-T18), to
  upload to YouTube as unlisted. Title: "TrekUI Messages: Default SMS App and SMS Permissions (v54)".
