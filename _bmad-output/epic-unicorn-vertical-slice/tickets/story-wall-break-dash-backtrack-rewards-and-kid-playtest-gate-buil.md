---
id: 3
type: story
title: "Wall-Break Dash backtrack, rewards, and kid-playtest gate build"
parent: "epic-unicorn-vertical-slice"
covers: ["REQ-09", "REQ-10", "REQ-12"]
okrs: ["OKR-1"]
invariants: ["INV-1", "INV-2", "INV-3", "INV-5"]
context: ["_bmad-output/project-roadmap.md", "_bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md"]
after: [2]
refined: true
hitl: true
risk: low
---

# Wall-Break Dash backtrack, rewards, and kid-playtest gate build

## Description

Complete the Phase 1 Metroidvania loop: in Room 4, rescuing the Unicorn grants Wall-Break Dash first and then awards Parent Clue #1 (Mom's Sunflower Necklace, `1/3`) with a golden Hebrew line and one-shot illustrated `CluePopup`, followed by a floating `Z`/`K` tutorial prompt next to a `CrackedWall` behind the Unicorn. Smashing that wall opens **Room 5 (Dash Practice & Crystal Caverns Entry)** — a safe practice room with wide air-dash gaps (soft puff-cloud catch), extra practice crystal walls, a vocalized Hebrew *"Crystal Caverns aren't ready yet"* sign, and a one-way **Fairy Arch** shortcut that activates a matching dormant Fairy Arch in Room 1. Back in **Room 2**, Lily smashes the `CrackedWall` guarding the visible **Outfit Piece #1 (`outfit_sunflower`, Sunflower Wreath)** chest in the glowing cave alcove and equips it live at Room 1's Dress-Up Mirror. Wire real free CC0 Phase 1 SFX logged in `CREDITS.md`, and verify the 5-room build against the kid-playtest checklist. A person runs the 5-minute kid playtest and records results.

## Requirements

- **REQ-09 — Cracked crystal wall smash & Dash practice loop:** WHEN Lily Unicorn-Dashes into a `CrackedWall`, the wall shall shatter with rainbow sparkles and SFX and open the path permanently — both behind Room 4's Unicorn (with a floating `Z`/`K` prompt after rescue) into Room 5 (Dash Practice & Crystal Caverns Entry looping back to Room 1 via a Fairy Arch) and in Room 2's glowing chest alcove.
- **REQ-10 — Creature Clue #1 & Backtrack Outfit #1:** WHEN Lily completes Room 4's Unicorn rescue dialogue, the Unicorn shall grant Parent Clue #1 (Mom's Sunflower Necklace, `1/3`) in distinct gold followed by a one-shot illustrated Hebrew Nikud `CluePopup`; WHEN Lily smashes Room 2's `CrackedWall`, she shall collect Outfit Piece #1 (`outfit_sunflower`, Sunflower Wreath) from the visible cave-alcove chest and equip it live at Room 1's Dress-Up Mirror.
- **REQ-09-F1 — Pre-unlock dash guard:** IF Lily approaches a `CrackedWall` before rescuing the Unicorn, THEN the wall shall remain solid and show a visual shimmer hint (and Room 2's chest behind the wall remains unreachable yet visibly tempting).
- **REQ-12 (OKR-1) — Playtest verification:** WHEN the 5-room Sunlit Glade build is ready, a kid playtest shall record pass/fail against all 5 checklist items.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety — Room 5's wide gaps use a soft puff-cloud catch via `trigger_dizzy_poof`, zero death/Game Over), `INV-2` (Kid-friendly button ceiling — leave `InputMap` unchanged; do not wire a mid-game `M`/`Tab` Locket overlay in Story 3), `INV-3` (Hebrew RTL with Nikud), `INV-5` (Consistent free-asset style — use real free CC0 SFX and pixel sprites logged in `CREDITS.md`).
- Must not include: Mid-game `M`/`Tab` Memory Locket or Pause Menu (deferred to Phase 2), two-way fast travel, save/load disk persistence, Biome 2 playable rooms, or English translations.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-09-F1 | Touch `Room2` `CrackedWall` before completing `Room4` | Wall blocks Lily cleanly with shimmer hint and SFX; Sunflower Wreath chest is visible inside the cave alcove behind it; `dash` (`Z`/`K`) stays locked while `GameState.has_unicorn_dash == false` | Headless + Manual Godot run |
| REQ-10 (Clue #1) | Lock all 3 `Room4` `MoonButton`s to rescue the Unicorn | Rescue dialogue grants Unicorn Dash first, then displays `UNICORN_CLUE_1` in distinct gold; closing dialogue opens one-shot illustrated RTL Hebrew Nikud `CluePopup` (`1/3`, Sunflower Necklace) and records `GameState.collected_clues`; closing popup shows floating `Z`/`K` tutorial prompt next to `Room4`'s rear `CrackedWall` | Headless + Manual Godot run |
| REQ-09 (Practice Loop) | Smash `Room4`'s rear `CrackedWall` into `Room5`, air-dash across wide gap & practice wall, read sign, enter Fairy Arch | `Room5` lets Lily practice air-dash (missing a gap triggers gentle puff-cloud `dizzy_poof` back to safe ledge), shows Hebrew *"Crystal Caverns aren't ready yet"* sign, and Fairy Arch returns Lily to Room 1's matching Fairy Arch | Headless + Manual Godot run |
| REQ-09 & REQ-10 (Backtrack) | From `Room1`, enter `Room2`, Unicorn-Dash (`Z`/`K`) into `CrackedWall`, open visible alcove chest, leave and re-enter `Room2`, equip at `Room1` Mirror | Wall shatters with rainbow sparkles and free CC0 SFX; `GameState.shattered_walls` keeps passage open on re-entry (`AD-1`); `outfit_sunflower` unlocks and equips live via `DressUpController` (`AD-4`) | Headless + Manual Godot run |
| REQ-12 (OKR-1) | Hand playable 5-room build to a 6–10-year-old without coaching | Record pass/fail on all 5 checklist items in roadmap section 4 (Passable: >= 4/5) | Supervised kid playtest |

Verify: Rescuing the Unicorn in Room 4 grants Dash first, then Mom's Sunflower Necklace (`1/3`) via golden text + one-shot `CluePopup`, then shows a floating `Z`/`K` prompt next to Room 4's rear `CrackedWall` into Room 5 (Dash Practice, puff-cloud catch, Crystal Caverns coming-soon sign, and one-way Fairy Arch back to Room 1); Lily smashes Room 2's `CrackedWall` (persisting via `GameState.shattered_walls`) to claim the visible `outfit_sunflower` chest and equips it live at Room 1's Mirror with free CC0 SFX, and passes at least 4 of 5 kid-playtest checklist items.

## References

- parent — _bmad-output/epic-unicorn-vertical-slice/epic-unicorn-vertical-slice.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, sections 2–4
- architecture — _bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md, Story seam contracts (2–5), Component and state flows & AD-1, AD-4
