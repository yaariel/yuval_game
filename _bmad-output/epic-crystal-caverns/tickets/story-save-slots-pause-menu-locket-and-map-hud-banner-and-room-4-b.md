---
id: 1
type: story
title: "Save slots, Pause Menu Locket and Map, HUD banner, and Room 4 boss pan"
parent: epic-crystal-caverns
covers: [REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
context: [_bmad-output/project-roadmap.md, _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: []
refined: true
hitl: false
risk: medium
---

# Save slots, Pause Menu Locket and Map, HUD banner, and Room 4 boss pan

## Description

Add JSON disk persistence (`autosave` plus two manual save slots) with a vocalized Hebrew title overlay, an `Esc` / `M` / `Tab` Pause Menu displaying the three-slot Memory Locket and a color-coded visited-room World Map without chest hints, grounded-only Reset Chime enforcement, a shared screen-space top HUD banner, and a shared frozen-hazard boss camera-pan helper applied first to Room 4's Unicorn reveal.

## Requirements

- **REQ-01 — Auto-save and manual slots:** WHEN progression changes or the player saves manually, `SaveManager` shall persist session state across `autosave` and two manual slots.
- **REQ-01-F1 — Corrupt save fallback:** IF a save file is missing or unreadable, THEN `SaveManager` shall reject that load without crashing and display a vocalized Hebrew notice.
- **REQ-02 — Title continue and slot load:** WHEN the player chooses Continue, Load Slot, or New Game, `TitleOverlay` shall restore saved state or confirm reset.
- **REQ-02-F1 — New Game overwrite guard:** IF `autosave` already exists when New Game is chosen, THEN `TitleOverlay` shall require confirmation before resetting progression.
- **REQ-03 — Pause Locket and visited map:** WHEN the player opens `PauseMenu`, the UI shall display the three-slot Memory Locket, visited-room map without chest icons, and save slots.
- **REQ-03-F1 — Pause hazard freeze:** WHILE `PauseMenu` or `TitleOverlay` is open, the game shall disable player movement and freeze active room hazards.
- **REQ-04 — Grounded-only Reset Chime:** IF Lily is airborne when Reset Chime is pressed, THEN `RoomBase` shall ignore the Reset Chime input.
- **REQ-05 — Screen-space room HUD banner:** WHEN a room defines a top banner, `RoomHud` shall keep the vocalized Hebrew banner pinned inside the screen viewport.
- **REQ-06 — Frozen-hazard boss camera pan:** WHEN Lily first enters a boss arena including Room 4, `RoomBase` shall freeze hazards and pan the camera to the captive creature.
- **REQ-06-F1 — Single-play boss intro guard:** IF Room 4's intro pan already played or any Room 4 switch is locked, THEN Room 4 shall skip the intro pan.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution).
- Must not include: Unopened treasure-chest icons on `PauseMenu`'s World Map (reserved for Phase 3's Pearl Treasure Compass); a separate indoor Hub Cottage scene; a sixth core gameplay action button; mid-fight cutscenes in Room 4; alterations to Phase 1 room puzzle solutions.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 & REQ-01-F1 | Unlock an outfit, lock a switch, shatter a wall, save to Manual Slot 1, corrupt Slot 2 on disk, and attempt loading both | `autosave` and Manual Slot 1 restore exact room, outfit, clues, abilities, locked buttons, and shattered walls; corrupt Slot 2 fails safely with a vocalized Hebrew notice and intact session state | Headless + Manual Godot run |
| REQ-02 & REQ-02-F1 | Launch with existing `autosave`, test Continue, test Load Slot 1, and choose New Game -> Cancel then New Game -> Confirm | Continue loads newest save at the saved room spawn; New Game prompts before overwriting `autosave`; Cancel preserves `autosave`, while Confirm starts fresh in Room 1 | Headless + Manual Godot run |
| REQ-03 & REQ-03-F1 | Press `Esc` and `M`/`Tab` during an active zap room after visiting Rooms 1–4 and collecting Clue #1 | `PauseMenu` freezes Lily and active zaps, renders Clue #1 in the 3-slot Memory Locket, highlights visited Sunlit Glade rooms (`Room 1`–`Room 6`) with current-room indicator and zero chest hints, logs any new UI assets in `CREDITS.md`, and saves/loads manual slots | Headless + Manual Godot run |
| REQ-04 | Displace an unpinned `StarBlock`, jump into mid-air and press `ר`, then land on the floor (or on the block) and press `ר` | Mid-air `ר` leaves the displaced `StarBlock` untouched; grounded `ר` resets the block (and triggers Star-Ride when standing atop a displaced unpinned block) | Headless + Manual Godot run |
| REQ-05 | Walk from the far-left edge to the far-right edge of wide rooms (`Room 3`, `Room 5`, `Room 6`) | Top vocalized Hebrew banner stays pinned within the `480x270` viewport via `RoomHud` and hides while modal overlays are open | Headless + Manual Godot run |
| REQ-06 & REQ-06-F1 | Enter Room 4 for the first time, observe the camera sweep, then re-enter Room 4 or reload after locking one button | First entry freezes `WizardHat` zaps, pans across to the caged Unicorn and Hat without dialogue walls, returns to Lily, and skips the pan on all later entries | Headless + Manual Godot run |

Verify: Restarting Godot restores saved progression via Continue or manual slots, `Esc` or `M`/`Tab` opens the RTL Memory Locket and visited-room map without chest hints, mid-air `ר` is ignored, wide-room HUD banners never scroll off-screen, and first entry into Room 4 freezes zaps while panning to the Unicorn.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, sections 3-4
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, sections Story seam contracts (1-2, 4) and AD-8, AD-9

## Notes

- Decision (2026-12-15): Keep `has_treasure_compass` defaulted to `false` so `PauseMenu` hides unopened chest markers until Phase 3's Mermaid grants the Pearl Treasure Compass.
- Decision (2026-12-15): Migrate Phase 1 world-space `BannerRoot` / `HintRoot` banners into the shared screen-space `RoomHud` (`CanvasLayer`), resolving Phase 1's `deferred-work.md` carryover.
