---
title: 'Remove explicit mentions of Lily from game text'
type: feature
ticket: '11'
created: '2026-12-24'
status: built
baseline_revision: 'cfaec47f1c7d78d717d99507ce42786a14aaac58'
route: oneshot
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [_bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, _bmad-output/epic-crystal-caverns/tickets/story-remove-explicit-mentions-of-lily-from-game-text.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-33, INV-3

**Problem:** Seven game texts and the window title name the heroine "Lily", so the player is cast as a named character, and a rename would mean hunting through text and settings.

**Approach:** Put the story's approved wording into the seven `strings.csv` values (the player becomes "you"; the title becomes הַמַּסָּע לְאֶרֶץ הַקֶּסֶם). Set `project.godot` `config/name` to "Journey to the Land of Magic". Godot names the `user://` folder after `config/name`, so on first launch `SaveManager` copies the save files from the sibling legacy folder `Lily's Magical Adventure/saves` into the new folder. It only copies when the new folder holds no slot file, and it never deletes or overwrites. A smoke-suite guard asserts that no `he` value contains לִילִי and that `config/name` has no "Lily"; a Phase 2 Story 1 check covers the copy.

</frozen-after-approval>

## Tasks & Acceptance

**Execution:**
- [x] `localization/strings.csv` -- Seven values from the story's Notes; rebuild with `--import` -- REQ-33, REQ-33-F1, REQ-33-F4, INV-3.
- [x] `project.godot` -- `config/name="Journey to the Land of Magic"` -- REQ-33-F2.
- [x] `scripts/autoload/SaveManager.gd` -- `migrate_legacy_saves(from_dir, to_dir) -> int`, called from `_ready` when not headless, with `OS.get_user_data_dir().get_base_dir()` + the legacy name -- REQ-33-F3.
- [x] `tests/smoke_test.gd` -- Drop the לִילִי check on `INTRO_1`; add the no-name guard over every `he` value and over `config/name` -- REQ-33, REQ-33-F2.
- [x] `tests/phase2_story1_test.gd` -- The copy fills an empty target, leaves the source in place, and does nothing when the target already has a slot file -- REQ-33-F3.

**Acceptance Criteria:**
- REQ-33-F3: WHEN the legacy folder holds saves and the new one holds none, the title screen shall offer Continue on the first launch after the rename.
- REQ-33-F3: IF the new folder already holds a slot file, THEN the copy shall change nothing.

## Implementation Notes

Oneshot: seven string values, one setting, a ~20-line copy helper and test updates (about 70 lines).

- This differs from the story's Tech note (`use_custom_user_dir`): with that setting on, Godot puts the data straight under the OS data folder (`%APPDATA%\<name>`), not under `Godot\app_userdata\<name>`, so it would not find the existing saves either. The sibling-folder copy works on every platform and keeps REQ-33-F3.
- Strings written by script from the story's Notes; none of the `he` values names Lily any more. `MAP_CURRENT_MARKER` stays a prefix in `PauseMenu` ("אַתְּ כָּאן: <room>").
- The smoke test's `INTRO_1` check now looks for שָׁלוֹם instead of the name.
- All eight headless suites print their OK lines. A real windowed launch copied the three saves into `app_userdata/Journey to the Land of Magic/saves` byte for byte, leaving the legacy folder in place.

## Verification

**Commands** (`G = C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe`):
- `G --headless --path . --import` -- expected: exit 0
- `G --headless --path . --script res://tests/<suite>.gd` for all eight suites -- expected: each prints its OK line.

**Manual checks:**
- Launch the game: the window bar reads "Journey to the Land of Magic", the title reads הַמַּסָּע לְאֶרֶץ הַקֶּסֶם, and Continue loads the existing save. Read the intro, the Unicorn's thanks, both clue popups, the map marker and the Flower Pier sign.
- Review patches: the `project.godot` header comment keeps its old wording (story boundary: comments stay); the copy also carries `<slot>.json.bak`, which `read_slot_data` restores, and treats one in the target as "already has saves"; the test fixtures check for a null file.

## Review Triage Log

### Pass 1 (quick lens): 0 high, 0 medium, 3 low, 2 false, 0 maybe-false; 1 deferred

| # | Finding | Verdict | Route | Evidence / action |
|---|---------|---------|-------|-------------------|
| 1 | `project.godot` header comment changed, against the story's "comments stay" boundary | low | patch | Confirmed. Reverted the comment; only `config/name` changes. |
| 2 | The story's Tech note names `use_custom_user_dir`, not the built sibling-folder copy | low | defer | Real, but the fix is a story-file edit; logged in `deferred-work.md`. The plan explains why the setting would not find the old saves. |
| 3 | A slot that exists only as `.json.bak` is not copied | low | patch | Confirmed: `read_slot_data` restores a lone `.bak`. The copy now carries `.bak` files and counts them as existing saves in the target; the test covers it. |
| 4 | Test fixture writes don't check for a null `FileAccess` | low | patch | Confirmed. Guarded, with a `_check` on the fixtures. |
| 5 | REQ-33-F3's Continue offer has no automated check | false | reject | The story's Verification marks REQ-33-F3 as a manual run, which was done (all three real saves copied byte for byte); the helper has an automated check. |
| 6 | `strings.he.translation` not verified against the CSV | false | reject | Loaded the compiled file headless: `GAME_TITLE`, `MAP_CURRENT_MARKER` and `INTRO_1` return the new text. |

## Follow-up (2026-12-24)

- At the user's request the save copy (`SaveManager.migrate_legacy_saves`) and its test were removed: the user's saves already sit in the new `Journey to the Land of Magic` folder, so REQ-33-F3 holds without it. The matching deferred-work note was dropped too.
