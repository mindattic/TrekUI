---
codex: 1
project: TrekUI
code: TU
layer: stories
status: living
updated: 2026-12-13
---
<!-- GENERATED from MindAttic.Tickets/data/Tickets.db by `tickets db render`. Do not edit: this file is rewritten from the database; change stories and tickets with the tickets CLI. -->

# TrekUI — User Stories
> ✅ done (shipped & tested) · 🟡 partial · ⬜ planned. Every ✅ cites the test.

## Priority backlog
_Nothing recorded yet._

## Tickets
> Permanent log of every change and fix — this repo's ticket system. Rows are append-only: never
> delete or reword one; only move its Status (open → closed / wont-do) and fill in Ref. Status is
> a word, not a glyph, so tickets don't count toward the story index. Keep this section last.

| ID | Date | Type | Status | Summary | Ref |
|---|---|---|---|---|---|
| TU-T1 | 2026-12-13 | docs | closed | Start the permanent ticket log in the ticket database | — |
| TU-T2 | 2026-12-13 | feature | open | TrekUI moved to MindAttic and all four apps release-ready on Google Play: CI-tested signed build, dist bundles, store text and graphics (phone, tablets, foldable), Play Console prompt with Testers Community | — |
| TU-T3 | 2026-12-13 | chore | open | Where a non-epic ticket filed without a parent is seated and flagged, so none enters the plan unseated; move its children to where they really belong | — |
| TU-T4 | 2026-12-13 | chore | open | Where a non-epic ticket filed without a parent is seated and flagged, so none enters the plan unseated; move its children to where they really belong | — |
| TU-T5 | 2026-12-13 | fix | closed | Foldables: header title, PM, clock and tile captions fit a narrow two-pane header instead of wrapping mid-word or being cut | 6d60db5 |
| TU-T6 | 2026-12-13 | fix | closed | CI emulator jobs passed when the emulator went offline mid-run (16 of 30 tests); an incomplete run now fails and is retried | b3d0140; Develop 49168553317 green with the fixed script; v50 emulator matrix 49168410379: 11 devices 30/30 |
| TU-T7 | 2026-12-13 | feature | open | Play release under MindAttic works as one: wire its stories together and prove the feature's acceptance end to end | — |
| TU-T8 | 2026-12-13 | fix | closed | Launcher Play description claimed it only goes online for features you turn on; it now names the automatic daily sound-update check from mindattic.com | 86562bb |
| TU-T9 | 2026-12-13 | fix | closed | Sound update channel and site gallery move to mindattic.com/trekui/sfx/ and /trekui/gfx/ (the old gungreeneyes path 404s); manifest republished; v51 | 17a7661, v51; release 49171505531 green, 11 devices 30/30; sfx manifest + 38 files and gfx index 200 at mindattic.com/trekui/ |
| TU-T10 | 2026-12-13 | fix | closed | Full read of every source file before the production build; fix every real bug found (group notification reply sends SMS to last sender only, and the rest) | — |
| TU-T11 | 2026-12-13 | chore | closed | assets/: one layout for store screenshots (assets/store/<kind>/<app>/NN-name.png for all four apps incl. launcher and fold), device captures under assets/devices/, PNG only; generate missing launcher store sets and fold outer shot; scripts and README follow | 57ec5fe; 128 store screenshots (4 apps x 4 sections x 8) filed in fastlane/metadata |
| TU-T12 | 2026-12-13 | fix | closed | Develop CI red since v52: ktlintCheck/detekt failed on the TU-T10 bug-fix commit (line-anchored ktlint baselines shifted, 5 new ktlint and 7 new detekt findings), so the unit tests never ran (found by /tests) | testDevelopDebugUnitTest 643 passed |
| TU-T13 | 2026-12-13 | chore | closed | Release 53 (internal, no Play upload: the Play service account is not set up; signed bundles to dist/53 for the manual Play Console upload) | v53, release run 49193609920 green, dist/53 |
| TU-T14 | 2026-12-13 | fix | closed | Play automatic protection needs minSdk 24+: raise minSdk 23 -> 24 for all four apps, drop the API 23 emulator, ship 54 | v54, release run 49197425415 green (10 emulators from API 24), dist/54 minSdk 24 |
| TU-T15 | 2026-12-13 | docs | closed | docs/STORE_SCREENSHOTS_GUIDE.md: how to take the Play store screenshots on emulators (test one section first, device setup, demo mode and clock, waiting for a stable screen, checking, padding, the pitfalls from the v52 run); original of the MindAttic.Docs hub guide (MAD-T33) | 9446c29 |
| TU-T16 | 2026-12-13 | chore | closed | Record the prominent-disclosure video Play's Accessibility services declaration requires for v54 (BIND_ACCESSIBILITY_SERVICE): the in-app LOCK SCREEN disclosure, AGREE, turning TrekUI Screen Lock on, then locking | d2e871f; video https://www.youtube.com/watch?v=HDrik4-1do4 |
| TU-T17 | 2026-12-13 | docs | closed | Docs still said minSdk 23 / Android 6.0 after TU-T14 raised it to 24: BUILD, KOTLIN_PORT, PLATFORM_UPDATES, TESTING, LOCKSCREEN now say 24 and why (Play's automatic protection refuses a bundle below 24); the Play release guide gets the rule | 4d8cd4d |
| TU-T18 | 2026-12-13 | feature | closed | SMS prominent-disclosure video for TrekUI Messages (Play's SMS/Call Log permissions declaration), scripted like the v54 accessibility one | — |
| TU-T19 | 2026-12-13 | docs | closed | Document the Play launch status as of 2026-12-13 and the steps for 2026-12-14: Testers Community submissions, the \ sales, Messages waiting on review, the Jan 1 timeline, the Contacts declarations | — |
| TU-T20 | 2026-12-14 | docs | closed | LAUNCH_STATUS.md: all four apps in Testers Community since 2026-12-14, zero-price sales Dec 15 - Dec 28, the test log filled in | — |
| TU-T21 | 2026-12-14 | docs | closed | PLAY_PUBLISHING_RUNBOOK.md: the 13-14 Dec 2026 Play publishing session written up (steps, errors and fixes, declaration answers, sale and Testers Community), with account details left out since the repo is public | — |
| TU-T22 | 2026-12-20 | fix | closed | ship.ps1/ship.sh stop before tagging when the PLAY_SERVICE_ACCOUNT_JSON secret is missing (a Play upload without it failed only after the tag was pushed, release 52); skipped with -NoPlay/--no-play or when the secret list can't be read | e85ce0b |
