---
epic: epic-crystal-caverns
date: 2026-12-25
verdict: accepted-with-open-items
criteria: declared
headless: false
---

# Retrospective: Phase 2 — Crystal Caverns & Pink-Cloud Canopy (`epic-crystal-caverns`)

## Epic summary

Reviewed at `e01b3e5`, over `4ede560..HEAD` (67 commits, no merges, 171 files). The user asked for even coverage, with extra depth on code health for Phase 3.

- **Tickets:** 12 of 12 are `done`. None is still at `built`, and `pending_tickets` is empty.
- **Trace (`tickets.py trace`):** clean. 35 requirements are declared (`REQ-01`–`REQ-36`; `REQ-20` was dropped) and none is uncovered. `INV-1`–`INV-6` are declared. `OKR-1` maps to Story 4. No plan link is missing.
- **OKR-1:** 4 of 5, the Passable band ([playtest results](phase2-playtest-results.md)).

| Work, in build order | Range | Code +/- | Tests +/- |
| :--- | :--- | :--- | :--- |
| S1 Saves, pause menu, HUD, Room 4 pan | `4ede560..0d4d2eb` | +1944/-242 | +542/-10 |
| S2 Light beams, mirrors, Caverns 1–3 | `0d4d2eb..aa0dce9` | +2119/-450 | +1016/-91 |
| S3 Pegasus boss, flight, canopy | `aa0dce9..0376fa7` | +1468/-14 | +636 |
| Direct: Pegasus platform and feeding | `0376fa7..9cd1443` | +145/-1 | +27 |
| Direct: open glade doorways | `9cd1443..c2c2aab` | +52/-38 | +11/-2 |
| No plan: two room changes, three refactors | `c2c2aab..e418083` | +698/-675 | +3/-3 |
| S5 Readable light objects | `a24bd19..cc5c6b1` | +257/-38 | +220 |
| S6 Ceiling sunbeams, tutorial signs | `cc5c6b1..022d922` | +65/-9 | +228/-2 |
| S7 Storm clouds, longer pans | `022d922..c7b2aaa` | +214/-30 | +257/-11 |
| S8 Glade sky lane | `c7b2aaa..66167ca` | +290/-96 | +491/-28 |
| S4 Prism Vault and playtest gate | `66167ca..e69469e` | +1493/-539 | +1396/-465 |
| S9 After the Pegasus fight | `e69469e..805d71f` | +808/-70 | +478/-33 |
| S10 Pegasus speaks | `805d71f..cfaec47` | +5/-3 | +31/-10 |
| S11 The player is never named | `cfaec47..8ae7308` | +33/-33 | +54/-38 |
| S12 Playtest text fixes | `8ae7308..90c020e` | +15/-3 | +32/-1 |
| Direct: arches and Unicorn intro | `90c020e..b424133` | +29/-41 | +40/-5 |
| Direct: sky chest clouds | `b424133..HEAD` | +8/-5 | +41/-4 |

**Range caveats.** End commits are inferred. Story 5's recorded baseline, `c9f2a78`, is not an ancestor of HEAD. `a24bd19` has the same subject and was used in its place.

**Evidence used:** the epic, 12 ticket plans, 4 direct plans, the architecture companion, the playtest record, the Phase 1 retrospective, git history, the main changed game scripts, and fresh runs of all eight suites.

**Evidence not used, or only searched:** test files, scenes and story files were searched, not read in full. About ten session logs exist and were not analyzed. The three review lenses (adversarial, edge case, verification gap) ran inline in one context, not as independent reviewers.

## Findings

### Behavior and edge cases

**F1 — Quitting during a boss intro loses it for good.** *Fix now.*
- `BossRoom` marks the intro as seen before the camera pan starts ([BossRoom.gd:46-48](../../scripts/world/BossRoom.gd)). `World.load_room` then autosaves straight after room entry ([World.gd:131-135](../../scripts/world/World.gd)).
- Reproduced in a headless probe for Room 4 and Cavern 4: enter, reload the autosave during the pan, and neither pan nor dialogue plays again.
- The impact grew in this epic. `b424133` removed the plea bubble that stayed over the Unicorn's cage, so the plea now exists only in the intro. Cavern 4's intro is where Pegasus asks the player to light the crystals.
- The one-time tutorials and Room 1's intro set their flags in the same order ([Room2.gd:29-32](../../scripts/world/Room2.gd), [Cavern1.gd:26-29](../../scripts/world/Cavern1.gd), [Room1.gd:87-90](../../scripts/world/Room1.gd)). This was read, not reproduced. The two tutorials can be re-read on signs.
- *Prevention:* state in each one-time-scene requirement what happens if the player quits before it ends.

**F2 — The save folder depends on the game's name, and old saves are no longer copied.** *Accept; record the decision.*
- `project.godot:8` sets `config/name`, which names the `user://` folder. Story 11 renamed the game and `66c1a6a` removed the save copy at the user's request, because this computer's saves were already moved.
- `REQ-33-F3` therefore holds on this computer only. A copy played elsewhere under the old name would show no saves, but the user confirmed on 2026-12-25 that there is none.
- *Prevention:* a [decision record](../../docs/decisions/adr-game-name-sets-save-folder.md), so that a later rename does not hide saves by surprise.

### Architecture delta

**F3 — The shared structure improved.** *Accept (positive).* `RoomHud`, `TileKit` (`ffd80b0`), `BossRoom` (`e418083`), `Signpost` (`7f6b5f1`) and `PlayerFlight` were extracted. `Room4` and `Cavern4` now share one rescue flow, which a Mermaid boss can reuse.

**F4 — `Player.gd` grew again.** *Fix before Phase 3 adds swimming.* It went from 425 to 544 lines, although flight was extracted. Movement, push/pull, dash, wedge tracking and mirror detection share one file ([Player.gd:263-540](../../scripts/player/Player.gd)). *Prevention:* make the extraction the first ticket of the epic that needs it, not a carried-over note.

**F5 — Clue data lives in two tables.** *Defer to the Phase 3 ticket that adds the third clue.* The locket already lists `clue_star_bow` without a picture ([PauseMenu.gd:21-25](../../scripts/ui/PauseMenu.gd)). The popup table has no entry for it ([CluePopup.gd:8-19](../../scripts/ui/CluePopup.gd)) and would show the raw ID as its title. `SLOT_TITLE_KEYS` is also duplicated, in `PauseMenu.gd:28` and `TitleOverlay.gd:9`.

### Duplication map

**F6 — "Stand here and press `ק`" is written by hand in at least 12 scripts.** *Fix now, before new Phase 3 rooms.*
- Each copy repeats the enter/exit tracking, prompt visibility, state check and key handling: `Room1`, `Room3`, `Room5`, `Room6`, `Cavern3`, `Cavern6`, `Signpost`, `PegasusAltar`, `UnicornCage`, `CloudPegasus`, `DressUpMirror` and `TreasureChest`. `RoomExit` has a variant.
- The copies have drifted. Some check for the pause menu and some do not; some check that the player is still valid and some do not. No bug was found from this, because opening the pause menu also disables input.
- `Room6` still builds its own sign although `Signpost` now exists ([Room6.gd:92-96](../../scripts/world/Room6.gd)).

**F7 — Creature feeding exists three times.** *Fix with F6.* `UnicornCage.gd:55`, `PegasusAltar.gd:75` and `CloudPegasus.gd:103`. The comment in [CloudPegasus.gd:5-6](../../scripts/objects/CloudPegasus.gd) justifies the copy with "two users", but there are three. The Mermaid would be the fourth.

**F8 — Boss hazards are near-copies.** *Defer until a third boss needs them.* `MagicZap` and `GroundRipple` share 43 distinct lines, including the whole movement step. `WizardHat` and `CavernStormHat` repeat the same cooldown and wind-up cycle.

*Prevention for F6–F8:* plans should name an existing copy and extract on the third use.

### Tests and verification gaps

**F9 — Quitting partway through a scene has no test.** *Fix with F1.* [phase2_story1_test.gd:300](../../tests/phase2_story1_test.gd) checks that the Room 4 pan marks the intro seen, and line 348 that a repeat entry skips it. Neither covers a reload before the plea, so the suites pass with F1 present.

**F10 — Test files are large and share no helpers.** *Fix now, before Phase 3 adds suites.* The eight suites total 6,827 lines and `phase2_story3_test.gd` alone has 1,914. `_check` is defined in all eight, `_action_event` in six, and `_run_checks`, `_run_all` and `_has_rigid_body` in five each. No repository script or CI workflow for running all the suites was found.

**F11 — Passing suites hid invisible hazards.** *Accept; fixed in Story 3.* The [Story 3 review](tickets/story-pegasus-3-beam-boss-double-jump-and-glide-and-pink-cloud-gla-plan.md) found two high-severity cases where polygon data collapsed, so spotlights and ripples could not be seen. The ripple now has a shape check (`phase2_story3_test.gd:319`). *Prevention:* new visuals need a shape or screenshot check, not only `.visible`.

**F12 — World prompts kept overlapping things or leaving the view.** *Accept the fixed cases; add a general check.* Story 2 found a prompt outside the camera bounds, and Story 9 found one covering Pegasus. Checks were added room by room. *Prevention:* one test that loads every room and checks every prompt.

### Specification against the build

**F13 — `ר` can work in mid-air, which `REQ-04` forbids.** *Reconcile the spec.* `2b5a443` lets `ר` work when the player is stuck off the floor and motionless for 0.25 seconds ([RoomBase.gd:253](../../scripts/world/RoomBase.gd), [Player.gd:516](../../scripts/player/Player.gd)). It protects `INV-4` and is tested (`phase2_story4_test.gd:593`). `REQ-04`, `AD-8` and the success criteria still say grounded only, and no document cites the commit.

**F14 — Several requirement lines describe replaced behavior.** *Reconcile the spec.* Later Notes hold the correct text, but the lines themselves were not updated:
- `REQ-28` and the S9 row still open the victory scene with a narrator; Story 10 made Pegasus the speaker.
- `INV-3` does not state its one exception, the English window title.
- Story 11's Tech note names `use_custom_user_dir`, which was not built.
- The architecture companion describes `secondary_badge_key`, which is not in the code.

**F15 — Story 4's approved plan does not describe the vault.** *Accept.* The user redesigned it six times after the first build, all on 2026-12-22. The change log and the header of [Cavern6.gd](../../scripts/world/Cavern6.gd) are accurate; the approved grid is not. *Prevention:* agree a puzzle room as a sketch or greybox before writing its full plan and tests.

### Process

**F16 — Small direct changes left a thin trail.** *Fix now.* Four direct plans still say `status: built`, have no ticket and do not appear in the ticket tree. At least seven gameplay commits are not cited in any BMad document: `f0075c8`, `7f3d86c`, `9797d98`, `d711140`, `3307fa8`, `44be67a` and `2b5a443` (F13).

**F17 — Every plan pinned a quick review, including the medium-risk ones.** *Accept; change the default.* Stories 2, 3 and 8 are medium risk. Story 5 is medium in its ticket but low in its plan. Quick reviews did find serious defects (F11), but nobody chose the lighter depth for a stated reason.

**F18 — The playtest found a problem that no requirement covered.** *Fix now: retest.* The tester never learned that the pause menu exists. Story 12 added a hint to the clue popups, but the first popup comes only after the Unicorn rescue. Story 12, `b424133` and `96a1bcd` came after the tested build (`6a02305`), and no child has tried them on record. *Prevention:* a requirement for each new screen should say how the player learns it is there.

**F19 — A stray npm dependency is tracked.** *Fix now.* `package.json` lists a package called `git`. No use of it was found in the project's own JavaScript. It dates from the baseline commit `3be59f9`, before this epic.

## Behavior verification

- **All eight headless suites pass at `e01b3e5`** (Godot 4.7.2). They cover saves, light circuits, both bosses, flight and the vault, and include real-physics movement. The four warnings in `phase2_story1_test` come from its deliberate corrupt-save checks. The run left the working tree unchanged.
- **Extra probe:** boss intro interrupted by a reload. It fails, as described in F1. The probe kept its saves outside the project and did not touch real save files.
- **Not exercised:** no windowed play-through was done in this review, so look, sound, text fit and feel were not checked. The latest recorded play by a child is of build `6a02305`.

## Previous-retro follow-through

From the [Phase 1 retrospective](../epic-unicorn-vertical-slice/epic-unicorn-vertical-slice-retrospective.md):

| # | Item | Owner | Landed? | Evidence |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Record the playtest scorecard | Human | Yes | Phase 1 closure note: 5/5 recorded |
| 2 | Initialize the Git repository | Human / Dev | Yes | `3be59f9` |
| 3 | Room and boss deduplication | Dev | Yes | `WizardHat.gd:115`, `Loc.configure_world_prompt`, `TileKit` (`ffd80b0`), `RoomHud` (`c6f5b70`), `Room5.gd:143,164` |
| 4 | `Player.gd` modularization | Dev | Partly | Flight was extracted, but the file grew (F4) |
| 5 | Real-physics test convention | Dev / Reviewer | Mostly | Real input and physics in the Story 2, 3 and 4 suites; prompt checks are per room (F12) |

## Action items

All are proposals. This review changed no code, ticket or status.

1. **Keep boss intros until they finish (F1, F9).** Mark an intro as seen when its dialogue closes, or replay it when a save was made mid-intro. Check Room 1's intro and the two tutorials too. Add a reload-during-intro test. *(Owner: Dev)*
2. **Extract one interaction component (F6, F7).** Move the "stand near and press `ק`" code and creature feeding into shared pieces before Phase 3 adds rooms or creatures. Move Room 6's sign to `Signpost`. *(Owner: Dev)*
3. **Split `Player.gd` before adding swimming (F4).** Extract dash and push/pull, with the existing suites as the safety net. *(Owner: Dev)*
4. **Add shared test helpers and one command for all suites (F10).** *(Owner: Dev)*
5. **Add one all-rooms prompt check (F12).** Load every room and check that prompts stay in bounds and clear of each other. *(Owner: Dev)*
6. **Retest with a child on the current build (F18).** Watch whether the player finds the pause menu, and whether the `ר` banner helps in Cavern 6. *(Owner: Human)*
7. **Reconcile the spec (F13, F14).** Update `REQ-04`, `AD-8`, `REQ-28`, the S9 row, `INV-3`, Story 11's Tech note and `secondary_badge_key`. *(Owner: Human, through Sofia)*
8. **Close the paper trail (F16).** Settle the four plans still at `built`, and record the uncited commits in the epic Notes. *(Owner: Human, through Sofia)*
9. **Remove the unused `git` npm package (F19)** after confirming nothing needs it. *(Owner: Dev)*
10. **Update the Phase 3 working rules (F1, F11, F15, F17, F18).** *(Owner: Human / Dev)*
    - Choose review depth from the ticket's risk, and give a reason when a medium-risk ticket gets a quick review.
    - Greybox puzzle rooms before writing their full plan.
    - Check the shape of new visuals.
    - Say how players discover each new screen, and what happens if they quit during a one-time scene.

Deferred without an action item: F5 (merge the clue tables with the third clue) and F8 (share hazard code with a third boss).

## Follow-up (2026-12-27)

- **Done:** items 1 (`1a42c90`), 2 (`da0bf83`), 3 (`ecab40d`), 4 (`32c990e`), 5 (`b740520`), 7, 8 and 9 (`7a67d33`).
- **Open, human:** item 6 (retest with a child) and item 10 (Phase 3 working rules).
- **Correction to F4 and item 3:** Phase 3 has no swimming; the roadmap rules it out. The split still helps, because Phase 3 adds updrafts and bouncy clouds.
- **F1:** Room 1's intro and both tutorials did have the same defect. `tests/one_time_scenes_test.gd` now covers all five scenes.

## Decision records

`AD-7`–`AD-11` already record this epic's main architecture decisions. Two more decisions passed the test. The user approved both on 2026-12-25, and both are written:

1. **[adr-game-name-sets-save-folder.md](../../docs/decisions/adr-game-name-sets-save-folder.md)** — the game's name fixes where saves live, and saves from the old name are not copied. Sources: the Story 11 plan and its follow-up, `6c64a71`, `66c1a6a`, `REQ-33`.
2. **[adr-subpixel-parallax-canvas-items.md](../../docs/decisions/adr-subpixel-parallax-canvas-items.md)** — carried over from Phase 1. Pixel snapping of transforms stays off (`project.godot:124`) for smooth parallax, although `CREDITS.md:4` asks for integer pixel density. Sources: `3be59f9` and the Phase 1 retrospective.

## Acceptance verdict

**`accepted-with-open-items`** (criteria: declared). The user accepted this verdict on 2026-12-25.

- **For acceptance:** every ticket is done, the trace is clean, all eight suites pass, and the playtest reached the declared passing band.
- **Open:** F1 is a real defect, but it needs a quit during a short scene, does not block progress and has a contained fix. The spec corrections, the retest and the Phase 3 code preparation also remain.
- **Not blocking:** `REQ-04` differs from the build only in a tested rescue for a stuck player.

## Open questions

1. Is a retest by a child needed before this epic closes, or can it be part of Phase 3?
2. Who observed the 2026-12-25 playtest? The Observer field is blank.
