# Credits — Lily's Magical Adventure (*הַמַּסָּע הַקָּסוּם שֶׁל לִילִי*)

Every file under `assets/` is listed here with its source, author, and license (`INV-5`).
Visual style rule: one `16x16` pixel-art grid, nearest-neighbour filtering, integer pixel density.

## Sprites (`assets/sprites/`)

| File | What it is | Source URL | Author | License |
| :--- | :--- | :--- | :--- | :--- |
| `Ye_Oldy_Girl_02_0.png` | Lily — "Plucky Girl Adventuror [Animated]" sprite sheet (unmodified download; hair recolored at runtime to soft pink `#FF9ECB` / `#D6689E` by `shaders/palette_swap.gdshader`) | https://opengameart.org/content/plucky-girl-adventuror-animated | Disthron (after GrafxKid) | CC0 1.0 |
| `crown_gold.png` | Gold crown accessory (8x4 px), cropped from the princess frame of `Ye_Oldy_Girl_02_0.png`, magenta background made transparent | https://opengameart.org/content/plucky-girl-adventuror-animated | Disthron (after GrafxKid); crop by this project | CC0 1.0 |
| `arcade_platformerV2.png` | "Arcade Platformer Assets" — 16x16 glade tileset, sky/hills background, sparkles. The source of `glade_tiles.png`; the unmodified download itself is no longer kept in the project | https://opengameart.org/content/arcade-platformer-assets | GrafxKid | CC0 1.0 |
| `glade_tiles.png` | Derivative of `arcade_platformerV2.png` with the opaque purple background (`#8658D6`) made transparent; used for Room 1 tiles, lake/castle vista, mirror glass, and sparkle-trail star | https://opengameart.org/content/arcade-platformer-assets | GrafxKid; background removal by this project | CC0 1.0 |
| `wings_fairy.png` | Fairy wings back accessory (18x12 px), original 16x16-grid pixel art for Lily's `BackSocket` | Original asset created in this repository | This project | CC0 1.0 |
| `sunflower_wreath.png` | Birthday wreath head accessory (12x6 px, red/yellow/purple flowers), original 16x16-grid pixel art for Lily's `HeadSocket` (`outfit_sunflower`) | Original asset created in this repository | This project | CC0 1.0 |
| `sunflower_necklace.png` | Mom's Sunflower Necklace parent clue illustration (16x16 px), original 16x16-grid pixel art for `CluePopup` | Original asset created in this repository | This project | CC0 1.0 |
| `pegasus.png` | Winged Pegasus creature sprite (32x24 px), original 16x16-grid pixel art for Cavern 4's `PegasusAltar` | Original asset created in this repository | This project | CC0 1.0 |
| `straw_hat_clue.png` | Dad's Straw Hat parent clue illustration (16x16 px), original 16x16-grid pixel art for `CluePopup` and `PauseMenu` Memory Locket | Original asset created in this repository | This project | CC0 1.0 |
| `pink_cloud_tiles.png` | Walkable one-way Pinkish Cloud Platform tileset (48x16 px, 3×16x16 left/mid/right tiles), original 16x16-grid pixel art for negative-Y Glade canopy | Original asset created in this repository | This project | CC0 1.0 |
| `wings_pegasus.png` | Feathered Pegasus wings back accessory (18x12 px), original 16x16-grid pixel art for Lily's `BackSocket` | Original asset created in this repository | This project | CC0 1.0 |
| `cloud_bow.png` | Fluffy pink-cloud hair bow head accessory (12x6 px), original 16x16-grid pixel art for Lily's `HeadSocket` | Original asset created in this repository | This project | CC0 1.0 |

## In-engine art (drawn in code / scene polygons, no files under `assets/`)

| Object | What it is | Source | Author | License |
| :--- | :--- | :--- | :--- | :--- |
| Silver `CrystalMirror` | Grey stone pedestal, silver-grey frame, bright reflective face and static white diagonal highlight (`scenes/objects/CrystalMirror.tscn`) | Original, drawn with `Polygon2D` at the 16x16 grid scale | This project | CC0 1.0 |
| Rainbow skylight beam | Cavern 4's `SkylightGlow` after the Pegasus rescue: six translucent rainbow bands in the light-beam palette plus a soft white core, fading into the Pegasus aura at its base and shooting up to zap the Hat, continued up Cavern 5's backdrop as `PegasusBeam` (`scripts/objects/RainbowBeam.gd`) | Original, drawn in code | This project | CC0 1.0 |
| `SunSymbol` | Shared disk-with-8-rays sun for `SunCrystal` and `SunDoor` (muted gold when dark, bright gold with halo when lit; `scripts/objects/SunSymbol.gd`) | Original, drawn in code at the 16x16 grid scale | This project | CC0 1.0 |
| Beam direction pulses | Small rainbow pixel dots travelling along every `LightEmitter` beam segment (`scripts/objects/LightEmitter.gd`) | Original, drawn in code at the 16x16 grid scale | This project | CC0 1.0 |
| `StormCloud` | Puffy purple storm cloud behind Cavern 4's `CavernStormHat` and over each `CeilingSpotlight`, darkening while a strike is telegraphed (`scripts/boss/StormCloud.gd`) | Original, drawn in code at the 16x16 grid scale | This project | CC0 1.0 |
| Spotlight bolt | Pale-yellow zigzag lightning bolt shown down a `CeilingSpotlight` column on every strike (`scripts/boss/CeilingSpotlight.gd`) | Original, drawn in code (`Line2D`) at the 16x16 grid scale | This project | CC0 1.0 |
| `FleeingHat` | The Wizard's Hat speeding off left above Room 5's sky landing (`scenes/objects/FleeingHat.tscn`; polygons copied from the Room 6 `WizardHat`) | Original, drawn with `Polygon2D` and in code at the 16x16 grid scale | This project | CC0 1.0 |
| Vault arch | Cavern 3's `VaultArch` into the Star-Ride Prism Vault, a straight copy of Room 3's `StarShrineArch` polygons and purple/gold colours (`scenes/world/Cavern3.tscn`); and Cavern 6's two return arches (`EntryArch`, `TreasureArch`), polygons copied from Room 6's `ReturnArch` and recoloured crystal blue (`scenes/world/Cavern6.tscn`) | Original, drawn with `Polygon2D` at the 16x16 grid scale | This project | CC0 1.0 |
| `PitLip` | Half-tile icy crystal lips under Cavern 6's tunnel ceiling on both sides of the block (`PitLip` over the tunnel tile and pit mouth, `TunnelLip` over the tunnel tile west of the block), with a white glint (`scenes/world/Cavern6.tscn`) | Original, drawn with `Polygon2D` at the 16x16 grid scale | This project | CC0 1.0 |
| `PrismChest` | Cavern 6's Rainbow Prism Trail chest: reuses `TreasureChest.tscn` and the `glade_tiles.png` sparkle-star region as its reward icon (no new file) | Reuse of `scenes/objects/TreasureChest.tscn` and `glade_tiles.png` (see Sprites) | GrafxKid; scene by this project | CC0 1.0 |
| Rainbow Prism Trail | `trail_prism` sparkle trail: the `glade_tiles.png` star particle tinted by a red-to-violet rainbow colour ramp over its lifetime (`OutfitCatalog.make_rainbow_ramp`, `scripts/player/DressUpController.gd`) | Original colour ramp in code over the existing `glade_tiles.png` star | GrafxKid (star); ramp by this project | CC0 1.0 |
| `FallenRocks` | Pile of stacked rounded grey-brown boulders with dark outlines and small highlights (no cracks or crystal tint) that falls into Cavern 4's doorway back to Cavern 3 after the Pegasus rescue (`scripts/objects/FallenRocks.gd`, `scenes/objects/FallenRocks.tscn`) | Original, drawn in code at the 16x16 grid scale | This project | CC0 1.0 |
| `CloudPegasus` rainbow | Small six-band 1px rainbow arch around Pegasus on Room 5's pink cloud, in the light-beam palette (`scripts/objects/CloudPegasus.gd`; Pegasus itself reuses `pegasus.png`) | Original, drawn in code at the 16x16 grid scale | This project | CC0 1.0 |

## Fonts (`assets/fonts/`)

| File | What it is | Source URL | Author | License |
| :--- | :--- | :--- | :--- | :--- |
| `Rubik-Variable.ttf` | Rubik variable font (Latin + Hebrew with Nikud), default UI font | https://fonts.google.com/specimen/Rubik (file: https://github.com/google/fonts/tree/main/ofl/rubik) | The Rubik Project Authors (https://github.com/googlefonts/rubik) | SIL Open Font License 1.1 |
| `OFL.txt` | License text shipped with Rubik | https://github.com/google/fonts/blob/main/ofl/rubik/OFL.txt | The Rubik Project Authors | SIL Open Font License 1.1 |

## Audio (`assets/audio/`)

| File | What it is | Source URL | Author | License |
| :--- | :--- | :--- | :--- | :--- |
| `jump.mp3` | Jump boing SFX (`phaseJump1.mp3` from "63 Digital sound effects") | https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc | Kenney (https://kenney.nl) | CC0 1.0 |
| `dash.mp3` | Unicorn Dash swoosh SFX (`phaserUp4.mp3` from "63 Digital sound effects") | https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc | Kenney (https://kenney.nl) | CC0 1.0 |
| `wall_shimmer.mp3` | Cracked Crystal Wall shimmer hint SFX (`highUp.mp3` from "63 Digital sound effects") | https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc | Kenney (https://kenney.nl) | CC0 1.0 |
| `wall_shatter.mp3` | Cracked Crystal Wall shatter SFX (`spaceTrash3.mp3` from "63 Digital sound effects") | https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc | Kenney (https://kenney.nl) | CC0 1.0 |
| `chime.mp3` | Sparkle chime SFX for MoonButton lock, Reset Chime, Dress-Up equip, and golden clue line (`twoTone2.mp3` from "63 Digital sound effects") | https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc | Kenney (https://kenney.nl) | CC0 1.0 |
| `chest_open.mp3` | Treasure chest reward fanfare SFX (`powerUp7.mp3` from "63 Digital sound effects") | https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc | Kenney (https://kenney.nl) | CC0 1.0 |
| `dizzy_poof.mp3` | Non-punishing Dizzy Poof / puff-cloud recovery SFX (`phaserDown2.mp3` from "63 Digital sound effects") | https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc | Kenney (https://kenney.nl) | CC0 1.0 |
| `zap.mp3` | Wizard's Enchanted Hat magic zap SFX (`zap1.mp3` from "63 Digital sound effects") | https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc | Kenney (https://kenney.nl) | CC0 1.0 |
| `teleport.mp3` | Fairy Arch magical warp SFX (`powerUp11.mp3` from "63 Digital sound effects") | https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc | Kenney (https://kenney.nl) | CC0 1.0 |
| `crunch_bite.ogg` | Crunchy apple bite SFX when feeding the freed Unicorn (`apple_bite.ogg`) | https://opengameart.org/content/apple-bite | AntumDeluge (from Freesound #333825) | CC0 1.0 |
| `flutter.mp3` | Pegasus Double Jump & Glide flutter SFX (`phaseJump3.mp3` from "63 Digital sound effects") | https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc | Kenney (https://kenney.nl) | CC0 1.0 |
