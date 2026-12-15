---
title: 'Godot foundation, Hebrew Nikud UI, and Room 1 Dress-Up Mirror'
type: feature
ticket: '1'
created: '2026-12-09'
status: done
baseline_revision: 'NO_VCS'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran:
  - quick
  - blind-hunter
  - edge-case-hunter
  - verification-gap
  - intent-alignment
review_loop_iteration: 2
context:
  - _bmad-output/project-roadmap.md
  - _bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-01, REQ-01-F1, REQ-02, REQ-11, INV-1, INV-2, INV-3, INV-5

**Problem:** The repository has no Godot project yet; every later story needs the folder layout, `GameState` autoload, input map, collision layers, Hebrew localization pipeline, and a controllable Lily with the Dress-Up rig.

**Approach:** Initialize a Godot 4.7.2 GDScript project per the architecture seam contracts, then build Room 1 (lake/castle vista, intro dialogue, Dress-Up Mirror) on top of a `World` room switcher, a forgiving `Player`, and a `GameState`-driven 3-layer dress-up rig.

## Boundaries & Constraints

**Always:** `INV-1` no HP, health bars, or Game Over. `INV-2` only the 5 action names `jump`, `interact`, `dash`, `reset_chime`, `locket_map` plus `move_*`. `INV-3` every player-facing string is a `localization/strings.csv` key with vocalized `he` text; every `Control` root uses `LAYOUT_DIRECTION_LOCALE`. `INV-5` one `16x16` pixel-art style, every asset logged in `CREDITS.md`. Follow arch `AD-1`, `AD-3`, `AD-4`, `AD-5` and seam contracts 1–5 exactly (names, layers, `GameState` members and signals).

**Decisions (2026-12-09 / 2026-12-10):**
- Assets: the agent downloads free candidates itself (network allowed): CC0 pixel-art packs on one 16x16 tile grid (Kenney / OpenGameArt preferred; the character may span more than one tile at the same pixel density) and Rubik (SIL OFL) from Google Fonts; the agent chooses the look and logs every file in `CREDITS.md`.
- Lily sprite: **Plucky Girl Adventuror [Animated]** by Disthron (after GrafxKid), CC0, from `https://opengameart.org/content/plucky-girl-adventuror-animated` (`Ye_Oldy_Girl_02_0.png`), with her default starter hair color swapped to soft pink (`#FF9ECB` main / `#D6689E` shadow) via `palette_swap.gdshader`.
- Godot: use `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe` (also `godot.cmd`) for headless import and smoke-test checks; final feel checks remain a manual run by the human.

**Never:** `en` strings (column stays empty); Star Blocks, Reset Chime behavior, Moon Buttons, Wizard Hat (story 2); Dash behavior, Cracked Wall, rewards, clue popup (story 3); save/load; C#/.NET; `RigidBody2D`.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| REQ-01 | Intro dialogue | Enter Room 1 | `DialogueBox` shows vocalized Hebrew RTL, Nikud unclipped; `interact` advances/closes | No error expected |
| REQ-01-F1 | Missing key | Dialogue requests key absent from CSV | Raw key text is shown | No crash, no blank box |
| REQ-02 | Coyote jump | `jump` pressed shortly after leaving a ledge | Player jumps | No error expected |
| REQ-02 | Jump buffer | `jump` pressed shortly before landing | Player jumps on landing | No error expected |
| REQ-11 | Mirror use | `interact` tapped inside mirror area | `DressUpPanel` opens; changing color/head/trail updates `GameState.equipped_outfit` and Lily live | Locked/unknown IDs ignored |
| INV-2 | Reserved actions | `dash`, `reset_chime`, `locket_map` pressed | Nothing happens in story 1 | No error expected |

</frozen-after-approval>

## Code Map

Greenfield (verified 2026-12-09): no `project.godot`, scripts, scenes, assets, or `CREDITS.md`; no git repository. Root holds only BMad tooling (`.agents/`, `.claude/`, `_bmad/`, `_bmad-output/`, `node_modules/`, `package.json`) — do not touch these. All new files follow arch seam contract 1 layout. Godot 4.7.2 lives at `C:/Tools/Godot/` (`godot.cmd` wraps the console exe; not on the agent shell's PATH, so call the exe by full path).

## Tasks & Acceptance

**Execution:**
- [x] `CREDITS.md`, `assets/sprites/`, `assets/fonts/` -- log the chosen character sprite, glade tileset, crown/accessory sprite, and Hebrew font (URL, author, license) -- `INV-5`
- [x] `project.godot` -- name, main scene `World.tscn`, `gl_compatibility`, `480x270` viewport, `canvas_items` stretch, Nearest filter, `GameState` autoload, InputMap (seam 3), 2D layer names (seam 4), `locale/test="he"`, translation `strings.he.translation`, default theme font -- `AD-1/3/5`
- [x] `localization/strings.csv` -- `keys,he,en` with Room 1 intro lines and Dress-Up panel labels in vocalized Hebrew -- `INV-3`
- [x] `scripts/autoload/GameState.gd` -- all seam-2 members with defaults, 4 signals, `set_equipped(slot, id)` emitting `outfit_changed`; starter `unlocked_outfits` -- single source of truth
- [x] `scripts/ui/Loc.gd` (static helper) -- `tr_safe(key)` returns `tr(key)` or raw key -- `REQ-01-F1`
- [x] `scenes/world/World.tscn` + `scripts/world/World.gd`, `scripts/world/RoomBase.gd`, `scripts/world/RoomExit.gd`, `scenes/objects/RoomExit.tscn` -- load one room, spawn Player at named `Spawns/` marker, handle `transition_requested` -- seam 5 for story 2
- [x] `scenes/player/Player.tscn` + `scripts/player/Player.gd` -- `CharacterBody2D` (layer 2, mask 1/3/6/7), IdleRun/Jump states, coyote time + jump buffer as exported constants, `Camera2D` -- `REQ-02`
- [x] `scripts/player/DressUpController.gd` + `shaders/palette_swap.gdshader` -- apply `equipped_outfit` to shader uniforms, `HeadSocket`/`BackSocket` sprites, `SparkleTrail` preset on `_ready()` and `outfit_changed` -- `AD-4`
- [x] `scenes/ui/DialogueBox.tscn` + `scripts/ui/DialogueBox.gd` -- `CanvasLayer` box showing a key sequence via `Loc.tr_safe`, RTL, Hebrew font at native resolution -- `REQ-01`, `AD-3`
- [x] `scenes/objects/DressUpMirror.tscn` + `scripts/objects/DressUpMirror.gd`, `scenes/ui/DressUpPanel.tscn` + `scripts/ui/DressUpPanel.gd` -- `Area2D` (layer 4) opening a panel listing unlocked options per slot; player input frozen while open -- `REQ-11`
- [x] `scenes/world/Room1.tscn` -- `TileMapLayer` floor/ledges (layer 1, one-way layer 7), parallax lake+castle vista, mirror, intro dialogue trigger, `Spawns/start` -- Room 1
- [x] `tests/smoke_test.gd` -- headless `SceneTree` script: exactly the seam-3 actions exist; `Loc.tr_safe("MISSING_KEY")` returns `"MISSING_KEY"`; a `he` key returns Hebrew; `GameState.set_equipped` emits `outfit_changed`; `World.tscn` instantiates with Room1 and Player; prints `SMOKE OK` -- I/O matrix edge cases

**Acceptance Criteria:**
- REQ-01: WHEN any dialogue or panel opens, the UI shall render Hebrew right-to-left with all Nikud marks fully visible at 1080p.
- REQ-11: WHEN Lily moves after a dress-up change, the new color, head accessory, and trail shall persist on her while running and jumping.
- INV-1: The project shall contain no health, damage, or game-over code or UI.
- INV-5: WHERE any asset file exists under `assets/`, `CREDITS.md` shall list its source, author, and license.

## Design Notes

- Starter `unlocked_outfits`: `palette_pink` (default), `palette_lavender`, `palette_gold`, `palette_turquoise`, `head_none`, `crown_gold`, `back_none`, `trail_none`, `trail_stars`. Default `equipped_outfit` = pink/none/none/none. `back_id` slot exists but has no options until later stories.
- Palette shader: replace source hair ramp (`#C77029` main, `#914B33` shadow) and tunic blues (`#3E9ADA`/`#429AD7` main, `#4665C8`/`#495EC5` shadow) on `Ye_Oldy_Girl_02_0.png` (keying out `#F551FF` background) with target colors from `const PALETTES` in `DressUpController`. Default `palette_pink` uses `#FF9ECB` / `#D6689E` for Lily's hair.
- Viewport is 480x270 with `canvas_items` stretch, so the UI also scales; keep Hebrew legible by using a `FontFile` (Rubik) at ≥ 16 px base size with MSDF or oversampling enabled, verified in the Nikud spike.
- Hebrew UI copy uses gender-neutral labels (e.g., `מַרְאַת הַקְּסָמִים (E)`, `סִיוּם`, `הֶמְשֵׁךְ (E)`) with vocalized Nikud for Room 1 intro dialogue and Dress-Up Mirror categories/options.

## Verification

**Commands:**
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import` -- expected: exit 0, no script parse errors
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd` -- expected: prints `SMOKE OK`, exit 0

**Manual checks (if no CLI):**
- Godot 4.7.2 run of `World.tscn`: walk/jump with coyote + buffer; intro dialogue in Hebrew with crisp Nikud; temporarily request `MISSING_KEY` and see the raw key; mirror swaps color, crown, and trail live.
- `project.godot` and `CREDITS.md` inspection against the ticket's INV-5 / AD-1 / AD-3 / AD-5 row.

## Review Triage Log

| Lens | Location | Claim | Verdict | Route | Evidence |
| --- | --- | --- | --- | --- | --- |
| quick | `scenes/ui/DressUpPanel.tscn`, `scripts/ui/DressUpPanel.gd` | Panel overflows 270 px viewport and renders empty `back_id` slot | high | patch | Verified: `Panel` has 246 px height without `ScrollContainer` and `GameState.get_unlocked_for_slot("back_id")` returns `["back_none"]`, rendering 4 rows that exceed 246 px. |
| quick | `scripts/world/Room1.gd` | Cross-room `_intro_played` state stored locally as a room `static var` (`AD-1`, Seam 2) | medium | patch | Verified: `Room1.gd:18` uses `static var _intro_played` instead of storing cross-room session state in `GameState`. |
| quick | `scripts/world/World.gd`, `DialogueBox.gd`, `DressUpPanel.gd`, `Player.gd` | Closing an overlay with `Space` triggers an unintended jump on the same frame | medium | patch | Verified: `Space` is both `jump` and `ui_accept`; synchronous `set_input_enabled(true)` lets `Player._physics_process` read `is_action_just_pressed("jump")` on the same frame. |
| quick | `scripts/ui/DressUpPanel.gd` | Reopening panel duplicates slot rows for 1 frame before `queue_free()` runs | low | patch | Verified: `_rebuild_options()` calls `child.queue_free()` without `slots_container.remove_child(child)` before adding new rows. |
| quick | `scenes/objects/DressUpMirror.tscn`, `scenes/world/Room1.tscn` | Fractional sprite scales (`0.5`, `0.75`, `1.5`, `2.5`) break integer pixel density (`INV-5`) | medium | patch | Verified: `TopGem`, `SkyBackdrop`, `SpireCap`, and `LakeBand` use non-integer scales against the 1x pixel-art grid. |

## Code Review

### 2026-12-10

**Code review complete.** 0 `decision-needed`, 11 `patch`, 0 `defer`, 9 rejected.

- [x] [Review][Patch] Missing runtime/fallback Hebrew locale (`locale/fallback="he"` + `TranslationServer.set_locale("he")`) [project.godot:101]
- [x] [Review][Patch] `World.load_room()` frees current room before validating target scene and leaves overlays open [scripts/world/World.gd:26]
- [x] [Review][Patch] `DressUpPanel` button wiring, unequipping (`head_none`/`trail_none`), and `interact` close untested (`REQ-11`) [tests/smoke_test.gd:169]
- [x] [Review][Patch] `REQ-02` horizontal movement, facing/accessory `flip_h`, and short-hop `jump_cut_multiplier` untested [tests/smoke_test.gd:201]
- [x] [Review][Patch] Room re-entry persistence for `TreasureChest` and `Room1` intro untested [tests/smoke_test.gd:98]
- [x] [Review][Patch] `INV-3` translation coverage for `INTRO_2`..`INTRO_6`, prompts, slot headers, and `OUTFIT_*` keys untested [tests/smoke_test.gd:58]
- [x] [Review][Patch] `DressUpController._apply_trail()` rebuilds and resets active particles on unrelated outfit swaps [scripts/player/DressUpController.gd:92]
- [x] [Review][Patch] 1-frame input window on Room 1 entry before deferred intro dialogue [scripts/world/Room1.gd:26]
- [x] [Review][Patch] `World.show_dialogue()` does not close an open `DressUpPanel` [scripts/world/World.gd:59]
- [x] [Review][Patch] `DressUpPanel` `SlotsScroll` missing `follow_focus = true` [scenes/ui/DressUpPanel.tscn:76]
- [x] [Review][Patch] Minor polish: grass seam under Room 1 border walls `(0,14)`/`(39,14)`, `snap_2d_transforms_to_pixel`, `TreasureChest` exported `reward_texture` & unknown-ID warning, and `RoomExit` `input_enabled` guard [scripts/world/Room1.gd:51]

#### Rejected
- R8 (`false`): `interact` binding `E` / `Shift` is explicitly mandated by Seam Contract 3 and Roadmap Section 3.
- R13 (`false`): `GameState.reset()` and `outfit_unlocked` are outside Seam Contract 2 with no Story 1 consumer.
- R14 (`false`): Empty `en` column in `strings.csv` is required by Story 1 boundaries (`INV-3`); `load_steps` mismatch has no runtime impact in Godot 4.
- R20 (`low`): Two overlapping `RoomExit` triggers in one frame is rarely reachable and adds transition-state complexity.
- R22 (`false`): `spawns.get_node_or_null("") as Marker2D` evaluates to `null` and falls back cleanly to `default_spawn_name`.
- R24 (`low`): `TreasureChest.chest_id` defaults to `"room_1:crown_chest"`; extra empty-string branching is unnecessary complexity.
- R25 (`false`): `Player` is owned by `World` and persists across rooms; never freed while `TreasureChest` is active.
- R26 (`false`): Same as R25 — `Player` is never freed while `DressUpMirror` is active.
- R27 (`low`): `smoke_test.gd` already checks `gs != null` on line 67; extra null guards in test code add noise.

### 2026-12-10 (Pass 2)

**Code review complete.** 0 `decision-needed`, 10 `patch`, 0 `defer`, 10 rejected.

- [x] [Review][Patch] `DressUpPanel` covers Lily in Hebrew RTL (`Root` mirrors `Panel` anchor to left side) [scenes/ui/DressUpPanel.tscn:57]
- [x] [Review][Patch] Deferred `_unlock_player_input` race during `World.load_room()` overlay teardown [scripts/world/World.gd:38]
- [x] [Review][Patch] One-way ledge upward jump-through and landing untested (`REQ-02`) [tests/smoke_test.gd:155]
- [x] [Review][Patch] `DialogueBox.advance()` line progression and `UI_CONTINUE`/`UI_DONE` hint switching untested (`REQ-01`) [tests/smoke_test.gd:131]
- [x] [Review][Patch] `DressUpPanel` rendered Hebrew labels (`title_label`, `done_button`, option buttons) untested (`REQ-01`, `INV-3`) [tests/smoke_test.gd:200]
- [x] [Review][Patch] `Player` and interactable `input_enabled == false` freeze guards untested behaviorally [tests/smoke_test.gd:134]
- [x] [Review][Patch] `RoomExit` `transition_requested` signal and `RoomBase.get_room_exits()` untested [tests/smoke_test.gd:354]
- [x] [Review][Patch] `SparkleTrail` world-space particles persist across `Player.place_at()` teleports [scripts/player/Player.gd:70]
- [x] [Review][Patch] Buffered jump ignores early jump release before landing [scripts/player/Player.gd:93]
- [x] [Review][Patch] Rename used `_player` param in `Room1.on_room_entered()` and warn on missing spawn marker in `RoomBase.get_spawn_position()` [scripts/world/Room1.gd:26]

#### Rejected
- Freed `_player_inside` in `DressUpMirror`/`TreasureChest` (`false`): `Player` persists on `World` across rooms.
- Two `RoomExit` signals in one frame / `RoomExit._triggered` reset (`low`): rarely reachable in Story 1 and adds state complexity.
- Horizontal velocity drift on overlay open (`low`): `ground_friction = 1200` already stops Lily cleanly in ~0.09 s.
- Open upper room borders & OOB recovery (`low`): border walls exceed max jump height; OOB recovery belongs to Story 2.
- Procedural-only `TileSet` in editor (`low`): structural preference, not a runtime defect.
- `TreasureChest` default `chest_id` (`low`): explicitly overridden in `Room1.tscn`.
- `canvas_items` stretch & `Polygon2D` shapes (`false`): `canvas_items` is required by `AD-3`; `Polygon2D` prevents Hebrew RTL `ColorRect` mirroring.
- Missing binary `.translation` in text diff / empty `en` column / mouse-click DialogueBox / WASD UI focus (`false`): `.translation` is generated by `--import`; empty `en` is required by `INV-3`; `interact` is mandated by Seam Contract 3.
- Missing `GameState.reset()` / `_exit_tree()` signal disconnect (`false`): Godot 4 auto-disconnects on free; `reset()` is outside Seam Contract 2.

