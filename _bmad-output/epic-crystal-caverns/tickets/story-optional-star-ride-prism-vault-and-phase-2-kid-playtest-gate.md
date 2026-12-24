---
id: 4
type: story
title: "Optional Star-Ride Prism Vault and Phase 2 kid-playtest gate"
parent: epic-crystal-caverns
covers: [REQ-16, REQ-17]
okrs: [OKR-1]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5, INV-6]
context: [_bmad-output/project-roadmap.md, _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: [5, 6, 7, 8, 9, 10, 11]
refined: true
hitl: true
risk: low
---

# Optional Star-Ride Prism Vault and Phase 2 kid-playtest gate

## Description

Add **Cavern 6: Star-Ride Prism Vault** (*כַּסֶּפֶת רְכִיבַת הַכּוֹכָב*) as an optional post-Cavern-3 mastery room for 9–10-year-olds — teaching **Star-Ride** wordlessly via a `>= 160px` deep one-tile pit plugged by the block's pedestal and testing it with an endgame-proof two-block enclosed `SunDoor` airlock puzzle for the **Rainbow Prism Trail** — and run the 5-item Phase 2 kid-playtest gate. A person observes a 6–10-year-old playtester across Phase 2 and records the results in `phase2-playtest-results.md`.

## Requirements

- **REQ-16 — Endgame-proof Star-Ride Prism Vault:** WHEN Lily enters Cavern 3's optional vault, a deep one-tile pit and sealed `SunDoor` airlock shall teach and test Star-Ride without flight cheese.
- **REQ-16-F1 — Plugged-lip pit tutorial safety:** WHILE Lily approaches the vault's `>= 160px` one-tile tutorial pit, the pit-mouth `ResetPedestal` block shall force dropping the block in first.
- **REQ-16-F2 — Wrong-block anti-softlock toggle:** IF Lily locks either vault `StarBlock` onto the lower `MoonButton`, THEN flipping the live mirror shall still let her retrieve and Star-Ride its twin.
- **REQ-16-F3 — Anytime optional vault exit:** WHEN Lily presses Interact at the vault's return archway, Cavern 6 shall return Lily to Cavern 3 without blocking main-path play.
- **REQ-17 (OKR-1) — Phase 2 kid-playtest gate:** WHEN the Phase 2 build is complete, a human playtest with a 6–10-year-old shall record scores across all five Phase 2 checklist items.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution), `INV-6` (Endgame-proof optional challenges).
- Must not include: Riddle walls explaining Star-Ride in text; any pit depth or open ledge in Cavern 6 that Double Jump, Glide, and Air-Dash can climb or bypass without Star-Riding; mandatory completion of Cavern 6 to rescue Pegasus or reach Room 1's Cloudy Peaks terrace; `>= 48px` pedestal headroom violations.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-16-F1 | Enter Cavern 6 with both `unicorn_dash` and `pegasus_flight` unlocked, push the doorway-plugging `StarBlock` into the `>= 160px` 1-tile pit, land atop it, Dash-flip the bottom alcove mirror, try Double Jump + Glide + Air-Dash + mid-air `ר`, then land and press grounded `ר` | Lily cannot fall into an empty pit because the pedestal block plugs the approach (and re-plugs on recall); Double Jump + Glide (`~114px`) cannot exit the `>= 160px` shaft; mid-air `ר` is ignored; grounded `ר` Star-Rides Lily and the block safely back to the upper pedestal (`>= 48px` headroom) | Headless + Manual Godot run |
| REQ-16 & REQ-16-F2 | Attempt the two-block enclosed upper `SunDoor` airlock puzzle both without and with `pegasus_flight`, including intentionally dropping only one block and locking it on the lower `MoonButton` first | Flipping the lower mirror to `/` opens outer `SunDoor A` so Lily can drop the second block; flipping to `\` seals outer `SunDoor A` solid (solid floor, ceiling, and door prevent any Double Jump/Glide entry) while opening inner `SunDoor B`, requiring a grounded `ר` Star-Ride into the sealed chamber to claim the Rainbow Prism Trail (`trail_prism`) | Headless + Manual Godot run |
| REQ-16-F3 | Add the post-puzzle vault arch inside Cavern 3, enter Cavern 6 after solving Cavern 3, read the optional-challenge sign inside, and press `ק` at the return arch | Cavern 3's vault arch is gated behind Cavern 3's main puzzle, registers Cavern 6 on `PauseMenu`'s map, logs any new vault/trail assets in `CREDITS.md`, states in vocalized Hebrew that the trial is optional, returns Lily to Cavern 3 on `ק`, and equips `trail_prism` live at Room 1's Dress-Up Mirror | Headless + Manual Godot run |
| REQ-17 (OKR-1) | Hand the completed Phase 2 build to a 6–10-year-old without coaching and record all 5 observation items in `phase2-playtest-results.md` (1: Dash-mirror discovery: when she walks into a solid silver mirror and its `ז`/`ל` prompt shows, does she dash into it unprompted? Record what she does either way; 2: Pause Locket/Map & save comfort; 3: `ר`-safe live `SunDoor` navigation; 4: Pegasus 3-beam boss + cutscenes readability; 5: Pink-Cloud sky-lane crossing from Room 5 to Room 1's Cloudy Peaks terrace) | At least 4 of 5 checklist items pass unassisted (`OKR-1` Passable floor) and results are recorded in `_bmad-output/epic-crystal-caverns/phase2-playtest-results.md` | Supervised human kid playtest (`hitl: true`) |

Verify: Inside Cavern 6 Lily cannot escape the `>= 160px` one-tile pit or bypass the sealed upper `SunDoor` chamber even with Double Jump and Glide, solves the vault without softlocking if either block locks on the `MoonButton`, equips the earned Rainbow Prism Trail at Room 1's Mirror, and passes at least 4 of 5 Phase 2 kid-playtest items recorded in `phase2-playtest-results.md`.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, sections 1-4
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, sections Story seam contracts (3-5) and AD-8, AD-11

## Notes

- Decision (2026-12-15): Teach Star-Ride wordlessly via a *Super Metroid*-style 1-tile-wide `>= 160px` pit whose approach lip is plugged by the `StarBlock`'s `ResetPedestal`, rather than using riddle signage.
- Decision (2026-12-15): Seal the vault's upper treasure room with solid floor, solid ceiling, and a live `SunDoor` airlock (`INV-6`) so returning post-Pegasus with Double Jump & Glide still requires solving the full two-block Star-Ride logic.
- Decision (2026-12-18, later): Checklist item 1 also decides whether parked `REQ-20` (walk-through mirrors) comes back: if the child stands pushing against a mirror instead of dashing, reopen it.
- Decision (2026-12-18): Moved after Stories 5–8 so the kid-playtest gate runs on the readability rework and the sky lane; checklist item 5 now covers the sky lane instead of Room 1's 2-second shortcut.
