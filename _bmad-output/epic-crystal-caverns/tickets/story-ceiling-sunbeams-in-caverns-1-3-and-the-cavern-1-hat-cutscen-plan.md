---
title: 'Ceiling sunbeams in Caverns 1-3, the Cavern 1 mirror tutorial, and re-readable tutorial signs'
type: feature
ticket: '6'
created: '2026-12-20'
status: built
baseline_revision: 'cc5c6b1538724078c7c2ffdfe8918aa1ccd992cb'
route: full
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - _bmad-output/project-roadmap.md
  - _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-18, REQ-18-F1, REQ-18-F2, REQ-18-F3, REQ-23, REQ-23-F1, REQ-23-F2, REQ-27, REQ-27-F1, REQ-27-F2, REQ-27-F3, INV-1, INV-2, INV-3, INV-4, INV-5

**Problem:** In the playtest a 7-year-old walked past a wall emitter and never learned what mirrors do. Light that comes from the side reads as odd, Cavern 1 teaches nothing, and the Room 2 tutorial cannot be read a second time.

**Approach:** Cavern 2's `HallEmitter` is the last wall emitter in Caverns 1–3, so it moves into the ceiling, and a fixed turning mirror below it sends the beam sideways along the same row as today. Cavern 1 gets a one-page mirror tutorial the first time Lily enters, built like Room 2's. Each of Room 2 and Cavern 1 gets a `Signpost` near its entrance that replays that room's tutorial keys. `Signpost` learns to play a list of pages.

**Decisions:** Caverns 1 and 3 already shine from the ceiling (`PuzzleEmitter`, `CrossingEmitter` at y=24, pointing down), so they stay as they are. Cavern 1's first mirror already sits under the ceiling beam with its Sun Door shut, which covers the ticket's open suggestion. The tutorial copy is new text with full nikud (ticket assumption). Every real sign shares one prompt, `SIGN_PROMPT` = "שֶׁלֶט (ק)" ("sign"); `Signpost` uses it when `prompt_key` is empty. The Cavern 5 and Cloudy Peaks signs switch to it, and their old prompt keys are deleted. Flower Pier and the Cavern 3 preview keep their own prompts because they are a dock and a gateway (user, 2026-12-20).

## Boundaries & Constraints

**Always:** `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling: signs use the existing `interact`), `INV-3` (Vocalized Hebrew RTL: every new string comes from `strings.csv`), `INV-4` (Softlock-free kinematic blocks: grounded `ר` never traps Lily in Cavern 2), `INV-5` (Unified pixel-art attribution: reuse the existing `LightEmitter`, `CrystalMirror` and `Signpost` art, so there are no new assets).

**Never:**
- Change Cavern 4's wall emitters or three-beam altar, the Cavern 3 preview arch, Story 5's mirror, pulse or sun visuals, Room 2's Star Block puzzle or its tutorial keys and flow, or the existing single-page signs' pages and placement (Shrine, Cavern 3 preview, Cavern 5, Cloudy Peaks, Flower Pier). Only the Cavern 5 and Cloudy Peaks prompts change, to `SIGN_PROMPT`; the Room 6 Shrine sign is not a `Signpost` and keeps `SHRINE_SIGN_PROMPT`.
- Change the Cavern 2 puzzle beyond the emitter: `Cavern2CrackedWall`, `MirrorToggle`/`UpperMirror`/`LowerMirror`, crystals, doors and tiles stay put, and the beam still reaches `MirrorToggle` moving right at y=184.
- Build hat cutscenes or hat flight (Story 8, ref `8`), or Cavern 4 storm clouds or longer pans (Story 7, ref `7`).

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|---------------|----------------------------|----------------|
| REQ-18, REQ-18-F1 | Cavern 2 beam | `HallEmitter` in the ceiling at x=120, wall unbroken | Beam falls to the turning mirror at (120,184), turns right, and stops on `Cavern2CrackedWall`; both doors closed | Lily can walk under the turning mirror |
| REQ-18-F2 | Cavern 2 solve | Wall dashed, then `UpperMirror` dashed | Same results as today: `SunDoorChest` opens, then the exit opens | Turning mirror flipped → beam goes left; one more dash flips it back |
| REQ-18-F3 | Grounded `ר` in Cavern 2 | Lily on the floor anywhere | Room keeps the open exit and one-way returns | No Star Blocks in Cavern 2 |
| REQ-23 | First Cavern 1 entry | New save, `cavern1_tutorial_played == false` | `CAVERN1_TUTORIAL_1` dialogue opens; input returns when it closes; flag set | Input disabled while open |
| REQ-23-F1 | Re-entry or reload | Flag true, or an old save with `cavern_1` visited | No tutorial | A missing save key defaults to `visited_rooms.has("cavern_1")` |
| REQ-23-F2 | Banner | In Cavern 1 after the tutorial | `CAVERN1_BANNER` still shows | Unchanged |
| REQ-27, REQ-27-F1, REQ-27-F3 | Read signs | `interact` at the Room 2 and Cavern 1 signs | Room 2: `ROOM2_TUTORIAL_1` then `_2`; Cavern 1: `CAVERN1_TUTORIAL_1` | Same arrays the tutorials use |
| REQ-27 | Single-page signs | Read the Shrine, Cavern 3, Cavern 5, Cloudy Peaks and Pier signs | One page each, as before | An empty `dialogue_keys` falls back to `dialogue_key` |
| INV-3 | Shared sign prompt | Lily beside the Room 2, Cavern 1, Cavern 5 or Cloudy Peaks sign | Prompt reads `SIGN_PROMPT` ("שֶׁלֶט (ק)"); the Pier and Cavern 3 preview keep their own | An empty `prompt_key` uses `SIGN_PROMPT` |

</frozen-after-approval>

## Code Map

- `scripts/objects/Signpost.gd:32-33` -- Add `const DEFAULT_PROMPT_KEY := "SIGN_PROMPT"` and configure the prompt with `prompt_key` if it is set, otherwise the default, so every sign has a prompt.
- `scenes/world/Cavern5.tscn:37`, `scenes/world/Room1.tscn:327` -- Delete the `prompt_key` lines (`CAVERN5_HINT_PROMPT`, `CLOUDY_PEAKS_PROMPT`) so these signs use the default. Leave `Room1.tscn:378` (Flower Pier) and `Cavern3.tscn:86` as they are.
- `scripts/objects/Signpost.gd:73-77` -- Add `@export var dialogue_keys: Array[String] = []`. `trigger_read()` plays `dialogue_keys` when it is non-empty, otherwise `[dialogue_key]`. The other signs set only `dialogue_key`, so they keep working.
- `scenes/world/Cavern2.tscn` -- Move `HallEmitter` to `(120, 24)` with `direction = Vector2i(0, 1)`. Add `HallTurnMirror` (`CrystalMirror`) at `(120, 184)` with `angle_state = 1` (`\`: Down→Right, see `CrystalMirror.gd:10-11,61-64`). The mirror body spans y 176..192 and Lily (10x16, standing at 224) passes under it.
- `scripts/autoload/GameState.gd:81,266,342,382` -- Add `cavern1_tutorial_played` next to `room2_tutorial_played`: declare it, save it in `to_save_dict`, load it in `from_save_dict` with `data.get("cavern1_tutorial_played", next_visited.has("cavern_1"))`, and clear it in reset. `SAVE_VERSION` stays 1.
- `scripts/world/Room2.gd` + `scenes/world/Room2.tscn` -- Add `TutorialSign` (`Signpost`) at `(136, 224)`, between spawn x=48 and `StarBlock1` x=248, with no `prompt_key`, so it uses the default. In code, `_ready` sets `tutorial_sign.dialogue_keys = TUTORIAL_DIALOGUE_KEYS` and `on_room_entered` calls `bind_world(world)`, following `Cavern3.gd:22-24`.
- `scripts/world/Cavern1.gd` + `scenes/world/Cavern1.tscn` -- Add `TUTORIAL_DIALOGUE_KEYS: Array[String] = ["CAVERN1_TUTORIAL_1"]` and an `on_room_entered` that copies `Room2.gd:21-25`, using the new flag. Add `TutorialSign` at `(88, 224)`, between spawn x=40 and `Mirror1` x=296, with no `prompt_key`, keys set in `_ready`, and the world bound on entry.
- `localization/strings.csv` -- Add:
  - `CAVERN1_TUTORIAL_1,"מַרְאוֹת הַגָּבִישׁ מְסוֹבְבוֹת אֶת הָאוֹר! דַּהֲרִי אֶל מַרְאָה עִם ז אוֹ ל כְּדֵי לְסוֹבֵב אוֹתָהּ, וְשִׁלְחִי אֶת הָאוֹר אֶל הַשֶּׁמֶשׁ — וְהַדֶּלֶת תִּפָּתַח!"`
  - `SIGN_PROMPT,"שֶׁלֶט (ק)"`

  Delete the `CAVERN5_HINT_PROMPT` and `CLOUDY_PEAKS_PROMPT` rows.

  Then rebuild with `--import`.
- `tests/phase2_story2_test.gd:90`, `tests/phase2_story3_test.gd:116`, `tests/story3_test.gd:124` -- Each sets `gs.room2_tutorial_played = true`. Add `gs.cavern1_tutorial_played = true` beside it so those suites' Cavern 1 entries do not open the new dialogue. That is setup only; no assertions change. `tests/phase2_story3_test.gd:77-78` lists `CAVERN5_HINT_PROMPT` and `CLOUDY_PEAKS_PROMPT` among the keys that must exist; replace both with `SIGN_PROMPT`.
- `tests/phase2_story2_test.gd` -- Append Story 6 checks after the Story 5 block (`_test_story5_*`), reusing its `world`/`player`/`gs` pattern.

## Tasks & Acceptance

**Execution:**
- [x] `scripts/objects/Signpost.gd`, `scenes/world/Cavern5.tscn`, `scenes/world/Room1.tscn` -- Multi-page `dialogue_keys` with single-key fallback, plus the shared `SIGN_PROMPT` default -- REQ-27-F3, INV-3.
- [x] `scenes/world/Cavern2.tscn` -- Ceiling `HallEmitter` plus `HallTurnMirror` -- REQ-18, REQ-18-F1..F3.
- [x] `scripts/autoload/GameState.gd` -- `cavern1_tutorial_played` flag, saved and reset -- REQ-23-F1.
- [x] `scripts/world/Cavern1.gd`, `scenes/world/Cavern1.tscn`, `scripts/world/Room2.gd`, `scenes/world/Room2.tscn`, `localization/strings.csv` -- Cavern 1 tutorial and both tutorial signs -- REQ-23, REQ-23-F2, REQ-27, REQ-27-F1, REQ-27-F2.
- [x] `tests/*` -- Set the flag in the three suites' setup, then append Story 6 headless checks for every matrix row:
  - Cavern 2's emitter sits at y≤32 pointing down, its first bounce is at `HallTurnMirror`, and both doors start closed.
  - Cavern 1's tutorial opens once, input returns when it closes, and re-entering skips it.
  - A save round-trip keeps the flag, and an old save without the key but with `cavern_1` visited skips the tutorial.
  - Both signs play their tutorial's exact keys in order.
  - The Cavern 3 preview sign still plays one page.
  - The Room 2, Cavern 1, Cavern 5 and Cloudy Peaks signs show `SIGN_PROMPT`, and the Pier and Cavern 3 preview keep their own prompts.

  Then run all seven suites.

**Acceptance Criteria:**
- REQ-18: WHEN Lily walks through Caverns 1–3, every `LightEmitter` there shall sit against the ceiling (y≤32) and point down.
- REQ-27-F2: WHERE Lily enters Room 2 from Room 1 or Cavern 1 from Room 5, the tutorial sign shall stand between her spawn and the room's first Star Block or mirror.
- INV-4: WHEN the existing seven headless suites run, they shall pass unchanged apart from the tutorial-flag setup, the prompt-key list swap, and the appended Story 6 checks.

## Implementation Notes

- `Signpost` gained `get_prompt_key()` and `get_dialogue_lines()` so tests read the resolved prompt and pages without duplicating the fallback rules.
- The Cavern 1 sign reuses the Cavern 3 preview sign's crystal palette; the Room 2 sign keeps the default wood colors. No new assets.
- Story 6 tests avoid `Room2`/`Cavern1`/`Signpost` class-name references: a `SceneTree` test script compiles them before autoloads exist (`GameState` not found). They duck-type with `has_method` and read `room.TUTORIAL_DIALOGUE_KEYS` from the loaded instance.
- Mutation check: moving `HallEmitter` to y=64 and the Cavern 1 sign to x=400 made the new REQ-18 and REQ-27-F2 checks fail as expected; both reverted.

## Plan Change Log

- 2026-12-21 (after build, direct edit `2fcd17f`, user-requested): `REQ-23-F2` reversed to "no banner": `banner_key` removed from Caverns 1–5 and the `CAVERN*_BANNER` strings deleted. The Cavern 1 tests now assert no banner shows before or after the tutorial. The I/O matrix row above is left as approved.

## Review Triage Log

Pass 1 (`quick`): 0 high, 0 medium, 4 low, 0 false, 0 maybe-false.

| Finding | Verdict | Route | Evidence |
|---|---|---|---|
| `tests/phase2_story2_test.gd` REQ-18-F2 edge case (flip `HallTurnMirror` → beam left, flip back) untested | `low` | `patch` | Confirmed: no check flipped the turning mirror. Added a flip and flip-back check with beam assertions; all seven suites green. |
| `tests/phase2_story2_test.gd` new `TutorialSign` prompts not asserted inside `camera_bounds` (arch spatial-test rule) | `low` | `patch` | Confirmed: only visibility was checked. Added a `camera_bounds.encloses(prompt_root rect)` check. `PromptRoot` is the full 148x20 panel box, so the check is real. |
| Arch companion save schema (line 104) omits `cavern1_tutorial_played` | `low` | defer | Confirmed, but the epic leaves the architecture companion unedited when stories change it; `GameState.to_save_dict` is the source of truth. |
| Room 2 `TutorialSign` zone (x 116..156) takes `interact` if Lily drags `StarBlock1` back next to it | `low` | reject | Confirmed: `Signpost._unhandled_input` opens the dialogue on the same press `Player` polls for grabbing. It only happens if she pulls the block ~90px left of its start, opposite to the solve. `ר` restores it, and a guard would add new branches. |

## Design Notes

- **One source of words:** each room's `TUTORIAL_DIALOGUE_KEYS` constant feeds both its one-time tutorial and its sign, set in `_ready`. The keys are never repeated in a `.tscn`, so REQ-27-F1 cannot drift.
- **Old saves:** a save written before this story has no `cavern1_tutorial_played` key. Using "has visited Cavern 1" as the default stops a returning player from being shown the tutorial in a room she already knows.
- **Copy and repeat:** Cavern 1's `on_room_entered` repeats Room 2's five lines rather than pulling them into `RoomBase`. With only two rooms, a shared helper is not worth it yet.

## Verification

**Commands** (`G = C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe`):
- `G --headless --path . --import` -- expected: exit 0
- `G --headless --path . --script res://tests/phase2_story2_test.gd` -- expected: `PHASE2 STORY2 OK`
- `G --headless --path . --script res://tests/phase2_story3_test.gd`, `phase2_story1_test.gd`, `smoke_test.gd`, `story2_test.gd`, `story3_test.gd`, `story4_test.gd` -- expected: each prints its `OK` line

**Manual checks:**
- New save: enter Cavern 1, read the mirror page, then dash `Mirror1` and watch the door vanish. In Cavern 2, see the beam fall from the ceiling and turn right. Read both tutorial signs.
