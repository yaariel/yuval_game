# Project Roadmap: Lily's Magical Adventure (*המסע הקסום של לילי*)

> **Genre:** Combat-Free 2D Fairy-Tale Metroidvania  
> **Target Audience:** Girls ages 6–10 (Israel launch — Hebrew-first with Nikud, optional English later)  
> **Team & Engine:** Solo developer · Godot 4 · Free internet art assets

---

## 1. Game Vision & Design Pillars

Lily (*לילי*) travels into a magical fairy-tale land to rescue her parents from a petrification curse cast by an evil wizard. Instead of combat, health bars, or ammo pickups, the game centers on **exploration, gentle environmental puzzles, rescuing magical creatures in trouble, and collecting dress-up outfits**.

### Core Pillars
1. **Zero Combat, Real Emotional Stakes:** No swords, no violence, no "Game Over" screens. Tension comes from rescuing fairy-tale creatures in distress and solving playful wizard traps. Fail states are cute and instant (a dizzy-poof back to the ledge, or a puff-cloud catching Lily if she falls) with locked puzzle progress preserved.
2. **Classic Metroidvania Wonder — Kid-Friendly Clarity:** Every new creature ability unlocks both the next biome and shiny, visible secrets in earlier areas. Clear visual signifiers (cracked crystal walls, sky-high ribbons, the Castle across the lake) replace opaque backtracking.
3. **Dress-Up as the Collectible Loop:** Instead of health or ammo upgrades, hidden chests reward hair/dress colors, crowns, bows, wings, and rainbow sparkle trails that Lily can mix and match at her Dress-Up Mirror.
4. **Heartwarming Deduction Finale:** Throughout the adventure, each rescued creature grants an illustrated **parent memory clue** (**3 mandatory clues** total — e.g., Mom's Sunflower Necklace, Dad's Straw Hat, and Clue #3) stored in Lily's **Memory Locket** (accessible alongside the world map in the **Pause Menu**). In the final Hall of Statues, decoy statues share *some* traits, and Lily must identify the real parents who match all three.
5. **Hebrew-First & Age-Bridging (6 vs. 10):** Minimal text paired with rich illustrations. All Hebrew dialogue uses **Nikud (ניקוד)** and rounded, kid-friendly fonts so 6–7-year-olds can read comfortably without blocking 9–10-year-olds' pacing.

### Explicit Non-Goals (Scope Guardrails)
- No combat, enemy HP, or player health bars.
- No custom hand-drawn frame-by-frame wardrobe animations (use the 3-layer asset-friendly dress-up system instead).
- No English translation work during Phase 1 (deferred to Phase 4, while keeping strings in CSV keys from Day 1).
- No Phase 2 biome work until Phase 1 is playable start-to-finish and playtested with a child.

---

## 2. World & Metroidvania Progression

```mermaid
flowchart LR
    B1["Biome 1: Sunlit Glade Hub<br/>(Star Blocks + Wizard Hat Boss + Room 5 Dash Practice)<br/>Unlocks: Unicorn Wall-Break Dash + Clue #1"]
    B2["Biome 2: Crystal Caverns<br/>(45° Mirror Beams + Cursed Pegasus)<br/>Unlocks: Double Jump & Glide + Clue #2"]
    B3["Biome 3: Cloudy Peaks<br/>(Sky-Platforming + Rainbow Waterfalls)<br/>Unlocks: Mermaid Swimming + Clue #3"]
    B4["Biome 4: Enchanted Lake & Castle<br/>(Lake Crossing + Hall of Statues)<br/>Finale: 3-Clue Parent Deduction"]

    B1 -->|"Break cracked crystal walls"| B2
    B2 -. "Loop: High Sky Shaft onto Glade treetops" .-> B1
    B1 -->|"Ascend to sky via Double Jump & Glide"| B3
    B3 -. "Loop: Rainbow Waterfall splashdown into Lake" .-> B1
    B1 -->|"Swim across the Enchanted Lake"| B4
```

### Biome Breakdown

| Biome | Puzzle / Gameplay Focus | Creature & Rescue "Boss" | Ability Granted | Parent Memory Clue (Creature-Granted) |
| :--- | :--- | :--- | :--- | :--- |
| **1. Sunlit Glade** | **Base Verb:** Push/pull/reset Star Blocks (reach ledges, hold buttons, block hazards) + Room 5 Dash Practice looping back to Room 1 via a Fairy Arch. | **Unicorn** — Guarded by the **Wizard's Enchanted Hat** firing slow, telegraphed horizontal zaps. Lily uses Star Blocks to shield, climb, and lock **3 Moon Buttons**; the Hat spins away in a cartoon puff of smoke. | **Wall-Break Dash** (smashes cracked crystal walls) | **Clue #1:** Mom's Sunflower Necklace (*שַׁרְשֶׁרֶת חַמָּנִיָּה*) — granted by the rescued **Unicorn** in Room 4. |
| **2. Crystal Caverns** | **Light-Beam Puzzles:** Push fixed **45° Mirror Blocks** and **Unicorn-Dash** cracked crystal walls blocking light paths; upper sky shaft loops back onto Sunlit Glade treetops. | **Pegasus** — Weakened by a dark curse in a grand chamber. Lily solves 3 light paths so **3 rainbow beams converge on the Pegasus at once** to lift the curse. | **Double Jump & Glide** (reaches high chests in Biomes 1–2 + ascends to Biome 3) | **Clue #2:** Dad's Straw Hat (*כּוֹבַע קַשׁ*) — granted by the rescued **Pegasus**. |
| **3. Cloudy Peaks** | **Joyful Platforming Breather (70%) + Light Glide/Dash Puzzles (30%):** Wind updrafts, bouncy rainbow clouds, soft puff-cloud safety net, and mid-air Unicorn-Dashing through cracked storm-rocks to release updrafts; Rainbow Waterfall loops down into Room 1's Enchanted Lake. | **Mermaid** — Trapped in a rainbow sky-lagoon circled by the wizard's magic sharks. Lily rides updrafts, glides between cloud-ledges, and **Unicorn-Dashes 3 cracked storm-rocks damming Rainbow Waterfalls** to wash the sharks away into bubbles. | **Swimming** (crosses wide bodies of water) | **Clue #3:** Mom's Star Hair Bow (*פַּפְּיוֹן כּוֹכָב*) / shared family trait — granted by the rescued **Mermaid**. |
| **4. Enchanted Lake & Wizard's Castle** | **Multi-Ability Finale:** The Castle sits across a wide lake visible from Room 1, unreachable even with Dash + Double Jump + Glide. **Swimming** finally crosses it into a gentle multi-ability puzzle gauntlet. | **Hall of Statues Deduction Finale:** Lily checks her illustrated **Memory Locket** (all 3 creature-granted traits) in the Pause Menu / statue overlay to inspect decoy statues and cast the Un-Petrify spell on her real parents. | Victory Celebration & Full Wardrobe Free-Play | Uses all **3 Clues** together (guaranteed collected from the 3 rescued creatures). |

### The 3 Parent Memory Traits (Hall of Statues Deduction)
Granted mandatorily by the 3 rescued creatures so Lily can never be soft-blocked at the Castle, with high-contrast silhouettes that read cleanly on small 2D statue sprites:
1. **Mom — Sunflower Necklace** (*שַׁרְשֶׁרֶת חַמָּנִיָּה*) — Granted by the **Unicorn** (Biome 1, Room 4).
2. **Dad — Straw Hat** (*כּוֹבַע קַשׁ*) — Granted by the **Pegasus** (Biome 2).
3. **Star Hair Bow / Shared Family Trait** (*פַּפְּיוֹן כּוֹכָב*) — Granted by the **Mermaid** (Biome 3).

---

## 3. Controls, Technical Architecture & Asset Rules (Godot 4)

### Kid-Friendly Control Scheme (Strict Button Budget)
Keep total active buttons to **5 core actions** so small hands (ages 6–10) never feel overwhelmed. Double Jump and Glide share the Jump button automatically:

| Action | Keyboard (Primary) | Gamepad (Optional) | Notes |
| :--- | :--- | :--- | :--- |
| **Move / Swim** | Arrow Keys or `WASD` | Left Stick / D-Pad | Full 4-way movement while Swimming. |
| **Jump / Double Jump / Glide** | `Space` | `A` / Cross | Tap to jump; tap again in air for Double Jump; hold in air to Glide. |
| **Grab / Push / Pull / Interact** | `E` or `Shift` | `X` / Square | Hold to pull/push blocks; tap for Dress-Up Mirror, NPCs, or Flip Mirror. |
| **Unicorn Dash** | `Z` or `K` | `B` / Circle | Short rainbow burst; breaks cracked walls/storm-rocks on contact. |
| **Reset Chime** | `R` | `Y` / Triangle | Poofs room's push-blocks back to pedestals (never resets locked switches). |
| **Pause Menu (Locket & Map)** | `Esc` (Phase 2) | `Start` / Menu | Houses the illustrated **Memory Locket** and picture-icon world map together (deferred to Phase 2 so Phase 1 stays focused on active play). |

### Core Systems
- **Movement & Push-Blocks:**
  - `Player` (`CharacterBody2D`): modular state machine (`Idle/Run`, `Jump`, `PushPull`, `Dash`, later `DoubleJump/Glide`, `Swim`).
  - `StarBlock` (`CharacterBody2D`, **never `RigidBody2D`**): clean horizontal push/pull transfer + a **Reset Chime** button that returns blocks to their sparkle pedestals without resetting already-locked switches.
- **Asset-Friendly 3-Layer Dress-Up System:**
  - Pick **one** charming, free 2D platformer character sprite as the base.
  - **Layer 1 — Color Swaps:** Lightweight Godot palette-swap shader for hair and dress colors (pink, lavender, gold, turquoise, rainbow).
  - **Layer 2 — Anchor Sockets:** Two `Marker2D` sockets (head & back) for pinned accessories (crowns, bows, flower wreaths, fairy wings) that require zero extra walk-cycle animation frames.
  - **Layer 3 — Sparkle Trails:** `GPUParticles2D` presets (stars, hearts, rainbows) attached to movement and dashing.
- **Light Beams (Phase 2):** Recursive `RayCast2D` bounce chain (capped at 5 bounces) rendered with a glowing `Line2D` and fixed 45° mirror blocks (`/` and `\`, or a single Flip tap).
- **Localization & RTL (Day-1 Architecture):**
  - Store all text in a Godot `TranslationServer` CSV using semantic keys (`UI_PLAY`, `UNICORN_HELP`, `CLUE_SUNFLOWER`).
  - Author **Hebrew (`he`) with Nikud** first; leave the `en` column for Phase 4.
  - Use `Control.layout_direction = LAYOUT_DIRECTION_LOCALE` and verify a rounded, Nikud-clean Hebrew font (e.g., **Rubik** or **Varela Round**) in Phase 1.

### Free-Asset, Audio & Licensing Rules
- **Prevent "Asset Soup":** Lock **one** visual scale before downloading anything — e.g., consistent `16×16` or `32×32` pixel art (nearest-neighbor filtering, integer scaling) *or* clean hand-drawn vector/HD sprites. Never mix pixel-art characters with smooth HD backgrounds.
- **Recommended Free Sources:**
  - *Visuals:* itch.io (free 2D packs), Kenney.nl (CC0), OpenGameArt.org.
  - *Fonts:* Google Fonts (**Rubik** or **Varela Round** — SIL Open Font License, strong Nikud support).
  - *Audio (start light SFX in Phase 1!):* Kenney Audio, Freesound.org (CC0 filter), OpenGameArt — prioritize joyful feedback sounds early (jump boing, sparkle chime, block slide, wall smash, waterfall splash).
- **Attribution Hygiene:** Maintain a `CREDITS.md` file in the repo root from Day 1, logging every downloaded pack's URL, author, and license (`CC0` vs. `CC-BY`) so the itch.io launch page is legally clean.

---

## 4. Phased Development Roadmap

### Phase 1: The Unicorn Vertical Slice *(Strict Playtest Gate)*
**Goal:** Ship a complete, joyful 5–10 minute playable slice in Hebrew and test it with a real 6–10-year-old before building any other biomes.

1. **Day-1 Technical Spikes:**
   - **Hebrew + Nikud Spike:** Verify Godot 4 HarfBuzz RTL layout and clean Nikud rendering in a dialogue box backed by a `TranslationServer` CSV.
   - **Asset + Dress-Up Spike:** Select free base character sprite + tileset; prove 1 palette-swap color, 1 head-socket crown, and 1 sparkle trail work cleanly while running and jumping.
2. **Core Mechanics:**
   - `Player` walk/jump feel (coyote time, jump buffering for forgiving kid-friendly platforming).
   - `StarBlock` push/pull + Reset Chime pedestal.
   - `MoonButton` (`Area2D`, stays locked once triggered) and `CrackedWall` (`StaticBody2D`).
3. **Sunlit Glade (5 Rooms):**
   - Room 1: Cozy intro + Dress-Up Mirror + visible Enchanted Lake/Castle vista + dormant **Fairy Arch** shortcut landmark.
   - Room 2: Star Block tutorial (step up + hold button) + clearly visible **Cracked Crystal Wall** guarding the **visible Outfit Piece #1 (Sunflower Wreath) chest** in the glowing cave alcove ("come back later!").
   - Room 3: Simple block-shielding puzzle introducing telegraphed magic puffs.
   - Room 4: **Wizard's Enchanted Hat Boss Room** — 1-second goofy telegraph wind-up, slow horizontal zaps, 3 Moon Buttons, cartoon puff-of-smoke defeat, **Unicorn freed → Wall-Break Dash unlocked + Parent Clue #1 (Mom's Sunflower Necklace)** with one-shot illustrated popup, followed by a floating `Z`/`K` tutorial prompt next to a rear Cracked Crystal Wall.
   - Room 5: **Dash Practice & Crystal Caverns Entry** — wide air-dash gaps (with soft puff-cloud catch), practice crystal walls, a vocalized Hebrew *"Crystal Caverns aren't ready yet"* sign, and a one-way **Fairy Arch** looping back to Room 1 → return to Room 2 to smash the Cracked Crystal Wall, claim **Outfit Piece #1**, and try it on at the **Dress-Up Mirror**.
4. **Phase 1 Gate Criteria (Kid-Playtest Observation Checklist):**
   Hand the controls to a 6–10-year-old without coaching and silently observe:
   - [ ] **Controls:** Can she move, jump, and push/pull a Star Block within 60 seconds without asking which key to press?
   - [ ] **Reading:** Does she read the vocalized Hebrew (Nikud) dialogue smoothly without squinting or skipping walls of text?
   - [ ] **Soft-Lock Safety:** If she pushes a block into a corner, does she discover/use the Reset Chime without frustration?
   - [ ] **Metroidvania Aha-Moment:** After winning Unicorn Dash, does she remember and return to smash the Cracked Crystal Wall on her own?
   - [ ] **Reward Joy:** Does she immediately try on Outfit Piece #1 at the Dress-Up Mirror and smile?

---

### Phase 2: Hub Cottage & Biomes 2–3 (Pegasus & Mermaid)
**Goal:** Expand the proven vertical slice into a connected Metroidvania world with all three creature abilities.

1. **World Hub & Persistence:**
   - Lily's **Hub Cottage** (full Dress-Up Wardrobe, illustrated **Memory Locket**, cute picture-icon world map).
   - Save/Load system (JSON or Godot `Resource`) tracking unlocked abilities, outfits, clues, and opened walls.
2. **Biome 2 — Crystal Caverns (Pegasus):**
   - Implement `RayCast2D` + `Line2D` light emitters and fixed 45° `MirrorBlock`s.
   - Build 5–7 cavern rooms combining Mirror Blocks with Unicorn Dash crystal walls.
   - Build the **Cursed Pegasus Boss Chamber** (3 converging light beams) → unlock **Double Jump & Glide**.
   - Place **Clue #2**, **Clue #4** (high backtrack secret in Biome 1 or 2), and 5–6 dress-up chests.
3. **Biome 3 — Cloudy Peaks (Mermaid):**
   - Implement **Wind Updrafts** (`Area2D` lifting Lily while gliding), **Bouncy Rainbow Clouds**, and **Soft Puff-Cloud Safety Net**.
   - Build 5–7 breezy sky rooms mixing joyful gliding with mid-air Unicorn-Dash storm-rock shortcuts.
   - Build the **Sky-Lagoon Mermaid Boss** (glide between cloud-ledges and Unicorn-Dash 3 cracked storm-rocks damming **Rainbow Waterfalls** to wash away the magic sharks) → unlock **Swimming**.
   - Place **Clue #3** and 5–6 dress-up chests (reaching 12–15 total swappable items).

---

### Phase 3: Enchanted Lake, Wizard's Castle & Statue Hall Finale
**Goal:** Deliver the emotional payoff and complete the game from title screen to credits.

1. **Swimming & Enchanted Lake Crossing:**
   - Implement forgiving, floaty **Swimming** movement state in Godot.
   - Add the **Lake Shore Fairy** who checks Lily's Memory Locket and offers a gentle hint if any of the 4 clues are still missing.
   - Build the scenic swim across the Enchanted Lake to the Castle gates.
2. **Wizard's Castle Gauntlet:**
   - 3–4 short, joyful puzzle rooms that celebrate using **Star Blocks + Unicorn Dash + Pegasus Glide + Mermaid Swimming** together.
3. **Hall of Statues Deduction Finale:**
   - Room lined with 6–8 petrified parent-pair statues; decoys match 1–3 traits, only the real parents match all 4.
   - Interactive **Memory Locket overlay** so Lily can inspect statues side-by-side against her illustrated clues.
   - Wrong guess = gentle giggle + clue sparkle highlight (zero punishment); right guess = rainbow un-petrification cutscene, family reunion, and celebratory credits!

---

### Phase 4: Polish, Accessibility, English Toggle & Launch
**Goal:** Make the game shine, verify across the full 6–10 age range, and ship.

1. **Audio & Fairy-Tale Juice:** Cozy background music per biome, musical chimes on solved switches, sparkle burst VFX, and cheerful creature reactions.
2. **Kid-Friendly Accessibility:** Optional **"Sparkle Guide" firefly** toggle (floats toward the next objective if a 6-year-old gets turned around).
3. **English Localization:** Fill in the `en` column of the `TranslationServer` CSV and add a simple `עברית / English` toggle on the title/pause screen.
4. **Cross-Age Playtesting:** Playtest full runs with both a younger player (age 6–7) and an older player (age 9–10); tune jump generosity, zap speed, and hint visibility.
5. **Release:** Export clean **Windows** and **Web (HTML5)** builds and publish to **itch.io**.

---

## 5. Solo-Dev Risks & Mitigations

| Risk | Why It Matters | Mitigation |
| :--- | :--- | :--- |
| **Godot 4 Web (HTML5) export quirks on itch.io** | Multi-threaded Godot 4 web builds require `SharedArrayBuffer` headers and can fail on some browsers/Safari. | Export with **single-threaded HTML5** (Godot 4.3+) and test a dummy itch.io draft upload early in Phase 4 (or Phase 1). |
| **Nikud (ניקוד) alignment bugs** | Some Hebrew fonts clip or misplace vowel points inside Godot `Label`/`RichTextLabel` nodes. | Verify Rubik / Varela Round with real Nikud strings in the Day-1 Hebrew spike before authoring dialogue. |
| **Mismatched free art ("asset soup")** | Mixing different pixel densities or art styles breaks fairy-tale immersion. | Lock one resolution/style rule up front and use consistent pastel palette shaders / lighting tints to unify packs. |
| **Solo scope creep** | Designing Biomes 2–4 before Phase 1 feels fun leads to unfinished projects. | Enforce Phase 1 as a strict gate — no Biome 2 code until the Unicorn slice passes kid playtesting. |

---

## 6. Immediate Next Steps

1. **Gather Phase 1 Free Assets:** Pick one cute 2D platformer character sprite, a fairy-tale forest/glade tileset, a unicorn sprite, and a rounded Hebrew font with clean Nikud (Rubik or Varela Round).
2. **Initialize the Godot 4 Project:** Create the repo folder structure (`scenes/`, `scripts/`, `assets/`, `localization/`).
3. **Run the Two Day-1 Spikes:** Hebrew+Nikud CSV box and 3-layer Dress-Up prototype.
4. *(Optional)* Use BMad's **Sofia** (`bmad-agent-po`) or **Winston** (`bmad-agent-architect`) to break Phase 1 into concrete Godot build tickets or a detailed scene-tree spec.
