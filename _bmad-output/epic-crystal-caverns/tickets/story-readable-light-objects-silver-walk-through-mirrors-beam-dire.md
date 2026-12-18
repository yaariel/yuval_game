---
id: 5
type: story
title: "Readable light objects: silver walk-through mirrors, beam direction pulses, and matching suns"
parent: epic-crystal-caverns
covers: [REQ-08, REQ-19, REQ-20, REQ-21, REQ-22]
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
context: [_bmad-output/project-roadmap.md, _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md]
after: [2, 3]
refined: true
hitl: false
risk: medium
---

# Readable light objects: silver walk-through mirrors, beam direction pulses, and matching suns

## Description

In the 2026-12 playtest, a 7-year-old could not recognise the light-puzzle objects. This story makes each object read as what it is: a mirror, a beam with a direction, and a crystal that opens a door. Story 2's puzzle rules and room layouts stay the same.

## Requirements

- **REQ-08 — Dash flips a mirror:** WHEN Lily's Unicorn Dash passes through a `CrystalMirror`, the mirror shall rotate 90 degrees.
- **REQ-08-F1 — One flip per dash:** IF one Unicorn Dash overlaps the same `CrystalMirror` again, THEN the mirror shall keep the angle from that dash's first flip.
- **REQ-20 — Walk-through mirror:** WHILE Lily walks, jumps, or falls into a `CrystalMirror`, the mirror shall let her pass through.
- **REQ-20-F1 — Dash continues:** WHEN Lily's Unicorn Dash flips a `CrystalMirror`, the dash shall continue through the mirror without stopping.
- **REQ-20-F2 — Mirror still reflects:** WHILE a beam strikes a `CrystalMirror`, the mirror shall reflect the beam by its current angle.
- **REQ-20-F3 — Blocks pass too:** IF Lily pushes a `StarBlock` into a `CrystalMirror`, THEN the mirror shall let the block pass through.
- **REQ-20-F7 — Solid block stops:** IF a Caverns 1–4 puzzle relied on a `CrystalMirror` to stop a `StarBlock`, THEN its room shall supply a solid stop instead.
- **REQ-20-F4 — No mirror railings:** IF a `CrystalMirror` was the only barrier between Lily and a drop, THEN its room shall supply solid ground or wall there instead.
- **REQ-20-F5 — Dash prompt:** WHEN Lily stands beside a `CrystalMirror`, the mirror shall show a vocalized Hebrew prompt naming the `ז` and `ל` dash keys.
- **REQ-20-F6 — Own prompt key:** The `CrystalMirror` prompt shall use its own translation key, separate from the Dress-Up Mirror's `MIRROR_PROMPT`.
- **REQ-19 — Silver mirror:** Every `CrystalMirror` shall show a silver-grey frame around a bright reflective face with a diagonal white highlight.
- **REQ-19-F1 — Constant shine:** The `CrystalMirror` highlight shall stay visible at all times without timers or fading.
- **REQ-21 — Beam direction pulses:** WHILE a `LightEmitter` beam is live, colour pulses shall travel along it away from the emitter.
- **REQ-21-F1 — Pulses follow bounces:** WHEN a beam reflects off a `CrystalMirror`, its pulses shall keep travelling along the reflected segment.
- **REQ-22 — Matching sun symbol:** Each `SunCrystal` and its linked `SunDoor` shall display the same sun symbol: a round disk with rays.
- **REQ-22-F1 — Crystal sun lights:** WHEN a beam lights a `SunCrystal`, the `SunCrystal` shall light up its sun symbol.
- **REQ-22-F2 — Door disappears:** WHEN its `SunCrystal` is lit, the linked `SunDoor` shall disappear from view without a fill animation.
- **REQ-22-F3 — Warm door frame:** Every `SunDoor` shall use a warm stone or gold frame in place of today's purple frame.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Combat-free safety), `INV-2` (Five-button input ceiling), `INV-3` (Vocalized Hebrew RTL), `INV-4` (Softlock-free kinematic blocks), `INV-5` (Unified pixel-art attribution).
- Must not change: beam paths, mirror angles, emitter positions, or room layouts (Story 6 moves emitters); the `SunDoor` rule that defers closing while Lily or a `StarBlock` stands in the doorway; beams passing through Lily and one-way ledges.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-20, REQ-20-F1 | Walk into a mirror in Cavern 1, then Unicorn-Dash through it | Lily passes through both times; the dash keeps its full length | Headless test + manual run |
| REQ-08, REQ-08-F1 | Dash through a mirror once, then dash back and forth through it inside one dash | The angle changes exactly once per dash | Headless test |
| REQ-20-F2 | Beam strikes a mirror Lily stands inside | The beam still reflects; the linked `SunCrystal` stays lit | Headless test |
| REQ-20-F3, REQ-20-F7 | Push a `StarBlock` into a mirror in Cavern 3; solve every Caverns 1–4 block puzzle | The block passes through the mirror; every puzzle that used a mirror as a stop now has a solid stop and stays solvable | Headless test + manual run |
| REQ-20-F4 | Walk every mirror in Caverns 1–4 | No mirror is the only thing between Lily and a drop | Manual run |
| REQ-20-F5, REQ-20-F6 | Stand beside a mirror, then beside Room 1's Dress-Up Mirror | The crystal mirror shows the `ז`/`ל` dash prompt; the Dress-Up Mirror keeps its own `ק` prompt | Manual run + strings CSV check |
| REQ-19, REQ-19-F1 | Look at any mirror for 10 seconds | Silver frame, bright face, diagonal highlight; nothing purple, nothing flickers on a timer | Manual run |
| REQ-21, REQ-21-F1 | Watch a beam with two reflections | Pulses leave the emitter and follow each reflected segment to the beam's end | Manual run |
| REQ-22, REQ-22-F1, REQ-22-F2, REQ-22-F3 | Light a `SunCrystal`, then block its beam | Crystal and door show the same sun; the crystal's sun lights up and the door vanishes, then both return when unlit; door frame is warm, not purple | Manual run |
| INV-5 | New mirror, sun, and pulse art | Matches the 16x16 pixel-art scale and is listed in `CREDITS.md` | Manual review |

Verify: In Cavern 1, Lily walks through a silver mirror and sees the `ז`/`ל` prompt. She dashes through it to flip it once, watches pulses run from the emitter around the bounce, and sees the crystal's sun light up as the matching-sun door disappears. All seven headless suites pass.

## References

- parent — _bmad-output/epic-crystal-caverns/epic-crystal-caverns.md, section Requirements
- architecture — _bmad-output/epic-crystal-caverns/arch-epic-crystal-caverns/arch-epic-crystal-caverns.md, sections Physics Layers & Light-Beam RayCast Mask Contract and AD-7, AD-8

## Notes

- Decision (2026-12-18): `REQ-08` replaces Story 2's bounce-stop flip; the tester was confused by mirrors acting as solid obstacles.
- Decision (2026-12-18): Mirrors use their own `ז`/`ל` prompt, matching how Star Blocks show `ק`.
- Decision (2026-12-18): Star Blocks pass through mirrors like Lily does; mirrors solid to blocks but not to Lily would be inconsistent.
