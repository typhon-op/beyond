# Vertical Slice Audit — Hajar + Rim (G1)
Build: v0.4.0-vs (code 4), 30MB, arm64, debug-signed, com.lucas.beyondtheveil. APK aapt-verified.
Tests: re-run by QA headless — 125/125 PASS, failures=0 (import exit 0; harmless ObjectDB leak warning at test exit).

## Verified vs vertical-slice-design.md
- Boss حارس الجسر HP650 + shield80, 4 chain anchors HP60, anchor break = stagger 3s + shield strip + x2 window, phase2 at 66%, shard + مطرقة العبور loot, armor recipe, echo HP550. Weakness discoverable (قَطِير hint + objective line «انظر إلى السلاسل»), optional.
- Hub: bank deposit/withdraw, Board 3 tasks + claim, شُعَاع buy/sell, قَطِير upgrade +1, smelt, fishing cast/catch, cooking, shrine rest/fast travel, perk point, skills/inventory panels, hotbar4, minimap.
- Save v3 VS fields, old-save migration, corrupt-save backup, progression/narrative separation, meter runtime-only.
- No «قيد التطوير»/placeholder/TODO in main.gd. Assets: 606 sprite files, 64 audio files in project (incl. region batches).

## VERDICT G1: FAIL — evidence items only
1. No Soufiane MyAndroid screenshots of v0.4.0-vs (boss arena, NPC services, panels, RTL, touch). G1 requires on-device proof.
2. Boss fun (Nydrax bar) unproven by human playtest: code/tests prove mechanics, not feel/TTK/pacing. Balance numbers implemented, not playtested.
3. Kill-and-relaunch on device unproven for v0.4 save v3.

## Vs 99% final bar: FAIL (expected, slice only)
- 1/7 kingdoms; debug-signed 0.4.0; animation limits (monster/boss single-direction, NPC idle); minimap simple; region content not integrated.
- Release signing, full Arabic proofread, performance on real phone pending.

## To flip G1 PASS
Soufiane MyAndroid pass clean (title/hub/NPC/bank/board/shrine/boss/panels) + kill-relaunch save proof + Lucas/CEO boss-feel verdict. Then Production.
