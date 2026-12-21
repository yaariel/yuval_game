---
id: 6
type: story
title: "Ceiling sunbeams in Caverns 1-3, the Cavern 1 mirror tutorial, and re-readable tutorial signs"
parent: epic-crystal-caverns
covers: [REQ-18, REQ-23, REQ-27]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
context: [_bmad-output/project-roadmap.md, _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: [5]
refined: true
hitl: false
risk: low
---

# Ceiling sunbeams in Caverns 1-3, the Cavern 1 mirror tutorial, and re-readable tutorial signs

## Description

Caverns 1–3 move every light puzzle's emitter into the ceiling, so light comes from above, the way a child expects. On her first visit to Cavern 1, a one-time tutorial explains mirrors, the same way Room 2's tutorial explains Star Blocks. A sign in Room 2 and a sign in Cavern 1 let her read each tutorial again whenever she wants.

## Requirements

- **REQ-18 — Ceiling emitters:** WHERE a light puzzle sits in Caverns 1 to 3, its `LightEmitter` shall sit in the ceiling and shine downward.
- **REQ-18-F1 — Turning mirror:** WHERE a Caverns 1–3 puzzle needs a sideways beam, a `CrystalMirror` below the ceiling emitter shall turn the beam sideways.
- **REQ-18-F2 — Still solvable:** IF moving an emitter changes a Caverns 1–3 puzzle, THEN the puzzle shall stay solvable with Unicorn Dash and Star Blocks only.
- **REQ-18-F3 — Reset-safe:** IF Lily presses grounded `ר` in a reworked Caverns 1–3 room, THEN the room shall keep an open exit or reset path.
- **REQ-23 — Mirror tutorial:** WHEN Lily first enters Cavern 1, Cavern 1 shall open a one-page mirror tutorial dialogue.
- **REQ-23-F1 — Once only:** IF Lily re-enters Cavern 1 or loads a save after the tutorial, THEN Cavern 1 shall skip the tutorial.
- **REQ-23-F2 — No banner:** WHILE Lily plays Cavern 1, the top bar shall show no banner.
- **REQ-27 — Re-readable signs:** Room 2 and Cavern 1 shall each hold a `Signpost` that replays that room's tutorial when Lily reads it.
- **REQ-27-F1 — Same words:** WHEN Lily reads a tutorial sign, the sign shall show the same localization keys, in the same order, as that room's one-time tutorial.
- **REQ-27-F2 — Where it fired:** Each tutorial sign shall stand near the room's entrance, before Room 2's first Star Block or Cavern 1's first mirror.
- **REQ-27-F3 — Multi-page signs:** WHERE a tutorial has more than one page, its `Signpost` shall play every page in order.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution).
- Must not change: Cavern 4's wall emitters and three-beam altar; the Cavern 3 preview arch; Story 5's mirror, pulse, and sun visuals; Room 2's Star Block puzzle and its one-time tutorial; existing single-page signs (Shrine, Cavern 5, Flower Pier).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-18, REQ-18-F1 | Walk Caverns 1–3 | Every emitter sits in the ceiling; sideways beams start at a mirror under it | Manual run |
| REQ-18-F2, REQ-18-F3 | Solve each Caverns 1–3 puzzle without Double Jump, pressing grounded `ר` mid-puzzle | Each solves with Dash and blocks; `ר` never traps Lily | Headless suites + manual run |
| REQ-23, REQ-23-F2 | New save, enter Cavern 1 | The mirror tutorial opens once; after closing it Lily can move and no top banner shows | Headless test + manual run |
| REQ-23-F1 | Leave and re-enter Cavern 1; reload the save | No tutorial | Headless test |
| REQ-27, REQ-27-F1, REQ-27-F3 | Read the Room 2 sign, then the Cavern 1 sign | Room 2's sign plays both block pages in order; Cavern 1's plays the mirror page; the words match the one-time tutorials | Headless test |
| REQ-27-F2 | Walk into Room 2 and Cavern 1 from their entrances | Each sign stands before the first block / first mirror | Manual run |
| Regression | Read the Shrine, Cavern 5, and Flower Pier signs | Each still shows its single page | Headless suites |
| INV-5 | New ceiling-emitter and sign art | Matches the 16x16 pixel-art scale and is listed in `CREDITS.md` | Manual review |

Verify: On a new save, Lily enters Cavern 1, reads the one-page mirror tutorial, and dashes a mirror to send the light to the sun. Every beam in Caverns 1–3 falls from the ceiling. Reading the signs in Room 2 and Cavern 1 replays each tutorial. All headless suites pass.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, sections RoomBase Grounded reset_chime, Screen-Space RoomHud & play_camera_pan() and AD-8

## Notes

- Decision (2026-12-21): `REQ-23-F2` changed from "banner stays" to "no banner": the user removed the banners from every cavern. Supersedes the 2026-12-20 note that the banner stays. Built after this story, in `2fcd17f`.
- Decision (2026-12-20): A one-time text tutorial, built like Room 2's, replaces the Cavern 1 hat cutscene. This supersedes the 2026-12-18 decisions that the cutscene, not text, teaches mirrors, that it shows no text, and that this story builds the hat's fly-away for Story 8. The old REQ-23-F1 to F8 (hat dash, door relock, fly-away, freeze, reset-keeps-lock) are dropped.
- Decision (2026-12-20): Both tutorials (Room 2 blocks, Cavern 1 mirrors) get a re-readable sign so the player can read them again whenever she wants. The sign plays the same keys as the tutorial, so the wording lives in one place.
- Decision (2026-12-20): The Cavern 1 tutorial is one page, because mirrors have one verb (dash). The banner stays, as in Room 2.
- Decision (2026-12-18): The turning mirror under a ceiling emitter needs no protection from dashes; if Lily flips it she can flip it back.
- Tech: `Signpost.trigger_read()` today wraps one `dialogue_key`; REQ-27-F3 needs a list of keys while existing single-key signs keep working. Cavern 1 needs its own saved once-only flag, serialized like `room2_tutorial_played`.
- Assumption: The mirror tutorial text is new copy with full nikud, written during the build (meaning: crystal mirrors turn the light; dash into a mirror with ז or ל to turn it and send the light to the sun so the door opens).
- Open (suggested, not ruled): place Cavern 1's first mirror under a ceiling beam with its Sun Door shut, so one dash right after the tutorial sends the light onto the sun and opens the door.
