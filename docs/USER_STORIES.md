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
| TU-T12 | 2026-12-13 | fix | closed | Develop CI red since v52: ktlintCheck/detekt failed on the TU-T10 bug-fix commit (line-anchored ktlint baselines shifted, 5 new ktlint and 7 new detekt findings), so the unit tests never ran (found by /tests) | testDevelopDebugUnitTest 643 passed |
| TU-T13 | 2026-12-13 | chore | closed | Release 53 (internal, no Play upload: the Play service account is not set up; signed bundles to dist/53 for the manual Play Console upload) | v53, release run 49193609920 green, dist/53 |
| TU-T14 | 2026-12-13 | fix | open | Play automatic protection needs minSdk 24+: raise minSdk 23 -> 24 for all four apps, drop the API 23 emulator, ship 54 | — |
