# Gameplay log
## 2026-12-31 master plan start
P02, P03, H01, H02, K01, K02 done locally; tests above. Push branch only. No APK/Actions.
## H03 combat HUD (2026-12-31)
Combat shows only health/meter/potions/boss bar/buttons: stats/seals card, bonus pill, drawer, minimap, tracker, region, name/clock pills hidden via _h03_tick (last HUD tick); stats/seals/weapon added to hero screen. Tests: audit_h03 10 PASS (fail-before confirmed), smoke 716 PASS. Screenshot team-only inspected (clean). Needs phone: combat readability/feel.
## H04 readability (2026-12-31)
Hero gold + enemy red ground rings (nearby alive), telegraph bright rim + pulse floor 0.42, deepest dusk tint capped 0.44->0.34, HUD labels black outline. Tests: audit_h04 7 PASS, smoke 716 PASS. Dusk screenshots hub/valley/forest team-only inspected: rings/enemies readable. Needs phone: 6-inch text/ring feel.
## S03/S05/S06/S07 (2027-01-01)
S03 armor weights: heavy dodge cd x1.25/magic x0.95, leather x1.0/x1.05, cloth x0.90/x1.15; no lockout; inventory compare ▲/▼ + weight, detail green/red. S05 class follows weapon (melee/mage/archer), skills at 5/15/30 (whirlwind/shield-break/leap, burst/frost-ring/blink, triple/trap/back-step) via try_class_skill 6s cd, perk choice of 2 per tier defined. S06 balance print _s06_balance_lines + docs/balance-s06.md; crawler hp 30->45, dancer 48->60 (3.2/4.3 starter hits, target 3-6); class kill times within table at 1/15/30/45/60. S07 sell-all-junk keeps equipped/hotbar/accepted-quest items, loot one line helper, board hunt+boss_echo repeatable verified. Tests: audit_s03_s07 failures=0, smoke failures=0. Needs phone: class skill button/feel (no HUD button wired yet), weight feel.
