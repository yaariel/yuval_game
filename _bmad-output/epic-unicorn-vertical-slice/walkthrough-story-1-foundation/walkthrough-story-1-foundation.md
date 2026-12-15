# Walkthrough: Story 1 — Godot foundation, Hebrew Nikud UI, and Room 1 Dress-Up Mirror

Current block: **Complete** (all 7 blocks accepted)

- [x] **Block 1 — Intent** *(done)*
- [x] **Block 2 — Broad strokes** *(done)*
- [x] **Block 3 — Forgiving platformer movement & animated sockets** *(done)*
- [x] **Block 4 — Live 3-layer Dress-Up Mirror & palette swap** *(done)*
- [x] **Block 5 — Vocalized Hebrew RTL localization & DialogueBox** *(done)*
- [x] **Block 6 — Room 1 vista, tile layers & room-switching seam** *(done)*
- [x] **Block 7 — Periphery** *(done)*

---

## Block 1 — Intent *(done)*

*Source: [story-godot-foundation-hebrew-nikud-ui-and-room-1-dress-up-mirror.md](../tickets/story-godot-foundation-hebrew-nikud-ui-and-room-1-dress-up-mirror.md#L18-L33) (verbatim).*

Establish the Godot 4 project skeleton with chosen free starter assets, vocalized Hebrew RTL dialogue backed by `TranslationServer` CSV keys, forgiving kid-friendly player movement, and Room 1 featuring the Enchanted Lake vista and live 3-layer Dress-Up Mirror. A person selects and downloads the free starter art pack and Nikud-compatible Hebrew font into `CREDITS.md` first.

- **REQ-01 — Hebrew Nikud UI:** WHEN a dialogue box or menu opens, the UI shall render vocalized Hebrew from CSV keys with clean RTL Nikud alignment.
- **REQ-02 — Forgiving player movement:** WHEN the player moves or jumps, `Player` shall respond with coyote time and jump buffering using the 5-button input map.
- **REQ-11 — Three-layer Dress-Up Mirror:** WHEN Lily interacts with the Dress-Up Mirror, the UI shall swap hair/dress palette color, head accessory socket, and sparkle trail live.
- **REQ-01-F1 — Missing key fallback:** IF a translation CSV key is missing, THEN the UI shall display a visible placeholder key without crashing.

Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Kid-friendly button ceiling), `INV-3` (Hebrew RTL with Nikud), `INV-5` (Consistent free-asset style). Must not include English translation strings, Star Blocks, or Unicorn Dash mechanics.

---

## Block 2 — Broad strokes *(done)*

Story 1 initializes the Godot 4.7.2 GDScript project from scratch with a single-room `World` switcher, a `GameState` autoload as the sole cross-room source of truth, and Room 1 playable end-to-end in vocalized Hebrew. Open these four entry points in order to see the whole mechanism:

- [project.godot](../../../project.godot#L1-L152) — configures the `480x270` `canvas_items` Nearest-filter viewport, `gl_compatibility` renderer, `GameState` autoload, 5-button InputMap, 7 physics layers, and Hebrew (`he`) locale with Rubik default font.
- [GameState.gd](../../../scripts/autoload/GameState.gd#L1-L82) — holds all session-wide progression and outfit state (`equipped_outfit`, `unlocked_outfits`, `intro_played`, `current_room_id`) and emits `outfit_changed` on validated swaps.
- [World.gd](../../../scripts/world/World.gd#L1-L91) — loads one `RoomBase` scene at a time, places `Player` at the named spawn marker, wires room exits and mirrors, and freezes/defers player input around UI overlays.
- [Room1.tscn](../../../scenes/world/Room1.tscn#L1-L224) — composes Room 1's parallax Enchanted Lake & distant Castle vista, tile layers, `DressUpMirror`, and `Spawns/start`.

---

## Block 3 — Forgiving platformer movement & animated sockets *(done)*

Lily is a `CharacterBody2D` tuned for kids: horizontal acceleration/friction, coyote time (`0.12 s`), jump buffering (`0.15 s`), and variable-height short hops (`jump_cut_multiplier = 0.5`), while ignoring reserved Story 2–3 actions (`dash`, `reset_chime`, `locket_map`). Animation frames step through `Ye_Oldy_Girl_02_0.png` and move `HeadSocket` by pixel-measured per-frame `head_offsets` while syncing `flip_h` to head and back accessories.

- [Player.gd](../../../scripts/player/Player.gd#L27-L60) — animation frame regions, per-frame `head_offsets`, and movement/jump exports.
- [Player.gd](../../../scripts/player/Player.gd#L100-L169) — physics loop (coyote timer, jump buffer, short-hop cut) and animation/socket bob update.
- [Player.tscn](../../../scenes/player/Player.tscn#L18-L55) — `z_index = 5`, collision layer `2` / mask `101`, `HeadSocket`, `BackSocket`, `SparkleTrail`, and smoothed `Camera2D`.

---

## Block 4 — Live 3-layer Dress-Up Mirror & palette swap *(done)*

Interacting with the mirror opens a right-aligned RTL panel listing only slots with more than one unlocked option (`palette_id`, `head_id`, `trail_id`; `back_id` stays hidden until later stories unlock an item). Picking an option updates `GameState.set_equipped()`, which emits `outfit_changed` to `DressUpController`, updating Lily's shader palette uniforms, socket sprite textures, and `GPUParticles2D` star trail live.

- [palette_swap.gdshader](../../../shaders/palette_swap.gdshader#L1-L44) — keys out `#F551FF` and swaps source hair/tunic color ramps in raw sRGB space.
- [DressUpController.gd](../../../scripts/player/DressUpController.gd#L1-L129) — subscribes to `GameState.outfit_changed` and applies Layer 1 palette uniforms, Layer 2 socket textures, and Layer 3 `SparkleTrail` star particles.
- [DressUpMirror.gd](../../../scripts/objects/DressUpMirror.gd#L1-L42) & [DressUpMirror.tscn](../../../scenes/objects/DressUpMirror.tscn#L33-L85) — layer-4 `Area2D` showing the localized RTL prompt (`z_index = 10`) and emitting `mirror_interacted` on `interact`.
- [DressUpPanel.gd](../../../scripts/ui/DressUpPanel.gd#L1-L127) & [DressUpPanel.tscn](../../../scenes/ui/DressUpPanel.tscn#L53-L114) — scrollable RTL `CanvasLayer` panel rebuilding option buttons cleanly (`remove_child` before `queue_free`) and syncing toggle state with `GameState`.

---

## Block 5 — Vocalized Hebrew RTL localization & DialogueBox *(done)*

Every player-facing string is a key in `localization/strings.csv` with vocalized Hebrew (`he`) and an empty `en` column, fetched via `Loc.tr_safe()` so missing keys render their raw key text without crashing or blanking. `DialogueBox` and `DressUpPanel` set `LAYOUT_DIRECTION_LOCALE`, and `World` defers re-enabling player input by one frame when an overlay closes so pressing `Space` (`ui_accept`) cannot trigger an unintended jump.

- [strings.csv](../../../localization/strings.csv#L1-L24) — Room 1 intro lines (`INTRO_1`–`INTRO_6`), mirror prompt, and Dress-Up slot/option labels in vocalized Hebrew.
- [Loc.gd](../../../scripts/ui/Loc.gd#L1-L13) — `tr_safe(key)` returning `TranslationServer.translate(key)` or the raw key if empty/untranslated.
- [DialogueBox.gd](../../../scripts/ui/DialogueBox.gd#L1-L73) & [DialogueBox.tscn](../../../scenes/ui/DialogueBox.tscn#L47-L71) — `CanvasLayer` box rendering Rubik 16 px Hebrew RTL and advancing/closing on `interact` or `ui_accept`.
- [World.gd](../../../scripts/world/World.gd#L75-L91) — freezes player input while an overlay is open and unlocks via `call_deferred("_unlock_player_input")`.

---

## Block 6 — Room 1 vista, tile layers & room-switching seam *(done)*

`RoomBase` and `RoomExit` establish the seam contract Story 2 will reuse for Rooms 2–4: named `Spawns/` markers, `last_safe_position`, and `transition_requested` signals. `Room1` builds its solid grass floor (layer 1) and one-way jump ledges (layer 7) at runtime from `glade_tiles.png`, plays the intro dialogue once via `GameState.intro_played`, and renders the Sky/Castle/Lake parallax using `Polygon2D` (avoiding Hebrew RTL `ColorRect` mirroring) on negative `z_index` layers behind Lily.

- [RoomBase.gd](../../../scripts/world/RoomBase.gd#L1-L44) & [RoomExit.gd](../../../scripts/world/RoomExit.gd#L1-L22) — room spawn lookup, `last_safe_position`, and layer-4 doorway trigger (`RoomExit.tscn`).
- [Room1.gd](../../../scripts/world/Room1.gd#L1-L116) — one-time intro trigger via `GameState.intro_played` and programmatic `TileMapLayer` setup for solid floor and one-way ledges.
- [Room1.tscn](../../../scenes/world/Room1.tscn#L33-L224) — `SkyParallax` (`z = -30`), `CastleParallax` (`z = -20`), `LakeBody` (`z = -16`, opaque `Polygon2D`), `LakeParallax` wave glints (`z = -15`), and `GladeProps` trees (`z = -5`).

---

## Block 7 — Periphery *(done)*

- [CREDITS.md](../../../CREDITS.md#L1-L29) — logs every sprite sheet, derivative asset, and Rubik SIL OFL font with source URL, author, and license (`INV-5`).
- [smoke_test.gd](../../../tests/smoke_test.gd#L1-L246) — headless Godot `SceneTree` verification script covering all 6 Story 1 I/O & Edge-Case Matrix rows (`SMOKE OK`).
- [story-godot-foundation-hebrew-nikud-ui-and-room-1-dress-up-mirror-plan.md](../tickets/story-godot-foundation-hebrew-nikud-ui-and-room-1-dress-up-mirror-plan.md#L1-L108) — built Story 1 plan with completed task checklist and review triage log.