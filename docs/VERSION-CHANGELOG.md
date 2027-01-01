# Beyond the Veil — Version & Changelog

Current build: **v2.7.0 (versionCode 270)** per `game/export_presets.cfg`, built locally 2027-01-01 (signed APK + AAB in `builds/`, report `v27-release-r2-r3-2027-01-01.md`). R2 exit leaks fixed, profileable removed, R3 screenshots refreshed (local renders). No phone proof (R1 skipped per Lucas); not final until Lucas device verdict. Jinn world per Lucas guide: perpetual dusk, ash/black-sand, copper/bronze/black-marble/basalt, sealed doors/covenants, incense stalls/food, ambient ash birds/copper beetles/mist wolves, flame classes; seal currency فلس الختم/درهم الختم/حلقة الجمر replacing dinars with 1:1 save migration. Device proof pending (DEVICE-PROOF-v2.5.0.md). Not device tested; not final until Lucas device verdict.
Quality status: v2.1.9 is **not final**. Lucas tested it on device on 2026-12-29 and judged that it looks like a prototype. Work now follows `MASTER-FIX-PLAN.md` P0 → P1 → P2 → P3; emulator testing is the final step after the final APK is built, followed by fixes for anything that test reveals.

## Changelog for v2.2.0 (Arabic, do not publish until emulator/device verification passes)
إصدار إصلاحي يركّز على وضوح النص العربي، عدالة الساعة الأولى، تحكّم اللمس، وقابلية هزيمة الزعيم الأول، مع خيار ٣٠ أو ٦٠ إطارًا في الثانية في الإعدادات.
توازن الخبرة والصحة: أُزيل مضاعف خبرة خفي كان يجعل المستوى ٦٠ أغلى بـ٢٨ مرة من المخطط؛ الآن مجموع خبرة المستوى ٦٠ هو ٣٩٥٨٩٠. الصحة القصوى تُحسب من أعلى مهارة قتال (القتال القريب أو السحر)، ودقة العصا تُحسب من مستوى السحر. ملاحظة ترحيل الحفظ: خبرتك المحفوظة لا تضيع، لكن مستواك قد يقفز عند أول تحميل (مثال: مستوى ٣٠ قديم يصبح ٣٥، ومن بلغ ٤٠ قديمًا يصل إلى الحد ٦٠)، ومن كان بكامل صحته يبقى بكامل صحته الجديدة.
Balance/migration (EN): removed hidden XP multiplier (Lv60 total now 395,890, was 11,251,525); max HP from highest combat skill (melee or magic, hybrid capped at 395); staff accuracy from magic level. Old saves keep raw XP and re-level upward on first load (old Lv30 -> 35, old Lv40+ -> 60); full-HP heroes stay full.
P0/P1/P2 fixes verified locally (2026-12-30 gates, device proof still pending): Arabic font fallback with zero missing glyphs; safe starter valley and fair first boss; multi-touch joystick ownership; 20:9 full-screen layout; real inventory with gear slots/lore; narrative from one JSON source (18 bosses, 148 item texts, 10 memory fragments + journal); events as playable encounters; calm HUD + help; combat lock-on/combo/weapon-family skills; distinct art for all 18 bosses and 30 mob types; 7 rebuilt towns with safe zones/guards/unique services; 8 dungeon interiors with waves/traps/mini-bosses/chests; regional boards + quest tracker; tool tiers and skill unlock cadence; 97 quests; collection/boss logs and NG+ goals. Store screenshots in `release/screenshots/` are real rendered captures from this tree (1600×900), not device captures; recapture on the final build/device before submission.

## History
- 0.1.0-cycle1: prototype — hub/valley, combat, harvest/craft, save.
- 0.2.0-cycle1: settings, title flow, autosave, camera, music, launcher icon.
- 0.3.0-cycle1: RTL/HUD fixes verified on MyAndroid.org (8/8).
- 0.4.0-vs: Vertical Slice — full hub, boss حارس الجسر + shard + echo, skills/perks/hotbar/minimap.
- 0.5.0: Region A — غابة العُتْمَة + سَبْخَة النُّحاس, bosses + shards.
- 0.6.0: Region B integration.
- 1.0.1: Soufiane v0.7 fixes — open-plaza spawn, minimap region tint/hero dot, pure title settings, visible mute checkbox, larger HUD text, inventory bidi counts. Historical release; not the current build.
- 1.1.0: map expansion, staff/tome-fuel system, برج الحِجاب, enchantment, pets, mounts, cosmetics.
- 2.0.0: local content-complete candidate; gate FAIL for true final release on evidence/premium/device grounds.
- 2.0.1: local candidate with in-world v04 sprites and HUD/boss-bar work; superseded by later 2.1.x builds, not final.
- 2.1.9: current tested build (versionCode 219). Includes Arabic hero naming, TYPHON company logo/fire presentation, cinematic shard intro with approved voice, unique boss-mechanism overlays, release-signing/provider/themed-icon fixes. Lucas device verdict: looks like a prototype; not premium and not final.
- 2.2.0: Master Fix Plan build (P0-P3), built locally 2026-12-30, signed APK/AAB, minSdk 24 / targetSdk 36, zero permissions, LICENSE/NOTICE/OFL included. Emulator test pending as final step; not final until it passes and findings are fixed.

## Jinn world v2.5.0 (2026-12-30, Lucas guide order)
- Perpetual dusk phases, ash/black-sand ground, dome houses/basalt/
  black-marble, sealed lair doors + covenant tablets, incense buy/craft/
  eat, ambient fauna, market/forge/home light pools, falling ash,
  flame-colour/density auras. Lore `game/data/jinn_world.json` +
  `JINN-WORLD-EXPANSION.md` (30 barks, 6 classes, 10 regions).
- Seal currency 1/10/100 fals/dirham/ember-ring; prices/rewards 1:1;
  old dinar saves migrate 1:1. Art 51 btv_jinn sprites, wave-2 sources
  credited in NOTICE (vinish/Delapouite/chabull CC-BY, Kenney CC0);
  no CraftPix/Sova.
- APK `builds/beyond-the-veil-2.5.0.apk` 71,404,654 B, SHA256
  `d480407bfd6db0b14f2c87d2fa40cac1f6ae4e26bee7c53a6507c7e07bc5cd37`,
  code 250, release-signed v2+v3, zero permissions, arm64.
- AAB `builds/beyond-the-veil-2.5.0.aab` 71,064,663 B, SHA256
  `2ded8781f4b62dcd69aff6d7b56c3d8eefc052d14b2919838f60a8275724a26b`,
  bundletool validate PASS.
- Tests: default 21 suites PASS (smoke 716, audit_jinn_world 42) +
  extra p0_6/p1_*/p2_*/playtest PASS. Report
  `jinn-world-v25-report-2026-12-30.md`. Local only, no upload/WasmDroid.
- Source `builds/beyond-the-veil-source-v2.5.0.zip` 84,627,720 B, 5,432 files, SHA256 `a7bce28e9617b30eb4f2d631f41d33c6b635274db729d6f26ef501eec7baadf6`, clean (no keystore/credentials/builds/backups/reference/APK/AAB/android template/.godot/raw asset packs).

## v2.7.0 (2027-01-01, local only)
- Hand-painted art + 4-direction sprites + new audio (boss themes/SFX)
  since the 2.6.0 candidate; exit-leak root fix (off-tree tile
  templates freed in `_exit_tree`, 12,466 CanvasItem RIDs -> 0);
  `profileable shell=true` removed from Gradle manifest and template
  APK (`tools/remove_profileable.py`); L3 dusk test updated to the
  lightened design band (noon 0.09-0.105).
- APK 113,577,486 B SHA256 `d678866a80dd42d038c6ca3a069287e65a3b7837f6d5f3d759bd88d498dfd583`;
  AAB 113,169,366 B SHA256 `18302b07fcc53e7794b4014ceec70cd72742af9cdd083cc57b88cf563120daf8`
  (bundletool from exact APK; Gradle preset blocked by sandbox SSL).
- Zero permissions, minSdk 24 / targetSdk 36, arm64, release-signed.
  Store screenshots refreshed as local 1600x900 renders (not phone).
