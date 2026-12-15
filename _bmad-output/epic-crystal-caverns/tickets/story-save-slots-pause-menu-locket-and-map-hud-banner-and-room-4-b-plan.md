---
title: 'Save slots, Pause Menu Locket and Map, HUD banner, and Room 4 boss pan'
type: feature
ticket: '1'
created: '2026-12-15'
status: built
baseline_revision: '4ede560a8fc32b5e5400a2032a08f38992c8f340'
route: full
route_source: auto
review: quick
review_source: pinned
lenses_ran: [quick]
risk: medium
context:
  - _bmad-output/project-roadmap.md
  - _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-01, REQ-01-F1, REQ-02, REQ-02-F1, REQ-03, REQ-03-F1, REQ-04, REQ-05, REQ-06, REQ-06-F1, INV-1, INV-2, INV-3, INV-4, INV-5

**Problem:** Progression resets on restart, `locket_map` has no Pause Menu or visited-room map, mid-air Reset Chime (`ר`) can recall blocks underfoot, room banners scroll off-screen in wide rooms, and Room 4's Unicorn and Wizard's Hat start off-screen without an intro reveal.

**Approach:** Add JSON persistence (`SaveManager` autoload for `autosave`, `slot_1`, `slot_2`), a vocalized Hebrew `TitleOverlay`, an `Esc`/`M`/`Tab` `PauseMenu` (3-slot Memory Locket, `RoomGraph` visited-room map without chest hints, manual save/load), grounded-only `reset_chime`, a shared screen-space `RoomHud`, and a frozen-hazard `RoomBase.play_camera_pan()` helper applied to Room 4's first-entry reveal.

## Boundaries & Constraints

**Always:**
- `INV-1` (Combat-free safety): Exclude enemy HP, player health bars, and Game Over screens.
- `INV-2` (Five-button input ceiling): Keep custom `InputMap` strictly to the existing 9 actions (`move_*`, `jump`, `interact`, `dash`, `reset_chime`, `locket_map`); use built-in `ui_cancel` (`Esc`) and `locket_map` (`M`/`Tab`) for `PauseMenu`.
- `INV-3` (Vocalized Hebrew RTL): Render every player-facing string from `localization/strings.csv` in vocalized Hebrew (`he`) with RTL layout (`LAYOUT_DIRECTION_LOCALE`).
- `INV-4` (Softlock-free kinematic blocks): Preserve open exits and grounded Reset Chime / Star-Ride behavior.
- `INV-5` (Unified pixel-art attribution): Match `16x16` style scale and log any new visual/audio asset in `CREDITS.md`.

**Never:**
- Unopened treasure-chest icons on `PauseMenu`'s World Map (deferred to Phase 3's Pearl Treasure Compass; keep `has_treasure_compass = false`).
- Separate indoor Hub Cottage scene, a sixth gameplay action button, or mid-fight cutscenes/text in Room 4.
- Light-beam/mirror mechanics or Crystal Caverns rooms (covered by Story 2, ref `2`), Pegasus Flight/Pink Clouds (Story 3, ref `3`), or Star-Ride Prism Vault (Story 4, ref `4`).
- Alterations to Phase 1 room puzzle solutions.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|---------------|----------------------------|----------------|
| REQ-01 | Auto-save & manual slot round-trip | Unlock outfit, lock switch, shatter wall, save `slot_1`, reload | `autosave` & `slot_1` restore room, spawn, outfit, clues, abilities, switches, walls, visited rooms, cutscenes | Ensure `user://saves/` dir created automatically |
| REQ-01-F1 | Corrupt or missing save load | Write invalid JSON or unknown `version` to `slot_2.json`, load `slot_2` | Load returns false; active `GameState` remains intact; UI shows vocalized Hebrew error notice | Never crash; log warning and keep current session |
| REQ-02 | Title Continue / Load Slot / New Game | Launch with existing `autosave` and `slot_1` | Continue loads newest valid save at its room+spawn; Load Slot loads chosen slot; New Game resets to Room 1 | Disable Continue/slot load buttons when no valid save exists |
| REQ-02-F1 | New Game overwrite guard | Choose New Game while `autosave` exists -> Cancel, then Confirm | Prompt asks vocalized Hebrew confirmation; Cancel preserves `autosave`; Confirm clears state and starts Room 1 | Cancel returns cleanly to Title actions |
| REQ-03 | PauseMenu Locket, Map & Save/Load | Press `Esc` or `M`/`Tab` after visiting Rooms 1–4 and collecting Clue #1 | Shows 3-slot Memory Locket (Clue #1 + 2 empty), visited Glade rooms (`room_1`–`room_6`) with current marker, 0 chest icons, save/load buttons | Close cleanly on `Esc`, `M`/`Tab`, or Resume |
| REQ-03-F1 | Modal hazard freeze | Open `PauseMenu` or `TitleOverlay` in active zap room (`Room4`) | Player movement disabled; `WizardHat` and `MagicZap` freeze via `Player.is_frozen_in_tree()` | Restores input only when all modals close |
| REQ-04 | Grounded-only Reset Chime | Displace unpinned `StarBlock`; press `ר` mid-air, then grounded | Mid-air `ר` ignored (block stays displaced); grounded `ר` resets block (and Star-Rides if standing on it) | Ignore while `DIZZY_POOF` or `!input_enabled` |
| REQ-05 | Screen-space top HUD banner | Walk left-to-right across `Room2`, `Room3`, `Room5`, `Room6`; open modal | Banner stays pinned inside `480x270` viewport via `RoomHud`, updates dynamically (Room 3 hides on `room_3:moon_1`), hides during modals | Empty `banner_key` hides `RoomHud` |
| REQ-06 | Room 4 first-entry boss pan | First entry into `Room4` with 0 switches locked | Freezes `WizardHat` zaps, pans camera to `WizardHat` & `UnicornCage` with zero text, returns to Lily, marks `"room_4:intro"` seen | Clamp pan to `camera_bounds`; cancel cleanly on room exit or rescue |
| REQ-06-F1 | Room 4 repeat-entry / mid-progress | Re-enter `Room4` or load save with `room_4:intro` seen or any Room 4 button locked | Skips intro pan immediately; player has normal control | None |

</frozen-after-approval>

## Code Map

- `project.godot` -- Register `SaveManager` autoload (`L13-16`); do NOT add non-`ui_*` input actions (strict 9-action check in `smoke_test.gd:43-55`).
- `scripts/autoload/GameState.gd` -- Extend with `visited_rooms`, `current_room_path`, `current_spawn_name`, `seen_cutscenes`, `has_treasure_compass`, `KNOWN_ABILITIES` (`"pegasus_flight"`), `has_pegasus_flight`, `to_save_dict()`/`from_save_dict()`, `mark_room_visited()`, `mark_cutscene_seen()`/`has_seen_cutscene()`, and update `reset_for_tests()`.
- `scripts/autoload/SaveManager.gd` (new) -- JSON persistence (`version: 1`) under configurable `saves_dir` (default `user://saves/`) for `autosave`, `slot_1`, `slot_2`; atomic write, schema validation, metadata listing, newest-slot lookup, auto-save signal hooks.
- `scripts/world/RoomGraph.gd` (new) -- Static room metadata (`room_id`, `scene_path`, `biome`, `title_key`, `map_pos`, `connections`) for `room_1`..`room_6` (and Phase 2 cavern stubs ready for S2).
- `scripts/world/World.gd` & `scenes/world/World.tscn` -- Add `RoomHud` (layer 5), `PauseMenu` (layer 15), `TitleOverlay` (layer 20); wire `Esc`/`locket_map` toggle, auto-save on `load_room()` after title dismissal, `RoomHud` refresh/visibility, and `_unlock_player_input()` gating. Gate auto-open of `TitleOverlay` in headless (`show_title_on_ready`) so Phase 1 tests boot directly into `Room1`.
- `scripts/world/RoomBase.gd` -- Add `p.is_on_floor()` to `_unhandled_input` (`L68-78`); add `@export var banner_key: String = ""` + `get_active_banner_key()` + `banner_changed` signal; add `play_camera_pan(waypoints, on_complete)` & `cancel_camera_pan()` using `player.camera.offset` clamped to `camera_bounds`.
- `scenes/ui/RoomHud.tscn` & `scripts/ui/RoomHud.gd` (new) -- Screen-space `CanvasLayer` (layer 5) matching existing purple/gold `StyleBoxFlat` banner style (`Room2`/`Room5` convention).
- `scenes/ui/TitleOverlay.tscn` & `scripts/ui/TitleOverlay.gd` (new) -- Full-screen RTL overlay (layer 20): title, Continue, Load Slot (`autosave`/`slot_1`/`slot_2`), New Game + overwrite confirmation, corrupt-save Hebrew notice.
- `scenes/ui/PauseMenu.tscn` & `scripts/ui/PauseMenu.gd` (new) -- RTL overlay (layer 15): 3-slot Memory Locket (reuses `sunflower_necklace.png`), color-coded `RoomGraph` visited-room map (0 chest icons), Save/Load slot buttons, Resume, Hebrew status/error notice.
- `scenes/world/Room2.tscn`, `Room3.tscn`, `Room5.tscn`, `Room6.tscn` & `scripts/world/Room2.gd`, `Room3.gd`, `Room5.gd`, `Room6.gd` -- Migrate world-space `HintRoot`/`BannerRoot` to `RoomBase.banner_key` / `get_active_banner_key()` (keep Room 3 dynamic hide on `room_3:moon_1`).
- `scripts/world/Room4.gd` -- Trigger `play_camera_pan()` in `on_room_entered()` when first entry (`not GameState.has_seen_cutscene("room_4", "intro")`, no Room 4 switches locked, `not _rescued`); cancel active pan on `_trigger_unicorn_rescue()`.
- `localization/strings.csv` -- Add vocalized Hebrew (`he`) keys for Title, Pause Menu, Locket, Map room names, Save/Load notices, and errors; re-import via Godot `--import`.
- `tests/story2_test.gd`, `tests/story4_test.gd` -- Update legacy `hint_root`/`banner_label` checks (`story2_test.gd:100,106,311,416`; `story4_test.gd:231`) to assert against `world.room_hud`.
- `tests/phase2_story1_test.gd` (new) -- Headless integration test covering `REQ-01`..`REQ-06` and `-F1` edge cases.

## Tasks & Acceptance

**Execution:**
- [x] `scripts/autoload/GameState.gd` -- Add Phase 2 persistence fields (`visited_rooms`, `current_room_path`, `current_spawn_name`, `seen_cutscenes`, `has_treasure_compass`, `pegasus_flight`), helpers, `to_save_dict()`/`from_save_dict()`, and sync `reset_for_tests()` -- Establishes single source of truth for `SaveManager` and `PauseMenu`.
- [x] `scripts/autoload/SaveManager.gd`, `project.godot` -- Create `SaveManager` autoload handling `autosave`, `slot_1`, `slot_2` JSON v1 persistence, corrupt-file rejection, metadata/newest-slot queries, and auto-save on `GameState` signals -- Satisfies `REQ-01` & `REQ-01-F1`.
- [x] `scripts/world/RoomGraph.gd` -- Define static Sunlit Glade (`room_1`–`room_6`) room metadata (biome, map coords, connections, title keys) -- Drives `PauseMenu` visited-room map cleanly for S1 and scales to S2–S4.
- [x] `localization/strings.csv` -- Add all vocalized Hebrew Nikud keys for Title, Pause Menu, Memory Locket, World Map, Save/Load slots, and error/confirmation notices, then run Godot `--import` -- Satisfies `INV-3`.
- [x] `scenes/ui/RoomHud.tscn`, `scripts/ui/RoomHud.gd`, `scripts/world/RoomBase.gd`, `scenes/world/Room2.tscn`, `Room3.tscn`, `Room5.tscn`, `Room6.tscn`, `scripts/world/Room2.gd`, `Room3.gd`, `Room5.gd`, `Room6.gd` -- Add grounded `p.is_on_floor()` check to `reset_chime`, build `RoomHud`, migrate Room 2/3/5/6 banners to `RoomHud`, and add `RoomBase.play_camera_pan()` / `cancel_camera_pan()` -- Satisfies `REQ-04`, `REQ-05`, and shared `REQ-06` helper.
- [x] `scripts/world/Room4.gd` -- Wire one-time frozen-hazard entry pan to `WizardHat` & `UnicornCage` (`REQ-06` & `REQ-06-F1`) with clean cancellation on rescue/exit -- Reveals boss arena without text walls.
- [x] `scenes/ui/TitleOverlay.tscn`, `scripts/ui/TitleOverlay.gd`, `scenes/ui/PauseMenu.tscn`, `scripts/ui/PauseMenu.gd`, `scenes/world/World.tscn`, `scripts/world/World.gd` -- Build `TitleOverlay` and `PauseMenu` (Locket, visited-room map, manual save/load), wire into `World` (`Esc`/`M`/`Tab`, overlay freeze, auto-save on room load, `RoomHud` hide during modals) -- Satisfies `REQ-02`, `REQ-02-F1`, `REQ-03`, `REQ-03-F1`.
- [x] `tests/story2_test.gd`, `tests/story4_test.gd`, `tests/phase2_story1_test.gd` -- Update migrated banner assertions in Phase 1 tests and add full headless test suite covering `REQ-01`–`REQ-06`, `-F1` fallbacks, and `INV-1`–`INV-5` -- Verifies no regressions and proves all Story 1 ACs.

**Acceptance Criteria:**
- REQ-01: WHEN progression changes or the player saves manually, `SaveManager` shall persist session state across `autosave` and two manual slots (`slot_1`, `slot_2`).
- REQ-01-F1: IF a save file is missing, unreadable, or has an invalid schema/version, THEN `SaveManager` shall reject the load without crashing, preserve active session state, and display a vocalized Hebrew notice.
- REQ-02: WHEN the player chooses Continue, Load Slot, or New Game, `TitleOverlay` shall restore the selected saved room/state or start a fresh Room 1 session.
- REQ-02-F1: IF `autosave` already exists when New Game is chosen, THEN `TitleOverlay` shall require vocalized Hebrew confirmation before resetting progression.
- REQ-03: WHEN the player opens `PauseMenu` via `Esc` or `M`/`Tab`, the UI shall display the 3-slot Memory Locket, color-coded visited-room map with current-room indicator and zero chest icons, and manual save/load controls.
- REQ-03-F1: WHILE `PauseMenu` or `TitleOverlay` is open, the game shall disable player movement and freeze active room hazards.
- REQ-04: IF Lily is airborne when Reset Chime (`ר`) is pressed, THEN `RoomBase` shall ignore the Reset Chime input.
- REQ-05: WHEN a room defines a top banner, `RoomHud` shall keep the vocalized Hebrew banner pinned inside the `480x270` viewport and hide while modal overlays are open.
- REQ-06: WHEN Lily first enters Room 4, `RoomBase.play_camera_pan()` shall freeze hazards and pan the camera to the Wizard's Hat and caged Unicorn with zero text, then return to Lily.
- REQ-06-F1: IF Room 4's intro pan already played or any Room 4 switch is locked, THEN Room 4 shall skip the intro pan.

## Implementation Notes

## Plan Change Log

## Review Triage Log

| Finding | Verdict | Route | Evidence |
| --- | --- | --- | --- |
| `scripts/world/RoomBase.gd:122-124` — `play_camera_pan()` subtracts `p.global_position` instead of clamped camera center | `high` | `patch` | Verified against `Player.tscn:61-66` and `Room4.tscn`: Godot clamps `Camera2D` to `camera_bounds` before adding `offset`, so subtracting `(44, 224)` instead of clamped center `(240, 135)` produces `offset = (452, -89)`, pushing `WizardHat` and `UnicornCage` (`y = 224`) off-screen (`REQ-06`). |
| `scripts/ui/PauseMenu.gd:80, 324-329` — `Tab` (`locket_map`) fails to close `PauseMenu` when a button has focus | `medium` | `patch` | Verified: `PauseMenu.open()` focuses `resume_button` while `locket_map` is handled in `_unhandled_input()`, so Godot's GUI focus traversal consumes `Tab` as `ui_focus_next` before `_unhandled_input()` runs (`REQ-03`). |
| `scripts/world/World.gd:167-188` & `scripts/player/Player.gd:218-314` — Player physics movement continues while `PauseMenu` or `TitleOverlay` is open | `high` | `patch` | Verified: `open_pause_menu()` and `open_title_overlay()` only disable `input_enabled`, leaving `Player._physics_process()` running gravity and `move_and_slide()` so Lily falls/slides while paused and falls infinitely behind `TitleOverlay` on launch (`REQ-03-F1`). |
| `scripts/world/RoomBase.gd:150-162` & `scripts/world/World.gd:175-187` — `_finish_camera_pan()` re-enables player input even if a modal overlay is open | `medium` | `patch` | Verified: `World.open_title_overlay()` does not cancel an active camera pan and `RoomBase._finish_camera_pan()` unconditionally sets `p.set_input_enabled(true)`, which unfreezes input and hazards if a pan ends while a modal is open (`REQ-03-F1`). |
| `scripts/ui/PauseMenu.gd:298-325` — Corrupt/bad-version save slots are labeled Empty (`SAVE_EMPTY`) in `PauseMenu` | `medium` | `patch` | Verified: `PauseMenu._rebuild_saves()` only branches on `valid` vs `else`, labeling corrupt/unsupported-version slots as `SAVE_EMPTY` instead of rendering `Loc.tr_safe(err_key)` like `TitleOverlay.gd` (`REQ-01-F1`). |

## Design Notes

- **Headless test compatibility for `TitleOverlay`:** `World.gd` exposes `@export var show_title_on_ready: bool = true` and skips auto-opening `TitleOverlay` when `DisplayServer.get_name() == "headless"` (so existing Phase 1 tests boot straight into `Room1`), while `phase2_story1_test.gd` explicitly invokes `world.open_title_overlay()` and uses an isolated temporary `SaveManager.saves_dir` (`user://test_saves_s1/`) so tests never touch real user saves.
- **No new sprite assets needed unless desired:** `PauseMenu`'s Memory Locket reuses `res://assets/sprites/sunflower_necklace.png` for Clue #1 and clean `StyleBoxFlat` / programmatic pixel-styled medallions for empty slots and visited-room map nodes (zero `CREDITS.md` violations; if any asset file is added under `assets/`, log it in `CREDITS.md`).
- **Camera pan clamping:** `RoomBase.play_camera_pan()` tweens `player.camera.offset` relative to `player.global_position`, clamping target center X/Y into `[camera_bounds.position + viewport/2, camera_bounds.end - viewport/2]` so the camera never drifts into empty margin; calling `cancel_camera_pan()` kills the tween and resets `camera.offset = Vector2.ZERO`.
- **Single-source banner consolidation:** Replacing per-room duplicated `HintRoot`/`BannerRoot` `Control` trees with `RoomHud` consolidates 4 duplicate banner implementations into one `CanvasLayer` while leaving world-anchored interact prompts (`StarShrineArch`, `DashPromptRoot`) untouched.

## Verification

**Commands:**
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import` -- expected: exit 0, `strings.he.translation` rebuilt cleanly
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/phase2_story1_test.gd` -- expected: exit 0, prints `PHASE2 STORY1 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd` -- expected: exit 0, prints `SMOKE OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story2_test.gd` -- expected: exit 0, prints `STORY2 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story3_test.gd` -- expected: exit 0, prints `STORY3 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story4_test.gd` -- expected: exit 0, prints `STORY4 OK`

**Manual checks:**
- Launch Godot normally: verify vocalized Hebrew `TitleOverlay` (Continue / Load Slot / New Game overwrite guard), `Esc` and `M`/`Tab` `PauseMenu` (RTL Locket + visited-room map + manual Save/Load), pinned top banners while walking across Rooms 2/3/5/6, grounded-only `ר`, and Room 4's silent first-entry boss camera pan.
