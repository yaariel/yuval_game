---
title: 'Readable light objects: silver mirrors with a dash prompt, beam direction pulses, and matching suns'
type: feature
ticket: '5'
created: '2026-12-18'
status: built
baseline_revision: 'c9f2a783a3763ef44182f96a15bd4590d1f73c8b'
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

**Traces:** REQ-19, REQ-19-F1, REQ-19-F2, REQ-19-F3, REQ-21, REQ-21-F1, REQ-22, REQ-22-F1, REQ-22-F2, REQ-22-F3, INV-1, INV-2, INV-3, INV-4, INV-5

**Problem:** A 7-year-old playtester walked into the purple mirrors, did not see why she stopped, did not read them as mirrors, could not tell which way a beam travels, and did not link star-marked crystals to their doors.

**Approach:** This is a visual and prompt change only. Mirrors stay solid and keep Story 2's flip-on-dash. Restyle `CrystalMirror` silver and give it its own `ז`/`ל` prompt that shows while Lily is beside or pressed against it. Add travelling colour pulses along every beam. Give `SunCrystal` and `SunDoor` one shared sun symbol and give doors warm frames.

**Decisions:** The door always shows the dark (unlit) sun, and only the crystal's sun lights up (user, 2026-12-18). Walk-through mirrors (`REQ-20`) are parked until Story 4's playtest.

## Boundaries & Constraints

**Always:** `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling: no new actions), `INV-3` (Vocalized Hebrew RTL: the prompt comes from `strings.csv`), `INV-4` (Softlock-free kinematic blocks: layouts are untouched), `INV-5` (Unified pixel-art attribution: in-engine art at the 16x16 scale, listed in `CREDITS.md`).

**Never:**
- Change mirror collision (`collision_layer = 129`), `Player` dash code, `REQ-08` behaviour, beam paths, mirror angles, emitter positions, room layouts, the beam mask `165`, or the `SunDoor` open/close and deferred-close logic.
- Add timers, fades, or fill animations to mirrors or doors.
- Ceiling emitters or the Cavern 1 hat cutscene (Story 6, ref `6`); Cavern 4 storm clouds or pan lengths (Story 7, ref `7`).

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|---------------|----------------------------|----------------|
| REQ-19-F2 | Walk into mirror | Lily walks into a `CrystalMirror` and is stopped by it | `CRYSTAL_MIRROR_PROMPT` (`ז`/`ל`) shows | Hidden while input is disabled |
| REQ-19-F2 | Below a floating mirror | Lily on the floor under a mirror that is off her rows (Cavern 4 `UnderAltarPrism`, `ChuteMirror`) | No prompt | Touch area covers only the mirror's own rows |
| REQ-19-F3 | Dress-Up Mirror | Lily beside Room 1's Dress-Up Mirror | It keeps `MIRROR_PROMPT` (`ק`) | Separate key |
| REQ-21, REQ-21-F1 | Live beam with bounces | Active emitter, two reflections | Pulses move away from the emitter along every segment to the beam's end | No pulses when inactive; frozen while the world is paused |
| REQ-22-F1, REQ-22-F2 | Crystal lit, then unlit | Beam hits, then leaves, a `SunCrystal` | Crystal sun lights up and the door vanishes at once; both return when unlit | Deferred close unchanged |

</frozen-after-approval>

## Code Map

- `scenes/objects/CrystalMirror.tscn` -- Keep the body, `collision_layer = 129` and `CollisionShape2D`. Restyle: grey stone `PedestalBase`/`PedestalTrim`, a silver-grey frame (was `Backing`), a bright `ReflectiveFace`, and a static white diagonal highlight (was the yellow `PrismGlint`). No purple anywhere. Add a `TouchArea` (`Area2D`, layer 8, mask 2, shape about 44x14 centred so a flush Lily overlaps it but one standing on top or below does not), plus `PromptRoot/PromptPanel/PromptLabel` copied from `CrackedWall.tscn:62-96`.
- `scripts/objects/CrystalMirror.gd` -- Add prompt handling modelled on `CrackedWall.gd:36,59,105-123`, with `Loc.configure_world_prompt(..., "CRYSTAL_MIRROR_PROMPT", false)`. The prompt is visible while a `Player` is in `TouchArea` and `input_enabled`. Do not touch `reflect`/`try_flip_from_dash`.
- `scripts/objects/LightEmitter.gd` + `scenes/objects/LightEmitter.tscn` -- Add a `BeamPulses` `Node2D` child after `BeamCore`. `_process` advances `_pulse_offset` (`PULSE_SPEED ≈ 72`, `PULSE_SPACING ≈ 32`) unless `World.is_paused_in_tree`. Draw small rainbow dots at `offset + k*spacing` along `beam_points` from the emitter. Add `get_pulse_points() -> PackedVector2Array` (global) for tests.
- `scripts/objects/SunSymbol.gd` (new, `class_name SunSymbol`, `Node2D`) -- `_draw()` a disk plus 8 rays. `@export var lit` switches muted gold to bright gold with a halo.
- `scenes/objects/SunCrystal.tscn` + `scripts/objects/SunCrystal.gd` -- Replace `CrystalOuter`/`CrystalCore` with a `SunSymbol` and make the socket warm stone. `_update_visuals` sets `sun_symbol.lit = is_lit`. The `PegasusAltar` facets inherit this.
- `scenes/objects/SunDoor.tscn` -- Replace `SunEmblem` with an unlit `SunSymbol` and change `Frame`/`InnerGlow` to warm stone or gold. No script change.
- `localization/strings.csv` -- Add `CRYSTAL_MIRROR_PROMPT,"לַחֲצִי ז אוֹ ל כְּדֵי לִדְהֹר אֶל הַמַּרְאָה!"`, then rebuild with `--import`.
- `CREDITS.md` -- Add an in-engine art section (mirror, sun symbol, beam pulses; drawn in code by this project, CC0). The asset test only checks files under `assets/`.
- `tests/phase2_story2_test.gd` -- Append Story 5 checks next to the Cavern 1 mirror block (after `L293`). Leave every existing check unchanged.

## Tasks & Acceptance

**Execution:**
- [x] `scenes/objects/CrystalMirror.tscn`, `scripts/objects/CrystalMirror.gd`, `localization/strings.csv` -- Silver restyle and `ז`/`ל` prompt -- REQ-19, REQ-19-F1..F3.
- [x] `scripts/objects/LightEmitter.gd`, `scenes/objects/LightEmitter.tscn` -- Direction pulses -- REQ-21, REQ-21-F1.
- [x] `scripts/objects/SunSymbol.gd`, `scenes/objects/SunCrystal.tscn`, `scripts/objects/SunCrystal.gd`, `scenes/objects/SunDoor.tscn` -- Shared sun and warm door frame -- REQ-22, REQ-22-F1..F3.
- [x] `CREDITS.md` -- In-engine art entry -- INV-5.
- [x] `tests/phase2_story2_test.gd` -- Headless checks for each matrix row: the prompt shows while Lily is pressed against `Mirror1` and is hidden below a floating Cavern 4 mirror, with its own key; pulse points lie on the path and move away from the emitter over time and across a bounce; crystal `SunSymbol.lit` follows `is_lit` while the door's stays unlit. Then run all seven suites.

**Acceptance Criteria:**
- REQ-19, REQ-19-F1: WHILE a `CrystalMirror` is on screen, it shall show a silver-grey frame, a bright face and a diagonal white highlight, with no purple and no timed change.
- REQ-22, REQ-22-F3: WHILE a `SunCrystal` and its `SunDoor` are visible, both shall show the same disk-with-rays symbol, and the door frame shall be warm stone or gold.
- INV-4: WHEN the existing seven headless suites run, they shall pass unchanged apart from the appended Story 5 checks.

## Implementation Notes

- `CrystalMirror`: `Backing` -> `MirrorBlade/Frame` (silver-grey), `PrismGlint` -> `MirrorBlade/Highlight` (static white slant), `CrystalAura` removed; pedestal is grey stone. `TouchArea` is 44x14 centred on the mirror (layer 8, mask 2); prompt sits just above the mirror (`offset_top -38`).
- `LightEmitter`: `BeamPulses` draws via its `draw` signal from `LightEmitter._draw_pulses`; `advance_pulses(delta)` is public so tests step pulses deterministically. Pulse colours keep their identity as they move (indexed by pulse id, not slot).
- `SunDoor` got a dark `SunSocket` square behind its `SunSymbol` so the door's dark sun reads the same as the crystal's (warm socket + sun). Frame is warm stone; `InnerGlow` warm amber.
- Tests: the suite is a `SceneTree` script, so it must not reference `LightEmitter`/`SunSymbol` class constants statically (that compiles autoload-dependent scripts before autoloads exist); it reads `emitter.PULSE_SPEED` through the instance. Area overlaps settle ~3 physics frames after `place_at`, so prompt checks wait 4.

## Plan Change Log

- 2026-12-18 (before approval): Replanned after the user reversed walk-through mirrors. Dropped the mirror layer change, the dash-flip rewrite, the Caverns 1–4 railing and block-stop audit, the Cavern 4 terrace wall and the Cavern 2 climb-test rewrite. KEEP: prompt area fitted to the mirror's own rows, pulses frozen while paused, dark sun on the door.

## Review Triage Log

Pass 1 (`quick`): 0 high, 2 medium, 1 low, 2 false, 0 maybe-false.

| Finding | Verdict | Route | Evidence |
|---|---|---|---|
| `scenes/objects/CrystalMirror.tscn` PromptRoot over Cavern 2 `LowerMirror` hides `MirrorToggle` | `medium` | `patch` | Confirmed: LowerMirror (296,216) panel spans y 178–202 at 0.88 alpha above mirror z; MirrorToggle occupies y 176–192 at the same x. Fix: per-instance PromptRoot offset override in `Cavern2.tscn` + overlap assertion. |
| `tests/phase2_story2_test.gd` REQ-21/REQ-21-F1 matrix row ("two reflections") only tested on a one-bounce beam | `medium` | `patch` | Confirmed: pulse checks require `bounce_count == 1` on Cavern 1 `PuzzleEmitter`; no multi-bounce or last-segment pulse check. Fix: add a >= 2-bounce pulse check. |
| `scripts/objects/SunSymbol.gd` 1.5px diagonal lines render sub-pixel (INV-5) | `low` | `patch` | Confirmed: `project.godot` uses `canvas_items` stretch (480 → 1440) with `snap_2d_transforms_to_pixel=false`, so `draw_line` width 1.5 renders smooth at window resolution; visible on every crystal and door. Mirror blade rotation is the pre-existing Story 2 approach and is not part of this fix. |
| Plan Design Notes say touch area reaches ~6px past the mirror; it is 44x14 (14px) | `false` | reject | Names no code defect: the code matches the Code Map's 44x14; only the note's wording is off. |
| Mirror prompt shows in Cavern 4 while hazards are active (arch AD-9 "zero text") | `false` | reject | The governing requirement `REQ-12-F1` is "zero dialogue prompts"; world prompts already show in Cavern 4 (`Wing1CrackedWall` `DASH_PROMPT_WALL`) and Story 3's suite passes; `REQ-19-F2` requires the prompt on every mirror. |
| Implementer note after patching: lit crystal sun is covered by the beam's end glow (emitter z 4 > crystal z 3) | `medium` | `patch` | Confirmed against `LightEmitter.tscn` z 4 and `SunCrystal.tscn` z 3; REQ-22-F1 needs the lit sun visible. Fix: `SunSymbol` `z_index = 2` (relative, 5) in `SunCrystal.tscn`; all seven suites re-run green. |

Pass 2 (`quick`, re-review 2026-12-20): 0 high, 0 medium, 3 low, 3 false, 1 maybe-false.

| Finding | Verdict | Route | Evidence |
|---|---|---|---|
| `scripts/objects/SunSymbol.gd` 13-cell grid sits 1px off-centre in the 14px sockets | `low` | reject | Confirmed: cells cover -6..7 while `SocketRing`/`SunSocket` cover -7..7. A -0.5 shift would put every cell on half pixels (INV-5), and centring needs a new even grid; the 1px margin is cosmetic. |
| `scenes/objects/CrystalMirror.tscn` prompt panel (z 13) covers the last ~22px of a vertical beam above the mirror (Cavern 1 `Mirror1`, Cavern 3 `MirrorC3`, Cavern 2 `MirrorToggle`) | `low` | defer | Confirmed: panel y -38..-16 sits above `LightEmitter` z 4, but only while Lily is pressed against the mirror. Pulses stay visible on the rest of the beam and on the reflected segment. Moving the prompt is a layout choice the intent does not settle, so it waits for the Story 4 playtest. |
| `scenes/world/Cavern2.tscn` `LowerMirror` prompt floats above `MirrorToggle` | `maybe-false` | reject | The stacked column (216/184/120 at the same x) leaves no clear spot above `LowerMirror`, and the prompt is generic. Only a playtest would show whether it confuses; at worst it would be `low`. |
| `tests/phase2_story2_test.gd` Cavern 4 floating-mirror check never proves Lily is on the floor | `low` | `patch` | Confirmed: there was no `is_on_floor`/y assertion. Added one; all seven suites green. |
| `localization/strings.he.translation` stale against the uncommitted `strings.csv` edits | `false` | reject | The CSV edits are the user's own wording fixes, not this build's code. Rebuilt with `--import` before committing anyway. |
| Out-of-scope `strings.csv` edits (CAVERN3_BANNER, CAVERN4_INTRO, papillon vocalization) | `false` | reject | Not part of this build's diff. These are the user's own edits, committed separately. |
| Plan frontmatter `status: in-review` | `false` | reject | Names no code defect; step 5 sets `built`. |

## Design Notes

- **Prompt timing:** the touch area reaches about 6px past each mirror side, so the prompt is already up at the moment a mirror stops Lily. That is where the tester got stuck.
- **Pulses** are drawn in code, not with a shader, so they follow reflected segments exactly and can be checked through `get_pulse_points()`.

## Verification

**Commands** (`G = C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe`):
- `G --headless --path . --import` -- expected: exit 0
- `G --headless --path . --script res://tests/phase2_story2_test.gd` -- expected: `PHASE2 STORY2 OK`
- `G --headless --path . --script res://tests/phase2_story3_test.gd`, `phase2_story1_test.gd`, `smoke_test.gd`, `story2_test.gd`, `story3_test.gd`, `story4_test.gd` -- expected: each prints its `OK` line

**Manual checks:**
- Cavern 1: walk into the silver mirror, stop, and see the `ז`/`ל` prompt. Dash into it to flip it, watch pulses follow the bounce, and see the crystal's sun light while the dark-sun door vanishes. Look at a mirror for 10 seconds: nothing purple, nothing flickers.
