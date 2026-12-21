---
title: 'Cavern 4 storm clouds, lightning bolts, and longer boss pans'
type: feature
ticket: '7'
created: '2026-12-21'
status: built
baseline_revision: '022d922e7773e937bbfd5241c577efb6450e1b28'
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

**Traces:** REQ-24, REQ-24-F1, REQ-24-F2, REQ-24-F3, REQ-24-F4, REQ-24-F5, REQ-24-F6, REQ-25, REQ-25-F1, REQ-25-F2, REQ-25-F3, REQ-25-F4, INV-1, INV-2, INV-3, INV-5

**Problem:** In Cavern 4 the hat and the ceiling spotlights don't read as one storm, a spotlight strike gives no visible bolt, and the boss pans move on before a young player has taken in what they show.

**Approach:**
- Add one code-drawn purple `StormCloud`, placed behind the hat and over each spotlight.
- Spotlight clouds darken while a strike is telegraphed and roll in during the Beam-2 rage pan.
- Each strike, demo strike included, shows a zigzag bolt down its column.
- Lengthen the Cavern 4 entry and rage holds and Room 4's intro hold to the agreed values.

**Decisions:** Hold lengths are altar 1.0 s, hat 1.5 s, rage 2.5 s and Room 4 1.2 s (ticket, 2026-12-18). A bolt shows on every strike, hit or miss. The rage pan's target is raised so the spotlight clouds at the ceiling are in frame while they roll in.

## Boundaries & Constraints

**Always:** `INV-1` (Combat-free safety: a strike still only causes `dizzy_poof`), `INV-2` (Five-button input ceiling: no new inputs), `INV-3` (Vocalized Hebrew RTL: no new text, and the rage pan stays text-free), `INV-5` (Unified pixel-art attribution: cloud and bolt drawn in code at the 16x16 scale and listed in `CREDITS.md`).

**Never:**
- Change the victory pan's timing, spotlight phase durations (`telegraph_duration`, `strike_duration`, `cooldown_duration`), the hit test, the hat's own zap/ripple behaviour, or Cavern 4's wall emitters and puzzle.
- Show any text or prompt during the rage pan.
- Touch the glade sky lane or the hat fly-away (Story 8, ref `8`) or the Star-Ride vault (Story 4, ref `4`).

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|---------------|----------------------------|----------------|
| REQ-24 | Hat present | Enter Cavern 4, hat not dismissed | `CavernStormHat/StormCloud` visible behind `HatVisual` (lower z) | Hidden with the hat when it is dismissed |
| REQ-24-F1, REQ-24-F4 | Beam 2 lit | Escalation rage pan plays | Every spotlight's cloud becomes visible, rolling in (fade and slide down) during the pan; the pan frames the clouds | Clouds hidden before escalation and after `deactivate()` |
| REQ-24-F2 | Telegraph | Spotlight in `TELEGRAPH` | Its cloud `darkness` > the idle value | Returns to idle on `COOLDOWN` |
| REQ-24-F3, REQ-24-F5 | Strike or demo strike | `STRIKE` phase, normal or `demo_strike()` | `Bolt` visible in the column for the whole strike; hidden otherwise | Shown on a miss too |
| REQ-24-F6 | Strike hits Lily | Lily inside the column during `STRIKE` | `DIZZY_POOF` only; locked buttons and lit beams survive | No damage or Game Over |
| REQ-25, REQ-25-F1, REQ-25-F4 | Entry pan | First Cavern 4 entry | Altar hold ≥ 1.0 s, hat hold ≥ 1.5 s; input disabled and hat strikes frozen for the whole pan | Intro dialogue follows the pan |
| REQ-25-F2, REQ-25-F4 | Rage pan | Second beam lit | Hold ≥ 2.5 s, frozen throughout, zero dialogue; spotlights activate after | Unchanged demo-strike callback |
| REQ-25-F3 | Room 4 pan | First Room 4 entry | 0.8 s < hold < Cavern 4 hat hold | Unchanged target and return |

</frozen-after-approval>

## Code Map

- `scripts/boss/StormCloud.gd` (new, `@tool`, `class_name StormCloud`, `Node2D`) -- `_draw()` draws a puffy purple cloud from whole-pixel cells, about 32x14, centred on the origin, in the same style as `scripts/objects/SunSymbol.gd`.
  - `@export var darkness: float = 0.0` (0..1) blends from light purple to dark storm purple and redraws.
  - Add a public `IDLE_DARKNESS := 0.0` and `TELEGRAPH_DARKNESS := 0.8` for tests.
- `scenes/boss/CavernStormHat.tscn` -- Add a `StormCloud` child before `HatVisual`, behind the hat, at about `(0, -10)` with `z_index = -1`. `dismiss()` already hides the node when `immediate`. For the animated path, fade the cloud out alongside the hat tween in `scripts/boss/CavernStormHat.gd:171-175`, and hide it in `_hide_hazard_visuals` only if that runs after dismissal. The cloud stays while the hat is present (REQ-24).
- `scripts/boss/CeilingSpotlight.gd` -- In `_build_visuals`, also create:
  - a `StormCloud` named `Cloud` at `(0, 8)` (z 4, under `Lamp`), hidden by default;
  - a `Bolt` `Line2D` (z 6, about 2px wide, pale yellow) whose zigzag points run from y 12 to `column_height` within ±`column_half_width`.

  In `_apply_visuals`:
  - `Bolt.visible = phase == Phase.STRIKE`;
  - `Cloud.visible = active or _demo or _cloud_shown`;
  - `Cloud.darkness` is `TELEGRAPH_DARKNESS` in `TELEGRAPH` and `STRIKE`, otherwise `IDLE_DARKNESS`.

  Add `roll_in_cloud(duration: float)`. It sets `_cloud_shown = true` and tweens `Cloud.modulate.a` from 0 to 1 and `Cloud.position.y` from -24 to 8 over `duration`. `deactivate()` clears `_cloud_shown`. Add `get_cloud()` and `get_bolt()` for tests. Leave phase timing and `_check_player_hit` unchanged.
- `scripts/world/Cavern4.gd` -- Add `const ENTRY_ALTAR_HOLD := 1.0`, `ENTRY_HAT_HOLD := 1.5` and `RAGE_HOLD := 2.5`, and use them in `_play_intro` (`L84-85`) and `_on_escalation_reached` (`L103-105`).
  - In `_on_escalation_reached`, call `roll_in_cloud(0.5)` on every spotlight before the pan.
  - Raise the rage target to `demo_light.global_position + Vector2(0, 120)`. The camera's y clamps at 23 (bounds top -112, half-height 135), so the clouds at about y -88 are on screen.
  - `_start_victory` stays unchanged.
- `scripts/world/Room4.gd:74` -- Add `const INTRO_HOLD := 1.2` and use it in place of `0.8`.
- `CREDITS.md:23-29` -- Add rows for the `StormCloud` and the spotlight bolt to the in-engine art table.
- `tests/phase2_story3_test.gd:268` -- Raise the entry-pan deadline from 5500 to 8000 ms. The pan now takes 4.9 s.
- `tests/phase2_story3_test.gd:346` -- Raise the rage deadline from 4500 to 6500 ms. The pan now takes 3.5 s. Fix the stale "2.5s rage pan" comment.
- `tests/phase2_story1_test.gd:327` -- Raise the Room 4 wait loop from 200 to 300 frames. The pan now takes 2.7 s.
- `tests/phase2_story3_test.gd` -- Append Story 7 checks at the end of the suite. Read constants through instances (`c4.ENTRY_HAT_HOLD`), not class names, because a `SceneTree` test script compiles before the autoloads exist (Story 5 note).

## Tasks & Acceptance

**Execution:**
- [x] `scripts/boss/StormCloud.gd`, `scenes/boss/CavernStormHat.tscn`, `scripts/boss/CavernStormHat.gd` -- Cloud art and the hat cloud -- REQ-24, INV-5.
- [x] `scripts/boss/CeilingSpotlight.gd` -- Spotlight cloud, telegraph darkening, bolt and roll-in -- REQ-24-F1..F5.
- [x] `scripts/world/Cavern4.gd`, `scripts/world/Room4.gd` -- Hold constants, cloud roll-in and the raised rage target -- REQ-24-F4, REQ-25, REQ-25-F1..F3.
- [x] `CREDITS.md` -- In-engine art rows -- INV-5.
- [x] `tests/phase2_story1_test.gd`, `tests/phase2_story3_test.gd` -- Extend the three deadlines, then add Story 7 checks for every matrix row:
  - The hat cloud is visible and drawn below `HatVisual`.
  - Spotlight clouds are hidden before escalation and visible with alpha 1 after the rage pan; during the pan the cloud's y is inside the camera view.
  - Telegraph darkness is raised.
  - The bolt shows for a normal strike and for `demo_strike()`, hit or miss.
  - A strike causes only `DIZZY_POOF`.
  - Measured with `Time.get_ticks_msec`, the entry pan lasts at least 0.9+1.0+0.9+1.5 s and the rage pan at least 0.5+2.5 s, with `input_enabled` false and `storm_hat.strike_count` unchanged on every sampled frame.
  - The hold constants: `1.0`, `1.5`, `2.5` and `0.8 < 1.2 < 1.5`.

  Then run all seven suites.

**Acceptance Criteria:**
- REQ-25-F2: WHEN the Beam-2 rage pan plays, Cavern 4 shall show zero dialogue or prompts until the spotlights activate.
- INV-5: WHEN `CREDITS.md` is read, it shall list the storm cloud and the spotlight bolt as in-engine art.
- INV-4: WHEN the seven headless suites run, they shall pass with only the three extended deadlines, the comment fix and the appended Story 7 checks changed.

## Implementation Notes

- `Lamp` gets `z_index = 5` so the spotlight cloud (z 4, centred at y 8) draws under the lamp instead of covering it.
- The hat cloud fades out with the animated dismiss tween and is hidden when it ends; the immediate path hides the whole hat node.
- `roll_in_cloud()` kills any running roll-in tween; `deactivate()` also resets the cloud's alpha and y.
- Measured in the headless run: entry pan 4875 ms, rage pan 3505 ms, demo bolt seen, clouds in frame for the whole hold.

## Plan Change Log

- 2026-12-21 (review pass 1, patched in place): The Code Map said to roll the clouds in before the rage pan over 0.5 s, from y -24. That finished as the camera arrived, so the motion happened off screen (REQ-24-F4). Amended in code: `_on_rage_framed()` (the pan step callback) starts the roll-in and the demo strike; `RAGE_CLOUD_ROLL_IN` is 0.8 s; the roll-in starts at y -12, so it stays inside the view (top at world y -111). KEEP: hold constants, raised rage target, bolt tied to `STRIKE`, telegraph darkness.
- 2026-12-21 (after build, direct edit `2fcd17f`, user-requested): `StormCloud` puffs enlarged to about 56x24 cells (`BOTTOM_Y` 10). `CLOUD_REST_Y` is now 4 and the new `COLUMN_TOP_Y` (cloud rest + base, 14) is the top of the column, its hit rect and the bolt. The lamp hides while the cloud is visible. The hat's cloud moved to (0,-14). The test now expects rest y 4, a hidden lamp and the column starting at the cloud's base; all seven suites green.

## Review Triage Log

Pass 1 (`quick`): 0 high, 1 medium, 0 low, 0 false, 0 maybe-false.

| Finding | Verdict | Route | Evidence |
|---|---|---|---|
| `scripts/world/Cavern4.gd` cloud roll-in runs during the camera move and ends before the clouds are in view (REQ-24-F4); the test only sampled framing after the roll-in | `medium` | `patch` | Confirmed: the roll-in (0.5 s) matched the move (0.5 s), the camera started near y 135 (view top about 0), and the clouds sat at about y -128..-82. Moved the roll-in into the pan step callback (0.8 s, start y -12) and the test now samples mid-roll-in frames in view; all seven suites green. |

## Design Notes

- **One cloud class:** the hat and the spotlights share `StormCloud`, so its colour and shape live in one place. The spotlights build theirs in code to match their existing `Lamp` and `Column`, and the hat's sits in its scene to match its other visuals.
- **Bolt on every strike:** the bolt is tied to `phase == STRIKE`, not to `_check_player_hit`, so demo strikes and misses show it too.
- **Hold constants:** they are named on the room scripts so tests can read them without depending on tween internals. Measured pan time is the real check.

## Verification

**Commands** (`G = C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe`):
- `G --headless --path . --import` -- expected: exit 0
- `G --headless --path . --script res://tests/phase2_story3_test.gd` -- expected: `PHASE2 STORY3 OK`
- `G --headless --path . --script res://tests/phase2_story1_test.gd`, `phase2_story2_test.gd`, `smoke_test.gd`, `story2_test.gd`, `story3_test.gd`, `story4_test.gd` -- expected: each prints its `OK` line
- If a run hangs, stop only that run's PID; never stop Godot by image name.

**Manual checks:**
- Enter Cavern 4 on a new save: the pan lingers on the altar, then on the hat with its purple cloud. Light Beam 2: clouds roll in over the spotlights, the demo strike drops a bolt, and every later strike shows a bolt and a darkening cloud. Room 4's reveal holds a little longer.
