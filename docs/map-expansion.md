# Map Expansion v1.1 — Beyond the Veil (bigger world)
Lucas order 2026-12-29: make the map bigger. Design only; NO main.gd edits until release build finishes. Implement as modular `_mx_` section, append-only.

## Current world (verified in code)
- `WORLD := Rect2(-3000, -1800, 5400, 3600)` → x[-3000,2400], y[-1800,1800], ~169×113 tiles (32px), hero speed 140 px/s.
- Layout: hub عتبة الرماد ~(0..800, 0..900), وادي الجمر east x[800,2400] y[0,900] (boss deck Rect2(1920,354,448,192)), غابة العتمة north y[-900,0] x[0,2400], سَبْخَة النحاس south y[900,1800], صحراء الصهد west x[-1200,0] y[0,1800]*, مرتفعات الحديد y[-1800,-900], أطلال المدينة الغارقة x[-2400,-1200] y[0,1800], عرش الحجاب x[-2400,-1200] y[-1800,-900], أرض البوار x[-3000,-2400] (Steadfast gate x<-2400).
  (*verify exact _rb_region_at splits at implementation; expansion does not depend on them.)

## v1.1 target
- `WORLD := Rect2(-4200, -2700, 9000, 5400)` → x[-4200,4800], y[-2700,2700], 281×169 tiles, **2.5× area**. Existing coordinates NEVER move → saves, bosses, shrines, nodes, ash piles remain valid. All new content lives in outer bands + densification inside existing rects.
- New bands: East x[2400,4800] (valley deep + forest/marsh extensions), North y[-2700,-1800] (heights/throne highlands), South y[1800,2700] (marsh/desert/ruins depths), West x[-4200,-3000] (Waste deep, Steadfast-only, gate rule unchanged: x<-2400 logic kept, waste-deep x<-3000 same rule).
- Region function: extend `_rc_region_at` chain with `_mx_region_at` checked FIRST for outer bands, fallback to existing. Region titles/audio reuse parent region.

## Save/boss safety rules (hard)
1. Append-only: new monsters/nodes appended after existing build (index stability, RA lesson). New save fields default-empty (`mx_discovered`, `mx_secret_loot`), migration defaults; old saves load.
2. No boss arena, shrine, NPC, or gate moves. Boss triggers/echoes untouched.
3. Player pos clamp uses WORLD rect only → automatically widens; ash-pile pos clamp same.
4. Waste gate: keep x<-2400 rule verbatim; Tree clearing exception unchanged.
5. Minimap: existing formula `fx=(pos.x-WORLD.x)/WORLD.w` auto-scales; add region tint rects + shrine dots (see Minimap).

## Travel pacing
- Hero 140 px/s: hub→far east edge 4800px ≈ 34s run; hub→throne ≈ 30s. Acceptable with shrines; add 1 shrine per outer band (below) so no run > ~20s from a lit shrine.
- Paths: worn-path tile strips (new asset) along main routes hub→each boss, hub→outer shrines; path = visual guide only, no speed change (story follows player, no gates). Optional +10% speed on path tiles = post-v1.1 if playtest wants.
- Landmarks visible from afar (Elden rule): one tall landmark per sub-area (assets below), placed on path sightlines.

## Sub-areas per kingdom (coordinates implementable)
### Hub عتبة الرماد — densify, no expansion
- سوق الرماد (Ash Market) stalls ring at (250,650)-(550,800): props only, شُعَاع stays. Secret: خلف البنك chest cache (180,180) one-time dinars `mx_secret_hub_bank`.
- Path hub→valley along y=450, x[600,1920].

### وادي الجمر East deep x[2400,4800] y[0,900] — «مناجم الجمر السفلى»
- Sub-areas: Ember Mines (2600,200) rich iron ×4 + blower ×2; Ashfall Fields (3400,600) crawler/dancer packs ×6; Bridge Far Bank (4300,450) shrine `mx_shrine_valley_east`, landmark broken toll tower (4400,300).
- Secret: sunken cache (3900,150) behind lava crack, Pristine-tier ore. Nodes: cold iron ×6, rich ×2, ash tree ×4. Monsters: crawler ×6, dancer ×4, blower ×2 (Lv8-12 scaling via existing types).

### غابة العتمة North-East x[2400,4800] y[-900,0] — «قلب العتمة»
- Web Cathedral (3200,-450) landmark giant web arch, elite حارس الستار ×2; Glowcap Grove (4200,-700) glowcap nodes ×5, poison pools ×2; shrine (4500,-200).
- Secret: weaver's cache (2800,-800) shadow silk ×10. Monsters: عين الظل ×5, ناسج صغير ×5, ضفدع ×3.

### سَبْخَة النحاس South-East x[2400,4800] y[900,1800] + South band y[1800,2700] x[0,2400] — «مصبّ النحاس»
- Copper Delta (3200,1400) salted copper ×5, fishing spots ×3; Drowned Bell Tower (4300,1600) landmark, bell prop (Ghawas weakness teach); South Reeds (1200,2300) reed ×6, shrine (2000,2400).
- Secret: mud-pearl bed (3600,2400) pearl ×3 guarded وحش الطين. Monsters: غاطس ×5, سرطان ×4, صياد القصب ×4.

### صحراء الصهد West/South x[-1200,0] y[1800,2700] — «بحر الرمال»
- Dune Sea: shade pools ×4 spaced ≤600px (thirst pacing), oasis real ( -600,2300) + mirage ×2; Bone Graveyard (-1000,2000) جمل العظام ×2, landmark giant ribcage; shrine (-300,2500).
- Secret: buried caravan (-900,2600) dinars + sandglass. Nodes: sandglass ×4, palm ×3. Monsters: زاحف ×5, سارق الظل ×4, نافخ ×3.

### مرتفعات الحديد North band y[-2700,-1800] x[0,2400] — «قمم الحديد»
- Frost Peaks (800,-2300) frost iron ×5, ice crystal ×4, wind gusts; Foundry Ruins (1800,-2100) landmark broken forge, حارس المسبك ×3; shrine (1200,-2500).
- Secret: builder's cache (2200,-2600) frost-iron bars. Monsters: ذئب ×5, نحات ×4, دب الحديد ×2.

### أطلال المدينة الغارقة South-West x[-2400,-1200] y[1800,2700] — «الأرشيف الغارق»
- Sunken Archive ( -1800,2300) landmark archive tower, ink pools ×3, lightning rods ×3; Contract Vault (-2200,2600) secret: tome + dinars, القاضي الغارق echo spawn point.
- Nodes: storm ore ×5, drowned wood ×4. Monsters: شاهد الحبر ×4, كلب العهد ×4, ثعبان البرق ×3. Shrine (-1400,2400).

### عرش الحجاب North-West x[-2400,-1200] y[-2700,-1800] — «شرفة الحجاب»
- Veil Balcony (-1800,-2300) landmark veil crack giant, void rifts ×3, seal circles ×2; cold seats ×2 (weakness practice). Shrine (-1300,-2000). Secret: crown cache (-2300,-2600) void iron.
- Monsters: ظل العرش ×4, حارس الفراغ ×3, همسة صغيرة ×4. Any-3-shards gate unchanged (throne entry rule stays where it is; balcony is outside gate, lore/loot only).

### أرض البوار West deep x[-4200,-3000] — «قلب البوار» (Steadfast only)
- Ash Storm Fields (-3400,0) shelters ×4; Root Caves (-3900,-800) root-heart echo arena; First Smithy ruin (-3600,900) landmark + memory fragment `memory_fragment_waste_smithy` (Mehdi text needed); shrine (-3200,0).
- Nodes: void iron ×4, waste ash herbs ×4. Monsters: جذر جائع ×4, رماد ماشي ×4, حارس البوار ×2.

## Secrets system
- `mx_secret_loot: Array` in ProgressionData (ids above), one-time, NarrativeData untouched. Discovery: proximity prompt «شيء يلمع…», no markers until close (Elden). Board of Whispers may hint region only.

## Minimap scale
- Keep dots formula; add: region tint rects (9 rects from region bounds / WORLD), shrine dots (lit=blue, unlit=grey), boss skull dot only if boss alive+aggroed region, secret dots never. Map panel 2× size toggle. World 9000px → minimap 300px wide = 30px/tile-dot scale, hero dot 4px.

## Performance (Hajar gate)
- Tile sprites: current full-world sprite-per-64px ≈ (9000/64)×(5400/64) ≈ 11,900 sprites → MUST cull: chunk tiles 512px, only spawn chunks within 1400px of hero, free far chunks. Implement `_mx_chunk_manager` before outer bands ship. Monster AI: sleep beyond 900px (existing leash), nodes static.
- APK size: new assets <1MB (below); no new audio needed (reuse region loops).

## New assets generated (this task)
Path tile, toll tower, web arch, bell tower, ribcage, archive tower, veil crack giant, smithy ruin, cache chest, signpost — palette-locked Pillow, in game/assets/sprites/ `btv_mx_*_v01.png` + contact sheet. Reuse existing tiles/props elsewhere.

## Implementation checklist (Amine, post-release)
1. WORLD rect + `_mx_region_at` + camera limits (auto) + clamp check.
2. Chunk culling manager + perf test (Hajar).
3. `_mx_build_world()` append-only: paths, sub-areas, nodes/monsters/shrines/secrets per coordinates above.
4. Save v7 defaults + migration test; minimap tints/shrine dots.
5. Smoke tests: old save load, waste gate, boss triggers unchanged, secret one-time, shrine travel new ids.
6. Soufiane MyAndroid pass (map/minimap/travel), Hajar gate G-map.
