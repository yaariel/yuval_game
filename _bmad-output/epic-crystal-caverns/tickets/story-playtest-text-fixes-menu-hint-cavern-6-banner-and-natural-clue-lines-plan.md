---
title: 'Playtest text fixes: pause menu hint, Cavern 6 banner, and natural clue lines'
type: feature
ticket: '12'
created: '2026-12-25'
status: built
baseline_revision: '8ae730805dcaa750a367f138c7586ce2af9652ae'
route: oneshot
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context: [_bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, _bmad-output/epic-crystal-caverns/phase2-playtest-results.md]
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** REQ-34, REQ-34-F1, REQ-34-F2, REQ-35, REQ-36, REQ-36-F1, REQ-36-F2, REQ-36-F3, INV-2, INV-3

**Problem:** Story 4's kid playtest showed the tester never found the pause menu, was confused by `ר` in Cavern 6, and the clue lines ("I saw your mother/father...") read unnaturally.

**Approach:** Add a `CLUE_MENU_HINT` line to `CluePopup` above its close prompt for both clues; give Cavern 6 `banner_key = "CAVERN6_BANNER"` like Room 6; replace `UNICORN_CLUE_1` and `PEGASUS_CLUE_1` with the approved wording. Strings (approved 2026-12-25, verbatim):
- `CLUE_MENU_HINT`: הָרֶמֶז נִשְׁמַר בְּתִלְיוֹן הַזִּכְרוֹנוֹת. לִחְצִי צ כְּדֵי לִפְתֹּחַ אֶת הַתַּפְרִיט.
- `CAVERN6_BANNER`: כַּסֶּפֶת רְכִיבַת הַכּוֹכָב (ר מַחֲזִיר קֻבִּיּוֹת)
- `UNICORN_CLUE_1`: אַתְּ מַזְכִּירָה לִי אִשָּׁה שֶׁרָאִיתִי פַּעַם, שֶׁעָנְדָה שַׁרְשֶׁרֶת חַמָּנִיָּה זְהוּבָּה!
- `PEGASUS_CLUE_1`: אַתְּ מַזְכִּירָה לִי אִישׁ שֶׁרָאִיתִי פַּעַם, שֶׁחָבַשׁ כּוֹבַע קַשׁ רְחַב שׁוּלַיִם!

No new key or action (INV-2); all text from `strings.csv`, RTL with nikud (INV-3). Must not change clue titles/descriptions, clue order, the yellow clue-line colour, other pages, Room 6's banner, the pause menu, or the save format.

</frozen-after-approval>

## Implementation Notes

Oneshot: four CSV strings, one new Label in `scenes/ui/CluePopup.tscn` (wrapping, between `DescLabel` and `HintLabel`), one line in `scripts/ui/CluePopup.gd`, one export in `scenes/world/Cavern6.tscn`, plus headless checks — well under 100 lines.

- Built: the four strings in `localization/strings.csv` match the story's approved text byte for byte. `CluePopup` gains `MenuHintLabel` (12px, lilac like `ProgressLabel`, wraps) between `DescLabel` and `HintLabel`, set in `show_clue`. `Cavern6.tscn` sets `banner_key = "CAVERN6_BANNER"`.
- Tests: `tests/story3_test.gd` (sunflower popup) and `tests/phase2_story3_test.gd` (straw-hat popup) check the hint line sits right above the close prompt and that the panel fits 480x270. `tests/phase2_story4_test.gd` checks the Cavern 6 banner, nikud on both new keys, the new clue-line wording, and that Room 6's banner is unchanged.
- Wording note: the approved hint says `לְחַצִי`, while other strings (`CAVERN5_HINT_SIGN`) say `לִחְצִי`. Kept verbatim at first and flagged; the user then chose `לִחְצִי` (2026-12-25), and the string and the frozen wording now use it.

## Review Triage Log

Quick review, pass 1: 2 low (patched), 1 low (patched), 1 deferred to the user (wording).
- low, patch: the Cavern 6 banner (measured on screen at x 160–320, y 11–30) overlapped `TreasureArch`'s prompt (x 316–452, y 8–28, the camera clamped at 0,0) by 4px. Moved `PromptRoot` 8px east (offsets -12..124), so it now spans x 324–460.
- low, patch: the REQ-34 check read `menu_hint.visible`, which is always true. It now uses `is_visible_in_tree()`.
- low, patch: `story3_test.gd` read the popup panel rect one frame after `show_clue`, so the wrapped layout might not have settled. It now waits two more frames.
- wording, not a code defect: `לְחַצִי` in `CLUE_MENU_HINT` is not a standard vocalization (elsewhere the game uses `לַחֲצִי` or `לִחְצִי`). Resolved: the user chose `לִחְצִי`.

## Verification

**Commands:**
- `C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --import` -- expected: exit 0
- Run each suite with `--headless -s`: `tests/phase2_story4_test.gd`, `phase2_story3_test.gd`, `phase2_story2_test.gd`, `phase2_story1_test.gd`, `story2_test.gd`, `story3_test.gd`, `story4_test.gd`, `smoke_test.gd` -- expected: each prints OK

**Manual checks:**
- New save: Unicorn's new line, popup with the `צ` line above the close prompt, then `צ` opens the pause menu; Cavern 6 banner; Pegasus's new line and popup. Every text fits, RTL with nikud.
