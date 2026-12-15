---
title: "Phase 1: The Unicorn Vertical Slice — Godot 4 Technical Blueprint"
template: arch-epic
label: "Epic Technical Design"
version: 1.1.0
category: delivery
status: final
created: "2026-12-07"
updated: "2026-12-08"
sources:
  - "../epic-unicorn-vertical-slice.md"
  - "../tickets/story-godot-foundation-hebrew-nikud-ui-and-room-1-dress-up-mirror.md"
  - "../tickets/story-star-blocks-rooms-2-4-and-wizard-hat-unicorn-rescue-boss.md"
  - "../tickets/story-wall-break-dash-backtrack-rewards-and-kid-playtest-gate-buil.md"
  - "../../project-roadmap.md"
---

# Phase 1: The Unicorn Vertical Slice — Godot 4 Technical Blueprint

## Table of Contents

- [Context and inherited spine](#context-and-inherited-spine)
- [Codebase grounding](#codebase-grounding)
- [Story seam contracts](#story-seam-contracts)
- [Component and state flows](#component-and-state-flows)
- [Invariants and decisions](#invariants-and-decisions)
- [Stack](#stack)
- [Spine impact and deferred](#spine-impact-and-deferred)

## Context and inherited spine

- **Epic ticket:** [Phase 1: The Unicorn Vertical Slice](../epic-unicorn-vertical-slice.md) (standalone Phase 1 epic; no parent Architecture Spine exists).
- **Project roadmap:** [Project Roadmap](../../project-roadmap.md) (sections 1–5).
- **Story tickets:**
  - **S1:** [Godot foundation, Hebrew Nikud UI, and Room 1 Dress-Up Mirror](../tickets/story-godot-foundation-hebrew-nikud-ui-and-room-1-dress-up-mirror.md) (`REQ-01`, `REQ-02`, `REQ-11`)
  - **S2:** [Star Blocks, Rooms 2-4, and Wizard Hat Unicorn rescue boss](../tickets/story-star-blocks-rooms-2-4-and-wizard-hat-unicorn-rescue-boss.md) (`REQ-03`–`REQ-08`)
  - **S3:** [Wall-Break Dash backtrack, rewards, and kid-playtest gate build](../tickets/story-wall-break-dash-backtrack-rewards-and-kid-playtest-gate-buil.md) (`REQ-09`, `REQ-10`, `REQ-12`)
- **Target OKR:** Phase 1 Kid-Playtest Checklist pass rate (`OKR-1`) — Passable: 4 of 5 checklist items passed unassisted; Good: 5 of 5 passed unassisted; Excellent: 5 of 5 passed and tester asks to keep playing.
- **Binding invariants:** Combat-free safety (`INV-1`), Kid-friendly button ceiling (`INV-2`), Hebrew RTL with Nikud (`INV-3`), Kinematic push-blocks (`INV-4`), Consistent free-asset style (`INV-5`).
- **Compact paradigm & operational boundary:** Single-process local Godot 4.7.2 desktop 2D game written in GDScript with the Compatibility renderer (preserving Phase 4 single-threaded HTML5 export). All Phase 1 state lives in memory in a single `GameState` autoload; disk persistence is deferred to Phase 2.
- **Telemetry / verification hook:** Phase 1 uses manual Godot 4 run checks per story and a supervised 5-item kid-playtest observation checklist (`OKR-1`, `REQ-12`); no analytics backend exists.

## Codebase grounding

- **Repository state (inspected 2026-12-07):** Greenfield repository. The root contains `.agents/`, `.claude/`, `_bmad/`, `_bmad-output/`, `package.json`, `package-lock.json`, `node_modules/`, and `skills-lock.json`.
- **Engine state:** No `project.godot`, scenes, GDScript files, shaders, localization CSVs, or `CREDITS.md` exist yet. Story S1 initializes the Godot 4.7.2 project root in this repository.

## Story seam contracts

These contracts define every shared interface that Stories S1, S2, and S3 build against so each story lands cleanly without reworking earlier scenes.

### 1. Repository Folder Layout

```text
project.godot
CREDITS.md
scenes/
  world/          # World.tscn (root scene switcher), Room1..Room5.tscn
  player/         # Player.tscn (CharacterBody2D + 3-layer Dress-Up rig)
  objects/        # StarBlock.tscn, ResetPedestal.tscn, MoonButton.tscn,
                  # CrackedWall.tscn, DressUpMirror.tscn, RewardPickup.tscn, RoomExit.tscn
  boss/           # WizardHat.tscn, MagicZap.tscn, UnicornCage.tscn
  ui/             # DialogueBox.tscn, DressUpPanel.tscn, CluePopup.tscn
scripts/
  autoload/       # GameState.gd
  world/          # World.gd, RoomBase.gd, RoomExit.gd
  player/         # Player.gd, DressUpController.gd
  objects/        # StarBlock.gd, MoonButton.gd, CrackedWall.gd, DressUpMirror.gd
  boss/           # WizardHat.gd, MagicZap.gd
  ui/             # DialogueBox.gd, DressUpPanel.gd
shaders/          # palette_swap.gdshader
localization/     # strings.csv (imported as strings.he.translation)
assets/
  sprites/        # Consistent 16x16 pixel-art packs (nearest filter)
  fonts/          # Rubik or Varela Round (.ttf, SIL OFL)
  audio/          # Light Phase 1 SFX (.wav / .ogg)
```

### 2. `GameState` Autoload Contract (`scripts/autoload/GameState.gd`)

`GameState` is the single in-memory source of truth across room transitions. No room script stores cross-room progression locally.

| Member | Type | Owner (Writes) | Consumers (Reads) | Rule |
| :--- | :--- | :--- | :--- | :--- |
| `has_unicorn_dash` | `bool` (default `false`) | S2 (`Room4` boss rescue) | S2 (`Player`), S3 (`Player`, `CrackedWall`) | Unlocks `dash` input permanently for the session. |
| `locked_moon_buttons` | `Dictionary` (`String -> bool`) | S2 (`MoonButton`) | S2 (`MoonButton`, `Room4`) | Keys use `<room_id>:<button_id>`. Reset Chime never clears this map. |
| `shattered_walls` | `Dictionary` (`String -> bool`) | S3 (`CrackedWall`) | S2/S3 (`Room2` on load) | Keys use `<room_id>:<wall_id>`. Shattered walls stay open on re-entry. |
| `unlocked_outfits` | `Array[String]` | S1 (starter set), S3 (Outfit #1) | S1/S3 (`DressUpPanel`) | Stores stable outfit/accessory IDs (e.g., `"palette_pink"`, `"crown_gold"`, `"outfit_sunflower"`). |
| `equipped_outfit` | `Dictionary` | S1/S3 (`DressUpPanel`) | S1–S3 (`Player` on spawn/update) | Keys: `palette_id: String`, `head_id: String`, `back_id: String`, `trail_id: String`. |
| `collected_clues` | `Array[String]` | S3 (`Room5` clue pickup) | S3 (`CluePopup`) | Stores clue IDs (Phase 1: `"clue_sunflower_necklace"`). |
| `current_room_id` | `String` | S1–S3 (`World`) | S1–S3 (`World`) | Active room key (`"room_1"`..`"room_5"`). |

**Signals emitted by `GameState`:**
- `outfit_changed(equipped: Dictionary)` — `Player` subscribes to update palette shader, `Marker2D` socket sprites, and `GPUParticles2D` trail live.
- `ability_unlocked(ability_id: String)` — `Player` and UI subscribe when `"unicorn_dash"` unlocks.
- `moon_button_locked(button_key: String)` — `Room4` boss controller subscribes to count locked buttons (`3` triggers Unicorn rescue).
- `clue_collected(clue_id: String)` — UI subscribes to open the illustrated Hebrew Nikud `CluePopup`.

### 3. Input Map Contract (`INV-2` — Max 5 Core Action Buttons)

`project.godot` defines these exact InputMap action names; no story adds a 6th core gameplay button:

| Action Name | Primary Keyboard | Optional Gamepad | Behavior |
| :--- | :--- | :--- | :--- |
| `move_left` / `move_right` / `move_up` / `move_down` | Arrows or `WASD` | Left Stick / D-Pad | Directional movement (not counted toward the 5-button ceiling). |
| `jump` | `Space` | `A` / Cross | Jump with coyote time and jump buffering (S1). |
| `interact` | `E` or `Shift` | `X` / Square | Tap for Dress-Up Mirror / dialogue; hold to push/pull `StarBlock` (S1–S2). |
| `dash` | `Z` or `K` | `B` / Circle | Unicorn Wall-Break Dash; ignored until `GameState.has_unicorn_dash == true` (S3). |
| `reset_chime` | `R` | `Y` / Triangle | Returns unpinned `StarBlock` instances in the current room to pedestals (S2). |
| `locket_map` | `M` or `Tab` | `Select` / View | Reserved 5th action slot for Memory Locket / clue viewer (S3). |

### 4. Physics Collision Layers Contract

All stories share one fixed 2D collision layer table in `project.godot`:

| Layer | Name | Used By | Collides With (Mask) |
| :--- | :--- | :--- | :--- |
| 1 | `world` | Room `TileMapLayer` solid geometry | — (static environment) |
| 2 | `player` | `Player` (`CharacterBody2D`) | `world` (1), `star_block` (3), `cracked_wall` (6), `one_way` (7) |
| 3 | `star_block` | `StarBlock` (`CharacterBody2D`) | `world` (1), `star_block` (3), `cracked_wall` (6) |
| 4 | `interactable` | `DressUpMirror`, `RoomExit`, `MoonButton`, `RewardPickup` (`Area2D`) | Detects `player` (2) or `star_block` (3) per node |
| 5 | `hazard` | `MagicZap` (`Area2D`) | Detects `player` (2), `star_block` (3), `world` (1) |
| 6 | `cracked_wall` | `CrackedWall` (`StaticBody2D`) | Solid to `player` (2) & `star_block` (3); shatters on `Player` in `DASH` state |
| 7 | `one_way` | Drop-through/jump-up ledges (`TileMapLayer`) | `player` (2) with one-way collision enabled |

### 5. Scene Seam Contracts

- **`World` & `RoomBase` (`Room1`–`Room5`):** Each room scene inherits `RoomBase` and contains named `Marker2D` nodes under `Spawns/` (e.g., `Spawns/from_room_1`, `Spawns/safe_ledge`). Each `RoomExit` (`Area2D`) exports `target_room_path: String` and `target_spawn_name: String` and emits `transition_requested(target_room_path, target_spawn_name)` to `World`.
- **`Player` 3-Layer Dress-Up Rig (S1 → S3):** `Player` exposes `Sprite2D` (with `palette_swap.gdshader`), `HeadSocket` (`Marker2D`), `BackSocket` (`Marker2D`), and `SparkleTrail` (`GPUParticles2D`). `DressUpController` applies `GameState.equipped_outfit` on `_ready()` and on `GameState.outfit_changed`.
- **`StarBlock` & `ResetPedestal` (S2):** `StarBlock` (`CharacterBody2D`) stores `home_position: Vector2` from its linked `ResetPedestal` and `is_locked_on_button: bool`. When `RoomBase` receives `reset_chime`, every `StarBlock` with `is_locked_on_button == false` teleports back to `home_position` with a sparkle effect.
- **`WizardHat` & `MagicZap` (S2):** `WizardHat` plays a 1.0-second visual wind-up glow before spawning `MagicZap`. When `MagicZap` hits `StarBlock` (layer 3), `MagicZap` dissipates harmlessly. When `MagicZap` hits `Player` (layer 2), `Player` enters `DIZZY_POOF` and returns to `RoomBase.last_safe_position` without clearing `GameState.locked_moon_buttons`.
- **`CrackedWall` (S2 placement → S3 smash):** Placed in `Room2` during S2 with `wall_id = "room_2:crystal_wall"`. On `_ready()`, `CrackedWall` calls `queue_free()` if `GameState.shattered_walls.get(wall_id, false)` is `true`. Before Dash unlock, touching `CrackedWall` plays a shimmer hint (`REQ-09-F1`). During `Player` `DASH` state, `CrackedWall` records itself in `GameState.shattered_walls`, spawns rainbow sparkles, and frees itself.
- **Localization CSV (`localization/strings.csv`, S1–S3):** Columns are `keys,he,en` (`en` left empty for Phase 4). `ProjectSettings` sets `internationalization/locale/test = "he"`. Every `Control` root sets `layout_direction = Control.LAYOUT_DIRECTION_LOCALE`. Missing keys fall back to displaying the raw key string (`REQ-01-F1`) via a helper `Loc.tr_safe(key)` or `tr(key)` check.

## Component and state flows

### Player State Machine

```mermaid
stateDiagram-v2
    [*] --> IdleRun
    IdleRun --> Jump : jump pressed (ground or coyote window)
    Jump --> IdleRun : landed (triggers buffered jump if queued)
    IdleRun --> PushPull : interact held near StarBlock
    PushPull --> IdleRun : interact released or block separates
    IdleRun --> Dash : dash pressed [has_unicorn_dash]
    Jump --> Dash : dash pressed [has_unicorn_dash]
    Dash --> IdleRun : dash timer ends (on floor)
    Dash --> Jump : dash timer ends (in air)
    IdleRun --> DizzyPoof : hit by MagicZap
    Jump --> DizzyPoof : hit by MagicZap
    PushPull --> DizzyPoof : hit by MagicZap
    Dash --> DizzyPoof : hit by MagicZap
    DizzyPoof --> IdleRun : repositioned to safe ledge (0.6s)
```

### Vertical Slice Core Loop (Boss Rescue → Backtrack Smash → Dress-Up)

```mermaid
sequenceDiagram
    participant P as Player
    participant R4 as Room4 (WizardHat Boss)
    participant GS as GameState
    participant W as World
    participant R2 as Room2 (CrackedWall)
    participant R5 as Room5 (Reward Chamber)
    participant M as Room1 (DressUpMirror)

    P->>R4: Push StarBlocks onto 3 MoonButtons
    R4->>GS: locked_moon_buttons[key] = true (x3)
    GS-->>R4: 3 buttons locked
    R4->>R4: Dismiss WizardHat & free Unicorn
    R4->>GS: has_unicorn_dash = true
    P->>W: Exit Room4 -> Enter Room2
    W->>R2: Load Room2 & spawn Player
    P->>R2: Unicorn Dash into CrackedWall
    R2->>GS: shattered_walls["room_2:crystal_wall"] = true
    R2->>R2: Shatter with rainbow sparkles
    P->>W: Enter Room5
    P->>R5: Collect Outfit #1 & Sunflower Necklace Clue #1
    R5->>GS: Append outfit & clue IDs
    P->>W: Return to Room1
    P->>M: Interact with DressUpMirror
    M->>GS: Update equipped_outfit
    GS-->>P: outfit_changed -> live shader, socket & trail update
```

## Invariants and decisions

### AD-1 — Separate Room Scenes with `GameState` Autoload
- **Binds:** `World`, `Room1`–`Room5`, `GameState`, and all cross-room puzzle objects (`MoonButton`, `CrackedWall`, `DressUpMirror`).
- **Prevents:** Scene merge conflicts across Stories S1–S3 and lost puzzle state when backtracking from Room 4 to Room 2 and Room 1.
- **Rule:** `World` loads one room scene at a time and reads cross-room progression exclusively from `GameState`.
- **Why:** Isolates each room for solo iteration while preserving locked switches (`REQ-05`), shattered walls (`REQ-09`), and dress-up state (`REQ-11`).

### AD-2 — Kinematic `CharacterBody2D` Push-Blocks with Pedestal Reset
- **Binds:** `StarBlock`, `ResetPedestal`, and `Player` push/pull interaction (`INV-4`, `REQ-03`, `REQ-04`).
- **Prevents:** Physics tumbling, jittering, and soft-locked rooms when a 6–10-year-old pushes a block into a corner (`OKR-1`).
- **Rule:** `StarBlock` extends `CharacterBody2D` and resets only unpinned blocks to `ResetPedestal` positions on `reset_chime`.
- **Why:** Guarantees deterministic horizontal sliding and safe standing ledges without erasing locked `MoonButton` progress (`REQ-05`).

### AD-3 — Pixel-Art World Scale with Native-Resolution Hebrew UI
- **Binds:** `project.godot` display settings, all 2D world sprites, and all Hebrew Nikud `Control` nodes (`INV-3`, `INV-5`, `REQ-01`).
- **Prevents:** Blurry or clipped Hebrew Nikud vowel dots and mixed-resolution "asset soup".
- **Rule:** `project.godot` configures a `480x270` base viewport with `canvas_items` stretch mode and `Nearest` default 2D texture filtering.
- **Why:** Scales `16x16` pixel art cleanly 4× to 1080p while rendering Rubik/Varela Round Nikud fonts at crisp native screen resolution (`OKR-1`).

### AD-4 — Single-Shader Palette Swap + Socket Rig for Dress-Up
- **Binds:** `Player`, `DressUpController`, `palette_swap.gdshader`, and `DressUpMirror` (`REQ-11`).
- **Prevents:** Combinatorial sprite-sheet multiplication across outfits and colors.
- **Rule:** `DressUpController` updates `palette_swap.gdshader` uniforms, `HeadSocket`/`BackSocket` `Marker2D` textures, and `GPUParticles2D` trail presets from `GameState.equipped_outfit`.
- **Why:** Delivers live dress-up feedback on top of one free base character sprite with zero extra walk-cycle frames.

### AD-5 — Standard Godot 4.7.2 (GDScript) with Compatibility Renderer
- **Binds:** Project runtime, all scripts, and renderer configuration.
- **Prevents:** Phase 4 Web (HTML5) export blockers caused by Godot 4 .NET/C# WebAssembly limitations.
- **Rule:** All Phase 1 gameplay and UI scripts use GDScript in Godot 4.7.2 Standard with the `gl_compatibility` renderer.
- **Why:** Keeps solo iteration zero-SDK and guarantees single-threaded itch.io HTML5 export readiness later.

### AD-6 — Non-Punishing Hazard Recovery
- **Binds:** `WizardHat`, `MagicZap`, `Player`, and `RoomBase` (`INV-1`, `REQ-06`, `REQ-07`).
- **Prevents:** Combat health bars, Game Over screens, or frustrating boss-room resets for 6–10-year-olds (`OKR-1`).
- **Rule:** `MagicZap` triggers a 0.6-second `DIZZY_POOF` state that moves `Player` to `RoomBase.last_safe_position` without modifying `GameState.locked_moon_buttons`.
- **Why:** Preserves emotional stakes while keeping fail states instant and frustration-free.

## Stack

| Name | Version | Purpose |
| :--- | :--- | :--- |
| Godot Engine (Standard / GDScript) | 4.7.2 | Core 2D engine, scene tree, HarfBuzz RTL text, HTML5-ready Compatibility renderer |
| GDScript | Bundled (Godot 4.7.2) | Gameplay, state machine, UI, and `GameState` autoload |
| Godot Shading Language (`canvas_item`) | Bundled (Godot 4.7.2) | Lightweight 3-layer Dress-Up palette-swap shader (`palette_swap.gdshader`) |
| Rubik or Varela Round Font (Google Fonts) | SIL Open Font License | Rounded, Nikud-clean Hebrew UI typography (verified in S1 Day-1 spike) |

## Spine impact and deferred

- **Parent spine impact:** None (standalone Phase 1 epic; no parent `arch-spine` exists).
- **Deferred to `bmad-build` (per-story implementation details):**
  - Exact numeric movement tuning constants (walk speed, jump velocity, coyote time ms, jump buffer ms, dash speed/duration) tuned interactively during S1/S3.
  - Exact tilemap room layouts and decorative props inside `Room1`–`Room5`.
  - Selection and download of the specific free `16x16` sprite packs, tileset, and SFX clips logged in `CREDITS.md` during S1/S3 HITL steps.
  - Exact dialogue line copy in `localization/strings.csv` (beyond the semantic key convention).
- **Deferred to Phases 2–4 (per epic Boundaries):**
  - Disk save/load persistence (`Resource`/JSON), Hub Cottage map, Biomes 2–4 mechanics, and `en` translation column.
