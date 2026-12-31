---
id: 3
type: story
title: "The shore boss: the hat, three magic sharks, and the Mermaid"
parent: epic-cloudy-peaks
covers: [REQ-13, REQ-18, REQ-19, REQ-20, REQ-21, REQ-22, REQ-23, REQ-27, REQ-28, REQ-29, REQ-41, REQ-44]
okrs: []
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5, INV-6, INV-7]
context: [_bmad-output/project-roadmap.md, _bmad-output/phase3-greybox-playtest-results.md]
after: [2]
refined: true
hitl: false
risk: high
---

# The shore boss: the hat, three magic sharks, and the Mermaid

## Description

On the shore the wizard's hat torments the Mermaid with three sharks it conjures. Lily, safe on dry land, dashes through three trembling rocks to cause updrafts that weaken the hat until it blows into the castle, then receives Clue #3 and a ride home to Room 1.

## Requirements

- **REQ-13 — Peaks on the map:** WHEN Lily first enters a Cloudy Peaks room, the pause menu's map shall show it in the Cloudy Peaks colour.
- **REQ-18 — Sea is background:** The sea shall be background only, with no water Lily can enter.
- **REQ-19 — Hat waits at the shore:** The wizard's hat shall appear in Cloudy Peaks only in the shore room, Peaks 6.
- **REQ-20 — Hat conjures the sharks:** WHEN Lily first enters the shore, a camera pan shall show the hat conjuring three magic sharks around the Mermaid.
- **REQ-20-F1 — Intro interrupted:** IF the player quits before the shore intro ends, THEN the intro shall play again on the next visit.
- **REQ-21 — Each updraft weakens the hat:** WHEN Lily causes the first or second updraft, the updraft shall blow the hat back, weakening it until one shark disappears.
- **REQ-21-F1 — Cause and effect:** WHEN an updraft weakens the hat, a camera pan shall show the hat shrink before the shark fades.
- **REQ-22 — Third updraft wins:** WHEN Lily causes the third updraft, the updraft shall blow the hat into the castle, leaving no sharks.
- **REQ-22-F1 — Fight interrupted:** WHEN Lily returns to an unfinished fight, the shore shall keep its broken rocks broken and its vanished sharks gone.
- **REQ-23 — Leaping sharks:** WHILE the hat is at the shore, each remaining shark shall leap at the Mermaid and fall back into the sea.
- **REQ-23-F1 — Lily is safe:** The sharks shall never leap at Lily or reach the land she stands on.
- **REQ-23-F2 — Mermaid unhurt:** The leaping sharks shall splash and frighten the Mermaid but never hurt her.
- **REQ-27 — Mermaid rescue and Clue #3:** WHEN the hat is gone, the Mermaid shall thank Lily and give Clue #3, Mom's Star Hair Bow.
- **REQ-27-F1 — Clue in locket and popup:** WHEN Lily receives Clue #3, the popup and the Memory Locket shall show the star bow's picture, title and text.
- **REQ-27-F2 — Clue line:** The Mermaid's clue line shall say the player reminds her of a woman she once saw wearing a star hair bow.
- **REQ-27-F3 — Rescue interrupted:** IF the player quits after the third updraft but before the rescue talk ends, THEN the talk shall play again.
- **REQ-28 — Ride to Room 1:** WHEN Lily accepts the freed Mermaid's offer, the Mermaid shall carry her to Room 1's Lakeshore Flower Pier.
- **REQ-28-F1 — Ride declined:** IF Lily declines the ride, THEN she shall stay at the shore with the offer still open.
- **REQ-29 — Mermaid at the pier:** WHEN Lily has taken the ride, the Mermaid shall stay at Room 1's Lakeshore Flower Pier from then on.
- **REQ-41 — Right to left:** Lily shall enter each main-path Cloudy Peaks room on its right side and head left toward the shore.
- **REQ-44 — Shore updrafts:** Each of the three shore updrafts shall start when Lily dashes through a cracked rock blocking its vent.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five actions plus the map), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution), `INV-6` (Gates hold against every ability), `INV-7` (One-time scenes survive quitting).
- Must not include: a tail-slap, any way to hurt a shark, any danger to Lily from the sharks, or a trip to the castle (Phase 4).
- Must not change: the Unicorn and Pegasus fights.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-19 | Search every Cloudy Peaks room for the hat | It is only in Peaks 6 | Headless test |
| REQ-20, REQ-20-F1, REQ-27-F3, INV-7 | Enter for the first time; reload during the intro; reload during the rescue talk | Each scene plays again until it has ended once | Headless test |
| REQ-21, REQ-21-F1, REQ-22 | Cause the three updrafts with real inputs | Three sharks, then two, one and none; the hat shrinks each time and ends in the castle | Headless test + screenshots |
| REQ-22-F1 | Leave after one updraft and return; quit after two and reload | Two sharks remain, then one; the broken rocks stay broken | Headless test |
| REQ-23, REQ-23-F1, REQ-23-F2, INV-1 | Watch several leaps with Lily on every ledge | The sharks leap only at the Mermaid, never touch Lily, and hurt nobody | Headless test + screenshots |
| REQ-44, INV-4 | Dash through each rock; press `ר` after each updraft, on and off a block | Each rock starts one updraft that keeps blowing; the block comes home, and the fight can still be won | Headless test with real inputs |
| INV-6 | Try to cause an updraft or reach the Mermaid without the puzzle | Not possible | Headless test with real inputs |
| REQ-27, REQ-27-F1, REQ-27-F2 | Finish the fight, read the popup, open the locket | 3 of 3 with the star bow picture, title and text; no raw key names | Headless test + screenshot |
| REQ-28, REQ-28-F1, REQ-29 | Decline the ride, then accept it; reload the save | Offer stays open; the ride lands at the pier, where the Mermaid stays after a reload | Headless test |
| REQ-13, REQ-18, REQ-41 | Enter, open the map, look at the shore | Lily enters on the right; Peaks 6 on the map; the sea cannot be entered | Headless test + screenshot |

Verify: Lily enters the shore, watches the hat conjure three sharks, causes three updrafts that each remove a shark, sees the hat fly into the castle, reads the Mermaid's memory of Mom's star bow, finds the locket at 3 of 3, and rides to Room 1's pier.

## References

- parent — _bmad-output/epic-cloudy-peaks/epic-cloudy-peaks.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, section Phase 3: Biome 3
- playtest — _bmad-output/phase3-greybox-playtest-results.md, sections Decisions and Changes made after the playtest

## Notes

- Decision (2026-12-31): High risk, so one check goes beyond the table: the user plays a greybox of the arena before the full build.
- Decision (2026-12-25, Phase 2 retrospective F5): this story merges the two clue tables, because it adds the third clue.
- Decision (2026-12-31): sharks leap at the Mermaid, never at Lily, who is always on dry land. The shore therefore has no boss hazards, so the F8 code sharing stays deferred.
- Decision (2026-12-31): finished updrafts need no special rule. Each starts by dashing through a rock, and `ר` never brings back what a dash broke.
- Decision (2026-12-31): progress in the fight is kept when Lily leaves, for the same reason: broken rocks stay broken.
- Decision (2026-12-31): the ride goes one way, to Room 1. From Story 4 on, Lily can also walk back using the mushrooms.
- Open question: how do the blocks and leaks lead Lily to each of the three rocks? Settled with the user on the greybox, before the full plan.
