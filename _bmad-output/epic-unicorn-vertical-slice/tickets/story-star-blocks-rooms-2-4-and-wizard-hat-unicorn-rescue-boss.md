---
id: 2
type: story
title: "Star Blocks, Rooms 2-4, and Wizard Hat Unicorn rescue boss"
parent: "epic-unicorn-vertical-slice"
covers: ["REQ-03", "REQ-04", "REQ-05", "REQ-06", "REQ-07", "REQ-08"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-5"]
context: ["_bmad-output/project-roadmap.md", "_bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md"]
after: [1]
refined: true
hitl: false
risk: medium
---

# Star Blocks, Rooms 2-4, and Wizard Hat Unicorn rescue boss

## Description

Build the base Star Block puzzle verb (`CharacterBody2D` push/pull + Reset Chime) and Rooms 2–4 of the Sunlit Glade, culminating in the Wizard's Enchanted Hat boss room where locking 3 Moon Buttons frees the Unicorn and grants Wall-Break Dash.

## Requirements

- **REQ-03 — Star Block push and pull:** WHEN Lily grabs a `StarBlock`, `StarBlock` shall slide horizontally with Lily and support standing on top to reach ledges.
- **REQ-04 — Reset Chime recovery:** WHEN the player triggers the Reset Chime, the room shall return all Star Blocks to pedestals without resetting locked switches.
- **REQ-05 — Moon Button persistence:** WHEN a `StarBlock` rests on a `MoonButton`, the button shall lock permanently with a chime and sparkle visual feedback.
- **REQ-06 — Telegraphed Wizard Hat zaps:** WHEN `WizardHat` prepares a zap, it shall show a 1-second wind-up glow before firing a slow horizontal projectile.
- **REQ-07 — Non-punishing zap recovery:** IF a magic zap hits Lily, THEN the game shall play a dizzy-poof and return Lily to the last safe ledge with locked buttons intact.
- **REQ-08 — Unicorn rescue and Dash unlock:** WHEN all 3 Moon Buttons lock, the boss room shall free the Unicorn, dismiss `WizardHat`, and grant Lily Wall-Break Dash.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Kid-friendly button ceiling), `INV-3` (Hebrew RTL with Nikud), `INV-4` (Kinematic push-blocks), `INV-5` (Consistent free-asset style).
- Must not change: Room 1 Dress-Up Mirror UI or `Player` base jump feel from Story 1.
- Note: Place the visible `CrackedWall` in Room 2 so players see it early; smashing it is implemented in Story 3.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-03 | Hold `E`/`Shift` on `StarBlock`, push/pull horizontally, then jump onto block | Block slides cleanly (`CharacterBody2D`, `AD-2`) without tumbling and lets Lily reach upper ledge | Manual Godot run |
| REQ-04 / REQ-05 | Lock 1 `MoonButton`, push another block into a corner, press `R` (`reset_chime`), and re-enter room | Unpinned blocks snap back to `ResetPedestal` positions; `GameState.locked_moon_buttons` keeps locked button lit across room transitions (`AD-1`, `AD-2`) | Manual Godot run |
| REQ-06 / REQ-07 | Enter `Room4`, block one `MagicZap` with a `StarBlock`, and let another zap hit Lily | 1.0s glow precedes zap; `StarBlock` dissipates zap harmlessly; hit triggers 0.6s `DIZZY_POOF` back to `RoomBase.last_safe_position` with zero HP loss and locked buttons intact (`AD-6`) | Manual Godot run |
| REQ-08 | Push Star Blocks onto all 3 Moon Buttons in `Room4` | Cage shatters, `WizardHat` spins away in smoke, Unicorn bows, and `GameState.has_unicorn_dash` flips `true` | Manual Godot run |

Verify: Lily navigates separate `Room2`–`Room4` scenes via `World`, resets a stuck Star Block without resetting locked Moon Buttons, survives a dizzy-poof zap with progress intact, locks all 3 Moon Buttons to send the Wizard Hat fleeing, and unlocks `GameState.has_unicorn_dash`.

## References

- parent — _bmad-output/epic-unicorn-vertical-slice/epic-unicorn-vertical-slice.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, sections 2–4
- architecture — _bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md, Story seam contracts (2–5), Component and state flows & AD-1, AD-2, AD-6
