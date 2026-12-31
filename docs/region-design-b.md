# Region Design B — صحراء الصَّهْد + مرتفعات الحديد
Beyond the Veil. Original only. Pillar: story follows player, zero story gates, soft difficulty only. Arabic: فصحى مبسّطة وسلسة. Boss bar: fun like Nydrax (multi-phase, movement, telegraphs, adds, punish windows), every boss discoverable+exploitable weakness, optional.
Shared formulas from cycle1-design: hit% clamp(75+2*(Acc-Evasion),50,95); dmg weapon+Str*0.6; mitigation 50/(50+Def); no contact damage; Clay/Iron Meter heavy strips elemental shield.

---
## 1) صحراء الصَّهْد — West, Lv30–40, boss المارِد
Court: shade-lords/water-brokers. Law: *shade is a debt.* Promise: body never thirsts; desert drinks through him, shade flees kingdom.
Palette add: sand pale #D9B380, sand shadow #A67C4E, mirage teal #4E8C8C (danger-adjacent, never safety blue), sun white-bone #EDE3C8, shade violet #4A3A5E.
### Hazards
- Heat/Thirst meter (runtime): outside shade +2/s, in shade -6/s, drinking water flask resets. At 100: stamina regen halved, -1 HP/2s, screen heat shimmer. Never instant death; shade rocks, ruins, palm-ash trees, night? (no day cycle) create shade pools (dark violet decals, readable).
- Mirage pools: teal shimmer, walking in = slow + spawn ambush 30% or empty; real oasis = cold-blue edge + birdsong cue (audio) + ripple. Discoverable difference, taught by item lore.
- Sandstorm gusts (telegraphed wind lines 1.5s): push player/monsters, ranged accuracy -20% during, 6s.
- Quicksand patches: slow 50%, dodge escapes, monsters also slowed (exploit).
### Monsters (3 + elite)
1. **زاحف الرمال** Sand Crawler Lv30 HP180 Def18 Eva14: burrows (sand mound telegraph), pops up bite arc 22 dmg, burrow again. Weak: hit mound with blunt = forced surface stunned. Drops: جلد رملي, dinars 18-30, XP melee 95.
2. **سارق الظلّ** Shade Thief Lv34 HP240 Def22 Eva26: teleports between shade pools, dagger dash telegraph line 30 dmg + steals 5 stamina. Weak: fight in open sun = no teleport, Eva 10. Drops: خنجر ظلّ (piercing), قماش الظلّ.
3. **نافخ الصهد** Heat Blower Lv37 HP320 Def26 shield40: heat-wave cone telegraph, summons mirage copies (1 HP, shimmer). Weak: meter heavy strips shield; water flask throw = steam stagger 2s. Drops: قلب صهد, زجاج رملي.
Elite/Brutal: **جمل العظام** Bone Camel Lv40 HP900: charge + sand spit AoE, rare سرج العظام (mount cosmetic/backpack +10 slots? cosmetic only + stamina regen). Board of Whispers target.
### Resources / recipes
Nodes: صخرة زجاج رملي (mining 30, 4 strikes, زجاج رملي x2-3, XP55), نخلة رماد صحراوية (woodcutting 30, خشب نخل x2-3 + تمر رماد food), بئر قديمة (water refill, fishing rare سمكة سراب), ملح صهد deposits.
Recipes: قارورة ماء كبيرة (زجاج رملي3+جلد رملي1, thirst capacity+), درع قماش الظلّ (قماش الظلّ4, heat resist+40%), سيف زجاج رملي (slashing, bleed+), تمر محشو (cooking, stamina+thirst), عدسة سراب (carving, reveals mirage vs oasis).
Gear tier: sandglass/shade-cloth, between copper and frost steel.
### Boss: المارِد Lv40
Arena: circular well court, 4 shade pillars (destructible? no—shade pools move), central dry well, mirage pools ring.
HP 2400, Def30, elemental shield 150 (re-forms 75/phase), Eva18.
Intro (locked): «أنت عطشان. أعرف رائحة العطش.» Defeat: «ماء... أخيرًا، ماء.»
Phases 100/66/33%.
Attacks (all telegraphed):
- Thirst Drain (channel beam 2s, break LoS behind pillar): fills thirst +40, heals boss 30 if full channel.
- Sand Wave (expanding ring, jump/dodge through gap): 38 dmg.
- Mirage Clones x3 (one real: real casts shadow, clones don't — discoverable): clone hits 15.
- Shade Theft: shade pools shrink/move to boss, arena heat rises 10s.
- P2: Sandstorm + crawler adds x2 (meter fuel). P3: Sun Spear rain (target circles), enrage thirst drain faster.
**Weakness — shade + water:** Fight from shade: his heat shield doesn't re-form while player in shade; throw water flask / lure Thirst Drain into dry well then strike well chain = water burst, boss staggered 4s, x2 dmg, shield stripped. Hints: شُعَاع line «الظلّ دَين، والماء سرّ», item قارورة ماء lore, observation (he avoids shade pools, flinches at splash SFX). Optional: brute force Lv42+ with heat gear.
Loot: شظية الصهد (locked lore), رمح السراب (piercing, mirage dash), recipe درع المارِد, 1200 dinars, XP 2500. Echo صدى الملك: HP2000, drops قلب صهد/helm 10% duplicate-protect.
Lore Arabic (new): region title card «صحراء الصَّهْد — هنا يُشترى الظلّ بالماء.» Item رمح السراب: «يبدو بعيدًا وهو قريب.\nصاحبه لم يعطش، فعطشت الصحراء كلها.» NPC shade-broker سَلامة (optional, never gates): «اجلس في ظلّي. الحساب بعدين.» / fallen: «ظلّك صار أثقل منك.»
### Quests/board
Radiant: hunt crawlers, gather sandglass, elite bone camel, escort water (optional). No gates.

---
## 2) مرتفعات الحديد — North-East, Lv40–50, boss البنّاء
Court: mason-clans/frost-architects. Law: *built must outlive builder.* Promise: cold iron obeys hands like clay; takes his hands each century.
Palette add: frost pale #CFE3EC, ice deep #5E8CA8, iron dark #3A4149, iron bright #B9C4CC (core), rust #7A2E22, forge ember accent only.
### Hazards
- Slippery ice: momentum, dodge distance +40%, stopping slide; rough stone/snow = normal grip (readable texture). Monsters slide too (exploit: lure chargers into walls = stagger).
- Frostbite meter: outside braziers/wind shelter +1.5/s, at 100 slow 30% + -1 HP/2s; braziers, forge vents, fur cloak reduce. Mirror of thirst, different feel (shelter vs shade).
- Falling icicles: shadow telegraph circles, 28 dmg, can hit monsters.
- Wind gusts on bridges: push, telegraph snow lines.
### Monsters
1. **ذئب الصقيع** Frost Wolf Lv40 HP300 Def28 Eva24: pack x3, circle + lunge telegraph, slide overshoot punish. Weak: blunt stun, lure into wall. Drops: فرو صقيع, ناب حديدي.
2. **حارس المسبك** Foundry Guard Lv44 HP520 Def42 shield60: hammer slam AoE ring, forge-vent buff (heals near vent). Weak: pull away from vent / meter strip / ice slide slam misses. Drops: قلب مسبك, حديد صقيعي.
3. **نحّات الجليد** Ice Sculptor Lv47 HP420 Def34: ranged ice shards fan, creates ice statues (cover/blockers, destructible, drop loot). Weak: slashing statues chain-shatter AoE hurts sculptor. Drops: بلّورة جليد, إزميل بارد.
Elite: **دبّ الحديد** Iron Bear Lv50 HP1500: charge wall-stagger, roar icicle fall, rare مخلب الحديد (blunt weapon).
### Resources/recipes
Nodes: عرق حديد صقيعي (mining40, حديد صقيعي x2-3 XP80), صنوبر صقيعي (woodcutting40, خشب صقيعي + راتنج), بلّورات جليد (carving), سمك جليدي pools.
Recipes: سيف/مطرقة حديد صقيعي (frost slow proc), عباءة فرو الصقيع (frostbite-60%), حذاء المسامير (no slide, optional QoL never required), حساء صقيعي (cooking frost resist), درع البنّاء set.
### Boss: البنّاء Lv50
Arena: circular forge-foundry, 4 forge vents, iron constructs statues, ice floor ring + stone center.
HP 3400 Def38 shield200 (re-form 100/phase) Eva14.
Intro locked: «انظر ما بنيت بيدين تحترقان.» Defeat: «الحديد... يبقى بعدي.»
Attacks: Iron Hand Slam (huge telegraph hand shadow), Construct Summon x2 (statues animate), Forge Vent Eruption (vents telegraph), Ice Floor Shatter P2 (ice ring cracks, safe stone islands), Iron Rain P3 (target circles), Grab-and-Forge (dodge or big dmg + weapon heat debuff).
**Weakness — his hands/constructs:** Meter heavy on his iron hands when slammed down (stuck 3s) = finger joints break, stagger 4s x2; or lure constructs' slam into forge vents = explosion hurts boss, turns construct friendly 10s. Hints: قَطِير «الحديد يطيعه، لكنه يأخذ يديه. اضرب اليد لا الرجل.», item lore, observation hands spark/crack. Optional brute Lv52+.
Loot: شظية البنّاء, مطرقة البنّاء (blunt, construct bonus), recipe درع حديد صقيعي كامل, 1800d, XP4000. Echo drops قلب مسبك/gauntlets 10% dup-protect.
Lore: title «مرتفعات الحديد — ما بُني هنا لا يموت.» مطرقة البنّاء: «ثقيلة كأنها تحمل يدين.\nالحديد يتذكّر من لمسه أولًا.» NPC mason حَجَر (optional): «ابنِ شيئًا يبقى. أو ارحل.» fallen: «بنيتَ قبرك بنفسك؟»
### Balance/implementation notes
Amine: thirst/frostbite runtime meters (not saved), shade/shelter Area2D, slide physics flag per tile, boss data-driven phases. Hajar gates: weakness discoverable+optional, hazard never soft-lock (shade/shelter always reachable), solo fair at region level with exploit, +2 levels without. Soufiane screenshots: shade readability, ice vs stone, boss telegraphs.
Asset list generated: see contact sheet btv_preview_region_b_contact_sheet_v01.png; naming btv_<cat>_<name>_v01.png.
