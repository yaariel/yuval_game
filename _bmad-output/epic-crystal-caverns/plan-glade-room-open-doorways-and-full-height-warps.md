---
title: 'Open glade room doorways and full-height warps'
type: feature
ticket: ''
created: '2026-12-17'
status: built
baseline_revision: '9cd1443f6362a757fd3a24abfcc1a71c80d90816'
route: oneshot
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: []
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Glade rooms (`Room1`–`Room5`) have solid tile doorway lintels at the side boundaries between connected glade rooms, and their `RoomExit` triggers are only 48 px tall so a player jumping high above a doorway can miss the warp and fall off the map.

**Approach:** Remove the boundary doorway lintels between connected glade rooms (`Room1` right, `Room2` left & upper-right, `Room3` left & right, `Room4` left, `Room5` left) while preserving internal puzzle arches/alcoves, and add `@export var ignore_height: bool = false` to `RoomExit` enabled on glade side-boundary warps so they span full vertical height without affecting `Room1/ExitToCavern5`.

**Success signal:** No solid boundary lintel blocks the sky above doorways between `Room1`–`Room5`, and a player jumping high above any glade side warp still triggers the room transition instead of falling off the map.

</frozen-after-approval>

## Implementation Notes

- Chosen `oneshot` route: ~25 lines of non-test code across `RoomExit.gd`, `Room1.gd`–`Room5.gd`, and `Room1.tscn`–`Room5.tscn`, plus regression assertions in `tests/story2_test.gd`.
- Removed boundary doorway lintels between connected glade rooms (`Room1` right, `Room2` left & upper-right, `Room3` left & right, `Room4` left, `Room5` left) while preserving outer walls (`Room1` left, `Room5` right Cavern1 entrance), `Room2` lower-right cave roof/back wall, `Room2`/`Room3` internal `MoonWall` arches, and `Room4` `RearCrackedWall` cave lintel.
- Added `@export var ignore_height: bool = false` to `RoomExit.gd` (duplicating `CollisionShape2D.shape` to `size.y = 2048.0`, `position.y = 0.0`) and enabled it on all 9 glade side-boundary warps (`Room1/ExitToRoom2`, `Room2/ExitToRoom1`, `Room2/ExitToRoom3`, `Room3/ExitToRoom2`, `Room3/ExitToRoom4`, `Room4/ExitToRoom3`, `Room4/ExitToRoom5`, `Room5/ExitToRoom4`, `Room5/ExitToCavern1`), leaving `Room1/ExitToCavern5` as `ignore_height = false`.
- Verified `smoke_test.gd` (`SMOKE OK`), `story2_test.gd` (`STORY2 OK`), `story3_test.gd` (`STORY3 OK`), and `story4_test.gd` (`STORY4 OK`).

## Plan Change Log

## Review Triage Log

- `quick` lens: 0 high / 0 medium / 0 low / 2 false / 0 maybe-false.
  - `scenes/world/Room1.tscn` sky/parallax changes: `false` (pre-existing uncommitted working-tree edits present before `bmad-build` started, which the user chose to proceed with).
  - `scripts/world/Room1.gd` `_hide_signpost_art(flower_pier)`: `false` (pre-existing uncommitted working-tree edit present before `bmad-build` started, which the user chose to proceed with).

## Verification

**Commands:**
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd` -- expected: exits 0 with `RoomExit` checks passing.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story2_test.gd` -- expected: exits 0 with glade room transition, open-doorway, and high-jump warp checks passing.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story3_test.gd` -- expected: exits 0.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story4_test.gd` -- expected: exits 0 (Room 3 internal MoonWall arch preserved).
