---
id: 4
type: story
title: "Optional Star Shrine mastery trial and earned Star Sparkle Trail"
parent: "epic-unicorn-vertical-slice"
covers: ["REQ-13", "REQ-14", "REQ-15"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-5"]
context: ["_bmad-output/project-roadmap.md", "_bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md"]
after: [3]
refined: true
hitl: false
risk: low
---

# Optional Star Shrine mastery trial and earned Star Sparkle Trail

## Description

Add an optional pure-Star-Block mastery room (**Room 6: Shrine of Stars**, *הֵיכַל הַכּוֹכָבִים*) for older players: once Lily locks Room 3's Moon Button to banish Room 3's Wizard Hat and open its Moon Gate, she can press `interact` (`ק`) at the Star Shrine archway to attempt a soft-lock-proof two-block drop-and-chime-recall puzzle (with spoiler-free vocalized Hebrew signage inside the entrance and the Reset Chime reminder kept in the top UI bar) and win the Star Sparkle Trail instead of receiving that trail free at startup.

## Requirements

- **REQ-13 — Post-banishment Star Shrine access:** WHEN Room 3's `WizardHat` is banished, Room 3 shall unlock an interactable Star Shrine entrance leading to an optional pure-Star-Block trial room.
- **REQ-13-F1 — Sealed Moon Gate barrier:** IF Room 3's `WizardHat` remains active, THEN Room 3 shall keep the Star Shrine entrance physically blocked behind the sealed Moon Gate.
- **REQ-13-F2 — Unbanished interact guard:** IF Room 3's `WizardHat` remains active, THEN the Star Shrine entrance shall ignore interact input.
- **REQ-14 — Star Shrine block-recall puzzle:** WHEN Lily solves the Star Shrine's multi-tier Star Block and Reset Chime puzzle without Unicorn Dash, the Shrine shall unlock its reward chest.
- **REQ-14-F1 — Anytime optional return:** WHEN Lily presses interact at the Star Shrine's interior return arch, the Star Shrine shall return Lily to Room 3.
- **REQ-14-F2 — Spoiler-free Hebrew signage:** WHEN Lily enters the Star Shrine or reads its entrance sign, the UI shall display spoiler-free vocalized Hebrew text omitting any Unicorn mention.
- **REQ-15 — Earned Star Sparkle Trail:** WHEN Lily opens the Star Shrine chest, the game shall unlock the Star Sparkle Trail instead of granting that trail at startup.
- **REQ-15-F1 — Locked startup trail:** IF Lily has not opened the Star Shrine chest, THEN the Dress-Up Mirror shall omit the Star Sparkle Trail option.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Kid-friendly button ceiling), `INV-3` (Hebrew RTL with Nikud), `INV-4` (Kinematic push-blocks), `INV-5` (Consistent free-asset style).
- Must not include: Any Unicorn mention in Room 3 or Star Shrine text; auto-teleporting walk-over triggers on the Star Shrine entrance inside Room 3; any Unicorn Dash dependency inside the Star Shrine; a 6th core input action; alterations to Rooms 1, 2, 4, or 5 puzzle geometry.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-13-F1 & REQ-13-F2 | Enter Room 3 before locking Room 3's Moon Button (`WizardHat` still active) | Sealed Moon Gate + stone lintel physically block Lily from reaching the Star Shrine arch; any interact input against the Shrine entrance before Room 3's Hat is banished is ignored without room transition | Headless + Manual Godot run |
| REQ-13 & REQ-14-F1 | Lock Room 3's Moon Button to banish `WizardHat`, walk past the Star Shrine arch without pressing `ק`, then press `ק` at `"הֵיכַל הַכּוֹכָבִים (ק)"`, then press `ק` at `"חֲזָרָה לַשְּׁבִיל (ק)"` inside | Walking past does not auto-teleport Lily; pressing `ק` enters the Star Shrine (`Room 6`); pressing `ק` at the interior return arch returns Lily to Room 3 beside the Shrine arch | Headless + Manual Godot run |
| REQ-14-F2 | Observe the Star Shrine top UI bar on entry and press `ק` at the interior entrance sign | Top UI bar shows `"הֵיכַל הַכּוֹכָבִים — אֶתְגַּר רְשׁוּת (ר מַחֲזִיר קֻבִּיּוֹת)"`; entrance sign opens RTL vocalized Hebrew dialogue `"זֶהוּ מִבְחַן רְשׁוּת לְאַלוּפוֹת קֻבִּיּוֹת הַכּוֹכָב! תָּמִיד אֶפְשָׁר לַחְזֹר לַשְּׁבִיל וּלְנַסּוֹת שׁוּב אַחַר כָּךְ."` with zero Unicorn mention and no overlapping `ק` trigger in Room 3 | Headless + Manual Godot run |
| REQ-14 | With Unicorn Dash locked (`false`), push upper Block B off the Upper Bridge to climb onto the Mid Ledge, slide Block A onto Moon Button 1 to open the upper Moon Gate, return to the Upper Bridge, press `ר` (`reset_chime`), and shield-push recalled Block B past low-ceiling `WizardHat` zaps onto Moon Button 2 | Block A stays permanently pinned while `ר` recalls Block B back onto the Upper Bridge pedestal; low ceiling prevents jumping over zaps without the block; locking Moon Button 2 banishes the Shrine's `WizardHat` and exposes the chest with zero soft-lock on early or repeated `ר` presses | Headless + Manual Godot run |
| REQ-15-F1 & REQ-15 | Check Room 1 Dress-Up Mirror at fresh startup, then open the Star Shrine chest and re-open Room 1's Dress-Up Mirror | Fresh session excludes the Star Sparkle Trail from unlocked outfits (Mirror hides the single-option trail row); opening the Shrine chest unlocks the Star Sparkle Trail with `"פָּתַרְתְּ אֶת מִבְחַן הַכּוֹכָבִים! קִבַּלְתְּ שֹׁבֶל כּוֹכָבִים מְנַצְנֵץ לְמַרְאַת הַקְּסָמִים!"`, persists across room reloads, and equips live at Room 1's Mirror while existing headless tests stay green | Headless + Manual Godot run |

Verify: Before Room 3's Wizard Hat is banished, the Star Shrine entrance sits unreachable behind Room 3's sealed Moon Gate and ignores interaction; once the Hat is banished, Lily presses `ק` at `"הֵיכַל הַכּוֹכָבִים (ק)"` to enter the Shrine, sees the top bar reminder `(ר מַחֲזִיר קֻבִּיּוֹת)` and spoiler-free optional-trial sign inside, solves the two-block drop-and-chime-recall puzzle without Unicorn Dash, unlocks the Star Sparkle Trail from the chest (`"פָּתַרְתְּ אֶת מִבְחַן הַכּוֹכָבִים!..."`), and equips the newly earned trail at Room 1's Dress-Up Mirror.

## References

- parent — _bmad-output/epic-unicorn-vertical-slice/epic-unicorn-vertical-slice.md, section Requirements
- roadmap — _bmad-output/project-roadmap.md, sections 1–4
- architecture — _bmad-output/epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice/arch-epic-unicorn-vertical-slice.md, Story seam contracts (2–5), Component and state flows & AD-1, AD-2, AD-4, AD-6

## Notes

- Decision (2026-12-13): Pure Star Block trial (no Unicorn Dash required) added after age-7 playtest to give older players (9–10) an optional mastery room; first playable pass will be workshopped in action once built.
- Decision (2026-12-13): Place the Star Shrine archway past Room 3's Moon Gate and guard interaction behind Room 3's `WizardHat` banishment so players only reach the Shrine after learning Hat-zap shielding in Room 3.
- Decision (2026-12-13): Place the optional-challenge sign inside the Shrine entrance (avoiding `ק` prompt overlap in Room 3), omit all Unicorn mentions to avoid spoiling Room 4, and keep `(ר מַחֲזִיר קֻבִּיּוֹת)` in the top UI bar as consistent controls chrome rather than an overt puzzle hint.
