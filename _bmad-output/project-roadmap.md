# Project Roadmap: Lily's Magical Adventure (*המסע הקסום של לילי*)

> **Genre:** Combat-Free 2D Fairy-Tale Metroidvania  
> **Target Audience:** Girls ages 6–10 (Israel launch — Hebrew-first with Nikud, optional English later)  
> **Team & Engine:** Solo developer · Godot 4.7.2 (GDScript, Compatibility renderer) · Free internet art & audio assets

---

## 1. Game Vision & Design Pillars

Lily (*לילי*) travels into a magical fairy-tale land to rescue her parents from a petrification curse cast by an evil wizard. Instead of combat, health bars, or ammo pickups, the game centers on **exploration, gentle environmental puzzles, rescuing magical creatures in trouble, and collecting dress-up outfits**.

### Core Pillars
1. **Zero Combat, Real Emotional Stakes:** No swords, no violence, no "Game Over" screens. Tension comes from rescuing fairy-tale creatures in distress and outsmarting playful wizard traps. Fail states are cute and instant (a dizzy-poof back to the last safe ledge, or a puff-cloud catching Lily if she falls) with locked puzzle progress preserved.
2. **Classic Metroidvania Wonder — Kid-Friendly Clarity:** Every rescued creature unlocks progression into the next area and rewarding secrets across earlier areas. Clear visual signifiers (cracked crystal walls, dreamy pinkish sky-clouds above the glade, the Castle across Room 1's lake) replace opaque backtracking.
3. **Dress-Up as the Collectible Loop:** Instead of health or ammo upgrades, hidden and mastery chests reward hair/dress palettes, crowns, wreaths, wings, and sparkle trails that Lily can mix and match live at her Room 1 Dress-Up Mirror.
4. **Heartwarming Deduction Finale:** Each rescued creature grants an illustrated **parent memory clue** (**3 mandatory clues** total — Mom's Sunflower Necklace, Dad's Straw Hat, and Mom's Star Hair Bow) stored in Lily's **Memory Locket** alongside the **World Map** in the **Pause Menu** (`Esc` / `M` / `Tab`). In the final Hall of Statues, decoy statues share *some* traits, and Lily must identify the real parents who match all three.
5. **Hebrew-First & Age-Bridging (6 vs. 10):** Minimal text paired with clear visual camera storytelling (zero reading while dodging active hazards). All Hebrew dialogue uses **Nikud (ניקוד)** and rounded fonts for 6–7-year-olds, while **post-biome-proof optional mastery rooms** give 9–10-year-olds deep puzzle challenges that cannot be cheesed with later movement powers.

### Explicit Non-Goals (Scope Guardrails)
- No combat, enemy HP, or player health bars.
- No separate indoor Hub Cottage scene (Room 1 serves as home base, paired with the anywhere Pause Menu Locket & Map).
- No playable underwater `Swimming` physics state (Room 1's Enchanted Lake remains scenic vista; Cloudy Peaks' sea is background only; the rescued Mermaid grants the **Song** and ferries Lily to the Castle from Room 1's Lakeshore Flower Pier).
- No custom hand-drawn frame-by-frame wardrobe animations (use the 3-layer palette-swap + socket + particle system).
- No English translation work until the final polish phase (strings live in CSV keys from Day 1).
- Strict one-biome-per-playtested-phase cadence — each biome passes a real kid playtest before the next biome begins.

---

## 2. World & Metroidvania Progression

```mermaid
flowchart LR
    B1["Phase 1 — Biome 1: Sunlit Glade Hub<br/>(Star Blocks + Star-Ride + Shrine of Stars + Wizard Hat)<br/>Unlocks: Unicorn Dash + Clue #1"]
    B2["Phase 2 — Biome 2: Crystal Caverns<br/>(Fixed 45° Dash-Mirrors + Live Beams + Star-Ride Vault + Cursed Pegasus)<br/>Unlocks: Double Jump & Glide + Clue #2"]
    SKY["Sunlit Glade Upper Pink-Cloud Canopy<br/>(Cavern Sky-Shaft reveals walkable pink clouds;<br/>2-sec Double-Jump shortcut from Room 1 Mirror)"]
    B3["Phase 3 — Biome 3: Cloudy Peaks<br/>(Top-Left of Room 1 -> Volcano, Steam Updrafts + Star Block Plugs + Mermaid)<br/>Unlocks: Song + Lake Ferry + Clue #3"]
    B4["Phase 4 — Biome 4: Wizard's Castle & Hall of Statues<br/>(Mermaid Ferry from Room 1 Pier -> Multi-Ability Gauntlet)<br/>Finale: 3-Clue Parent Deduction"]

    B1 -->|"Room 5 right exit"| B2
    B2 -->|"Ascend Pegasus skylight shaft"| SKY
    SKY -. "Pink clouds walkable!" .-> B1
    B1 -->|"Double-Jump pink clouds at Room 1 top-left"| B3
    B3 -. "Mermaid ride to Room 1" .-> B1
    B1 -->|"Mermaid Ferry at Room 1 Pier"| B4
```

### Biome Breakdown

| Biome | Puzzle / Gameplay Focus | Creature & Rescue "Boss" | Reward / Ability Granted | Parent Memory Clue (Creature-Granted) |
| :--- | :--- | :--- | :--- | :--- |
| **1. Sunlit Glade** *(Shipped — Phase 1)* | **Base Verb:** Push/pull/reset `StarBlock`s (step up, lock Star/Moon Buttons, shield zaps, deterministic **Star-Ride** on grounded `ר`), Room 5 Dash Practice + Fairy Arch shortcut to Room 1, and optional **Room 6: Shrine of Stars**. | **Unicorn** — Guarded by the **Wizard's Enchanted Hat** firing slow horizontal zaps (introduced by a silent visual entry camera pan). Locking **3 Buttons** banishes the Hat in a puff of smoke. | **Unicorn Dash** (smashes `CrackedWall`s & flips `CrystalMirror`s) | **Clue #1:** Mom's Sunflower Necklace (*שַׁרְשֶׁרֶת חַמָּנִיָּה*) — granted by the rescued **Unicorn** in Room 4. |
| **2. Crystal Caverns** *(Phase 2)* | **Live Light-Beam Circuits:** Unicorn-Dash fixed **45° `CrystalMirror`s** (`/` ↔ `\`) to bounce live rainbow beams into `SunCrystal`s (`SunDoor`s), paired with `StarBlock`s, `CrackedWall`s, `MoonWall`s, and an endgame-proof optional **Star-Ride Prism Vault**. | **Pegasus** — Curled on a raised translucent crystal dais at the bottom of a tall amphitheater while the **Wizard's Hat** looms at the top skylight hammering dark lightning straight down (`↓`). Lily routes **3 rainbow beams at once** (`→` Left, `←` Right, `↑` Under-Altar) with storm escalation saved for Beam 3, blasting the Hat out the skylight. | **Double Jump & Glide** (ascends cavern sky-shaft onto **walkable Pinkish Cloud Platforms** across taller Glade rooms & reaches Room 1's top-left Biome 3 entrance) | **Clue #2:** Dad's Straw Hat (*כּוֹבַע קַשׁ*) — granted by the rescued **Pegasus**. |
| **3. Cloudy Peaks** *(Phase 3)* | **Steam Updrafts + Star Block Plugs:** Entered from **top-left of Room 1** via pink clouds. A volcano: magma glows in the background, out of reach, and heats the steam that makes the clouds. Lily plugs leaks with `StarBlock`s so the rerouted steam becomes an updraft she glides on, and dashes through cracked rocks that block vents, trembling like boiling-pot lids. Some platforms are clouds over the mountainside. Rooms run **right to left**. Half gusts appear only in the optional mastery room. | **Mermaid** — Tormented in the sea behind the last shore by **3 magic sharks the Wizard's Hat conjures**. Each updraft Lily causes blows the Hat back and weakens it, so 1 shark disappears; the third blows it into the castle. | **Song** (wakes petrified things for good; first use: stone mushrooms that turn bouncy) + **ride to Room 1** and **Enchanted Lake Ferry** at Room 1's Flower Pier | **Clue #3:** Mom's Star Hair Bow (*פַּפְּיוֹן כּוֹכָב*) — granted by the rescued **Mermaid**. |
| **4. Wizard's Castle** *(Phase 4)* | **Multi-Ability Finale:** Rescued Mermaid ferries Lily across Room 1's scenic Enchanted Lake (and back anytime) into a celebratory castle puzzle gauntlet combining **Star Blocks + Star-Ride + Unicorn Dash + Mirror Beams + Pegasus Flight + the Song** (petrified blocks and mirrors to reach and wake). | **Hall of Statues Deduction Finale:** Lily compares her **Memory Locket** with the statues (decoys match 1–2 traits; only her real parents match all 3) and sings to one. A decoy was always stone, so the Song fails: it mocks her, the room goes black, and the statues change order. | Victory Celebration & Full Wardrobe Free-Play | Uses all **3 Clues** together (guaranteed collected from the 3 rescued creatures). |

### The 3 Parent Memory Traits (Hall of Statues Deduction)
Granted mandatorily by the 3 rescued creatures so Lily can never be soft-blocked at the Castle, with high-contrast silhouettes that read cleanly on small 2D statue sprites:
1. **Mom — Sunflower Necklace** (*שַׁרְשֶׁרֶת חַמָּנִיָּה*) — Granted by the **Unicorn** (Biome 1, Room 4).
2. **Dad — Straw Hat** (*כּוֹבַע קַשׁ*) — Granted by the **Pegasus** (Biome 2, Pegasus Grand Chamber).
3. **Mom / Family — Star Hair Bow** (*פַּפְּיוֹן כּוֹכָב*) — Granted by the **Mermaid** (Biome 3, the shore).

---

## 3. Controls, Technical Architecture & Asset Rules (Godot 4.7.2)

### Kid-Friendly Control Scheme (Five Actions Plus the Map)
Keep gameplay buttons to **five actions plus the map** (`INV-2`): jump, interact, dash, reset, song. Double Jump and Glide share `Jump`, and Mirror Flipping shares `Unicorn Dash`:

| Action | Keyboard (Primary) | Gamepad (Optional) | Notes |
| :--- | :--- | :--- | :--- |
| **Move** | Arrow Keys or `WASD` | Left Stick / D-Pad | Forgiving horizontal ground & air acceleration. |
| **Jump / Double Jump / Glide** | `Space` (`W` / `Up`) | `A` / Cross | Tap to jump; hold while descending (`velocity.y > 0`) to Glide; tap mid-air (even out of Glide) for Double Jump. |
| **Grab / Push / Pull / Interact** | `E` (`ק`) or `Shift` | `X` / Square | Hold while grounded to push/pull `StarBlock`; tap for Dress-Up Mirror, signs, arches, pier, or NPCs. |
| **Unicorn Dash / Mirror Flip** | `K` (`ל`); `Z` (`ז`) also dashes until Phase 3 moves it to the Song | `B` / Circle | Short rainbow burst (1 air-dash per floor touch); shatters `CrackedWall`s and bounce-flips fixed 45° `CrystalMirror`s (`/` ↔ `\`). |
| **Song** *(Phase 3)* | `Z` (`ז`) | Right shoulder | Wakes petrified things within range, for good. Granted by the Mermaid. |
| **Reset Chime (Grounded)** | `R` (`ר`) | `Y` / Triangle | Grounded-only (`is_on_floor()`): returns unpinned `StarBlock`s to pedestals; standing on a displaced unpinned block performs a **Star-Ride** to its pedestal. |
| **Pause / Locket & Map** | `Esc`, `M`, or `Tab` | `Start` / `Select` | Opens the Pause Overlay housing **Memory Locket**, **Visited-Room World Map**, and **Manual Save Slots** (pauses hazards/input cleanly). |

### Core Systems & Design Laws
- **Movement & Push-Blocks:**
  - `Player` (`CharacterBody2D`): modularized movement (`Idle/Run`, `Jump`, `PushPull`, `DizzyPoof`, `Dash`, plus Phase 2 `DoubleJump` & `Glide`; no `Swim` state).
  - `StarBlock` (`CharacterBody2D`, **never `RigidBody2D`**): deterministic horizontal push/pull, permanent locking on `MoonButton`s, grounded-only `ר` Reset Chime, and deterministic **Star-Ride** (`>= 48px` solid vertical headroom above every `ResetPedestal`).
- **Live Light Beams & Fixed 45° Crystal Mirrors (Phase 2):**
  - Axis-aligned (`90°`) recursive `RayCast2D` bounce chain (capped at 5 bounces) rendered with an additive translucent `Line2D`.
  - **Collision mask rule:** Beams collide with solid `world` (`TileMapLayer`, `MoonWall`, closed `SunDoor`), `star_block`, `cracked_wall`, `CrystalMirror`, and `SunCrystal`, and **pass harmlessly through `player` (layer 2) and `one_way` ledges/clouds (layer 7)**.
  - **Fixed `CrystalMirror`s:** Stationary grid-aligned 45° crystal prisms flipped `/` ↔ `\` exclusively by `Unicorn Dash` (crisp bounce-stop + chime; zero pixel-fussy pushing).
  - **Anti-Softlock `SunDoor` Law:** Live `SunCrystal`s hold `SunDoor`s open only while lit. A `ResetPedestal` may block a required beam *only* if advancing requires permanently pinning its `StarBlock` on a `MoonButton`, or any `SunDoor`-gated space provides an always-open one-way return path. Closing `SunDoor`s never entomb Lily or a block.
- **Post-Biome-Proof Optional Mastery Vaults:**
  - Optional challenge rooms for 9–10-year-olds never rely on jump height or gap width alone; puzzle gates use solid geometry, `>= 160px` deep 1-tile shafts, `MoonWall`s, and enclosed `SunDoor` airlocks so returning with Double Jump, Glide, or Dash cannot cheese the solution.
- **Boss Camera-Pan Micro-Cutscenes & Screen-Space HUD:**
  - Shared `RoomBase.play_camera_pan()` freezes hazards (`input_enabled = false`) for brief visual boss staging (Room 4's silent Unicorn reveal; Pegasus's entry sweep, text-free Beam-2 storm rage + demo spotlight strike, and Beam-3 skylight blast) — **zero reading ever occurs under active hazard pressure**.
  - Room banners live in a shared screen-space `CanvasLayer` HUD so wide or tall rooms never scroll controls reminders off the `480×270` viewport.
- **Persistence & World Map (Phase 2 → Phase 3):**
  - Silent `autosave` on room transitions and progression unlocks, plus **2 manual save slots** (`user://saves/`), paired with a vocalized Hebrew Title / Continue overlay.
  - Pause Menu (`Esc` / `locket_map`) displays the 3-slot **Memory Locket** and a color-coded **Visited-Room World Map** (no unopened-chest markers; the Pearl Treasure Compass was cut).
- **Pinkish Cloud One-Way Canopy:**
  - Selected Sunlit Glade rooms expand upward into negative Y (`camera_bounds.position.y < 0`) without shifting `y = 224` ground layouts. **Every** pinkish cloud in the game is walkable `one_way` (layer 7) terrain (each glade room's lowest cloud is out of `~57px` single-jump reach from its tallest standing surface, so it stays head-bonk-free in Phase 1, and within `~114px` Double Jump). Cavern 5's sky-shaft lands Lily on a cloud above Room 5, and a cloud lane crosses Rooms 5 to 1 to Room 1's top-left Cloudy Peaks terrace.
- **Asset-Friendly 3-Layer Dress-Up & Hebrew RTL:**
  - Single base character sprite + `palette_swap.gdshader` + `HeadSocket`/`BackSocket` `Marker2D`s + `GPUParticles2D` trails managed via `OutfitCatalog`.
  - All player-facing text in `localization/strings.csv` (`he` with Nikud, `LAYOUT_DIRECTION_LOCALE`, rounded SIL OFL font, `CREDITS.md` attribution for every CC0/free asset).

---

## 4. Phased Development Roadmap

### Phase 1: The Unicorn Vertical Slice — *COMPLETED (`5/5` Age-7 Playtest)*
- Shipped Godot 4.7.2 project (`480×270` pixel-art viewport, crisp Rubik Hebrew Nikud RTL UI, CC0 sprites & SFX logged in `CREDITS.md`).
- Shipped Rooms 1–5 of Sunlit Glade + optional **Room 6: Shrine of Stars**, kinematic `StarBlock` + deterministic **Star-Ride**, `WizardHat` Unicorn Rescue Boss, `CrackedWall` Unicorn Dash backtrack, Room 1 3-layer Dress-Up Mirror, and 4 automated headless test suites (`smoke_test`, `story2_test`, `story3_test`, `story4_test`).
- Passed the age-7 kid playtest gate at `5/5` unassisted (`OKR-1` **Excellent**).

---

### Phase 2: Persistence, Crystal Caverns & Pink-Cloud Canopy — *COMPLETED (`4/5` Age-7 Playtest)*
**Goal:** Add save/load + the Pause Menu Locket & Map, build Crystal Caverns (Caverns 1–5 + optional Star-Ride Prism Vault) culminating in the 3-beam Cursed Pegasus rescue for **Double Jump & Glide**, and loop out onto Sunlit Glade's walkable **Pinkish Cloud Canopy** up to Room 1's Biome 3 threshold.

1. **Persistence, Pause Locket/Map & HUD Polish:**
   - Grounded-only `ר` (`is_on_floor()`), shared screen-space `CanvasLayer` room banner HUD, and shared `RoomBase.play_camera_pan()` (adding Room 4's silent visual first-entry Unicorn reveal).
   - Disk save/load (`autosave` + 2 manual save slots in `user://`) with vocalized Hebrew Title / Continue flow.
   - `Esc` / `M` / `Tab` Pause Menu housing the 3-slot **Memory Locket**, color-coded **Visited-Room World Map** (without chest tracker icons yet), and manual save/load controls.
2. **Crystal Caverns Core Light Engine & Caverns 1–3:**
   - Free `16×16` crystal cavern tileset, Pegasus sprite, and Phase 2 cosmetics logged in `CREDITS.md`.
   - Open Room 5's right boundary into **Cavern 1 (Crystal Threshold)** — a one-time text mirror tutorial on first entry (re-readable at its sign, like Room 2's block tutorial), 1 fixed Dash-flipped silver `CrystalMirror` with a `ז`/`ל` dash prompt, 1 `SunCrystal`/`SunDoor` pair sharing a sun symbol, and a high ceiling chest teasing flight.
   - Caverns 1–3 beams fall from ceiling emitters and carry color pulses traveling in the light's direction through every bounce; Caverns 1–5 show no top banner.
   - **Cavern 2 (Shattered Prism Hall)** & **Cavern 3 (Star & Sun Crossing)** combining `CrackedWall`s, live `SunDoor` toggles with one-way return drops, and `StarBlock` → `MoonButton` light-path unlocking (`ר`-proof by construction), with zero premature Hat cameo.
3. **Cursed Pegasus 3-Beam Boss, Double Jump & Glide, and Pink-Cloud Loop:**
   - **Cavern 4 (Pegasus Grand Chamber):** Pegasus on a raised translucent crystal dais (`→` Left, `←` Right, `↑` Under-Altar facets) beneath the skylight-blocking **Wizard's Hat** firing constant downward lightning (`↓`) with floor spark-ripples, `MoonWall`-gated beams, **Beam-3-only ceiling-spotlight storm escalation**, and 3 frozen-hazard camera-pan micro-cutscenes → unlocks **Double Jump & Glide** + **Clue #2: Dad's Straw Hat**.
   - Cavern 4 storm dressing: a purple storm cloud behind the Hat and over every ceiling spotlight, a lightning bolt on every strike, and longer boss-pan holds (Room 4's Unicorn reveal lengthened too, but less).
   - **After the rescue:** Pegasus says he is free and gives his feather, then shares his Dad's Straw Hat memory (clue popup) and a push to follow the Hat up; fallen rocks block Cavern 4's doorway back to Cavern 3 until Lily lands above Room 5.
   - **Cavern 5 (Skylight Ascent Shaft) & Taller Negative-Y Sunlit Glade:** Practice Double Jump & Glide up the blasted skylight shaft to land on a **walkable one-way Pinkish Cloud Platform** above **Room 5**, where the Hat flees left and Pegasus then lives in a small rainbow on Room 5's clouds. A cloud lane crosses Rooms 5 to 1 to Room 1's top-left *"Cloudy Peaks coming soon"* terrace (plus Room 1's left **Lakeshore Flower Pier** foreshadowing the Mermaid); Room 5's interact-button sky arch leads back to Cavern 5.
4. **Optional Star-Ride Prism Vault & Phase 2 Kid-Playtest Gate:**
   - Endgame-proof optional vault off Cavern 3: wordless **1-tile-wide, `160px+` deep pit tutorial** (pedestal plugs pit lip; grounded `ר` Star-Rides Lily out) + **2-block enclosed crystal airlock puzzle** immune to Double Jump & Glide, rewarding the **Rainbow Prism Trail**.
   - Run the Phase 2 kid playtest observing mirror-flip discovery, boss readability, pink-cloud aha moment, and map/save comfort.

---

### Phase 3: Biome 3 — Cloudy Peaks & Mermaid Rescue *(Strict Playtest Gate)*
**Goal:** Cross a steaming volcano from Room 1's pink-cloud staircase to the sea on its far side, rescue the Mermaid, fill the Memory Locket (3/3), and unlock the **Song** and the **Enchanted Lake Ferry**.

1. **Greybox First:**
   - One leak and updraft, then the mastery room (`scenes/greybox/SteamPlaytest.tscn`). Both were playtested with a 7-year-old and adjusted (`phase3-greybox-playtest-results.md`).
2. **Steam Mechanics & 6 Rooms:**
   - Two rooms climbing up, the summit with its view of sea and castle, two gliding down, and the shore, which is the boss room; plus an optional mastery room.
   - The first obstacle is a gap with two working vents (a short plume, then a tall one) and puff clouds instead of a floor (dizzy, back to the start ledge, like Room 5), so only a held glide crosses it. Falling in steam gives the second jump back. Next, a bird asleep on a weak vent rises when the first leak is plugged. Steam looks like a warm bath: pink rock, soft puffs.
   - The leaks are natural cracks. On the main path a plug always makes the updraft bigger. Blocks lock only on a button, never in a leak; `ר` brings them back and the leak reopens. Rooms have no way to fall out of the world.
   - Rooms run right to left, unlike all earlier ones. Some platforms are clouds floating over the mountainside, clearly different from the puff clouds that make Lily dizzy.
   - A cracked rock blocking a vent trembles like the lid of a boiling pot until Lily dashes through it. What a dash breaks stays broken; `ר` never brings it back.
   - Star-Ride is never needed on the main path. Mastery room only: half gusts, using Star-Ride to reopen a plug. Reward: a cloud trail in various colors.
3. **Shore Boss & Rewards:**
   - The Hat appears only here, and visibly conjures the 3 sharks. Three updrafts, each started by dashing through a cracked rock, weaken it and blow it into the castle. Sharks leap at the Mermaid, never at Lily, who is always on dry land.
   - The Mermaid grants **Clue #3 (Mom's Star Hair Bow)** and the **Song**, and offers a ride to Room 1, where she waits at the **Lakeshore Flower Pier**.
4. **Song & Stone Mushrooms:**
   - `ז` sings and `ל` dashes; the dash loses `ז` at the start of the phase.
   - Stone mushrooms are pure background until the Song wakes them, then bouncy. Each reward mushroom must reach a place that double jump, glide and dash cannot reach in that room. One on the shore, which the Mermaid wakes herself to demonstrate the Song, 2 in the caverns and 2 more on the peak where rooms have fitting spots; none in the glade unless a good place is found. Rewards are optional.
   - Extra mushrooms on the peak make the way back on foot from the shore to Room 1, bypassing unsolved puzzles. The ride stays available too.

---

### Phase 4: Wizard's Castle Gauntlet & Hall of Statues Finale
**Goal:** Deliver the multi-ability puzzle finale and emotional family reunion from title screen to credits.

1. **Mermaid Lake Ferry & Castle Gauntlet:**
   - Talk to the Mermaid at Room 1's Flower Pier for a fairy-tale ferry transition to the Castle Courtyard (with anytime return ferry to Room 1's Mirror).
   - 3–4 joyful multi-ability rooms with petrified **Star Blocks** and **Crystal Mirrors**: reach them so they are in range of the Song, wake them, then use them to open the next room. A stone mirror does not reflect light. Woken things stay awake for good.
2. **Hall of Statues Deduction Finale:**
   - Statues share one look and stand far enough apart that two are never in Song range. `ק` shows a statue's finer details; decoys match 1–2 clues, only Lily's real parents match all 3.
   - Wrong guess: the decoy, an enchanted statue that was always stone, mocks the player, the room turns black, and the statues change order. Right guess: un-petrification reunion cutscene, credits, and full wardrobe free-play.

---

### Phase 5: Polish, Accessibility, English Toggle & Launch
**Goal:** Tune across ages 6–10, add optional English toggle, and publish clean Windows + single-threaded HTML5 builds to itch.io.

1. **Audio & Fairy-Tale Juice:** Biome background music, musical chord progressions on solved circuits, and celebratory creature animations.
2. **Accessibility & Cross-Age Playtesting:** Optional **"Sparkle Guide" firefly** toggle; full-game playtests with both a 6–7-year-old and a 9–10-year-old.
3. **English Localization & Release:** Fill the `en` column of `localization/strings.csv`, add `עברית / English` toggle on Title/Pause screens, and ship **Windows** + **single-threaded Web (HTML5)** builds on **itch.io**.
