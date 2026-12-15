---
type: epic
title: "Phase 1: The Unicorn Vertical Slice"
status: done
okrs: ["OKR-1"]
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-5"]
sources: ["_bmad-output/project-roadmap.md"]
companions: ["_bmad-output/project-roadmap.md", "_bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md"]
after: []
refined: true
risk: medium
---

# Phase 1: The Unicorn Vertical Slice

## Description

Build a complete, joyful 5–10 minute playable Godot 4 vertical slice of *Lily's Magical Adventure* (*המסע הקסום של לילי*) in Hebrew with Nikud: Lily explores the Sunlit Glade (5 core rooms plus the optional Room 6 Star Shrine trial unlocked in Room 3 after banishing Room 3's Wizard Hat), solves push/pull/recall Star Block puzzles, rescues the Unicorn from the Wizard's Enchanted Hat to unlock Wall-Break Dash and Parent Clue #1, practices Dash through Room 5 (Crystal Caverns Entry) before looping back to Room 1 via the Fairy Arch, backtracks into Room 2 to smash the cracked crystal wall for Outfit Piece #1, earns the Star Sparkle Trail in the optional Star Shrine, and tries on her new looks at the Dress-Up Mirror. Derived from [_bmad-output/project-roadmap.md](file:///c:/repos/yuval_game/_bmad-output/project-roadmap.md).

## Outcome

A 6–10-year-old Israeli player completes the 5-room Sunlit Glade vertical slice unassisted in vocalized Hebrew, proving the core combat-free Metroidvania and dress-up loop before any Phase 2 biome work begins.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Phase 1 Kid-Playtest Checklist pass rate | No playable build | 4 of 5 checklist items passed unassisted | 5 of 5 checklist items passed unassisted | 5 of 5 passed and tester asks to keep playing | Silent observation of 6–10-year-old playtest against 5-item checklist | S3 |

## Invariants

- **INV-1 — Combat-free safety:** The game shall exclude enemy HP, player health bars, and Game Over screens across every room.
- **INV-2 — Kid-friendly button ceiling:** The game shall map all Phase 1 actions to at most 5 core action buttons alongside directional movement.
- **INV-3 — Hebrew RTL with Nikud:** Every player-facing Phase 1 string shall load from a `TranslationServer` CSV key in vocalized Hebrew (`he`) with RTL layout.
- **INV-4 — Kinematic push-blocks:** Every pushable `StarBlock` shall use `CharacterBody2D` physics (never `RigidBody2D`) and never soft-lock room progression.
- **INV-5 — Consistent free-asset style:** Every Phase 1 visual and audio asset shall share one consistent style scale and be logged in `CREDITS.md`.

## Requirements

- **REQ-01 — Hebrew Nikud UI:** WHEN a dialogue box or menu opens, the UI shall render vocalized Hebrew from CSV keys with clean RTL Nikud alignment.
- **REQ-02 — Forgiving player movement:** WHEN the player moves or jumps, `Player` shall respond with coyote time and jump buffering using the 5-button input map.
- **REQ-03 — Star Block push and pull:** WHEN Lily grabs a `StarBlock`, `StarBlock` shall slide horizontally with Lily and support standing on top to reach ledges.
- **REQ-04 — Reset Chime recovery:** WHEN the player triggers the Reset Chime, the room shall return all Star Blocks to pedestals without resetting locked switches.
- **REQ-05 — Moon Button persistence:** WHEN a `StarBlock` rests on a `MoonButton`, the button shall lock permanently with a chime and sparkle visual feedback.
- **REQ-06 — Telegraphed Wizard Hat zaps:** WHEN `WizardHat` prepares a zap, it shall show a 1-second wind-up glow before firing a slow horizontal projectile.
- **REQ-07 — Non-punishing zap recovery:** IF a magic zap hits Lily, THEN the game shall play a dizzy-poof and return Lily to the last safe ledge with locked buttons intact.
- **REQ-08 — Unicorn rescue and Dash unlock:** WHEN all 3 Moon Buttons lock, the boss room shall free the Unicorn, dismiss `WizardHat`, and grant Lily Wall-Break Dash.
- **REQ-09 — Cracked crystal wall smash & Dash practice loop:** WHEN Lily Unicorn-Dashes into a `CrackedWall`, the wall shall shatter with rainbow sparkles and open the hidden path permanently, including Room 4's post-rescue practice passage into Room 5 (Dash Practice & Crystal Caverns Entry looping back to Room 1 via Fairy Arch) and Room 2's crystal chest alcove.
- **REQ-10 — Creature Clue #1 & Backtrack Outfit #1:** WHEN Lily rescues the Unicorn in Room 4, the Unicorn shall grant Parent Clue #1 (Mom's Sunflower Necklace) with an illustrated Hebrew popup; WHEN Lily smashes Room 2's cracked crystal wall, she shall collect Outfit Piece #1 (Sunflower Wreath) from the visible alcove chest.
- **REQ-11 — Three-layer Dress-Up Mirror:** WHEN Lily interacts with the Dress-Up Mirror, the UI shall swap hair/dress palette color, head accessory socket, and sparkle trail live.
- **REQ-12 (OKR-1) — Playtest verification:** WHEN the 5-room Sunlit Glade build is ready, a kid playtest shall record pass/fail against all 5 checklist items.
- **REQ-13 — Post-banishment Star Shrine access:** WHEN Room 3's `WizardHat` is banished, Room 3 shall unlock an interactable Star Shrine entrance leading to an optional pure-Star-Block trial room.
- **REQ-14 — Star Shrine block-recall puzzle:** WHEN Lily solves the Star Shrine's multi-tier Star Block and Reset Chime puzzle without Unicorn Dash, the Shrine shall unlock its reward chest.
- **REQ-15 — Earned Star Sparkle Trail:** WHEN Lily opens the Star Shrine chest, the game shall unlock the Star Sparkle Trail instead of granting that trail at startup.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** | Godot 4 foundation, free assets, Hebrew Nikud RTL UI, forgiving movement, and Room 1 Dress-Up Mirror | REQ-01, REQ-02, REQ-11 | INV-1, INV-2, INV-3, INV-5 | — |
| **S2** | Star Blocks, Reset Chime, Rooms 2–4, and Wizard's Enchanted Hat Unicorn Rescue Boss | REQ-03, REQ-04, REQ-05, REQ-06, REQ-07, REQ-08 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |
| **S3** | Unicorn Wall-Break Dash practice loop (Room 5), Room 2 backtrack outfit, Creature Clue #1, free CC0 SFX, and kid-playtest gate build | REQ-09, REQ-10, REQ-12 | INV-1, INV-2, INV-3, INV-5 | OKR-1 |
| **S4** | Optional Star Shrine mastery trial (Room 6) off Room 3 post-Hat banishment, spoiler-free Hebrew signage, and earned Star Sparkle Trail | REQ-13, REQ-14, REQ-15 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |

## Done when

- All 6 Sunlit Glade rooms (Rooms 1–5 plus optional Room 6 Star Shrine) play start-to-finish in Godot 4 with vocalized Hebrew RTL text (`INV-3`, `REQ-01`).
- Lily can push/pull/reset Star Blocks (`INV-4`), rescue the Unicorn from `WizardHat`, smash `CrackedWall`, collect Outfit Piece #1 + Parent Clue #1, beat the optional post-Room-3-Hat Star Shrine to earn the Star Sparkle Trail, and equip unlocked looks at the Dress-Up Mirror (`REQ-02`–`REQ-11`, `REQ-13`–`REQ-15`).
- Zero combat mechanics, zero health bars, and <= 5 core action buttons (`INV-1`, `INV-2`), with all free assets logged in `CREDITS.md` (`INV-5`).
- A 6–10-year-old playtest achieves at least the Passable band (4/5) on `OKR-1` (`REQ-12`).

## Boundaries

- Non-goal: English translation column and language toggle (deferred to Phase 4; CSV keys only in Phase 1).
- Non-goal: Crystal Caverns (Pegasus), Cloudy Peaks (Mermaid), Enchanted Lake swimming, or Hall of Statues finale (deferred to Phases 2–3).
- Non-goal: Save/load persistence or full Hub Cottage world map (deferred to Phase 2).
- Non-goal: Hand-drawn frame-by-frame wardrobe sprites (use 3-layer palette swap + socket + particle system).

## References

- roadmap — _bmad-output/project-roadmap.md, sections 1–5
- architecture — _bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md, sections Story seam contracts and Invariants and decisions

## Notes

- Decision (2026-12-07): Hobby/solo stakes with full design already settled in `_bmad-output/project-roadmap.md`; created standalone Phase 1 epic directly without separate `prd-epic`, `ux-epic`, or `arch-epic` runs.
- Decision (2026-12-07): Hebrew-only for Phase 1 using `TranslationServer` CSV keys; English translation deferred to Phase 4.
- Decision (2026-12-08): Adopted Godot 4.7.2 Technical Blueprint (`arch-epic-unicorn-vertical-slice.md`, `AD-1`–`AD-6`) as companion and synced seam contracts into Stories 1–3.
- Decision (2026-12-11): Revised Story 3 — scaled parent clues to 3 mandatory creature-granted clues (Unicorn grants Clue #1 in Room 4), deferred Memory Locket + World Map to the Phase 2 Pause Menu, placed Outfit Piece #1 visibly inside Room 2's cracked-wall alcove, repurposed Room 5 as the Dash Practice & Crystal Caverns Entry looping back to Room 1 via a Fairy Arch, and locked real free CC0 SFX assets.
- Decision (2026-12-13): Age-7 playtest validated Phase 1 base slice; added Story 4 (`REQ-13`–`REQ-15`, sequenced `after = [3]`) as an optional pure-Star-Block mastery room (`Room 6: Shrine of Stars`) for older players (9–10), accessible in Room 3 only after banishing Room 3's `WizardHat`, moving `trail_stars` out of starter Mirror unlocks into the Shrine chest, keeping `(ר מַחֲזִיר קֻבִּיּוֹת)` in the top UI bar, and placing spoiler-free optional-challenge signage inside the Shrine entrance (zero Unicorn mention).
- Decision (2026-12-14): Recorded age-7 playtest scorecard (`5/5` unassisted + asked to keep playing — `OKR-1` **Excellent** in `phase1-playtest-results.md`), finalized post-playtest polish (Birthday Wreath rename/recolor on `outfit_sunflower`, Star Button rename/emblem, smooth parallax, official deterministic Star-Ride mechanic with `>= 48px` solid pedestal headroom), confirmed Phase 2 carryover items (screen-space HUD banners, Git init, Room/WizardHat deduplication, `Player.gd` modularization, Biome 2 Star-Ride teaching shrine), and closed Phase 1 (`status: done`).
