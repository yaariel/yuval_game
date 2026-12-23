---
id: 9
type: story
title: "After the Pegasus fight: victory talk, fallen rocks, sky arch, and Pegasus on the clouds"
parent: epic-crystal-caverns
covers: [REQ-28, REQ-29, REQ-30, REQ-31]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
context: [_bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: [3, 8]
refined: true
hitl: false
risk: low
---

# After the Pegasus fight: victory talk, fallen rocks, sky arch, and Pegasus on the clouds

## Description

The Pegasus win grows from one narrator line to a short talk: the narrator line, Pegasus's memory of Lily's dad in yellow clue text, the clue popup, and Pegasus sending her after the hat while he clears the rocks. When the rainbow breaks the roof, rocks fall into the doorway back to Cavern 3, so a player who isn't paying attention can't wander back through the caves expecting the story to go on. Once Lily climbs out and lands above Room 5, the rocks are gone and Pegasus has "caught up": from then on he stands in a small rainbow on Room 5's pink clouds, and Cavern 4's dais is empty. Room 5's sky arch back to Cavern 5 opens only when Lily presses the interact button, like every other archway.

## Requirements

- **REQ-28 — Victory order:** WHEN Cavern 4's victory pan ends, Cavern 4 shall show, in order: `CAVERN4_VICTORY`, `PEGASUS_CLUE_1`, the Clue #2 popup, `PEGASUS_ONWARD`.
- **REQ-28-F1 — Narrator first:** The first page shall keep today's `CAVERN4_VICTORY` text unchanged.
- **REQ-28-F2 — Clue line:** The `PEGASUS_CLUE_1` page shall show Pegasus saying he saw Lily's dad wearing a wide straw hat.
- **REQ-28-F2a — Clue colour:** The `PEGASUS_CLUE_1` page shall use the same yellow text colour as `UNICORN_CLUE_1`.
- **REQ-28-F3 — Onward line:** The `PEGASUS_ONWARD` page shall show Pegasus telling Lily to follow the hat while he clears the rocks and catches up.
- **REQ-28-F4 — Wording:** Each new page shall show the exact vocalized Hebrew text in Notes from its `strings.csv` key.
- **REQ-28-F5 — Clue after the clue line:** WHEN Lily closes the `PEGASUS_CLUE_1` page, Cavern 4 shall grant Clue #2 with its usual popup.
- **REQ-28-F5a — Onward after the popup:** WHEN Lily closes the Clue #2 popup, Cavern 4 shall show the `PEGASUS_ONWARD` page.
- **REQ-28-F6 — Once only:** IF Lily re-enters a rescued Cavern 4 or loads a save after the rescue, THEN Cavern 4 shall skip the victory talk.
- **REQ-28-F7 — Frozen while reading:** WHILE any victory page or the Clue #2 popup is open, Cavern 4 shall keep Lily frozen and every hazard stopped.
- **REQ-29 — Rocks fall:** WHEN the rescue rainbow breaks Cavern 4's roof, falling rocks shall fill Cavern 4's Cavern 3 doorway.
- **REQ-29-F0 — Seen falling:** WHEN the rocks fall, the victory pan shall frame the Cavern 3 doorway before the victory talk opens.
- **REQ-29-F1 — Open before the rescue:** WHILE Pegasus is not yet rescued, Cavern 4's Cavern 3 doorway shall stay open both ways.
- **REQ-29-F2 — Rocks cleared:** WHEN Lily first lands above Room 5 from Cavern 5, Cavern 4 shall show its Cavern 3 doorway open on every later visit.
- **REQ-29-F3 — Saved:** WHEN Lily loads a save, Cavern 4 shall show the doorway blocked or open as it was when she saved.
- **REQ-29-F4 — Older saves:** IF a save already records the first landing above Room 5, THEN Cavern 4 shall show the doorway open.
- **REQ-29-F5 — No trap:** IF Lily presses grounded `ר` while the rocks block the doorway, THEN Cavern 4 shall keep the rainbow steps up to Cavern 5 open.
- **REQ-29-F6 — Unbreakable look:** The fallen rocks shall look unlike any `CrackedWall` or crystal wall in the game.
- **REQ-29-F7 — Hint prompt:** WHILE Lily stands next to the fallen rocks, a floating prompt shall show the `CAVERN4_ROCKS_HINT` text from Notes.
- **REQ-29-F8 — Dash-proof:** WHEN Lily's Unicorn Dash hits the fallen rocks, the rocks shall stay in place.
- **REQ-30 — Button arch:** WHEN Lily stands at Room 5's sky arch and presses the interact button, the arch shall take her to Cavern 5.
- **REQ-30-F1 — No walk-in:** IF Lily walks, lands, or glides through Room 5's sky arch without pressing the interact button, THEN Room 5 shall keep her in Room 5.
- **REQ-30-F2 — Prompt:** WHILE Lily stands at Room 5's sky arch, the arch shall show the `SKY_ARCH_PROMPT` text from Notes.
- **REQ-31 — Pegasus on the clouds:** WHEN Lily first lands above Room 5 from Cavern 5, Room 5 shall show Pegasus standing on its pink clouds.
- **REQ-31-F0 — His own cloud:** Room 5 shall place Pegasus on a new pink cloud slightly above the sky-arch cloud, within Double Jump reach.
- **REQ-31-F1 — Rainbow:** WHILE Pegasus stands on Room 5's clouds, a small rainbow shall arch around him.
- **REQ-31-F2 — Stays:** WHEN Lily returns to Room 5 or loads a save after that landing, Room 5 shall show Pegasus on its clouds.
- **REQ-31-F3 — Empty dais:** WHILE Pegasus stands on Room 5's clouds, Cavern 4 shall show its dais without Pegasus.
- **REQ-31-F4 — Before the landing:** WHILE Lily has not yet landed above Room 5, Room 5 shall show no Pegasus.
- **REQ-31-F5 — Feeding moves:** WHILE Pegasus stands on Room 5's clouds, Lily shall be able to feed him there with `PEGASUS_FEED_PROMPT`.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution).
- Must not change: the rainbow beam that zaps the hat, the rainbow steps and skylight exit, the intro and rage pans, `PEGASUS_FEED_THANKS`, the Cavern 5 controls sign, Cavern 5's floor drop back into Cavern 4, Room 5's sky-landing hat flight, the Fairy Arch to Room 1, Room 4's Unicorn dialogue, and existing in-game names (the user renames them in `strings.csv` separately).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-28, REQ-28-F1 | Light all three beams on a new save | After the pan: narrator, Pegasus clue line, Clue #2 popup, Pegasus onward line, in that order | Headless test (Story 3 suite) + manual run |
| REQ-28-F2..F4 | Read each page | Text matches the Notes wording, with nikud, right to left; the clue line is yellow like `UNICORN_CLUE_1` | Manual run |
| REQ-28-F5, REQ-28-F5a | Close the narrator page, then the clue line, then the popup | No clue after the narrator page; popup after the clue line; onward line after the popup | Headless test |
| REQ-28-F6 | Leave and re-enter Cavern 4; reload the save | No victory talk | Headless test |
| REQ-28-F7 | Press arrows and jump while any page or the popup is open | Lily does not move; no zap, ripple, or spotlight fires | Headless test |
| REQ-29, REQ-29-F0 | Watch the victory sequence | Rocks fall into the Cavern 3 doorway on screen before the talk opens | Manual run |
| REQ-29-F1 | Before the rescue, walk left out of Cavern 4 | Lily reaches Cavern 3 | Headless test |
| REQ-29-F5..F8 | After the rescue, stand by the rocks, dash into them, press grounded `ר` | The hint shows; the rocks stay; the rainbow steps stay; the rocks look nothing like a cracked or crystal wall | Headless test + manual run |
| REQ-29-F2 | Climb Cavern 5, land above Room 5, return to Cavern 4 | The doorway is open | Headless test |
| REQ-29-F3, REQ-29-F4 | Load saves from before and after the first sky landing; load a pre-story save with the landing done | Blocked, then open; open | Headless test |
| REQ-30, REQ-30-F1, REQ-30-F2 | Land above Room 5; walk and glide through the sky arch; then stand in it and press `ק` | The prompt shows; only `ק` goes to Cavern 5 | Headless test + manual run |
| REQ-31, REQ-31-F0, REQ-31-F1, REQ-31-F4 | Visit Room 5 before the rescue; land above Room 5 after it | No Pegasus before; after, Pegasus inside a small rainbow on a new cloud just above the sky-arch cloud; Lily can double-jump up to him; the arch and feed prompts never overlap | Headless test + manual run |
| REQ-31-F2, REQ-31-F3 | Leave and return to Room 5; visit Cavern 4; reload the save | Pegasus still on the clouds; Cavern 4's dais empty | Headless test |
| REQ-31-F5 | Stand by Pegasus on the cloud and press `ק` | The feed prompt shows and Pegasus says thanks | Headless test |
| INV-5 | Rock and small-rainbow art | Matches the 16x16 pixel-art scale and is listed in `CREDITS.md` | Manual review |

Verify: On a new save, beat the Pegasus fight. The roof breaks, rocks fall into the doorway back to Cavern 3, then the narrator line, Pegasus's straw-hat memory in yellow, the Dad's Straw Hat popup, and his promise to clear the rocks and catch up. Walking left, the rocks block the way, and the hint beside them says to follow the hat; dashing does nothing. Climb Cavern 5 and land above Room 5: Pegasus stands in a small rainbow on the clouds. Walking through the sky arch does nothing; pressing `ק` there goes to Cavern 5. In Cavern 4 the dais is empty and the doorway is open. All headless suites pass.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, section Pegasus 3-Direction Boss & Pink-Cloud Skylight Loop

## Notes

- Decision (2026-12-22): Narrator first, then Pegasus. The clue popup comes right after Pegasus's clue line. The clue line is marked by the yellow clue colour, as in the Unicorn's talk, so it doesn't call Lily by name. Thanks, gift, and controls lines are left out.
- Decision (2026-12-22): The onward line doesn't mention the pink clouds (too specific).
- Decision (2026-12-22): The doorway back to Cavern 3 closes after the rescue until Lily first lands above Room 5, and it must not look like a crystal wall Lily can dash through: its own look plus a floating hint prompt. Room 5's sky arch becomes button-activated like the other archways.
- Decision (2026-12-23): The hat is beaten by then, so rocks from the roof blast block the doorway, not hat magic. Pegasus's onward line explains them. Once Lily lands above Room 5, Pegasus has "caught up": he stays on Room 5's pink clouds inside a small rainbow, and Cavern 4's dais stays empty. Supersedes the purple storm-magic wall.
- Decision (2026-12-23): In-game renames are out of this story; the user edits `strings.csv` directly.
- Wording (approved 2026-12-23):
  - `CAVERN4_VICTORY` (narrator, unchanged): קֶשֶׁת בֶּעָנָן פָּרְצָה אֶת הַגַּג! הַפֶּגָסוּס חָפְשִׁי, וְלִילִי לָמְדָה לִקְפֹּץ פַּעֲמַיִם וּלְרַחֵף בָּאֲוִיר!
  - `PEGASUS_CLUE_1` (Pegasus, yellow): וְעוֹד זִכָּרוֹן חָשׁוּב: רָאִיתִי אֶת אַבָּא שֶׁלָּךְ חוֹבֵשׁ כּוֹבַע קַשׁ רְחַב שׁוּלַיִם!
  - `PEGASUS_ONWARD` (Pegasus): הַכּוֹבַע בָּרַח מִבַּעַד לַגַּג! עִקְבִי אַחֲרָיו, וַאֲנִי אֲפַנֶּה אֶת הַסְּלָעִים וְאַשִּׂיג אוֹתָךְ.
  - `CAVERN4_ROCKS_HINT`: סְלָעִים חוֹסְמִים אֶת הַדֶּרֶךְ. הַפֶּגָסוּס יְפַנֶּה אוֹתָם — עִקְבִי אַחֲרֵי הַכּוֹבַע לְמַעְלָה!
  - `SKY_ARCH_PROMPT`: חֲזָרָה לְמַעֲלֵה הַשָּׁמַיִם (ק), using Cavern 5's map name and the same pattern as `FAIRY_ARCH_RETURN_PROMPT`.
- Decision (2026-12-23): The victory pan adds a short look at the doorway as the rocks fall, so Pegasus's line about the rocks makes sense (`REQ-29-F0`).
- Decision (2026-12-23): Pegasus is already there when Lily lands, with no fly-in, on a new cloud slightly above the sky-arch cloud so the prompts don't overlap (`REQ-31-F0`). Story 8's hat flight still plays on that first landing.
- Decision (2026-12-23): The user approved all the draft wording below.
- Tech: the first sky landing above Room 5 is already saved as `glade_hat_flight_played`; reusing it as the signal for the cleared rocks and Pegasus's move also covers older saves (REQ-29-F4).
- Tech: `DialogueBox` already colours any key containing `_CLUE_` yellow. The rescue flow today grants the clue only after the whole dialogue, so it needs splitting around the popup.
- Tech: the Story 3 headless suite lists `CAVERN4_VICTORY` among the keys it requires; the new keys join it.
