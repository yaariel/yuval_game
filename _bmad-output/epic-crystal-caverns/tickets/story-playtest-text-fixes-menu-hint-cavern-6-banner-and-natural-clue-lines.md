---
id: 12
type: story
title: "Playtest text fixes: pause menu hint, Cavern 6 banner, and natural clue lines"
parent: epic-crystal-caverns
covers: [REQ-34, REQ-35, REQ-36]
invariants: [INV-2, INV-3]
context: [_bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, _bmad-output/epic-crystal-caverns/phase2-playtest-results.md]
after: [4]
refined: true
hitl: false
risk: low
---

# Playtest text fixes: pause menu hint, Cavern 6 banner, and natural clue lines

## Description

Three text fixes from Story 4's kid playtest (2026-12-25). The tester never found the pause menu, because nothing in the game mentions it, so both "new clue" popups gain a line saying `צ` opens it. The `ר` key confused them in Cavern 6, so Cavern 6 gets a top banner like Room 6's. The Unicorn's and Pegasus's clue lines stop opening with "And another important memory: I saw your mother/father..." and say instead that the player reminds them of a woman or a man they once saw.

## Requirements

- **REQ-34 — Pause menu hint on clue popups:** WHEN a clue popup opens, the popup shall show a line saying that `צ` opens the pause menu.
- **REQ-34-F1 — Both clues:** The sunflower-necklace popup and the straw-hat popup shall each show the REQ-34 line.
- **REQ-34-F2 — Close prompt kept:** The clue popup shall still show its close prompt below the REQ-34 line.
- **REQ-35 — Cavern 6 banner:** WHILE Lily is in Cavern 6, `RoomHud` shall show the `CAVERN6_BANNER` banner.
- **REQ-36 — Unicorn clue line:** WHEN the Unicorn speaks her clue line, it shall say the player reminds her of a woman she once saw in a golden sunflower necklace.
- **REQ-36-F1 — Pegasus clue line:** WHEN Pegasus speaks his clue line, the line shall say the player reminds him of a man he once saw in a wide straw hat.
- **REQ-36-F2 — Wording:** The changed strings shall show the exact vocalized Hebrew text in Notes.
- **REQ-36-F3 — Fits:** Each changed page, popup, and banner shall fit its box, with nikud, right to left.

## Invariants & Boundaries

- Binding invariants: `INV-2` (five-button ceiling; no new key or action), `INV-3` (vocalized Hebrew RTL).
- Must not change: the clue popups' titles and descriptions, the clue order, the yellow clue-line colour, the other victory and rescue pages, Room 6's banner, the pause menu itself, and the save format.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-34, REQ-34-F1, REQ-34-F2 | Open each clue popup | The `צ` line shows above the close prompt | Headless test + manual run |
| REQ-34 | Press `צ` after closing the popup | The pause menu opens | Manual run |
| REQ-35 | Enter Cavern 6 | `RoomHud` shows `CAVERN6_BANNER` | Headless test |
| REQ-36, REQ-36-F1, REQ-36-F2 | Rescue the Unicorn; beat Pegasus | Each clue line matches Notes and stays yellow | Headless test + manual run |
| REQ-36-F3 | Read every changed text | Nikud, right to left, fits its box | Manual run |

Verify: On a new save, rescuing the Unicorn shows her new "you remind me of a woman" line, then a clue popup with the `צ` pause-menu line above its close prompt; entering Cavern 6 shows its `ר` banner; beating Pegasus shows his new "you remind me of a man" line and the same popup line. All headless suites pass.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- playtest — _bmad-output/epic-crystal-caverns/phase2-playtest-results.md, sections Checklist and Optional observations

## Notes

- Decision (2026-12-25): Story 4's playtest failed item 2 because the tester did not know the pause menu existed; the fix is a line on the clue popups (user's idea).
- Decision (2026-12-25): Cavern 6 gets a Room 6-style `ר` banner because the `ר` mechanic confused the tester there.
- Decision (2026-12-25): The clue lines become "you remind me of a woman/man I once saw, who wore..." (user's idea). The popup that follows still names the parent.
- Decision (2026-12-25): The hint names the key as `צ` (the Hebrew-keyboard `M`), like `PAUSE_HINT` and the other key prompts (`ר`, `ק`, `ז`/`ל`).
- Wording (approved 2026-12-25):
  - `CLUE_MENU_HINT` (new): הָרֶמֶז נִשְׁמַר בְּתִלְיוֹן הַזִּכְרוֹנוֹת. לְחַצִי צ כְּדֵי לִפְתֹּחַ אֶת הַתַּפְרִיט.
  - `CAVERN6_BANNER` (new): כַּסֶּפֶת רְכִיבַת הַכּוֹכָב (ר מַחֲזִיר קֻבִּיּוֹת)
  - `UNICORN_CLUE_1`: אַתְּ מַזְכִּירָה לִי אִשָּׁה שֶׁרָאִיתִי פַּעַם, שֶׁעָנְדָה שַׁרְשֶׁרֶת חַמָּנִיָּה זְהוּבָּה!
  - `PEGASUS_CLUE_1`: אַתְּ מַזְכִּירָה לִי אִישׁ שֶׁרָאִיתִי פַּעַם, שֶׁחָבַשׁ כּוֹבַע קַשׁ רְחַב שׁוּלַיִם!
