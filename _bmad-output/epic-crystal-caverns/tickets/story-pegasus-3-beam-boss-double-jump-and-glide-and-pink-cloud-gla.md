---
id: 3
type: story
title: "Pegasus 3-beam boss, Double Jump and Glide, and Pink-Cloud Glade canopy"
parent: epic-crystal-caverns
covers: [REQ-11, REQ-12, REQ-13, REQ-14, REQ-15]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
context: [_bmad-output/project-roadmap.md, _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: [2]
refined: true
hitl: false
risk: medium
---

# Pegasus 3-beam boss, Double Jump and Glide, and Pink-Cloud Glade canopy

## Description

Build Cavern 4's Cursed Pegasus Grand Chamber (raised translucent crystal dais receiving Left, Right, and Under-Altar beams against the skylight-blocking `WizardHat`'s downward lightning, with frozen-hazard camera pans and storm escalation saved for Beam 3), unlock single-button **Double Jump & Glide** plus **Parent Clue #2 (Dad's Straw Hat)**, and ascend Cavern 5's skylight shaft directly onto walkable one-way **Pinkish Cloud Platforms** spanning negative-Y Sunlit Glade skies up to Room 1's 2-second **Cloudy Peaks** shortcut and left Lakeshore Flower Pier.

## Requirements

- **REQ-11 — Skylight Hat and three-direction dais:** WHEN Lily enters Cavern 4, the skylight `WizardHat` shall zap downward onto Pegasus until Left, Right, and Bottom beams converge simultaneously.
- **REQ-11-F1 — Non-punishing lightning recovery:** IF downward lightning, a floor ripple, or a ceiling spotlight hits Lily, THEN `Player` shall dizzy-poof to safety keeping lit beams intact.
- **REQ-12 — Beam-3 storm escalation and pans:** WHEN the second beam strikes Pegasus, Cavern 4 shall play a frozen-hazard rage pan before activating ceiling-spotlight strikes for Beam 3.
- **REQ-12-F1 — Zero reading under fire:** WHILE active hazards run in Cavern 4, the UI shall display zero dialogue prompts, reserving text strictly for frozen-hazard states.
- **REQ-13 — Pegasus rescue, Flight, and Clue #2:** WHEN all three beams strike Pegasus together, Cavern 4 shall banish `WizardHat` through the skylight while granting Pegasus Flight and Clue #2.
- **REQ-14 — Single-button Double Jump and Glide:** WHILE Pegasus Flight is unlocked, `Player` shall support one mid-air Double Jump plus held-descent gliding on the Jump action.
- **REQ-14-F1 — Single Air-Dash cap:** WHEN Lily performs a mid-air Double Jump, `Player` shall preserve the one-air-dash-per-landing ceiling without granting a second air-dash.
- **REQ-15 — Walkable Pinkish Cloud Glade canopy:** WHEN Lily exits Cavern 5's skylight shaft, one-way Pinkish Cloud Platforms shall connect negative-Y Glade secrets and Room 1's Cloudy Peaks shortcut.
- **REQ-15-F1 — Pre-flight background cloud illusion:** WHILE Pegasus Flight remains locked, Room 1's lowest Pinkish Cloud Platform shall sit above single-jump reach without head-bonking from below.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution).
- Must not include: Enemy mirror-unflipping attacks; storm escalation before Beam 2 connects; dialogue text displayed during active dodging; any decorative non-walkable pink clouds (distant parallax clouds stay white or blue); shifting Phase 1 ground-level `y = 224` tile or object coordinates; a separate Glide button or playable lake `Swimming`.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-11 & REQ-11-F1 | Enter Cavern 4 first time, watch frozen-hazard entry pan + paused intro line, route Wing 1 (`CrackedWall` + Mirror -> Left `→`) and Wing 2 (`StarBlock` -> `MoonButton` drops light-blocking `MoonWall` + Mirror -> Right `←`), and take a ripple hit | Entry pan sweeps from Pegasus up the `↓` lightning column to the skylight `WizardHat` with hazards frozen; `StarBlock` shields ground ripples and permanently opens Wing 2's `MoonWall`; dizzy-poof preserves locked buttons, shattered walls, and lit beams | Headless + Manual Godot run |
| REQ-12 & REQ-12-F1 | Connect Beam 2 on Pegasus's raised dais, observe the mid-fight beat, then climb the high Crown Terrace to route Beam 3 down the side chute into the Under-Altar (`↑`) prism | Beam 2 freezes hazards for a text-free 2.5s rage pan showing one demonstration ceiling-spotlight strike on an empty bridge; 1-second spotlight telegraphs require Unicorn Dash dodges during the Beam 3 climb with zero text shown during active play | Headless + Manual Godot run |
| REQ-13 | Land Beam 3 (`↑`) while Beams 1 (`→`) and 2 (`←`) are lit | Fused upward rainbow column blasts `WizardHat` out the skylight in a frozen-hazard victory pan, opens Cavern 5's skylight exit, unlocks `pegasus_flight`, displays Clue #2 (Dad's Straw Hat) popup, and auto-saves | Headless + Manual Godot run |
| REQ-14 & REQ-14-F1 | Hold `Space` past single-jump peak, tap `Space` mid-glide for Double Jump and keep holding `Space`, and attempt two Air-Dashes without landing | Holding `Space` while descending caps fall speed in flutter-glide; tapping `Space` mid-air (even from glide) triggers one Double Jump (`~114px` total height); Air-Dash remains capped at 1 per floor touch | Headless + Manual Godot run |
| REQ-15 & REQ-15-F1 | Before Pegasus, jump + air-dash beneath Room 1's lowest pink cloud (`y = 32` above `y = 128` ledge); after Pegasus, ascend Cavern 5 onto the Glade pink clouds, collect Cavern 1's high chest + Glade canopy chest, hop from Room 1's Mirror up to top-left Cloudy Peaks sign, and inspect Room 1's left Flower Pier | Before Pegasus Lily misses `y = 32` by `~39px` and `one_way` layer 7 prevents head-bonking from below; Cavern 4–5 register on `PauseMenu`'s map and all Pegasus/clue/cloud/cosmetic assets appear in `CREDITS.md`; Cavern 5 lands Lily directly on a walkable pink cloud; Room 1's Mirror reaches the top-left Cloudy Peaks sign + chest in 2 seconds via Double Jump; Room 1's left Flower Pier hints at a sea creature helper | Headless + Manual Godot run |

Verify: In Cavern 4 the entry pan reveals Pegasus and the skylight Wizard Hat, Beam 2 triggers a text-free rage pan with a demo ceiling spotlight, Beam 3 (`↑` through the raised dais) blasts the Hat through the skylight to grant Double Jump, Glide, and Clue #2, and flying up Cavern 5 lands Lily on walkable one-way Pinkish Clouds reachable in 2 seconds from Room 1's Mirror up to the Cloudy Peaks vista.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, sections 2-4
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, sections Story seam contracts (4-5), Component and state flows, and AD-9, AD-10

## Notes

- Decision (2026-12-15): Expand Glade canopy rooms upward into negative Y (`camera_bounds.position.y < 0`) so Phase 1 ground layouts (`y = 224`) remain untouched, and add a small Lakeshore Flower Pier on Room 1's left edge foreshadowing Phase 3's Mermaid Ferry.
- Decision (2026-12-15): Delegate airborne Double Jump & Glide physics to `PlayerFlight.gd` so `Player.gd` stays modular per Phase 1 Retrospective Action Item #4.
