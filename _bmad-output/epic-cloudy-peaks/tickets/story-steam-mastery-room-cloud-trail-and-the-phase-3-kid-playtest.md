---
id: 5
type: story
title: "Steam mastery room, cloud trail, and the Phase 3 kid playtest"
parent: epic-cloudy-peaks
covers: [REQ-37, REQ-38, REQ-39, REQ-40]
okrs: [OKR-1]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5, INV-6]
context: [_bmad-output/project-roadmap.md, _bmad-output/phase3-greybox-playtest-results.md]
after: [4]
refined: true
hitl: true
risk: low
---

# Steam mastery room, cloud trail, and the Phase 3 kid playtest

## Description

An optional room for older players combines half gusts with a Star-Ride that reopens a leak, and rewards a trail of colourful little clouds. A person then runs the Phase 3 playtest with a 6–10-year-old.

## Requirements

- **REQ-37 — Mastery room:** An optional mastery room shall need a half gust and a Star-Ride that reopens a plugged leak.
- **REQ-37-F1 — Way to try again:** IF Lily is below and the block has gone home, THEN the room shall offer her a way to try again.
- **REQ-38 — Mastery room is optional:** WHEN Lily uses the mastery room's return archway, she shall go back to the room she came from.
- **REQ-38-F1 — Says it is optional:** A sign in the mastery room shall say that the challenge is optional.
- **REQ-38-F2 — Reset hint:** WHILE Lily is in the mastery room, the top banner shall say that `ר` returns the blocks.
- **REQ-39 — Cloud trail:** WHEN Lily finishes the mastery room, she shall unlock a trail of small clouds in various colours.
- **REQ-40 (OKR-1) — Phase 3 kid playtest:** WHEN the Phase 3 build is complete, a playtest with a 6–10-year-old shall record all five checklist results.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five actions plus the map), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution), `INV-6` (Gates hold against every ability).
- Must not change: the main path; the Cavern 6 vault.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-37, INV-6 | Play the intended solution; try the star with every ability and any woken mushroom nearby, but without the Star-Ride | Only the intended solution reaches it | Headless test with real inputs |
| REQ-37-F1, INV-4 | Press `ר` off the block at every stage | Lily can always start again | Headless test with real inputs |
| REQ-38, REQ-38-F1, REQ-38-F2 | Enter, read the sign and banner, leave unsolved, finish the main path | Lily returns to the summit; nothing else needs this room | Headless test |
| REQ-39 | Finish the room and equip the trail; reload | Small clouds in several colours trail behind her, also after a reload | Headless test + screenshot |
| REQ-40 (OKR-1) | Hand the finished build to a 6–10-year-old without coaching. Items: 1 crosses the first gap by holding glide; 2 plugs a leak on purpose to raise a plume; 3 connects the updrafts with the shrinking hat and vanishing sharks; 4 uses the Song to wake a mushroom after the shore; 5 opens the pause menu to look at the locket or map | At least 4 of 5 pass unassisted, recorded in `phase3-playtest-results.md` | Playtest run by a person |

Verify: Lily solves the mastery room only by Star-Riding off the plug and double-jumping from the half gust, equips the cloud trail at Room 1's mirror, and a child passes at least 4 of the 5 items in `phase3-playtest-results.md`.

## References

- parent — _bmad-output/epic-cloudy-peaks/epic-cloudy-peaks.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, section Phase 3: Biome 3
- playtest — _bmad-output/phase3-greybox-playtest-results.md, sections Decisions and Changes made after the playtest

## Notes

- Decision (2026-12-31): The room takes its layout from the playtested greybox (`scenes/greybox/SteamPlaytest.tscn`, room 2). Half gust 128px, star ledge 144px up. Star-Ride is too obscure for the main path, so it is used only here.
- Decision (2026-12-31): the entrance is off the summit, Peaks 3.
- Decision (2026-12-31): once both greybox rooms have real versions, this story deletes the greybox scenes and moves their tests to the real rooms.
- Decision (2026-12-31): item 5 also covers the Phase 2 retest that was still open, whether the player finds the pause menu.
