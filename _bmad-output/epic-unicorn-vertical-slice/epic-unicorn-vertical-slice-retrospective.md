---
epic: epic-unicorn-vertical-slice
date: 2026-12-14
verdict: accepted
criteria: declared
headless: false
---

# Retrospective: Phase 1 — The Unicorn Vertical Slice (`epic-unicorn-vertical-slice`)

## Epic Summary

- **Epic:** [Phase 1: The Unicorn Vertical Slice](epic-unicorn-vertical-slice.md) (standalone Phase 1 epic; no parent initiative).
- **Tickets (`4/4 done`, `0` built/pending, `0` blocked):**
  1. [Story 1 — Godot foundation, Hebrew Nikud UI, and Room 1 Dress-Up Mirror](tickets/story-godot-foundation-hebrew-nikud-ui-and-room-1-dress-up-mirror.md) (`done`, `risk: medium`, `hitl: true`) — [Plan](tickets/story-godot-foundation-hebrew-nikud-ui-and-room-1-dress-up-mirror-plan.md) (`baseline_revision: NO_VCS`)
  2. [Story 2 — Star Blocks, Rooms 2–4, and Wizard Hat Unicorn rescue boss](tickets/story-star-blocks-rooms-2-4-and-wizard-hat-unicorn-rescue-boss.md) (`done`, `risk: medium`) — [Plan](tickets/story-star-blocks-rooms-2-4-and-wizard-hat-unicorn-rescue-boss-plan.md) (`baseline_revision: NO_VCS`)
  3. [Story 3 — Wall-Break Dash backtrack, rewards, and kid-playtest gate build](tickets/story-wall-break-dash-backtrack-rewards-and-kid-playtest-gate-buil.md) (`done`, `risk: low`, `hitl: true`) — [Plan](tickets/story-wall-break-dash-backtrack-rewards-and-kid-playtest-gate-buil-plan.md) (`baseline_revision: NO_VCS`)
  4. [Story 4 — Optional Star Shrine mastery trial and earned Star Sparkle Trail](tickets/story-optional-star-shrine-mastery-trial-and-earned-star-sparkle-t.md) (`done`, `risk: low`) — [Plan](tickets/story-optional-star-shrine-mastery-trial-and-earned-star-sparkle-t-plan.md) (`baseline_revision: NO_VCS`)
- **Deterministic trace (`tickets.py trace epic-unicorn-vertical-slice`):** `clean: true`, `refined: true`. All 15 requirements (`REQ-01`–`REQ-15`), all 5 invariants (`INV-1`–`INV-5`), `OKR-1` (`REQ-12` → Story 3), and all 4 plan links are covered with zero gaps or drift.
- **Evidence inventory:**
  - *Available:* Epic file, all 4 story files and plans (with `Review Triage Log` and `## Code Review` logs), [Technical Blueprint](arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md), [Story 1 Walkthrough](walkthrough-story-1-foundation/walkthrough-story-1-foundation.md) (`7/7` blocks accepted), [Playtest Scorecard](phase1-playtest-results.md), [Deferred Work](deferred-work.md), full shipped codebase (`48` `.gd`/`.tscn` files across `scripts/` and `scenes/`), and live headless Godot 4.7.2 test execution.
  - *Missing / narrowed scope:*
    - **No Git repository (`NO_VCS`):** All 4 plans record `baseline_revision: NO_VCS`. `git_evidence.py` commit/churn ranges and git-diff `bmad-review` could not run; aggregate views were derived directly from the shipped codebase and the per-story `Code Review` / `Review Triage Log` records.
    - **No prior epic retrospective:** First epic in the project.
    - **No external session transcripts for Stories 1–3:** Process lessons are drawn strictly from recorded plan change logs, triage logs, and code review blocks.

---

## Findings

### Spec-to-Implementation Reconciliation
1. **Kid-playtest scorecard still blank despite recorded playtest decision (`REQ-12`, `OKR-1`)**
   - *Source:* [epic-unicorn-vertical-slice.md](epic-unicorn-vertical-slice.md#L89) vs. [phase1-playtest-results.md](phase1-playtest-results.md#L4-L37).
   - *Evidence:* The epic Notes state *"Decision (2026-12-13): Age-7 playtest validated Phase 1 base slice"*, yet `phase1-playtest-results.md` still shows `Status: PENDING HITL`, `Score: _/5`, and all 5 checklist items marked `PENDING`.
   - *Disposition:* **Fix now** (record the observed 5-item scores in `phase1-playtest-results.md` before closing Phase 1). *Prevention:* Require `hitl: true` scorecard files to be filled before marking the story `done`.

2. **Story 2→3 scope bleed required mid-epic reshaping**
   - *Source:* [Story 2 Plan](tickets/story-star-blocks-rooms-2-4-and-wizard-hat-unicorn-rescue-boss-plan.md#L39) (`Never: Dash movement/wall-smashing`) vs. [Story 2 Code Review](tickets/story-star-blocks-rooms-2-4-and-wizard-hat-unicorn-rescue-boss-plan.md#L130-L157) and [Story 3 Plan Change Log](tickets/story-wall-break-dash-backtrack-rewards-and-kid-playtest-gate-buil-plan.md#L92-L98).
   - *Evidence:* Unicorn Dash and `CrackedWall` shattering landed during Story 2 despite being in Story 2's **Never** list, prompting a Party Mode pivot for Story 3 (repurposing Room 5 into Dash Practice + Fairy Arch). The pivot produced a stronger game, but blurred Story 2/3 boundaries.
   - *Disposition:* **Accept as-is** (already reconciled in Story 3's plan and epic Notes). *Prevention:* Enforce **Never** boundaries strictly during implementation and code review; defer early bonus mechanics to their owning story.

### Duplication Map & Pattern Divergence
3. **Cross-room boilerplate duplicated across Rooms 1–6 (and diverging in `Room5.gd`)**
   - *Source:*
     - In-flight `MagicZap` dismissal loop calling private `_dissipate()`: [`scripts/world/Room3.gd:112-118`](../../scripts/world/Room3.gd), [`scripts/world/Room4.gd:94-101`](../../scripts/world/Room4.gd), [`scripts/world/Room6.gd:131-137`](../../scripts/world/Room6.gd).
     - Hebrew RTL banner/prompt setup repeated 10 times across `Room2.gd`–`Room6.gd`.
     - Floor tile-layer loop repeated across all 6 rooms (`Room1.gd`–`Room6.gd`).
     - Interactable sign/arch proximity plumbing hand-rolled in `Room3.gd`, `Room5.gd`, and `Room6.gd`, with **`Room5.gd:79` omitting `not event.is_echo()` and `Player.State.IDLE_RUN` guards** that `Room3.gd` and `Room6.gd` enforce.
   - *Disposition:* **Defer to Phase 2 prep** (extract shared `RoomBase` helpers / reusable `InteractableSign` & `PortalArch` scenes and centralize `MagicZap` cleanup in `WizardHat.dismiss()` before building Biomes 2–4). *Prevention:* Promote repeated room patterns to `RoomBase` or reusable scenes on the second occurrence.

4. **World-space room banners scroll off-screen in wide rooms**
   - *Source:* [deferred-work.md](deferred-work.md#L4), [`scenes/world/Room3.tscn:204`](../../scenes/world/Room3.tscn), [`scenes/world/Room6.tscn:279`](../../scenes/world/Room6.tscn).
   - *Evidence:* `HintRoot` and `BannerRoot` are world-space `Control` nodes (`x=48..432`) that scroll off the left edge of the `480px` viewport when Lily walks to the right half of `Room3` (`736px`) or `Room6` (`640px`).
   - *Disposition:* **Defer** (already tracked in `deferred-work.md`; move room banners into a shared `CanvasLayer` HUD in Phase 2).

### God-Class / Size Growth
5. **`Player.gd` is the only script over 250 lines (`434` lines) and will grow further in Phases 2–3**
   - *Source:* [`scripts/player/Player.gd`](../../scripts/player/Player.gd) (`434` lines; next largest `.gd` is `Room6.gd` at `243` lines).
   - *Evidence:* `Player.gd` currently owns all 5 states (`IDLE_RUN`, `JUMP`, `PUSH_PULL`, `DIZZY_POOF`, `DASH`), sprite-sheet frame tables, head/back socket bobbing, and push-pull raycasts. Healthy for Phase 1, but adding Pegasus Glide and Mermaid Swim in Phases 2–3 will push it into god-class territory.
   - *Disposition:* **Defer to Phase 2 prep** (split movement abilities or state handlers before adding Biome 2's Pegasus Glide).

### Process & Verification Patterns (Across Stories 1–4)
6. **No Git version control (`NO_VCS`) across Phase 1**
   - *Source:* `baseline_revision: 'NO_VCS'` in all 4 story plans.
   - *Evidence:* Without Git, builds and reviews had to snapshot full files instead of unified diffs, and `git_evidence.py` could not measure per-story churn or provide one-command rollback.
   - *Disposition:* **Fix now** (initialize Git in `c:/repos/yuval_game` with a clean `.gitignore` before Phase 2 starts).

7. **Recurring review bug classes caught across Stories 1–4**
   - *Source:* [Story 1 Plan](tickets/story-godot-foundation-hebrew-nikud-ui-and-room-1-dress-up-mirror-plan.md#L102-L165), [Story 2 Plan](tickets/story-star-blocks-rooms-2-4-and-wizard-hat-unicorn-rescue-boss-plan.md#L91-L178), [Story 4 Plan](tickets/story-optional-star-shrine-mastery-trial-and-earned-star-sparkle-t-plan.md#L78-L138).
   - *Evidence:* Three defect families recurred across multiple stories before being caught in review: (a) RTL prompts clipping past `camera_bounds` (`UnicornCage` in S2, `StarShrineArch` in S4); (b) tests teleporting `Player`/`StarBlock` past collision geometry instead of exercising real physics (caught by `verification-gap` in S1, S2, and S4); (c) missing `Player.State` / `input_enabled` guards during overlays and transitions.
   - *Disposition:* **Accept as-is** (all instances patched and tested). *Prevention:* Add a Phase 2 test-authoring rule: every spatial puzzle/barrier test must move the player/block through real physics frames, and every prompt must be asserted within `camera_bounds`.

---

## Behavior Verification

Ran all four headless Godot 4.7.2 integration suites end-to-end against the final Phase 1 tree (`2026-12-14`):

- `tests/smoke_test.gd` → **`SMOKE OK`** (exit 0) — Hebrew Nikud RTL UI, forgiving movement, Dress-Up Mirror live palette/socket/trail swaps, startup `trail_stars` lock.
- `tests/story2_test.gd` → **`STORY2 OK`** (exit 0) — Star Block push/pull, Reset Chime, Star/Moon Button persistence, Rooms 2–4, Wizard Hat zaps, Unicorn rescue.
- `tests/story3_test.gd` → **`STORY3 OK`** (exit 0) — Unicorn Dash, Room 4 Clue #1 + `CluePopup`, Room 5 Dash practice + puff-cloud catch + Fairy Arch loop-back, Room 2 cracked wall + Birthday Wreath chest, CC0 SFX + `CREDITS.md` scan.
- `tests/story4_test.gd` → **`STORY4 OK`** (exit 0) — Room 3 sealed Moon Gate physical block + post-banishment Shrine entry, Room 6 two-block drop-and-chime-recall puzzle (including real-physics `PUSH_PULL` under `LowCeilingTiles`, `MagicZap` blocked by `MoonWall1`, adjacent-block priority guard, and climbing over locked `StarBlockB` to `StarTrailChest`), and earned `trail_stars` live equip at Room 1's Mirror.

Manual playtest feedback during Story 4 also verified and polished Room 3 exit spacing, Room 6 plain dirt low ceiling, `MagicZap` vs. `MoonWall` blocking, Star Button rename + emblem, Birthday Wreath recolor + rename, split optional-challenge badge, smooth parallax scrolling, and Room 6 starry night sky.

---

## Previous-Retro Follow-Through

No previous epic retrospective exists (`epic-unicorn-vertical-slice` is the first epic in this project), so there were no prior action items to follow through on.

---

## Action Items

1. **[Remediation — Record Playtest Scorecard]** Fill in the 5-item checklist results and score from the age-7 playtest in [phase1-playtest-results.md](phase1-playtest-results.md) so `REQ-12` / `OKR-1` has an auditable record. *(Owner: Human)*
2. **[Process — Initialize Git Repo]** Initialize a local Git repository with a Godot 4 `.gitignore` (`.godot/`, exports, temp files) and make a Phase 1 baseline commit before starting Phase 2 so future `bmad-build` and `bmad-retrospective` runs have full diff/commit provenance. *(Owner: Human / Dev)*
3. **[Phase 2 Prep — Room & Boss Deduplication]** Before adding Biome 2 rooms, move `MagicZap` dismissal into `WizardHat.dismiss()`, add `RoomBase` helpers for RTL prompts/banners and floor rows, add `not event.is_echo()` + `IDLE_RUN` guard to `Room5.gd:79`, and move room banners into a shared `CanvasLayer` HUD (resolving [deferred-work.md](deferred-work.md)). *(Owner: Dev — Phase 2 Epic 1)*
4. **[Phase 2 Prep — `Player.gd` Modularization]** Extract ability/state logic from `scripts/player/Player.gd` (`434` lines) before adding Pegasus Glide and Mermaid Swim. *(Owner: Dev — Phase 2 Epic 1)*
5. **[Process — Real-Physics Test Convention]** In Phase 2 plans/tests, require real physics movement for barrier/corridor checks and bounds checks for world-space RTL prompts to stop recurring `verification-gap` findings. *(Owner: Dev / Reviewer)*

---

## Decision Records

- Core architectural decisions (`AD-1`–`AD-6`) are already recorded in [arch-epic-unicorn-vertical-slice.md](arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md).
- Product/scope decisions (3 mandatory creature-granted clues, deferring Memory Locket/World Map to Phase 2 Pause Menu, Room 5 Dash Practice + Fairy Arch loop, Room 6 optional Star Shrine) are recorded in [epic-unicorn-vertical-slice.md](epic-unicorn-vertical-slice.md#L83-L89).
- **Proposed ADR (optional, not yet written):** `adr-subpixel-parallax-canvas-items.md` — disabling `2d/snap/snap_2d_transforms_to_pixel` while keeping `window/stretch/mode="canvas_items"` and `Nearest` texture filtering (`project.godot:121`, `Player.tscn:63`) to eliminate `0.15×` parallax stair-stepping; overrides the integer-snap wording in `CREDITS.md:4`. Awaiting human approval if you want it written as a standalone ADR file.

---

## Acceptance Verdict

**`accepted`** *(criteria: declared; updated 2026-12-14 upon closure)*

- **Evidence:** All 4 stories (`1`–`4`) are `done` (`pending_tickets` is empty). Deterministic `tickets.py trace` reports `clean: true` across all 15 requirements (`REQ-01`–`REQ-15`), all 5 invariants (`INV-1`–`INV-5`), and `OKR-1`. All four headless Godot 4.7.2 integration test suites (`smoke_test`, `story2_test`, `story3_test`, `story4_test`) pass with zero failures.
- **Closure update (2026-12-14):** Action Item #1 is resolved—[phase1-playtest-results.md](phase1-playtest-results.md) now records the age-7 playtest at `5/5` unassisted + asked to keep playing (`PASSED — EXCELLENT` on `OKR-1`). Action Items #2–#5 and [deferred-work.md](deferred-work.md) are carried forward to Phase 2 (Crystal Caverns), and `epic-unicorn-vertical-slice` is closed (`status: done`).

---

## Open Questions

1. Would you like to fill in the observed 5-item scores in [phase1-playtest-results.md](phase1-playtest-results.md) now and close `epic-unicorn-vertical-slice` with Sofia (`bmad-agent-po`)?
2. Should we write the optional ADR (`adr-subpixel-parallax-canvas-items.md`) and initialize a local Git repository before planning Phase 2?
