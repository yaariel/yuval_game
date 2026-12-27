---
type: epic
title: "Phase 2: Persistence, Crystal Caverns & Pink-Cloud Canopy"
okrs: ["OKR-1"]
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-5", "INV-6"]
sources: ["_bmad-output/project-roadmap.md"]
companions: ["_bmad-output/project-roadmap.md", "_bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md"]
after: []
refined: true
risk: medium
---

# Phase 2: Persistence, Crystal Caverns & Pink-Cloud Canopy

## Description

Expand *Lily's Magical Adventure* (*המסע הקסום של לילי*) from the proven Sunlit Glade vertical slice into a persistent multi-biome Metroidvania chapter in vocalized Hebrew: add silent `autosave` plus two manual save slots, a Pause Menu (`Esc` / `M` / `Tab`) housing the 3-slot Memory Locket and a color-coded Visited-Room World Map, screen-space HUD banners, grounded-only Reset Chime, and shared frozen-hazard boss camera pans (including Room 4's Unicorn reveal); open Room 5 into **Biome 2: Crystal Caverns** (Caverns 1–5 plus the endgame-proof optional **Star-Ride Prism Vault** off Cavern 3) powered by live rainbow beam circuits and fixed 45-degree `CrystalMirror`s flipped via Unicorn Dash; rescue **Pegasus** on a raised three-direction crystal dais (`→` Left, `←` Right, `↑` Bottom) beneath the skylight-blocking **Wizard's Hat** to earn **Double Jump & Glide** and **Parent Clue #2 (Dad's Straw Hat)**; and soar out the blasted skylight onto walkable one-way **Pinkish Cloud Platforms** across taller negative-Y Sunlit Glade skies up to Room 1's top-left **Cloudy Peaks** threshold. Derived from [_bmad-output/project-roadmap.md](file:///c:/repos/yuval_game/_bmad-output/project-roadmap.md).

## Outcome

A 6–10-year-old player saves and resumes progress, navigates Crystal Caverns unassisted using Unicorn-Dash mirror beams and Star Blocks, rescues Pegasus for Double Jump & Glide, and discovers the walkable Pinkish Cloud shortcut canopy back in Sunlit Glade before Phase 3 begins.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Phase 2 Kid-Playtest Checklist pass rate | Phase 1 slice (`5/5`) | 4 of 5 Phase 2 items passed unassisted | 5 of 5 Phase 2 items passed unassisted | 5 of 5 passed and tester asks for Cloudy Peaks | Silent observation of 6–10-year-old playtest recorded in `phase2-playtest-results.md` | S4 |

## Invariants

- **INV-1 — Combat-free safety:** The game shall exclude enemy hit points, player health bars, and Game Over screens across every room.
- **INV-2 — Five-button input ceiling:** The game shall bind all gameplay actions within the five core action buttons plus directional movement.
- **INV-3 — Vocalized Hebrew RTL:** Every player-facing string shall render from a `TranslationServer` CSV key in vocalized Hebrew (`he`) with RTL layout, except the English OS window title.
- **INV-4 — Softlock-free kinematic blocks:** Every room and kinematic `StarBlock` shall preserve an open exit or reset path whenever Lily presses Reset Chime.
- **INV-5 — Unified pixel-art attribution:** Every visual and audio asset shall match the `16x16` pixel-art style scale and appear in `CREDITS.md`.
- **INV-6 — Endgame-proof optional challenges:** Every optional mastery room shall enforce its puzzle steps through solid barriers rather than jump height or gap width.

## Requirements

- **REQ-01 — Auto-save and manual slots:** WHEN progression changes or the player saves manually, `SaveManager` shall persist session state across `autosave` and two manual slots.
- **REQ-02 — Title continue and slot load:** WHEN the player chooses Continue, Load Slot, or New Game, `TitleOverlay` shall restore saved state or confirm reset.
- **REQ-03 — Pause Locket and visited map:** WHEN the player opens `PauseMenu`, the UI shall display the three-slot Memory Locket, visited-room map without chest icons, and save slots.
- **REQ-04 — Grounded-only Reset Chime:** IF Lily is airborne when Reset Chime is pressed, THEN `RoomBase` shall ignore the input, unless she is wedged (off the floor and motionless for 0.25 seconds).
- **REQ-05 — Screen-space room HUD banner:** WHEN a room defines a top banner, `RoomHud` shall keep the vocalized Hebrew banner pinned inside the screen viewport.
- **REQ-06 — Frozen-hazard boss camera pan:** WHEN Lily first enters a boss arena including Room 4, `RoomBase` shall freeze hazards and pan the camera to the captive creature.
- **REQ-07 — Pass-through live rainbow beams:** WHEN a `LightEmitter` projects a beam, the ray shall pass through Lily and one-way platforms while stopping on solid blockers.
- **REQ-08 — Unicorn-Dash Crystal Mirror flip:** WHEN Lily's Unicorn Dash runs into a fixed `CrystalMirror`, the mirror shall rotate 90 degrees once per dash.
- **REQ-09 — Live SunCrystal and safe SunDoor:** WHILE a rainbow beam strikes a `SunCrystal`, the linked `SunDoor` shall stay open without entombing Lily upon losing light.
- **REQ-10 — Caverns 1-3 light-puzzle progression:** WHEN Lily exits Room 5 rightwards, she shall traverse Caverns 1 through 3 using Dash-mirrors, CrackedWalls, and MoonButton-pinned StarBlocks.
- **REQ-11 — Skylight Hat and three-direction dais:** WHEN Lily enters Cavern 4, the skylight `WizardHat` shall zap downward onto Pegasus until Left, Right, and Bottom beams converge simultaneously.
- **REQ-12 — Beam-3 storm escalation and pans:** WHEN the second beam strikes Pegasus, Cavern 4 shall play a frozen-hazard rage pan before activating ceiling-spotlight strikes for Beam 3.
- **REQ-13 — Pegasus rescue, Flight, and Clue #2:** WHEN all three beams strike Pegasus together, Cavern 4 shall banish `WizardHat` through the skylight while granting Pegasus Flight and Clue #2.
- **REQ-14 — Single-button Double Jump and Glide:** WHILE Pegasus Flight is unlocked, `Player` shall support one mid-air Double Jump plus held-descent gliding on the Jump action.
- **REQ-15 — Glade sky lane from Room 5:** WHEN Lily exits Cavern 5's skylight shaft, one-way Pinkish Cloud Platforms above Rooms 5 to 1 shall lead her to Room 1's Cloudy Peaks terrace.
- **REQ-16 — Endgame-proof Star-Ride Prism Vault:** WHEN Lily enters Cavern 3's optional vault, a deep one-tile pit and sealed `SunDoor` airlock shall teach and test Star-Ride without flight cheese.
- **REQ-17 (OKR-1) — Phase 2 kid-playtest gate:** WHEN the Phase 2 build is complete, a human playtest with a 6–10-year-old shall record scores across all five Phase 2 checklist items.
- **REQ-18 — Ceiling-fed teaching beams:** WHERE a light puzzle sits in Caverns 1 to 3, its `LightEmitter` shall shine downward from the ceiling.
- **REQ-19 — Silver mirror look:** Every `CrystalMirror` shall display a silver, shiny reflective face and a `ז`/`ל` dash prompt when Lily is beside it.
- **REQ-21 — Beam direction pulses:** WHILE a `LightEmitter` beam is live, colour pulses shall travel along it in the light's direction through every reflection.
- **REQ-22 — Matching sun symbols:** Each `SunCrystal` and its linked `SunDoor` shall display the same sun symbol in place of a star.
- **REQ-23 — Cavern 1 mirror tutorial:** WHEN Lily first enters Cavern 1, Cavern 1 shall open a one-time mirror tutorial dialogue, like Room 2's block tutorial.
- **REQ-24 — Cavern 4 storm clouds and bolts:** WHILE Cavern 4's hat or ceiling spotlights threaten Lily, a purple storm cloud shall sit above each of them.
- **REQ-25 — Longer boss pans:** WHEN a boss camera pan plays in Cavern 4 or Room 4, `RoomBase` shall hold each framed target long enough for a young player.
- **REQ-27 — Re-readable tutorial signs:** Room 2 and Cavern 1 shall each hold a `Signpost` that replays that room's tutorial pages.
- **REQ-26 — Hat flees over the glade:** WHEN Lily first lands on the clouds above Room 5, the evil wizard's hat shall fly leftward ahead of her.
- **REQ-28 — Fuller Pegasus victory dialogue:** WHEN Cavern 4's victory pan ends, Cavern 4 shall play Pegasus's two victory pages, his Clue #2 line, the clue popup, then his onward line.
- **REQ-29 — Sealed way back after the rescue:** WHILE Pegasus is rescued and Lily has not yet landed above Room 5, fallen rocks shall block Cavern 4's Cavern 3 doorway.
- **REQ-30 — Manual sky arch:** WHEN Lily presses the interact button at Room 5's sky arch, the arch shall take her to Cavern 5.
- **REQ-31 — Pegasus moves to the clouds:** WHEN Lily first lands above Room 5 from Cavern 5, Pegasus shall move permanently onto Room 5's pink clouds, leaving Cavern 4's dais empty.
- **REQ-32 — Pegasus speaks for himself:** WHEN Cavern 4 shows its intro or victory page, the page shall be Pegasus speaking to Lily in first person.
- **REQ-33 — The player is never named:** No player-facing text shall name the heroine; pages address the player as "you".
- **REQ-34 — Pause menu hint on clue popups:** WHEN a clue popup opens, the popup shall show a line saying that `צ` opens the pause menu.
- **REQ-35 — Cavern 6 banner:** WHILE Lily is in Cavern 6, `RoomHud` shall show a banner naming the room and saying that `ר` returns the blocks.
- **REQ-36 — Natural clue lines:** WHEN the Unicorn or Pegasus speaks a clue line, the line shall say the player reminds them of a woman or a man they once saw wearing the clue item.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** | Save slots & Title Continue, `Esc` Pause Menu (Memory Locket + Visited-Room Map), screen-space HUD banner, grounded-only `ר`, and Room 4 boss pan | REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |
| **S2** | Live rainbow light-beam engine, Unicorn-Dash fixed 45° `CrystalMirror`s, `R`-safe `SunDoor`s, and Crystal Caverns 1–3 | REQ-07, REQ-08, REQ-09, REQ-10 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |
| **S3** | Cursed Pegasus 3-direction boss & Beam-3 escalation, Double Jump & Glide, Pinkish Cloud Glade canopy, and Room 1 Cloudy Peaks vista | REQ-11, REQ-12, REQ-13, REQ-14, REQ-15 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |
| **S5** | Readable light objects: silver solid dash-flipped mirrors with a dash prompt, beam direction pulses, and matching suns on crystals and doors | REQ-19, REQ-21, REQ-22 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |
| **S6** | Ceiling sunbeams in Caverns 1–3, the one-time Cavern 1 mirror tutorial, and re-readable tutorial signs in Room 2 and Cavern 1 | REQ-18, REQ-23, REQ-27 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |
| **S7** | Cavern 4 purple storm clouds, lightning bolt on every spotlight strike, and longer Cavern 4 and Room 4 boss pans | REQ-24, REQ-25 | INV-1, INV-2, INV-3, INV-5 | — |
| **S8** | Glade sky lane: Cavern 5 skylight lands above Room 5, clouds cross Rooms 5 to 1 to the Cloudy Peaks terrace, hat flees ahead | REQ-15, REQ-26 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |
| **S9** | After the Pegasus fight: Pegasus's victory pages (S10 replaced S9's narrator line), then his straw-hat memory and push after the hat; fallen rocks block the Cavern 3 doorway until Lily lands above Room 5; Room 5's sky arch entered by button; Pegasus then lives on Room 5's clouds | REQ-28, REQ-29, REQ-30, REQ-31 | INV-1, INV-2, INV-3, INV-4, INV-5 | — |
| **S10** | Pegasus speaks his own Cavern 4 intro (two pages: a plea for help, then an ask to restore his power by lighting the crystals) and victory (two pages: he is free and thanks Lily, then gives his feather for Double Jump & Glide) in place of the narrator | REQ-32 | INV-1, INV-3 | — |
| **S11** | No game text names Lily: pages say "you", the game is titled הַמַּסָּע לְאֶרֶץ הַקֶּסֶם, the window reads "Journey to the Land of Magic", and old saves still load | REQ-33 | INV-3 | — |
| **S12** | Playtest text fixes: both clue popups say `צ` opens the pause menu, Cavern 6 gets a `ר` banner like Room 6's, and the clue lines say the player reminds the speaker of a woman or a man they once saw | REQ-34, REQ-35, REQ-36 | INV-2, INV-3 | — |
| **S4** | Endgame-proof optional Star-Ride Prism Vault (1-tile pit tutorial + 2-block airlock puzzle), Rainbow Prism Trail reward, and Phase 2 kid-playtest gate | REQ-16, REQ-17 | INV-1, INV-2, INV-3, INV-4, INV-5, INV-6 | OKR-1 |

## Done when

- Progress persists across restarts via `autosave` and two manual save slots, with vocalized Hebrew Title Continue/Load and a `PauseMenu` (`Esc` / `M` / `Tab`) showing the 3-slot Memory Locket and visited-room map without chest tracker icons (`REQ-01`–`REQ-03`, `INV-3`).
- Reset Chime (`ר`) operates only while Lily is grounded, or wedged off the floor and motionless, top room banners stay pinned on-screen via `RoomHud`, and Room 4 plus Cavern 4 run frozen-hazard boss camera pans with zero text shown during active dodging (`REQ-04`–`REQ-06`, `REQ-12`, `INV-1`).
- Lily traverses Caverns 1–5 from Room 5's right exit, flips fixed 45° `CrystalMirror`s with Unicorn Dash, solves `ר`-proof live `SunDoor` puzzles, converges Left, Right, and Bottom beams on Pegasus's raised dais under Beam-3 storm escalation to earn Double Jump & Glide plus Clue #2, and rides Cavern 5's skylight shaft onto one-way Pinkish Cloud Platforms above Room 5 that cross Rooms 5 to 1 to Room 1's Cloudy Peaks terrace (`REQ-07`–`REQ-15`, `INV-2`, `INV-4`, `INV-5`).
- Caverns 1–3 beams fall from the ceiling, mirrors are silver with a dash prompt, beams pulse in their direction, crystals and doors share a sun, the Cavern 1 mirror tutorial plays once and signs in Room 2 and Cavern 1 replay both tutorials, Cavern 4's dangers carry purple storm clouds and bolts, and boss pans in Cavern 4 and Room 4 hold longer (`REQ-18`, `REQ-19`, `REQ-21`–`REQ-25`, `REQ-27`).
- The hat flies ahead of Lily over the glade on her first landing above Room 5 (`REQ-26`).
- Pegasus speaks Cavern 4's intro and victory pages himself, in first person (`REQ-32`).
- No player-facing text names Lily; the game is titled הַמַּסָּע לְאֶרֶץ הַקֶּסֶם, with the English window title "Journey to the Land of Magic" (`REQ-33`).
- Both clue popups say `צ` opens the pause menu, Cavern 6 shows a `ר` banner, and the Unicorn's and Pegasus's clue lines say the player reminds them of a woman or a man they once saw (`REQ-34`–`REQ-36`).
- After the Pegasus fight, Pegasus says he is free, thanks Lily, and gives her his feather for Double Jump & Glide, then tells Lily she reminds him of a man he once saw in a wide straw hat and sends her up after the hat (`REQ-28`); fallen rocks block Cavern 4's doorway to Cavern 3 until Lily lands above Room 5, Room 5's sky arch opens only on the interact button, and from that landing on Pegasus stands in a small rainbow on Room 5's clouds while Cavern 4's dais stays empty (`REQ-29`–`REQ-31`).
- The optional Star-Ride Prism Vault off Cavern 3 teaches Star-Ride wordlessly via a `>= 160px` 1-tile pit, enforces its 2-block sealed `SunDoor` airlock puzzle even when Pegasus Flight is active, and unlocks the Rainbow Prism Trail (`REQ-16`, `INV-6`).
- A 6–10-year-old playtest achieves at least the Passable band (`4/5`) on `OKR-1` recorded in `phase2-playtest-results.md` (`REQ-17`).

## Boundaries

- Non-goal: Separate indoor Hub Cottage scene (Room 1 remains home base alongside the anywhere `PauseMenu`).
- Non-goal: Treasure Tracker chest markers on `PauseMenu`'s World Map (deferred to Phase 3's Mermaid Pearl Treasure Compass).
- Non-goal: Playable underwater `Swimming` state (permanently eliminated; Phase 3's Mermaid ferries Lily from Room 1's Lakeshore Flower Pier).
- Non-goal: Changing the light-puzzle rules (beam paths, mirror angles, Sun Door logic); the 2026-12 playtest showed the puzzles are solvable once understood, so only their readability changes.
- Non-goal: New map nodes for the sky lane; it lives inside Rooms 1–5, and Room 6 keeps its archway entrance.
- Non-goal: Biome 3 Cloudy Peaks gameplay rooms, Mermaid boss, Wizard's Castle Gauntlet, Hall of Statues finale, or English translation toggle (deferred to Phases 3–5).

## References

- roadmap — _bmad-output/project-roadmap.md, sections 1–4
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, sections Story seam contracts and Invariants and decisions

## Notes

- Decision (2026-12-15): Hobby/solo stakes with UX and gameplay settled in `_bmad-output/project-roadmap.md` and `arch-epic-crystal-caverns.md`; declined separate `prd-epic` and `ux-epic` (`DESIGN.md` / `EXPERIENCE.md`) artifacts just as in Phase 1 (`epic-unicorn-vertical-slice`, `done`).
- Decision (2026-12-15): Sequenced stories `S1 -> S2 -> S3 -> S4` as one shared-code lane: S1 provides persistence, `RoomGraph` map scaffolding, `RoomHud`, grounded `ר`, and `play_camera_pan` consumed by S2–S4; S2 builds the live beam/mirror engine and Caverns 1–3 feeding S3's Cavern 4 and S4's Cavern 3 vault; S3 unlocks `pegasus_flight` and the Glade Pinkish Cloud canopy; S4 (`after = [3]`) adds Cavern 3's vault arch + `Cavern6` so `INV-6` anti-flight-cheese verification runs against live `pegasus_flight` before the `OKR-1` kid playtest.
- Decision (2026-12-15): Split the original two-biome Phase 2 roadmap block into single-biome phases so Persistence + Crystal Caverns (Pegasus) passes a dedicated kid playtest before Cloudy Peaks (Mermaid) begins; dropped the indoor Hub Cottage in favor of Room 1 + `PauseMenu`.
- Decision (2026-12-15): Kept `CrystalMirror`s fixed on grid-aligned pedestals flipped exclusively via Unicorn Dash (eliminating pixel-fussy beam alignment and `ק`/`ר` overlap) while preserving `StarBlock`s in their familiar stepping-stool, `MoonButton`, and shutter role.
- Decision (2026-12-15): Restricted Reset Chime (`ר`) to grounded state (`is_on_floor()`), excluded `player` (layer 2) and `one_way` ledges/clouds (layer 7) from beam raycasts, and required `MoonButton` pinning or one-way return paths on all live `SunDoor` circuits to prevent `ר`-reset softlocks.
- Decision (2026-12-15): Placed Pegasus on a raised translucent crystal dais (`→` Left, `←` Right, `↑` Under-Altar facets opposing the skylight `WizardHat`'s `↓` lightning), saved storm escalation exclusively for Beam 3, and added frozen-hazard boss camera pans (including Room 4's silent Unicorn reveal) so young players never read text under fire.
- Decision (2026-12-15): Styled high Glade platforms as sacred `one_way` (layer 7) Pinkish Cloud Platforms in negative-Y sky space (`~96px` above Room 1's highest ledge: head-bonk-free background illusion before Pegasus, 2-second Double-Jump shortcut to top-left Cloudy Peaks after Pegasus), enforced solid-airlock anti-cheese rules (`INV-6`) on the optional Star-Ride Prism Vault, and delegated Phase 3 lake traversal to the Mermaid's offscreen Ferry + Pearl Treasure Compass.
- Decision (2026-12-18): Playtest finding: a 7-year-old walked past the emitter, never dashed a mirror, and did not read mirrors as mirrors even after the tutorial tip, yet beat the Pegasus hat alone once told what each object does. The fix is readability, not puzzle redesign (`REQ-18`–`REQ-23`).
- Decision (2026-12-18): Rejected a ghost guide beam (temporary aids are inconsistent), a Unicorn teacher, an accidental-flip layout, and a humming emitter; the user chose ceiling emitters plus a one-time Cavern 1 hat cutscene. Cavern 4 keeps wall emitters because the rules are known by then.
- Decision (2026-12-18): `REQ-08` changed from bounce-stopping to walk-through: mirrors confused the tester as solid obstacles. Story 2 (done) built the old behaviour; Story 5 is its follow-up. Supersedes `AD-7`'s bounce-stop in the architecture companion, which is left unedited.
- Decision (2026-12-18): Sun Doors keep disappearing when lit; only the `SunCrystal`'s sun lights up, because a filling sun on a door that vanishes is useless. Door and mirror frames drop the purple look, but purple is not reserved for the hat.
- Decision (2026-12-18): All hats are the same evil wizard's hat. Cavern 4 gets a purple storm cloud behind the hat and on each spotlight, with a lightning bolt on every strike (the user chose every strike over hit-only).
- Decision (2026-12-18): Boss pans hold longer in both Cavern 4 phases (entry and Beam-2 rage); Room 4's Unicorn reveal also lengthens, but less than Cavern 4's.
- Decision (2026-12-18): `REQ-15` changed: Cavern 5's skylight lands above Room 5 instead of Room 1, and the sky lane crosses Rooms 5 to 1 in reverse. Story 3 (in review) built the old landing; Story 8 is its follow-up. Supersedes `AD-10`'s Room 1 landing and the 2-second shortcut in the architecture companion and in `project-roadmap.md`'s Phase 2 section, both left unedited.
- Decision (2026-12-18): Each glade room's lowest cloud sits out of single-jump reach from that room's tallest standing surface, counting a Star Block's top when one stands on it. No extra guard, because Star Blocks never rise above their original pedestal.
- Decision (2026-12-18): Build order `5 -> 6 -> 7 -> 8 -> 4` as one shared-code lane. The walk-through mirror change is the riskiest and feeds the cutscene, the cavern re-layouts, and the vault. Story 7 waits on 6 because both touch boss-pan and freeze code, and Story 8 waits on 7 because both rewrite Story 3's headless suite; Story 8 also reuses Story 6's hat flight. The vault story moves last so its kid-playtest gate runs on the finished build.
- Decision (2026-12-18, later): Reversed the walk-through change. Mirrors stay solid and keep Story 2's bounce-stop flip (`REQ-08` and `AD-7` stand again); Story 5 keeps the silver look plus a `ז`/`ל` dash prompt that shows while Lily is pressed against a mirror. Walk-through was too much change for an unproven fix. Supersedes the 2026-12-18 `REQ-08` walk-through decision and that reason in the build-order decision.
- Decision (2026-12-20): A one-time text tutorial built like Room 2's replaces the Cavern 1 hat cutscene (`REQ-23` rewritten), and both tutorials get re-readable signs (`REQ-27`). Supersedes the 2026-12-18 choice of the hat cutscene and the build-order note that Story 8 reuses Story 6's hat flight; Story 8 now builds the flight itself.
- Decision (2026-12-21): Caverns 1–5 show no top banner; their `CAVERN1_BANNER`..`CAVERN5_BANNER` strings are removed. `REQ-05` still holds for rooms that define one (Rooms 2, 3, 5, 6). Supersedes Story 6's `REQ-23-F2` ("banner stays") and the cavern `banner_key`s Stories 2 and 3 built; built directly in `2fcd17f`.
- Decision (2026-12-21): Cavern 4's storm clouds (`REQ-24`) are about twice their Story 7 size (about 56x24 pixels, still 1-pixel cells per `INV-5`). Once a spotlight's cloud shows, the cloud replaces its lamp, and the light column and bolt start at the cloud's base. Built directly in `2fcd17f`.
- Decision (2026-12-22): The Pegasus victory text was too sparse (one narrator line; Clue #2 granted with no words). The narrator line stays, then Pegasus speaks two lines: the Dad's Straw Hat memory and a push to follow the hat upward. The user left out thanks, gift, and controls lines (Cavern 5's sign keeps the controls). Story 9 carries the drafted wording.
- Decision (2026-12-22): After the rescue, Cavern 4's doorway to Cavern 3 closes until Lily first lands above Room 5, so an inattentive player cannot walk back through the caves expecting the story to go on (`REQ-29`). Room 5's sky arch back to Cavern 5 becomes button-activated like the other archways (`REQ-30`). Both join Story 9.
- Decision (2026-12-22, later): The clue popup comes right after Pegasus's clue line, which uses the Unicorn clue line's yellow colour; Pegasus doesn't call Lily by name. The closed doorway must not look like a breakable crystal wall, so it gets its own look plus a floating hint prompt.
- Decision (2026-12-23): The hat is beaten by then, so the doorway is blocked by rocks that fell when the rainbow broke the roof, not hat magic. Pegasus's onward line says he will clear the rocks and catch up. Once Lily lands above Room 5, Pegasus stays on Room 5's pink clouds inside a small rainbow, and Cavern 4's dais stays empty (`REQ-31`). In-game renames are out; the user edits `strings.csv` directly.
- Decision (2026-12-24): Brought the companions in line with the built Phase 2 before Phase 3 planning: `project-roadmap.md` Phase 2 and the architecture companion's `AD-10`, cloud canopy, state flow, and save schema now describe the Room 5 landing, the cloud lane, the Cavern 1 text tutorial, and Story 9's flow. This retires the earlier "left unedited" notes. `AD-7` (solid bounce-stop mirrors) already stood again after the 2026-12-18 reversal.
- Decision (2026-12-24): Cavern 4's intro and victory pages become Pegasus speaking in first person (`REQ-32`, Story 10); both grow to two pages in the user's words, and the victory now thanks Lily and gives Pegasus's feather for Double Jump & Glide. Supersedes the 2026-12-22 "narrator first" and "no thanks, no gift" choices and `REQ-28`'s narrator line; the clue line, popup, and onward line still follow in that order. `CAVERN4_ROCKS_HINT` is unchanged. Story 10 lands before Story 4 so the kid playtest runs on it.
- Decision (2026-12-24): The player is never named: every page that said "Lily" now says "you" (`REQ-33`, Story 11). The game is renamed הַמַּסָּע לְאֶרֶץ הַקֶּסֶם, and the window title is English ("Journey to the Land of Magic") because the OS window bar may not shape Hebrew; it is the one exception to `INV-3`. Code identifiers, docs and the Phase 2 title in this file keep "Lily". Story 11 lands before Story 4 so the kid playtest runs on it.
- Decision (2026-12-25): Story 4's kid playtest (7-year-old, keyboard, build `6a02305`) passed 4 of 5, the `OKR-1` Passable band; item 2 (Pause Locket/Map and saving) failed because nothing in the game tells the player the pause menu exists; an `M` hint on the clue popups is logged in `deferred-work.md`. The tester dashed into the mirror rather than pushing against it, so `REQ-20` stays parked. They found Cavern 6, but its `ר` mechanic confused them; a Room 6-style HUD banner there is logged in `deferred-work.md`.
- Decision (2026-12-25): Story 12 takes the three text fixes from Story 4's playtest (`REQ-34`–`REQ-36`): a `צ` pause-menu line on both clue popups, a Cavern 6 `ר` banner, and clue lines where the player reminds the Unicorn of a woman and Pegasus of a man they once saw. Supersedes the 2026-12-22 wording of the clue lines; the popups still name the parent.
- Decision (2026-12-25): Built directly in `b424133`, from the user's play-through after Story 12. Entering Cavern 1 sets `GameState.fairy_arch_unlocked`, so Room 1's fairy arch shows once the player has reached the caverns, not only after using Room 5's arch. Room 4's one-time intro pan ends on `UNICORN_PLEA` as a dialogue page, like Pegasus's intro in Cavern 4, and the floating plea bubble over the cage is removed. The plea plays only on that first entry; the user chose to leave it so, though a player who comes back with the Unicorn still caged gets no reminder. Room 5's sky arch to Cavern 5 is invisible and unusable until Pegasus is free (`has_pegasus_flight`), as Room 1's fairy arch is hidden until it unlocks; `REQ-30` holds once it shows.
- Decision (2026-12-25): Built directly in `96a1bcd`. Room 4's cloud holding `GladeCanopyChest` is one tile higher (y=-64), and the chest moves with it to (440,-64). Room 2's `CloudyPeaksChest` moves off the lane's mid cloud onto a new cloud at y=-128 (cols 26-30), at (456,-128). That cloud is 80px above the arrival cloud and 96px above the mid cloud, so it takes a Double Jump from a cloud; no cloud reaches it with a single jump. Each room's lowest cloud is unchanged, so the 2026-12-18 single-jump rule still holds.
- Decision (2026-12-25): Closed both open `deferred-work.md` entries. `REQ-20` walk-through mirrors is dropped: in Story 4's playtest the tester dashed into the mirror rather than pushing against it. The mirror dash prompt that covers the last ~22px of a vertical incoming beam stays as it is. This supersedes the parked note on `REQ-20`.
- Decision (2026-12-27): Recorded gameplay commits that no document cited. `9797d98`: the Dress-Up panel shows a live preview of the character. `d711140`: Room 5's Crystal Caverns sign is gone and its raised fairy arch works on the interact button. `3307fa8`: Room 1's fairy arch also leads back to Room 5. `f0075c8`: Room 1's upper pink clouds sit above the view before flight. `7f3d86c`: dropping through Cavern 5's floor hole returns to Cavern 4's skylight. `44be67a`: Room 1's arch is hidden until unlocked, hats and wings wobble in the dizzy poof, and a code-drawn rainbow beam blasts the hat. `2b5a443`: a pulled block no longer creeps into Lily, and `ר` frees her when she is wedged (now in `REQ-04` and `AD-8`).
- Decision (2026-12-27): Closed the four direct plans still at `built` (Pegasus platform and feeding, glade doorways, arches and Unicorn intro, sky chest clouds). Their code is in the accepted epic.
- Decision (2026-12-27): Retrospective follow-up, built directly. `1a42c90`: boss intros, Room 1's intro and both tutorials are marked seen only when their dialogue closes, so quitting partway replays them. `da0bf83`: `InteractZone` and `CreatureFeeder` replace the copied "press `ק`" and feeding code. `ecab40d`: `PlayerDash` and `PlayerBlockGrab` leave `Player.gd`. `32c990e`: `tests/run_all.gd` runs every suite on the shared `tests/test_suite.gd`. `b740520`: `tests/room_prompts_test.gd` checks the prompts of every room, and the two problems it found are fixed.
- Parked: Mermaid boss on a clifftop lake, trapped by the same hat; after the hat is beaten she may carry Lily down a waterfall to Room 1's Flower Pier (Lily can decline) and waits there. Phase 3 owns it.
