---
type: epic
title: "Phase 3: Cloudy Peaks & the Mermaid"
okrs: ["OKR-1"]
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-5", "INV-6", "INV-7"]
sources: ["_bmad-output/project-roadmap.md", "_bmad-output/phase3-greybox-playtest-results.md"]
companions: ["_bmad-output/project-roadmap.md"]
after: []
refined: true
risk: high
---

# Phase 3: Cloudy Peaks & the Mermaid

## Description

Lily follows the wizard's hat from Room 1's cloud terrace over a steaming volcano: two rooms up, the summit, two rooms down, and the shore on the far side, all travelled right to left. Magma in the rock heats water, and the steam makes the clouds. Star Blocks plug natural leaks, and the rerouted steam becomes plumes she glides on. At the shore she blows the hat away in three updrafts and frees the Mermaid, who gives the third clue, the Song and a ride home. The Song wakes stone mushrooms that lead to optional rewards and open a way back on foot. An optional room combines steam with Star-Ride.

## Outcome

A 6–10-year-old crosses Cloudy Peaks unassisted, frees the Mermaid, fills the Memory Locket (3 of 3), and uses the Song before Phase 4 begins.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Phase 3 kid-playtest checklist pass rate | Phase 2 (`4/5`) | 4 of 5 items passed unassisted | 5 of 5 passed unassisted | 5 of 5 passed and the tester asks for the castle | Silent observation of a 6–10-year-old, recorded in `phase3-playtest-results.md` | S5 |

## Invariants

- **INV-1 — Combat-free safety:** The game shall exclude enemy hit points, player health bars, and Game Over screens across every room.
- **INV-2 — Five actions plus the map:** The game shall bind all gameplay to directional movement, five actions (jump, interact, dash, Reset Chime, sing), and the pause menu key.
- **INV-3 — Vocalized Hebrew RTL:** Every player-facing string shall render from a `TranslationServer` CSV key in vocalized Hebrew (`he`) with RTL layout, except the English OS window title.
- **INV-4 — Softlock-free kinematic blocks:** Every room and kinematic `StarBlock` shall preserve an open exit or reset path whenever Lily presses Reset Chime.
- **INV-5 — Unified pixel-art attribution:** Every visual and audio asset shall match the `16x16` pixel-art style scale and appear in `CREDITS.md`.
- **INV-6 — Gates hold against every ability:** IF Lily has not solved a gate's puzzle, THEN no combination of double jump, glide and dash shall get her past it.
- **INV-7 — One-time scenes survive quitting:** IF the player quits during a one-time scene, THEN the scene shall play again on the next visit.

## Requirements

- **REQ-01 — Dash leaves `ז`:** The dash action shall answer only to `ל` and its current gamepad button.
- **REQ-02 — Dash prompts:** Every dash prompt shall name `ל` as the only dash key.
- **REQ-03 — Way into Cloudy Peaks:** WHEN Lily leaves Room 1's Cloudy Peaks terrace through its new exit, she shall arrive in Peaks 1.
- **REQ-04 — Steam lifts a glide:** WHILE Lily glides inside an open vent's plume, the steam shall carry her up to the plume's top.
- **REQ-05 — Steam gives the second jump back:** WHEN Lily falls inside a plume, the steam shall restore her second jump.
- **REQ-06 — Teaching gap:** Peaks 1's first gap shall be crossable only by gliding in steam from vents that already work.
- **REQ-07 — Puff clouds instead of a floor:** IF Lily falls into the teaching gap, THEN the puff clouds shall make her dizzy and return her to the start ledge.
- **REQ-08 — Plugging a leak:** WHILE a `StarBlock` covers a leak, the vent on the same pipe shall blow a taller plume.
- **REQ-09 — Reset reopens the leak:** WHEN Reset Chime returns a plugging `StarBlock`, the leak shall reopen.
- **REQ-10 — Sleeping bird:** WHEN the first leak in Peaks 1 is plugged, the bird asleep on its vent shall rise with the plume.
- **REQ-11 — Cracked rock lids:** WHEN Lily dashes into the cracked rock blocking a vent, the rock shall break for good and free the steam.
- **REQ-12 — Warm volcano look:** Every Cloudy Peaks room before the shore shall show pink rock, soft steam puffs and glowing magma that Lily cannot reach.
- **REQ-13 — Peaks on the map:** WHEN Lily first enters a Cloudy Peaks room, the pause menu's map shall show it in the Cloudy Peaks colour.
- **REQ-14 — Two rooms up:** The main path shall climb from Peaks 1 through Peaks 2 to the summit.
- **REQ-15 — Star-Ride stays optional:** The main path shall never require Star-Ride.
- **REQ-16 — Summit view:** The summit room, Peaks 3, shall show the sea and the castle in its background.
- **REQ-17 — Two rooms down:** The main path shall glide down from the summit through Peaks 4 and Peaks 5 to the shore.
- **REQ-18 — Sea is background:** The sea shall be background only, with no water Lily can enter.
- **REQ-19 — Hat waits at the shore:** The wizard's hat shall appear in Cloudy Peaks only in the shore room, Peaks 6.
- **REQ-20 — Hat conjures the sharks:** WHEN Lily first enters the shore, a camera pan shall show the hat conjuring three magic sharks around the Mermaid.
- **REQ-21 — Each updraft weakens the hat:** WHEN Lily causes the first or second updraft, the updraft shall blow the hat back, weakening it until one shark disappears.
- **REQ-22 — Third updraft wins:** WHEN Lily causes the third updraft, the updraft shall blow the hat into the castle, leaving no sharks.
- **REQ-23 — Leaping sharks:** WHILE the hat is at the shore, each remaining shark shall leap at the Mermaid and fall back into the sea.
- **REQ-27 — Mermaid rescue and Clue #3:** WHEN the hat is gone, the Mermaid shall thank Lily and give Clue #3, Mom's Star Hair Bow.
- **REQ-28 — Ride to Room 1:** WHEN Lily accepts the freed Mermaid's offer, the Mermaid shall carry her to Room 1's Lakeshore Flower Pier.
- **REQ-29 — Mermaid at the pier:** WHEN Lily has taken the ride, the Mermaid shall stay at Room 1's Lakeshore Flower Pier from then on.
- **REQ-30 — The Song is granted:** WHEN the rescue talk reaches its gift page, the Mermaid shall grant the Song and name its key, `ז`.
- **REQ-31 — Singing:** WHEN the player presses `ז` or the right shoulder button while Lily stands still on the ground, Lily shall sing.
- **REQ-32 — The Song wakes stone for good:** WHEN Lily sings within range of a petrified thing, it shall wake and stay awake for good.
- **REQ-33 — Stone is background:** WHILE a mushroom is stone, it shall have no collision, prompt or map mark.
- **REQ-34 — Bouncy mushrooms:** WHEN Lily lands on an awake mushroom, it shall bounce her into the air.
- **REQ-35 — Where mushrooms stand:** Stone mushrooms shall stand one on the shore, two in Crystal Caverns and two more on the peak, besides those on the way back.
- **REQ-36 — A bounce opens a new place:** Each of those five mushrooms shall lead to an optional reward that double jump, glide and dash cannot reach without its bounce.
- **REQ-37 — Mastery room:** An optional mastery room shall need a half gust and a Star-Ride that reopens a plugged leak.
- **REQ-38 — Mastery room is optional:** WHEN Lily uses the mastery room's return archway, she shall go back to the room she came from.
- **REQ-39 — Cloud trail:** WHEN Lily finishes the mastery room, she shall unlock a trail of small clouds in various colours.
- **REQ-40 (OKR-1) — Phase 3 kid playtest:** WHEN the Phase 3 build is complete, a playtest with a 6–10-year-old shall record all five checklist results.
- **REQ-41 — Right to left:** Lily shall enter each main-path Cloudy Peaks room on its right side and head left toward the shore.
- **REQ-42 — Cloud platforms:** Some platforms in the Cloudy Peaks rooms shall be clouds floating over the mountainside.
- **REQ-43 — Way back on foot:** WHEN Lily has the Song, stone mushrooms shall let her return from the shore to Room 1 past unsolved puzzles.
- **REQ-44 — Shore updrafts:** Each of the three shore updrafts shall start when Lily dashes through a cracked rock blocking its vent.
- **REQ-45 — Mermaid shows the Song:** WHEN the Mermaid grants the Song, she shall sing it herself and wake the shore mushroom.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** | Climb into Cloudy Peaks: steam, leaks, and the first two rooms | REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06, REQ-07, REQ-08, REQ-09, REQ-10, REQ-11, REQ-12, REQ-13, REQ-14, REQ-15, REQ-41, REQ-42 | INV-1, INV-2, INV-3, INV-4, INV-5, INV-6 | — |
| **S2** | The summit and the glide down to the sea | REQ-12, REQ-13, REQ-15, REQ-16, REQ-17, REQ-18, REQ-41, REQ-42 | INV-1, INV-2, INV-3, INV-4, INV-5, INV-6, INV-7 | — |
| **S3** | The shore boss: the hat, three magic sharks, and the Mermaid | REQ-13, REQ-18, REQ-19, REQ-20, REQ-21, REQ-22, REQ-23, REQ-27, REQ-28, REQ-29, REQ-41, REQ-44 | INV-1, INV-2, INV-3, INV-4, INV-5, INV-6, INV-7 | — |
| **S4** | The Mermaid's Song and the stone mushrooms | REQ-30, REQ-31, REQ-32, REQ-33, REQ-34, REQ-35, REQ-36, REQ-43, REQ-45 | INV-1, INV-2, INV-3, INV-4, INV-5, INV-6, INV-7 | — |
| **S5** | Steam mastery room, cloud trail, and the Phase 3 kid playtest | REQ-37, REQ-38, REQ-39, REQ-40 | INV-1, INV-2, INV-3, INV-4, INV-5, INV-6 | OKR-1 |

## Done when

- From Room 1's terrace, a player crosses all six rooms to the shore with steam, leaks, clouds and cracked rocks, never needing Star-Ride and never getting stuck (`REQ-01`–`REQ-18`, `REQ-41`, `REQ-42`, `INV-4`, `INV-6`).
- Three updrafts visibly weaken the hat, remove the sharks one by one, and free the Mermaid, who gives Clue #3 and a ride to Room 1 (`REQ-19`–`REQ-29`, `REQ-44`, `INV-1`).
- The Song wakes stone mushrooms for good: five lead to rewards nothing else reaches, and the rest let Lily walk back to Room 1 without re-solving puzzles (`REQ-30`–`REQ-36`, `REQ-43`, `REQ-45`).
- The optional mastery room needs Star-Ride and unlocks the cloud trail (`REQ-37`–`REQ-39`).
- A 6–10-year-old's playtest reaches at least the Passable band (4 of 5) on `OKR-1`, recorded in `phase3-playtest-results.md` (`REQ-40`).

## Boundaries

- Non-goal: the Treasure Compass (cut; the Song replaces it), swimming, or any water code.
- Non-goal: the ferry to the castle, castle rooms, petrified Star Blocks and mirrors, and the Hall of Statues (Phase 4).
- Non-goal: stone mushrooms in Sunlit Glade.
- Non-goal: half gusts and Star-Ride on the main path.

## References

- roadmap — _bmad-output/project-roadmap.md, section Phase 3: Biome 3
- playtest — _bmad-output/phase3-greybox-playtest-results.md, sections Decisions and Changes made after the playtest
- retrospective — _bmad-output/epic-crystal-caverns/epic-crystal-caverns-retrospective.md, section Action items

## Notes

- Decision (2026-12-31): One shared-code lane, `1 -> 2 -> 3 -> 4 -> 5`. Story 1 comes first because it proves the steam rules every later room uses. The mastery room and playtest come last, so the child plays the finished build.
- Decision (2026-12-31): The setting is a volcano, because a child can guess why it blows steam. A mountain full of wind pipes was rejected as hard to explain.
- Decision (2026-12-31): Leaks are natural cracks. The hat did not make them and appears only at the shore.
- Decision (2026-12-31): Star Blocks lock only on a button, never in a leak. `ר` brings blocks back and nothing returns by itself; if a leak reopens, the player solves the room again, except on the way back, where mushrooms bypass it.
- Decision (2026-12-31): Star-Ride is too obscure for the main path (playtest with a 7-year-old), so only optional puzzles use it.
- Decision (2026-12-31): No tail-slap in the shore fight. The player must be able to see that the hat conjures the sharks and that weakening it makes them disappear.
- Decision (2026-12-31): Woken things stay awake for good, one rule everywhere. Mushrooms, because stone does not bounce and mushrooms do.
- Decision (2026-12-31): What a dash breaks stays broken, whatever `ר`, leaving or loading does.
- Decision (2026-12-31): `REQ-24`–`REQ-26` (shark touch, block shield, finished gusts) were dropped before approval; their numbers are not reused.
- Decision (2026-12-31): `ל` dashes, because it is away from both button groups; `ז` sings, because Lily sings standing still.
- Decision (2026-12-25, Phase 2 retrospective item 10): Each new puzzle room is agreed with the user as a sketch or greybox before its full plan, so Stories 1–4 pause at the plan (`plan_checkpoint`). Review depth follows the ticket's risk.
- Decision (2026-12-31): `INV-2` changes from "five buttons" to "five actions plus the map", because the Song is a new action.
- Decision (2026-12-31): No separate product, UX or architecture document, as in Phase 2; the roadmap, the greybox and these tickets settle enough.
- Decision (2026-12-31): Hebrew wording for new lines is drafted in each story's plan and approved by the user before it is built.
