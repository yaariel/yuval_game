---
id: 1
type: story
title: "Godot foundation, Hebrew Nikud UI, and Room 1 Dress-Up Mirror"
parent: "epic-unicorn-vertical-slice"
covers: ["REQ-01", "REQ-02", "REQ-11"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3", "INV-5"]
context: ["_bmad-output/project-roadmap.md", "_bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md"]
after: []
refined: true
hitl: true
risk: medium
---

# Godot foundation, Hebrew Nikud UI, and Room 1 Dress-Up Mirror

## Description

Establish the Godot 4 project skeleton with chosen free starter assets, vocalized Hebrew RTL dialogue backed by `TranslationServer` CSV keys, forgiving kid-friendly player movement, and Room 1 featuring the Enchanted Lake vista and live 3-layer Dress-Up Mirror. A person selects and downloads the free starter art pack and Nikud-compatible Hebrew font into `CREDITS.md` first.

## Requirements

- **REQ-01 — Hebrew Nikud UI:** WHEN a dialogue box or menu opens, the UI shall render vocalized Hebrew from CSV keys with clean RTL Nikud alignment.
- **REQ-02 — Forgiving player movement:** WHEN the player moves or jumps, `Player` shall respond with coyote time and jump buffering using the 5-button input map.
- **REQ-11 — Three-layer Dress-Up Mirror:** WHEN Lily interacts with the Dress-Up Mirror, the UI shall swap hair/dress palette color, head accessory socket, and sparkle trail live.
- **REQ-01-F1 — Missing key fallback:** IF a translation CSV key is missing, THEN the UI shall display a visible placeholder key without crashing.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Kid-friendly button ceiling), `INV-3` (Hebrew RTL with Nikud), `INV-5` (Consistent free-asset style).
- Must not include: English translation strings (`en` column stays empty/deferred to Phase 4), Star Blocks, or Unicorn Dash mechanics.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 / REQ-01-F1 | Open Room 1 intro dialogue and trigger a missing CSV key in Godot 4.7.2 | Vocalized Hebrew (`he`) text renders RTL with crisp unclipped Nikud (`AD-3`); missing key shows raw key without crashing | Manual Godot run |
| REQ-02 | Press Move + Jump slightly past ledge edge or just before landing | `Player` jumps cleanly using coyote time and jump buffering within the 5-button InputMap (`INV-2`) | Manual Godot run |
| REQ-11 | Interact with Dress-Up Mirror (`E`/`Shift`), toggle color, crown, and sparkle trail | `GameState.equipped_outfit` updates Lily's palette shader, `HeadSocket`/`BackSocket` `Marker2D`s, and `GPUParticles2D` trail live (`AD-4`) | Manual Godot run |
| INV-5 / AD-1 / AD-3 / AD-5 | Inspect `project.godot`, `CREDITS.md`, and Room 1 in Godot 4.7.2 Standard | `gl_compatibility` renderer, `480x270` `canvas_items` viewport with `Nearest` 2D filter, `World` + `Room1` + `GameState` autoload, and `16x16` assets logged in `CREDITS.md` | File inspection & Godot run |

Verify: In Godot 4.7.2 Standard (`gl_compatibility`), Lily runs and jumps smoothly in Room 1 (`480x270` pixel-art viewport), opens a vocalized Hebrew RTL dialogue box with crisp Nikud, and swaps hair/dress color, a pinned crown, and a sparkle trail at the Dress-Up Mirror via `GameState`.

## References

- parent — _bmad-output/epic-unicorn-vertical-slice/epic-unicorn-vertical-slice.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, sections 3–4
- architecture — _bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md, Story seam contracts (1–5) & AD-1, AD-3, AD-4, AD-5
