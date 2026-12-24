---
title: 'Pegasus speaks his own Cavern 4 intro and victory lines'
type: feature
ticket: '10'
created: '2026-12-24'
status: built
baseline_revision: '805d71fb2d734ebe6f03b24e9049b583fb7cce1d'
route: oneshot
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [_bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, _bmad-output/epic-crystal-caverns/tickets/story-pegasus-speaks-his-own-cavern-4-intro-and-victory-lines.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-32, INV-1, INV-3

**Problem:** Cavern 4's intro and victory pages are narrator lines that talk about "the Pegasus" and "Lily" in the third person, unlike the Unicorn who speaks for herself in Room 4, and the victory never thanks Lily or explains where Double Jump & Glide comes from.

**Approach:** Replace `CAVERN4_INTRO` and `CAVERN4_VICTORY` in `strings.csv` with the story's approved first-person Pegasus wording, add `CAVERN4_INTRO_2` and `CAVERN4_VICTORY_2`, and put the new keys into Cavern 4's `INTRO_KEYS` and `VICTORY_KEYS` (the victory order becomes victory, victory 2, clue line, popup, onward line). The Story 3 headless suite asserts the two-page intro, the four-step-plus-onward victory order, default colour on the new pages, and no victory pages on re-entry or reload. The new keys contain no `_CLUE_`, so they keep the default colour.

</frozen-after-approval>

## Tasks & Acceptance

**Execution:**
- [x] `localization/strings.csv` -- Replace the two values, add `CAVERN4_INTRO_2` and `CAVERN4_VICTORY_2` right after their first pages, exact Notes wording; rebuild with `--import` -- REQ-32-F1, F2, F4..F7, INV-3.
- [x] `scripts/world/Cavern4.gd` -- `INTRO_KEYS = [CAVERN4_INTRO, CAVERN4_INTRO_2]`, `VICTORY_KEYS = [CAVERN4_VICTORY, CAVERN4_VICTORY_2, PEGASUS_CLUE_1]` -- REQ-32, REQ-32-F3.
- [x] `tests/phase2_story3_test.gd` -- Add the new keys to the INV-3 list; intro checks both pages in order; victory block walks victory → victory 2 (both default colour, no clue yet) → clue line; REQ-28-F1 label moves to REQ-32; F9 checks on re-entry and reload -- REQ-32, REQ-32-F3, F8, F9.

**Acceptance Criteria:**
- REQ-32-F8: WHEN any of the four Pegasus pages shows, the dialogue text colour shall not equal `DialogueBox.CLUE_TEXT_COLOR`.
- INV-1: WHILE any of the four pages is open, Lily and the hazards shall stay frozen.

## Implementation Notes

Oneshot: the change is a string swap, two new keys, two constant arrays, and test updates (about 40 lines across three files); the dialogue, freeze and clue flow from Story 9 is reused unchanged.

- Strings written by script and compared byte-for-byte against the story's Notes wording (all four match). `--import` rebuilt `strings.he.translation`.
- Tests: the intro block now walks both pages (text, default colour, Lily frozen); the victory block walks `CAVERN4_VICTORY` and `CAVERN4_VICTORY_2` with colour, no-clue and `_check_frozen_while_reading` checks before the clue line; REQ-32-F9 checks join the reload and re-entry checks.
- All eight headless suites print their OK lines.
- Review patches: the intro pages now run `_check_frozen_while_reading` (hazards too, not only input); the reload check goes through a real `slot_2` save and load (headless saves live in `user://headless_saves/`, deleted after).

## Review Triage Log

### Pass 1 (quick lens): 0 high, 0 medium, 2 low, 1 false, 0 maybe-false

| # | Finding | Verdict | Route | Evidence / action |
|---|---------|---------|-------|-------------------|
| 1 | Intro pages check only `input_enabled`, not frozen hazards (INV-1) | low | patch | Confirmed. The loop now calls `_check_frozen_while_reading` on both intro pages. |
| 2 | The REQ-32-F9 "loads a save" check never loads a save | low | patch | Confirmed: it was only `load_room` on in-memory state. Now `save_slot("slot_2")` → `load_slot` → `delete_slot` before the reload. |
| 3 | The F9 reload check would pass if the victory replayed, because the pages open only after the pan | false | reject | A replayed victory starts with `play_camera_pan`, which sets `_camera_pan_active` at once. The neighbouring `is_camera_pan_active()` check is generic (any pan), so it would fail. Its label now says so. |

## Verification

**Commands** (`G = C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe`):
- `G --headless --path . --import` -- expected: exit 0
- `G --headless --path . --script res://tests/phase2_story3_test.gd` -- expected: `PHASE2 STORY3 OK`
- `G --headless --path . --script res://tests/<suite>.gd` for `smoke_test`, `story2_test`, `story3_test`, `story4_test`, `phase2_story1_test`, `phase2_story2_test`, `phase2_story4_test` -- expected: each prints its OK line.

**Manual checks:**
- The story's Verify paragraph: all four pages read in nikud, right to left, fit the box, in the default colour; only `PEGASUS_CLUE_1` is yellow.
