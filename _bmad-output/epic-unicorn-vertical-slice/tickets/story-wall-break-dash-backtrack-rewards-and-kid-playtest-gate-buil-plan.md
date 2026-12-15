---
title: 'Wall-Break Dash backtrack, rewards, and kid-playtest gate build'
type: feature
ticket: '3'
created: '2026-12-11'
status: done
baseline_revision: 'NO_VCS'
route: full
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - _bmad-output/project-roadmap.md
  - _bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-09, REQ-09-F1, REQ-10, REQ-12, OKR-1, INV-1, INV-2, INV-3, INV-5

**Problem:** After rescuing the Unicorn in Room 4, Lily has no immediate safe place to practice Unicorn Dash, Parent Clue #1 (Mom's Sunflower Necklace) is not yet granted in the Unicorn's rescue sequence, Room 2's glowing alcove behind `CrackedWall` is empty with no visible Outfit Piece #1 chest, free CC0 Phase 1 SFX are missing, and no kid-playtest scorecard exists.

**Approach:** Scale parent memory clues to **3 mandatory creature-granted clues** (1 per rescued creature). In Room 4, keep the Unicorn Dash grant first in `RESCUE_DIALOGUE_KEYS`, append golden `UNICORN_CLUE_1` (Mom's Sunflower Necklace), record `clue_sunflower_necklace` (`1/3`) in `GameState.collected_clues`, and show a one-shot illustrated Hebrew Nikud `CluePopup` after dialogue closes (deferring the Memory Locket + World Map viewer to Phase 2's Pause Menu). Right after `CluePopup` closes, reveal a floating `Z`/`K` tutorial prompt next to a `CrackedWall` behind the Unicorn (extending Room 4's right edge without altering existing puzzle coordinates). Smashing it enters **Room 5 (Dash Practice & Crystal Caverns Entry)** — wide air-dash gaps with a local puff-cloud `dizzy_poof` catch (`INV-1`), practice `CrackedWall`s, a vocalized Hebrew *"Crystal Caverns aren't ready yet"* sign, and a one-way **Fairy Arch** looping back to a matching dormant Fairy Arch in **Room 1**. Place the **Outfit Piece #1 (`outfit_sunflower`, Sunflower Wreath)** `TreasureChest` visibly inside **Room 2's** glowing cave alcove behind `CrackedWall` so Lily remembers it and smashes through to equip it live at Room 1's Mirror. Wire `SfxPlayer` with real free CC0 audio assets logged in `CREDITS.md`, add headless Story 3 tests, and create the 5-item kid-playtest scorecard.

## Boundaries & Constraints

**Always:** `INV-1` zero combat, enemy HP, player health bars, or Game Over screens (Room 5's wide-gap safety uses a gentle puff-cloud catch calling `Player.trigger_dizzy_poof`). `INV-2` leave `project.godot`'s existing 9 `InputMap` actions untouched so Story 1 tests stay green, and do NOT wire a mid-game `M`/`Tab` Locket overlay in Story 3. `INV-3` every player-facing string in `localization/strings.csv` with vocalized Hebrew (`he`), empty `en`, RTL layout (`LAYOUT_DIRECTION_LOCALE`). `INV-5` consistent `16x16` pixel-art style and real free CC0 SFX assets, with every new file under `assets/` logged in `CREDITS.md`. Follow `AD-1`, `AD-3`, `AD-4`, and `AD-5`. Keep all Story 1 (`smoke_test.gd`) and Story 2 (`story2_test.gd`) tests passing.

**Never:** Skippable clue pickups in chests; mid-game `M`/`Tab` Locket toggle or Pause Menu in Story 3; two-way fast travel; procedural sine-beep SFX; save/load disk persistence; Biome 2 playable rooms; English translations; `RigidBody2D` nodes; modifying Rooms 1, 3, or 4's existing Story 2 puzzle coordinates.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| REQ-09-F1 | Pre-unlock wall touch | Lily touches `Room2` `CrackedWall` with `has_unicorn_dash == false` | Wall stays solid, plays shimmer visual + `wall_shimmer` SFX (once per shimmer cycle) + Hebrew hint; Sunflower Wreath chest is visibly tempting inside the alcove behind it; `dash` (`Z`/`K`) ignored | Re-touching while `is_shimmering` does not spam SFX or stack overlays |
| REQ-10 | Room 4 Unicorn rescue (Dash → Clue → Prompt) | All 3 Room 4 `MoonButton`s lock | Rescue dialogue grants Unicorn Dash first, then renders `UNICORN_CLUE_1` in distinct gold + `chime` SFX; closing dialogue records `GameState.collect_clue("clue_sunflower_necklace")` (`1/3`) and opens one-shot illustrated RTL `CluePopup`; closing `CluePopup` reveals floating `Z`/`K` tutorial prompt next to `Room4`'s rear `CrackedWall` | Re-entering Room 4 does not replay dialogue or duplicate clue (`collect_clue` is idempotent); prompt hides once `room_4:rear_crystal_wall` is shattered |
| REQ-09 | Room 4 → Room 5 Dash Practice & Fairy Arch loop | Smash `Room4`'s rear `CrackedWall`, enter `Room5`, air-dash over wide gap & practice wall, read sign, step into Fairy Arch | Wide gap (~88px) clears cleanly with jump + air-dash; falling into the gap hits soft puff-cloud catch (`trigger_dizzy_poof` back to safe ledge); sign displays Hebrew *"Crystal Caverns aren't ready yet"*; Fairy Arch sets `GameState` arch-activated state and returns Lily to `Room1`'s matching Fairy Arch | One-way shortcut only (Room 1's Fairy Arch lights up as a world landmark, no two-way fast travel in Phase 1) |
| REQ-09 & REQ-10 | Room 2 backtrack smash & Mirror equip | From `Room1`, enter `Room2`, Unicorn-Dash (`Z`/`K`) into `CrackedWall`, open visible `room_2:sunflower_chest`, leave & re-enter `Room2`, return to `Room1` Mirror | Wall shatters with rainbow sparkles + free CC0 `wall_shatter` SFX; `GameState.shattered_walls["room_2:crystal_wall"] = true` keeps alcove open on re-entry (`AD-1`); `outfit_sunflower` unlocks with `chest_open` SFX and equips live via `DressUpController` (`AD-4`) | Dashing away from wall does not shatter it; re-entering `Room2` keeps chest opened |
| REQ-12 | Kid-playtest gate (`OKR-1`) | Hand 5-room build to a 6–10-year-old without coaching | Human records pass/fail on all 5 checklist items in `_bmad-output/epic-unicorn-vertical-slice/phase1-playtest-results.md` (Passable: >= 4/5) | Missing HITL run leaves REQ-12 visibly pending until recorded |

</frozen-after-approval>

## Code Map

- `assets/audio/*.wav` (or `.ogg`), `assets/sprites/sunflower_wreath.png`, `assets/sprites/sunflower_necklace.png`, `CREDITS.md` -- source real free CC0 SFX assets (`jump`, `dash`, `wall_shimmer`, `wall_shatter`, `chime`, `chest_open`, `dizzy_poof`, `zap`, `teleport`) and 2 `16x16`-grid sprites, logging every file's source URL, author, and CC0 license in `CREDITS.md`.
- `scripts/autoload/SfxPlayer.gd` & `project.godot` -- register `SfxPlayer` autoload after `GameState` using `ResourceLoader.exists()` + `load()` and a 6-player pool; do NOT alter the 9 `InputMap` actions in `project.godot`.
- `scripts/autoload/GameState.gd` -- add `outfit_sunflower` (`head_id`) to `OUTFIT_SLOTS`; add `TOTAL_CLUES := 3`, idempotent `collect_clue(clue_id)` / `has_clue(clue_id)` emitting `clue_collected`, and `fairy_arch_unlocked: bool = false` (reset in `reset_for_tests()`).
- `scripts/ui/DialogueBox.gd` -- keep `TextLabel` as `Label` (preserving HarfBuzz Nikud & `smoke_test.gd`); highlight memory keys (`key.contains("_CLUE_")` or `key.begins_with("CLUE_")`) in bright gold `Color(1.0, 0.86, 0.30, 1.0)` and play `SfxPlayer.play("chime")` when shown.
- `scripts/ui/CluePopup.gd` & `scenes/ui/CluePopup.tscn` -- one-shot RTL Hebrew Nikud illustrated popup (`LAYOUT_DIRECTION_LOCALE`) using `sunflower_necklace.png`, `1/3` clue counter, and `UI_DONE` close hint; `_unhandled_input` closes on `interact`, `ui_accept`, or `ui_cancel` (`set_input_as_handled()`) and emits `closed`. No `locket_map` toggle or empty-locket state.
- `scripts/world/World.gd` & `scenes/world/World.tscn` -- add `CluePopup`, open it when `GameState.clue_collected` fires (locking player input until `CluePopup.closed`), and keep `_unlock_player_input()` guarded against open overlays. No `M`/`Tab` Locket handling.
- `scripts/player/DressUpController.gd` -- add `"outfit_sunflower"` to `HEAD_TEXTURES` using `assets/sprites/sunflower_wreath.png`.
- `scenes/world/Room1.tscn` & `scripts/world/Room1.gd` -- add a visual dormant **Fairy Arch** landmark + `Spawns/from_fairy_arch` near the Dress-Up Mirror; when `GameState.fairy_arch_unlocked` is true, illuminate the arch with sparkles.
- `scenes/world/Room2.tscn` & `scripts/world/Room2.gd` -- place `TreasureChest` (`room_2:sunflower_chest`, `outfit_sunflower`, `reward_texture = sunflower_wreath.png`) visibly inside the glowing cave alcove behind `CrackedWall` (around `x = 568, y = 224`); no `ExitToRoom5` needed in Room 2.
- `scenes/world/Room4.tscn` & `scripts/world/Room4.gd` -- extend `camera_bounds` rightward (keeping all existing Story 2 puzzle coordinates `x = 144..572` untouched), open `col 39` rows `11..13` behind `UnicornCage` and place `CrackedWall` (`room_4:rear_crystal_wall`), a floating Hebrew `Z`/`K` tutorial prompt (`DashPromptRoot`, visible only after `CluePopup` closes and while `room_4:rear_crystal_wall` is intact), `ExitToRoom5`, and `Spawns/from_room_5`. Append `"UNICORN_CLUE_1"` after Dash grant lines in `RESCUE_DIALOGUE_KEYS`, then trigger `GameState.collect_clue("clue_sunflower_necklace")` when rescue dialogue closes.
- `scenes/world/Room5.tscn` & `scripts/world/Room5.gd` -- **Dash Practice & Crystal Caverns Entry** (`RoomBase`, `camera_bounds = Rect2i(0, 0, 800, 270)`): entry from Room 4 on the left, a ~88px wide air-dash gap over a local soft puff-cloud catch `Area2D` (calling `player.trigger_dizzy_poof(safe_ledge)`), 1–2 practice `CrackedWall`s (`room_5:practice_wall_1`), an interactable Hebrew *"Crystal Caverns aren't ready yet"* sign (`Area2D` + `DialogueBox`), and a sparkling one-way **Fairy Arch** (`RoomExit` → `Room1.tscn`, spawn `from_fairy_arch`, setting `GameState.fairy_arch_unlocked = true` + `teleport` SFX).
- `scripts/player/Player.gd`, `scripts/objects/CrackedWall.gd`, `scripts/objects/MoonButton.gd`, `scripts/world/RoomBase.gd`, `scripts/objects/TreasureChest.gd`, `scripts/boss/WizardHat.gd`, `scripts/ui/DressUpPanel.gd` -- wire exact free CC0 SFX keys: `jump`, `dash`, `dizzy_poof`, `wall_shimmer` (guarded by `not is_shimmering`), `wall_shatter`, `chime` (MoonButton lock, `RoomBase.reset_unpinned_blocks()` when `count > 0`, DressUpPanel equip), `chest_open`, `zap`, `teleport`.
- `localization/strings.csv` -- add vocalized Hebrew (`he`) keys (`OUTFIT_OUTFIT_SUNFLOWER`, `CHEST_SUNFLOWER_FOUND`, `UNICORN_CLUE_1`, `CLUE_SUNFLOWER_TITLE`, `CLUE_SUNFLOWER_DESC`, `CLUE_PROGRESS`, `DASH_PROMPT_WALL`, `ROOM5_BANNER`, `CRYSTAL_CAVERNS_SIGN_PROMPT`, `CRYSTAL_CAVERNS_COMING_SOON`, `FAIRY_ARCH_PROMPT`) with empty `en`.
- `tests/story2_test.gd` & `tests/story3_test.gd` -- update `story2_test.gd` rescue dialogue loop to advance all `Room4.RESCUE_DIALOGUE_KEYS` + close `CluePopup`; add `tests/story3_test.gd` covering all Story 3 matrix rows (Room 4 Dash→Clue→Prompt flow, Room 5 air-dash gap + puff-cloud catch + sign + Fairy Arch loop-back to Room 1, Room 2 visible alcove chest & `CrackedWall` persistence, Mirror live equip, `SfxPlayer`, and `CREDITS.md` scan excluding `.import`/`.uid`).

## Tasks & Acceptance

**Execution:**
- [x] `assets/audio/*`, `assets/sprites/sunflower_wreath.png`, `assets/sprites/sunflower_necklace.png`, `CREDITS.md` -- pull real free CC0 SFX assets (`jump`, `dash`, `wall_shimmer`, `wall_shatter`, `chime`, `chest_open`, `dizzy_poof`, `zap`, `teleport`) and add 2 `16x16`-grid sprites, logging all sources/licenses in `CREDITS.md` -- `INV-5`
- [x] `scripts/autoload/SfxPlayer.gd`, `project.godot` -- implement pooled `SfxPlayer` autoload using `ResourceLoader.exists()` + `load()` and register after `GameState` without altering `InputMap` -- light Phase 1 SFX (`INV-2`)
- [x] `scripts/autoload/GameState.gd`, `scripts/player/DressUpController.gd` -- add `outfit_sunflower` (`head_id`), `TOTAL_CLUES := 3`, idempotent `collect_clue(clue_id)` / `has_clue(clue_id)` emitting `clue_collected`, and `fairy_arch_unlocked` -- `REQ-10`, `AD-1`, `AD-4`
- [x] `scripts/ui/DialogueBox.gd`, `scripts/ui/CluePopup.gd`, `scenes/ui/CluePopup.tscn`, `scripts/world/World.gd`, `scenes/world/World.tscn` -- highlight `*_CLUE_*` lines in gold with `chime` SFX in `DialogueBox`; build one-shot RTL Hebrew Nikud `CluePopup` (`1/3`, Sunflower Necklace) wired to `GameState.clue_collected` (no `M`/`Tab` toggle) -- `REQ-10`, `INV-3`
- [x] `scenes/world/Room4.tscn`, `scripts/world/Room4.gd` -- keep Dash grant lines first in `RESCUE_DIALOGUE_KEYS`, append `UNICORN_CLUE_1`, collect `"clue_sunflower_necklace"` when dialogue closes, extend right edge without moving Story 2 puzzle geometry, and add rear `CrackedWall` + floating `Z`/`K` prompt revealed after `CluePopup` closes + `ExitToRoom5` -- `REQ-09`, `REQ-10`
- [x] `scenes/world/Room5.tscn`, `scripts/world/Room5.gd`, `scenes/world/Room1.tscn`, `scripts/world/Room1.gd` -- build Room 5 (Dash Practice & Crystal Caverns Entry: wide air-dash gap + local puff-cloud `dizzy_poof` catch, practice `CrackedWall`, Hebrew coming-soon sign, one-way Fairy Arch → Room 1) and add matching dormant/lit Fairy Arch landmark + spawn in Room 1 -- `REQ-09`, `INV-1`, `INV-3`
- [x] `scenes/world/Room2.tscn`, `scripts/world/Room2.gd` -- place visible `TreasureChest` (`room_2:sunflower_chest`, `outfit_sunflower`, `sunflower_wreath.png`) inside the glowing cave alcove behind `CrackedWall` -- `REQ-09-F1`, `REQ-10`
- [x] `scripts/player/Player.gd`, `scripts/objects/CrackedWall.gd`, `scripts/objects/MoonButton.gd`, `scripts/world/RoomBase.gd`, `scripts/objects/TreasureChest.gd`, `scripts/boss/WizardHat.gd`, `scripts/ui/DressUpPanel.gd` -- wire exact free CC0 SFX keys (guarding `CrackedWall` shimmer against spam and `RoomBase.reset_unpinned_blocks()` with `count > 0`) -- light Phase 1 SFX
- [x] `localization/strings.csv` -- add vocalized Hebrew (`he`) keys with empty `en` for Sunflower Wreath, Unicorn Clue #1, CluePopup, Room 4 floating Dash prompt, Room 5 Crystal Caverns sign, and Fairy Arch -- `INV-3`
- [x] `tests/story2_test.gd`, `tests/story3_test.gd` -- update `story2_test.gd` rescue loop for the 4th clue line + `CluePopup`; add `tests/story3_test.gd` covering all Story 3 matrix rows and `CREDITS.md` scan -- I/O matrix coverage
- [x] `_bmad-output/epic-unicorn-vertical-slice/phase1-playtest-results.md` -- create the 5-item kid-playtest observation scorecard from roadmap section 4 ready for HITL playtest recording -- `REQ-12`, `OKR-1`

**Acceptance Criteria:**
- REQ-10 (Clue #1): WHEN Lily completes Room 4's Unicorn rescue dialogue, Dash power is granted first, `UNICORN_CLUE_1` displays in gold, `GameState.collected_clues` contains `"clue_sunflower_necklace"` (`1/3`), one-shot `CluePopup` opens and closes cleanly, and the floating `Z`/`K` tutorial prompt appears next to Room 4's rear `CrackedWall`.
- REQ-09 (Practice Loop): WHEN Lily smashes Room 4's rear `CrackedWall` into Room 5, she can air-dash across the wide gap (with gentle puff-cloud `dizzy_poof` recovery on fall), smash the practice wall, read the vocalized Hebrew Crystal Caverns coming-soon sign, and take the one-way Fairy Arch back to Room 1's matching Fairy Arch.
- REQ-09 & REQ-10 (Backtrack): WHEN Lily re-enters Room 2 after smashing `room_2:crystal_wall` and claiming the visible `outfit_sunflower` chest in the cave alcove, the wall remains absent, the chest stays opened, and `outfit_sunflower` equips live on `Player`'s `HeadSocket` at Room 1's Mirror.
- INV-2: `InputMap` retains strictly the existing 5 core action buttons plus directional `move_*`, with no mid-game `M`/`Tab` Locket overlay wired in Story 3.
- INV-5: Every non-sidecar asset file under `assets/sprites/` and `assets/audio/` is a free CC0/CC-BY asset listed in `CREDITS.md` with source, author, and license.
- REQ-12 (OKR-1): WHEN the playable 5-room build is handed to a 6–10-year-old without coaching, at least 4 of 5 checklist items in `phase1-playtest-results.md` are recorded as passed.

## Implementation Notes

## Plan Change Log

- **2026-12-11 (Story 3 Party Mode Revision):**
  - Locked **3 mandatory creature-granted parent clues** (Unicorn grants Clue #1 in Room 4).
  - Deferred **Memory Locket + World Map** to Phase 2's **Pause Menu** — cut the mid-game `M`/`Tab` Locket toggle, empty-locket state, and three-way World overlay guards from Story 3 (leaving `InputMap` untouched).
  - Separated Unicorn Dash power and Clue #1 cleanly: keep Dash power first, then golden Clue #1 + one-shot `CluePopup`, then reveal a **floating `Z`/`K` tutorial prompt** next to a `CrackedWall` behind the Unicorn.
  - Placed **Outfit Piece #1 (`outfit_sunflower`)** visibly inside **Room 2's** glowing cave alcove behind `CrackedWall` (stronger visual backtrack cue, no separate reward room).
  - Repurposed **Room 5** as the **Dash Practice & Crystal Caverns Entry** behind Room 4 (wide air-dash gaps with soft puff-cloud catch, practice walls, vocalized Hebrew *"Crystal Caverns aren't ready yet"* sign, and a one-way **Fairy Arch** shortcut looping back to a matching dormant Fairy Arch in Room 1).
  - Switched from procedural Python WAVs to **real free CC0 SFX assets** logged in `CREDITS.md`.

## Review Triage Log

- `scenes/world/Room5.tscn` & `scripts/world/RoomExit.gd` (`REQ-09`) — **high** → **patch**: Verified in `Room5.tscn` that `FairyArchExit` (`x=636`) sits between `PracticeWall2` (`x=504`) and `CrystalCavernsSign` (`x=724`), causing auto-warp to Room 1 before Lily can walk to the sign. Fix by placing `CrystalCavernsSign` before `FairyArchVisual`/`FairyArchExit` (`x=612` vs `x=724`) and asserting that order in `tests/story3_test.gd`.
- `scenes/world/Room4.tscn` & `scripts/objects/CrackedWall.gd` (`REQ-10`) — **medium** → **patch**: Verified that `Room4`'s `DashPromptRoot` (`y=128..160`, `z_index=8`) overlaps `RearCrackedWall`'s `PromptRoot` (`y=148..172`, `z_index=10`) when Lily walks up to the wall. Fix by suppressing `CrackedWall`'s `prompt_root` when `hint_key.is_empty()` and setting `hint_key = ""` on `RearCrackedWall` in `Room4.tscn`.
- `_bmad-output/epic-unicorn-vertical-slice/phase1-playtest-results.md` (`REQ-12`, `OKR-1`) — **false** (rejected): The story is `hitl: true` and the frozen I/O matrix explicitly states *"Missing HITL run leaves REQ-12 visibly pending until recorded"*; leaving the 5-item scorecard `PENDING HITL` for the human-supervised kid playtest is the required behavior, not a defect.

## Design Notes

- **3 Mandatory Creature-Granted Clues:** Moving clues out of skippable chests into each rescued creature's mandatory dialogue guarantees Lily arrives at the Castle with all 3 clues while keeping hidden crystal alcoves focused on joyful dress-up rewards.
- **Dash-First → Clue Card → Immediate Practice Wall:** Keeping the Unicorn Dash grant first lets the Sunflower Necklace card land with emotional weight, while the floating `Z`/`K` prompt right next to Room 4's rear `CrackedWall` immediately reinforces Dash muscle memory and flows naturally into Room 5's Dash Practice & Crystal Caverns Entry.
- **Visible Chest Alcove + Fairy Arch Loop:** Placing the Sunflower Wreath chest right behind Room 2's `CrackedWall` gives a clear Metroidvania "glass case" teaser on the first visit; looping from Room 5 back to Room 1 via the Fairy Arch eliminates dead backtracking through Room 3 and sets up the world-hub shortcut architecture for Biomes 2–4.

## Verification

**Commands:**
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import` -- expected: exit 0, zero script/CSV errors
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd` -- expected: prints `SMOKE OK`, exit 0
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story2_test.gd` -- expected: prints `STORY2 OK`, exit 0
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story3_test.gd` -- expected: prints `STORY3 OK`, exit 0

**Manual checks (if no CLI):**
- Godot 4.7.2 run of `World.tscn`: observe the visible Sunflower Wreath chest behind Room 2's `CrackedWall`; rescue the Unicorn in Room 4, verify Dash power first → golden Hebrew `UNICORN_CLUE_1` → one-shot illustrated `CluePopup` (`1/3`) → floating `Z`/`K` prompt on Room 4's rear `CrackedWall`; smash into Room 5, practice air-dashing across the wide gap (verify puff-cloud catch on fall), read the Hebrew Crystal Caverns coming-soon sign, take the Fairy Arch back to Room 1's lit Fairy Arch; enter Room 2, smash `CrackedWall` with free CC0 SFX, open `outfit_sunflower` chest, equip it live at Room 1's Dress-Up Mirror, then run the 5-minute supervised kid playtest and record results in `_bmad-output/epic-unicorn-vertical-slice/phase1-playtest-results.md`.
