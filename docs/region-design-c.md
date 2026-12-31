# Region Design C — أطلال المدينة الغارقة + عرش الحِجاب + أرض البوار/الشجرة
Production sprint, Beyond the Veil. Original only. Rules: zero story gates (soft difficulty only), story follows player, ProgressionData never reads NarrativeData, boss fun bar multi-phase/movement/telegraphs/adds/punish windows, every boss discoverable+exploitable weakness (optional), Arabic فصحى مبسّطة وسلسة, no shirk/prophets, الهمّاس original whisperer. Builds on cycle1/vertical-slice constants (hero, meter, weapon types/status, XP curve cap60, hotbar).

Palette additions (locked style): storm slate `#26313B`, drowned teal `#1F4A4A`, lightning bone-yellow `#F2E28A`, contract parchment `#D8D2C4`, ink violet `#4A3A5E`; void `#14161D`, veil violet `#6A4A8C`, throne copper `#8C5A2B`, cold blue `#6FC7E8` safety, ember `#E86A2C` danger — never swapped. Lightning telegraph = bone-yellow decal + rising tone; void hazard = violet decal; safe ground always cold-blue rim.

---
## 1. أطلال المدينة الغارقة — Lv50–65, lightning (SW)
Court: scribes, oath-witnesses, archive keepers. Law: *المكتوب مُلزِم*. Promise/trap: contracts binding even kings; كاتب العهد cannot break/bend/stop writing, incl. his own.
Entry «وقّع، أو ارحل. لا ثالث لهما.» Death «العقد... اكتمل.»

### Layout/hazards
- Sunken archive-city: flooded streets (slow 25% in water tiles, splash VFX), dry archive islands, lightning rods (props), contract stones (lore interact, optional), shrine at archive steps, boss arena = flooded scriptorium 16×10 tiles with 4 lightning rods + 3 contract desks (destructible props).
- **Lightning AoE:** storm cycle 9s: 3–5 strike circles r=52px telegraphed 1.1s (yellow decal + crackle), strike 26 dmg + stun buildup 40; standing in water: +50% radius chain to hero if within 70px of strike (teach dry ground). Rods attract strikes within 96px (safe-ish shadow opposite rod) — readable, dodgeable, never unavoidable overlap.
- Ink pools: slow + poison buildup 10/s; archive bells: ringing (hit) clears ink pools 20s, optional tool.

### Monsters (respawn 90s, leash 420px, no contact dmg)
| Monster | Lv | HP | Def/Eva/Acc | Behaviour | Drops/XP |
|---|---|---|---|---|---|
| شاهد الحبر Ink Witness | 52 | 240 | 10/14/30 | ranged ink bolt 18dmg telegraph 0.6s, blink-reposition when hero <70px | حبر عهد 40%, tome pages; XP95 |
| كلب العهد Oath Hound | 55 | 320 | 12/10/34 | pack 2–3, telegraphed lunge 24dmg, howl buffs pack +15% dmg 6s (interruptible) | جلد مختوم 35%; XP120 |
| ثعبان البرق Lightning Eel | 58 | 280 | 8/18/36 | swims water fast, surfaces telegraph 0.7s → chain lightning 22dmg if hero in water else 12 | قشرة برق 30%, storm ore 8%; XP140 |
| حارس الأرشيف Archive Warden (elite) | 62 | 520 | 16/8/38 | shield 60, contract slam AoE, summons 2 witnesses at 50% | مفتاح أرشيف, pristine chance 3%; XP260 |
Hidden Brutal: **القاضي الغارق** in flooded vault (optional, riddle-free: follow bells), HP900, lightning nova phases, drop مطرقة القاضي (blunt, stun 45) duplicate-protected.

### Resources/economy
- خام العاصفة `mat_storm_ore` nodes (Mining50, 4 strikes, 2–3 ore, respawn 240s; rich node in eel pool risk-scaled 4–5), خشب غارق (Woodcutting45), سمكة البرق fishing (lightning resist food), حبر عهد (spellbinding: lightning tomes), صفحات عقد (sell/board). Recipes: سيف العاصفة (slashing, lightning proc), درع الأرشيف (lightning resist 35%), tome برق. Income ~900d/h; sinks upgrades/respec/potions.

### BOSS كاتب العهد — Lv60
Arena scriptorium above. HP 2400, shield 160 re-forms +80/phase, Def14 Eva10 Acc40, speed 55 (teleports between desks), recommended Melee/Magic 45–55, lightning resist food; brute Lv58+, exploit-fair Lv48.
Phases 100–66/66–33/33–0. Attacks (telegraph ≥0.6s):
- قلم البرق: line strike telegraph 0.8s, 30dmg, leaves ink pool.
- ختم العقد: 4 circles r56 staggered, 26dmg + root 1s if hit (dodge breaks).
- استدعاء الشهود: 2 ink witnesses (cap3, meter fuel), interruptible by heavy.
- مطر العقود P2: 8 falling pages circles r44, 18dmg, pages become ink pools.
- توقيع أخير P3: boss writes giant signature across arena (safe gaps telegraphed), 36dmg lines; enrage +20% speed, storm cycle 9→6s.
**Weakness — he cannot stop writing:** every 25s (and at phase change) he must complete a contract at a desk: channel 4s, shield down, **×2 damage taken, interrupt by destroying that desk (HP120) or heavy strike → stagger 3.5s + shield stripped + his own contract binds him (rooted)**. Discovery: قَطِير/شُعَاع hint, contract-stone lore «من لا يستطيع التوقّف عن الكتابة، لا يستطيع أن يرفع يده للدفاع», observation (quill glows, bell tolls). Optional: brute force viable, desks respawn per attempt.
Loot: شظية العهد `shard_covenant`, قلم العاصفة (piercing, lightning chain proc), recipe درع الأرشيف, 1800d, XP1500. Echo صدى كاتب العهد HP2000, storm ore×3–4, 8% خوذة الكاتب duplicate-convert.

## 2. عرش الحِجاب — Lv65+, void (far NW)
Unlock: any 3 shards (majority rule); regions before it never gated. Court empty, seven seats. Law: *الباب محروس، والحارس وحيد*. Entry «أنت... يدي التي سرقتُها.» Death «الهمس... كان أعلى مني.»
### Layout/hazards
- Void causeway + throne court 18×12, seven seats (6 cold, 1 occupied), veil crack backdrop (Tree silhouette visible), shrine before court, combined hazards in rotation (ember patches, shadow dark zones needing lantern, lightning circles, void rifts pull 40px/s telegraphed) — one hazard family active at a time, announced by seat glow + Arabic banner, fair solo.
- Void rifts: telegraphed circles, 30dmg + meter drain 20 if hit; standing on cold-blue seal circles = safe + meter regen (safety colour rule).

### Monsters
| Monster | Lv | HP | Behaviour | Drops/XP |
|---|---|---|---|---|
| ظلّ العرش Throne Shade | 66 | 420 | mirrors hero weapon type, telegraphed copy-strike 28dmg | خيط فراغ; XP190 |
| حارس الفراغ Void Warden | 70 | 650 | shield120, rift slam AoE, summons shades 50% | حديد فراغ 25%; XP300 |
| همسة صغيرة Lesser Whisper | 68 | 300 | ranged whisper bolt, fear buildup (controls invert 1.5s at 100, cleansable by shrine/food) | صفحة همس; XP210 |
Resources: حديد الفراغ nodes (Mining60), خشب العدم, سمكة الحجاب; recipes mythic-track gear, anti-void food.

### BOSS الملك السابع — Lv70, final king
HP 3600, shield 240 re-forms +120/phase, Def18 Eva12 Acc46, speed 70, teleport + throne-seat summons. Recommended 55–65 + 3 shards minimum (more shards = each extra shard −5% boss shield, reward not gate).
Phases: P1 throne-bound (ranged void bolts, seat AoE, summon shades); P2 unbound (charge, rift combos, hazard rotation faster); P3 whispering (fear buildup, mirror-clone of hero 40% stats, enrage).
Attacks telegraphed ≥0.7s: رمح الفراغ line, حكم العرش circles, سرقة اليد (grab telegraph: if hit, meter emptied + 24dmg; dodge = punish), مرآة الطين clone, تمزّق الحجاب arena rifts with safe seal circles.
**Weakness — the door needed a clay hand:** throne seal (prop behind throne, HP200) is his anchor; Clay/Iron Meter heavy strike on seal (or destroying 2 of 6 cold seats, HP150 each) → **stagger 4s, ×2.2 dmg, shield stripped, line «يدي... لا تطيعني؟»**. Discovery: رَاسِف hint, shard lore, observation (seal pulses when shield reforms). Optional brute Lv68+.
Loot: لا شظية (throne is seventh piece) — تاج الفراغ البارد, recipe مسمار الختم unlocked, 3000d, XP3000, throne claim → Tree sequence. Echo صدى الملك السابع for grind (mythic mats), story king stays dead.

## 3. شجرة الرماد الخالد + أرض البوار + endings implementation
### Tree choice (after throne)
Leafless black tree, ember roots, fruit. الهمّاس speaks once. Telegraph: silhouette from hub minute1, شُعَاع warning, item lore; UI prompt + «هذا القرار لا يُلغى», hold-to-eat 3s «نعم — أقبل العرض», walk-away «لا — أرفض», auto-backup save «قبل الشجرة» (separate slot, never overwritten by autosave).
Data: `ProgressionData.endgame_path {NONE,STEADFAST,FALLEN}`, `rebirth_cycle`, `second_map_unlocked`, `first_choice_title` («الثابت»/«الساقط» permanent), shards/kings/bosses flags, lifetime stats preserved. NarrativeData: seen flags, NPC reaction stage by path/cycle; never gates. Mark of Fruit derived path+cycle (+15% dmg, −10% def, +enemy aggro radius 20%), not stored.

### No — Steadfast → أرض البوار (second map)
Ash-field beyond wound, roots under kingdoms, broken covenants settle. Only unmarked enter (lore); gameplay: new map chunk set, hazards: bargain winds (random buff/debuff offers at root shrines — always refusable, never gate), ash storms (visibility + DoT outside root shelters), root-heart arena.
Monsters: جذر جائع (root maw, HP700, burrow telegraph), رماد ماشٍ (ash walker, HP550, splits), حارس البوار (elite HP1100). Bosses: **قلب الجذر** final (HP4200, phases root slams/fruit illusions/whisper adds; weakness: forge-lit braziers — light 3 with cold iron → root-heart exposed ×2.5; optional brute).
Goal: forge shards+cold iron → مسمار الختم at root forge (Smithing60 or قَطِير service, never hard gate: either path), drive into root-heart → reseal from within → walk closing Veil home (timed escape, no fail death: stumble = retry) → ending إغلاق الحِجاب, credits, NG+ optional, title الثابت, memory whole (final fragment).
Pristine/Mythic gear drops, anti-corruption recipes from hub NPCs (food/resist/ash cloak).

### Yes — Fallen → Rebirth NG+
Eat → wake hub, bosses/shards reset, keep level/skills/gear/recipes/bank, cycle+1, tiers Kindled Ash/Black Ember/The Abyss, scaling HP×(1+0.6c) DMG×(1+0.35c) XP×(1+0.5c) applied at spawn, new behaviour per tier (extra attack pattern per boss at cycle2+, not just numbers), NPC fear/caution/regret lines by cycle, memory fragments stay. Each cycle Tree again; convergence: refuse later cycle → أرض البوار scaled to cycle; first title permanent. Ending الحارس الجديد per cycle, true completion either path.
Save migration: defaults NONE/0/false; corrupt→backup; kill-and-relaunch at Tree choice restores pre-choice backup prompt.

## 4. Lore Arabic (items/fragments, فصحى مبسّطة)
- شظية العهد: «وُقّعت بيد لم تتوقّف عن الكتابة منذ قرون. الحبر ما زال رطبًا.»
- قلم العاصفة: «يكتب على الهواء، فيردّ البرق بالتوقيع.»
- خام العاصفة: «حجر ضربه البرق مرارًا، فصار ينتظر الضربة التالية.»
- تاج الفراغ البارد: «تاج لا يلمس الرأس. من لبسه سمع الباب يتنفّس.»
- مسمار الختم: «صُنع من أسماء ملوك وحديد بارد. يد واحدة تستطيع حمله، ويد واحدة صنعته.»
- ثمرة الرماد: «رائحتها مطر على حديد ساخن. رائحة بيت لم تعد تذكره.»
- Fragment (archive): «تذكّرتَ رائحة الورق في بيتك. كان أحدهم يكتب قائمة. وكان اسمك أولها.»
- Fragment (throne): «يدك على السندان. صوت غريب يقول: هذه اليد تكفي.»
- Waste sign: «هنا تسقط الوعود المكسورة. احذر أن تدوس وعدك.»

## 5. Implementation checklist (Amine/Hajar)
Data-driven region/monster/boss resources (ids `reg_drowned`, `reg_throne`, `reg_waste`, `boss_katib`, `boss_seventh`, `boss_rootheart`); hazard telegraph system shared; weakness props targetable; echo respawn; duplicate protection; autosave before bosses/Tree; performance chunk culling + pooled projectiles; Hajar gates: weakness discoverable/optional, no unavoidable overlaps, save kill-relaunch Tree/boss, Arabic proofread, 60fps mobile, originality.
Assets: see contact sheet `btv_preview_region_c_contact_sheet_v01.png` + generator `tools/generate_region_c_assets.py`.
