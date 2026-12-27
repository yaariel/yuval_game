---
title: "Phase 2: Crystal Caverns & Pink-Cloud Canopy — Godot 4 Technical Blueprint"
template: arch-epic
label: "Epic Technical Design"
version: 1.0.0
category: delivery
status: final
created: "2026-12-15"
updated: "2026-12-15"
sources:
  - "../epic-crystal-caverns.md"
  - "../../project-roadmap.md"
  - "../../epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md"
  - "../../epic-unicorn-vertical-slice/epic-unicorn-vertical-slice-retrospective.md"
---

# Phase 2: Crystal Caverns & Pink-Cloud Canopy — Godot 4 Technical Blueprint

## Table of Contents

- [Context and inherited spine](#context-and-inherited-spine)
- [Codebase grounding](#codebase-grounding)
- [Story seam contracts](#story-seam-contracts)
- [Component and state flows](#component-and-state-flows)
- [Invariants and decisions](#invariants-and-decisions)
- [Stack](#stack)
- [Spine impact and deferred](#spine-impact-and-deferred)

## Context and inherited spine

- **Epic ticket:** [Phase 2: Persistence, Crystal Caverns & Pink-Cloud Canopy](../epic-crystal-caverns.md) (standalone Phase 2 epic succeeding `epic-unicorn-vertical-slice`).
- **Project roadmap:** [Project Roadmap](../../project-roadmap.md) (sections 1–4).
- **Inherited Phase 1 blueprint & retrospective:** [Phase 1 Technical Blueprint](../../epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md) (`AD-1`–`AD-6`) and [Phase 1 Retrospective](../../epic-unicorn-vertical-slice/epic-unicorn-vertical-slice-retrospective.md).
- **Story tickets:**
  - **S1:** [Save slots, Pause Menu Locket and Map, HUD banner, and Room 4 boss pan](../tickets/story-save-slots-pause-menu-locket-and-map-hud-banner-and-room-4-b.md) (`REQ-01`–`REQ-06`)
  - **S2:** [Live light-beam engine, Dash-flipped Crystal Mirrors, and Caverns 1-3](../tickets/story-live-light-beam-engine-dash-flipped-crystal-mirrors-and-cave.md) (`REQ-07`–`REQ-10`)
  - **S3:** [Pegasus 3-beam boss, Double Jump and Glide, and Pink-Cloud Glade canopy](../tickets/story-pegasus-3-beam-boss-double-jump-and-glide-and-pink-cloud-gla.md) (`REQ-11`–`REQ-15`)
  - **S4:** [Optional Star-Ride Prism Vault and Phase 2 kid-playtest gate](../tickets/story-optional-star-ride-prism-vault-and-phase-2-kid-playtest-gate.md) (`REQ-16`, `REQ-17`, `OKR-1`)
- **Target OKR:** Phase 2 Kid-Playtest Observation Checklist pass rate (`OKR-1`) — Passable: 4 of 5 checklist items passed unassisted; Good: 5 of 5 passed unassisted; Excellent: 5 of 5 passed and tester asks for Cloudy Peaks.
- **Binding invariants:** Combat-free safety (`INV-1`), Kid-friendly 5-button ceiling (`INV-2`), Vocalized Hebrew RTL (`INV-3`), Kinematic `R`-safe puzzle geometry (`INV-4`), Consistent `16x16` free-asset style (`INV-5`), Post-biome-proof optional challenges (`INV-6`).
- **Operational boundary:** Single-process local Godot 4.7.2 desktop/web-ready 2D game (`gl_compatibility` renderer, `480x270` `canvas_items` viewport). Cross-room state remains owned by `GameState` and persists to local JSON files under `user://saves/`.

## Codebase grounding

- **Shipped Phase 1 baseline (inspected 2026-12-15):**
  - `project.godot`: Godot 4.7.2, `480x270` viewport (`1440x810` window override), `Rubik-Variable.ttf`, `strings.he.translation`, 9 `InputMap` actions (`move_left`, `move_right`, `move_up`, `move_down`, `jump`, `interact`, `dash`, `reset_chime`, `locket_map`), and 7 named 2D physics layers (`1: world`, `2: player`, `3: star_block`, `4: interactable`, `5: hazard`, `6: cracked_wall`, `7: one_way`).
  - `scripts/autoload/GameState.gd` & `SfxPlayer.gd`: `GameState` already defines `TOTAL_CLUES = 3`, `SLOT_ORDER`, `KNOWN_ABILITIES = ["unicorn_dash"]`, `OutfitCatalog`-backed validation, `locked_moon_buttons`, `shattered_walls`, `opened_chests`, `collected_clues`, `fairy_arch_unlocked`, and `reset_for_tests()`.
  - `scripts/world/World.gd` & `RoomBase.gd`: `World` loads one `RoomBase` scene at a time into `RoomContainer` and manages `DialogueBox`, `DressUpPanel`, and `CluePopup`. `RoomBase.reset_unpinned_blocks()` implements deterministic **Star-Ride** (`p.get_standing_star_block()` + `p.star_ride_to()`), but `RoomBase._unhandled_input` (`line 72`) does **not** yet require `p.is_on_floor()`.
  - `scripts/player/Player.gd` (`425` lines) + `PlayerAnimator.gd` + `PlayerVfx.gd` + `OutfitCatalog.gd`: `Player` handles `IDLE_RUN`, `JUMP`, `PUSH_PULL`, `DIZZY_POOF`, and `DASH` (with `_can_air_dash` capped to 1 per floor touch) plus `Player.is_frozen_in_tree()` pausing hazards whenever `input_enabled == false`.
  - **Phase 1 retrospective carryovers still open:**
    1. World-space room banners (`BannerRoot` / `HintRoot`) scroll off-screen in rooms wider than `480px` (`deferred-work.md`).
    2. `Player.gd` (`425` lines) should delegate Phase 2 flight logic to a focused helper rather than growing into a god-class.
    3. `Room4` (`736px` wide vs. `480px` viewport) currently starts with `WizardHat` and `UnicornCage` off-screen without an entry camera pan.
    4. Spatial barrier and softlock tests must drive real physics movement frames and assert world prompts stay inside `camera_bounds`.

## Story seam contracts

### 1. Phase 2 Repository Additions

```text
project.godot                        # Adds layer_8 = "light_device"
CREDITS.md                           # Logs Phase 2 CC0 cavern tileset, Pegasus & cosmetics
scenes/
  world/
    Room1.tscn .. Room6.tscn         # Room 1..5 updated (screen-space HUD; negative-Y sky on Glade canopy rooms; Room 4 entry pan; Room 5 right cavern exit)
    Cavern1.tscn .. Cavern5.tscn     # Core Crystal Caverns rooms (Cavern 4 = Pegasus Boss; Cavern 5 = Skylight Ascent Shaft)
    Cavern6.tscn                     # Optional Star-Ride Prism Vault (entered via interactable arch in Cavern 3)
  objects/
    LightEmitter.tscn                # Axis-aligned rainbow beam source (RayCast2D chain + additive Line2D)
    CrystalMirror.tscn               # Fixed 45° pedestal mirror (`/` or `\`), flipped by Unicorn Dash
    SunCrystal.tscn                  # Live light-beam receiver emitting lit_changed(is_lit: bool)
    SunDoor.tscn                     # Live light-gated crystal barrier with non-entombment guard
  boss/
    PegasusAltar.tscn                # Raised translucent crystal dais with Left, Right, and Bottom beam facets
    CavernStormHat.tscn              # Top-skylight lightning boss controller (downward bolt, ground ripples, Beam-3 ceiling spotlights)
  ui/
    RoomHud.tscn                     # Shared CanvasLayer top banner (replaces scrolling world-space banners)
    TitleOverlay.tscn                # Vocalized Hebrew Continue / Load Slot / New Game entry overlay
    PauseMenu.tscn                   # Esc / locket_map overlay: 3-slot Memory Locket + Visited-Room Map + Manual Save/Load
scripts/
  autoload/
    SaveManager.gd                   # JSON persistence helper/autoload for user://saves/{autosave,slot_1,slot_2}.json
  player/
    PlayerFlight.gd                  # Modular Double Jump & Glide helper invoked by Player.gd
  world/
    RoomGraph.gd                     # Static room metadata (biome, map coords, connected exits, chest IDs) for PauseMenu map
```

### 2. Extended `GameState` & `SaveManager` JSON Contract (`S1` → `S4`)

`GameState` remains the single in-memory source of truth (`AD-1`), extended with the following Phase 2 fields:

| Member | Type | Default | Rule |
| :--- | :--- | :--- | :--- |
| `KNOWN_ABILITIES` | `Array[String]` | `["unicorn_dash", "pegasus_flight"]` | Appends `"pegasus_flight"` (Double Jump & Glide). |
| `has_pegasus_flight` | `bool` property | `false` | Convenience getter/setter backed by `unlocked_abilities["pegasus_flight"]`. |
| `visited_rooms` | `Array[String]` | `[]` | Appends `room_id` idempotently in `World.load_room()`; drives `PauseMenu` World Map. |
| `current_room_path` | `String` | `""` | Scene path (`"res://scenes/world/..."`) paired with `current_spawn_name` for save restoration. |
| `current_spawn_name` | `String` | `"start"` | Entry spawn marker restored on Load so Lily never spawns mid-hazard. |
| `seen_cutscenes` | `Dictionary` | `{}` | `"<room_id>:<cutscene_id>" -> true` (e.g., `"room_4:intro"`, `"cavern_4:intro"`). Set when the scene's dialogue closes, not on entry, so quitting partway replays it. |
| `cavern1_tutorial_played` | `bool` | `false` | Set when the one-time mirror tutorial of Lily's first Cavern 1 entry closes (Story 6). Old saves without the field fall back to `true` if `visited_rooms` already holds `cavern_1`. |
| `glade_hat_flight_played` | `bool` | `false` | Set on Lily's first landing above Room 5 from Cavern 5, after the hat flies off left (Story 8). It also clears Cavern 4's fallen rocks, empties the dais, and puts Pegasus on Room 5's clouds (Story 9). |
| `has_treasure_compass` | `bool` | `false` | Reserved for Phase 3 Mermaid; while `false`, `PauseMenu` map omits unopened chest markers. |

**`SaveManager` JSON Schema (`version: 1`, stored under `user://saves/autosave.json`, `slot_1.json`, `slot_2.json`):**
- Serializes `version`, `updated_unix`, `current_room_path`, `current_room_id`, `current_spawn_name`, `unlocked_abilities`, `locked_moon_buttons`, `shattered_walls`, `opened_chests`, `unlocked_outfits`, `equipped_outfit`, `collected_clues`, `visited_rooms`, `seen_cutscenes`, `intro_played`, `room2_tutorial_played`, `cavern1_tutorial_played`, `fairy_arch_unlocked`, `glade_hat_flight_played`, and `has_treasure_compass`. Missing fields take their defaults, except `cavern1_tutorial_played` (see above), so pre-Story-6 saves load without a format version bump.
- **Auto-save triggers:** Room entry in `World.load_room()` (after initial title dismissal) and every mutating progression signal on `GameState` (`ability_unlocked`, `moon_button_locked`, `clue_collected`, `wall_shattered`, `chest_opened`, `outfit_changed`) write `autosave.json`.
- **Manual slots (`slot_1`, `slot_2`):** `PauseMenu` allows saving current progress into Manual Slot 1 or Manual Slot 2 and loading `autosave`, `slot_1`, or `slot_2`; `TitleOverlay` offers `הַמְשֵׁךְ` (loads newest save), explicit slot load, and `מִשְׂחָק חָדָשׁ` (with confirmation if `autosave` exists so siblings never wipe outfits accidentally). Corrupt or unknown-version JSON files fail gracefully without crashing and surface a polite vocalized Hebrew notice.

### 3. Physics Layers & Light-Beam RayCast Mask Contract (`S2` → `S4`)

`project.godot` adds Layer 8 (`light_device`) while keeping Layers 1–7 unchanged:

| Layer | Name | Phase 2 Additions | Light-Beam `RayCast2D` Behavior |
| :--- | :--- | :--- | :--- |
| 1 | `world` | Cavern `TileMapLayer`, `MoonWall`, closed `SunDoor`, `CrystalMirror` pedestal body | **Blocks** beam on impact (unless collider is a `CrystalMirror` reflecting face on layer 8). |
| 2 | `player` | `Player` (`CharacterBody2D`) | **Ignored (Pass-through)** — Lily never blocks or flickers beams; standing in a beam adds a soft visual shimmer only. |
| 3 | `star_block` | `StarBlock` (`CharacterBody2D`) | **Blocks** beam cleanly (`StarBlock` acts as a movable shutter). |
| 4 | `interactable` | Signs, cavern vault arches, Room 1 Flower Pier, chests | **Ignored** by beam raycasts. |
| 5 | `hazard` | `VerticalLightning`, `GroundRipple`, `CeilingSpotlight` | **Ignored** by beam raycasts; `GroundRipple` dissipates on `StarBlock` (layer 3) or `world` (layer 1). |
| 6 | `cracked_wall` | `CrackedWall` (`StaticBody2D`) | **Blocks** beam until shattered by Unicorn Dash. |
| 7 | `one_way` | Glade ledges, Cavern jump-through platforms, **Pinkish Cloud Platforms** | **Ignored (Pass-through)** — vertical beams pass cleanly through thin jump-through ledges and clouds; Lily never head-bonks from below. |
| 8 | `light_device` | `CrystalMirror` prism reflector, `SunCrystal` receiver, `PegasusAltar` facets | **Reflects** (`CrystalMirror` `/` or `\`, max 5 bounces) or **Activates** (`SunCrystal` / `PegasusAltar` facet). |

- **`CrystalMirror` Dash-Flip Contract:** `CrystalMirror` is stationary (`StaticBody2D`, grid-aligned to 16px beam centers) with `angle_state: int` (`0` = `/`, `1` = `\`). When `Player` in `State.DASH` collides with `CrystalMirror`, `CrystalMirror` toggles `angle_state` **at most once per dash invocation**, plays a crystal tuning-fork chime + sparkle, and `Player` immediately ends `State.DASH` with a crisp zero-overshoot bounce-stop (`velocity.x = 0`) so Lily never pushes the mirror or slides off an adjacent ledge.
- **`SunCrystal` & `SunDoor` Live-Circuit + Anti-Softlock Contract (`INV-4`, `AD-8`):**
  - `LightEmitter` evaluates its 90° `RayCast2D` chain every physics frame and updates the lit set of `SunCrystal` receivers; unlit `SunCrystal`s deactivate immediately.
  - When a `SunDoor` transitions from open (`unlit == false`) to closed (`unlit == true`), if an overlapping `Player` or `StarBlock` occupies its doorway `Area2D`, `SunDoor` gently nudges the body outside the threshold (or defers enabling its `CollisionShape2D` until the doorway clears) so no entity is ever entombed.
  - **Level-Design Law:** No `ResetPedestal` may block a required beam unless advancing requires permanently pinning its `StarBlock` on a `MoonButton`, or every `SunDoor`-gated zone provides an always-open one-way drop/return exit when unlit.

### 4. `RoomBase` Grounded `reset_chime`, Screen-Space `RoomHud` & `play_camera_pan()` (`S1`, `S3`, `S4`)

- **Grounded-Only Reset Chime:** `RoomBase._unhandled_input` checks `p.is_on_floor()` alongside `p.input_enabled` and `p.state != Player.State.DIZZY_POOF` before calling `reset_unpinned_blocks()`. The one exception is `p.is_wedged()`: off the floor and motionless for 0.25 seconds, so a stuck Lily can always free herself. Ordinary mid-air `ר` presses are ignored, guaranteeing Lily can never recall a pit `StarBlock` out from under herself mid-jump.
- **Screen-Space `RoomHud` (`CanvasLayer`):** `RoomBase` exposes `@export var banner_key: String = ""`. `World` updates `RoomHud` on room load and hides it while modal overlays (`TitleOverlay`, `PauseMenu`, `DressUpPanel`, `CluePopup`) are open, eliminating off-screen scrolling banners in wide/tall rooms.
- **Boss Camera-Pan Helper (`RoomBase.play_camera_pan`):** Accepts an array of target world positions and durations, sets `player.set_input_enabled(false)` (which automatically freezes all hazards/projectiles via `Player.is_frozen_in_tree`), smoothly tweens `player.camera.global_position` clamped to `camera_bounds`, invokes optional step callbacks (e.g., Cavern 4's Beam-2 storm rage & empty-bridge demonstration spotlight strike), and restores camera tracking + input (or hands off to `World.show_dialogue`) when complete. Zero text is ever displayed while hazards are active.

### 5. `PlayerFlight` (`Double Jump & Glide`) & Negative-Y Pinkish Cloud Canopy (`S3`)

- **Single-Button Flight (`jump` action, `INV-2`):** `Player.gd` delegates airborne flight checks to `scripts/player/PlayerFlight.gd`:
  - `is_on_floor()` refills the Double Jump (`PlayerFlight`) and the air dash (`PlayerDash`) (`star_ride_to` also resets both).
  - While airborne (`not is_on_floor()` and `_coyote_timer <= 0.0`) with `GameState.has_pegasus_flight == true`:
    - **Double Jump:** `Input.is_action_just_pressed("jump")` while `_can_double_jump == true` consumes `_can_double_jump`, sets `velocity.y = double_jump_velocity` (`~-310.0`, combining with single jump `~57px` for `~114px` vertical reach), plays flutter SFX + wing sparkles, and cancels active glide upward.
    - **Glide:** `Input.is_action_pressed("jump")` while `velocity.y > 0.0` (descending after either single jump or double jump) caps `velocity.y = minf(velocity.y, glide_fall_speed)` (`~55.0`).
    - **Air-Dash Ceiling:** Double Jump does **not** grant a second mid-air Unicorn Dash (`_can_air_dash` remains 1 per floor touch).
- **Negative-Y Glade Sky & Walkable One-Way Pinkish Clouds (`AD-10`):**
  - Glade canopy rooms expand `camera_bounds` upward into negative Y (e.g., `Room1` `Rect2i(0, -192, 640, 462)`) without altering existing `y = 224` ground tiles, spawns, doors, or `StarBlock` coordinates.
  - Every **Pinkish Cloud Platform** uses `layer_7 (one_way)` collision (`is_one_way = true`). Decorative distant parallax clouds remain pale white/blue so **pink cloud = walkable floor** is 100% consistent across the game.
  - Cavern 5's skylight exit (`Cavern5/ExitToRoom5Sky`) lands Lily on a pink cloud above `Room5` (Story 8). A pink-cloud sky lane then runs leftward across `Room5` → `Room4` → `Room3` → `Room2` to `Room1`'s top-left **Cloudy Peaks** terrace, alongside `Room1`'s left-edge **Lakeshore Flower Pier** foreshadowing Phase 3's Mermaid Ferry. Room 5's sky arch (`ExitToCavern5`, entered with the interact button) is the only way back down into Cavern 5; `Room1` has no return arch.
  - In every glade room the lowest pink cloud sits out of single-jump reach from that room's tallest standing surface, counting a `StarBlock`'s top, so clouds stay a head-bonk-free backdrop until Double Jump.

## Component and state flows

### Extended Player Movement & Flight Flow

```mermaid
stateDiagram-v2
    [*] --> IdleRun
    IdleRun --> Jump : jump pressed (ground / coyote)
    Jump --> Jump : jump pressed mid-air [has_pegasus_flight & can_double_jump]
    Jump --> Glide : jump held & velocity.y > 0 [has_pegasus_flight]
    Glide --> Jump : jump tapped [can_double_jump] or jump released
    Glide --> IdleRun : landed on floor / one_way Pink Cloud
    Jump --> IdleRun : landed on floor / StarBlock (enables grounded R & Star-Ride)
    IdleRun --> PushPull : interact held near StarBlock
    IdleRun --> Dash : dash pressed [has_unicorn_dash]
    Jump --> Dash : dash pressed [has_unicorn_dash & can_air_dash]
    Glide --> Dash : dash pressed [has_unicorn_dash & can_air_dash]
    Dash --> Jump : hits CrystalMirror (flips / <-> \, crisp bounce-stop)
    Dash --> IdleRun : dash timer ends on floor
```

### Pegasus 3-Direction Boss & Pink-Cloud Skylight Loop (`Cavern4` → `Cavern5` → `Glade Sky`)

```mermaid
sequenceDiagram
    participant P as Player
    participant C4 as Cavern4 (Pegasus & Storm Hat)
    participant Alt as PegasusAltar (Left, Right, Bottom)
    participant GS as GameState / SaveManager
    participant Sky as Cavern5 -> Glade Pink Clouds

    P->>C4: First entry -> freeze hazards & play_camera_pan (Pegasus -> Skylight Hat -> Lily)
    P->>C4: Solve Wing 1 (CrackedWall + Dash-flip Mirror) -> Beam 1 hits Left (->)
    C4->>Alt: Facet Left lit (1/3)
    P->>C4: Solve Wing 2 (StarBlock -> MoonButton opens light-blocking MoonWall + Mirror)
    C4->>Alt: Facet Right lit (2/3)
    Alt-->>C4: 2/3 lit -> freeze hazards & play_camera_pan (Hat storm rage + demo ceiling spotlight)
    P->>C4: Climb high Crown Terrace dodging spotlights -> route Beam 3 down chute to Under-Altar prism
    C4->>Alt: Facet Bottom lit (^, 3/3 simultaneously)
    Alt-->>C4: 3/3 lit -> upward rainbow pillar blasts Hat out skylight!
    C4->>GS: unlock_ability("pegasus_flight") + collect_clue("clue_straw_hat") + autosave
    P->>Sky: Double Jump & Glide up skylight shaft -> land on walkable one-way Pinkish Cloud!
    Sky->>P: Land above Room 5 (hat flees left; Pegasus moves to Room 5's clouds) -> cloud lane across Rooms 5 to 1 to the Cloudy Peaks terrace
```

## Invariants and decisions

### AD-7 — Stationary Grid-Aligned 45° `CrystalMirror`s Flipped by Unicorn Dash
- **Binds:** `CrystalMirror`, `Player` (`State.DASH`), and `LightEmitter` (`INV-2`, `REQ-07`, `REQ-08`).
- **Prevents:** Pixel-fussy mirror block alignment for 6–10-year-olds and tap-vs-hold input conflicts on `interact` (`ק`).
- **Rule:** `CrystalMirror` never moves horizontally; Unicorn Dash toggles its `/` vs. `\` orientation once per dash and bounce-stops `Player` cleanly on contact, leaving `StarBlock` exclusively in its familiar push/pull/step/blocker role.

### AD-8 — Live Rainbow Beam Circuits with Pass-Through `Player`/`OneWay` Mask & `R`-Proof `SunDoor`s
- **Binds:** `LightEmitter`, `SunCrystal`, `SunDoor`, `RoomBase`, and all Cavern room layouts (`INV-4`, `REQ-04`, `REQ-07`, `REQ-09`, `REQ-10`).
- **Prevents:** Lily slamming `SunDoor`s in her own face by walking down a lit corridor, strobing boss beams mid-jump, or trapping herself behind a closed `SunDoor` upon pressing `ר`.
- **Rule:** Beam raycasts ignore `player` (layer 2) and `one_way` (layer 7); `reset_chime` (`ר`) requires `p.is_on_floor()` or `p.is_wedged()`; closing `SunDoor`s never entomb bodies; and every room guarantees pressing `ר` from behind any `SunDoor` leaves an open exit path (`MoonButton`-pinned beam blocker or one-way return drop).

### AD-9 — Raised Translucent Dais (`→ ↑ ←` vs. `↓`) & Frozen-Hazard Boss Camera Pans
- **Binds:** `RoomBase.play_camera_pan`, `Room4`, `Cavern4`, `PegasusAltar`, and `CavernStormHat` (`INV-1`, `INV-3`, `REQ-06`, `REQ-11`, `REQ-12`).
- **Prevents:** Off-screen boss confusion in the `480x270` viewport, reading Hebrew Nikud under attack pressure, and 90° beam-direction collisions with the Hat's downward lightning.
- **Rule:** Pegasus rests on a raised crystal dais receiving horizontal Left (`→`), horizontal Right (`←`), and vertical Bottom (`↑` under-altar) beams opposing the Hat's downward (`↓`) lightning; escalation occurs only after Beam 2; and all boss camera pans freeze hazards with zero text shown during active dodging.

### AD-10 — Negative-Y Glade Sky Expansion & Sacred One-Way Pinkish Cloud Platforms
- **Binds:** `Room1`–`Room5` camera/tile bounds, `Cavern5` exit spawn, and `Pinkish Cloud` tiles/platforms (`REQ-14`, `REQ-15`).
- **Prevents:** Breaking Phase 1 ground coordinates, early head-bonk spoilers from below, or reaching Biome 3 by any path other than the Cavern 5 skylight and the glade cloud lane.
- **Rule:** Every pinkish cloud in the game is walkable `one_way` (layer 7) terrain (decorative background clouds stay white/blue); Glade sky expansions use negative Y; and each glade room's lowest pink cloud is out of `~57px` single-jump reach from its tallest standing surface but within `~114px` Double Jump. The lane enters from Cavern 5's skylight above Room 5 and ends at Room 1's Cloudy Peaks terrace (changed from a Room 1 landing on 2026-12-18; built in Story 8).

### AD-11 — Post-Biome-Proof Solid-Airlock Optional Mastery Vaults
- **Binds:** `Cavern6` (Star-Ride Prism Vault) and future optional mastery rooms (`INV-6`, `REQ-16`).
- **Prevents:** Late-game movement abilities (`pegasus_flight`, `unicorn_dash`) cheesing optional 9–10-year-old puzzle rooms.
- **Rule:** Optional mastery rooms gate progression with `>= 160px` 1-tile vertical shafts, `MoonWall`s, and enclosed solid-ceiling/solid-floor `SunDoor` airlocks (never open jump height alone), and ensure locking either `StarBlock` in multi-block rooms leaves a valid reset/completion path.

## Stack

| Name | Version | Purpose |
| :--- | :--- | :--- |
| Godot Engine (Standard / GDScript) | 4.7.2 | Core 2D runtime, `RayCast2D`/`Line2D` light circuits, `CanvasLayer` HUD/Pause overlays, JSON `FileAccess` saves |
| GDScript | Bundled (Godot 4.7.2) | Gameplay, `SaveManager`, `PlayerFlight`, `LightEmitter`, `PauseMenu`, and headless integration suites |
| Godot Shading Language (`canvas_item`) | Bundled (Godot 4.7.2) | Dress-Up palette swap + additive prism beam / shimmer visuals (`gl_compatibility` safe) |
| Rubik Variable Font (Google Fonts) | SIL Open Font License | Crisp native-resolution vocalized Hebrew (Nikud) RTL UI across Title, Pause Map/Locket, HUD, and dialogues |

## Spine impact and deferred

- **Roadmap alignment:** Reflects the updated 5-phase [Project Roadmap](../../project-roadmap.md) (Phase 3 = Cloudy Peaks & Mermaid Pearl Treasure Compass + Enchanted Lake Ferry; `Player.State.SWIM` permanently eliminated).
- **Deferred to `bmad-build` (per-story implementation details):**
  - Selection or authoring of free CC0 `16x16` crystal cavern tiles, Pegasus sprite, Dad's Straw Hat clue illustration, and Phase 2 accessory sprites logged in `CREDITS.md` during S2/S3 asset steps.
  - Exact numeric tuning of `double_jump_velocity`, `glide_fall_speed`, `GroundRipple` speed, and `CeilingSpotlight` 1-second telegraph radius.
  - Exact vocalized Hebrew copy strings in `localization/strings.csv`.
  - Optional local `git init` + `.gitignore` baseline commit at the start of S1.
- **Deferred to Phases 3–5:**
  - Cloudy Peaks wind updrafts, Mermaid Sky-Lagoon boss, unlocking `GameState.has_treasure_compass = true` to display unopened chest icons on `PauseMenu`'s map, Mermaid Lake Ferry activation at Room 1's Flower Pier, Wizard's Castle Gauntlet, Hall of Statues finale, and English localization toggle.
