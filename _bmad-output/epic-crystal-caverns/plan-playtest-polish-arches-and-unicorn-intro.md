---
title: 'Playtest polish: Cavern 1 unlocks the fairy arch, Unicorn plea as dialogue, hidden Room 5 sky arch'
type: feature
ticket: ''
created: '2026-12-25'
status: built
baseline_revision: '90c020ee7b336f83adafbe1e8635a4d85b1e4549'
route: oneshot
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [_bmad-output/epic-crystal-caverns/epic-crystal-caverns.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Problem:** Three playtest polish items. (1) Room 1's fairy arch only appears after the player uses Room 5's arch, so it stays hidden even after the player has reached the caverns. (2) The Unicorn's plea in Room 4 is a floating bubble above the cage, while Pegasus speaks his intro as a dialogue page. (3) Room 5's sky arch to Cavern 5 is visible before Pegasus is free.

**Approach:**
1. Entering Cavern 1 sets `GameState.fairy_arch_unlocked` to true (user's wording). The existing autosave on room load keeps it.
2. Room 4's one-time intro pan ends by showing `UNICORN_PLEA` as a normal dialogue page, as Cavern 4 does with `CAVERN4_INTRO`. The floating plea bubble on `UnicornCage` is removed. The wording stays the same.
3. Room 5's `SkyReturnArch` is invisible and `ExitToCavern5` cannot be used (no prompt, no transition) until Pegasus is free (`GameState.has_pegasus_flight`), as Room 1's fairy arch is hidden until `fairy_arch_unlocked`.

INV-2: no new key or action. INV-3: the dialogue stays a vocalized Hebrew CSV key. The save format does not change.

</frozen-after-approval>

## Implementation Notes

Oneshot: `Cavern1.on_room_entered` sets the flag. `Room4._play_intro` passes a callback that shows the plea dialogue. The `PleaRoot` nodes and code are dropped from `UnicornCage`. `Room5` syncs `SkyReturnArch.visible` and `ExitToCavern5.process_mode` from `has_pegasus_flight` in `_ready`. Pegasus is freed in Cavern 4, so Room 5 always reloads after the change. Tests are updated to match. Under 100 lines.

- Built as planned. Room 5 also sets `ExitToCavern5.monitoring` and adds `is_sky_arch_open()`, so the prompt check does not depend on overlap reporting from a disabled Area2D. Room 1's sync comment now names Cavern 1.
- Tests: `phase2_story1_test` checks that the Room 4 pan ends on `UNICORN_PLEA` as a dialogue page and that input returns once it closes. `story2_test` checks that the plea bubble is gone (the bubble-bounds check was removed). `phase2_story2_test` resets `fairy_arch_unlocked` before Room 5 → Cavern 1 and checks that entering Cavern 1 sets it. `phase2_story3_test` checks that the sky arch is open with flight and, on a fresh Room 5 without flight, invisible with the exit disabled.

## Review Triage Log

Quick review, pass 1: no unmet intent, no correctness bugs. 1 low (patched), 2 cosmetic (patched), 1 noted for the user.
- low, patch: the locked sky-arch test checked node properties on a second Room 5 added beside the live one. It now loads Room 5 in the world with flight off, stands Lily in the arch, checks that the prompt is hidden, and sends ק through the viewport (with the transition cooldown cleared) to check that Room 5 stays loaded. Proved by forcing the gate open: both checks fail.
- low, patch: stale comments in the `story2_test.gd` section header and the `Room5.gd` class doc.
- noted, not a defect: the plea, with its "light the 3 star buttons" hint, now shows only once, after the first-entry pan. A caged re-entry shows no hint. This matches the frozen intent and is flagged to the user.

## Verification

**Commands:**
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --import` -- expected: exit 0
- Run each suite with `--headless -s`: `tests/phase2_story4_test.gd`, `phase2_story3_test.gd`, `phase2_story2_test.gd`, `phase2_story1_test.gd`, `story2_test.gd`, `story3_test.gd`, `story4_test.gd`, `smoke_test.gd` -- expected: each prints OK

**Manual checks:**
- New save: enter Cavern 1, go back to Room 1, and the fairy arch shows. First entry into Room 4: the pan ends on the Unicorn's plea as a dialogue page, and no bubble floats over the cage. Before Pegasus, Room 5 shows no sky arch; after him, the arch and its ק prompt work.
