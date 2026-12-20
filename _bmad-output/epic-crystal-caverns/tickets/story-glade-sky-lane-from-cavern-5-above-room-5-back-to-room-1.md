---
id: 8
type: story
title: "Glade sky lane from Cavern 5 above Room 5 back to Room 1"
parent: epic-crystal-caverns
covers: [REQ-15, REQ-26]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
context: [_bmad-output/project-roadmap.md, _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: [3, 6, 7]
refined: true
hitl: false
risk: medium
---

# Glade sky lane from Cavern 5 above Room 5 back to Room 1

## Description

Cavern 5's skylight now lands Lily on pink clouds above Room 5. A one-way cloud lane inside Rooms 5 to 1 carries her back over the whole glade to Room 1's Cloudy Peaks terrace, while the evil wizard's hat flees ahead of her. This replaces Story 3's Room 1 landing.

## Requirements

- **REQ-15 — Landing above Room 5:** WHEN Lily exits Cavern 5's skylight shaft, Cavern 5 shall send her onto a pink cloud above Room 5.
- **REQ-15-F1 — Lane in every room:** Rooms 5, 4, 3, 2, and 1 shall each hold one-way pink clouds that continue the lane leftward.
- **REQ-15-F2 — Doorway reach:** WHEN Lily leaves a room's last cloud through a doorway, the next room's first cloud shall be within Double Jump and Glide reach.
- **REQ-15-F3 — Out of single-jump reach:** Each glade room's lowest cloud shall sit beyond single-jump reach from that room's tallest standing surface.
- **REQ-15-F4 — Star Block counts:** WHERE a `StarBlock` stands on a room's tallest surface, the cloud-height rule shall measure from the block's top.
- **REQ-15-F5 — Double Jump on-ramp:** WHILE Pegasus Flight is unlocked, Lily shall reach each glade room's clouds with Double Jump from that room's platforms.
- **REQ-15-F6 — Lane end:** The lane shall end at Room 1's Cloudy Peaks terrace.
- **REQ-15-F7 — Return arch moves:** The sky arch back into Cavern 5 shall stand on the clouds above Room 5.
- **REQ-15-F8 — Chests along the lane:** The two sky chests now in Room 1 shall sit along the lane across Rooms 5 to 1.
- **REQ-15-F9 — No new map nodes:** The visited-room map shall show Cavern 5 connected to Room 5 and add no sky-lane rooms.
- **REQ-26 — Hat flees:** WHEN Lily first lands on the clouds above Room 5, the evil wizard's hat shall fly leftward ahead of her and leave the screen.
- **REQ-26-F2 — Lily waits:** WHILE the hat flies away above Room 5, Room 5 shall freeze Lily's input.
- **REQ-26-F3 — Control returns:** WHEN the hat leaves the screen, Room 5 shall return control to Lily.
- **REQ-26-F1 — Once only:** IF Lily lands above Room 5 again or loads a save after the flight, THEN Room 5 shall skip the hat flight.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution).
- Must not change: Room 6's archway entrance from Room 3; the full-height glade side warps; ground-level puzzles in Rooms 1–5; the chests' rewards.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-15, REQ-26, REQ-26-F2, REQ-26-F3 | After Pegasus, climb Cavern 5's shaft for the first time | Lily lands on a cloud above Room 5 and cannot move while the hat flies left off-screen; then she can move | Headless test + manual run |
| REQ-15-F1, REQ-15-F2, REQ-15-F6 | Cross the clouds from Room 5 to Room 1 | Each doorway is crossable with Double Jump and Glide; the lane ends at the Cloudy Peaks terrace | Manual run |
| REQ-15-F3, REQ-15-F4 | Without Pegasus Flight, single-jump from each room's tallest surface, including from a Star Block on it | No cloud is reachable | Headless test per room + manual run |
| REQ-15-F5 | With Pegasus Flight, Double Jump from platforms in each room | Lily reaches the clouds in every room | Manual run |
| REQ-15-F7 | Enter the sky arch above Room 5 | Lily returns to Cavern 5; Room 1 has no sky arch | Headless test |
| REQ-15-F8 | Open the two sky chests | Both stand on the lane outside Room 1's old spots and grant the same rewards | Manual run |
| REQ-15-F9 | Open the Pause Menu map | Cavern 5 links to Room 5; no new rooms | Headless test |
| REQ-26-F1 | Return above Room 5; reload the save | No hat flight | Headless test |
| Regression | Run the Story 3 suite | Passes, rewritten for the Room 5 landing | Headless suite |

Verify: After Pegasus, Lily climbs Cavern 5 and lands above Room 5 as the hat flies off leftward. She double-jumps and glides across Rooms 4, 3 and 2 to Room 1's Cloudy Peaks terrace. In every glade room, no cloud can be reached by a single jump from the tallest platform.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, sections PlayerFlight (Double Jump & Glide) & Negative-Y Pinkish Cloud Canopy and AD-10
- plan — _bmad-output/epic-crystal-caverns/plan-glade-room-open-doorways-and-full-height-warps.md, section Intent

## Notes

- Decision (2026-12-18): No extra reach guard; Star Blocks never rise above their original pedestal.
- Decision (2026-12-20): This story builds the hat's fly-away motion itself. Story 6 no longer has a hat cutscene to reuse (a text tutorial replaced it), which supersedes the 2026-12-18 'reuses Story 6's fly-away' decision.
- Decision (2026-12-18): Lily is frozen during the hat flight, like the boss camera pans.
- Decision (2026-12-18): Single jump reaches about 57 px and Double Jump about 110 px with today's settings, so the existing 96 px cloud gap fits both rules.
