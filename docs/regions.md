# Regions — W01 sheet (current vs missing)

Status: **audit/design sheet only, 2026-12-31.** No code changed for W01.
Sources searched in `~/workspace/graphic-design-office/game`:
`scripts/systems/world_regions.gd` (region lookup, tiles, fog, dusk),
`scripts/systems/state_data.gd` (`MONSTER_TYPES`, `MX_*`, `FR_*`, `BOSS_LAIR`,
`IDEA_GRADE`, `ST_REGION_ELEMENT`), `scripts/systems/combat_player.gd`
(world build, landmarks, paths, scatter), and
`scripts/systems/towns_dungeons_tower.gd` (hazard physics).
This is a code audit, not a screenshot or phone verdict: palettes below are
the colours/tiles the code selects, not proof they read well on screen
(plan §2 already flags dusk readability as unproven).

## How to read this

- **Current** = found in code today. **Missing** = not found, judged against
  plan W01/W02 and the V02 valley standard (tall landmark visible early,
  2 side paths, 1 shortcut opened from the far side, 1 hidden cave,
  1 elite, 3 lore objects; region mechanic: forest light/dark, marsh
  water/boats, desert heat/wells, heights wind/ledges, ruins puzzles).
- The world is bigger than the plan's seven regions. `_mx_region_at`
  returns **hub + 8 core regions** (valley, forest, marsh, desert, heights,
  ruins, throne, waste) **+ 7 outer bands** (nebula, salt, reed, anvil,
  canyon, balcony, drowned), plus a `waste_deep` warden/lair inside waste.
  Outer bands map to a parent biome for tiles, music and ambience
  (`_fr_parent_region`), so they inherit palette and enemy families.
- **Global current:** perpetual dusk overlay (never bright noon;
  `_fr_update_daynight`), screen-space ashfall, region colour grade
  (`IDEA_GRADE`, alpha 0.05–0.08), drifting region fog (6 puffs, alpha/tint
  per region in `_vf3_tick`), per-region ambience + music loops for the
  9 core ids, worn paths between shrines, signposts, and **shrine rest +
  travel to any lit shrine** (`_mx_travel`).
- **Global missing:** no physical shortcut was found anywhere — no ladder,
  lift, rope, boat, or gate opened from the far side (`shortcut` does not
  occur in game scripts; `btv_prop_bridge_gate_v01` is a dungeon/lair prop).
  Shrine travel is the only shortcut, and it is menu travel, not a route
  the player opens and re-walks. Every region below therefore lists
  "shortcut: shrine travel only" as current and a physical shortcut as
  missing. Also missing globally: weather that changes over time (fog and
  hazards are static per region; there is no rain/snow/storm cycle),
  region-unique enemy types in the outer bands (they reuse parent
  families), and any check that a landmark is actually visible from the
  hub or region entrance (landmarks are exempt from prop culling, but
  nothing guarantees sight-lines).

## Summary

| Region | Palette (tile / grade / fog) | Landmark today | Weather / hazard today | Secret today | Mechanic today | Biggest gap |
|---|---|---|---|---|---|---|
| hub عَتَبَة الرَّماد | ash ground, warm orange grade, fog 0.08 | flame, anvil, houses, ash shrine | dusk + ashfall only | cache behind bank | services, market, board | no landmark sight-line east |
| valley وادي الجَمْر | scorched ground, ember grade, fog 0.08 | toll tower (far east) | none | ember cache | Bridge Keeper anchors | no hazard/mechanic of its own |
| forest غابة العُتْمَة | forest ground, green grade, fog 0.20 | web arch | darkness overlay, poison pools, webs | weaver cache | light vs dark, braziers, lantern | darkness keyed to `y<0`, not region |
| marsh سَبْخَة النُّحاس | marsh mud/reed bank, teal grade, fog 0.22 | bell tower | mud slow, bait pools | mud-pearl bed | mud, fishing, bells/bait | no boats/water travel (W02) |
| desert صحراء الصَّهْد | sand, amber grade, fog 0.07 | ribcage (south) | thirst, shade, quicksand, gusts, mirages | buried caravan | heat/shade/well | well is boss arena, not a route resource |
| heights مرتفعات الحديد | snow/ice, blue grade, fog 0.16 | forge (north), Veil Tower | frost, ice slide, vents, gusts | builder cache | cold/vents/ice | no ledges/wind routes (W02) |
| ruins أطلال المدينة الغارقة | drowned stone, blue grade, fog 0.17 | archive tower (south) | lightning storm, water slow, ink pools | contract vault | rods, water conducts | no puzzles (W02) |
| throne عرش الحِجاب | void floor, violet grade, fog 0.17 | giant veil crack | void rifts, fear | crown cache | rifts drain meter, 3-shard gate | fear only from whispers, thin identity |
| waste أرض البوار | waste ash, grey grade, fog 0.15 | first smithy ruin | ash storm outside shelters | first smithy cache | shelters, root forge, tree choice | gated late; storm is flat HP drain |
| nebula غابة السديم | forest (parent), fog 0.20 | web arch (reused) | darkness (`y<0`) | 3 caches + mirror cave | lantern town, mirror braziers (boss) | no own palette/enemies/hazard |
| salt سهول الملح والشرارة | sand (parent), fog 0.07 | toll tower (reused) | none (thirst is desert-only) | 3 caches + salt mine | salt pans (boss weakness only) | heat mechanic does not extend here |
| reed بحر القصب | marsh (parent), fog 0.22 | bell tower (reused) | none (mud zones are inner) | 3 caches + diver grotto | causeways in name only | no water/boat mechanic |
| anvil جبال السندان | snow/ice (parent), fog 0.16 | forge (reused) | darkness (`y<0`), some ice | 3 caches + foundry heart | mine village | frost/gusts are heights-only |
| canyon أخاديد الآبار | sand (parent), fog 0.07 | ribcage (reused) | none | 3 caches + contract cellar | well town, oasis in name | wells not usable resources |
| balcony شرفة الحِجاب البعيدة | void (parent), fog 0.17 | veil crack (reused) | darkness (`y<0`) | 3 caches + seat vault | cold seats (boss weakness only) | rifts/fear are throne-only |
| drowned أطلال الغرق البعيدة | drowned stone (parent), fog 0.22 | archive tower (reused) | none | 3 caches + tide archive | tide town | storm/water are ruins-only |

Enemy roles use the `trick` field in `MONSTER_TYPES` (charger, ambusher,
kiter, shielded, summoner, poisoner, splitter, volley). Every core region
already mixes ≥3 roles, which is K04's bar; the gap is that outer bands
repeat the parent mix unchanged.

---

## Core regions

### Hub — عَتَبَة الرَّماد (`hub`)

- **Palette:** ash-ground tiles with a hub wash overlay, warm orange grade
  `Color(1.0, 0.62, 0.30, 0.05)`, fog alpha 0.08, element ash `#8A8D93`.
  Timber houses, muted stalls, braziers/warm pools at the shrine.
- **Landmark:** the flame, anvil, ash shrine north of the flame, well,
  market ring. Current and dense; **missing:** a tall silhouette that
  pulls the eye east toward the valley (V02 asks for the valley landmark
  to be seen *from* the hub).
- **Weather:** dusk + ashfall + light fog. No hazard — correct for a hub.
- **Enemies:** none. Correct.
- **Secret:** `mx_secret_hub_bank` مخبأ خلف البنك (150 فلس). One is enough
  for a hub; it is a walk-up cache, not hidden by any puzzle.
- **Shortcut:** hub shrine is the travel origin. Missing: nothing needed.
- **Mechanic:** services (forge, bank, board, merchants), title menu shows
  the live hub. Missing: none for W01; hub is not a W02 target.

### Valley — وادي الجَمْر (`valley`, ember `#E86A2C`)

- **Palette:** scorched-ground tiles, ember grade, fog 0.08; detail scatter
  scorch/crack/motes/pebbles. Ember mines, ashfall fields, far bank
  sub-areas east.
- **Landmark:** toll tower at (4400, 300) and the bridge deck/gate.
  **Missing:** the tower is at the far east end; no tall landmark near the
  hub exit or visible from the hub, and the Bridge Keeper arena is not
  readable as a destination from the path.
- **Weather:** none beyond dusk/ashfall/fog. **Missing:** any valley
  weather (ember drift is global ashfall, not valley-specific).
- **Enemies:** `crawler` عفريت الجمر (charger), `dancer` سِعلاة الدخان
  (ambusher), `blower` مارد الجمر (shielded); boss حارس الجسر.
  3 roles — meets K04 minimum, but it is the thinnest roster in the game.
- **Secret:** `mx_secret_valley_cache` مخبأ غارق في الجمر (ember iron +
  cold iron). **Missing:** V02's hidden cave and 3 lore objects are not
  identifiable as such in code (sub-areas and caches exist; a cave and
  lore-object set do not).
- **Shortcut:** shrine travel (مقام الوادي, مقام الضفة البعيدة).
  **Missing:** V02's shortcut opened from the far side, and 2 deliberate
  side paths (paths exist as worn-path lines, but no branching route
  design with a payoff at each end).
- **Mechanic:** cold-iron anchors in the boss fight; gathering (cold iron,
  ash wood). **Missing:** a valley traversal mechanic — it is the only
  core region with no hazard or movement rule. As the Phase 3 slice
  region, this is the first W02 job, not an afterthought.

### Forest — غابة العُتْمَة (`forest`, shadow `#6A4A8C`)

- **Palette:** forest-ground tiles, green grade, fog 0.20 green-tinted;
  web ground alias, glowcap tufts. Darkest core region by design.
- **Landmark:** web arch at (3200, -450), web cathedral + glowcap grove
  sub-areas. **Missing:** landmark near the forest shrine/entrance; the
  arch sits deep east.
- **Weather:** darkness overlay (alpha 0.48, 0.30 with lantern, 0.18 with
  upgraded lantern), poison pools, web slow zones. This is real
  light/dark (W02) already.
- **Enemies:** `ayn_alzill` غول الظلّ (kiter, weak in brazier light),
  `nasij_saghir` ناسج صغير (summoner), `difdaa_alatma` ضفدع العتمة
  (poisoner), `haris_alsitar` حارس الستار (shielded, elite); boss
  نسّاج الظلّ. Strongest role/weakness identity in the game.
- **Secret:** `mx_secret_forest_weaver` مخبأ النسّاج (shadow silk).
- **Shortcut:** shrine travel (مقام الغابة, مقام قلب العتمة). Missing:
  physical shortcut, e.g. a web bridge cut from the far side.
- **Mechanic:** light radius (lantern, lit braziers, shrine) gates enemy
  weakness and boss behaviour (phase 3 hunts by sound). **Missing/bug
  risk:** darkness is keyed to `player_pos.y < 0`, not to the forest
  region, so it also darkens heights, throne, nebula, anvil and balcony.
  Fix the key before tuning the alpha. Also no day-side contrast: W02
  "light and dark" is currently only dark.

### Marsh — سَبْخَة النُّحاس (`marsh`, poison `#7FB069`)

- **Palette:** marsh-mud / reed-bank tiles, teal grade, fog 0.22 (densest
  core fog); copper delta, bell tower, south reeds sub-areas.
- **Landmark:** bell tower at (4300, 1600). Missing: entrance landmark;
  the tower is again at the far edge.
- **Weather:** mud slow zones (×0.55 unless `armor_marsh_boots` equipped),
  bait pools, fishing spots. No rain/mist cycle beyond static fog.
- **Enemies:** `ghatis_saghir` غاطس صغير (ambusher), `saratan_alnuhas`
  نسناس النحاس (charger, copper shell), `sayyad_alqasab` صيّاد القصب
  (kiter), `wahsh_altin` وحش الطين (splitter, elite); boss الغوّاص
  (whirlpool pull, dive). 4 roles, good mix.
- **Secret:** `mx_secret_marsh_pearl` سرير لؤلؤ الطين (3 mud pearls).
- **Shortcut:** shrine travel (مقام السبخة, مقام مصبّ النحاس). Missing:
  W02 boats — no boat, raft, or water travel exists; water is only a
  slow zone and fishing pools.
- **Mechanic:** mud + boots counter, bait/bell boss weakness, fishing.
  Missing: water level, boats, or any reason to enter deep water outside
  the boss arena.

### Desert — صحراء الصَّهْد (`desert`, heat `#F2B544`)

- **Palette:** sand tiles, amber grade, fog 0.07 (clearest air); dune sea,
  bone graveyard sub-areas.
- **Landmark:** ribcage at (-1000, 2000), scale 4 — the best landmark
  prop in the set, but placed south, away from the shrine/well approach.
- **Weather:** thirst meter (rises in sun, falls in shade zones or at the
  shrine; at 100: −1 HP/0.5 s and ×0.8 speed), quicksand slow, mirage
  pools, wind gusts every 9–14 s that shove the hero. This is W02
  heat/wells, mostly built.
- **Enemies:** `sand_crawler` زاحف الرمال (ambusher), `shade_thief`
  سارق الظلّ (ambusher, visible out of shade), `heat_blower` نافخ الصهد
  (kiter), `bone_camel` جمل العظام (charger, elite); boss المارِد
  (thirst-drain channel). Two ambushers, no shielded/summoner — K04 mix
  is met numerically but roles repeat.
- **Secret:** `mx_secret_desert_caravan` قافلة مدفونة (400 فلس + sandglass).
- **Shortcut:** shrine travel (مقام الصحراء, مقام بحر الرمال). Missing:
  physical shortcut; also the well (`rb_well_pos`) is the boss arena
  centre, not a refill point on a route — W02 wells as traversal
  resources are only half present (flask items exist).
- **Mechanic:** shade routing. Note `armor_shade_cloth` slows thirst by
  *owning* it (`count > 0`), not equipping it — see `docs/armor.md`.

### Heights — مرتفعات الحديد (`heights`, frost `#5E8CA8`)

- **Palette:** snow/ice tiles, blue grade, fog 0.16 blue-white; frost
  peaks, foundry ruins sub-areas; Veil Tower door/shrine here.
- **Landmark:** forge at (1800, -2100), toll-tower prop reused as the
  Veil Tower at scale 5. Missing: a peaks silhouette readable from the
  shrine; tower is a reused prop.
- **Weather:** frost meter (rises away from vents/shrine, at 100:
  −1 HP/0.5 s, ×0.7 speed), ice-slide movement (lerped velocity unless
  `boots_spikes` equipped), gusts shared with desert.
- **Enemies:** `frost_wolf` ذئب الصقيع (charger), `foundry_guard`
  حارس المسبك (shielded, heals near vents), `ice_sculptor` نحّات الجليد
  (kiter), `iron_bear` دبّ الحديد (charger, elite); boss البنّاء.
  Two chargers again.
- **Secret:** `mx_secret_heights_builder` مخبأ البنّاء (frost iron +
  foundry heart).
- **Shortcut:** shrine travel (مقام المرتفعات, مقام قمم الحديد, مقام برج
  الحجاب). Missing: W02 ledges/wind routes — no ledge, climb, drop, or
  wind-lift exists; the world is flat everywhere.
- **Mechanic:** vent-to-vent routing + ice control. `armor_frost_fur`
  slows frost by owning, not equipping (see armor doc).

### Ruins — أطلال المدينة الغارقة (`ruins`, lightning `#F2E28A`)

- **Palette:** drowned-stone tiles, blue grade, fog 0.17; sunken archive,
  contract vault sub-areas.
- **Landmark:** archive tower at (-1800, 2300). Missing: entrance
  landmark on the shrine approach.
- **Weather:** lightning storm every ~9 s (3–5 telegraphed strikes,
  1.1 s warning, rods attract strikes within 96 px, radius grows in
  water), water slow ×0.75, ink pools ×0.8. Best telegraphed weather in
  the game.
- **Enemies:** `shahid_alhibr` شاهد الحبر (poisoner), `kalb_alahd`
  كلب العهد (charger), `thuban_albarq` ثعبان البرق (kiter),
  `haris_alarchive` حارس الأرشيف (shielded), `qadi_ghariq`
  القاضي الغارق (volley, elite); boss كاتب العهد (desks). 5 roles —
  best mix in the game.
- **Secret:** `mx_secret_ruins_vault` خزنة العقد (lightning tomes + فلس).
- **Shortcut:** shrine travel (مقام الأطلال, مقام الأرشيف الغارق).
  Missing: physical shortcut and W02 puzzles — rods/desks are boss and
  hazard props, not exploration puzzles (no switch/sequence/door puzzle
  was found in the region code).
- **Mechanic:** storm routing around rods/water. `armor_archive` reduces
  lightning damage by owning, not equipping.

### Throne — عرش الحِجاب (`throne`, void `#8C7AB8`)

- **Palette:** void-floor tiles, violet grade (strongest, 0.08), fog 0.17;
  veil balcony sub-area.
- **Landmark:** giant veil crack at (-1800, -2300), scale 4. Good
  silhouette; placed north of the arena rather than on approach.
- **Weather:** void rifts every 7 s (telegraphed, damage + meter drain),
  fear meter (raised by whisper events, decays; at 100 ×0.7 speed).
- **Enemies:** `zill_al_arsh` ظلّ العرش (ambusher), `haris_alfaragh`
  حارس الفراغ (summoner), `hamsa_saghira` همسة صغيرة (kiter); boss
  الملك السابع behind the any-3-shards gate. Only 3 types, no elite
  distinct from the boss roster.
- **Secret:** `mx_secret_throne_crown` مخبأ التاج (void iron + void tomes).
- **Shortcut:** shrine travel (مقام العرش, مقام شرفة الحجاب). Missing:
  physical shortcut; the shard gate is a story gate by design (locked),
  so the shortcut must not bypass it.
- **Mechanic:** rift positioning + meter pressure. Missing: a throne
  identity beyond "void hazards" — fear is barely fed by region content.

### Waste — أرض البوار (`waste`, void; `waste_deep` warden)

- **Palette:** waste-ash tiles, grey grade, fog 0.15; ash-storm fields,
  root caves, first smithy sub-areas; black-ash fields and root forest
  in the deep west.
- **Landmark:** smithy ruin at (-3600, 900) and (-7800, 1200). Missing:
  the tree (`rc_tree_pos`) and root forge are gameplay centres without
  landmark props.
- **Weather:** ash storm, −1 HP/0.5 s outside shelters (shrine, tree,
  rootheart arena, shelter pillars). Flat drain, no telegraph or rhythm.
- **Enemies:** `jidhr_jai` جذر جائع (splitter), `ramad_mashi` رماد ماشٍ
  (charger), `haris_albawwar` حارس البوار (shielded, elite); bosses
  قلب الجذر and جذر البوار (deep). 3 roles.
- **Secret:** `mx_secret_waste_smithy` حدّادة أولى, plus 3 deep caches
  (black ash, root cave, nail field).
- **Shortcut:** shrine travel (مقام البوار, مقام قلب البوار, deep shrines).
  Missing: physical shortcut; access itself is endgame-gated
  (`_rc_waste_allowed`), which is locked design, not a W01 gap.
- **Mechanic:** shelter-to-shelter routing, root forge, tree choice.
  Missing: storm readability (warning, gust direction, safe-route
  marking) — currently a tax, not a decision.

## Outer bands (parent-biome variants)

All seven share: parent tiles/music/ambience, parent enemy family,
3 shrines, 3 sub-areas, 3 secrets, 1 town (except waste deep), 1 dungeon,
1 warden, and one reused landmark prop. None has its own palette, enemy
type, or — except through the `y<0` darkness rule — its own hazard,
because hazard physics checks exact core ids (`reg == "desert"`,
`"heights"`, `"ruins"`, `"throne"`, `"waste"`). That is the single
biggest W01 finding: **the outer map is content-dense but mechanically
flat**, and W02 should decide per band whether it inherits the parent
mechanic or gets its own, rather than leaving it accidental.

### Nebula — غابة السديم (`nebula`, parent forest)

- Palette/landmark: forest tiles, fog 0.20; web arch reused at mirror
  lake. Town بلدة الفوانيس, dungeon كهف المرايا, warden حارس السديم
  (light the 3 mirror braziers).
- Weather/mechanic: darkness applies (north), poison/web zones do not
  extend here. Secrets: mirror lake, nebula heart, mirror cave caches.
- Enemies: forest family. Shortcut: 3 shrines; no physical shortcut.
- Missing: mirror/lantern mechanic outside the boss fight; own tint so
  it does not read as "more forest".

### Salt — سهول الملح والشرارة (`salt`, parent desert)

- Palette/landmark: sand tiles, fog 0.07; toll tower reused at spark
  vents. Town سوق القوافل, dungeon منجم الملح العميق, warden أمير الملح
  (wet the 3 salt pans).
- Weather/mechanic: **no thirst, no gusts, no quicksand** — the desert
  mechanic stops at the band border. Secrets: buried salt caravan, salt
  pan, salt mine.
- Enemies: desert family. Shortcut: 3 shrines only.
- Missing: salt-crust identity (brine, spark vents as hazard), heat.

### Reed — بحر القصب (`reed`, parent marsh)

- Palette/landmark: marsh tiles, fog 0.22; bell tower reused at bell
  estuary. Town ميناء القصب, dungeon غار الغوّاصين, warden سيّدة القصب
  (bait the 3 pools).
- Weather/mechanic: no mud zones here; causeways exist as sub-area names
  and paths, not as raised routes over water. Secrets: small drowned
  bell, drowned forest, divers' grotto.
- Enemies: marsh family. Shortcut: 3 shrines only.
- Missing: water/boats (same W02 gap as marsh, doubled).

### Anvil — جبال السندان (`anvil`, parent heights)

- Palette/landmark: snow/ice tiles, fog 0.16; forge reused at foundry
  slopes. Town قرية المناجم, dungeon قلب المسبك, warden حدّاد القمم
  (hand stuck in anvil ice).
- Weather/mechanic: darkness applies (north, unintended), an ice rect
  covers part of the band, but **no frost meter and no gusts**.
  Secrets: mine road, peaks, foundry heart.
- Enemies: heights family. Shortcut: 3 shrines only.
- Missing: frost/vent routing; remove accidental darkness.

### Canyon — أخاديد الآبار (`canyon`, parent desert)

- Palette/landmark: sand tiles, fog 0.07; ribcage reused at shadow
  oasis. Town بلدة الآبار, dungeon سرداب العقود, warden كاتب الآبار
  (interrupt the contract, break 3 desks). Note: canyon scatter also
  spawns ruins-family `shahid_alhibr`/`kalb_alahd` — the only mixed
  outer roster.
- Weather/mechanic: no thirst/gusts; wells and oasis are names/props,
  not refill points. Secrets: oasis, contract cellar, treasure well.
- Shortcut: 3 shrines only. Missing: well-to-well routing (W02).

### Balcony — شرفة الحِجاب البعيدة (`balcony`, parent throne)

- Palette/landmark: void tiles, fog 0.17; veil crack reused at veil
  edge. Town محطة الشرفة, dungeon قبو المقاعد, warden حارس الشرفة
  (break the 3 cold seats).
- Weather/mechanic: darkness applies (north); **no rifts, no fear**.
  Secrets: balcony paths, seat vault, veil edge.
- Enemies: throne family + forest `ayn_alzill`. Shortcut: 3 shrines.
- Missing: rift/fear inheritance or a balcony mechanic of its own.

### Drowned — أطلال الغرق البعيدة (`drowned`, parent ruins)

- Palette/landmark: drowned-stone tiles, fog 0.22; archive tower reused
  at tide tower. Town بلدة المدّ, dungeon أرشيف الغرق العميق, warden
  قاضي المدّ (activate 3 lightning rods).
- Weather/mechanic: **no storm, no water slow, no ink pools** — the
  best core weather does not extend to its own expansion. Secrets:
  drowned streets, drowned archive, tide tower.
- Enemies: ruins family. Shortcut: 3 shrines only.
- Missing: tide cycle (the name promises one), storm inheritance.

## W02 order implied by this sheet

1. Valley first (Phase 3 slice): entrance landmark, side paths, far-side
   shortcut, hidden cave, lore objects, one traversal mechanic.
2. Fix region keying: darkness by region id, not `y<0`; decide hazard
   inheritance for each outer band explicitly.
3. One physical shortcut per core region, opened from the far side,
   alongside (not instead of) shrine travel.
4. Marsh/reed boats or water routes; heights/anvil ledges or wind;
   ruins/drowned puzzles and tide; desert/salt/canyon wells as route
   resources.
5. Outer-band identity pass: one tint, one hazard, one landmark prop
   each that is not a parent reuse.
