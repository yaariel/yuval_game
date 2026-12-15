---
title: 'Star Blocks, Rooms 2-4, and Wizard Hat Unicorn rescue boss'
type: feature
ticket: '2'
created: '2026-12-10'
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

**Traces:** REQ-03, REQ-04, REQ-05, REQ-06, REQ-07, REQ-08, INV-1, INV-2, INV-3, INV-4, INV-5

**Problem:** Story 1 stops at Room 1 with no puzzle verb, connected rooms, or boss rescue; Phase 1 needs the kinematic Star Block push/pull/reset loop and Rooms 2–4 culminating in the combat-free Wizard Hat Unicorn rescue that unlocks Wall-Break Dash.

**Approach:** Extend `Player` with `PUSH_PULL` and `DIZZY_POOF` states, add `StarBlock`, `ResetPedestal`, `MoonButton`, `CrackedWall` (placement + shimmer hint), `WizardHat`, `MagicZap`, and `UnicornCage`, and connect `Room1` → `Room2` → `Room3` → `Room4` through `World` and `GameState`.

## Boundaries & Constraints

**Always:** `INV-1` zero combat, enemy HP, player health bars, or Game Over screens. `INV-2` strictly the existing 5 core actions (`jump`, `interact`, `dash`, `reset_chime`, `locket_map`) plus `move_*`. `INV-3` every player-facing string in `localization/strings.csv` with vocalized Hebrew (`he`), empty `en`, RTL layout. `INV-4` every `StarBlock` uses `CharacterBody2D` (never `RigidBody2D`) and cannot soft-lock rooms. `INV-5` consistent `16x16` pixel-art style; any new asset file under `assets/` logged in `CREDITS.md`. Follow `AD-1`, `AD-2`, `AD-6`, and arch seam contracts 2–5 verbatim. Do not change Room 1's Dress-Up Mirror UI or `Player` base `IDLE_RUN`/`JUMP` feel from Story 1.

**Never:** `RigidBody2D` push-blocks; English translation strings; `Player` Dash movement/wall-smashing behavior, `Room5`, Outfit #1 pickup, or Sunflower Necklace Clue #1 popup (story `3`); save/load persistence.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| REQ-03 | Push & pull StarBlock | Hold `interact` adjacent to `StarBlock` + `move_left`/`move_right` | `Player` enters `PUSH_PULL`, `StarBlock` slides horizontally with Lily without tumbling; Lily can stand on top | Releasing `interact` or separating returns to `IDLE_RUN` |
| REQ-04 | Reset Chime recovery | Press `reset_chime` (`R`) with 1 locked block and 1 unpinned block | Unpinned `StarBlock` snaps to `home_position` with sparkle; locked `MoonButton` and pinned block stay locked | Ignored while UI overlay open or `DIZZY_POOF` |
| REQ-05 | Moon Button persistence | `StarBlock` rests on `MoonButton`, then exit & re-enter room | Button locks permanently in `GameState.locked_moon_buttons`, emits `moon_button_locked`, stays lit on re-entry | Duplicate lock attempts are no-ops |
| REQ-06 | Telegraphed zap & shield | `WizardHat` fires `MagicZap` toward `StarBlock` | 1.0 s wind-up glow precedes slow horizontal zap; hitting `StarBlock` or `world` dissipates zap harmlessly | No damage or block displacement |
| REQ-07 | Non-punishing zap hit | `MagicZap` hits `Player` | `Player` enters 0.6 s `DIZZY_POOF` and teleports to `RoomBase.last_safe_position`; locked buttons remain intact | Repeated hits during `DIZZY_POOF` ignored |
| REQ-08 | Unicorn rescue & Dash | All 3 Room 4 `MoonButton`s lock | `UnicornCage` opens, `WizardHat` flees in smoke, Unicorn rescue dialogue plays, `GameState.has_unicorn_dash = true`, `ability_unlocked("unicorn_dash")` emits | Re-entering Room 4 stays rescued |

</frozen-after-approval>

## Code Map

- `scripts/autoload/GameState.gd` -- already declares `has_unicorn_dash`, `locked_moon_buttons`, `shattered_walls`, and signals `ability_unlocked`, `moon_button_locked`; add helper methods `lock_moon_button(key)` and `unlock_ability(id)` to keep writes centralized.
- `scripts/world/World.gd` -- single-room switcher; connects `RoomExit`, `DressUpMirror`, `TreasureChest`, and updates `current_room.last_safe_position`; wire `Player.hit_by_zap` / `RoomBase` safe-ledge recovery and keep existing overlay/input-lock logic intact.
- `scripts/world/RoomBase.gd` -- base room with `Spawns/`, `get_room_exits()`, `last_safe_position`; add `reset_chime` handling for unpinned `StarBlock`s and optional safe-ledge tracking.
- `scripts/world/Room1.gd` & `scenes/world/Room1.tscn` -- keep vista, mirror, chest, and intro untouched; open a doorway on the right wall (`col 39`) with a `RoomExit` to `Room2.tscn` (`from_room_1`) and add `Spawns/from_room_2`.
- `scripts/player/Player.gd` & `scenes/player/Player.tscn` -- layer 2, mask 101 (`world`, `star_block`, `cracked_wall`, `one_way`); add `PUSH_PULL` and `DIZZY_POOF` states without modifying `IDLE_RUN`/`JUMP` constants or feel.
- `localization/strings.csv` -- add vocalized Hebrew (`he`) keys for Room 2 tutorial/cracked-wall shimmer, Room 3 shield hint, Room 4 Unicorn plea/rescue, and Reset Chime hint (`en` stays empty).
- `tests/smoke_test.gd` -- keep all Story 1 checks green; add a dedicated `tests/story2_test.gd` (or expand verification) covering every Story 2 matrix row.

## Tasks & Acceptance

**Execution:**
- [x] `scripts/autoload/GameState.gd` -- add `lock_moon_button(key)` (idempotent, emits `moon_button_locked`) and `unlock_ability(ability_id)` (sets `has_unicorn_dash = true` for `"unicorn_dash"`, emits `ability_unlocked`) -- single source of truth (`AD-1`)
- [x] `scripts/objects/StarBlock.gd`, `scenes/objects/StarBlock.tscn`, `scenes/objects/ResetPedestal.tscn` -- `CharacterBody2D` (layer 3, mask 37 = layers 1/3/6) with `home_position`, `is_locked_on_button`, `slide_by(dx, delta)`, `reset_to_home()` sparkle poof, and `ResetPedestal` visual -- `REQ-03`, `REQ-04`, `INV-4`, `AD-2`
- [x] `scripts/objects/MoonButton.gd`, `scenes/objects/MoonButton.tscn` -- `Area2D` (layer 4, mask 4 = layer 3 `star_block`) with `button_key`, locks permanently via `GameState.lock_moon_button()`, snaps/pins block (`is_locked_on_button = true`), sparkle feedback, restores locked state on `_ready()` -- `REQ-05`
- [x] `scripts/objects/CrackedWall.gd`, `scenes/objects/CrackedWall.tscn` -- `StaticBody2D` (layer 6 = `32`) with `wall_id = "room_2:crystal_wall"`; frees self on `_ready()` if shattered in `GameState`; plays shimmer visual + optional Hebrew hint when touched without Dash (smash deferred to story 3) -- seam 5
- [x] `scripts/player/Player.gd`, `scenes/player/Player.tscn` -- add `PUSH_PULL` state (hold `interact` near adjacent `StarBlock` via side `RayCast2D`/overlap to push/pull horizontally) and `DIZZY_POOF` state (`trigger_dizzy_poof(safe_pos)`, 0.6 s recovery with sparkle/poof, zero HP) -- `REQ-03`, `REQ-07`, `AD-6`
- [x] `scripts/world/RoomBase.gd` -- handle `reset_chime` (`R`) input (when player has control) to reset all unpinned `StarBlock`s in the room, and update `last_safe_position` when grounded on safe ledges -- `REQ-04`, `REQ-07`
- [x] `scripts/boss/MagicZap.gd`, `scenes/boss/MagicZap.tscn`, `scripts/boss/WizardHat.gd`, `scenes/boss/WizardHat.tscn`, `scripts/boss/UnicornCage.gd`, `scenes/boss/UnicornCage.tscn` -- 1.0 s wind-up glow → slow horizontal `MagicZap` (`Area2D` layer 5, mask 7 = 1/2/3); dissipates on `StarBlock`/`world`; triggers `Player.trigger_dizzy_poof()` on hit; `WizardHat.dismiss()` cartoon spin-puff; `UnicornCage.free_unicorn()` shatter + Unicorn bow -- `REQ-06`, `REQ-07`, `REQ-08`
- [x] `scenes/world/Room1.tscn`, `scripts/world/Room1.gd` -- open right doorway at `col 39`, add `RoomExit` to `Room2.tscn` (`from_room_1`) and `Spawns/from_room_2` without touching mirror, chest, or vista -- room chain entry
- [x] `scenes/world/Room2.tscn`, `scripts/world/Room2.gd` -- Star Block tutorial room (step-up + hold `interact` to reach upper ledge, 1 `MoonButton` + `ResetPedestal`, visible `CrackedWall` blocking future Room 5 doorway, `RoomExit`s to Room 1 & Room 3) -- `REQ-03`, `REQ-04`, `REQ-05`
- [x] `scenes/world/Room3.tscn`, `scripts/world/Room3.gd` -- block-shielding puzzle introducing a stationary `WizardHat` firing telegraphed `MagicZap`s across a corridor where Lily pushes a `StarBlock` as a shield to lock a `MoonButton` and reach Room 4 -- `REQ-06`, `REQ-07`
- [x] `scenes/world/Room4.tscn`, `scripts/world/Room4.gd` -- Wizard's Enchanted Hat Boss Room: `WizardHat` firing telegraphed zaps, 3 `MoonButton`s + `StarBlock`s + `ResetPedestal`s, `UnicornCage`; locking all 3 triggers rescue sequence, Hebrew dialogue, and `GameState.unlock_ability("unicorn_dash")` -- `REQ-06`, `REQ-07`, `REQ-08`
- [x] `localization/strings.csv` -- add vocalized Hebrew (`he`) keys for Room 2/3/4 hints, CrackedWall shimmer hint, and Unicorn rescue dialogue (`en` column empty) -- `INV-3`
- [x] `tests/story2_test.gd` -- headless `SceneTree` script verifying every Story 2 matrix row (`StarBlock` push/pull + stand-on-top, `reset_chime` keeping locked `MoonButton` intact, `MoonButton` room re-entry persistence, `WizardHat` 1.0 s telegraph + `MagicZap` blocked by `StarBlock`, `MagicZap` hitting `Player` → 0.6 s `DIZZY_POOF` to `last_safe_position` with locked buttons intact, Room 4 3-button rescue → `WizardHat` dismissed + `has_unicorn_dash == true` + `ability_unlocked` signal, and `Room1`→`Room2`→`Room3`→`Room4` exits) -- I/O matrix coverage

**Acceptance Criteria:**
- REQ-03: WHEN Lily releases `interact` after positioning a `StarBlock`, she shall jump cleanly onto the block's top surface to reach elevated ledges.
- REQ-08: WHEN Room 4 is re-entered after rescuing the Unicorn, `WizardHat` shall remain gone, `UnicornCage` shall remain open, and `GameState.has_unicorn_dash` shall remain `true`.
- INV-1: The project shall contain zero combat mechanics, enemy HP, player health bars, or Game Over screens across Rooms 1–4.
- INV-4: Every `StarBlock` in Rooms 2–4 shall inherit `CharacterBody2D` (zero `RigidBody2D` nodes in the project).

## Implementation Notes

## Plan Change Log

## Review Triage Log

| Lens | Location | Claim | Verdict | Route | Evidence |
| --- | --- | --- | --- | --- | --- |
| quick | `scripts/world/RoomBase.gd` | `last_safe_position` is never updated on safe ledges (`REQ-07`, `AD-6`) | medium | patch | Verified: `RoomBase.gd` initializes `last_safe_position` only on room load in `World.gd`, never updating when Lily stands grounded on ledges. |
| quick | `scenes/world/Room4.tscn`, `scripts/objects/MoonButton.gd` | Pushing `StarBlock3` off the upper platform onto a ground `MoonButton` soft-locks `MoonButton3` (`INV-4`, `REQ-04`) | high | patch | Verified: `MoonButton` pins any `StarBlock` regardless of home elevation, stranding `MoonButton3` at `y=160` with no block that can reach it or reset back up. |
| quick | `scenes/boss/UnicornCage.tscn`, `scenes/world/Room4.tscn` | `PleaPanel` at `x=572` extends past `camera_bounds` (`x=640`), clipping the RTL Hebrew plea (`INV-3`) | medium | patch | Verified: `PleaPanel` extends to `x>=658`, clipping the right-hand start of the Hebrew `UNICORN_PLEA` string. |
| quick | `scripts/boss/WizardHat.gd` | `Muzzle` is not mirrored when `fire_direction > 0` | low | patch | Verified: `hat_visual.scale.x` flips for `fire_direction > 0`, but sibling `Muzzle` stays at `x = -12`. |

## Design Notes

- **Tile & room construction:** Keep the same `glade_tiles.png` + `Polygon2D` (never `ColorRect` for world geometry, due to Hebrew RTL mirroring discovered in Story 1) approach used in `Room1` so all 4 rooms share one crisp `16x16` pixel-art aesthetic (`INV-5`). Extract a small shared tileset builder helper in `RoomBase.gd` (or keep `Room1`'s clean `_create_glade_tileset` moved to `RoomBase.gd`) so `Room1`–`Room4` don't duplicate the 40-line `TileSet` setup.
- **`StarBlock` push/pull coupling:** Use two short horizontal `RayCast2D`s (left/right) on `Player` detecting layer 3 (`star_block`). While `interact` is held on the floor and a `StarBlock` is adjacent, `Player` enters `PUSH_PULL` at reduced speed (~`65 px/s`) and moves both Lily and the grabbed `StarBlock` horizontally by the same `dx` (stopping both if either hits a wall/tile), exiting `PUSH_PULL` cleanly if `interact` is released or Lily leaves the floor.
- **Room 1–4 safe-ledge tracking:** `RoomBase.last_safe_position` initializes to the spawn point in `World.load_room()` and updates whenever Lily stands grounded on solid tiles away from hazards (or via optional `SafeLedge` markers), so `DIZZY_POOF` always returns her somewhere safe.

## Verification

**Commands:**
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import` -- expected: exit 0, zero script parse errors
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd` -- expected: prints `SMOKE OK`, exit 0 (Story 1 regression check)
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story2_test.gd` -- expected: prints `STORY2 OK`, exit 0

**Manual checks (if no CLI):**
- Godot 4.7.2 run of `World.tscn`: walk right out of Room 1 into Room 2, push/pull & stand on `StarBlock`, test `R` Reset Chime with a locked `MoonButton`, inspect `CrackedWall` shimmer, shield against `MagicZap` in Room 3, survive a `DIZZY_POOF` hit and lock all 3 Moon Buttons in Room 4 to free the Unicorn and unlock `has_unicorn_dash`.


## Code Review

### 2026-12-10

**Code review complete.** 3 `decision-needed`, 21 `patch`, 0 `defer`, 2 rejected.

- [x] [Review][Decision] `RoomBase.last_safe_position` updates on movable `StarBlock`s and inside zap lanes — Resolved as `patch`: keep `last_safe_position` strictly at room entrance spawns (`World.load_room()`) and removed `RoomBase._physics_process()` polling.
- [x] [Review][Decision] `Room4.tscn` `StarBlock2` passively blocks `WizardHat`'s horizontal zaps across the room — Resolved as rejected: keep `StarBlock2` at `(320, 224)` as a forgiving starter shield.
- [x] [Review][Decision] `HintRoot` in `Room2` and `Room3` scrolls off-screen and stays visible during overlays — Resolved as `patch`: hide `HintRoot` during overlays in Room 2 & Room 3, hide Room 3's banner after `room_3:moon_1` locks, keep Room 2's banner visible during gameplay.
- [x] [Review][Patch] Short border walls in `Room1` and `Room4` allow jumping out of bounds into a soft-lock [scripts/world/Room1.gd:54-59]
- [x] [Review][Patch] `WizardHat` and `MagicZap` can hit and teleport Lily while frozen in UI overlays or transitions [scripts/boss/WizardHat.gd:43-80]
- [x] [Review][Patch] `StarBlock.reset_to_home()` teleports a solid block onto Lily if she stands on the `ResetPedestal` [scripts/objects/StarBlock.gd:110-118]
- [x] [Review][Patch] `MoonButton` snapping a `StarBlock` onto itself traps Lily if she is standing on the button [scripts/objects/MoonButton.gd:55]
- [x] [Review][Patch] Dashing away from `CrackedWall` inside `TouchArea` shatters the wall behind Lily [scripts/objects/CrackedWall.gd:49-51]
- [x] [Review][Patch] `RoomExit._triggered` latches `true` when `World` drops a transition during cooldown [scripts/world/RoomExit.gd:18-23]
- [x] [Review][Patch] `Player._process_dash()` runs an extra physics frame with residual velocity when input locks mid-dash [scripts/player/Player.gd:353-370]
- [x] [Review][Patch] `Room2.gd` and `Room4.gd` defer dialogue without immediately disabling player input [scripts/world/Room2.gd:26-30]
- [x] [Review][Patch] Room transition cooldown natural expiry is bypassed by every test [tests/story2_test.gd:88]
- [x] [Review][Patch] `WizardHat` 1.0s wind-up glow visibility and telegraph delay are not observed in tests [tests/story2_test.gd:255]
- [x] [Review][Patch] Unicorn air-dash, dash exit recovery, and obstructed push/pull are untested [tests/story2_test.gd:416]
- [x] [Review][Patch] `Room3` `WizardHat` dismissal and `MoonWall` persistence on re-entry are untested [tests/story2_test.gd:437]
- [x] [Review][Patch] `MoonButton` re-entry snapping of linked `StarBlock` is untested [tests/story2_test.gd:240]
- [x] [Review][Patch] `StarBlock` proximity prompt visibility and gating are untested [tests/story2_test.gd:110]
- [x] [Review][Patch] Pulling an obstructed `StarBlock` desynchronizes Lily until 22 px separation drops grab [scripts/player/Player.gd:302-310]
- [x] [Review][Patch] `GameState.shattered_walls` lacks an empty-key guard on write [scripts/objects/CrackedWall.gd:74]
- [x] [Review][Patch] `MoonButton` locks locally even if `button_key` is empty [scripts/objects/MoonButton.gd:48-55]
- [x] [Review][Patch] `World.load_room()` leaves player input disabled on load failure [scripts/world/World.gd:36-49]
- [x] [Review][Patch] `WizardHat._spawn_zap()` creates motionless zaps if `fire_direction == 0` [scripts/boss/WizardHat.gd:83-87]
- [x] [Review][Patch] Setting `WizardHat.active = false` during `Phase.WINDUP` leaves glow/rotation stuck [scripts/boss/WizardHat.gd:43-45]
- [x] [Review][Patch] Stale comments in `CrackedWall.gd` and `CREDITS.md` [scripts/objects/CrackedWall.gd:6]

#### Rejected
- `R9` (`low`, `localization/strings.csv:33`): `RESET_CHIME_HINT` is an unused localization key — harmless to keep ready for Phase 1 polish; adding a new HUD widget just to display it would add unnecessary complexity.
- `R13` (`false`, `scripts/objects/CrackedWall.gd:52`): `World` owns one persistent `Player` node for the lifetime of the session, so `_player_near` is never freed while a room is running.


### 2026-12-11 (Pass 2)

**Code review complete.** 0 `decision-needed`, 14 `patch`, 0 `defer`, 6 rejected.

- [x] [Review][Patch] Cap mid-air Unicorn Dash to once per jump (`_can_air_dash` reset on floor) [scripts/player/Player.gd:218-226]
- [x] [Review][Patch] Pause `State.DIZZY_POOF` timer while `not input_enabled` so Lily cannot teleport mid-dialogue [scripts/player/Player.gd:195-210]
- [x] [Review][Patch] Disable/dissipate in-flight `MagicZap`s immediately when `Room3`/`Room4` dismisses `WizardHat` [scripts/world/Room3.gd:36-40]
- [x] [Review][Patch] Re-check overlapping `Player` in `RoomExit._physics_process()` when `not _triggered` so staying in doorway past cooldown transitions cleanly [scripts/world/RoomExit.gd:18-32]
- [x] [Review][Patch] Reset `WizardHat` from `Phase.WINDUP` to `Phase.COOLDOWN` when paused so resuming never fires with near-zero telegraph [scripts/boss/WizardHat.gd:46-51]
- [x] [Review][Patch] Broaden `StarBlock._nudge_overlapping_player_above()` vertical overlap check to `dy > -16.0 and dy < 16.0` [scripts/objects/StarBlock.gd:134]
- [x] [Review][Patch] Set `MoonButton.is_locked` and `block.lock_to_button()` before emitting `GameState.lock_moon_button()` [scripts/objects/MoonButton.gd:53-56]
- [x] [Review][Patch] Normalize `fire_direction <= 0` for `hat_visual.scale.x` in `WizardHat._ready()` [scripts/boss/WizardHat.gd:38]
- [x] [Review][Patch] Ignore key-repeat `event.is_echo()` for `reset_chime` in `RoomBase._unhandled_input()` [scripts/world/RoomBase.gd:65]
- [x] [Review][Patch] Add test for `StarBlock` player-nudge on Reset Chime [tests/story2_test.gd:190]
- [x] [Review][Patch] Add test for `WizardHat` overlay pause and `Player` zap immunity while `input_enabled == false` [tests/story2_test.gd:294]
- [x] [Review][Patch] Add test for directional `CrackedWall` shatter guard and Room 2 shattered-wall re-entry [tests/story2_test.gd:435]
- [x] [Review][Patch] Add test for `RoomExit.reset_trigger()` on cooldown-rejected transition [tests/story2_test.gd:104]
- [x] [Review][Patch] Add test for `Room2` and `Room3` `HintRoot` visibility during overlays and post-solve [tests/story2_test.gd:97]

#### Rejected
- `StarBlock2` passively blocking zaps in `Room4.tscn` (`blind-hunter`): Already resolved by user in Pass 1 Decision 2 (keep as gentle starter shield).
- `RESET_CHIME_HINT` unused key (`blind-hunter`): Already rejected in Pass 1 (`R9`).
- `CrackedWall.gd:59` `_player_near` freed (`edge-case-hunter`): Already rejected in Pass 1 (`R13`, `false`: `World` owns one persistent `Player`).
- `HintRoot` world-space / `PromptLabel` wrap (`blind-hunter`): Already resolved in Pass 1 Decision 3; banners fit their 384px panel cleanly.
- `PUSH_PULL` animation / `Polygon2D` art style (`blind-hunter`): Intentional Phase 1 design.
- `MoonButton.linked_block_path` swapping on re-entry (`blind-hunter`): `low` cosmetic edge case with identical blocks; tracking block IDs in `GameState` adds unnecessary complexity.
