---
id: 1
type: story
title: "Climb into Cloudy Peaks: steam, leaks, and the first two rooms"
parent: epic-cloudy-peaks
covers: [REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06, REQ-07, REQ-08, REQ-09, REQ-10, REQ-11, REQ-12, REQ-13, REQ-14, REQ-15, REQ-41, REQ-42]
okrs: []
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5, INV-6]
context: [_bmad-output/project-roadmap.md, _bmad-output/phase3-greybox-playtest-results.md]
after: []
refined: true
hitl: false
risk: medium
---

# Climb into Cloudy Peaks: steam, leaks, and the first two rooms

## Description

Lily leaves Room 1's cloud terrace for a steaming volcano, learns to ride plumes over a floorless gap, plugs natural leaks with Star Blocks, and climbs two rooms to the summit's door. The dash gives up `ז` first, so the key is free for the Song.

## Requirements

- **REQ-01 — Dash leaves `ז`:** The dash action shall answer only to `ל` and its current gamepad button.
- **REQ-02 — Dash prompts:** Every dash prompt shall name `ל` as the only dash key.
- **REQ-02-F1 — Four prompts:** The mirror prompt, the Cavern 1 tutorial, the Unicorn's gift page and the wall prompt shall stop naming `ז`.
- **REQ-03 — Way into Cloudy Peaks:** WHEN Lily leaves Room 1's Cloudy Peaks terrace through its new exit, she shall arrive in Peaks 1.
- **REQ-03-F1 — Terrace sign:** Room 1's terrace sign shall point to Cloudy Peaks and no longer say "coming soon".
- **REQ-03-F2 — Way back:** WHEN Lily leaves Peaks 1 the way she came, she shall return to Room 1's terrace.
- **REQ-04 — Steam lifts a glide:** WHILE Lily glides inside an open vent's plume, the steam shall carry her up to the plume's top.
- **REQ-04-F1 — Walking through steam:** IF Lily enters a plume without holding jump, THEN the steam shall not lift her.
- **REQ-05 — Steam gives the second jump back:** WHEN Lily falls inside a plume, the steam shall restore her second jump.
- **REQ-06 — Teaching gap:** Peaks 1's first gap shall be crossable only by gliding in steam from vents that already work.
- **REQ-06-F1 — Two plumes:** The gap shall hold a short plume, then a tall plume that alone reaches the far ledge.
- **REQ-07 — Puff clouds instead of a floor:** IF Lily falls into the teaching gap, THEN the puff clouds shall make her dizzy and return her to the start ledge.
- **REQ-08 — Plugging a leak:** WHILE a `StarBlock` covers a leak, the vent on the same pipe shall blow a taller plume.
- **REQ-08-F1 — No lock in a leak:** A `StarBlock` in a leak shall stay movable.
- **REQ-09 — Reset reopens the leak:** WHEN Reset Chime returns a plugging `StarBlock`, the leak shall reopen.
- **REQ-10 — Sleeping bird:** WHEN the first leak in Peaks 1 is plugged, the bird asleep on its vent shall rise with the plume.
- **REQ-11 — Cracked rock lids:** WHEN Lily dashes into the cracked rock blocking a vent, the rock shall break for good and free the steam.
- **REQ-11-F1 — Broken for good:** Neither Reset Chime nor loading a saved game shall bring a broken rock back.
- **REQ-11-F2 — Boiling-pot lid:** WHILE a cracked rock blocks a vent, it shall tremble like the lid of a boiling pot.
- **REQ-12 — Warm volcano look:** Every Cloudy Peaks room before the shore shall show pink rock, soft steam puffs and glowing magma that Lily cannot reach.
- **REQ-13 — Peaks on the map:** WHEN Lily first enters a Cloudy Peaks room, the pause menu's map shall show it in the Cloudy Peaks colour.
- **REQ-14 — Two rooms up:** The main path shall climb from Peaks 1 through Peaks 2 to the summit.
- **REQ-14-F1 — Main-path plugs help:** Every plug the main path needs shall make its plume taller.
- **REQ-15 — Star-Ride stays optional:** The main path shall never require Star-Ride.
- **REQ-41 — Right to left:** Lily shall enter each main-path Cloudy Peaks room on its right side and head left toward the shore.
- **REQ-41-F1 — Map to the left:** The pause menu's map shall draw the Cloudy Peaks rooms to the left of Room 1.
- **REQ-42 — Cloud platforms:** Some platforms in the Cloudy Peaks rooms shall be clouds floating over the mountainside.
- **REQ-42-F1 — Safe clouds look different:** Clouds Lily can stand on shall look clearly different from the puff clouds that make her dizzy.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five actions plus the map), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution), `INV-6` (Gates hold against every ability).
- Must not change: how the dash feels; Room 1's other clouds, chests and signs; movement in rooms without steam.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 | Press `ז`, `ל` and the gamepad dash button after the Unicorn rescue | `ז` does nothing; the other two dash | Headless test with real inputs |
| REQ-02, REQ-02-F1 | Open each dash prompt and read the string table | Every one names `ל` only, in vocalized Hebrew; the prompt suite passes | Headless test |
| REQ-03, REQ-03-F1, REQ-03-F2, REQ-13 | Walk out of the terrace exit, open the map, walk back | Lily arrives in Peaks 1, the map shows it in the new colour, and the way back lands on the terrace | Headless test |
| REQ-04, REQ-04-F1, REQ-05 | Enter a plume with and without jump held; tap jump repeatedly, then jump once at the top | Lily rises only while holding; the last jump still works | Headless test with real inputs |
| REQ-06, REQ-06-F1, REQ-07 | Try the gap with jump, double jump and dash; cross by gliding; fall in at several points, also between the plumes | Only a glide that uses the tall plume crosses; every fall ends on the start ledge | Headless test with real inputs |
| REQ-08, REQ-08-F1, REQ-09, REQ-10 | Push the block onto the leak, pull it off, push it back, press `ר` | Plume and bird rise and sink with the leak; the block never locks; `ר` reopens the leak | Headless test with real inputs |
| REQ-11, REQ-11-F1, REQ-11-F2 | Watch the cracked rock, dash into it, press `ר`, save, reload | It trembles, breaks, and never returns | Headless test + screenshots |
| REQ-41, REQ-41-F1 | Enter each room from the one before; push the leak block leftward; open the map | Lily enters on the right, facing left; the mirrored puzzles work; the rooms sit left of Room 1 | Headless test with real inputs + screenshot |
| REQ-42, REQ-42-F1 | Stand on a cloud platform; compare it with the puff clouds | It holds Lily, and the two kinds are easy to tell apart | Headless test + screenshots |
| REQ-14, REQ-14-F1, REQ-15, INV-6 | Try each gate with every ability and combinations of them, without its puzzle | No gate opens; the intended route needs no Star-Ride | Headless test with real inputs |
| REQ-12 | Look at both rooms in the running game | Pink rock, soft puffs, unreachable magma; prompts are readable | Screenshots + manual run |

Verify: On a save with Pegasus free, Lily leaves Room 1's terrace, glides across the two-plume gap, wakes the bird's vent by plugging the leak, dashes through a trembling cracked rock in Peaks 2, and reaches the exit toward the summit; `ז` no longer dashes.

## References

- parent — _bmad-output/epic-cloudy-peaks/epic-cloudy-peaks.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, section Phase 3: Biome 3
- playtest — _bmad-output/phase3-greybox-playtest-results.md, sections Decisions and Changes made after the playtest

## Notes

- Decision (2026-12-31): Peaks 1 mirrors the approved greybox (`scenes/greybox/SteamPlaytest.tscn`, room 1), because Lily now travels right to left: 352px gap, puff clouds, short plume then tall plume, then the leak and the bird. The user played the final version and approved it on 2026-12-31.
- Decision (2026-12-31): a vent's blockage is a new cracked rock that trembles like a boiling pot's lid, not the caverns' crystal wall the greybox borrowed.
- Decision (2026-12-31): the dash loses `ז` in this story, before the Song exists, so players have time to get used to `ל`.
- Decision (2026-12-31): falling in steam gives the second jump back (added after the playtest, where tapping jump used it up early).
