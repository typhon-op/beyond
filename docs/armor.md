# Armor sets — S04 proposal (existing slots/looks + one set per region)

Status: **proposal only, 2026-12-31.** No code changed for S04. Written
before implementation, as plan S04 requires ("List them in `docs/armor.md`
first"). Sources: `scripts/progression_data.gd` (`GEAR_DEF`, `defence()`),
`scripts/systems/lair_system.gd` (`HERO_LOOK_COLORS`, gear shader hook),
`scripts/hero_gear.gdshader`, `scripts/systems/towns_dungeons_tower.gd`
and `economy_inventory.gd` (existing piece passives), sprite listing under
`assets/sprites/`.

## What exists today

### Slots

Four gear slots, one equipped piece each, plus weapon and tome:
`armor` درع, `helm` خوذة, `boots` حذاء, `trinket` تميمة
(`equipped_armor/helm/boots/trinket` in `ProgressionData`, saved;
old saves auto-equip best owned per slot). `defence()` = 5 base + sum of
equipped pieces only, each piece = base defence + upgrade tier.
**No set bonus exists** (no `set` field in `GEAR_DEF`, no set counting
anywhere) — confirming the plan §2 audit.

### Pieces (23) and looks (6)

| Slot | Piece | Arabic | Defence | Look |
|---|---|---|---:|---|
| armor | `armor_bridge_ash` | درع رماد الجسر | 6 | ash_smith |
| armor | `armor_shadow_cloak` | عباءة النسّاج | 5 | ash_smith |
| armor | `armor_salted_copper` | درع النحاس المملّح | 10 | ash_smith |
| armor | `armor_shade_cloth` | درع قماش الظلّ | 12 | desert |
| armor | `armor_marid` | درع المارِد | 16 | desert |
| armor | `armor_frost_fur` | عباءة فرو الصقيع | 14 | frost |
| armor | `armor_frost_iron` | درع حديد صقيعي | 20 | frost |
| armor | `armor_archive` | درع الأرشيف | 24 | archive |
| armor | `armor_nebula_cloak` | عباءة السديم | 18 | void |
| armor | `armor_balcony` | درع الشرفة | 22 | archive |
| armor | `armor_void` | درع الفراغ | 30 | void |
| helm | `helm_bridge_keeper` | خوذة حارس الجسر | 4 | ash_smith |
| helm | `helm_veil` | خوذة الستار | 4 | ash_smith |
| helm | `helm_diver_mask` | قناع الغوّاص | 5 | marsh |
| helm | `helm_marid` | خوذة المارِد | 6 | desert |
| helm | `helm_builder` | خوذة البنّاء | 8 | frost |
| helm | `helm_katib` | خوذة الكاتب | 10 | archive |
| helm | `crown_void` | تاج الفراغ البارد | 12 | void |
| boots | `armor_marsh_boots` | حذاء السبخة | 3 | — none |
| boots | `boots_spikes` | حذاء المسامير | 3 | — none |
| trinket | `lantern_brass` | فانوس نحاسي | 2 | — none |
| trinket | `lantern_brass_up` | فانوس مطوّر | 4 | — none |
| trinket | `item_mirage_lens` | عدسة سراب | 3 | — none |

### Looks: what the player actually sees

- Runtime look is a **shader dye**, not a sprite swap:
  `hero_gear.gdshader` recolours the hero's pale shirt to the armor
  look colour and the blue scarf/sash to the helm look colour.
  `HERO_LOOK_COLORS`: ash_smith `#C4542C`, marsh `#3F9A6A`,
  desert `#E0A83C`, frost `#8FD0F0`, archive `#A8324A`, void `#8A5CE0`.
  So 11 armor pieces show 5 shirt colours and 7 helms show 6 scarf
  colours; valley/forest/marsh armor are visually identical
  (all ash_smith), and boots/trinkets change nothing on the hero.
- Painted frame sets exist on disk but are **not referenced by any
  script** (no `hero_armor`/`hero_helm` string in `scripts/`):
  `btv_hero_armor_<look>_…_v04` and `btv_hero_helm_<look>_…_v04` for
  archive, ash_smith, desert, frost, marsh, void (idle/walk/attack,
  4 directions). S04's "every set has its own look" can either wire
  these frames per look or extend the dye to a two-colour set palette;
  it cannot be met by defence numbers alone. Item icons exist for all
  armor/helm pieces; boots share one icon alias, lanterns share one.

### Existing piece passives (keep, but fix the trigger)

| Piece | Passive today | Trigger today |
|---|---|---|
| `armor_marsh_boots` | no mud slow | equipped ✓ |
| `boots_spikes` | no ice slide | equipped ✓ |
| `lantern_brass_up` | wider light radius, less darkness | owned count |
| `armor_shade_cloth` | thirst rate ×0.6 | **owned, not equipped** |
| `armor_frost_fur` | frost rate ×0.4 | **owned, not equipped** |
| `armor_archive` | lightning damage ×0.65 | **owned, not equipped** |
| `armor_nebula_cloak` | +2 dodge | equipped ✓ |
| `armor_balcony` | blocks a signature hit (`sig_block_ready`) | equipped ✓ |
| `crown_void` | +10% XP | equipped ✓ |
| `item_mirage_lens` | none found | — |

S04 must move the three owned-trigger passives to equipped (or into set
bonuses), otherwise set choice is fake: a player keeps every hazard
passive forever once crafted.

## Design rules for the proposal

1. **One set per region** in `docs/regions.md`: 8 core + 7 outer bands
   = 15 sets. Hub gets no set (it is the smith's home, not a region to
   conquer). Outer sets are full sets, not recolors, because outer
   wardens already drop set-shaped loot (`armor_nebula_cloak`,
   `armor_balcony`).
2. **Reuse before inventing.** Existing pieces keep their ids, defence
   and acquisition; a set is completed by adding the missing slots.
   `*` below = exists today. New ids are proposals, defence in brackets.
3. **2 pieces: small, always-on. 4 pieces: changes play** (plan S04),
   tied to that region's mechanic in `regions.md`, never a story gate
   and never required to win (Gate G2): hazard mitigation is capped
   below immunity, and every 4-piece effect has a non-set alternative
   (shade, vents, rods, shelters, lantern, flask).
4. **2 pieces obtainable before the region boss** (craft/town/secret),
   so the set helps learn the region; the 4th piece may be boss/warden
   loot or a deep secret. No set is locked behind its own boss entirely.
5. **Weight (S03) is per set**, shown here so S03 and S04 land together:
   heavy = most defence, slower dodge; leather = middle; cloth = low
   defence, stronger magic. Defence brackets below assume the set's
   weight; do not also scale piece defence by weight later (double tax).
6. **Own look per set:** each set gets a look id and a two-colour dye
   (shirt + scarf) minimum; wiring the unused painted frames is the
   preferred route where a frame set exists. Boots/trinket gain a
   small dye accent (sash/trim) so 4/4 reads on the hero.

## Proposed sets

### Core regions

| Set (weight, look) | Armor | Helm | Boots | Trinket | 2-piece | 4-piece |
|---|---|---|---|---|---|---|
| **Valley — Bridge Ash** (leather, `ash_smith` `#C4542C`) | `armor_bridge_ash`* 6 | `helm_bridge_keeper`* 4 | `boots_bridge_ash` [3] | `trinket_anchor_chip` [2] | +10% damage vs shielded enemies | Perfect dodge heats the iron: next heavy strike breaks shields at half meter (feeds K05; without K05: heavy strike meter cost −25%) |
| **Forest — Weaver's Veil** (cloth, new `forest` deep green/violet) | `armor_shadow_cloak`* 5 | `helm_veil`* 4 | `boots_shadow_silk` [3] | `lantern_brass_up`* 4 | Light radius +25% | Standing in light: +15% damage and shadow enemies lose their ambush bonus against you; in darkness: perfect-dodge window +0.05 s |
| **Marsh — Salted Copper** (leather, `marsh` `#3F9A6A`) | `armor_salted_copper`* 10 | `helm_diver_mask`* 5 | `armor_marsh_boots`* 3 | `trinket_mud_pearl` [3] | Poison duration −40% | Mud/water no longer slows you and dodging in mud leaves a bait pool that draws marsh enemies for 3 s |
| **Desert — Marid Shade** (cloth, `desert` `#E0A83C`) | `armor_marid`* 16 (alt `armor_shade_cloth`* 12 counts as same set) | `helm_marid`* 6 | `boots_sand_hide` [4] | `item_mirage_lens`* 3 | Thirst rate −40% (replaces owned-passive) | In shade: stamina/meter regen +50%; leaving shade grants 3 s of +20% move speed (shade-to-shade routing) |
| **Heights — Frost Iron** (heavy, `frost` `#8FD0F0`) | `armor_frost_iron`* 20 (alt `armor_frost_fur`* 14 counts as same set) | `helm_builder`* 8 | `boots_spikes`* 3 | `trinket_foundry_heart` [4] | Frost rate −50% (replaces owned-passive) | Ice slide becomes controlled: dodge on ice travels 30% farther with i-frames for the whole slide; near vents, heavy strikes ignite |
| **Ruins — Archive** (leather, `archive` `#A8324A`) | `armor_archive`* 24 | `helm_katib`* 10 | `boots_drowned_wood` [5] | `trinket_contract_seal` [5] | Lightning damage −35% (replaces owned-passive) | Standing near a rod charges your weapon: next hit after a strike lands nearby deals +40% lightning; ink pools no longer slow you |
| **Throne — Void Crown** (heavy, `void` `#8A5CE0`) | `armor_void`* 30 | `crown_void`* 12 | `boots_void_thread` [6] | `trinket_whisper_page` [6] | Fear gain −50%, meter drain from rifts halved | Perfect dodge leaves a void rift that damages enemies crossing it; fear at 100 no longer slows you (instead +10% damage while feared) |
| **Waste — Rootheart** (heavy, new `waste` ash grey/root brown) | `armor_rootheart` [28] | `helm_rootheart` [11] | `boots_waste_ash` [6] | `trinket_root_small_heart` [6] | Ash-storm damage halved | Shelters heal 1 HP/2 s and your ash pile (death drop) is marked through walls; splitter enemies do not split when killed by a heavy strike |

### Outer bands

| Set (weight, look) | Armor | Helm | Boots | Trinket | 2-piece | 4-piece |
|---|---|---|---|---|---|---|
| **Nebula — Lantern Nebula** (cloth, new `nebula` violet/mint) | `armor_nebula_cloak`* 18 | `helm_nebula_lantern` [7] | `boots_mirror_crystal` [4] | `trinket_lantern_moth` [4] | +2 dodge (keeps current cloak passive, now set-wide) | Lantern light reveals secret caches at 2× range and mirror-lake reflections mark elite enemies on the minimap |
| **Salt — Salt Prince** (leather, new `salt` white/ember) | `armor_salt_crust` [17] | `helm_salt_crown` [7] | `boots_salt_brine` [4] | `trinket_spark_vent` [4] | Heat/thirst rate −40% (works in salt + desert) | Wetting a salt pan (or standing in brine) coats your weapon: hits crack enemy shields for 10 s |
| **Reed — Reed Lady** (cloth, new `reed` reed green/bronze) | `armor_reed_silk` [15] | `helm_reed_bell` [6] | `boots_reed_silk` [4] | `trinket_bell_clapper` [4] | Move speed in marsh/reed +15% | Bait pools and fishing spots also heal 5% HP on use; dodging across water/reed causeways does not break combo |
| **Anvil — Peak Smith** (heavy, new `anvil` iron/ember) | `armor_anvil_iron` [22] | `helm_anvil` [9] | `boots_anvil_chain` [5] | `trinket_chain_link` [5] | Frost rate −50% (works in anvil + heights) | Heavy strikes that hit a shielded enemy refund 25% meter; foundry guards no longer heal near vents while you wear the set |
| **Canyon — Well Scribe** (leather, new `canyon` sand/ink) | `armor_canyon_cloth` [18] | `helm_well_scribe` [8] | `boots_canyon_hide` [5] | `trinket_well_token` [5] | Flask/well refills restore +50% | Interrupting any enemy channel (scribe, summoner, caster) grants a free potion charge, once per fight |
| **Balcony — Cold Seat** (leather, `archive` variant, colder) | `armor_balcony`* 22 | `helm_balcony_seat` [9] | `boots_balcony` [5] | `trinket_veil_cat_bell` [5] | Signature-hit block (keeps current balcony passive, now set-wide, once per fight) | Standing still 2 s ("taking the seat") makes the next hit you take deal 0 and fear/whisper effects cannot move you |
| **Drowned — Tide Judge** (heavy, new `drowned` deep teal/lightning) | `armor_tide_archive` [26] | `helm_tide_judge` [10] | `boots_tide_ink` [6] | `trinket_tide_rod` [6] | Lightning damage −35%, water slow halved | Lightning strikes near you arc to the nearest enemy for 50% of the strike damage; tide pools count as rods for charging (with Archive 4-piece, do not stack) |

## Balance and implementation notes (for the S04 commit, not done here)

- **Defence budget:** current best-in-slot sum is 30+12+3+4 = 49 (+5 base
  = 54, before upgrades). Proposed full sets total 15 (valley) to 54
  (throne; waste 51) before upgrades, so a full late set roughly equals
  today's mixed best — the choice becomes the bonus, not raw defence.
  Early sets are deliberately below later mixed gear so sets do not
  obsolete upgrades/gems (S01/S02).
- **Data shape:** add `"set": "<region>"` (and `"weight"`) to `GEAR_DEF`
  entries; count equipped pieces per set in `ProgressionData`; expose
  `set_count(region)` and derived bonus flags. **No save change needed**
  (derived from equipped ids), so old saves load and existing pieces
  count toward their sets immediately.
- **Alternate pieces** (`armor_shade_cloth`, `armor_frost_fur`,
  `lantern_brass` as a 1-step forest trinket) count toward their set so
  nothing already owned becomes dead. A slot still holds one piece, so
  alternates never double-count.
- **UI:** inventory/hero screen must show set name, pieces worn (n/4),
  and 2/4-piece text, plus S03's green/red comparison. Without this the
  bonus is invisible and players will not chase it.
- **Tests to write with S04:** set counting (2/4, mixed sets, alternate
  piece), bonus on/off on equip/unequip, old-save load with existing
  pieces equipped, hazard passives require equipped, and a balance check
  that no 4-piece is required for its region boss (Gate G2).
- **Art:** 15 looks needed; 6 dye colours and 6 unused painted frame
  sets exist. Minimum viable: per-set two-colour dye + distinct icon
  per new piece. Full: wire painted frames for the 6 existing looks
  and commission/generate the 9 new ones in the approved valley style
  (Phase 8), screenshot each (plan routine step 6).
- **Acquisition sketch:** armor = region craft or boss/warden (as today);
  helm = boss/warden or town; boots = region craft from region material;
  trinket = secret cache, town, or dungeon reward in that region. Every
  region already has the craft materials, town, dungeon and secrets to
  host these (see `regions.md`); no new region content is required.
