# Play launch status

Where the four TrekUI apps stand on Google Play, and what to do next. **As of 2026-12-13** (TU-T19). Update the
date and the table as things change. The how-to for each step is in [PLAY_STORE.md](PLAY_STORE.md),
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

1. **Submit Launcher, Keyboard and Lock Screen in Testers Community.** Each needs:
   - its opt-in link: the closed track's **Testers** tab → **Join on the web** → **Copy link**;
   - its Play link: `https://play.google.com/store/apps/details?id=com.mindattic.trekui.launcher`
     (`.keyboard`, `.lockscreen`).
2. **Ask Testers Community whether they handle paid apps.** Closed-test testers have to buy a paid app. The plan
   is a **$0 sale** (Monetize › App pricing › **Sales** › **Create sale**; see
   [MONETIZATION.md](MONETIZATION.md)). Start each app's sale when you submit it: a sale lasts at most 7 days
   and has to cover every tester's install.
3. **Wait to submit Messages until Google approves it.** SMS declarations often take longer than other reviews.
   Each app's 14 days start separately, so Messages simply runs later.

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
