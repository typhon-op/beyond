# Balance Simulation — All 7 Kings (1h push, exact tuning)
Model: swing 0.60s, hit% 92% avg, damage=(weapon+Str×0.6)×50/(50+Def), Str=9+MeleeLv, combat uptime 30% (dodge/telegraph/adds/weakness setup), weakness exploit = ×1.30 effective DPS (stagger ×2 windows + shield strip averaged). Target boss TTK: 2.5–4.5 min with weakness, +60–90s brute force. No HP sponge: raise HP moderately + phase mechanics carry time.

## Boss TTK simulation + recommended HP
| King | Rec. Lv / weapon dmg | Hit dmg | Eff. DPS | Current HP+shield | Sim TTK (weakness) | **Set HP / shield** | Target TTK |
|---|---|---|---|---|---|---|---|
| حارس الجسر | 7 / 11 | 17.8 | 8.2 | 650+80 | ~1.0m (+setup) | **1100 / 80** | 2.5–3m |
| نسّاج الظلّ | 15 / 16 | 25.3 | 11.7 | 900+100 | ~1.0m | **1600 / 100** | 3m |
| الغوّاص | 24 / 22 | 32.7 | 15.0 | 1400+120 | ~1.2m | **2400 / 120** | 3.5m |
| المارِد | 34 / 30 | 34.9 | 16.0 | 2400+150 | ~1.9m | **3800 / 150** | 4m |
| البنّاء | 44 / 38 | 39.7 | 18.2 | 3400+200 | ~2.4m | **4800 / 200** | 4.5m |
| كاتب العهد | 50 / 44 | 62.0 | 28.5 | 2400+160 | ~1.1m ⚠ Def14 too low | **4200 / 160, Def 14→30** | 4m |
| الملك السابع | 60 / 50 | 67.2 | 30.9 | 3600+240 | ~1.5m ⚠ | **6500 / 240, Def 18→34** | 4.5–5m |
Echo HP = 85% of king HP. Shield re-form = 50% initial/phase (keep). Weakness stagger ×2 dmg 3–4s (keep). If playtest TTK <2m, +15% HP; >5m, −15% HP. Never raise boss damage to fix TTK.

## XP curve simulation
`xp_to_next=40+(L-1)*35+(L-1)^2*5`, cap 60. Cumulative: Lv10 2,640 · Lv20 17,290 · Lv30 53,940 · Lv40 122,590 · Lv50 233,240 · Lv60 395,890. XP-to-next Lv50=13,760, Lv60=19,510.
⚠ **Late XP starvation:** region C monsters give 95–300 XP → 50–140 kills/level at Lv50+. Fix exact: monster XP scale = base × (1 + region_index×0.9): forest ×1.9, marsh ×2.8, desert ×3.7, heights ×4.6, ruins ×5.5, throne ×6.4. Elite ×3, Brutal ×8. Boss XP set: Haris 400, Nassaj 1200, Ghawwas 2200, Marid 4000, Banna 6000, Katib 8000, Seventh 12000 (echo 60%). Gathering node XP: valley 10, forest 25, marsh 40, desert 60, heights 85, ruins 120, throne 160. Target: 12–20 kills or 15–25 nodes per level at region level; any skill Lv10 in ~1.5h, Melee 60 in 18–25h total.
Board tasks XP = monster XP×N×0.5 (keep) but apply region multiplier. First-kill shard bonus: +25% XP for 10 min (celebration, not gate).

## Economy simulation
Income targets/hr by region: valley 350d, forest 550d, marsh 800d, desert 1150d, heights 1600d, ruins 2200d, throne 3000d (monster dinars + material sales at 40% + board). Boss dinars keep: 300/450/700/1200/1800/1800/3000; echo 40%.
Sinks exact: potion 25d / refill 10d, lantern 150d, tools 200d→region tools 600/1200/2500d, bank expand 500d then 1500d, respec 50d×points cap 2000d, upgrades +1..+5 = 20/40/80/150/300d (keep VS) then region tiers ×2.2 cost each. Merchant buy-back 40% (keep), ember iron sell 60d/buy 150d (keep).
⚠ Check: valley income 350d/h vs lantern+tools 550d = ~1.6h to gear up — good. Do NOT let material sell price exceed board gather reward/item (arbitrage): board gather pays ≥1.5× sell value.
Death ash-pile: lose 50% carried dinars recoverable once (keep); banked dinars safe — teach banking early via شُعَاع line.

## Hero survivability check
Hero HP=100+5×(MeleeLv-1) → Lv30=245, Lv60=395 (+armor Def). Boss hit 16–38 dmg = 8–15% HP/hit at region level — fair. Cap any single telegraphed hit at 25% hero max HP at recommended level; enrage +20% dmg max. Potion heal 40 flat ⚠ scales badly late: set heal = 40 + 4×MeleeLv (Lv60=280) or %: 35% max HP. Food buffs keep.
Meter: +8 hit/+12 taken/+6 kill, decay 6s → heavy every ~13 hits ≈ 25–35s in boss fight — good; adds are meter fuel (keep).

## Integration checklist (exact)
1. Apply HP/Def table above; echo 85%.
2. Apply XP region multipliers + boss XP + node XP.
3. Potion heal 35% max HP.
4. Income/sink numbers above; board gather ≥1.5× sell.
5. Rebirth scaling keep: HP 1+0.6c, DMG 1+0.35c, XP 1+0.5c; add new pattern/tier.
6. Hajar playtest gates: boss TTK 2.5–4.5m weakness / ≤6m brute; deaths ≤3 attempts median at rec. level; level pace above.
