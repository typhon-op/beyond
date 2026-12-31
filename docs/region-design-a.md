# Region Design A — غابة العُتْمَة + سَبْخَة النُّحاس
Team A production sprint. Original only. Pillar: story follows player, zero gates, soft difficulty. Boss bar: fun like Nydrax — phases, movement, telegraphs, adds, punish windows. Every boss: discoverable/exploitable weakness, optional.
Palette extensions: forest deep #14201C, moss #3E5C3A, poison #7FB069, lantern brass #C47F42, shadow violet #3B2E4F; marsh water #1F3A3D, copper mud #6B4A2F, reed #5E7A4A, salt #D8D2C4.

## 1) غابة العُتْمَة — Lv10–20, North
Law: *what is hidden is owned.* Court: listeners/veil-weavers. Hazard: darkness — beyond lantern radius accuracy/evasion fall, shadow monsters stronger; poison pools/spores (DoT, cooking antidote). Brass lantern upgrade extends radius; shrine braziers = safe light islands.
Resources: خشب الظلّ (darkwood), عشب السمّ (poison herb), حرير العتمة (shadow silk), فطر مضيء (glowcap, lantern fuel/food).
Recipes: lantern upgrade (brass+glowcap), antidote (herb+cooked fish), poison tome (herb+silk), darkwood bow/staff, shadow cloak (silk, +evasion in dark).
Monsters:
- عين الظلّ (Lv10, HP55): floating eye, blink-dash, telegraph stare beam; weak in lantern light (+50% dmg taken).
- ناسج صغير (Lv12, HP70): spider-weaver, web slow zones, poison bite; burn webs with ember/food fire.
- سامّ المستنقع الصغير/ضفدع العتمة (Lv14, HP85): poison spit arc, leap; piercing weak.
- حارس الستار (Lv16 elite, HP180): veil knight, teleport behind player (sound cue), combo slash; punish after 3rd slash.
Boss: نسّاج الظلّ (Lv18, HP900, shield 100) — promised to see everything hiding; sees only hiding things.
Arena: circular web court, 4 braziers (lightable/extinguishable), web bridges slow player.
P1: web shots, summon eyes, darkness pulses shrink safe light. P2 (66%): weaves shadow copies (one real — real casts shadow), poison rain telegraphs. P3 (33%): lights out phases, boss hunts by sound — move slowly/stop to break tracking, enrage speed.
**Weakness:** stand in lantern/brazier light — he cannot see you clearly; light braziers (4) to blind him 4s, ×2 dmg, shield stripped. Discovery: رَاسِف/شُعَاع hint, item «خيط العتمة» lore, observation (he misses in light). Optional: brute force Lv20+.
Loot: شظية العتمة, عباءة النسّاج, قوس خشب الظلّ recipe, 450d, duplicate protection; echo صدى الملك (shadow silk, 10% veil helm auto-convert dup).
NPC/lore Arabic: «في الغابة، من يختبئ يُملَك. ومن يقف في النور... لا يراه الملك.» Memory fragment: smell of rain on wood, a door left open. Item: «خيط العتمة: خيط لا يُرى إلا حين لا تنظر إليه.»

## 2) سَبْخَة النُّحاس — Lv20–30, South
Law: *marsh keeps what it catches.* Court: dredgers/copper-divers. Hazard: mud/water slow (boots/food resist), ambushes from water (ripple telegraph), copper lightning rods in storms (telegraph circles).
Resources: نحاس مملّح (salted copper), قصب السبخة (reed), سمك النحاس (copper fish), ملح أبيض (salt), لؤلؤة الطين (mud pearl rare).
Recipes: salted-copper armor/weapons, marsh boots (reed+leather, no slow), salt cure food (+poison resist), copper lure (better fishing), storm rod (lightning resist).
Monsters:
- غاطس صغير (Lv20, HP110): ambush lunge from water, ripple cue; hit during surface = crit.
- سرطان النحاس (Lv23, HP160, high defence): claw slam AoE, shell — blunt/status bypass, flip with heavy strike.
- صيّاد القصب (Lv26, HP130): reed spear thrower, retreats into water heal; poison stops heal.
- وحش الطين (Lv28 elite, HP320): mud golem, pull-in vortex, split into 2 small at 50%.
Boss: الغوّاص (Lv30, HP1400, shield 120) — promised everything drowned is his; pulls living down to complete collection.
Arena: flooded court, 3 dry islands, deep pools (slow+DoT breath), floating loot bait points, copper bells.
P1: dive ambush (ripple→lunge), water jets, summon divers. P2 (66%): flood rises (islands shrink), whirlpool pull, thrown drowned weapons. P3 (33%): storm + lightning rods, boss enraged, collection frenzy grab (dodge or mash free).
**Weakness:** throw bait — dinars/loot/fish into pool; he must collect it, surfaces exposed 4s ×2 dmg shield stripped; ring copper bells to stun dive. Discovery: بَرْبُور hint («هو لا يترك شيئًا يغرق»), item «عملة غارقة» lore, observation. Optional brute Lv32+.
Loot: شظية السبخة, رمح الغوّاص, درع النحاس المملّح recipe, 700d, duplicate protection; echo (mud pearls, 10% diver mask dup-convert).
NPC/lore Arabic: «السبخة لا تسرق. السبخة تحتفظ. الفرق... أنك تستطيع أن تطلب، إن عرفت الثمن.» Memory fragment: cold water, hands pulling a net, laughter. Item: «عملة غارقة: وجهها ممسوح، لكن الغوّاص يعرف صاحبها.»

## Integration notes
Data IDs: mon_*, boss_nassaj_alzill, boss_alghawwas, node_darkwood, node_poison_herb, node_salted_copper, node_reed. Hajar gates: weakness discoverable+optional, lantern/darkness fairness, ambush telegraphs readable, no soft-lock in mud/web, solo TTK checks.
Assets: see contact sheet btv_preview_region_a_contact_sheet_v01.png; generator tools/generate_region_a_assets.py.
