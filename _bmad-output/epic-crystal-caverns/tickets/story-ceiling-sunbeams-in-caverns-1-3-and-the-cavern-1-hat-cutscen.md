---
id: 6
type: story
title: "Ceiling sunbeams in Caverns 1-3 and the Cavern 1 hat cutscene"
parent: epic-crystal-caverns
covers: [REQ-18, REQ-23]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
context: [_bmad-output/project-roadmap.md, _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: [5]
refined: true
hitl: false
risk: medium
---

# Ceiling sunbeams in Caverns 1-3 and the Cavern 1 hat cutscene

## Description

Caverns 1–3 move every light puzzle's emitter into the ceiling, so light comes from above, the way a child expects. On her first visit to Cavern 1, the evil wizard's hat shows Lily what a mirror does: it dashes into one to lock a Sun Door, then flies deeper in.

## Requirements

- **REQ-18 — Ceiling emitters:** WHERE a light puzzle sits in Caverns 1 to 3, its `LightEmitter` shall sit in the ceiling and shine downward.
- **REQ-18-F1 — Turning mirror:** WHERE a Caverns 1–3 puzzle needs a sideways beam, a `CrystalMirror` below the ceiling emitter shall turn the beam sideways.
- **REQ-18-F2 — Still solvable:** IF moving an emitter changes a Caverns 1–3 puzzle, THEN the puzzle shall stay solvable with Unicorn Dash and Star Blocks only.
- **REQ-18-F3 — Reset-safe:** IF Lily presses grounded `ר` in a reworked Caverns 1–3 room, THEN the room shall keep an open exit or reset path.
- **REQ-23 — Cutscene starts:** WHEN Lily first enters Cavern 1, Cavern 1 shall freeze Lily and play the hat cutscene.
- **REQ-23-F1 — Hat dashes:** During the cutscene, the evil wizard's hat shall dash into a `CrystalMirror` and flip it.
- **REQ-23-F2 — Beam leaves:** WHEN the hat flips the mirror, the beam shall leave its `SunCrystal`.
- **REQ-23-F7 — Door locks:** WHEN the beam leaves the `SunCrystal`, the linked `SunDoor` shall reappear.
- **REQ-23-F3 — Hat flies deeper:** WHEN the door has reappeared, the hat shall fly deeper into the caverns and leave the screen.
- **REQ-23-F4 — Lily resumes:** WHEN the hat leaves the screen, Cavern 1 shall return control to Lily.
- **REQ-23-F5 — Once only:** IF Lily re-enters Cavern 1 or loads a save after the cutscene, THEN Cavern 1 shall skip the cutscene.
- **REQ-23-F8 — No text:** WHILE the hat cutscene plays, Cavern 1 shall show no dialogue text.
- **REQ-23-F6 — Reset keeps the lock:** WHEN Lily presses grounded `ר` in Cavern 1, Cavern 1 shall restore the mirror angle the hat left.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution).
- Must not change: Cavern 4's wall emitters and three-beam altar; the Cavern 3 preview arch; Story 5's mirror, pulse, and sun visuals.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-18, REQ-18-F1 | Walk Caverns 1–3 | Every emitter sits in the ceiling; sideways beams start at a mirror under it | Manual run |
| REQ-18-F2, REQ-18-F3 | Solve each Caverns 1–3 puzzle without Double Jump, pressing grounded `ר` mid-puzzle | Each solves with Dash and blocks; `ר` never traps Lily | Headless suites + manual run |
| REQ-23 to REQ-23-F4, REQ-23-F7, REQ-23-F8 | New save, enter Cavern 1 | Lily freezes; the hat dashes into a mirror, the beam swings off the crystal, the door reappears, the hat flies off-screen deeper in; Lily can move again | Headless test + manual run |
| REQ-23-F5 | Leave and re-enter Cavern 1; reload the save | No cutscene | Headless test |
| REQ-23-F6 | After the cutscene, flip the mirror back, then press grounded `ר` | The mirror returns to the hat's angle and the door relocks | Headless test |
| INV-1 | Lily is near the hat during the cutscene | No hit, damage, or dizzy poof | Manual run |
| INV-5 | New hat-flight and ceiling-emitter art | Matches the 16x16 pixel-art scale and is listed in `CREDITS.md` | Manual review |

Verify: On a new save, Lily enters Cavern 1 and watches the hat dash into a mirror, lock the door, and fly away. She dashes the mirror back to reopen it, and every beam in Caverns 1–3 falls from the ceiling. All seven headless suites pass.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, sections RoomBase Grounded reset_chime, Screen-Space RoomHud & play_camera_pan() and AD-8

## Notes

- Decision (2026-12-18): The cutscene, not text, teaches mirrors; it plays only in Cavern 1.
- Decision (2026-12-18): Build the hat's fly-away motion so Story 8's glade sky flight can reuse it.
- Decision (2026-12-18): The cutscene shows no dialogue text, like the other boss pans.
- Decision (2026-12-18): The turning mirror under a ceiling emitter needs no protection from dashes; if Lily flips it she can flip it back.
