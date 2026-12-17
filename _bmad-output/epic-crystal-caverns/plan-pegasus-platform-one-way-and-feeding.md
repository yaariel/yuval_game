---
title: 'Pegasus one-way platform and feeding interaction'
type: feature
ticket: ''
created: '2026-12-17'
status: built
baseline_revision: '0376fa7db2469f3660c55103c513d94641c52d10'
route: oneshot
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: []
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** In Cavern 4, `PegasusAltar`'s crystal dais has no collision so Lily cannot stand on it, and once Pegasus is rescued there is no feeding interaction like the freed Unicorn in Room 4.

**Approach:** Add a one-way `StaticBody2D` (`DaisPlatform`) to `PegasusAltar` matching the dais rim, and mirror `UnicornCage`'s `InteractArea`, `FeedPromptRoot`, `FreeSparkles`, `crunch_bite` SFX, hop tween, and Hebrew thanks dialogue on `PegasusAltar` and `Cavern4`.

**Success signal:** Lily can jump up through and stand on `PegasusAltar`'s one-way platform, and after rescuing Pegasus she sees the feed prompt nearby and can press interact to feed Pegasus with crunch SFX, sparkles, hop, and thanks dialogue.

</frozen-after-approval>

## Implementation Notes

- Chosen `oneshot` route: ~80 lines of non-test code across 4 files (`scenes/boss/PegasusAltar.tscn`, `scripts/boss/PegasusAltar.gd`, `scripts/world/Cavern4.gd`, `localization/strings.csv`) plus unit/integration assertions in `tests/phase2_story3_test.gd`, reusing the existing `UnicornCage` feeding pattern.
- Added `DaisPlatform` (`StaticBody2D` on layer 1) with a 72x4 `CollisionShape2D` (`one_way_collision = true`) at `y = -8` matching `DaisRim`.
- Added `FreeSparkles`, `InteractArea` (44x40), `FeedPromptRoot`, `_process`/`_unhandled_input`, and `feed_pegasus()` to `PegasusAltar`, connected `altar.pegasus_fed` in `Cavern4`, added `PEGASUS_FEED_PROMPT` and `PEGASUS_FEED_THANKS` to `localization/strings.csv`, and reimported `localization/strings.he.translation` via Godot `--import`.
- Verified `phase2_story3_test.gd` (`PHASE2 STORY3 OK`) and `story3_test.gd` (`STORY3 OK`).

## Plan Change Log

## Review Triage Log

- `quick` lens: 0 findings (no unmet requirements, broken rules, or bugs).

## Verification

**Commands:**
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/phase2_story3_test.gd` -- expected: exits 0 with all Cavern 4 Pegasus platform and feeding checks passing.
- `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story3_test.gd` -- expected: exits 0 with existing Unicorn feeding and localization checks passing.
