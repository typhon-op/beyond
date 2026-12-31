# Veil Tower — بُرْج الحِجاب (v1.1 phase 2, implementable)

Inspired by Metin2 Demon Tower structure (9 floors, varied floor tasks, floor-6 smith after boss, upper floors harder, final boss). All names/content original to Beyond the Veil. Lucas rule: floor-6 smith gives **GUARANTEED enchantment once per run, choose item, dinars only** — stronger than Metin2 (theirs: no materials but normal fail chance). This is the tower's headline reward and the safe path vs risky field enchantment.

## Entry / rules
- Location: new landmark in map-expansion outer band (heights/ruins border), door interact; shrine outside.
- Soft level: recommended Combat/Magic 25+ floors 1–6, 40+ floors 7–9. No hard gate (story-follows-player); warning line only: «هذا البرج لا يرحم الضعفاء».
- Solo offline instance: separate tower scene/rooms (reuse arena code), exit portal each floor (leave = run ends, keep loot/XP, smith charge resets only on new run after cooldown).
- Death: respawn at tower shrine, run ends. Ash pile at floor entrance (retrievable next run).
- Repeat/cooldown: unlimited entry; guaranteed smith charge 1×/run, and max 1 guaranteed enchant per real 20 min (offline timestamp in save; clock-rollback = charge stays used). Floors scale +rebirth cycle.
- Timer: none hard; soft clear-time bonus chest if <25 min.

## Floors (task variety, original)
1. **حجر الصلابة** — destroy the Veil Stone opposite entrance while adds respawn. Teaches stone DPS.
2. **القاعة الصامتة** — kill all mobs (aggressive), mixed region types scaled.
3. **حارس الطابق** — mini-boss (Brutal-tier, weakness: break 2 braziers → stagger) + adds. Loot: tome bundle.
4. **الحجر الكاذب** — destroy حجر الوسواس → 7 false stones spawn, 1 true (hint: true stone hums/shimmers, lore line from رَاسِف if met; wrong stone = mob wave, no fail state). 15-min soft counter for bonus only.
5. **الأختام الخمسة** — waves drop مفاتيح حجرية; place 5 keys on seals; each seal = wave. Loot: carving gems.
6. **الملك المتكبّر + الحدّاد** — boss (3 phases, weakness: stillness in light circle breaks tracking, echo of نسّاج lesson) with adds; kill boss LAST or adds enrage (Metin2 lesson, telegraphed warning). Then **الحدّاد الصامت** appears.
   - **Guaranteed enchant:** choose 1 owned weapon/armor/staff → +1 enchant tier, 100% success, dinars only (cost table below), no gems/materials, once per run. Cannot exceed max tier; if all maxed, smith offers gem bundle instead (no wasted run).
   - Talk again → ascend to floor 7 (soft rec. 40+, no hard lock — Lucas zero-gate rule overrides Metin2 lv75 lock).
7. **أحجار الموت** — destroy 4 stones → حجر القتل spawns with waves; chest drops خريطة البرج (true) or false map (retry stone respawns; pity: 3rd chest guaranteed true).
8. **المفتاح الحجري** — kill waves for مفتاح الختم among false keys (false = trap wave), use on monument door. NPC روح السادن gives weakness hint for final boss.
9. **قابض الرماد (final boss)** — 3 phases, summons, void rifts, meter steal; weakness: light 3 braziers during channel → exposed ×2.5 (Tree lesson reused), shield strip. Loot below.

## Guaranteed enchant cost (dinars only)
Tier +1→+2: 500 · +2→+3: 1,200 · +3→+4: 3,000 · +4→+5 (max): 7,500. Staff/armor same table. Field enchantment keeps fail risk (cheaper materials, chance shown); tower = safe, expensive, once/run — risk/reward loop intact.

## Rewards
- Per floor: XP/dinars/tomes scaled to floor; gems floors 5/7; smith charge floor 6.
- Final: صندوق البرج — guaranteed Mythic-tier roll item or عصا البرج (staff, ash/void dual-match alt), title «صاعد البرج», cosmetic lantern color, 5,000d, echo repeat = 85% loot, smith charge still 1×/run.
- First clear: permanent tower shrine travel unlock.

## Save / implementation
- Save v7+: `tower_best_floor`, `tower_clears`, `tower_smith_last_used` (unix), `tower_title`. Run state runtime only; enchant writes normal item tier (existing system).
- Modular `_vt_` section, reuse boss/telegraph/projectile/shrine code, floor rooms = 9 arena rects in one scene, append-only spawns.
- Assets needed: tower exterior + 9 floor tiles/props, veil stones, seals, false/true key, smith NPC (الحدّاد الصامت), final boss sprite, chest, icons (map/key/title). Audio: tower loop, floor-clear sting, smith hammer, final boss intro/defeat (reuse region families, new tower loop).
- Smoke tests: entry/exit, each floor task complete, false stone/key paths, smith guaranteed +1 dinars-only once/run + cooldown, max-tier fallback, death/ash pile, final loot/title, save migration.
- Gates: Soufiane MyAndroid tower run screenshots → Hajar PASS/FAIL (balance: clear 20–35 min at rec. level, smith economy vs field enchant).

## Sources (research only, no copied content)
Metin2 Demon Tower wiki/guide: 9 floors, floor tasks, floor-6 blacksmith after Proud Demon King (material-free upgrade, normal chance, once per player), lv40 entry / lv75 upper, Death Reaper final.
