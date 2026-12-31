# Map Expansion 2 — Beyond the Veil (bigger than Curse of Aros scale)
Lucas order 2026-12-29: make our map bigger than Curse of Aros. Design only; implement as modular `_mx2_` section, **outer bands only, append-only**. No existing coordinate, boss, shrine, NPC, gate, or save field moves or changes meaning.

## Size target (the headline numbers)
| | Current v1.1 | Expansion 2 | Multiple |
|---|---|---|---|
| WORLD rect | `Rect2(-4200,-2700,9000,5400)` | **`Rect2(-8400,-5400,18000,10800)`** | 2× each axis |
| Extent | x[-4200,4800] y[-2700,2700] | **x[-8400,9600] y[-5400,5400]** | — |
| Area | 48.6M px² | **194.4M px²** | **4.0×** |
| Tiles (32px) | 281×169 | **563×338** | 4.0× |
| Chunks (512px) | 18×11=198 | **36×22=792** | 4.0× |
| New land | — | **145.8M px² (75% of world)** | — |

Rationale vs reference: Curse of Aros' advantage was never raw pixels we can measure from outside — it is density (towns, dungeons, grind spots, worldmap data 11.8MB). So this design does not just stretch empty ground: 18000×10800 **plus** 6 towns, 8 dungeons, 24 sub-areas, 8 wardens, ~240 monster spawns, ~180 nodes, 23 shrines, 24 secrets, 16 region event signatures in the new land. Bigger **and** denser than our v1.1, at a scale intended to exceed the reference's playable footprint. (Systems/feel reference only; all names/art/lore original.)

### Band geometry (existing world untouched in the middle)
- **Inner (frozen):** x[-4200,4800] y[-2700,2700] — exactly today's world. Zero edits inside except path stubs crossing its border.
- **East band:** x[4800,9600] (4800 wide), full height y[-5400,5400].
- **West band:** x[-8400,-4200] (4200 wide), full height.
- **North band:** y[-5400,-2700] (2700 tall), x[-4200,4800].
- **South band:** y[2700,5400] (2700 tall), x[-4200,4800].
- Corners belong to East/West bands (no double-fill, no gaps).

### Gate safety (hard rules)
1. **Waste gate narrowed to its current footprint, not widened:** today `x < -2400` blocks movement (Steadfast exception). Expansion 2 changes the predicate to `x < -2400 and -2700 <= y <= 2700` — i.e. exactly the waste the player can already see. Behaviour inside the frozen inner world is bit-identical; the new NW/SW corners (y beyond ±2700) become reachable by walking around the waste through the north/south bands. The west-central sector (x[-8400,-4200], y[-2700,2700]) stays Steadfast-only waste-deep. Tree-clearing exception unchanged.
2. **Throne any-3-shards gate** stays on its existing rect; new far-balcony sector is outside it (lore/loot/warden only, no shard).
3. **No new seal shards, no new story gates.** Outer wardens are optional regional bosses (weakness rule applies), rewards lateral (gear/recipes/cosmetics/tomes), never progression locks. Soft difficulty only, minute-one access to every open sector.
4. **Append-only build:** `_mx2_build_world()` runs after `_p2_build_world()`; new monsters/nodes/shrines appended (index stability, RA lesson). `_mx2_region_at(pos)` is checked first **only outside the inner rect**, else falls through to `_mx_region_at` unchanged.
5. **Save v9, default-empty:** `mx2_discovered`, `mx2_secret_loot`, `mx2_dungeon_clears`, `mx2_warden_echo_ready`, `mx2_town_rep` (rumor/reputation flags). v8 saves migrate with defaults; position/ash-pile clamps already derive from `WORLD`, so they widen automatically. Corrupt-value sanitization follows v0.8 hardening pattern (unknown ids dropped, positions clamped to WORLD).

## The 8 outer sectors (7 open + waste-deep)
Each sector: 3 sub-areas, 1 dungeon, 1 warden (boss with discoverable weakness), 2–3 shrines, 3 secrets, 2 event signatures, ~30 monster spawns, ~22 nodes. Towns in 6 sectors, outpost in far balcony, none in waste-deep.

### 1. غابة السديم — Nebula Forest (NE) x[4800,9600] y[-5400,-1800]
Dark forest grown past the veil's edge; lantern country, deeper than غابة العتمة.
- Sub-areas: أحراش الفوانيس (5800,-3000) lantern-lit clearings; بحيرة المرايا (7200,-4200) mirror lake, fishing; قلب السديم (8600,-2600) darkest grove, elite packs.
- **Town: بلدة الفوانيس (6200,-3600)** — 4 NPCs (lantern-keeper, herb trader, hunter, storyteller), shop/board/bank-lite/stable.
- **Dungeon: كهف المرايا (7600,-4800)** — 3 rooms, mirror-light puzzles, elite حارس الستار variant.
- **Warden: حارس السديم (8800,-3800), arena 560×540** — weakness: light 3 mirror-braziers → blind 4s, ×2 dmg, shield stripped (forest lesson, scaled). Loot: عباءة السديم + shadow tome bundle; echo 85%.
- Shrines: `mx2_nebula_west` (5200,-2400), `mx2_nebula_town` (6200,-3400), `mx2_nebula_deep` (9000,-2200).
- Nodes ×22: darkwood, glowcap, poison herb, mirror crystal (new). Monsters ×30: عين الظلّ, ناسج صغير, ضفدع العتمة, حارس الستار elite ×3.
- Events: false-lantern lure; lost lantern-keeper escort.

### 2. سهول الملح والشرارة — Salt & Spark Steppe (E) x[4800,9600] y[-1800,1800]
White salt flats east of the valley; ember vents, caravan roads.
- Sub-areas: ممرّ القوافل (5800,0) road + ambush country; أحواض الملح (7200,900) salt pans, thirst-lite hazard; فوهات الشرارة (8600,-900) ember vents, rich iron.
- **Town: سوق القوافل (6600,300)** — 4 NPCs (caravan master, salt trader, mount dealer, cook), biggest outer market, board pays caravan contracts.
- **Dungeon: منجم الملح العميق (8000,1400)** — 3 rooms, collapsing salt bridges, blower elites.
- **Warden: أمير الملح (9000,300)** — weakness: lure onto wet salt pans / pour water → crust cracks, 4s stagger ×2 (desert lesson). Loot: سيف الملح + caravan saddle cosmetic; echo 85%.
- Shrines: `mx2_salt_west` (5200,600), `mx2_salt_town` (6600,100), `mx2_salt_east` (9200,1200).
- Nodes ×24: salt, sandglass, cold/rich iron, palm. Monsters ×32: crawler, dancer, blower, زاحف الرمال, سارق الظلّ.
- Events: caravan escort/rob/trade (events-team G2, home turf); salt-storm surge ×1.5 drops.

### 3. بحر القصب — Reed Sea (SE) x[4800,9600] y[1800,5400]
Marsh become inland sea; causeways, stilt villages, deep water slows.
- Sub-areas: جسور القصب (5800,3000) causeway network; غابات الغرق (7200,4200) drowned forest; مصبّ الأجراس (8600,3000) bell shallows (Ghawas lesson).
- **Town: ميناء القصب (6400,3600)** — 4 NPCs (ferryman, fish trader, reed weaver, diver), fishing hub, boat-cosmetic vendor.
- **Dungeon: غار الغوّاصين (7800,4800)** — 3 rooms, flooded, bait-and-surface elite.
- **Warden: سيّدة القصب (9000,4200)** — weakness: throw bait at 3 pools → surfaces exposed 4s ×2, shield stripped (marsh lesson). Loot: رمح القصب + mud-pearl cache; echo 85%.
- Shrines: `mx2_reed_west` (5200,2400), `mx2_reed_town` (6400,3400), `mx2_reed_deep` (9200,5000).
- Nodes ×24: reed, salted copper, mud pearl, fishing spots ×6. Monsters ×30: غاطس, سرطان النحاس, صيّاد القصب, وحش الطين elite ×2.
- Events: drowned-bell toll (follow sound to cache); stranded ferry rescue.

### 4. جبال السندان — Anvil Mountains (N) x[-4200,4800] y[-5400,-2700]
Heights continue north into true mountains; frost + foundry country, Veil Tower visible on horizon.
- Sub-areas: ممرّ المناجم ( -2400,-3600) mine road; قمم الصقيع العليا (600,-4600) high frost, wind gusts; سفوح المسبك (3200,-3600) foundry foothills.
- **Town: قرية المناجم (-600,-3800)** — 4 NPCs (mine foreman, smith apprentice, fur trader, cook), best outer smithing prices.
- **Dungeon: قلب المسبك (1800,-4800)** — 3 rooms, vent-heal guards, construct adds.
- **Warden: حدّاد القمم (3800,-4400)** — weakness: iron-hand slam sticks in anvil-ice 3s → heavy breaks joints, 4s stagger ×2 (heights lesson). Loot: مطرقة السندان + frost-iron bundle; echo 85%.
- Shrines: `mx2_anvil_west` (-3600,-3200), `mx2_anvil_town` (-600,-3600), `mx2_anvil_east` (4200,-3200).
- Nodes ×24: frost iron, ice crystal, frost pine, rich iron. Monsters ×30: ذئب الصقيع, حارس المسبك, نحّات الجليد, دبّ الحديد elite ×2.
- Events: abandoned foundry relight; avalanche cache race.

### 5. أخاديد الآبار — Well Canyons (S) x[-4200,4800] y[2700,5400]
Desert/ruins south: canyon wells, shade oases, buried contract stones.
- Sub-areas: واحة الظلّ (-2400,3600) great oasis; أخدود العقود (600,4600) contract canyon, ink pools; سهول الآبار (3200,3600) well plains, thirst pacing.
- **Town: بلدة الآبار (200,3800)** — 4 NPCs (well-keeper, water trader, guide, scribe), thirst supplies, riddle board.
- **Dungeon: سرداب العقود (1400,5000)** — 3 rooms, interrupt-the-writing elites (ruins lesson).
- **Warden: كاتب الآبار (3600,4600)** — weakness: interrupt contract channel every 25s / destroy desk → 3.5s stagger ×2, shield stripped (ruins lesson). Loot: قلم الآبار + lightning tomes; echo 85%.
- Shrines: `mx2_canyon_west` (-3600,3200), `mx2_canyon_town` (200,3600), `mx2_canyon_east` (4200,4200).
- Nodes ×22: sandglass, palm, storm ore, drowned wood. Monsters ×30: زاحف الرمال, نافخ الصهد, شاهد الحبر, كلب العهد.
- Events: dry-well choice (share water / take all / dig); mirage caravan.

### 6. شرفة الحجاب البعيدة — Far Veil Balcony (NW) x[-8400,-4200] y[-5400,-2700]
Void highlands beyond the throne balcony; reachable around the waste, outside the shard gate.
- Sub-areas: دروب الشرفة (-5200,-3600) balcony paths, void rifts; مقاعد البرد (-6600,-4600) cold-seat field (weakness practice); حافة الحجاب (-7800,-3400) veil edge, giant crack landmark.
- **Outpost: محطة الشرفة (-6000,-3800)** — 2 NPCs (watcher, tome trader), no bank, shrine + shop-lite.
- **Dungeon: قبو المقاعد (-7200,-5000)** — 3 rooms, seat-breaking puzzles, void elites.
- **Warden: حارس الشرفة (-8000,-4400)** — weakness: break 2 cold seats → 4s stagger ×2.2, shield stripped (throne lesson). Loot: درع الشرفة + void tomes; echo 85%.
- Shrines: `mx2_balcony_east` (-4600,-3200), `mx2_balcony_outpost` (-6000,-3600), `mx2_balcony_edge` (-8100,-3000).
- Nodes ×20: void iron, void wood, void thread. Monsters ×28: ظلّ العرش, حارس الفراغ, همسة صغيرة.
- Events: whisper bargain (listen/refuse); cold-seat offering.

### 7. أطلال الغرق البعيدة — Far Drowned Ruins (SW) x[-8400,-4200] y[2700,5400]
Second drowned city, older than the first; lightning storms, flooded archives.
- Sub-areas: شوارع الغرق (-5200,3600) flooded streets; أرشيف المدّ (-6600,4600) tide archive, ink pools; برج المدّ (-7800,3400) tide tower landmark.
- **Town: بلدة المدّ (-6000,3800)** — 4 NPCs (tide-keeper, salvage trader, scribe, cook), salvage board.
- **Dungeon: أرشيف الغرق العميق (-7200,5000)** — 3 rooms, lightning-rod chain rooms.
- **Warden: قاضي المدّ (-8000,4400)** — weakness: stand by lightning rods during storm channel → chain stuns warden 3s ×2 (ruins/weather lesson). Loot: مطرقة المدّ + storm ore bundle; echo 85%.
- Shrines: `mx2_drowned_east` (-4600,3200), `mx2_drowned_town` (-6000,3600), `mx2_drowned_deep` (-8100,5000).
- Nodes ×22: storm ore, drowned wood, ink covenant, fishing ×3. Monsters ×28: شاهد الحبر, ثعبان البرق, حارس الأرشيف, القاضي الغارق elite ×1.
- Events: flooding archive race; salvage guardian offer/fight.

### 8. قلب البوار الأعمق — Deeper Waste (W-central, Steadfast only) x[-8400,-4200] y[-2700,2700]
Waste continues west; endgame/Rebirth country, shelters and root country.
- Sub-areas: حقول الرماد الأسود (-5200,0) black-ash fields, ash storms; غابة الجذور (-6600,-1400) root forest; ميدان المسمار (-7800,1200) nail field, seal-nail lore.
- No town. **Dungeon: كهف الجذر العميق (-7200,-2200)** — 3 rooms, brazier-lighting (rootheart lesson).
- **Warden: جذر البوار (-8000,0)** — weakness: light 3 braziers → exposed ×2.5 (endgame lesson). Loot: قلب جذر صغير + Mythic roll; echo 85%.
- Shrines: `mx2_waste_mid` (-5400,600), `mx2_waste_deep2` (-7600,-600). (Existing `mx_waste_deep` at (-3200,0) unchanged.)
- Nodes ×18: void iron, waste ash, root heart (rare). Monsters ×24: جذر جائع, رماد ماشٍ, حارس البوار elite ×2.
- Events: ash-storm shelter choice; first-smithy echo.

### Totals (new land only)
8 sectors · 24 sub-areas · 6 towns + 1 outpost (26 NPCs) · 8 dungeons · 8 wardens (+echoes) · **23 shrines** (world total 40) · **~232 monster spawns** · **~176 nodes** · 24 secrets · 16 event signatures + global event director anchors · 4 new materials (mirror crystal, salt-pan brine, reed silk, tide ink) reusing existing item/recipe patterns.
Monster types: reuse existing roster with sector scaling (HP/dmg/XP ×1.3–×2.0 by distance band) + 8 warden definitions + 4 elite variants (tint/scale) — asset-light, no new rigs required for phase 1–3.

## Dungeons (how they fit a seamless map)
- Entrance prop + prompt in-sector; interior is a **walled enclave rect (1200×900) carved inside the same sector** (walls = prop colliders + movement clamp while inside, Veil Tower pattern), 3 rooms, exit portal returns to entrance, death = nearest shrine, keep loot, no lockout, repeatable with echo-style 85% rewards after first clear (`mx2_dungeon_clears`).
- No loading screens, no separate maps, save position stays a world position at all times.

## Travel / mount / shrine pacing (numbers)
Hero 140 px/s; mounts ×1.6–1.8 (224–252 px/s), +15% in home region (≤290 px/s); mount stamina 100, drain 6/s mounted-moving (~16.7s), regen 10/s dismounted.
- Hub spawn (400,680) → east edge: 9200px = **66s foot / ~39s mounted**; → NE corner: 11028px = 79s / 46s; → NW corner: 10696px = 76s / 45s. Corner-to-corner is a journey by design; shrines make it optional.
- **Shrine spacing rule:** ≤1800px between lit-route shrines along paths (23 new + 17 existing = 40); worst walk to a shrine ≈900px ≈ **6.4s foot**. Town-to-town hops 2400–3600px = 17–26s foot, 10–15s mounted.
- **Paths:** worn-path strips hub→sector towns→wardens (visual guide + optional +10% speed on path tiles, CEO decision at implementation; default visual-only to match v1.1). Landmark per sub-area on path sightlines (Elden rule).
- **Mount stamina fix for big map:** roads/shrines refill stamina on pass; propose drain 6→4/s while on path tiles (25s gallop) — balance team to confirm, not a gate either way.
- Minimap: formula auto-scales; at 18000px wide the 212px panel = ~85px per minimap px, so add: sector tint rects (8), town dots, dungeon dots (discovered only), shrine dots (existing), 2× toggle (existing), plus full-map panel toggle (M / long-press) with sector names in Arabic. Secrets never marked.

## Chunk culling & performance (Hajar gate — the real risk)
Current: 512px chunks, radius 1400px, ground tiles registered as specs, node/prop visibility culled at 1500/1700px, monster AI sleep >900px. At 18000×10800 naive registration = ~47,700 tile specs (64px) + ~700 entity dicts iterated per chunk-manager pass — memory and per-frame loops, not draw calls, become the bottleneck. Required upgrades, in phase 0 **before** new land ships:
1. **Procedural ground:** outer-band tiles generated per chunk on demand from `_mx2_region_at` + deterministic hash (seeded by chunk coords), cached only for active+1-ring chunks; no full-world spec table. Inner world keeps existing registered tiles untouched.
2. **Spatial hash for entities:** nodes/props/monsters/secrets/event anchors bucketed by 512px chunk; chunk manager and interaction/AI loops iterate only buckets within radius (active set ≈ 25–49 chunks), never the full arrays.
3. **Budgets (hard, Hajar-verified):** active tile sprites ≤2600; active entity sprites ≤220; AI-ticked monsters ≤40/frame (stagger far AI to 10Hz); chunk spawn/free ≤4 chunks/frame amortized; frame time on MyAndroid emulator + low-end target: no regression vs v1.1 build.
4. **Landmarks** stay visible-from-afar but capped: ≤24 landmark sprites, simple textures, no per-frame work.
5. **Audio:** reuse parent-region loops per sector (nebula→forest, salt→desert/valley, reed→marsh, anvil→heights, canyon→desert/ruins, balcony→throne, drowned→ruins, waste→waste); 1 new sting family max. APK growth target ≤3MB.

## Events placement
Global director (random-events.md) unchanged: roll 45–90s exploring, 1 active, 500–900px away same sector, gold minimap dot, cooldowns offline-safe. Expansion adds: 16 sector signatures (2/sector, above), event anchors biased to paths/town outskirts/caravan road, income cap ≤25% of sector baseline so wardens/board stay primary. Fail = lose bonus only; choices write narrative rumors, loot writes progression (separation invariant).

## Implementation phases (each shippable, gated)
- **Phase 0 — Engine headroom:** procedural outer ground, spatial hash, budgets + perf test on current world size. No visible change. Hajar perf gate.
- **Phase 1 — East:** WORLD rect widened east/north/south only in code path (`_mx2_` bands), sectors 1–3 (nebula/salt/reed) + towns/dungeons/wardens/shrines. Soufiane travel/minimap pass.
- **Phase 2 — North/South:** sectors 4–5 (anvil/canyon). Balance pass: sector scaling, board/economy sinks for new materials.
- **Phase 3 — West corners + waste-deep:** sectors 6–8, waste-gate predicate narrowing + regression tests (inner waste still gated, corners reachable, Tree exception intact).
- **Phase 4 — Living layer:** 16 event signatures, town NPC schedules/rumors (RDR2 doc), full-map panel, secrets pass.
- **Phase 5 — Release:** save v9 migration audit, smoke tests (old save load, every shrine travel, warden weakness ×8, dungeon clear/repeat, minimap/full-map, chunk budgets), Soufiane MyAndroid full-route pass, Hajar final gate, release build + source/handover update.

## Smoke-test additions (minimum)
WORLD extent/clamps; inner-world regression (bosses/gates/shrines unchanged); waste predicate (inner gated, NW/SW open, west-central gated); any-3-shards unchanged; 23 shrine travels; 8 warden weakness triggers; 8 dungeon enter/clear/exit/repeat; secret one-time ×24 (sampled); event anchor sector validity; chunk budget counters; v8→v9 migration + corrupt-id sanitize; minimap/full-map coordinate mapping at all 4 corners.
