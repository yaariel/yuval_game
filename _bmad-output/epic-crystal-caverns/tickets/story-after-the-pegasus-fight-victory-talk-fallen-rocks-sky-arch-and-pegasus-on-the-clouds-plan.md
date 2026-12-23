---
title: 'After the Pegasus fight: victory talk, fallen rocks, sky arch, and Pegasus on the clouds'
type: feature
ticket: '9'
created: '2026-12-23'
status: built
baseline_revision: 'e69469ebea2728594c29b56cc3e3f7ed6dc0d0a4'
route: full
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [_bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, _bmad-output/epic-crystal-caverns/tickets/story-after-the-pegasus-fight-victory-talk-fallen-rocks-sky-arch-and-pegasus-on-the-clouds.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-28, REQ-29, REQ-30, REQ-31, INV-1, INV-2, INV-3, INV-4, INV-5

**Problem:** The Pegasus win is one narrator line with a silent clue, a distracted player can walk back through the caves expecting more story, Room 5's sky arch fires on walk-in unlike every other arch, and Pegasus never leaves the dais.

**Approach:** Split Cavern 4's rescue dialogue around the Clue #2 popup, drop a pile of rocks into the Cavern 3 doorway during the victory pan, make Room 5's sky arch `ק`-activated, and move Pegasus onto a new Room 5 cloud. The existing `glade_hat_flight_played` save flag is the single "landed above Room 5" signal.

## Boundaries & Constraints

**Always:** INV-1, INV-2, INV-3, INV-4, INV-5. Every new string comes from `strings.csv` with the exact Notes wording (story file). The rocks never trap Lily: the rainbow steps and skylight stay open, and Reset Chime only resets Star Blocks. New art is code-drawn at the 16x16 pixel scale and listed in `CREDITS.md`.

**Never:** No changes to the rescue beam and Hat zap, the rainbow steps, the intro and rage pans, `PEGASUS_FEED_THANKS`, the Cavern 5 sign, Cavern 5's floor drop, the Room 5 hat flight, the Fairy Arch, Room 4's Unicorn talk, or existing string values. No new save keys. Nothing in Cavern 3's vault (Story 4).

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| REQ-28, REQ-28-F5, REQ-28-F5a | Victory talk | Third beam lands | Pan ends → `CAVERN4_VICTORY` → `PEGASUS_CLUE_1` (yellow) → Clue #2 popup → `PEGASUS_ONWARD` | The onward line is not shown if the room was unloaded while the popup was open |
| REQ-28-F6 | Already rescued | Re-entering Cavern 4 or loading a save | No victory pages | Missing clue backfill stays as it is |
| REQ-28-F7 | Reading | Arrows or jump pressed while a page or the popup is open | Lily stays put; no zap, ripple or spotlight | — |
| REQ-29, REQ-29-F0 | Rocks fall | Victory pan | After the Hat step the pan frames the doorway, the rocks drop in, and the screen gives a short shake when they land | Shake ends with the camera back at its rest position, also if the pan is cancelled |
| REQ-29-F1 | Before the rescue | Walk left | Reaches Cavern 3 | — |
| REQ-29-F5..F8 | Rocks block | Rescued, flag false | Solid rocks, exit inactive, hint shown nearby, dash stops, `ר` leaves the rainbow steps in place | Lily arriving from Cavern 3 (older save) spawns right of the rocks |
| REQ-29-F2..F4 | Rocks cleared | Flag true (new or old save) | Doorway open, `ExitToCavern3` live | — |
| REQ-30, REQ-30-F1, REQ-30-F2 | Sky arch | Walk or fall through, then press `ק` | Prompt while there; only `ק` goes to Cavern 5 `from_room_5` | — |
| REQ-31, REQ-31-F0..F5 | Pegasus on the cloud | Flag false, then true | Hidden before; afterwards in a rainbow on the new cloud, can be fed, dais empty in Cavern 4 | — |

</frozen-after-approval>

## Code Map

- `scripts/world/BossRoom.gd:53-73` -- `_complete_rescue(keys)` → `_finish_rescue_dialogue` collects the clue (World opens `clue_popup` from `GameState.clue_collected`, `World.gd:236`) → `_on_rescue_finished()`. Reuse as is.
- `scripts/world/Cavern4.gd` -- `VICTORY_KEYS` (L15), `_start_victory` pan (L171-181), `_finish_victory` (L202), `_on_rescue_finished` (L207), `_apply_rescued_state` (L212). The left doorway is col 0, rows 11..13 (y 176..224), `ExitToCavern3` at (8,200), spawn `from_cavern_3` at (36,224). Blank `target_room_path` to disable an exit, the same trick `_ready` uses on `ExitToCavern5`.
- `scripts/boss/PegasusAltar.gd` -- Has `set_rescued`, the feed prompt and `_unhandled_input`. Add an "away" state that hides `PegasusSprite`, `RescuedAura` and `FreeSparkles` and blocks feeding.
- `scripts/ui/DialogueBox.gd:66` -- Any key containing `_CLUE_` renders in `CLUE_TEXT_COLOR` and chimes.
- `scripts/world/RoomExit.gd` -- Add `@export var requires_interact := false`. When it is set, the body-enter and `_physics_process` paths don't transition. Instead, `_unhandled_input` on `interact` (player overlapping, `input_enabled`, `IDLE_RUN`, not `World.is_paused_in_tree`) emits `transition_requested`. Add `can_interact() -> bool` for the prompt. World's wiring is unchanged.
- `scenes/world/Room5.tscn` -- `SkyReturnArch` (728,-32), `ExitToCavern5` (728,-56, 16x48 area): set `requires_interact = true`, then add `SkyReturnArch/PromptRoot/PromptPanel/PromptLabel`, a copy of `FairyArchVisual/PromptRoot` (L148-175, reuse `StyleBoxFlat_room5_prompt`). Add a `CloudPegasus` instance at (616,-80).
- `scripts/world/Room5.gd` -- Configure `SKY_ARCH_PROMPT` with `Loc.configure_world_prompt` and drive its visibility from `exit_to_cavern5.can_interact()` in `_process`. Add the Pegasus cloud `(36..40, -5)` (moved left from 39..43 in review so the arch prompt clears him) (top y=-80, 48px above the landing cloud; within a single jump of ~57px, so within Double Jump reach too). His feed area spans y -120..-80, which keeps it clear of Lily's head when she stands on the landing cloud (y -32). Show `CloudPegasus` when `GameState.glade_hat_flight_played`, re-checked after `_play_hat_flight` sets the flag. `pegasus_fed` → `_world.show_dialogue(["PEGASUS_FEED_THANKS"])`.
- `scenes/objects/CloudPegasus.tscn` + `scripts/objects/CloudPegasus.gd` (new) -- `Sprite2D` (`pegasus.png`, offset (0,-20)), a code-drawn small rainbow (6 `draw_arc` bands, 1px each, no antialias), `InteractArea` + `FeedPromptRoot`, copied from `PegasusAltar.tscn:89-126`. Methods: `set_present(bool)`, `feed()` (`crunch_bite`, hop), signal `pegasus_fed`.
- `scripts/world/RoomBase.gd` -- Add `shake_camera(strength := 3.0, duration := 0.35)`, which tweens `p.camera.position` (not `offset`, which `play_camera_pan` drives) through random offsets of ±strength, then back to `Vector2.ZERO`. `cancel_camera_pan` also resets `camera.position`. At a camera limit only the unclamped side shows; that is acceptable.
- `scenes/objects/FallenRocks.tscn` + `scripts/objects/FallenRocks.gd` (new) -- `StaticBody2D` on layer 1 (world; Player mask 101 hits it, and a dash just stops). Collision 28x48 at Cavern 4 (14,200), so x 0..28 stays clear of the spawn at 36. Stacked rounded grey-brown boulders with dark outlines and no cracks or crystal tint. `HintArea` + `PromptRoot` (`CAVERN4_ROCKS_HINT`, shown to the right of the pile). Methods: `set_blocking(bool)`, `fall(duration)` (the visual starts 200px up and tweens down; `wall_shatter` at -6 dB on impact, then emits `landed`), `is_blocking()`.
- `localization/strings.csv` -- Add `PEGASUS_CLUE_1`, `PEGASUS_ONWARD`, `CAVERN4_ROCKS_HINT` and `SKY_ARCH_PROMPT` (`keys,he,en`, en empty) with the Notes wording, then rebuild with `--import`.
- `CREDITS.md:23-33` -- Add in-engine rows for `FallenRocks` and the `CloudPegasus` rainbow.
- Tests:
  - `tests/phase2_story3_test.gd` -- Add the new keys to the list at L72-81.
  - Same file, victory block (L383-405): raise the 5500 ms deadline for the longer pan, then walk the 4-step order.
  - Same file, L609-613: add `requires_interact`.
  - Same file, L1199-1212: the walk-in must stay in Room 5, then `ExitToCavern5._unhandled_input(interact)` goes.
  - Same file: append `_test_story9_after_pegasus` to `_run`.
  - `tests/story2_test.gd:88` -- Unchanged.

## Tasks & Acceptance

**Execution:**
- [x] `localization/strings.csv`, `CREDITS.md` -- New keys and credit rows -- REQ-28-F4, REQ-29-F7, REQ-30-F2, INV-3, INV-5.
- [x] `scripts/world/RoomExit.gd` -- `requires_interact` mode + `can_interact()` -- REQ-30, REQ-30-F1.
- [x] `scripts/world/RoomBase.gd` -- `shake_camera` helper -- REQ-29-F0.
- [x] `scenes/objects/FallenRocks.tscn`, `scripts/objects/FallenRocks.gd` -- Rock pile, fall, `landed` signal, hint -- REQ-29-F6..F8.
- [x] `scripts/boss/PegasusAltar.gd` -- Away state -- REQ-31-F3.
- [x] `scripts/world/Cavern4.gd`, `scenes/world/Cavern4.tscn` -- Victory keys, doorway pan step, `rocks.landed` → `shake_camera()`, rocks/exit/altar sync, onward line after the popup -- REQ-28, REQ-29, REQ-31-F3.
- [x] `scenes/objects/CloudPegasus.tscn`, `scripts/objects/CloudPegasus.gd`, `scenes/world/Room5.tscn`, `scripts/world/Room5.gd` -- Button sky arch with prompt, Pegasus cloud and Pegasus -- REQ-30, REQ-31.
- [x] `tests/phase2_story3_test.gd` -- Update the Story 3/8 blocks above, then add Story 9 checks for every matrix row. Checks: no clue before page 2 closes; clue colour; F7 (move input + `strike_count` unchanged); rocks block and the dash stays; `ר` leaves the rainbow-step cells; old and new flag states; fall-in at the arch stays; Pegasus cloud is a `PinkCloudTiles` cell 48px above the landing; the rock landing shakes the camera and leaves `camera.position` at zero after the pan; the arch and feed prompt rects don't overlap; feeding.

**Acceptance Criteria:**
- REQ-28-F2a: WHEN `PEGASUS_CLUE_1` shows, the dialogue text colour shall equal `DialogueBox.CLUE_TEXT_COLOR`.
- REQ-29-F0: WHEN the victory pan runs, its last step shall frame the Cavern 3 doorway while the rocks fall.
- REQ-29-F0: WHEN the rocks land, the camera shall shake briefly (about 3px for 0.35s) and settle back to rest.
- INV-4: WHEN all eight headless suites run, each shall print its OK line.

## Implementation Notes

- `shake_camera` settles to the camera's captured rest position, not `Vector2.ZERO`: `Player.tscn` sits the `Camera2D` at (0,-12), so zero would shift the view 12px. Position smoothing is paused during the shake (otherwise the speed-8 smoothing swallows a 3px jolt) and restored afterwards; `cancel_camera_pan` also ends a running shake at rest.
- `CloudPegasus` sprite sits at (0,-12), not (0,-20): its origin is the cloud top, while the altar's (0,-20) is relative to a dais whose top is at -8. Feet land on the cloud either way.
- The Pegasus cloud is `PinkCloudTiles` cols 36..40, row -5 (CloudPegasus at (616,-80)), placed in `Room5._build_tile_layers`, left of the sky-arch prompt (x 664..792) so the prompt never covers him.
- Victory pan adds a third step (1.0s move to the doorway, 1.6s hold); the rocks fall 0.5s on arrival and shake 3px for 0.35s. `_drop_rocks` nudges Lily to `from_cavern_3` if she somehow stands inside the pile (INV-4).
- Tests reach constants through instances (`world.dialogue_box.CLUE_TEXT_COLOR`, `c4.get_rect_shape_bounds`) because class-name references in a `SceneTree` test script fail to compile before autoloads exist.

## Plan Change Log

## Review Triage Log

### Pass 1 (quick lens): 0 high, 0 medium, 3 low, 2 false, 0 maybe-false

| # | Finding | Verdict | Route | Evidence / action |
|---|---------|---------|-------|-------------------|
| 1 | `Room5.tscn` sky-arch prompt (x 664..792, y -106..-86) covers CloudPegasus at (664,-80) whenever Lily is in the arch | low | patch | Confirmed from scene offsets; seen every arch use. Patched: Pegasus cloud moved to cols 36..40 row -5, CloudPegasus to (616,-80); test now also checks prompt vs Pegasus bounds. |
| 2 | Pegasus cloud height doesn't match the user's "1 tile lower" | false | reject | The plan first had row -6 (y -96); the user's review lowered it to row -5 (y -80), which is what the code has. Only the manual-check wording ("one tile above the landing cloud") was wrong; corrected. |
| 3 | `FallenRocks` boulders draw ~11px past the 28px collision, so Lily looks embedded | low | patch | Confirmed: (21,21) r3 + outline reaches local x 25. Patched: right-hand boulders kept within the collision edge. |
| 4 | `FallenRocks._draw` underside shade rect on half pixels | low | patch | Confirmed: radius*0.5 / 0.4 unrounded. Patched: position rounded. |
| 5 | Design Notes misstate why input stays off before the onward line | false | reject | No code defect: unlock and `show_dialogue` run in the same deferred batch, no physics frame between, and the test's `not player.input_enabled` check passes. Note text corrected. |

## Design Notes

- **Onward line after the popup:** `_on_rescue_finished` autosaves. If `clue_popup` is open, it connects `closed` (one-shot) to a deferred `_show_onward`, which returns unless the room is still `is_inside_tree()`. Otherwise it shows the line directly. World's own `closed` handler runs first and defers an input unlock; that unlock runs just before the deferred `_show_onward` in the same idle batch, and `show_dialogue` turns input straight back off, so no physics frame lets Lily move.
- **One flag:** `blocked = _rescued and not GameState.glade_hat_flight_played`, and `away = _rescued and glade_hat_flight_played`. `_apply_rescued_state` computes both on load, and `_drop_rocks` sets `blocked` live. Older saves that already landed are covered for free (REQ-29-F4).
- **Arch via `RoomExit`, not a Room 5 handler:** keeping the node keeps its tests and World's transition wiring. A flag on `RoomExit` gives any later archway the same behaviour.
- **`CloudPegasus` duplicates the altar's ~25-line feed code** rather than extracting it. There are two users, and the extraction would touch the tested dais scene.

## Verification

**Commands** (`G = C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe`):
- `G --headless --path . --import` -- expected: exit 0
- `G --headless --path . --script res://tests/phase2_story3_test.gd` -- expected: `PHASE2 STORY3 OK`
- `G --headless --path . --script res://tests/<suite>.gd` for `smoke_test`, `story2_test`, `story3_test`, `story4_test`, `phase2_story1_test`, `phase2_story2_test` and `phase2_story4_test` -- expected: each prints its OK line. If a run hangs, stop only that PID.

**Manual checks:**
- The story's Verify paragraph: watch the rocks fall on screen, read the four pages (yellow clue line, RTL nikud), see the hint by the rocks, feel the short shake when they land, see Pegasus in his rainbow on his cloud 48px (three tiles) above the landing cloud, and confirm the arch works only on `ק`.
