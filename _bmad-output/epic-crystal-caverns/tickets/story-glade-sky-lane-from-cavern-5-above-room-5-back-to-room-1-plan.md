---
title: 'Glade sky lane from Cavern 5 above Room 5 back to Room 1'
type: feature
ticket: '8'
created: '2026-12-21'
status: built
baseline_revision: 'c7b2aaac8d148bd3154b899ae6339314da8f8a6c'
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

**Traces:** REQ-15, REQ-15-F1, REQ-15-F2, REQ-15-F3, REQ-15-F4, REQ-15-F5, REQ-15-F6, REQ-15-F7, REQ-15-F8, REQ-15-F9, REQ-26, REQ-26-F1, REQ-26-F2, REQ-26-F3, INV-1, INV-2, INV-3, INV-4, INV-5

**Problem:** Cavern 5's skylight drops Lily straight onto Room 1's clouds, so the flight home skips the glade. Rooms 2–5 have no sky, and the hat is never seen again after Cavern 4.

**Approach:** Raise Rooms 2–5 into negative-Y sky like Room 1. Lay a pink-cloud lane from a Room 5 landing (with the moved return arch) leftward to Room 1's Cloudy Peaks terrace. Give glade side warps a sky spawn used when Lily crosses above y=0. On the first landing, play a frozen-input hat flight off-screen to the left.

## Boundaries & Constraints

**Always:**
- `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution).
- Every pink cloud is `one_way` layer 7 (`TileKit.place_pink_cloud_platform`).
- Below y=0 every glade warp behaves exactly as today: same target spawn, still full-height.
- Decision (2026-12-21): REQ-15-F3 measures from the surfaces Lily can stand on without Pegasus Flight: ledges, floors, and Star Block tops, wherever a block can be pushed. Stone column tops are flight-only perches and do not count.
- Decision (2026-12-21): Lower the stone columns over the glade puzzle walls where they now reach needlessly into the new sky. Each top stays at least 24px above the highest feet peak Lily can reach beside it without flight, so every wall still cannot be jumped over before Pegasus.

**Never:**
- Change Room 6's archway entrance from Room 3, the full-height glade side warps, ground-level tiles, objects or spawns in Rooms 1–5, or the chests' `chest_id`/rewards.
- Add `RoomGraph` nodes for the sky.
- Add a reach guard on Star Blocks.
- Touch Cavern 3's vault (Story 4, ref `4`).

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|---------------|----------------------------|----------------|
| REQ-15, REQ-26, REQ-26-F2, REQ-26-F3 | First skylight exit | Flight unlocked, `glade_hat_flight_played == false`, enter `Cavern5/ExitToRoom5Sky` | Lily stands on Room 5's landing cloud. Input stays off while the hat flies left until it is outside the camera view. Then input returns and the hat is freed. | Pause during the flight does not return input early, because the camera pan is still active. |
| REQ-26-F1 | Repeat / reload | Land again, or load the autosave written at landing | No hat appears and input is on at once | The flag is set before the autosave, so it is saved |
| REQ-15-F2 | Sky doorway | Lily (room-local y < 0) enters a glade side warp | The next room loads at that warp's `sky_spawn_name`, a marker on that room's edge cloud | Without a `sky_spawn_name`, or at y ≥ 0, the warp uses `target_spawn_name` |
| REQ-15-F3, REQ-15-F4 | Pre-flight reach | No flight; full jump + air-dash from each room's tallest pre-flight surface (Star Block top where one stands on it) | Lily's feet never rise above that room's lowest cloud top | — |
| REQ-15-F5 | Post-flight on-ramp | Flight; double jump at the peak from the same surface | Lily lands on a pink cloud | — |
| REQ-15-F7 | Return arch | Enter Room 5's `ExitToCavern5` | Cavern 5 at `from_room_5`; Room 1 has no `SkyReturnArch`/`ExitToCavern5` | — |
| REQ-15-F8 | Moved chests | Open `GladeCanopyChest` (Room 4 lane) and `CloudyPeaksChest` (Room 2 lane) | Same ids, rewards and dialogue | An old save that already opened them keeps them open |
| REQ-15-F9 | Map | Pause map | `cavern_5` ↔ `room_5`, no `room_1` link; room count unchanged | — |

</frozen-after-approval>

## Code Map

- `scripts/world/RoomExit.gd` -- Add `@export var sky_spawn_name := ""` and `const SKY_ABOVE_Y := 0.0`. In `_on_body_entered`, emit `sky_spawn_name` when it is set and `(get_parent() as Node2D).to_local(body.global_position).y < SKY_ABOVE_Y`. `World` only forwards the emitted name (`World.gd:297-304`). A ground double jump from the highest ledge (y=128) peaks at about y=18, so ground play never crosses the line. `story2_test.gd:94` warps at y=40 and keeps its ground spawn.
- Physics (`Player.gd:28-31`, `PlayerFlight.gd`): a single jump rises about 57px, a jump then a double jump at the peak about 110px. A cloud placed 96px above a ledge (or 80px above a 16px Star Block top) satisfies both F3 and F5.
- Sky shell for `scenes/world/Room2.tscn`–`Room5.tscn`:
  - `camera_bounds` → `Rect2i(0, -192, W, 462)` (W = 640/736/736/800).
  - `SkyParallax.scroll_scale.y` → `1.0`; extend `UpperSkyFill` up to y=-240 (`Room1.tscn:55-63`); keep `SkyBackdrop` and the hills where they are.
  - Add a `PinkCloudTiles` `TileMapLayer` after `OneWayLedges`. The room script's `@onready` + `TileKit.ensure_pink_cloud_tileset` follow `Room1.gd:19,141`.
- Lane, built in each `_build_tile_layers`, written `(cols, row)` (top y = row×16). Gaps are ≤ 64px.
  - Room 5:
    - on-ramp `(42..47, 4)`: lowest cloud, 96 above the y=160 ledge;
    - landing `(38..46, -2)`;
    - `(26..33, -3)`, `(14..21, -2)`;
    - exit cloud `(0..9, -3)`.
  - Room 4 (StarBlock3 top 144, ledge 160):
    - on-ramp `(14..20, 4)`;
    - `(12..19, -2)`, `(24..31, -3)`;
    - arrival `(36..44, -4)`;
    - exit `(0..7, -3)`.
  - Room 3 (ledges 128):
    - on-ramp `(15..20, 2)`;
    - `(11..19, -3)`, `(22..32, -2)`;
    - arrival `(37..45, -3)`;
    - exit `(0..7, -2)`.
  - Room 2 (StarBlock2 top 144, ledge/roof 160):
    - on-ramp `(22..27, 4)`;
    - `(18..26, -2)`;
    - arrival `(31..39, -3)`;
    - exit `(0..13, -3)`.
  - Room 1: keep every cloud; widen the right cloud from `(31..37, -4)` to `(31..39, -4)`. The route is right → centre-high `(22..27,-9)` → mid-left `(12..18,-4)` → terrace `(2..10,-9)`.
- Columns, lowered in each `_build_tile_layers`. The bottom row stays; each top is given with the pre-flight feet peak beside it:

  | Room | Column | Rows | Top y | Pre-flight peak beside it |
  | --- | --- | --- | --- | --- |
  | Room 2 | col 35 | 3..6 (was 0..6) | 48 | 87 (StarBlock2 pushed onto the roof at `MoonButton1`) |
  | Room 3 | col 35 | 7..10 (was 0..10) | 112 | 151 (StarBlock1 pushed to the MoonWall) |
  | Room 4 | lintel cols 39–45 | 7..10 (was 0..10) | 112 | 151 (a Star Block beside `RearCrackedWall`) |
  | Room 5 | cols 23, 31 | 7..10 | 112 | 167 (floor) |
  | Room 5 | col 49 | 4..10 | 64 | 103 (ledge at y=160) |

  Walls are 48px tall (`MoonWall.tscn`, `CrackedWall.tscn`), so every column still meets its wall. No test pins these cells; `story2_test.gd:89,127` checks other cells. After Pegasus, Lily can fly over a lowered column. That only reaches routes she has already opened, so it is acceptable.
- Spawns and warps, each spawn sitting on its cloud top:

  | Room | Spawns | Warp → `sky_spawn_name` |
  | --- | --- | --- |
  | Room 5 | `from_cavern_5 (632,-32)`, `sky_from_room_4 (40,-48)` | `ExitToRoom4 → sky_from_room_5` |
  | Room 4 | `sky_from_room_5 (680,-64)`, `sky_from_room_3 (40,-48)` | `ExitToRoom5 → sky_from_room_4`, `ExitToRoom3 → sky_from_room_4` |
  | Room 3 | `sky_from_room_4 (692,-48)`, `sky_from_room_2 (40,-32)` | `ExitToRoom4 → sky_from_room_3`, `ExitToRoom2 → sky_from_room_3` |
  | Room 2 | `sky_from_room_3 (600,-48)`, `sky_from_room_1 (40,-48)` | `ExitToRoom3 → sky_from_room_2`, `ExitToRoom1 → sky_from_room_2` |
  | Room 1 | `sky_from_room_2 (600,-64)` | `ExitToRoom2 → sky_from_room_1` |

  `Room5/ExitToCavern1` gets no sky spawn.
- `scenes/world/Room1.tscn:319-353,400` -- Delete `SkyReturnArch`, `ExitToCavern5` and `Spawns/from_cavern_5`. Move `GladeCanopyChest` to `Room4.tscn` at (440,-48) and `CloudyPeaksChest` to `Room2.tscn` at (360,-32), with identical exports. `CloudyPeaksSign` stays on the terrace.
- `scenes/world/Room5.tscn` -- Add `SkyReturnArch` (copy the polygons) at (728,-32), `ExitToCavern5` at (728,-56) targeting `Cavern5.tscn`/`from_room_5` with `ignore_height = false`, and the `FleeingHat` instance point.
- `scenes/world/Cavern5.tscn` + `scripts/world/Cavern5.gd` comments -- Rename `ExitToRoom1Sky` → `ExitToRoom5Sky` (target `Room5.tscn`/`from_cavern_5`) and `Spawns/from_room_1` → `from_room_5`. Old saves naming a removed spawn fall back to the default spawn (`RoomBase.gd:26-38`).
- `scenes/objects/FleeingHat.tscn` (new, `Node2D`, no script) -- A copy of `CavernStormHat.tscn`'s `HatVisual` polygons (Brim/Cone/Band/Star) plus a `StormCloud` child at (0,-14), z −1.
- `scripts/world/Room5.gd` -- Add `const HAT_FLIGHT_DURATION := 2.5`. `on_room_entered`: when `GameState.current_spawn_name == "from_cavern_5"` and the flag is not set:
  1. set the flag;
  2. instance the hat at Lily + (-24,-40);
  3. call `play_camera_pan([{target = player.global_position, duration = 0.01, hold = HAT_FLIGHT_DURATION}], Callable(), 0.01)`;
  4. tween the hat's x to `_clamp_camera_center(player.global_position).x - viewport_w/2 - 48` over the duration, then free it.

  Expose `get_fleeing_hat()` for tests.
- `scripts/autoload/GameState.gd:81-83,268,345,386` -- Add `glade_hat_flight_played`: save it, load it with `data.get("glade_hat_flight_played", false)`, and reset it. `SAVE_VERSION` stays.
- `scripts/world/RoomGraph.gd:40,80,120` -- `room_1` → `["room_2"]`; `room_5` → add `"cavern_5"`; `cavern_5` → `["cavern_4", "room_5"]`.
- `CREDITS.md` in-engine table -- Add a `FleeingHat` row (code-drawn, CC0).
- Tests:
  - `tests/story2_test.gd:86-88` -- Move the "`ExitToCavern5` keeps `ignore_height = false`" check to Room 5.
  - `tests/phase2_story3_test.gd:569-657` (`_test_cavern5_and_room1_canopy`) -- Rewrite for the Room 5 landing: spawn on cloud, `ExitToRoom5Sky`, chests in Rooms 4/2, Cloudy Peaks sign and Flower Pier still in Room 1, map. Set `gs.glade_hat_flight_played = true` where earlier blocks land in Room 5 from the sky.
  - Append the Story 8 checks there, reading constants through instances (Story 5 note).

## Tasks & Acceptance

**Execution:**
- [x] `scripts/world/RoomExit.gd`, `scripts/world/RoomGraph.gd`, `scripts/autoload/GameState.gd` -- Sky spawn, map links and hat flag -- REQ-15-F2, REQ-15-F9, REQ-26-F1.
- [x] `scenes/world/Room2.tscn`..`Room5.tscn`, `scripts/world/Room2.gd`..`Room5.gd` -- Sky shell, lane clouds, lowered columns, sky spawns, warp `sky_spawn_name`s -- REQ-15-F1..F5.
- [x] `scenes/world/Room1.tscn`, `scripts/world/Room1.gd`, `scenes/world/Room5.tscn`, `scenes/world/Room4.tscn`, `scenes/world/Room2.tscn`, `scenes/world/Cavern5.tscn`, `scripts/world/Cavern5.gd` -- Move the arch, the exit and both chests; widen Room 1's right cloud; retarget the skylight -- REQ-15, REQ-15-F6..F8.
- [x] `scenes/objects/FleeingHat.tscn`, `scripts/world/Room5.gd`, `CREDITS.md` -- Hat flight -- REQ-26, REQ-26-F2, REQ-26-F3, INV-5.
- [x] `tests/story2_test.gd`, `tests/phase2_story3_test.gd` -- Rewrite the Room 1 landing block, then add headless checks:
  - every matrix row;
  - for each glade room: lowest cloud vs. the tallest pre-flight surface (physics jump + air-dash), and the double-jump landing;
  - every `sky_spawn_name` resolves to a marker whose (x, y+1) lies on a `PinkCloudTiles` cell of the target room;
  - for each lowered column, a physics jump from its pre-flight peak surface stays on the near side;
  - the Story 3 Room 1 pre-flight test still passes unchanged.

  Then run all seven suites.

**Acceptance Criteria:**
- REQ-15-F6: WHEN Lily follows the lane from Room 5, the last cloud shall be Room 1's Cloudy Peaks terrace holding `CloudyPeaksSign`.
- INV-4: WHEN the seven headless suites run, they shall pass with only the rewritten Room 1 landing block, the moved `ExitToCavern5` check and the appended Story 8 checks changed.
- INV-3: WHEN the hat flight plays, no new player-facing string shall appear.

## Implementation Notes

- "`FleeingHat` instance point" in `Room5.tscn` is `Room5.fleeing_hat_scene` (`@export var fleeing_hat_scene: PackedScene`, set to `FleeingHat.tscn` in the scene). `Room5._play_hat_flight` instances it as a child of the room.
- `RoomGraph.room_5` keeps its `room_1` link, which is the Fairy Arch shortcut that `PauseMenu` draws, and adds `cavern_5`. Only the `room_1` ↔ `cavern_5` sky link is gone.
- The column check for Room 5 col 49 lets Lily take the full-height `ExitToCavern1` (ground spawn `from_room_5`) when she touches the lintel face. That was already true before this change. The check still asserts she never rises over the lintel (max x < 784).
- The Story 8 hat-flight check turns on autosave for a single transition, reads `autosave.json`, then deletes it.

## Plan Change Log

- 2026-12-21 (review pass 1, patched in place): The Code Map's column table lowered Room 5's col 49 to rows 4..10 (top y=64). That left open sky above the full-height `ExitToCavern1`. Once Lily has flight, a step off the on-ramp or a hop off the landing cloud sent her to Cavern 1's ground spawn at the start of the lane. The fix keeps col 49 as a full right border wall, rows -12..10, like Room 1's left wall, with rows 11..13 open for the doorway. KEEP: every other lowered column, the lane cells, sky spawns and hat flight.

## Review Triage Log

Pass 1 (`quick`): 0 high, 1 medium, 3 low, 0 false, 0 maybe-false.

| Finding | Verdict | Route | Evidence |
|---|---|---|---|
| `scripts/world/Room5.gd` col 49 lowered to top y=64 exposes the full-height `ExitToCavern1` in the sky: from the on-ramp cloud or the landing cloud, Lily lands in Cavern 1 | `medium` | `patch` | Confirmed: `ExitToCavern1` (x 784..800, `ignore_height`, about 2048px tall) has no sky spawn. The on-ramp ends at x=768 beside col 49's top; the landing cloud ends at x=752 with open sky beyond. Not a softlock, but she is thrown off the lane's first screen. Fix: col 49 rows -12..10. |
| Architecture companion is stale (save schema lacks `glade_hat_flight_played`; AD-10 and the sequence diagram still land in Room 1 with the Cloudy Peaks chest) | `low` | reject | Confirmed stale, but intended: the epic's 2026-12-18 `REQ-15` decision says the architecture companion and roadmap are "left unedited". Story 6 handled the same finding the same way. |
| `tests/phase2_story3_test.gd:160,572` step comment and function name still say Cavern 5 → Room 1 canopy | `low` | `patch` | Confirmed: the block now tests the Room 5 landing. A rename and a comment fix. |
| Ground-height case of the seven new `sky_spawn_name` warps is only probed through `_spawn_for`, not by a real transition | `low` | reject | Confirmed. But `_spawn_for` is the only branch point, and `transition_requested` carries its result. The sky case runs a real transition through the same path, and `story2_test.gd:94` runs a real ground transition. More full transitions would add test time and prove nothing new. |

## Design Notes

- **Sky spawn, not y-preservation:** one height test in `RoomExit` plus a named marker per edge cloud means arrival always lands on a cloud, so REQ-15-F2 holds by construction, ground spawns are untouched, and the warps stay full-height. Both directions get sky spawns, so flying back east also lands on clouds.
- **Hat flight reuses `play_camera_pan`:** a hold on Lily's own position gives the boss-pan freeze, the World unlock on `camera_pan_finished`, and pause-safety for free. The hat polygons are copied rather than shared with `CavernStormHat`: two users, and extracting a shared scene would touch Cavern 4's tested scene.
- **Chest ids keep their `room_1:` prefix**, so saves that already opened them stay correct; nothing parses the prefix.

## Verification

**Commands** (`G = C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe`):
- `G --headless --path . --import` -- expected: exit 0
- `G --headless --path . --script res://tests/phase2_story3_test.gd` -- expected: `PHASE2 STORY3 OK`
- `G --headless --path . --script res://tests/story2_test.gd`, `smoke_test.gd`, `story3_test.gd`, `story4_test.gd`, `phase2_story1_test.gd`, `phase2_story2_test.gd` -- expected: each prints its `OK` line
- If a run hangs, stop only that run's PID.

**Manual checks:**
- After Pegasus, climb Cavern 5: land above Room 5 and watch the hat fly off left while Lily is frozen. Cross Rooms 4, 3 and 2 by Double Jump and Glide to the Cloudy Peaks terrace, opening both chests on the way. Before Pegasus, single jumps from each room's highest spot reach no cloud.
