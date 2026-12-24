- source_plan: tickets/story-readable-light-objects-silver-walk-through-mirrors-beam-dire-plan.md
  summary: Walk-through Crystal Mirrors (REQ-20) where Lily and Star Blocks pass through and a dash flips a mirror without stopping
  evidence: User reversed it on 2026-12-18 as too much change for an unproven fix; mirrors stay solid with a dash prompt until Story 4's kid playtest shows whether a child dashes after walking into one.
- source_plan: `_bmad-output/epic-crystal-caverns/tickets/story-readable-light-objects-silver-walk-through-mirrors-beam-dire-plan.md`
  summary: The CrystalMirror dash prompt (z 13) covers the last ~22px of a vertical incoming beam and its pulses while Lily is pressed against the mirror (Cavern 1, 2, 3; every ceiling-fed mirror once Story 6 lands), and Cavern 2's LowerMirror prompt floats above MirrorToggle.
  evidence: The panel spans local y -38..-16 above LightEmitter z 4; the stacked Cavern 2 column leaves no clear spot. It is a prompt-placement choice to settle at the Story 4 kid playtest.
- source_plan: `_bmad-output/epic-crystal-caverns/tickets/story-remove-explicit-mentions-of-lily-from-game-text-plan.md`
  summary: Story 11's Tech note still says `project.godot` turns on `use_custom_user_dir`, but the build copies legacy saves from the sibling `Lily's Magical Adventure/saves` folder instead.
  evidence: With `use_custom_user_dir` Godot uses `%APPDATA%\<name>`, not `Godot\app_userdata\<name>`, so the old saves would not be found; the plan's Implementation Notes explain the switch. Fix is a story-file edit, so it waits for the user.
