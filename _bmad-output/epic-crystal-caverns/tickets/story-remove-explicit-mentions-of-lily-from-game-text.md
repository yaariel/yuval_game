---
id: 11
type: story
title: "Remove explicit mentions of Lily from game text"
parent: epic-crystal-caverns
covers: [REQ-33]
invariants: [INV-3]
context: [_bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: [10]
refined: true
hitl: false
risk: low
---

# Remove explicit mentions of Lily from game text

## Description

No player-facing text names the heroine "Lily" any more. The game talks to the player as "you" (feminine), the way Pegasus already does. The game's title becomes הַמַּסָּע לְאֶרֶץ הַקֶּסֶם, and the window title becomes the English "Journey to the Land of Magic". Existing saves keep loading.

## Requirements

- **REQ-33 — No name in game text:** No `he` value in `localization/strings.csv` shall contain the name לִילִי.
- **REQ-33-F1 — New title:** The title screen shall show `GAME_TITLE` as הַמַּסָּע לְאֶרֶץ הַקֶּסֶם.
- **REQ-33-F2 — Window title:** The game window's title shall be "Journey to the Land of Magic".
- **REQ-33-F3 — Saves kept:** IF a save was written before this change, THEN the title screen shall still offer Continue and load it.
- **REQ-33-F4 — Wording:** `INTRO_1`, `UNICORN_RESCUE_1`, `CLUE_SUNFLOWER_DESC`, `CLUE_STRAW_HAT_DESC`, `MAP_CURRENT_MARKER` and `FLOWER_PIER_SIGN` shall show the exact vocalized Hebrew text in Notes.
- **REQ-33-F5 — Fits:** Each changed page shall fit its box, with nikud, right to left.

## Invariants & Boundaries

- Binding invariant: `INV-3` (Vocalized Hebrew RTL). The window title is the one English string, because it sits outside the game's text and the OS window bar may not shape Hebrew.
- Must not change: code identifiers, comments, test messages, docs, file names, the `en` column, `CREDITS.md`, the character's look, the save format, and every string not listed in REQ-33-F4.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-33 | Scan `strings.csv` | No `he` value contains לִילִי | Headless test (smoke suite) |
| REQ-33-F1, REQ-33-F2 | Start the game | Title screen shows the new Hebrew title; the window bar reads "Journey to the Land of Magic" | Headless test + manual run |
| REQ-33-F3 | Start with a save from before the change | Continue is offered and loads it | Manual run |
| REQ-33-F4, REQ-33-F5 | Read the intro, Unicorn thanks, both clue popups, the map marker and the Flower Pier sign | Text matches Notes, with nikud, right to left, fits | Manual run |

Verify: On a new save, the title screen reads הַמַּסָּע לְאֶרֶץ הַקֶּסֶם and the window bar reads "Journey to the Land of Magic". The intro, the Unicorn's thanks, both clue popups, the map marker and the Flower Pier sign speak to the player as "you" without naming Lily. An existing save still shows Continue. All headless suites pass.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements

## Notes

- Decision (2026-12-24): The player is never named. Pages address her as "you" (feminine), as Pegasus already does (2026-12-22).
- Decision (2026-12-24): The game title becomes הַמַּסָּע לְאֶרֶץ הַקֶּסֶם; the window title is English, "Journey to the Land of Magic".
- Decision (2026-12-24): The map marker becomes "you are here" (אַתְּ כָּאן). No art draws the name, so no art changes. "lily" in code identifiers, comments and test messages stays.
- Wording (approved 2026-12-24):
  - `GAME_TITLE`: הַמַּסָּע לְאֶרֶץ הַקֶּסֶם
  - `INTRO_1`: שָׁלוֹם! בְּרוּכָה הַבָּאָה לְאֶרֶץ הָאַגָּדוֹת.
  - `UNICORN_RESCUE_1`: תּוֹדָה רַבָּה! הִבְרַחְתְּ אֶת כּוֹבַע הַקּוֹסֵם וְשִׁחְרַרְתְּ אוֹתִי!
  - `CLUE_SUNFLOWER_DESC`: אִמָּא שֶׁלָּךְ עוֹנֶדֶת שַׁרְשֶׁרֶת חַמָּנִיָּה זְהוּבָּה. זִכְרִי אֶת הַפְּרָט הַזֶּה הֵיטֵב!
  - `CLUE_STRAW_HAT_DESC`: אַבָּא שֶׁלָּךְ חוֹבֵשׁ כּוֹבַע קַשׁ רְחַב שׁוּלַיִם. זִכְרִי אֶת הַפְּרָט הַזֶּה הֵיטֵב!
  - `MAP_CURRENT_MARKER`: אַתְּ כָּאן
  - `FLOWER_PIER_SIGN`: גַּלִּים קְטַנִּים מְנַצְנְצִים בַּמַּיִם... אוּלַי חֲבֵרָה מִן הַיָּם תּוּכַל לַעֲזֹר לָךְ לַחֲצוֹת אֶל הַטִּירָה?
- Tech: Godot names the `user://` folder after `config/name`. Renaming it alone would hide existing saves, so the build first copied them from the old folder. That one-time copy was later removed (`66c1a6a`); see `docs/decisions/adr-game-name-sets-save-folder.md`.
- Tech: `tests/smoke_test.gd:64` asserts that `INTRO_1` contains לִילִי; that check goes.
