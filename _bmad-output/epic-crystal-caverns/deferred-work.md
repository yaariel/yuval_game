- source_plan: tickets/story-readable-light-objects-silver-walk-through-mirrors-beam-dire-plan.md
  summary: Walk-through Crystal Mirrors (REQ-20) where Lily and Star Blocks pass through and a dash flips a mirror without stopping
  evidence: User reversed it on 2026-12-18 as too much change for an unproven fix; mirrors stay solid with a dash prompt until Story 4's kid playtest shows whether a child dashes after walking into one.
- source_plan: `_bmad-output/epic-crystal-caverns/tickets/story-readable-light-objects-silver-walk-through-mirrors-beam-dire-plan.md`
  summary: The CrystalMirror dash prompt (z 13) covers the last ~22px of a vertical incoming beam and its pulses while Lily is pressed against the mirror (Cavern 1, 2, 3; every ceiling-fed mirror once Story 6 lands), and Cavern 2's LowerMirror prompt floats above MirrorToggle.
  evidence: The panel spans local y -38..-16 above LightEmitter z 4; the stacked Cavern 2 column leaves no clear spot. It is a prompt-placement choice to settle at the Story 4 kid playtest.
- source_plan: `_bmad-output/epic-crystal-caverns/tickets/story-ceiling-sunbeams-in-caverns-1-3-and-the-cavern-1-hat-cutscen-plan.md`
  summary: The architecture companion's SaveManager JSON schema (arch-epic-crystal-caverns.md line 104) does not list the new `cavern1_tutorial_played` field or its old-save fallback.
  evidence: GameState.to_save_dict/from_save_dict write and read the field; the epic leaves the companion unedited when stories change it.
