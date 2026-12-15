---
title: 'Live light-beam engine, Dash-flipped Crystal Mirrors, and Caverns 1-3'
type: feature
ticket: '2'
created: '2026-12-15'
status: built
baseline_revision: '0d4d2eb15c0cbab1e47c228c802a26682e49127c'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - _bmad-output/project-roadmap.md
  - _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-07, REQ-07-F1, REQ-08, REQ-08-F1, REQ-09, REQ-09-F1, REQ-10, REQ-10-F1, INV-1, INV-2, INV-3, INV-4, INV-5

**Problem:** Room 5's right boundary is sealed with a coming-soon sign, and the game lacks the live rainbow light-beam engine, Unicorn-Dash-flipped 45° `CrystalMirror`s, live `SunCrystal`/`SunDoor` circuits, and Crystal Caverns 1–3 needed to bridge Sunlit Glade to Pegasus's chamber.

**Approach:** Add Layer 8 (`light_device`), build the axis-aligned pass-through `LightEmitter` raycast engine (5-bounce cap), stationary Dash-flipped `CrystalMirror`s with bounce-stop, and non-entombing `SunCrystal`/`SunDoor` circuits; open Room 5 into `Cavern1`–`Cavern3` with a mid-cavern dress-up reward, high ceiling flight-tease chest, `RoomGraph` map entries, and `ר`-proof `StarBlock`/`MoonButton` light-gating.

## Boundaries & Constraints

**Always:**
- `INV-1` (Combat-free safety): Exclude enemy HP, player health bars, hazards that kill, and Game Over screens.
- `INV-2` (Five-button input ceiling): Keep custom `InputMap` strictly to the existing 9 actions (`move_*`, `jump`, `interact`, `dash`, `reset_chime`, `locket_map`); mirror flipping uses `dash` only.
- `INV-3` (Vocalized Hebrew RTL): Render every player-facing string from `localization/strings.csv` in vocalized Hebrew (`he`) with RTL layout.
- `INV-4` (Softlock-free kinematic blocks): Zero `RigidBody2D`; every `SunDoor`-gated zone in Caverns 1–3 guarantees a real-physics walkable exit path after grounded `ר` (`reset_chime`).
- `INV-5` (Unified pixel-art attribution): Match `16x16` pixel-art scale and log every new asset under `assets/` in `CREDITS.md`.

**Never:**
- Horizontal pushing or `ר`-resetting of `CrystalMirror`s; player (layer 2) or `one_way` ledge (layer 7) blocking of rainbow beams.
- Any `WizardHat` encounter or `Unicorn`/`Pegasus` spoilers on cavern signage in Caverns 1–3 (saved for Story 3, ref `3`).
- `Cavern4` Pegasus boss, `Double Jump & Glide`, or Pinkish Cloud Glade canopy (Story 3, ref `3`).
- Optional `Cavern6` Star-Ride Prism Vault arch in Cavern 3 (Story 4, ref `4`).

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|---------------|----------------------------|----------------|
| REQ-07 | Pass-through rainbow beam | Player walks/jumps through beam; vertical beam crosses `one_way` ledge; `StarBlock`/`CrackedWall`/`MoonWall`/closed `SunDoor` enters path | Beam passes unbroken through Lily (applying soft visual shimmer) and `one_way` ledges, stopping cleanly on solid blockers | Mask `165` (layers 1,3,6,8); zero physics collision with layer 2 or 7 |
| REQ-07-F1 | Five-bounce recursion cap | 4+ `CrystalMirror`s arranged in a closed reflection loop | `LightEmitter` terminates trace after 5 bounces (`MAX_BOUNCES = 5`) and draws 6 segments max | Never infinite-loops or freezes frame |
| REQ-08 | Unicorn-Dash mirror flip | Lily Unicorn-Dashes into fixed `CrystalMirror` on narrow ledge | Mirror toggles `angle_state` (`/` <-> `\`) once per dash, plays crystal chime + sparkle, and bounce-stops Lily (`velocity.x = 0`) without ledge overshoot | Track per-dash flip guard so one dash cannot double-toggle |
| REQ-08-F1 | Non-dash mirror immunity | Lily walks into `CrystalMirror` or presses `interact` (`ק`) | Mirror keeps its exact position and `angle_state` | `StaticBody2D` never shifts or listens to `interact` |
| REQ-09 | Live `SunCrystal` & `SunDoor` | Mirror routes beam onto `SunCrystal`, then mirror flips away | `SunCrystal` emits `lit_changed(true)` opening `SunDoor` immediately; unlighting emits `lit_changed(false)` and closes `SunDoor` | Multiple emitters lighting one crystal stay lit while >= 1 hits |
| REQ-09-F1 | Doorway overlap safety | Lily or `StarBlock` occupies open `SunDoor` threshold when beam cuts | `SunDoor` defers solid collider re-enable (or gently nudges body clear) until doorway `Area2D` is empty — never entombs | Body remains freely movable and uncrushed |
| REQ-10 | Room 5 -> Caverns 1–3 progression | Exit Room 5 rightwards; traverse Cavern 1 (entry pass-through beam + mirror + high tease chest), Cavern 2 (`CrackedWall` + two-`SunDoor` one-way drop + mid-cavern outfit chest), Cavern 3 (`StarBlock` -> `MoonButton` clears beam) | Room 5 opens into Cavern 1; Caverns 1–3 appear on `PauseMenu` map; mid-cavern outfit equips at Room 1 Mirror; Cavern 3 right arch previews Cavern 4 without spoilers | Persisted `shattered_walls`, `locked_moon_buttons`, `opened_chests` survive reload |
| REQ-10-F1 | Reset-proof `SunDoor` rooms | Press grounded `ר` from every zone behind a `SunDoor` in Caverns 1–3 | Real-physics walkable exit path remains open (via `MoonButton`-pinned block or always-open one-way return drop) | Never requires mid-air `ר` or external reset |

</frozen-after-approval>

## Code Map

- `project.godot` -- Add `2d_physics/layer_8="light_device"` under `[layer_names]` (`L109-115`); do NOT change layers 1–7 or the 9 custom `[input]` actions.
- `scripts/player/Player.gd` -- In `_process_dash()` (`L396-421`), detect `collider is CrystalMirror` in slide collisions, invoke `try_flip_from_dash(_dash_id)` (increment `_dash_id` in `_start_dash()`), and perform a zero-overshoot bounce-stop (`velocity = Vector2.ZERO`, end dash cleanly). Add `set_beam_shimmer(active: bool)` delegating to `PlayerVfx.gd`. Keep `collision_layer = 2`, `collision_mask = 101` (`smoke_test.gd:126-127`).
- `scripts/player/PlayerVfx.gd` -- Add subtle additive/modulate rainbow shimmer helper for `Player` when standing in a beam without conflicting with dash/star-ride tweens.
- `scripts/objects/LightEmitter.gd` & `scenes/objects/LightEmitter.tscn` (new) -- Axis-aligned `Node2D` emitter (`direction: Vector2i`, `MAX_BOUNCES = 5`, `MAX_RAY_LENGTH = 960.0`), tracing via `PhysicsRayQueryParameters2D` with `collision_mask = 165` (`1 | 4 | 32 | 128`, `collide_with_areas = true`), updating additive `Line2D` beam visuals, lighting/unlighting `SunCrystal`s via ref-counted emitter registration, and checking segment-vs-player overlap for visual shimmer.
- `scripts/objects/CrystalMirror.gd` & `scenes/objects/CrystalMirror.tscn` (new) -- Stationary `StaticBody2D` (`collision_layer = 129`, `1 | 128` so Player collides on layer 1 and beam hits on layer 8), `@export var angle_state: int = 0` (`0` = `/`, `1` = `\`), `reflect(dir: Vector2i) -> Vector2i`, `try_flip_from_dash(dash_id: int) -> bool` (plays `SfxPlayer.play("chime")` + crystal sparkle).
- `scripts/objects/SunCrystal.gd` & `scenes/objects/SunCrystal.tscn` (new) -- `Area2D` (`collision_layer = 128`, `collision_mask = 0`), ref-counted `set_lit_by(emitter_id: int, lit: bool)` emitting `lit_changed(is_lit: bool)` and updating glow visuals.
- `scripts/objects/SunDoor.gd` & `scenes/objects/SunDoor.tscn` (new) -- `StaticBody2D` (`collision_layer = 1`, `collision_mask = 0`) + child `OverlapArea` (`Area2D`, `collision_mask = 6` for player + star_block) + `@export var crystal_path: NodePath`; opens immediately when lit, and on unlit checks `OverlapArea` — defers re-enabling solid collision until clear (with gentle visual shimmer) so no body is entombed.
- `scripts/world/RoomBase.gd` -- Add cached `_ensure_cavern_tilesets()` / `_create_cavern_tileset()` helper (reusing `glade_tiles.png` or new CC0 `cavern_tiles.png` with same 16×16 solid layer 1 / one-way layer 64 collision polygons) so Caverns 1–3 share one DRY tileset builder.
- `scripts/world/Room5.gd` & `scenes/world/Room5.tscn` -- Open right boundary at col 49 (`Room5.gd:111-113`), add `ExitToCavern1` (`RoomExit`) and `Spawns/from_cavern_1`, update `CrystalCavernsSign` to spoiler-free `CRYSTAL_CAVERNS_SIGN` while keeping `PracticeWall2.x < CrystalCavernsSign.x < FairyArchExit.x` (`story3_test.gd:355`).
- `scenes/world/Cavern1.tscn`..`Cavern3.tscn` & `scripts/world/Cavern1.gd`..`Cavern3.gd` (new) -- Three Crystal Caverns rooms with `RoomExit` links (`room_5` <-> `cavern_1` <-> `cavern_2` <-> `cavern_3`), `banner_key`s, `Cavern1` entry pass-through beam + first mirror + unreachable ceiling flight-tease chest, `Cavern2` `CrackedWall` + two-`SunDoor` one-way drop + mid-cavern outfit chest, `Cavern3` `StarBlock` + `MoonButton` beam-clearing circuit + spoiler-free right-edge Cavern 4 preview arch.
- `scripts/world/RoomGraph.gd` -- Add `cavern_1`, `cavern_2`, `cavern_3` entries (using existing `BIOME_COLORS["caverns"]`) and connect `room_5` <-> `cavern_1` <-> `cavern_2` <-> `cavern_3`.
- `scripts/player/OutfitCatalog.gd` -- Add locked Crystal Caverns dress-up rewards (`palette_crystal` for Cavern 2 mid-cavern chest; `head_crystal_crown` or `palette_aurora` for Cavern 1 high ceiling tease chest) keeping initial unlocked count unchanged (`smoke_test.gd:238-247`).
- `assets/sprites/cavern_tiles.png` (optional CC0 16×16) & `CREDITS.md` -- If adding new sprite assets, log every file in `CREDITS.md` (`story3_test.gd:114-121`).
- `localization/strings.csv` -- Add vocalized Hebrew (`he`) keys for `CRYSTAL_CAVERNS_SIGN`, `CAVERN1_BANNER`..`CAVERN3_BANNER`, `CAVERN4_PREVIEW_SIGN`, `MAP_ROOM_CAVERN_1`..`3`, new `OUTFIT_*` and `CHEST_*_FOUND` keys; rebuild `strings.he.translation` via `--import`.
- `tests/story3_test.gd` -- Update `L359` assertion from `CRYSTAL_CAVERNS_COMING_SOON` to `CRYSTAL_CAVERNS_SIGN`.
- `tests/phase2_story2_test.gd` (new) -- Headless integration + physics-movement test covering `REQ-07`..`REQ-10`, `-F1` edge cases, 5-bounce cap, doorway non-entombment, and grounded `ר` softlock checks behind every `SunDoor`.

## Tasks & Acceptance

**Execution:**
- [x] `project.godot`, `scripts/objects/CrystalMirror.gd`, `scenes/objects/CrystalMirror.tscn`, `scripts/player/Player.gd`, `scripts/player/PlayerVfx.gd` -- Add layer 8 (`light_device`), build fixed 45° `CrystalMirror`, wire Unicorn-Dash single-flip + crisp bounce-stop and beam shimmer on `Player` -- Satisfies `REQ-08`, `REQ-08-F1`, and shimmer part of `REQ-07`.
- [x] `scripts/objects/LightEmitter.gd`, `scenes/objects/LightEmitter.tscn`, `scripts/objects/SunCrystal.gd`, `scenes/objects/SunCrystal.tscn`, `scripts/objects/SunDoor.gd`, `scenes/objects/SunDoor.tscn` -- Build pass-through 90° raycast beam engine (mask `165`, 5-bounce cap), ref-counted `SunCrystal`, and non-entombing live `SunDoor` -- Satisfies `REQ-07`, `REQ-07-F1`, `REQ-09`, `REQ-09-F1`.
- [x] `scripts/player/OutfitCatalog.gd`, `localization/strings.csv`, `CREDITS.md`, `scripts/world/RoomBase.gd`, `scripts/world/RoomGraph.gd` -- Add Crystal Caverns outfit rewards, vocalized Hebrew Nikud strings (and run `--import`), cavern tileset helper, `CREDITS.md` entries if any asset is added, and `cavern_1`–`cavern_3` map graph nodes -- Prepares shared biome infrastructure (`INV-3`, `INV-5`).
- [x] `scenes/world/Room5.tscn`, `scripts/world/Room5.gd`, `scenes/world/Cavern1.tscn`, `scripts/world/Cavern1.gd`, `scenes/world/Cavern2.tscn`, `scripts/world/Cavern2.gd`, `scenes/world/Cavern3.tscn`, `scripts/world/Cavern3.gd` -- Open Room 5 right exit into Cavern 1 and author Caverns 1–3 with entry pass-through beam, unreachable flight-tease chest, `CrackedWall` + one-way drop `SunDoor` toggle + mid-cavern chest, and `MoonButton`-pinned `StarBlock` beam-clearing puzzle (`ר`-proof) -- Satisfies `REQ-10`, `REQ-10-F1`, `INV-4`.
- [x] `tests/story3_test.gd`, `tests/phase2_story2_test.gd` -- Update Room 5 sign key check in `story3_test.gd` and add comprehensive headless + real-physics test suite covering all Story 2 I/O matrix scenarios and regression checks -- Proves `REQ-07`–`REQ-10` and `INV-1`–`INV-5`.

**Acceptance Criteria:**
- REQ-07: WHEN a `LightEmitter` projects a beam, the ray shall pass through `Player` (layer 2) and `one_way` ledges (layer 7) while stopping on `world`, `StarBlock`, `CrackedWall`, `MoonWall`, and closed `SunDoor`.
- REQ-07-F1: IF `CrystalMirror`s form a reflection loop exceeding 5 bounces, THEN `LightEmitter` shall terminate the ray at bounce 5.
- REQ-08: WHEN Lily Unicorn-Dashes into a `CrystalMirror`, the mirror shall rotate 90° (`/` <-> `\`) once per dash, play chime SFX, and bounce-stop Lily without overshooting.
- REQ-08-F1: IF Lily walks into or presses `interact` on a `CrystalMirror` without dashing, THEN the mirror shall retain its position and angle.
- REQ-09: WHILE a rainbow beam strikes a `SunCrystal`, its linked `SunDoor` shall remain open and close when unlit.
- REQ-09-F1: IF a `SunDoor` loses light while Lily or a `StarBlock` occupies its doorway, THEN `SunDoor` shall prevent solid entombment.
- REQ-10: WHEN Lily exits Room 5 rightwards, she shall traverse Caverns 1–3, register them on `PauseMenu`'s map, collect the mid-cavern outfit, and reach Cavern 3's right exit without premature `WizardHat` or creature spoilers.
- REQ-10-F1: IF Lily presses grounded `ר` behind any `SunDoor` in Caverns 1–3, THEN a real-physics walkable exit path shall remain open.

## Implementation Notes

## Plan Change Log

## Review Triage Log

Pass 1 (`quick`): 1 high, 3 medium, 0 low, 0 false, 0 maybe-false.

| Finding | Verdict | Route | Evidence |
| --- | --- | --- | --- |
| `scenes/world/Room5.tscn:163-166,223-237` — `FairyArchExit` on main floor (`x=724, y=200`) intercepts walking to/from `ExitToCavern1` (`x=792`) | `high` | `patch` | Verified against `Room5.tscn` and `RoomExit.gd:18-33`: `FairyArchExit` auto-triggers on `body_entered` on the same floor (`y=176..224`) between `CrystalCavernsSign` (`x=612`) and `ExitToCavern1` (`x=792`), warping Lily back to `Room1` whenever she walks toward or returns from `Cavern1` (`REQ-10`). |
| `scripts/player/Player.gd:440-453` — `_process_dash()` flips `CrystalMirror` without checking horizontal collision normal | `medium` | `patch` | Verified in `Player.gd:442-452`: `collider is CrystalMirror` triggers `try_flip_from_dash` and zeroes velocity on any slide collision, including floor contact (`normal=(0,-1)`) when dashing while standing atop a mirror (`REQ-08`). |
| `scenes/world/Cavern3.tscn:766,832-863` — `Cavern4PreviewSign/PromptRoot` overflows `camera_bounds.end.x` (`698 > 688`) | `medium` | `patch` | Verified in `Cavern3.tscn`: `camera_bounds.end.x = 688`, sign at `x=624`, `PromptRoot.offset_right = 74` -> right edge `698`, clipping `10px` outside viewport (`arch-epic-crystal-caverns.md:54`). |
| `tests/phase2_story2_test.gd:1797-1801,1811-1865,1911-1919` — Missing real-physics walk/return checks for Room 5 floor exit, Caverns 1–2 `SunDoor` `ר` returns, and prompt bounds | `medium` | `patch` | Verified in `phase2_story2_test.gd`: Room 5 exit bypassed floor walk, Cavern 1 only checked tile count behind `SunDoor1`, Cavern 2 omitted grounded-`ר` return checks behind `SunDoorChest`/`SunDoorExit`, and prompt bounds were not asserted (`REQ-10-F1`, `INV-4`). |

## Design Notes

- **Collision mask math (`165`):** `LightEmitter` uses `PhysicsRayQueryParameters2D` with `collision_mask = 1 | 4 | 32 | 128` (`165`: `world`, `star_block`, `cracked_wall`, `light_device`) and `collide_with_areas = true`. `CrystalMirror` sits on `collision_layer = 1 | 128` (`129`) so `Player` (`mask = 101`, asserted by `smoke_test.gd`) collides naturally during `move_and_slide()` without altering `Player`'s mask.
- **Mirror reflection math:** For grid-aligned 45° mirrors (`0` = `/`, `1` = `\`) and cardinal unit `dir: Vector2i`:
  - `/` (`angle_state == 0`): `Vector2i(-dir.y, -dir.x)` (Right `(1,0)` -> Up `(0,-1)`, Down `(0,1)` -> Left `(-1,0)`).
  - `\` (`angle_state == 1`): `Vector2i(dir.y, dir.x)` (Right `(1,0)` -> Down `(0,1)`, Up `(0,-1)` -> Left `(-1,0)`).
  - Next raycast starts from `mirror.global_position` with `exclude = [mirror.get_rid()]` so beams stay centered on the 16px grid and never self-collide.
- **Consolidating cavern tilesets:** Add `_ensure_cavern_tilesets()` in `RoomBase.gd` mirroring `_ensure_glade_tilesets()` (reusing `glade_tiles.png` with crystal-indigo modulation or a small CC0 `16x16` `cavern_tiles.png` logged in `CREDITS.md`) rather than duplicating `TileSet` setup across `Cavern1`–`Cavern3`.
- **Non-entombing `SunDoor`:** When unlit, if `OverlapArea` contains `Player` or `StarBlock`, set `_pending_close = true` and keep `CollisionShape2D.disabled = true` until `OverlapArea` reports zero overlapping bodies, then snap shut cleanly.

## Verification

**Commands:**
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import` -- expected: exit 0, `strings.he.translation` rebuilt cleanly
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/phase2_story2_test.gd` -- expected: exit 0, prints `PHASE2 STORY2 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd` -- expected: exit 0, prints `SMOKE OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story2_test.gd` -- expected: exit 0, prints `STORY2 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story3_test.gd` -- expected: exit 0, prints `STORY3 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story4_test.gd` -- expected: exit 0, prints `STORY4 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/phase2_story1_test.gd` -- expected: exit 0, prints `PHASE2 STORY1 OK`

**Manual checks:**
- Launch Godot normally: exit Room 5 rightwards into Cavern 1, verify the entry rainbow beam shimmers harmlessly through Lily, Unicorn-Dash `CrystalMirror`s to bounce-stop and toggle `/` <-> `\`, traverse Caverns 1–3 collecting the mid-cavern outfit, check Caverns 1–3 on `PauseMenu`'s map, and confirm grounded `ר` behind every `SunDoor` never traps Lily.
