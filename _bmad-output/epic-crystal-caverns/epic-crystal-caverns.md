---
type: epic
title: "Phase 2: Persistence, Crystal Caverns & Pink-Cloud Canopy"
okrs: ["OKR-1"]
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-5", "INV-6"]
sources: ["_bmad-output/project-roadmap.md"]
companions: ["_bmad-output/project-roadmap.md", "_bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md"]
after: []
refined: true
risk: medium
---

# Phase 2: Persistence, Crystal Caverns & Pink-Cloud Canopy

## Description

Expand *Lily's Magical Adventure* (*המסע הקסום של לילי*) from the proven Sunlit Glade vertical slice into a persistent multi-biome Metroidvania chapter in vocalized Hebrew: add silent `autosave` plus two manual save slots, a Pause Menu (`Esc` / `M` / `Tab`) housing the 3-slot Memory Locket and a color-coded Visited-Room World Map, screen-space HUD banners, grounded-only Reset Chime, and shared frozen-hazard boss camera pans (including Room 4's Unicorn reveal); open Room 5 into **Biome 2: Crystal Caverns** (Caverns 1–5 plus the endgame-proof optional **Star-Ride Prism Vault** off Cavern 3) powered by live rainbow beam circuits and fixed 45-degree `CrystalMirror`s flipped via Unicorn Dash; rescue **Pegasus** on a raised three-direction crystal dais (`→` Left, `←` Right, `↑` Bottom) beneath the skylight-blocking **Wizard's Hat** to earn **Double Jump & Glide** and **Parent Clue #2 (Dad's Straw Hat)**; and soar out the blasted skylight onto walkable one-way **Pinkish Cloud Platforms** across taller negative-Y Sunlit Glade skies up to Room 1's top-left **Cloudy Peaks** threshold. Derived from [_bmad-output/project-roadmap.md](file:///c:/repos/yuval_game/_bmad-output/project-roadmap.md).

## Outcome

A 6–10-year-old player saves and resumes progress, navigates Crystal Caverns unassisted using Unicorn-Dash mirror beams and Star Blocks, rescues Pegasus for Double Jump & Glide, and discovers the walkable Pinkish Cloud shortcut canopy back in Sunlit Glade before Phase 3 begins.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Phase 2 Kid-Playtest Checklist pass rate | Phase 1 slice (`5/5`) | 4 of 5 Phase 2 items passed unassisted | 5 of 5 Phase 2 items passed unassisted | 5 of 5 passed and tester asks for Cloudy Peaks | Silent observation of 6–10-year-old playtest recorded in `phase2-playtest-results.md` | S4 |

## Invariants

- **INV-1 — Combat-free safety:** The game shall exclude enemy hit points, player health bars, and Game Over screens across every room.
- **INV-2 — Five-button input ceiling:** The game shall bind all gameplay actions within the five core action buttons plus directional movement.
- **INV-3 — Vocalized Hebrew RTL:** Every player-facing string shall render from a `TranslationServer` CSV key in vocalized Hebrew (`he`) with RTL layout.
- **INV-4 — Softlock-free kinematic blocks:** Every room and kinematic `StarBlock` shall preserve an open exit or reset path whenever Lily presses Reset Chime.
- **INV-5 — Unified pixel-art attribution:** Every visual and audio asset shall match the `16x16` pixel-art style scale and appear in `CREDITS.md`.
- **INV-6 — Endgame-proof optional challenges:** Every optional mastery room shall enforce its puzzle steps through solid barriers rather than jump height or gap width.

## Requirements

- **REQ-01 — Auto-save and manual slots:** WHEN progression changes or the player saves manually, `SaveManager` shall persist session state across `autosave` and two manual slots.
- **REQ-02 — Title continue and slot load:** WHEN the player chooses Continue, Load Slot, or New Game, `TitleOverlay` shall restore saved state or confirm reset.
- **REQ-03 — Pause Locket and visited map:** WHEN the player opens `PauseMenu`, the UI shall display the three-slot Memory Locket, visited-room map without chest icons, and save slots.
- **REQ-04 — Grounded-only Reset Chime:** IF Lily is airborne when Reset Chime is pressed, THEN `RoomBase` shall ignore the Reset Chime input.
- **REQ-05 — Screen-space room HUD banner:** WHEN a room defines a top banner, `RoomHud` shall keep the vocalized Hebrew banner pinned inside the screen viewport.
- **REQ-06 — Frozen-hazard boss camera pan:** WHEN Lily first enters a boss arena including Room 4, `RoomBase` shall freeze hazards and pan the camera to the captive creature.
- **REQ-07 — Pass-through live rainbow beams:** WHEN a `LightEmitter` projects a beam, the ray shall pass through Lily and one-way platforms while stopping on solid blockers.
- **REQ-08 — Unicorn-Dash Crystal Mirror flip:** WHEN Lily Unicorn-Dashes into a fixed `CrystalMirror`, the mirror shall rotate 90 degrees upon bounce-stopping Lily's dash.
- **REQ-09 — Live SunCrystal and safe SunDoor:** WHILE a rainbow beam strikes a `SunCrystal`, the linked `SunDoor` shall stay open without entombing Lily upon losing light.
- **REQ-10 — Caverns 1-3 light-puzzle progression:** WHEN Lily exits Room 5 rightwards, she shall traverse Caverns 1 through 3 using Dash-mirrors, CrackedWalls, and MoonButton-pinned StarBlocks.
- **REQ-11 — Skylight Hat and three-direction dais:** WHEN Lily enters Cavern 4, the skylight `WizardHat` shall zap downward onto Pegasus until Left, Right, and Bottom beams converge simultaneously.
- **REQ-12 — Beam-3 storm escalation and pans:** WHEN the second beam strikes Pegasus, Cavern 4 shall play a frozen-hazard rage pan before activating ceiling-spotlight strikes for Beam 3.
- **REQ-13 — Pegasus rescue, Flight, and Clue #2:** WHEN all three beams strike Pegasus together, Cavern 4 shall banish `WizardHat` through the skylight while granting Pegasus Flight and Clue #2.
- **REQ-14 — Single-button Double Jump and Glide:** WHILE Pegasus Flight is unlocked, `Player` shall support one mid-air Double Jump plus held-descent gliding on the Jump action.
- **REQ-15 — Walkable Pinkish Cloud Glade canopy:** WHEN Lily exits Cavern 5's skylight shaft, one-way Pinkish Cloud Platforms shall connect negative-Y Glade secrets and Room 1's Cloudy Peaks shortcut.
- **REQ-16 — Endgame-proof Star-Ride Prism Vault:** WHEN Lily enters Cavern 3's optional vault, a deep one-tile pit and sealed `SunDoor` airlock shall teach and test Star-Ride without flight cheese.
- **REQ-17 (OKR-1) — Phase 2 kid-playtest gate:** WHEN the Phase 2 build is complete, a human playtest with a 6–10-year-old shall record scores across all five Phase 2 checklist items.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** | Save slots & Title Continue, `Esc` Pause Menu (Memory Locket + Visited-Room Map), screen-space HUD banner, grounded-only `ר`, and Room 4 boss pan | REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |
| **S2** | Live rainbow light-beam engine, Unicorn-Dash fixed 45° `CrystalMirror`s, `R`-safe `SunDoor`s, and Crystal Caverns 1–3 | REQ-07, REQ-08, REQ-09, REQ-10 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |
| **S3** | Cursed Pegasus 3-direction boss & Beam-3 escalation, Double Jump & Glide, Pinkish Cloud Glade canopy, and Room 1 Cloudy Peaks vista | REQ-11, REQ-12, REQ-13, REQ-14, REQ-15 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |
| **S4** | Endgame-proof optional Star-Ride Prism Vault (1-tile pit tutorial + 2-block airlock puzzle), Rainbow Prism Trail reward, and Phase 2 kid-playtest gate | REQ-16, REQ-17 | INV-1, INV-2, INV-3, INV-4, INV-5, INV-6 | OKR-1 |

## Done when

- Progress persists across restarts via `autosave` and two manual save slots, with vocalized Hebrew Title Continue/Load and a `PauseMenu` (`Esc` / `M` / `Tab`) showing the 3-slot Memory Locket and visited-room map without chest tracker icons (`REQ-01`–`REQ-03`, `INV-3`).
- Reset Chime (`ר`) operates strictly while grounded, top room banners stay pinned on-screen via `RoomHud`, and Room 4 plus Cavern 4 run frozen-hazard boss camera pans with zero text shown during active dodging (`REQ-04`–`REQ-06`, `REQ-12`, `INV-1`).
- Lily traverses Caverns 1–5 from Room 5's right exit, flips fixed 45° `CrystalMirror`s with Unicorn Dash, solves `ר`-proof live `SunDoor` puzzles, converges Left, Right, and Bottom beams on Pegasus's raised dais under Beam-3 storm escalation to earn Double Jump & Glide plus Clue #2, and rides Cavern 5's skylight shaft onto one-way Pinkish Cloud Platforms connecting negative-Y Glade chests and Room 1's 2-second Cloudy Peaks shortcut (`REQ-07`–`REQ-15`, `INV-2`, `INV-4`, `INV-5`).
- The optional Star-Ride Prism Vault off Cavern 3 teaches Star-Ride wordlessly via a `>= 160px` 1-tile pit, enforces its 2-block sealed `SunDoor` airlock puzzle even when Pegasus Flight is active, and unlocks the Rainbow Prism Trail (`REQ-16`, `INV-6`).
- A 6–10-year-old playtest achieves at least the Passable band (`4/5`) on `OKR-1` recorded in `phase2-playtest-results.md` (`REQ-17`).

## Boundaries

- Non-goal: Separate indoor Hub Cottage scene (Room 1 remains home base alongside the anywhere `PauseMenu`).
- Non-goal: Treasure Tracker chest markers on `PauseMenu`'s World Map (deferred to Phase 3's Mermaid Pearl Treasure Compass).
- Non-goal: Playable underwater `Swimming` state (permanently eliminated; Phase 3's Mermaid ferries Lily from Room 1's Lakeshore Flower Pier).
- Non-goal: Biome 3 Cloudy Peaks gameplay rooms, Mermaid boss, Wizard's Castle Gauntlet, Hall of Statues finale, or English translation toggle (deferred to Phases 3–5).

## References

- roadmap — _bmad-output/project-roadmap.md, sections 1–4
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, sections Story seam contracts and Invariants and decisions

## Notes

- Decision (2026-12-15): Hobby/solo stakes with UX and gameplay settled in `_bmad-output/project-roadmap.md` and `arch-epic-crystal-caverns.md`; declined separate `prd-epic` and `ux-epic` (`DESIGN.md` / `EXPERIENCE.md`) artifacts just as in Phase 1 (`epic-unicorn-vertical-slice`, `done`).
- Decision (2026-12-15): Sequenced stories `S1 -> S2 -> S3 -> S4` as one shared-code lane: S1 provides persistence, `RoomGraph` map scaffolding, `RoomHud`, grounded `ר`, and `play_camera_pan` consumed by S2–S4; S2 builds the live beam/mirror engine and Caverns 1–3 feeding S3's Cavern 4 and S4's Cavern 3 vault; S3 unlocks `pegasus_flight` and the Glade Pinkish Cloud canopy; S4 (`after = [3]`) adds Cavern 3's vault arch + `Cavern6` so `INV-6` anti-flight-cheese verification runs against live `pegasus_flight` before the `OKR-1` kid playtest.
- Decision (2026-12-15): Split the original two-biome Phase 2 roadmap block into single-biome phases so Persistence + Crystal Caverns (Pegasus) passes a dedicated kid playtest before Cloudy Peaks (Mermaid) begins; dropped the indoor Hub Cottage in favor of Room 1 + `PauseMenu`.
- Decision (2026-12-15): Kept `CrystalMirror`s fixed on grid-aligned pedestals flipped exclusively via Unicorn Dash (eliminating pixel-fussy beam alignment and `ק`/`ר` overlap) while preserving `StarBlock`s in their familiar stepping-stool, `MoonButton`, and shutter role.
- Decision (2026-12-15): Restricted Reset Chime (`ר`) to grounded state (`is_on_floor()`), excluded `player` (layer 2) and `one_way` ledges/clouds (layer 7) from beam raycasts, and required `MoonButton` pinning or one-way return paths on all live `SunDoor` circuits to prevent `ר`-reset softlocks.
- Decision (2026-12-15): Placed Pegasus on a raised translucent crystal dais (`→` Left, `←` Right, `↑` Under-Altar facets opposing the skylight `WizardHat`'s `↓` lightning), saved storm escalation exclusively for Beam 3, and added frozen-hazard boss camera pans (including Room 4's silent Unicorn reveal) so young players never read text under fire.
- Decision (2026-12-15): Styled high Glade platforms as sacred `one_way` (layer 7) Pinkish Cloud Platforms in negative-Y sky space (`~96px` above Room 1's highest ledge: head-bonk-free background illusion before Pegasus, 2-second Double-Jump shortcut to top-left Cloudy Peaks after Pegasus), enforced solid-airlock anti-cheese rules (`INV-6`) on the optional Star-Ride Prism Vault, and delegated Phase 3 lake traversal to the Mermaid's offscreen Ferry + Pearl Treasure Compass.
