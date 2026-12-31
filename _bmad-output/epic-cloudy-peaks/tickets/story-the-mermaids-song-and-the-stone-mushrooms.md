---
id: 4
type: story
title: "The Mermaid's Song and the stone mushrooms"
parent: epic-cloudy-peaks
covers: [REQ-30, REQ-31, REQ-32, REQ-33, REQ-34, REQ-35, REQ-36, REQ-43, REQ-45]
okrs: []
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5, INV-6, INV-7]
context: [_bmad-output/project-roadmap.md, _bmad-output/phase3-greybox-playtest-results.md]
after: [3]
refined: true
hitl: false
risk: medium
---

# The Mermaid's Song and the stone mushrooms

## Description

The Mermaid gives Lily a Song that wakes petrified things for good, and shows it by waking the shore mushroom. Mushrooms that looked like background turn out to be stone, wake bouncy, and lead to places nothing else can reach. Others open a way back from the shore to Room 1.

## Requirements

- **REQ-30 — The Song is granted:** WHEN the rescue talk reaches its gift page, the Mermaid shall grant the Song and name its key, `ז`.
- **REQ-30-F1 — Older saves:** IF a save already has the Mermaid free but no Song, THEN talking to her shall grant it.
- **REQ-31 — Singing:** WHEN the player presses `ז` or the right shoulder button while Lily stands still on the ground, Lily shall sing.
- **REQ-31-F1 — No Song yet:** IF Lily has not received the Song, THEN `ז` shall do nothing.
- **REQ-32 — The Song wakes stone for good:** WHEN Lily sings within range of a petrified thing, it shall wake and stay awake for good.
- **REQ-32-F1 — Nothing in range:** IF nothing petrified is in range, THEN singing shall play its sound and change nothing.
- **REQ-32-F2 — Saved:** WHEN a saved game loads, every woken thing shall still be awake.
- **REQ-33 — Stone is background:** WHILE a mushroom is stone, it shall have no collision, prompt or map mark.
- **REQ-33-F1 — No hints early:** Before the Song, no text or signal shall mark a mushroom as special.
- **REQ-34 — Bouncy mushrooms:** WHEN Lily lands on an awake mushroom, it shall bounce her into the air.
- **REQ-35 — Where mushrooms stand:** Stone mushrooms shall stand one on the shore, two in Crystal Caverns and two more on the peak, besides those on the way back.
- **REQ-36 — A bounce opens a new place:** Each of those five mushrooms shall lead to an optional reward that double jump, glide and dash cannot reach without its bounce.
- **REQ-43 — Way back on foot:** WHEN Lily has the Song, stone mushrooms shall let her return from the shore to Room 1 past unsolved puzzles.
- **REQ-43-F1 — No re-solving:** The way back shall need no plugged leak, even if every block is home and every leak open.
- **REQ-45 — Mermaid shows the Song:** WHEN the Mermaid grants the Song, she shall sing it herself and wake the shore mushroom.
- **REQ-45-F1 — Demonstration interrupted:** IF the player quits before the demonstration ends, THEN it shall play again on the next visit.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five actions plus the map), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution), `INV-6` (Gates hold against every ability), `INV-7` (One-time scenes survive quitting).
- Must not change: how any puzzle is solved; the caverns' main path. The Song must not wake Star Blocks or mirrors yet (Phase 4).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-30, REQ-30-F1 | Finish the rescue; load a save from before this story and talk to the Mermaid | The Song is granted and its page names `ז` | Headless test |
| REQ-45, REQ-45-F1, INV-7 | Finish the rescue without pressing `ז`; repeat, reloading during the demonstration; repeat on an older save | The Mermaid sings, and the shore mushroom wakes and stays awake; an interrupted demonstration plays again | Headless test + screenshots |
| REQ-31, REQ-31-F1, INV-2 | Press `ז` and the right shoulder before and after the gift, standing, walking and in the air | Sings only after the gift, standing still on the ground | Headless test with real inputs |
| REQ-32, REQ-32-F1, REQ-32-F2 | Sing near and far from a mushroom; save and reload | Only the near one wakes, and it stays awake | Headless test |
| REQ-33, REQ-33-F1 | Walk through every stone mushroom before the Song | Nothing happens and nothing hints at it; it reads as background | Headless test + screenshots |
| REQ-34, REQ-36, INV-6 | For each reward mushroom, try its reward with every ability but no bounce, then with the bounce | Out of reach without it, reachable with it | Headless test with real inputs |
| REQ-35 | Count the reward mushrooms | Shore 1, caverns 2, peak 2, glade 0 | Headless test |
| REQ-43, REQ-43-F1 | With the Song and every Peaks block at home, walk from the shore to Room 1 | Lily arrives without plugging a leak | Headless test with real inputs |
| Regression | Replay every cavern gate near a mushroom, with mushrooms awake | No bounce skips those puzzles; only Peaks main-path puzzles may be bypassed | Headless test with real inputs |

Verify: After the rescue the Mermaid sings and wakes the shore mushroom, Lily bounces on it to a reward, wakes the next one herself with `ז`, walks back to Room 1 over woken mushrooms, and finds the reward mushrooms on the peak and in the caverns; all stay awake after a reload.

## References

- parent — _bmad-output/epic-cloudy-peaks/epic-cloudy-peaks.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, section Phase 3: Biome 3
- playtest — _bmad-output/phase3-greybox-playtest-results.md, sections Decisions and Changes made after the playtest

## Notes

- Decision (2026-12-31): the Mermaid wakes the shore mushroom herself to demonstrate the Song. Lily tries its bounce at once and wakes every later mushroom herself. It is counted apart from the peak's two.
- Decision (2026-12-31): extra mushrooms on the peak make the way back. They may bypass its puzzles, because Lily has solved them all before she gets the Song. How many depends on the finished rooms.
- Decision (2026-12-31): rewards are optional outfit chests; the way to the shore never needs a mushroom.
- Decision (2026-12-31): the gamepad's right shoulder button sings.
- Open question: which cavern and peak rooms fit a reward mushroom, and where does the way back need one? The plan proposes spots for the user to approve. If fewer than two reward mushrooms fit in either place, `REQ-35` changes instead of forcing one in.
