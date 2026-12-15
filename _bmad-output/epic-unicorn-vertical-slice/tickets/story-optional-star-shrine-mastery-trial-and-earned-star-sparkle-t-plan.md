---
title: 'Optional Star Shrine mastery trial and earned Star Sparkle Trail'
type: feature
ticket: '4'
created: '2026-12-13'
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

**Traces:** REQ-13, REQ-13-F1, REQ-13-F2, REQ-14, REQ-14-F1, REQ-14-F2, REQ-15, REQ-15-F1, INV-1, INV-2, INV-3, INV-4, INV-5

**Problem:** Older players (9–10) currently have no optional pure-Star-Block mastery challenge in the vertical slice, and the Star Sparkle Trail (`trail_stars`) is handed out free at startup instead of being earned through gameplay.

**Approach:** Add an interactable Star Shrine archway (`הֵיכַל הַכּוֹכָבִים (ק)`) past Room 3's `MoonWall` (blocked and ignoring interact until Room 3's `WizardHat` is banished) leading to **Room 6: Shrine of Stars** — a soft-lock-proof, Unicorn-Dash-free two-block drop-and-chime-recall puzzle with a top UI bar `(ר מַחֲזִיר קֻבִּיּוֹת)` reminder, spoiler-free vocalized Hebrew entrance signage, an anytime return arch, and a reward chest that unlocks `trail_stars` (removed from starter `GameState.unlocked_outfits`).

## Boundaries & Constraints

**Always:** `INV-1` combat-free safety (no enemy HP, player health bars, or Game Over screens; Room 6 `WizardHat` zaps use non-punishing `dizzy_poof` recovery). `INV-2` keep `project.godot`'s existing 9 `InputMap` actions untouched (<= 5 core action buttons). `INV-3` every player-facing string in `localization/strings.csv` with vocalized Hebrew (`he`), empty `en`, RTL layout (`LAYOUT_DIRECTION_LOCALE`). `INV-4` all `StarBlock` instances use `CharacterBody2D` physics (never `RigidBody2D`) and never soft-lock. `INV-5` reuse existing `16x16` pixel-art sprites and free CC0 SFX (any new file under `assets/` logged in `CREDITS.md`). Follow `AD-1`, `AD-2`, `AD-4`, and `AD-6`. Keep `smoke_test.gd`, `story2_test.gd`, and `story3_test.gd` passing.

**Never:** Any Unicorn mention in Room 3 or Room 6 text; walk-over auto-teleport triggers on the Star Shrine entrance in Room 3 or return arch in Room 6; any Unicorn Dash dependency inside Room 6; a 6th core input action; modifications to Rooms 1, 2, 4, or 5 puzzle geometry or Room 3's existing Story 2 puzzle coordinates (`StarBlock1`, `MoonButton1`, `WizardHat`, `MoonWall`, `WingsChest`).

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| REQ-13-F1 & REQ-13-F2 | Unbanished Room 3 Shrine guard | Room 3 entered with `room_3:moon_1` unlocked (`WizardHat` active) | Sealed `MoonWall` (`x=568`) + col 35 stone lintel physically block Lily from the Shrine arch (`x=596`); interact input against `StarShrineArch` is ignored with no prompt and no room transition | Even if interact is triggered directly while `room_3:moon_1` is unlocked, transition is rejected |
| REQ-13 & REQ-14-F1 | Post-banishment Shrine entry & anytime return | Lock `room_3:moon_1`, walk past `StarShrineArch`, then press `interact` (`ק`), then press `interact` at Room 6's `ReturnArch` | Walking past does not auto-teleport; prompt shows `"הֵיכַל הַכּוֹכָבִים (ק)"`; pressing `ק` loads `Room6.tscn` at `from_room_3`; pressing `ק` at `"חֲזָרָה לַשְּׁבִיל (ק)"` returns Lily to `Room3.tscn` at `from_room_6` | Transition respects `World` cooldown/lock; no prompt overlap with `ExitToRoom4` |
| REQ-14-F2 | Spoiler-free Hebrew signage & banner | Enter Room 6 and press `ק` at interior `ShrineSign` | Top bar shows `"הֵיכַל הַכּוֹכָבִים — אֶתְגַּר רְשׁוּת (ר מַחֲזִיר קֻבִּיּוֹת)"`; `ShrineSign` opens RTL vocalized dialogue `"זֶהוּ מִבְחַן רְשׁוּת לְאַלוּפוֹת קֻבִּיּוֹת הַכּוֹכָב! תָּמִיד אֶפְשָׁר לַחְזֹר לַשְּׁבִיל וּלְנַסּוֹת שׁוּב אַחַר כָּךְ."` | Zero Unicorn mention in Room 3 or Room 6 strings; `ShrineSign` spaced clear of `ReturnArch` so `ק` prompts never overlap |
| REQ-14 | Two-block drop-and-chime-recall puzzle | `has_unicorn_dash == false`; drop Block B off Upper Bridge to climb onto Mid Ledge, slide Block A onto `room_6:moon_1`, climb back, press `reset_chime` (`ר`), shield-push recalled Block B under low ceiling past `WizardHat` onto `room_6:moon_2` | `room_6:moon_1` locks permanently and opens `MoonWall1`; `ר` recalls unpinned Block B to Upper Bridge while Block A stays pinned; low ceiling blocks jumping over zaps without Block B; `room_6:moon_2` banishes `WizardHat`, opens `MoonWall2`, and exposes `StarTrailChest` | Early or repeated `ר` presses never soft-lock or unlock pinned buttons; zap hit triggers `dizzy_poof` back to safe spawn without clearing locked buttons |
| REQ-15-F1 & REQ-15 | Locked startup trail & earned Mirror equip | Fresh session Mirror check, then open `room_6:star_trail_chest`, reload Room 6, and re-open Room 1 Mirror | Fresh `GameState.unlocked_outfits` excludes `trail_stars` and `DressUpPanel` hides single-option `trail_id` row; opening `StarTrailChest` unlocks `trail_stars`, shows `"פָּתַרְתְּ אֶת מִבְחַן הַכּוֹכָבִים! קִבַּלְתְּ שֹׁבֶל כּוֹכָבִים מְנַצְנֵץ לְמַרְאַת הַקְּסָמִים!"`, persists across room reloads, and equips `SparkleTrail` live at Room 1's Mirror | Calling `set_equipped("trail_id", "trail_stars")` before chest unlock returns `false` |

</frozen-after-approval>

## Code Map

- `scripts/autoload/GameState.gd` -- remove `"trail_stars"` from starter `unlocked_outfits` (L49) and `reset_for_tests()` (L170); reuse `OUTFIT_SLOTS["trail_stars"]`, `unlock_outfit()`, `opened_chests`, and `locked_moon_buttons` untouched.
- `scripts/ui/DressUpPanel.gd` & `scripts/player/DressUpController.gd` -- reuse as-is (`DressUpPanel._rebuild_options()` L64-65 already hides slots with `unlocked.size() <= 1`; `DressUpController.TRAILS["trail_stars"]` already wires `SparkleTrail`).
- `scripts/world/RoomExit.gd` -- keep walk-over default (`require_interact: bool = false`) untouched; optionally add `@export var require_interact: bool = false` (or handle interact transition directly via `_world.load_room` / `RoomExit` signal) so existing exits never change behavior.
- `scenes/world/Room3.tscn` & `scripts/world/Room3.gd` -- keep existing puzzle (`StarBlock1` 136, `MoonButton1` 408, `WizardHat` 512, `MoonWall` 568, `WingsChest` 304,128, col 35 lintel) untouched; add `StarShrineArch` (`Area2D` + RTL prompt `"SHRINE_ENTER_PROMPT"`, visual arch) at `(596, 224)` and `Spawns/from_room_6` at `(596, 224)`; guard visibility and `interact` input behind `GameState.is_moon_button_locked("room_3:moon_1")`; call `super._unhandled_input(event)` so `reset_chime` keeps working.
- `scenes/world/Room6.tscn` & `scripts/world/Room6.gd` -- new `RoomBase` scene (`room_id = "room_6"`, `camera_bounds = Rect2i(0, 0, 640, 270)`): `BannerRoot` (`ROOM6_BANNER`), `ReturnArch` (`x=36, y=224`, `SHRINE_RETURN_PROMPT` → `Room3.tscn` `from_room_6`), `Spawns/from_room_3` (`x=64, y=224`), `ShrineSign` (`x=108, y=224`, `SHRINE_SIGN_PROMPT` / `SHRINE_SIGN_TEXT`), one-way steps up to Upper Bridge (`y=112`, `x=176..624`), `ResetPedestalB`/`StarBlockB` (`224, 112`), `MoonWall1` (`320, 112`, `room_6:moon_1`), low ceiling (`24px` headroom over `x=328..544`), `MoonButton2` (`464, 112`, `room_6:moon_2`), `WizardHat` (`528, 112`), `MoonWall2` (`552, 112`, `room_6:moon_2`), `StarTrailChest` (`584, 112`, `room_6:star_trail_chest`, `reward_outfit_id="trail_stars"`, `CHEST_TRAIL_STARS_FOUND`), and enclosed Mid Ledge (`y=160`, `x=304..512`, `64px` above floor) holding `ResetPedestalA`/`StarBlockA` (`352, 160`) and `MoonButton1` (`464, 160`, `room_6:moon_1`).
- `localization/strings.csv` -- append vocalized Hebrew (`he`, empty `en`) keys: `SHRINE_ENTER_PROMPT`, `SHRINE_RETURN_PROMPT`, `ROOM6_BANNER`, `SHRINE_SIGN_PROMPT`, `SHRINE_SIGN_TEXT`, `CHEST_TRAIL_STARS_FOUND`.
- `tests/smoke_test.gd` -- update L92-104 (test `palette_lavender` for valid starter equip and assert `trail_stars` starts locked) and L236-271 (assert 2 visible Mirror slots before unlocking `trail_stars`, then unlock `trail_stars` to keep live `SparkleTrail` smoke coverage).
- `tests/story4_test.gd` -- new headless test verifying every I/O matrix row (`REQ-13`, `REQ-13-F1`, `REQ-13-F2`, `REQ-14`, `REQ-14-F1`, `REQ-14-F2`, `REQ-15`, `REQ-15-F1`, zero `RigidBody2D`, zero Unicorn substring in Room 3/6 strings, and Mirror live equip).

## Tasks & Acceptance

**Execution:**
- [x] `scripts/autoload/GameState.gd` -- remove `"trail_stars"` from starter `unlocked_outfits` and `reset_for_tests()` -- `REQ-15-F1`
- [x] `localization/strings.csv` -- add vocalized Hebrew (`he`, empty `en`) keys for Room 3 Shrine arch, Room 6 banner, return arch, entrance sign, and Star Sparkle Trail chest -- `REQ-14-F2`, `REQ-15`, `INV-3`
- [x] `scenes/world/Room3.tscn`, `scripts/world/Room3.gd` -- add interact-only `StarShrineArch` and `Spawns/from_room_6` past `MoonWall`, guarded by `room_3:moon_1` banishment and preserving all Story 2 geometry -- `REQ-13`, `REQ-13-F1`, `REQ-13-F2`
- [x] `scenes/world/Room6.tscn`, `scripts/world/Room6.gd` -- build Room 6 (Shrine of Stars) with top UI bar, anytime `ReturnArch`, spoiler-free `ShrineSign`, two-block drop-and-chime-recall puzzle (`Block A`/`Block B`, `MoonButton1`/`MoonButton2`, `MoonWall1`/`MoonWall2`, low-ceiling `WizardHat` corridor), and `StarTrailChest` unlocking `trail_stars` -- `REQ-14`, `REQ-14-F1`, `REQ-14-F2`, `REQ-15`, `INV-1`, `INV-4`
- [x] `tests/smoke_test.gd`, `tests/story4_test.gd` -- update `smoke_test.gd` for locked startup `trail_stars` and add `story4_test.gd` covering all Story 4 matrix rows and invariants -- I/O matrix coverage & regression safety

**Acceptance Criteria:**
- REQ-13: WHEN Room 3's `room_3:moon_1` locks and `WizardHat` is banished, Lily can walk past `StarShrineArch` without auto-teleporting and press `interact` (`ק`) at `"הֵיכַל הַכּוֹכָבִים (ק)"` to enter `Room6`.
- REQ-14: WHEN Lily solves Room 6's two-block drop-and-chime-recall puzzle with `has_unicorn_dash == false`, `room_6:moon_2` banishes Room 6's `WizardHat` and opens access to `StarTrailChest` without any soft-lock on early or repeated `reset_chime` (`ר`) presses.
- REQ-15: WHEN Lily opens `StarTrailChest` in Room 6, `trail_stars` unlocks permanently for the session, appears in Room 1's Dress-Up Mirror (`trail_id` row previously hidden at startup), and activates `SparkleTrail` live on `Player`.
- INV-2 & INV-5: `project.godot` keeps strictly the 9 contracted `InputMap` actions, and all existing tests (`smoke_test.gd`, `story2_test.gd`, `story3_test.gd`) plus `story4_test.gd` pass cleanly.

## Implementation Notes

## Plan Change Log

## Review Triage Log

- Pass 1 verdicts: 1 high, 1 medium, 1 low, 0 false, 0 maybe-false.
- `scenes/world/Room6.tscn` & `tests/story4_test.gd` (`REQ-14`, `REQ-15`, `INV-4`) — **high** → **patch**: Verified that `LowCeiling` (`x=328..544`, bottom `y=88`) sits directly above `MoonButton2` (`464, 112`), leaving only an `8px` gap above locked `StarBlockB` (`y=96..112`) that permanently blocks `16px`-tall Lily from reaching `StarTrailChest` (`584, 112`). Fix by ending `LowCeiling` at `x=436` (`position=(382,44)`, `size=(108,88)`) so the zap corridor stays low-ceiling while `MoonButton2` has open headroom to jump over locked `StarBlockB`, and assert real physics traversal over locked `StarBlockB` in `tests/story4_test.gd`.
- `scenes/world/Room3.tscn` (`REQ-13`, `INV-3`) — **medium** → **patch**: Verified that `StarShrineArch/PromptRoot` (`offset_left=-74`, `offset_right=74` at `x=596`) extends to `x=670`, clipping `30px` past `Room3.camera_bounds` (`640`) and cutting off the RTL Hebrew prompt. Fix by shifting offsets to `offset_left=-108.0, offset_right=40.0` (`x=488..636`).
- `scripts/world/Room3.gd` & `scripts/world/Room6.gd` (`REQ-13`, `REQ-14-F1`) — **low** → **patch**: Verified that `enter_star_shrine()` and `return_to_glade()` play `"teleport"` SFX, emit `return_arch_entered`, and return `true` even when `World._on_transition_requested()` rejects during `_transitioning` or `_transition_cooldown > 0.0`. Fix by checking `_world._transitioning or _world._transition_cooldown > 0.0` and returning `false` before firing SFX/signal/transition.

## Design Notes

- **Interact-only archways via `Room3.gd` / `Room6.gd` (reusing `Room5.gd` sign pattern):** Keeping `RoomExit.gd` strictly walk-over avoids touching any existing room transitions; `StarShrineArch` and `ReturnArch` use the exact `Area2D` + `PromptRoot` + `_unhandled_input` (`super._unhandled_input(event)`) pattern from `Room5.gd`'s `CrystalCavernsSign`, calling `_world._on_transition_requested(target_path, target_spawn, null)` (or `RoomExit` with `require_interact = true`) so `World`'s transition lock and cooldown still apply.
- **Room 6 vertical geometry & low ceiling:** Player jump apex is ~56.9px (`jump_velocity = -320`, `gravity = 900`) and player/block heights are 16px. Placing the Mid Ledge at `y=160` (`64px` above floor `y=224`) makes it unreachable by bare jump yet comfortably reachable (`48px`) by standing on dropped Block B (`y=208`). A `StaticBody2D` low-ceiling beam at `y=88` (`24px` clearance above Upper Bridge `y=112`) lets 16px Lily and 16px Block B pass cleanly while preventing jumping over `WizardHat` zaps without Block B. Both `MoonButton`s sit at exact `y` match with their linked `ResetPedestal`s (`160` and `112`), satisfying `MoonButton.gd`'s `<= 24px` Y guard.

## Verification

**Commands:**
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --import` -- expected: exit 0, zero script/CSV errors
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd` -- expected: prints `SMOKE OK`, exit 0
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story2_test.gd` -- expected: prints `STORY2 OK`, exit 0
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story3_test.gd` -- expected: prints `STORY3 OK`, exit 0
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story4_test.gd` -- expected: prints `STORY4 OK`, exit 0

**Manual checks (if no CLI):**
- Godot 4.7.2 run of `World.tscn`: verify Room 1's Dress-Up Mirror omits the Star Sparkle Trail row at startup; enter Room 3 before locking `room_3:moon_1` and verify `MoonWall` blocks access to `StarShrineArch`; lock `room_3:moon_1` to banish Room 3's `WizardHat`, walk past `StarShrineArch` without auto-teleporting, press `ק` at `"הֵיכַל הַכּוֹכָבִים (ק)"` to enter Room 6, read the top bar and interior entrance sign (zero Unicorn mention), test returning via `"חֲזָרָה לַשְּׁבִיל (ק)"`, solve the two-block drop-and-chime-recall puzzle without Unicorn Dash, open `StarTrailChest`, and equip the newly earned Star Sparkle Trail live at Room 1's Dress-Up Mirror.


## Code Review

### 2026-12-14

**Code review complete.** 0 `decision-needed`, 7 `patch`, 1 `defer`, 9 rejected.

- [x] [Review][Patch] Soft-lock pocket on Room 6 Mid Ledge when `StarBlockA` locks with Lily on its right [scripts/world/Room6.gd:207]
- [x] [Review][Patch] Room 3 and Room 6 interactables trigger during `PUSH_PULL`, `DIZZY_POOF`, or `DASH` [scripts/world/Room6.gd:89]
- [x] [Review][Patch] `MagicZap` raycast does not detect colliders when spawning already inside them [scripts/boss/MagicZap.gd:33]
- [x] [Review][Patch] `MagicZap` continues advancing and colliding while player input is frozen [scripts/boss/MagicZap.gd:24]
- [x] [Review][Patch] Missing physics verification that Room 3's sealed `MoonWall` + lintel physically block Lily (`REQ-13-F1`) [tests/story4_test.gd:122]
- [x] [Review][Patch] Missing real-physics `LowCeilingTiles` push-through test and reload button/wall assertions (`REQ-14`) [tests/story4_test.gd:318]
- [x] [Review][Patch] Minor comment and `CREDITS.md` wording drift (`Birthday wreath`, `"room_1".."room_6"`, `x=336..432`) [CREDITS.md:15]
- [x] [Review][Defer] Room 6 `BannerRoot` (and Room 3 `HintRoot`) scroll off-screen on the right half of wide rooms [scenes/world/Room6.tscn:279] — deferred: pre-existing world-space HUD pattern shared across Rooms 2, 3, 5, and 6

#### Rejected

- **R3 (`false`):** `MoonButton.gd:51` `24.0px` `home_position.y` check is intentional Story 2 multi-tier switch design; Room 6 pedestals match their buttons cleanly.
- **R7 (`low`):** Private `_world` / `_dissipate` coupling and zap-cleanup loop are rarely visible and refactoring `World`/`WizardHat`/`MagicZap` APIs adds unnecessary complexity.
- **R8 (`low`):** `Player` is persistent under `World` (never freed while room is active), `if is_locked: return` is negligible, and reload sparkle is pre-existing Story 2 behavior.
- **R15 (`false`):** `room_3:moon_1` is only emitted by `Room3`'s own `MoonButton1`, removed from tree together with `Room3`.
- **R16 (`false`):** `room_6:moon_2` is only emitted by `Room6`'s own `MoonButton2`, removed from tree together with `Room6`.
- **R17 (`false`):** In gameplay, `MoonButton._try_lock_with_block()` is the sole writer of `GameState.lock_moon_button()`.
- **R18 (`false`):** `_world` is always `World` passed by `World.load_room()`, which defines `_transitioning` and `_transition_cooldown`.
- **R19 (`false`):** Same proof as R18 (`Room6._world` is always `World`).
- **R23 (`false`):** `Room3.OptionalBadgeRoot` visibility matches the explicit request to display `"אֶתְגַּר רְשׁוּת"` above the outside gate; `REQ-13-F2` only requires ignoring interact input.

### 2026-12-14 (Pass 2)

**Code review complete.** 0 `decision-needed`, 3 `patch`, 1 `defer` (carried), 10 rejected.

- [x] [Review][Patch] Room 6 `WizardHat` fires and plays `zap.mp3` every 2.8s while `MoonWall1` is still closed [scripts/world/Room6.gd:68] — rejected by user: intended behavior (telegraphs hazard behind MoonWall1)
- [x] [Review][Patch] Missing test coverage for Room 6 adjacent-`StarBlock` priority guard on `ReturnArch` and `ShrineSign` [tests/story4_test.gd:200]
- [x] [Review][Patch] Room 3 and Room 6 interact prompts stay visible when `interact` is suppressed (`state != IDLE_RUN` or adjacent `StarBlock`) [scripts/world/Room6.gd:83]
- [x] [Review][Defer] World-space HUD banners (`Room6/BannerRoot`, `Room3/HintRoot`) scroll off-screen in wide rooms [scenes/world/Room6.tscn:279] — deferred (carried from Pass 1)
