---
title: 'Optional Star-Ride Prism Vault and Phase 2 kid-playtest gate'
type: feature
ticket: '4'
created: '2026-12-21'
status: built
baseline_revision: '66167ca62b48db83d710d91323bf4c9ec95c873d'
route: full
route_source: auto
risk: low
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

**Traces:** REQ-16, REQ-16-F1, REQ-16-F2, REQ-16-F3, REQ-17, OKR-1, INV-1, INV-2, INV-3, INV-4, INV-5, INV-6

**Problem:** Phase 2 has no optional mastery room that teaches Star-Ride, and the Phase 2 kid-playtest gate (OKR-1) has not run.

**Approach:** Add Cavern 6, the Star-Ride Prism Vault. It is entered by an interact arch in Cavern 3, east of the solved Sun Door. Inside, a plugged 1-tile pit teaches Star-Ride without words. A sealed two-door airlock then needs one block locked on a Moon Button, which lets the beam through, and a Star-Ride on the other block to reach the Rainbow Prism Trail chest. The playtest results file is set up for the human-run kid playtest.

## Boundaries & Constraints

**Always:**
- INV-1, INV-2, INV-3, INV-4, INV-5, INV-6.
- Every player-facing string is a vocalized-Hebrew CSV key.
- Every gate in Cavern 6 is a solid barrier, a ≥160px 1-tile shaft or a Sun Door; none relies on jump height or gap width.
- Both Star-Ride pedestals have ≥48px headroom above the block's top.
- Every reachable floor in Cavern 6 has a return arch or a Star-Ride out, so Lily is never stuck.
- New visuals are listed in `CREDITS.md`.

**Never:**
- No riddle text explaining Star-Ride.
- Cavern 6 is never required to rescue Pegasus or to reach Cloudy Peaks.
- No change to the rules of the existing light puzzles, or to the layout of Caverns 1–5 beyond adding the arch to Cavern 3.
- The tests must not fake the kid-playtest scores.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| REQ-16-F1 | Plugged lip | Lily has dash and flight. She tries to walk, jump, glide or air-dash past Block 1 into the pit mouth, and tries to pull Block 1 west | Lily never enters the pit while Block 1 sits on P1. Block 1 cannot be pulled west off P1 | Pulling stops at once, and Lily keeps her grip without drifting |
| REQ-16-F1 | Pit tutorial | Push Block 1 east into the pit, drop onto it, try Double Jump, Glide, Air-Dash and mid-air `ר`, then grounded `ר` | Block 1 falls to the pit foot. Lily cannot climb back to the mouth. Mid-air `ר` does nothing. Grounded `ר` returns Lily and the block to P1, with ≥48px headroom, and the mouth is plugged again | — |
| REQ-16 | Beam gate | Block 1 pushed onto the lower Moon Button | The button locks and the Moon Wall over the ceiling emitter opens. The beam hits mirror M: `\` lights crystal B, so door B opens and door A stays closed | — |
| REQ-16-F2 | Drop the twin | With the button locked, Lily dash-flips M to `/` | Door A (the chamber's floor hatch) opens and Block 2 falls down chute 2 to the lower floor. Door B closes | — |
| REQ-16 | Sealed airlock | Mirror at `\` (A sealed, B open). Lily stands on Block 2 and presses grounded `ר` | Lily and Block 2 Star-Ride onto P2 inside the sealed chamber. She walks through B and opens the chest, which unlocks `trail_prism` | — |
| INV-6 | Flight cheese | Lily has flight and A is open or closed. She double jumps, glides and air-dashes from the lower floor or from Block 2 up chute 2 or the pit | She reaches neither the chamber nor the corridor. The chamber's floor, ceiling and doors stay solid while closed | — |
| REQ-16-F2 | Wrong order | After Block 2 drops, Lily presses `ר` while not standing on it. Separately, she pushes Block 2 onto the already-locked button | `ר` sends Block 2 back onto P2, and flipping to `/` drops it again. The used button does not lock Block 2 | Retrying never softlocks |
| INV-4 | Stranded low | Before the lock, Lily presses `ר` off the block at the pit foot, so Block 1 returns to P1 | The lower-floor return arch takes her back to Cavern 3 | — |
| REQ-16-F3 | Arch and exit | Cavern 3 solved; Lily presses `ק` at the vault arch, reads the sign, then presses `ק` at any return arch | Cavern 6 loads at `from_cavern_3`, and the map shows `cavern_6`. The sign says in vocalized Hebrew that the trial is optional. Each return arch loads Cavern 3 at `from_cavern_6` | The arch is unreachable until Cavern 3's Sun Door has been passed |
| REQ-16-F3 | Reward equips | `trail_prism` is unlocked; equip it at Room 1's Dress-Up Mirror | Lily's live trail turns into rainbow star particles | — |
| REQ-17 / OKR-1 | Kid playtest | A human runs the Phase 2 playtest | `phase2-playtest-results.md` has all 5 items and a pass/fail score for each, filled in by the human. Passable means at least 4 of 5 | The build stops at `built`, and only the human marks the gate |

</frozen-after-approval>

## Code Map

- `scripts/world/Cavern3.gd`, `scenes/world/Cavern3.tscn` -- add a `VaultArch` Area2D at about (568,224), east of `SunDoorC3` (536,224). Copy Room 3's `StarShrineArch`: an `OptionalBadge` with the existing `SHRINE_OPTIONAL_BADGE` and a prompt with the new `VAULT_ENTER_PROMPT`. Add spawn `from_cavern_6` at (568,224). Leave the existing puzzle nodes and tiles as they are.
- `scripts/world/Room3.gd:17-80`, `scripts/world/Room6.gd:37,69` -- the pattern for arch prompt, interact and transition: `Loc.configure_world_prompt`, track the player in the area, `_world.request_transition(path, spawn)`. Interact is allowed only when input is on and Lily is in IDLE_RUN.
- `scripts/world/RoomBase.gd:205-243` -- Star-Ride is grounded-only already: `reset_unpinned_blocks` → `p.star_ride_to(home + (0,-16))` when the block Lily stands on has moved more than 2px. Reuse it as is.
- `scripts/objects/MoonButton.gd:50` -- `_try_lock_with_block` refuses a block whose `home_position.y` is more than 24px from the button. Make the 24 an `@export var max_home_offset_y := 24.0`. The vault sets it to 400.
- `scenes/objects/StarBlock.tscn:30` -- the block mask is 101. Add layer 9 (`block_stop`, 256) so it becomes 357. Name the layer in `project.godot`. Lily's mask (101) and the beam mask (165) stay as they are.
- `scenes/objects/SunDoor.tscn` -- the door is 16x48, with its origin at the bottom centre. It never entombs a body: the close waits while the 18x48 doorway is occupied. Door A stands upright inside chute 2 as a 3-tile plug, and Block 2 rests on its top.
- `scripts/objects/CrystalMirror.gd:61` -- `reflect`: a beam going down hits `/` and goes left, hits `\` and goes right.
- `scripts/world/TileKit.gd` -- `ensure_cavern_tilesets`, `fill_column` and `place_solid_platform`. Cavern 6 fills its rectangle with solid tiles and erases cells for the open spaces.
- `scripts/world/RoomGraph.gd` -- add `cavern_6`: caverns biome, `MAP_ROOM_CAVERN_6`, `map_pos (7,2)`, connections `["cavern_3"]`. Add `cavern_6` to Cavern 3's connections and to `ROOM_ORDER`.
- `scripts/player/OutfitCatalog.gd:88-100`, `scripts/player/DressUpController.gd:50-80` -- add `trail_prism` with `"rainbow": true`. When it is set, `_apply_trail` gives the particle material a rainbow `color_ramp`.
- `scenes/objects/TreasureChest.tscn` -- set `chest_id`, `reward_outfit_id` and `dialogue_key` on the instance, as Room 6's `StarTrailChest` does.
- `localization/strings.csv` -- the format is `KEY,"vocalized he",`.
- `tests/phase2_story3_test.gd:8-41,1000-1060`, `tests/phase2_story2_test.gd:602-725` -- helpers to copy: `_check`, `_step_physics`, `_load_and_settle`, `_physics_jump`, real pushes (hold `interact` plus a direction), `room._unhandled_input(_action_event("reset_chime"))`.

**Cavern 6 grid** (30×27 tiles, `camera_bounds Rect2i(0,0,480,432)`; row r has its top at y=16r):

| Piece | Cells / position |
|---|---|
| Upper corridor | Cols 1–10, rows 1–7 open. Floor row 8 (y=128). Spawn `from_cavern_3` (56,128). EntryArch (40,128). Sign (88,128) |
| P1 / Block 1 | (168,128), col 10. `BlockStop1` is a StaticBody on layer 256, 4×16, at x 156–160, y 112–128 |
| Pit mouth and shaft | Col 11 is open from y=104 down to the lower chamber. `PitLip` is a StaticBody, layer 1, 16×8, at y 96–104, with solid tiles above it. The shaft runs rows 8–17 and is 256px deep from the mouth floor to the lower floor |
| Lower chamber | Cols 1–28, rows 18–23 open. Floor row 24 (y=384). LowerArch (40,384) |
| Lower Moon Button | (104,384), col 6. Key `cavern_6:prism_moon`. `linked_block_path` is Block 1. `max_home_offset_y` is 400 |
| Emitter and Moon Wall | Ceiling niche at col 20, rows 13–17. Emitter (328,216) shines down. MoonWall (328,288), same key, fills the niche |
| Mirror M | (328,376), `angle_state=1` (`\`) |
| Crystal A / B | A at (248,376), col 15, opens door A. B at (408,376), col 25, opens door B |
| Chute 2 | Col 27, rows 11–17 open. Door A is a SunDoor at (440,176), cells y 128–176 |
| Sealed chamber | Cols 24–28, rows 3–7. Floor row 8, except col 27 where door A is. P2 / Block 2 at (440,128). Ceiling row 2, 64px above the block's top |
| Door B | SunDoor at (376,128), col 23. Col 23 rows 3–4 stay solid |
| Treasure room | Cols 17–22, rows 3–7, floor row 8. `PrismChest` (344,128). TreasureArch (296,128) |

## Tasks & Acceptance

**Execution:**
- [x] `project.godot`, `scenes/objects/StarBlock.tscn`, `scripts/objects/MoonButton.gd` -- add layer 9 `block_stop` to the block mask, and the `max_home_offset_y` export -- these let the plug and the lower button work without changing other rooms
- [x] `scenes/world/Cavern6.tscn`, `scripts/world/Cavern6.gd` -- build the grid above, with its nodes, the `PitLip`, `BlockStop1`, three return arches (`VAULT_RETURN_PROMPT`) and the entry sign (`VAULT_SIGN_OPTIONAL`). Class `Cavern6`, `room_id cavern_6`. Return arches go to Cavern 3 at `from_cavern_6` -- this is the vault itself
- [x] `scenes/world/Cavern3.tscn`, `scripts/world/Cavern3.gd` -- add the vault arch, its badge and prompt, and the `from_cavern_6` spawn. Add `use_vault_arch()` for tests -- this is the entry
- [x] `scripts/world/RoomGraph.gd` -- add the `cavern_6` node and link -- puts the vault on the map
- [x] `scripts/player/OutfitCatalog.gd`, `scripts/player/DressUpController.gd` -- add `trail_prism` and the rainbow ramp -- this is the reward
- [x] `localization/strings.csv` -- add `MAP_ROOM_CAVERN_6`, `VAULT_ENTER_PROMPT`, `VAULT_RETURN_PROMPT`, `VAULT_SIGN_OPTIONAL`, `OUTFIT_TRAIL_PRISM` and `CHEST_TRAIL_PRISM_FOUND`, in vocalized Hebrew -- needed for INV-3
- [x] `CREDITS.md` -- add rows for the vault arch, `PitLip`, the prism chest reuse and the rainbow trail -- needed for INV-5
- [x] `tests/phase2_story4_test.gd` -- real-physics checks for every matrix row except REQ-17, plus checks for string keys and nikud, credits rows and the map node -- proves the vault
- [x] `_bmad-output/epic-crystal-caverns/phase2-playtest-results.md` -- a template: tester age, date, the 5 checklist items from the ticket with pass/fail and notes left blank, a total, the OKR-1 band, and item 1's REQ-20 decision -- this is the HITL gate

**Acceptance Criteria:**
- INV-6: WHILE `pegasus_flight` and `unicorn_dash` are unlocked, Lily shall not reach the sealed chamber without a grounded `ר` Star-Ride on Block 2.
- INV-4: WHEN Lily stands on any reachable floor of Cavern 6, she shall have a Star-Ride or a return arch that gets her out.
- REQ-16-F3: WHEN Cavern 6 runs, the main path from Cavern 3 to Cavern 4 shall stay unchanged and pass all existing suites.

## Implementation Notes

- Built by the implementer as planned, with the deviations recorded in the Plan Change Log. All eight suites pass, and `phase2_story4_test` prints `PHASE2 STORY4 OK`.

## Plan Change Log

- Review pass 1 (no loopback): the Code Map said the shared changes would leave other rooms unchanged. The implementer added two mechanisms the plan did not name, and both are kept and recorded here.
  - `StarBlock.slide_by` now undoes a blocked slide under 0.1px. The frozen matrix row "Lily keeps her grip without drifting" required it, and re-deriving would produce the same code.
  - Cavern 6 drops blocks down the 1-tile shafts on block-only mask 256, onto `PitFloor` and `ChuteFloor`. A flush push otherwise left the block resting on a 0.08px sliver.
  - KEEP: both mechanisms, the Moon Button lock gate on Cavern 3's `VaultArch`, and the 20px arch areas.
- User redesign after build (2026-12-22): the pit must force the Star-Ride lesson. This supersedes the Cavern 6 grid, the Moon Button, the MoonWall, Block 2, chute 2, doors A and B, the sealed chamber and `LowerArch` described above.
  - The pit is a sealed dead end (cols 8-16, rows 18-23). It holds only the emitter (264,376) shooting west into Mirror M (248,376), which starts at `/` and sends the beam into the floor.
  - A Unicorn Dash flips M to `\`, so the beam lights `PrismCrystal` (248,296) in the pit ceiling. The crystal opens `SunDoor` (200,96), up by the entrance past the lip.
  - The only way in is still to push Block 1 down the shaft and drop onto it. The only way out is a grounded ר while standing on it. In the pit, `Cavern6.reset_unpinned_blocks` refuses a ר pressed off the block and emits `pit_reset_refused`, so Lily is never stranded below.
  - Col 11 is now open above the lip (rows 3-5). Lily hops from Block 1 onto the lip and walks through the door into the treasure room (cols 13-20, rows 1-5, floor y=96). The chest is at (280,96) and `TreasureArch` at (312,96).
  - `MoonButton.max_home_offset_y` was removed: nothing uses it now. `ChuteFloor` was removed. The shaft-fall mechanism now serves only the pit.
- User redesign, second pass (2026-12-22). This supersedes the pit chamber and the ר refusal from the entry above.
  - The pit is a 1-tile shaft (col 11, rows 8-23) all the way down to the floor at y=384.
  - Mirror M sits in an east-wall niche at (200,360), two tiles above the floor: Lily's height while she stands on the block. The emitter is behind it at (216,360) and shines west. M starts at `\`, which sends the light up into the wall.
  - The sensor `PrismCrystal` is under M at (200,376). A dash from on top of the block flips M to `/`, so the light goes down, lights the sensor and opens `SunDoor`.
  - Lily can never step off the block in the shaft, so the ר refusal (`pit_reset_refused`) was removed as unneeded.
- User redesign, third pass (2026-12-22): no room-specific movement rules. The prompts are hidden only through new per-instance exports. This supersedes `BlockStop1` and the upper layout above.
  - The block sits on P1 at (168,176), one tile into a tunnel 48px below the entrance floor. The only way down to it is a 1-tile hole (col 9), walled in at col 8, so a pull west has at most 6px of slack. `BlockStop1` was removed.
  - The tunnel ceiling has a gap only above P1, capped by one one-way ledge (col 10, row 8) flush with the corridor floor. Star-Ride uses the standard landing on top of the block, and Lily jumps up through the ledge. From above, the ledge holds her at the corridor floor.
  - `PitLip` (184,148) keeps the pit mouth 24px tall. Lily's run from the corridor can carry her onto the block's top through the hole, but the lip still stops her there.
  - The emitter moved one tile further behind Mirror M, to (232,360). The sensor moved one tile further down, to (200,392).
  - `MirrorLintel` (8px, at (200,346)) replaces the tile over M's niche. The niche was exactly Lily's height, and her head clipped that tile by about 0.1px, which stopped the dash against the wall instead of the mirror.
  - `StarBlock.show_prompt` and `CrystalMirror.show_prompt` were added (default true). The vault sets both to false.
  - The SunDoor is at (216,128) in the corridor, the chest at (280,128) and `TreasureArch` at (328,128).
- User redesign, fourth pass (2026-12-22):
  - The tunnel runs one more tile east of P1 (col 11) before the pit mouth (col 12). A full ceiling tile now sits on both sides of the one-way ledge, and `PitLip` (32x8 at (192,148)) spans both tunnel tiles.
  - The pit is 3 tiles shallower: 160px below the block level, with its floor at y=336. The room is now 30x24 tiles, and `camera_bounds` is 480x384.
  - Mirror M is at (216,312), the emitter at (248,312) and the sensor at (216,344). The SunDoor is at (232,128), the chest at (296,128) and `TreasureArch` at (344,128).
  - `MirrorLintel` was removed (it looked odd). In its place, `Player._process_dash` gained a general fallback: when a dash is stopped by a wall, it flips a `CrystalMirror` touching Lily 1px ahead. That covers a mirror set flush with a wall tile where the tile is reported as the collider. Every room gets this.
- User redesign, fifth pass (2026-12-22):
  - One more tunnel tile west of P1 (col 9, under the new `TunnelLip`), so the block has tunnel on both sides. The hole moved to col 8 and the wall to col 7. A pull west can now move the block back at most one tile, and it still blocks the way (the test proves it with flight from the hole).
  - The pit stays at 160px, and the room is back to 30x27.
  - The planned two-block airlock (AD-11, REQ-16 / REQ-16-F2) now sits between the corridor `SunDoor` and the treasure:
    - **Lower hall:** past the door is a landing, then a 2-tile drop (cols 17-18) into the lower hall (cols 17-28, floor y=384).
    - **Moon Button and light:** `StarBlock2`, on its pedestal at (344,384), is pushed west onto the `MoonButton` at (312,384). That opens the `MoonWall` under the `HallEmitter` at (392,216).
    - **Mirror M2** at (392,376) starts at `\`, which lights `CrystalB` at (424,376) and so `SunDoorB` at (392,128). At `/` it lights `CrystalA` at (376,376) and so `SunDoorA` at (440,176), the floor hatch of the sealed chamber. `StarBlock3` on P3 (440,128) then drops down chute 3 (col 27) onto `ChuteFloor`.
    - **Star-Ride:** with M2 back at `\`, a grounded ר on `StarBlock3` Star-Rides Lily onto P3. She walks through door B to the chest at (368,128) and `TreasureArch` at (336,128).
    - **Exits and safety:** `LowerArch` at (280,384) leads back to Cavern 3. Only `StarBlock2` can lock the button, because `StarBlock3`'s pedestal is 256px above it.
  - The shaft-fall code now handles both shafts, and chute 3 drops only while door A is open. Every vault block and mirror hides its prompt.
- User redesign, sixth pass (2026-12-22): the airlock hall is on the entrance level, with no drop, and `LowerArch` was removed.
  - The whole vault moved down 10 rows, so the room is now 30x33 tiles with `camera_bounds` 480x528. The pit puzzle is unchanged apart from the offset: corridor floor y=288, P1 (168,336), pit floor y=496.
  - The hall (cols 15-28, rows 12-17) has its floor at y=288, the same as the corridor. Lily leaves it the way she came, through the open SunDoor.
  - `StarBlock2` starts on its own pedestal at (296,288), west of the `MoonButton` at (328,288), so Lily pushes it east as she arrives.
  - The `HallEmitter` is at (392,120) and the `MoonWall` at (392,192). M2 is at (392,280), `CrystalA` at (376,280) and `CrystalB` at (424,280).
  - The sealed chamber and the treasure room are raised to floor y=80. `SunDoorA` (440,128) is the hatch, 160px above the hall floor. `SunDoorB` is at (392,80), P3 at (440,80), the chest at (368,80) and `TreasureArch` at (336,80).
  - The button key is now `cavern_6:airlock_moon`. Saves from the first vault build already hold `cavern_6:prism_moon` as locked, which put the block on the button before the player touched it.

## Review Triage Log

- Pass 1 (quick): 0 high, 0 medium, 3 low, 4 false. 2 patched, 5 rejected.
  - low / patch: `_test_vault_layout` checked shaft depth with a check that could never fail. It now measures the depth from SolidTiles.
  - low / patch: the CREDITS "Vault arch" row called Cavern 3's `VaultArch` recoloured blue. It keeps the purple and gold of `StarShrineArch`, and the row now says so.
  - low / reject: `Cavern6._release_grab_on` reads `Player._grabbed_block`. This is cosmetic coupling, and fixing it would add a public getter.
  - false: the global `slide_by` change does not alter play elsewhere. It only undoes sub-0.1px blocked shuffles, and all suites pass. It is recorded in the Plan Change Log.
  - false: the "pushes Block 2 onto the locked button" row cannot happen with a real push, because Mirror M physically stops the push, and the test proves that stop. The used-button refusal is still exercised.
  - false: the Cavern 3 gate. The arch sits behind SunDoorC3's wall, and the lock check only adds a second gate on top. Story 2's suite already covers the door's spatial barrier.
  - false: return arches refusing use while a block is adjacent copies Room 6's `_can_use_shrine_interactable` (`Room6.gd:59`), and a grounded `ר` clears it.

## Design Notes

- **Moon Button role.** The ticket does not say what the button does. AD-11 lists Moon Walls as vault gates, so the lock opens the beam. That makes Block 1 the one that gets locked, because the button is used up after one lock, and Block 2 the twin that is dropped and ridden. Once the lock is saved, the pit stays empty on later visits. That is safe: Lily falls to the lower floor, where door A, Block 2 and the lower arch all wait.
- **Plug geometry.** The tunnel is 24px tall: Block 1 (16px) and a walking Lily (16px) fit, but Lily standing on the block (her head at y=96) hits the 8px lip. That forces the push. `BlockStop1` collides only with blocks, so a pull west leaves the block on P1.
- **Door A as a hatch.** The standard upright door fills the 1-tile chute, so it can be reused without rotating it. Its doorway check keeps it open while Block 2 is still falling past.

## Verification

**Commands:**
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --import` -- expected: exit 0
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless -s tests/phase2_story4_test.gd` -- expected: `PHASE2 STORY4 OK`
- Run each suite: `tests/phase2_story3_test.gd`, `phase2_story2_test.gd`, `phase2_story1_test.gd`, `story2_test.gd`, `story3_test.gd`, `story4_test.gd`, `smoke_test.gd` -- expected: each prints OK

**Manual checks:**
- Play the vault by hand in both orders, then run the kid playtest and fill in `phase2-playtest-results.md`. Both are the human's to do.
