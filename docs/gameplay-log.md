# Gameplay log
## 2026-12-31 master plan start
P02, P03, H01, H02, K01, K02 done locally; tests above. Push branch only. No APK/Actions.
## H03 combat HUD (2026-12-31)
Combat shows only health/meter/potions/boss bar/buttons: stats/seals card, bonus pill, drawer, minimap, tracker, region, name/clock pills hidden via _h03_tick (last HUD tick); stats/seals/weapon added to hero screen. Tests: audit_h03 10 PASS (fail-before confirmed), smoke 716 PASS. Screenshot team-only inspected (clean). Needs phone: combat readability/feel.
## H04 readability (2026-12-31)
Hero gold + enemy red ground rings (nearby alive), telegraph bright rim + pulse floor 0.42, deepest dusk tint capped 0.44->0.34, HUD labels black outline. Tests: audit_h04 7 PASS, smoke 716 PASS. Dusk screenshots hub/valley/forest team-only inspected: rings/enemies readable. Needs phone: 6-inch text/ring feel.

## V04 Bridge Keeper (arabian-jinn-slice)
- Verified: 3 phases (66%/33% HP), 6 attacks — sweep, slam (P1); toll projectiles, charge, delayed held second slam 1.1s (P2); ember rain + faster (P3).
- Opening: recover 1.6s after slam/charge/rain (was 0.8); anchor break stagger 3s, charge-wall stagger 2s.
- Quench finish: heat marks + iron strike now breaks Bridge Keeper shield + stagger 1.2+0.6/mark (was monsters only).
- Retry: instant respawn valley shrine, 212px from arena trigger, full HP — well under 10s.
- Fight length: competent bot 50.7s, 1 try, 0 potions (audit_boss_kill). New player target 2-4 min = 2.4-4.7x bot (misses, learning anchors, potion use). Tuning: do NOT raise HP 1050 — first-boss fairness gate; length comes from learning, not sponge. Phone/new-player timing still needs owner playtest (G1).
- Tests: audit_v04_bridge 12/12 PASS, smoke failures=0, boss_kill failures=0.

## K03/K04/K06/K08 (2027-01-01)
K03 warnings floored 0.5s (dancer 0.45->0.55), ground decal = true hit footprint radius per type. K04 roles (charger/ambusher/shooter/shield/summoner/poisoner/heavy) with Arabic answer floater once per type; region groups mix 3+ roles. K06 blunt combo-finisher chips shield 35% (normal hits still absorbed, smoke intact), slashing finisher bleed buildup, piercing finisher poison buildup, blunt finisher stagger 1.4. K08 _k08_feedback hit/kill/dodge/break: sfx+shake+vibration, screen_shake/vibration off switches honoured (hurt shake gated too). Tests: audit_k03_k08 failures=0, smoke failures=0. Needs phone: feel.
