---
title: 'Sky chests: Room 4 chest cloud one tile higher, Room 2 sky chest on a Double Jump cloud'
type: feature
ticket: ''
created: '2026-12-25'
status: built
baseline_revision: 'b42413318ba8f9ced0e8fcca1ab2b940034c6705'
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

**Problem:** Two sky-lane chest placements need changing. Room 4's chest cloud should sit one tile higher, and Room 2's sky chest sits on the lane's own mid cloud, so it takes no Double Jump to get.

**Approach:**
1. Room 4: move the cloud holding `GladeCanopyChest` (cols 24–31) from row -3 (y=-48) to row -4 (y=-64), and move the chest with it to (440, -64).
2. Room 2: add a new pink cloud that can be reached only with a Double Jump from a cloud, and move `CloudyPeaksChest` onto it. The new cloud is at cols 26–30, row -8 (y=-128). That is 80px above the y=-48 arrival cloud and 96px above the y=-32 mid cloud: out of single-jump reach (about 57px), within Double Jump reach (about 110px). The lane's existing clouds stay as they are.

The chest ids, rewards and dialogue do not change. No new keys or strings (INV-2, INV-3). The save format does not change.

</frozen-after-approval>

## Implementation Notes

Oneshot: two `place_pink_cloud_platform` edits in `Room4.gd` / `Room2.gd`, two chest positions in the scenes, and test updates in `phase2_story3_test.gd` (the chest positions, plus single-jump and Double Jump reach checks on Room 2's new cloud).

- Built as planned. Room 2's chest is at (456, -128), centred on cols 26–30 (x 416–496). The clouds are built at runtime from `_build_tile_layers`, so the scenes hold no tile data to edit.
- Tests: the chest-position checks moved to the new spots. New checks in Room 2: a single jump from the arrival cloud (504, -48) falls short of y=-128, a Double Jump drifting left lands on it, and a single jump from the mid cloud falls short.

## Review Triage Log

Quick review, pass 1: no unmet intent, no rule breaks. 2 low (patched), 1 cosmetic (patched).
- low, patch: the arrival-cloud Double Jump check held left the whole flight and landed about 5–8px from the chest cloud's left edge. It now lets go of left once Lily is over x≤460, and checks that she lands at y=-128 with x between 424 and 488.
- low, patch: the 96px Double Jump from the mid cloud was not checked. Added: a straight-up Double Jump from (424, -32) lands on the chest cloud.
- cosmetic, patch: removed the redundant `r2_gs` (`gs` is already in scope).

## Verification

**Commands:**
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --import` -- expected: exit 0
- Run each suite with `--headless -s`: `tests/phase2_story4_test.gd`, `phase2_story3_test.gd`, `phase2_story2_test.gd`, `phase2_story1_test.gd`, `story2_test.gd`, `story3_test.gd`, `story4_test.gd`, `smoke_test.gd` -- expected: each prints OK

**Manual checks:**
- With flight: in Room 4, hop from the y=-32 cloud up to the chest cloud. In Room 2, a single jump from the arrival cloud falls short of the chest cloud, and a Double Jump lands on it.
