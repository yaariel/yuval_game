---
id: 10
type: story
title: "Pegasus speaks his own Cavern 4 intro and victory lines"
parent: epic-crystal-caverns
covers: [REQ-32]
invariants: [INV-1, INV-3]
context: [_bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: [9]
refined: true
hitl: false
risk: low
---

# Pegasus speaks his own Cavern 4 intro and victory lines

## Description

Cavern 4's two narrator lines become Pegasus talking to Lily, the way the Unicorn talks in Room 4. Each line grows to two pages. Before the fight, Pegasus asks for help and asks Lily to restore his power so he can beat the wizard's hat. After it, he says his rainbow power blasted the hat through the ceiling, thanks her, and gives her his feather for Double Jump & Glide. The rest of Story 9's victory talk follows as before.

## Requirements

- **REQ-32 — Pegasus intro:** WHEN Cavern 4's entry pan ends, Cavern 4 shall show `CAVERN4_INTRO`, then `CAVERN4_INTRO_2`.
- **REQ-32-F1 — Plea:** The `CAVERN4_INTRO` page shall show Pegasus saying the wizard's hat shoots him and blocks the sky, so he cannot fight back.
- **REQ-32-F2 — Restore his power:** The `CAVERN4_INTRO_2` page shall show Pegasus asking Lily to restore his power by lighting the three crystals.
- **REQ-32-F3 — Victory order:** WHEN Cavern 4's victory pan ends, Cavern 4 shall show `CAVERN4_VICTORY`, `CAVERN4_VICTORY_2`, `PEGASUS_CLUE_1`, the Clue #2 popup, then `PEGASUS_ONWARD`.
- **REQ-32-F4 — Free and thanks:** The `CAVERN4_VICTORY` page shall show Pegasus saying his rainbow power blasted the hat away, he is free, and thanking Lily.
- **REQ-32-F5 — Feather gift:** The `CAVERN4_VICTORY_2` page shall show Pegasus giving Lily his feather for the power to double jump and glide.
- **REQ-32-F6 — No narrator:** No intro or victory page shall refer to Pegasus or Lily in the third person.
- **REQ-32-F7 — Wording:** Each of the four pages shall show the exact vocalized Hebrew text in Notes from its `strings.csv` key.
- **REQ-32-F8 — Default colour:** All four pages shall use the default dialogue text colour, not the yellow clue colour.
- **REQ-32-F9 — Once only:** IF Lily re-enters a rescued Cavern 4 or loads a save after the rescue, THEN Cavern 4 shall skip both victory pages.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety: no text under active hazards), `INV-3` (Vocalized Hebrew RTL).
- Must not change: the entry and victory pans, Lily and hazards frozen while pages are open (`REQ-28-F7`), `PEGASUS_CLUE_1`, the Clue #2 popup timing after the clue line, `PEGASUS_ONWARD`, `CAVERN4_ROCKS_HINT`, the feed lines, the Cavern 5 controls sign, and Room 4's Unicorn dialogue.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-32, REQ-32-F1, REQ-32-F2 | Enter Cavern 4 on a new save | After the entry pan, two Pegasus pages: the plea, then the ask to restore his power by lighting the three crystals | Headless test (Story 3 suite) + manual run |
| REQ-32-F3 | Light all three beams; close each page | Victory, victory 2, clue line, popup, onward line, in that order | Headless test |
| REQ-32-F4, REQ-32-F5, REQ-32-F6, REQ-32-F7 | Read all four pages | Text matches Notes exactly, with nikud, right to left, fits the box; no "the Pegasus" or "Lily learned" | Manual run |
| REQ-32-F8 | Read all four pages | Default text colour; only `PEGASUS_CLUE_1` is yellow | Manual run |
| REQ-32-F9 | Leave and re-enter Cavern 4; reload the save | No victory pages | Headless test |

Verify: On a new save, enter Cavern 4. After the pan, Pegasus says the wizard's hat is shooting him and blocking the sky so he can't fight back, then asks Lily to restore his power by lighting the three crystals. Beat the fight: Pegasus says his rainbow power blasted the hat through the ceiling, he's free, thanks the brave girl, then gives her his feather for Double Jump & Glide. His straw-hat memory in yellow, the popup and his onward line follow. All headless suites pass.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, section Pegasus 3-Direction Boss & Pink-Cloud Skylight Loop

## Notes

- Decision (2026-12-24): Cavern 4's intro and victory become Pegasus speaking in first person, in the user's words. Supersedes Story 9's 2026-12-22 "narrator first" choice, its REQ-28-F1 "unchanged `CAVERN4_VICTORY`" line, and its "no thanks, no gift" choice: Pegasus now thanks Lily and gives his feather. There is still no controls line (the Cavern 5 sign keeps the controls).
- Decision (2026-12-24): Each line is two pages, because one page would be about 140–150 characters and today's longest page is 103. The user allowed the split, with the intro's second page made a little more verbose (it names the three crystals).
- Decision (2026-12-24): `CAVERN4_ROCKS_HINT` stays as it is.
- Decision (2026-12-24): The intro says "the wizard's hat" (כּוֹבַע הַקּוֹסֵם), not "a wizard hat"; page 2 asks Lily to restore his power instead of asking for light, and drops "with beams of light" (lighting the crystals already says it).
- Decision (2026-12-24): The feather is words only; no feather item, icon, or popup is added.
- Wording (approved 2026-12-24):
  - `CAVERN4_INTRO` (Pegasus): הַצִּילוּ! כּוֹבַע הַקּוֹסֵם יוֹרֶה עָלַי, וְהוּא חוֹסֵם אֶת הַשָּׁמַיִם, אָז אֵין לִי כֹּחַ לְהִלָּחֵם בּוֹ!
  - `CAVERN4_INTRO_2` (Pegasus, new key): בְּבַקָּשָׁה, הַחְזִירִי לִי אֶת הַכֹּחַ! הָאִירִי אֶת שְׁלוֹשֶׁת הַגְּבִישִׁים סְבִיבִי, כְּדֵי שֶׁאוּכַל לְנַצֵּחַ אוֹתוֹ!
  - `CAVERN4_VICTORY` (Pegasus): כֹּחַ הַקֶּשֶׁת שֶׁלִּי הֵעִיף אוֹתוֹ דֶּרֶךְ הַתִּקְרָה, וְעַכְשָׁו אֲנִי חָפְשִׁי! תּוֹדָה לָךְ, יַלְדָּה אַמִּיצָה!
  - `CAVERN4_VICTORY_2` (Pegasus, new key): בְּבַקָּשָׁה, קַבְּלִי אֶת הַנּוֹצָה שֶׁלִּי. הִיא תַּעֲנִיק לָךְ אֶת הַכֹּחַ לִקְפֹּץ פַּעֲמַיִם וּלְרַחֵף בָּאֲוִיר!
- Tech: page lengths without nikud are about 70, 75, 69, and 69 characters. The dialogue box (16px font, about 3 lines) already shows a 103-character page.
- Tech: the Story 3 headless suite lists `CAVERN4_INTRO` and `CAVERN4_VICTORY` among its required keys and asserts the "unchanged `CAVERN4_VICTORY`" page (REQ-28-F1); the two new keys join the list and that check moves to REQ-32.
- Tech: `DialogueBox` colours keys containing `_CLUE_` yellow; the new keys don't match, so they stay in the default colour.
