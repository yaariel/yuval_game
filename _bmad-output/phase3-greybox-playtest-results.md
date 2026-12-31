# Phase 3 steam greybox: playtest results

One player, age 7, with the user watching. Both rooms were finished. Rooms: `scenes/greybox/SteamPlaytest.tscn`.

## What happened

- **Steam:** hard to figure out at first; found by trial and error ("oh, this is like a wind thingy!"). She read it as wind, not steam, which is probably fine.
- **Holding jump:** she kept tapping jump in the steam until asked "why are you letting go of the button?". Then she rode it at once.
- **Leak:** she pushed the block past the leak too fast to notice the change, and almost noticed when the block covered the main vent. She worked it out after moving the block back. Judged good; older players will likely be faster.
- **Bird:** puzzling at first. "What does it do?" / "Floating, apparently" was enough of a hint.
- **Mastery room:** steam and Star-Ride (remembered from Cavern 6) used with ease. Stuck for a while at the last vent, because tapping jump used up her second jump early.

## Decisions

- User: Star-Ride is still too obscure for the main path. Puzzles that need it stay optional.
- User: the first gap must force the player to glide. A wider gap with the vent on a pillar was tried and rejected: Lily could get stuck past the pillar. Instead, the original gap has no floor; falling in makes her dizzy and returns her to the start ledge, like Room 5.
- Unchanged on purpose: the leak, the block and the bird.

## Changes made after the playtest (not yet replayed by a child)

- First gap: a little wider than the original (352px, was 256), with puff clouds instead of a floor. Two plumes (user's request) rise out of the clouds: a short one, then a tall one that reaches the far ledge. There is nowhere in the gap to stand.
- Falling in steam gives the second jump back.
- The mastery room's upper half gust is 128px instead of 112px (the star ledge is 144px up).
