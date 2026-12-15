---
id: 2
type: story
title: "Live light-beam engine, Dash-flipped Crystal Mirrors, and Caverns 1-3"
parent: epic-crystal-caverns
covers: [REQ-07, REQ-08, REQ-09, REQ-10]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
context: [_bmad-output/project-roadmap.md, _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: [1]
refined: true
hitl: false
risk: medium
---

# Live light-beam engine, Dash-flipped Crystal Mirrors, and Caverns 1-3

## Description

Open Room 5's right boundary into Crystal Caverns 1–3, introducing the live 90-degree rainbow light-beam engine (passing harmlessly through Lily and one-way ledges), stationary grid-aligned 45-degree `CrystalMirror`s flipped exclusively via Unicorn Dash, non-entombing live `SunCrystal`/`SunDoor` circuits, a mid-cavern dress-up treasure, and `ר`-proof `StarBlock` + `MoonButton` light-gating puzzles with zero premature Wizard Hat spoiler.

## Requirements

- **REQ-07 — Pass-through live rainbow beams:** WHEN a `LightEmitter` projects a beam, the ray shall pass through Lily and one-way platforms while stopping on solid blockers.
- **REQ-07-F1 — Five-bounce recursion cap:** IF fixed `CrystalMirror`s form a bounce loop exceeding five reflections, THEN `LightEmitter` shall terminate the ray at bounce five.
- **REQ-08 — Unicorn-Dash Crystal Mirror flip:** WHEN Lily Unicorn-Dashes into a fixed `CrystalMirror`, the mirror shall rotate 90 degrees upon bounce-stopping Lily's dash.
- **REQ-08-F1 — Non-dash mirror immunity:** IF Lily touches or presses Interact against a `CrystalMirror` without Unicorn-Dashing, THEN the mirror shall keep its position and angle.
- **REQ-09 — Live SunCrystal and safe SunDoor:** WHILE a rainbow beam strikes a `SunCrystal`, the linked `SunDoor` shall stay open without entombing Lily upon losing light.
- **REQ-09-F1 — Doorway overlap safety:** IF a `SunDoor` loses light while Lily or a `StarBlock` occupies its doorway, THEN `SunDoor` shall prevent solid entombment.
- **REQ-10 — Caverns 1-3 light-puzzle progression:** WHEN Lily exits Room 5 rightwards, she shall traverse Caverns 1 through 3 using Dash-mirrors, CrackedWalls, and MoonButton-pinned StarBlocks.
- **REQ-10-F1 — Reset-proof SunDoor rooms:** IF Lily presses grounded Reset Chime anywhere behind a `SunDoor` in Caverns 1 through 3, THEN an exit path shall remain open.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution).
- Must not include: Horizontal pushing or `ר`-resetting of `CrystalMirror`s; player hitbox or `one_way` ledge blocking of rainbow beams; any `WizardHat` encounter in Caverns 1–3 (saved for Cavern 4's dramatic reveal); `Unicorn` or `Pegasus` spoilers on cavern signage.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-07 & REQ-07-F1 | Enter Cavern 1 from Room 5, walk and jump across the entry rainbow beam and across a `one_way` ledge crossed by a vertical beam, then slide a `StarBlock` into a beam | Beam continues unbroken past Lily (with soft visual shimmer) and past `one_way` ledges, stops cleanly on solid tiles, `CrackedWall`, `MoonWall`, closed `SunDoor`, and `StarBlock`, and caps mirror loops at 5 bounces | Headless + Manual Godot run |
| REQ-08 & REQ-08-F1 | Walk into a `CrystalMirror` and press `ק`, then Unicorn-Dash (`ז`/`ל`) into the `CrystalMirror` on a narrow ledge | Walking and `ק` never move or rotate the mirror; Unicorn-Dashing toggles `/` <-> `\` at most once per dash, plays crystal chime SFX, and bounce-stops Lily without overshooting the ledge | Headless + Manual Godot run |
| REQ-09 & REQ-09-F1 | Flip a `CrystalMirror` to light a `SunCrystal`, stand or leave a `StarBlock` inside the open `SunDoor` threshold, and cut the beam | `SunDoor` opens immediately while lit and closes when unlit without trapping or crushing Lily or the `StarBlock` inside solid collision | Headless + Manual Godot run |
| REQ-10 & REQ-10-F1 | Traverse Room 5 -> Cavern 1 (spot high ceiling flight-tease chest) -> Cavern 2 (`CrackedWall` + two-`SunDoor` one-way drop toggle + mid-cavern chest) -> Cavern 3 (`StarBlock` pinned on `MoonButton` clearing beam), pressing grounded `ר` behind every `SunDoor` | Room 5's old coming-soon wall opens into Cavern 1; Caverns 1–3 register on `PauseMenu`'s map and log all assets in `CREDITS.md`; pressing grounded `ר` from every zone behind a `SunDoor` preserves a real-physics walkable exit path; Cavern 3 opens its right exit toward Cavern 4 (leaving the optional Cavern 6 vault arch to Story 4) | Headless + Manual Godot run |

Verify: From Room 5 Lily enters Cavern 1, sees the entry beam pass through her without flickering, Unicorn-Dashes fixed `CrystalMirror`s to bounce-stop and rotate beams 90 degrees, opens `SunDoor`s and collects the mid-cavern outfit across Caverns 1–3, and cannot trap herself behind any `SunDoor` by pressing `ר`.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, sections 2-4
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, sections Story seam contracts (3) and AD-7, AD-8

## Notes

- Decision (2026-12-15): Place Cavern 1's first rainbow beam across the entry walkway before the first `CrystalMirror` so players immediately observe that beams pass harmlessly through Lily, and place an unreachable high ceiling chest in Cavern 1 to tease Pegasus Flight.
- Decision (2026-12-15): Omit `WizardHat` from Cavern 3 so Cavern 4's top-of-cavern lightning reveal lands at full dramatic strength.
