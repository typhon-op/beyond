# Gameplay log
## 2026-12-31 master plan start
P02, P03, H01, H02, K01, K02 done locally; tests above. Push branch only. No APK/Actions.
## H03 combat HUD (2026-12-31)
Combat shows only health/meter/potions/boss bar/buttons: stats/seals card, bonus pill, drawer, minimap, tracker, region, name/clock pills hidden via _h03_tick (last HUD tick); stats/seals/weapon added to hero screen. Tests: audit_h03 10 PASS (fail-before confirmed), smoke 716 PASS. Screenshot team-only inspected (clean). Needs phone: combat readability/feel.
## H04 readability (2026-12-31)
Hero gold + enemy red ground rings (nearby alive), telegraph bright rim + pulse floor 0.42, deepest dusk tint capped 0.44->0.34, HUD labels black outline. Tests: audit_h04 7 PASS, smoke 716 PASS. Dusk screenshots hub/valley/forest team-only inspected: rings/enemies readable. Needs phone: 6-inch text/ring feel.
