---
title: 'Pegasus 3-beam boss, Double Jump and Glide, and Pink-Cloud Glade canopy'
type: feature
ticket: '3'
created: '2026-12-17'
status: built
baseline_revision: 'aa0dce96281cd5ca2a2e747d72ab97836aa35809'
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

**Traces:** REQ-11, REQ-11-F1, REQ-12, REQ-12-F1, REQ-13, REQ-14, REQ-14-F1, REQ-15, REQ-15-F1, INV-1, INV-2, INV-3, INV-4, INV-5

**Problem:** Crystal Caverns ends at Cavern 3's sealed right wall with no Pegasus boss encounter, no Double Jump & Glide ability or Parent Clue #2, and no negative-Y Pinkish Cloud canopy connecting back to Room 1's Cloudy Peaks vista and Lakeshore Flower Pier.

**Approach:** Open Cavern 3 into Cavern 4's three-direction Pegasus Grand Chamber (`→` Left, `←` Right, `↑` Under-Altar vs. skylight `↓` lightning, with frozen-hazard camera pans and Beam-3-only ceiling spotlights), delegate Double Jump & Glide to `PlayerFlight.gd`, register Clue #2 (`clue_straw_hat`) and Phase 2 assets/cosmetics, and build Cavern 5's skylight shaft exiting onto walkable one-way Pinkish Cloud Platforms in negative-Y Room 1 sky above untouched `y = 224` ground geometry.

## Boundaries & Constraints

**Always:**
- `INV-1` (Combat-free safety): Exclude enemy HP, player health bars, lethal hazards, and Game Over screens; all boss hits trigger non-punishing `dizzy_poof`.
- `INV-2` (Five-button input ceiling): Keep custom `InputMap` strictly to the existing 9 actions (`move_*`, `jump`, `interact`, `dash`, `reset_chime`, `locket_map`); Double Jump and Glide share `jump` only.
- `INV-3` (Vocalized Hebrew RTL): Render every player-facing string from `localization/strings.csv` in vocalized Hebrew (`he`) with Nikud and RTL layout.
- `INV-4` (Softlock-free kinematic blocks): Zero `RigidBody2D`; every `StarBlock` preserves an open exit or grounded `ר` reset path.
- `INV-5` (Unified pixel-art attribution): Match `16x16` pixel-art scale and log every new asset under `assets/` in `CREDITS.md`.

**Never:**
- Enemy mirror-unflipping attacks; storm escalation before Beam 2 connects; dialogue text displayed during active dodging.
- Decorative non-walkable pink clouds (distant parallax clouds stay white or blue); shifting Phase 1 ground-level `y = 224` tile, spawn, or object coordinates.
- Separate Glide button or playable lake `Swimming`; adding `Cavern6` Star-Ride Prism Vault arch in Cavern 3 (Story 4, ref `4`).

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|---------------|----------------------------|----------------|
| REQ-11 | Skylight Hat & 3-beam dais | Enter Cavern 4 first time; solve Wing 1 (`CrackedWall` + Mirror -> `→`) and Wing 2 (`StarBlock` -> `MoonButton` opens `MoonWall` + Mirror -> `←`) | Entry pan sweeps Pegasus up `↓` lightning to skylight Hat with hazards frozen + paused intro line; `StarBlock` shields ground ripples; Left & Right facets stay lit | Keep `Cavern4PreviewSign` in Cavern 3 so Story 2 tests stay green |
| REQ-11-F1 | Non-punishing lightning hit | Downward lightning, floor ripple, or ceiling spotlight hits Lily | `Player` dizzy-poofs to safe ledge keeping shattered walls, locked `MoonButton`s, and lit beams intact | Ignore duplicate hits while already in `DIZZY_POOF` |
| REQ-12 | Beam-3 storm escalation | Second beam (`2/3`) strikes `PegasusAltar` | Hazards freeze for text-free ~2.5s rage pan showing one demo ceiling-spotlight strike on an empty bridge, then 1s-telegraph spotlights activate for Beam 3 climb | Trigger escalation at most once per encounter |
| REQ-12-F1 | Zero reading under fire | Active lightning, ripples, or spotlights running in Cavern 4 | Dialogue box remains closed; text only appears while hazards are frozen (entry pan callback / victory) | `Player.is_frozen_in_tree()` gates all hazard motion |
| REQ-13 | Pegasus rescue & Clue #2 | All 3 facets (`→`, `←`, `↑`) lit simultaneously | Upward rainbow column blasts `CavernStormHat` out skylight in frozen-hazard victory pan, opens Cavern 5 exit, unlocks `pegasus_flight`, shows Clue #2 (`clue_straw_hat`) popup, auto-saves | Reloading Cavern 4 after rescue skips boss hazards and keeps exit open |
| REQ-14 | Single-button Flight | `has_pegasus_flight == true`; hold `jump` descending; tap `jump` mid-air (including from glide) | Held descent caps fall speed at `~55 px/s`; mid-air tap fires one Double Jump (`~-310 px/s`, `~114px` total reach) and cancels glide | Disabled completely while `has_pegasus_flight == false` |
| REQ-14-F1 | Single Air-Dash cap | Air-dash, then Double Jump without landing, then press `dash` again | Second Air-Dash is rejected until floor touch or `star_ride_to` | `_can_air_dash` resets only on floor / `place_at` / `star_ride_to` |
| REQ-15 | Pink-Cloud Glade canopy | Ascend Cavern 5 skylight shaft; collect Cavern 1 high chest + Glade canopy chest; hop Room 1 Mirror to top-left Cloudy Peaks sign; inspect left Flower Pier | Cavern 5 lands Lily directly on a walkable one-way Pinkish Cloud in Room 1; 2-sec Double-Jump path reaches top-left Cloudy Peaks sign + chest; Flower Pier hints at sea helper; Cavern 4–5 appear on Pause Map | Ground `y = 224` layout, `DressUpMirror`, and `FairyArchLandmark` stay untouched |
| REQ-15-F1 | Pre-flight cloud illusion | `has_pegasus_flight == false`; jump + air-dash beneath Room 1's lowest pink cloud (`y = 32` above `y = 128` ledge) | Lily peaks at `y ≈ 71` (`~39px` below `y = 32`) and `one_way` layer 7 prevents head-bonking from below | Zero collision when ascending through cloud undersides |

</frozen-after-approval>

## Code Map

- `scripts/player/PlayerFlight.gd` (new) -- Modular Double Jump (`double_jump_velocity = -310.0`) & Glide (`glide_fall_speed = 55.0`) helper tracking `can_double_jump` and `is_gliding`; never touches `_can_air_dash`.
- `scripts/player/Player.gd` -- Instantiate `_flight := PlayerFlight.new()` alongside `_animator`/`_vfx` (`L57-58`); reset on floor (`L321`), `place_at` (`L96`), `star_ride_to` (`L138`), `trigger_dizzy_poof` (`L162`), `_start_dash` (`L414`), `set_input_enabled(false)` (`L80`); hook Double Jump in jump block (`L328-343`) and Glide clamp in gravity block (`L323-326`). Keep `collision_layer = 2`, `collision_mask = 101`.
- `scripts/player/PlayerAnimator.gd` & `scripts/player/PlayerVfx.gd` -- Add subtle glide wing-bob in `update()` and one-shot double-jump flutter burst (`CPUParticles2D`) reusing `spawn_star_ride_burst` pattern.
- `assets/sprites/` & `CREDITS.md` -- Add CC0 pixel-art sprites (`pegasus.png`, `straw_hat_clue.png`, `pink_cloud_tiles.png`, `wings_pegasus.png`, `cloud_bow.png`) and list every file in `CREDITS.md` (`story3_test.gd:113-120`).
- `scripts/player/OutfitCatalog.gd` -- Add locked canopy cosmetics (`wings_pegasus` in `back_id`, `cloud_bow` in `head_id`); keep `GameState.DEFAULT_UNLOCKED_OUTFITS` unchanged (`smoke_test.gd:238-247`, `story4_test.gd:116-117`).
- `scripts/ui/CluePopup.gd` & `scripts/ui/PauseMenu.gd` -- Register `"clue_straw_hat"` in `CluePopup.CLUE_DATA` (`L8-14`) and preload `straw_hat_clue.png` into `PauseMenu.LOCKET_SLOTS[1]["texture"]` (`L10-26`).
- `scripts/world/RoomBase.gd` -- Add `_create_pink_cloud_tileset(64)` / `_ensure_pink_cloud_tileset()` helper (`one_way = true`, layer bit `64`, `TEXTURE_FILTER_NEAREST`) for walkable Pinkish Cloud Platforms.
- `scripts/boss/PegasusAltar.gd` & `scenes/boss/PegasusAltar.tscn` (new) -- Raised translucent crystal dais with 3 child `SunCrystal` facets (`LeftFacet`, `RightFacet`, `BottomFacet` on layer `128`, reusing `LightEmitter` with zero changes), Pegasus sprite/animation, and signals `lit_count_changed(count)`, `escalation_reached`, `all_beams_converged`.
- `scripts/boss/CavernStormHat.gd`, `scenes/boss/CavernStormHat.tscn`, `scripts/boss/GroundRipple.gd`, `scripts/boss/CeilingSpotlight.gd` (new) -- Skylight Hat boss (`↓` lightning beam, floor `GroundRipple` dissipating on `StarBlock`/world, Beam-3 `CeilingSpotlight` with 1.0s telegraph + demo strike API, frozen whenever `Player.is_frozen_in_tree()`).
- `scenes/world/Cavern3.tscn` & `scripts/world/Cavern3.gd` -- Open right wall (`_place_cavern_shell(solid_tiles, 43, true, true)`), add `ExitToCavern4` at `(680, 200)` and `Spawns/from_cavern_4` at `(640, 224)`, keeping `Cavern4PreviewSign` at `(604, 224)` intact for `phase2_story2_test.gd:704-720`.
- `scenes/world/Cavern4.tscn` & `scripts/world/Cavern4.gd` (new) -- Pegasus Grand Chamber (`camera_bounds = Rect2i(0, -112, 800, 382)`): entry pan + paused intro line, Wing 1 (`CrackedWall` + Mirror -> `→`), Wing 2 (`StarBlock` -> `MoonButton` -> `MoonWall` + Mirror -> `←`), Beam-2 text-free rage pan + demo spotlight, high Crown Terrace + side chute + under-altar prism (`↑`), Beam-3 victory pan + skylight blast + `pegasus_flight` + `clue_straw_hat` + open skylight exit to `Cavern5`.
- `scenes/world/Cavern5.tscn` & `scripts/world/Cavern5.gd` (new) -- Vertical Skylight Ascent Shaft (`camera_bounds = Rect2i(0, -240, 480, 510)`) teaching Double Jump & Glide upward from `from_cavern_4` to `ExitToRoom1Sky` landing on Room 1's Pinkish Cloud Platform.
- `scenes/world/Room1.tscn` & `scripts/world/Room1.gd` -- Expand `camera_bounds` to `Rect2i(0, -192, 640, 462)` (untouched `y = 224` ground/objects); add `PinkCloudTiles` (`one_way` layer 7) starting at `y = 32` above the `y = 128` ledge up to top-left Cloudy Peaks terrace (`CloudyPeaksSign` + `CloudyPeaksChest`), `GladeCanopyChest` on upper cloud, `Spawns/from_cavern_5` + `SkyReturnArch` on right upper pink cloud, and left-edge `FlowerPier` interactable (`x ≈ 48, y = 224`) hinting at a sea creature helper.
- `scripts/world/RoomGraph.gd` -- Append `cavern_4` (`Vector2(8, 1)`) and `cavern_5` (`Vector2(8, 0)`) to `ROOM_ORDER`/`ROOMS`, connecting `cavern_3 <-> cavern_4 <-> cavern_5 <-> room_1`.
- `localization/strings.csv` -- Add vocalized Hebrew Nikud strings for Cavern 4–5 banners/map/intro/victory, `CLUE_STRAW_HAT_TITLE`/`DESC`, `CLOUDY_PEAKS_*`, `FLOWER_PIER_*`, and new `OUTFIT_*`/`CHEST_*` keys; rebuild `strings.he.translation` via `--import`.
- `tests/phase2_story3_test.gd` (new) -- Headless + real-physics test suite proving `REQ-11`–`REQ-15`, `-F1` edge cases, Cavern 1 high chest reachability with flight, Room 1 pre-flight vs. post-flight cloud reachability, and `INV-1`–`INV-5`.

## Tasks & Acceptance

**Execution:**
- [x] `assets/sprites/`, `CREDITS.md`, `scripts/player/OutfitCatalog.gd`, `scripts/ui/CluePopup.gd`, `scripts/ui/PauseMenu.gd`, `localization/strings.csv` -- Author CC0 pixel-art sprites (Pegasus, Straw Hat clue, pink cloud tiles, 2 canopy cosmetics), register all in `CREDITS.md`, wire `clue_straw_hat` in `CluePopup`/`PauseMenu`, add vocalized Hebrew strings and run `--import` -- Prepares assets, Clue #2 UI, cosmetics, and localization (`REQ-13`, `INV-3`, `INV-5`).
- [x] `scripts/player/PlayerFlight.gd`, `scripts/player/Player.gd`, `scripts/player/PlayerAnimator.gd`, `scripts/player/PlayerVfx.gd` -- Implement modular single-button Double Jump & Glide helper preserving 1 Air-Dash per landing, plus flutter VFX/animation -- Satisfies `REQ-14`, `REQ-14-F1`, `INV-2`.
- [x] `scripts/boss/PegasusAltar.gd`, `scenes/boss/PegasusAltar.tscn`, `scripts/boss/CavernStormHat.gd`, `scenes/boss/CavernStormHat.tscn`, `scripts/boss/GroundRipple.gd`, `scripts/boss/CeilingSpotlight.gd` -- Build 3-facet `SunCrystal` dais and skylight lightning/ripple/Beam-3 spotlight hazards honoring `Player.is_frozen_in_tree()` and non-punishing `dizzy_poof` -- Satisfies `REQ-11`, `REQ-11-F1`, `REQ-12`, `REQ-12-F1`, `INV-1`.
- [x] `scenes/world/Cavern3.tscn`, `scripts/world/Cavern3.gd`, `scenes/world/Cavern4.tscn`, `scripts/world/Cavern4.gd`, `scenes/world/Cavern5.tscn`, `scripts/world/Cavern5.gd`, `scripts/world/RoomGraph.gd` -- Open Cavern 3 right exit, build Cavern 4 Pegasus Grand Chamber (3 pans, 2 wings + Crown Terrace chute, victory unlock + Clue #2 + skylight exit) and Cavern 5 Skylight Ascent Shaft, register both in `RoomGraph` -- Satisfies `REQ-11`–`REQ-13`, `INV-4`.
- [x] `scripts/world/RoomBase.gd`, `scenes/world/Room1.tscn`, `scripts/world/Room1.gd` -- Add `one_way` Pinkish Cloud tileset helper, expand Room 1 into negative-Y sky (`Rect2i(0, -192, 640, 462)`) with `y = 32` lowest pink cloud, Cavern 5 landing cloud, canopy chest, top-left Cloudy Peaks sign + chest, and left Lakeshore Flower Pier -- Satisfies `REQ-15`, `REQ-15-F1`.
- [x] `tests/phase2_story3_test.gd` -- Write headless + real-physics test suite verifying all Story 3 requirements, edge cases, Cavern 1 high chest reachability, and regression invariants -- Proves `REQ-11`–`REQ-15` and `INV-1`–`INV-5`.

**Acceptance Criteria:**
- REQ-11: WHEN Lily enters Cavern 4, the skylight `CavernStormHat` shall zap downward onto Pegasus until Left (`→`), Right (`←`), and Bottom (`↑`) beams converge simultaneously.
- REQ-11-F1: IF downward lightning, a `GroundRipple`, or a `CeilingSpotlight` hits Lily, THEN `Player` shall dizzy-poof to safety keeping shattered walls, locked `MoonButton`s, and lit beams intact.
- REQ-12: WHEN the second beam strikes `PegasusAltar`, Cavern 4 shall freeze hazards for a text-free rage pan with a demo ceiling-spotlight strike before activating spotlights for Beam 3.
- REQ-12-F1: WHILE active hazards run in Cavern 4, the UI shall display zero dialogue prompts.
- REQ-13: WHEN all three beams strike `PegasusAltar` together, Cavern 4 shall banish `CavernStormHat` through the skylight, open Cavern 5's exit, unlock `pegasus_flight`, show Clue #2 (`clue_straw_hat`), and auto-save.
- REQ-14: WHILE `pegasus_flight` is unlocked, `Player` shall support one mid-air Double Jump plus held-descent gliding on `jump`.
- REQ-14-F1: WHEN Lily performs a mid-air Double Jump, `Player` shall keep Air-Dash capped at 1 per floor touch.
- REQ-15: WHEN Lily exits Cavern 5's skylight shaft, walkable `one_way` Pinkish Cloud Platforms shall connect Glade canopy secrets and Room 1's 2-second Cloudy Peaks shortcut, alongside Room 1's left Flower Pier.
- REQ-15-F1: WHILE `pegasus_flight` is locked, Room 1's lowest pink cloud (`y = 32`) shall stay out of single-jump + air-dash reach without head-bonking from below.

## Implementation Notes

- **2026-12-17 (Pre-implementation asset prep):** Prepared and logged all Story 3 CC0 assets in `CREDITS.md`: `assets/sprites/pegasus.png` (32×24), `assets/sprites/straw_hat_clue.png` (16×16), `assets/sprites/pink_cloud_tiles.png` (48×16, 3×16×16), `assets/sprites/wings_pegasus.png` (18×12), `assets/sprites/cloud_bow.png` (12×6), and `assets/audio/flutter.mp3` (downloaded `phaseJump3.mp3` from Kenney's CC0 "63 Digital sound effects" on OpenGameArt). Remaining Task 1 work is wiring `OutfitCatalog.gd`, `CluePopup.gd`, `PauseMenu.gd`, and `localization/strings.csv` + `--import`.

## Plan Change Log

## Review Triage Log

| Finding | Verdict | Route | Evidence |
|---|---|---|---|
| `scripts/boss/CeilingSpotlight.gd:43,48-50` — flat numeric arrays in `PackedVector2Array(...)` make lamp and spotlight columns invisible | `high` | `patch` | Confirmed: GDScript `PackedVector2Array(Array)` expects `Vector2` elements, so flat floats collapse to `(0, 0)` vertices, hiding the lamp, 1s telegraph, live strike, and Beam-2 demo strike. |
| `scripts/boss/GroundRipple.gd:36,40` — flat integer arrays in `PackedVector2Array(...)` make floor spark-ripples invisible | `high` | `patch` | Confirmed: `glow.polygon` and `core.polygon` pass flat integer arrays to `PackedVector2Array(...)`, collapsing both polygons to `(0, 0)` vertices while collision/raycast stay active. |
| `scripts/world/Cavern4.gd:53-54,197-211` — partial-victory autosave replays Cavern 4 boss on reload | `medium` | `patch` | Confirmed: `_finish_victory()` unlocks `pegasus_flight` (triggering autosave) before `clue_straw_hat` is collected on dialogue close, while `_is_already_rescued()` requires both and never backfills the clue like `Room4.gd:44,70-72`. |
| `scripts/world/Cavern4.gd:197-205` — one-frame input unfreeze before deferred victory dialogue | `low` | `patch` | Confirmed: `RoomBase._finish_camera_pan()` emits `camera_pan_finished` -> `World._unlock_player_input()` synchronously after `_finish_victory()`; `call_deferred("show_dialogue", ...)` leaves `dialogue_box.is_open() == false` for one frame. |
| `scripts/boss/GroundRipple.gd:19,86` & `scripts/boss/MagicZap.gd:75-83` — `MagicZap.dissipate_all()` bypasses `GroundRipple.dissipate()` | `low` | `patch` | Confirmed: `MagicZap.dissipate_all()` checks `zap is MagicZap` so `GroundRipple` (extending `Area2D`) falls through to `queue_free()` without setting `_dissipated`, disabling monitoring, or emitting `dissipated`. |

## Design Notes

- **Zero-change `LightEmitter` reuse for `PegasusAltar`:** `LightEmitter.trace_beam()` already handles `SunCrystal` nodes on layer `128`. Making `PegasusAltar`'s `LeftFacet`, `RightFacet`, and `BottomFacet` child `SunCrystal` instances gives ref-counted beam detection and chime feedback automatically without duplicating raycast dispatch.
- **`PlayerFlight.gd` boundary:** Keep `PlayerFlight` a plain `RefCounted` helper (mirroring `PlayerAnimator` and `PlayerVfx`) with `reset_ground()`, `cancel_glide()`, `try_double_jump(has_flight, is_on_floor, coyote_timer) -> float`, and `apply_glide(has_flight, jump_held, velocity_y) -> float`. When `has_flight == false`, both methods are no-ops so Phase 1 jump-buffer behavior (`smoke_test.gd:334-350`) is untouched.
- **Pinkish Cloud tileset consolidation:** Add `_ensure_pink_cloud_tileset()` in `RoomBase.gd` alongside `_ensure_glade_tilesets()` and `_ensure_cavern_tilesets()` so Phase 3 Cloudy Peaks can reuse the exact same `one_way` (layer `64`) cloud platform tileset.

## Verification

**Commands:**
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import` -- expected: exit 0, `strings.he.translation` rebuilt cleanly
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/phase2_story3_test.gd` -- expected: exit 0, prints `PHASE2 STORY3 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd` -- expected: exit 0, prints `SMOKE OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story2_test.gd` -- expected: exit 0, prints `STORY2 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story3_test.gd` -- expected: exit 0, prints `STORY3 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story4_test.gd` -- expected: exit 0, prints `STORY4 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/phase2_story1_test.gd` -- expected: exit 0, prints `PHASE2 STORY1 OK`
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/phase2_story2_test.gd` -- expected: exit 0, prints `PHASE2 STORY2 OK`

**Manual checks:**
- Launch Godot: enter Cavern 4 from Cavern 3, verify the frozen-hazard entry pan, solve Wings 1–2, verify the text-free Beam-2 rage pan + demo spotlight, dodge spotlights to route Beam 3 up under the dais, watch the skylight victory blast + Clue #2 popup, ascend Cavern 5 via Double Jump & Glide onto Room 1's Pinkish Cloud Platforms, collect the canopy + Cavern 1 high chests, verify the 2-second Cloudy Peaks shortcut from Room 1's Mirror, and inspect Room 1's left Flower Pier.
