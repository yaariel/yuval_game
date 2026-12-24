---
title: "Phase 2 kid-playtest results (OKR-1 gate)"
ticket: '4'
covers: [REQ-17]
okrs: [OKR-1]
status: recorded
---

# Phase 2 kid-playtest results

> **To be filled in by the human running the playtest.** Hand the complete Phase 2 build to a
> 6–10-year-old without coaching, watch, and record what happens. Nothing here is filled in by an
> agent or a test: leave a field blank until you have observed it.

## Session

| Field | Value |
| :--- | :--- |
| Tester age | 7 |
| Date | 2026-12-25 |
| Observer | |
| Build (git commit) | `6a02305` (latest at the time) |
| Notes on setup (device, controller, prior play) | Keyboard |

## Checklist

Mark each item **Pass** (done unassisted) or **Fail** (needed help or did not happen).

| # | Item | What to watch for | Pass / Fail | Notes |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Dash-mirror discovery | When she walks into a solid silver mirror and its `ז`/`ל` prompt shows, does she dash into it unprompted? Record what she does either way. | Pass | |
| 2 | Pause Locket / Map and save comfort | Opens the pause menu (`Esc` / `M` / `Tab`), reads the Memory Locket and map, and saves or loads without help. | Fail | Did not know the pause menu existed: no prompt in the game mentions it. | |
| 3 | `ר`-safe live `SunDoor` navigation | Moves through live `SunDoor`s and uses `ר` without getting stuck or scared of losing progress. | Pass | |
| 4 | Pegasus 3-beam boss and cutscenes | Follows the camera-pan cutscenes and solves the 3-beam Pegasus rescue in Cavern 4. | Pass | |
| 5 | Pink-Cloud sky lane | Crosses the pink-cloud sky lane from Room 5 back to Room 1's Cloudy Peaks terrace. | Pass | |

## Result

| Field | Value |
| :--- | :--- |
| Total passed (of 5) | 4 |
| OKR-1 band | Passable (gate passes) |

OKR-1 bands: **Passable** = 4 of 5 passed unassisted (the gate's floor); **Good** = 5 of 5;
**Excellent** = 5 of 5 and the tester asks for Cloudy Peaks. Fewer than 4 = the gate fails.

## Item 1: REQ-20 decision

Parked `REQ-20` (walk-through mirrors) comes back if the child stands pushing against a mirror
instead of dashing into it.

| Field | Value |
| :--- | :--- |
| Did she push against the mirror instead of dashing? (yes / no) | No |
| REQ-20 decision (reopen / stay parked) | Stay parked |

## Optional observations

- Did she find or try the optional Star-Ride Prism Vault (Cavern 6) off Cavern 3? Yes.
- Anything that confused or delighted her: the `ר` mechanic inside Cavern 6 was confusing. A Room 6-style HUD banner explaining `ר` there may help.
- The tester asked for Cloudy Peaks (not Excellent, because only 4 of 5 passed).
