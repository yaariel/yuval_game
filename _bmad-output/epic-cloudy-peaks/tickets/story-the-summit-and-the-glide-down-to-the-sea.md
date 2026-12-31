---
id: 2
type: story
title: "The summit and the glide down to the sea"
parent: epic-cloudy-peaks
covers: [REQ-12, REQ-13, REQ-15, REQ-16, REQ-17, REQ-18, REQ-41, REQ-42]
okrs: []
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5, INV-6, INV-7]
context: [_bmad-output/project-roadmap.md, _bmad-output/phase3-greybox-playtest-results.md]
after: [1]
refined: true
hitl: false
risk: medium
---

# The summit and the glide down to the sea

## Description

Lily reaches the summit, sees the sea and the castle for the first time, and glides down two rooms on the volcano's far side to the shore's door, using the steam puzzles she learned on the way up.

## Requirements

- **REQ-12 — Warm volcano look:** Every Cloudy Peaks room before the shore shall show pink rock, soft steam puffs and glowing magma that Lily cannot reach.
- **REQ-13 — Peaks on the map:** WHEN Lily first enters a Cloudy Peaks room, the pause menu's map shall show it in the Cloudy Peaks colour.
- **REQ-15 — Star-Ride stays optional:** The main path shall never require Star-Ride.
- **REQ-16 — Summit view:** The summit room, Peaks 3, shall show the sea and the castle in its background.
- **REQ-16-F1 — A moment to look:** WHEN Lily first enters the summit, a short camera pan shall show the sea and the castle.
- **REQ-16-F2 — Pan interrupted:** IF the player quits during the summit pan, THEN the pan shall play again on the next visit.
- **REQ-17 — Two rooms down:** The main path shall glide down from the summit through Peaks 4 and Peaks 5 to the shore.
- **REQ-17-F1 — Never stranded:** WHILE Lily is in Peaks 4 or Peaks 5, she shall always have a way on to the shore.
- **REQ-18 — Sea is background:** The sea shall be background only, with no water Lily can enter.
- **REQ-41 — Right to left:** Lily shall enter each main-path Cloudy Peaks room on its right side and head left toward the shore.
- **REQ-42 — Cloud platforms:** Some platforms in the Cloudy Peaks rooms shall be clouds floating over the mountainside.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five actions plus the map), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution), `INV-6` (Gates hold against every ability), `INV-7` (One-time scenes survive quitting).
- Must not change: Peaks 1 and Peaks 2 beyond the summit doorway. The hat must not appear here.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-16, REQ-16-F1, REQ-16-F2, INV-7 | Enter the summit for the first time; reload the autosave during the pan; enter again after it ends | The pan plays, replays after the reload, then never again | Headless test + screenshot |
| REQ-17, REQ-15 | Play the intended route from the summit to the shore's door | Lily arrives without Star-Ride | Headless test with real inputs |
| REQ-17-F1, INV-4 | Press `ר` at every stage of each puzzle, and leave and re-enter each room part-solved | Lily is never stuck | Headless test with real inputs |
| INV-6 | Try each gate with every ability, without its puzzle | No gate opens | Headless test with real inputs |
| REQ-18 | Look for the sea in every room that shows it | It is behind the rock; no room lets Lily enter it | Screenshots + manual run |
| REQ-12, REQ-13, REQ-41, REQ-42 | Enter and look at each room, then open the map | Lily enters on the right; some platforms are clouds; same warm look as Story 1; Peaks 3, 4 and 5 on the map | Screenshots + headless test |

Verify: From Peaks 2 Lily enters the summit, sees the sea and castle, solves her way down Peaks 4 and Peaks 5 without Star-Ride, and reaches the shore's door; the map shows all three rooms.

## References

- parent — _bmad-output/epic-cloudy-peaks/epic-cloudy-peaks.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, section Phase 3: Biome 3
- playtest — _bmad-output/phase3-greybox-playtest-results.md, sections Decisions and Changes made after the playtest

## Notes

- Decision (2026-12-31): the drops down may be one-way. The way back up opens with the Song in Story 4, so these rooms leave space for mushrooms.
- Decision (2026-12-31): a short camera pan shows the summit view on the first visit.
- Decision (2026-12-31): the shore's door stays shut until Story 3 builds the shore.
