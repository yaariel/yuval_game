---
id: 7
type: story
title: "Cavern 4 storm clouds, lightning bolts, and longer boss pans"
parent: epic-crystal-caverns
covers: [REQ-24, REQ-25]
invariants: [INV-1, INV-2, INV-3, INV-5]
context: [_bmad-output/project-roadmap.md, _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: [3, 6]
refined: true
hitl: false
risk: low
---

# Cavern 4 storm clouds, lightning bolts, and longer boss pans

## Description

Cavern 4 makes its dangers explain themselves. A purple storm cloud sits behind the hat, and a cloud sits over each spotlight and drops a lightning bolt on every strike. The boss pans in Cavern 4 and Room 4 hold long enough for a young player to take them in.

## Requirements

- **REQ-24 — Hat storm cloud:** WHILE Cavern 4's hat is present, a purple storm cloud shall hover behind the hat.
- **REQ-24-F1 — Spotlight clouds:** WHILE a ceiling spotlight is armed, a purple storm cloud shall sit at the top of its column.
- **REQ-24-F2 — Telegraph darkens:** WHILE a spotlight telegraphs a strike, its cloud shall darken.
- **REQ-24-F3 — Bolt on every strike:** WHEN a spotlight strikes, a lightning bolt graphic shall appear in its column.
- **REQ-24-F4 — Clouds roll in:** WHEN the Beam-2 rage pan plays, the spotlight clouds shall roll in while the camera frames them.
- **REQ-24-F5 — Demo bolt:** WHEN the rage pan's demo strike plays, the demo spotlight shall show its cloud and bolt.
- **REQ-24-F6 — Still harmless:** IF a strike touches Lily, THEN Cavern 4 shall apply only the existing dizzy poof.
- **REQ-25 — Entry pan altar hold:** WHEN the Cavern 4 entry pan frames the altar, `RoomBase` shall hold for at least 1.0 seconds.
- **REQ-25-F1 — Entry pan hat hold:** WHEN the Cavern 4 entry pan frames the hat, `RoomBase` shall hold for at least 1.5 seconds.
- **REQ-25-F2 — Rage pan hold:** WHEN the Beam-2 rage pan frames the spotlights, `RoomBase` shall hold for at least 2.5 seconds.
- **REQ-25-F3 — Room 4 hold:** WHEN Room 4's Unicorn intro pan frames its target, `RoomBase` shall hold longer than 0.8 seconds and less than Cavern 4's hat hold.
- **REQ-25-F4 — Frozen throughout:** WHILE a lengthened pan plays, `RoomBase` shall keep hazards frozen and Lily's input disabled.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling), `INV-3` (Vocalized Hebrew RTL), `INV-5` (Unified pixel-art attribution).
- Must not change: the victory pan's timing; spotlight phase durations; zero text during the rage pan; Cavern 4's wall emitters.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-24 | Enter Cavern 4 | A purple storm cloud sits behind the hat | Manual run |
| REQ-24-F1, REQ-24-F4, REQ-24-F5 | Light Beam 2 | During the rage pan, clouds roll in over every spotlight; the demo strike shows a cloud and a bolt | Manual run |
| REQ-24-F2, REQ-24-F3 | Watch five strikes | Each cloud darkens during the warning; every strike shows a bolt, hit or miss | Manual run |
| REQ-24-F6 | Stand under a strike | Dizzy poof only; no health or Game Over | Headless test |
| REQ-25, REQ-25-F1, REQ-25-F2, REQ-25-F4 | Time the entry and rage pans | Altar >= 1.0 s, hat >= 1.5 s, rage >= 2.5 s; hazards frozen throughout | Headless test |
| REQ-25-F3 | Time Room 4's intro pan | Hold > 0.8 s and < Cavern 4's hat hold | Headless test |
| Regression | Run the Story 1 and Story 3 suites | Both pass, with Story 3's fixed pan deadlines extended to the new lengths | Headless suites |

Verify: Entering Cavern 4, the pan lingers on the altar and on the hat with its storm cloud. Lighting Beam 2 rolls clouds over every spotlight during a longer, text-free rage pan, and every strike drops a bolt. Room 4's Unicorn reveal holds longer than before but less than Cavern 4's.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, sections Pegasus 3-Direction Boss & Pink-Cloud Skylight Loop and AD-9

## Notes

- Decision (2026-12-21): After this story was built, the user asked for bigger clouds: about 56x24 pixels (was about 32x14). A spotlight's lamp hides once its cloud shows, and the column and bolt start at the cloud's base, so nothing draws on top of the cloud. Built in `2fcd17f`.
- Decision (2026-12-18): A bolt shows on every strike, not only on hits, so danger is visible before contact.
- Decision (2026-12-18): Hold lengths confirmed: altar 1.0 s, hat 1.5 s, rage 2.5 s, Room 4 about 1.2 s (today 0.5 / 0.8 / 1.5 / 0.8); tune after the playtest.
