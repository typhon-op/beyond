# Project Discovery — Beyond the Veil (ما وراء الحِجاب)
Date: 2026-12-29. Audit only; no game files modified for this report.
Evidence labels: **[Verified]** repo/docs/code inspected · **[Screenshot]** observed in supplied/captured shots · **[Assumption/Unverified]** not proven.

## 1. Identity & vision [Verified: SPEC.md, LORE-BIBLE.md, STORY-AR.md, HANDOVER.md]
- Fully offline, single-player, 2D top-down real-time action RPG, Arabic RTL فصحى مبسّطة وسلسة, mobile-first landscape, Godot 4.8.
- Player: ordinary human smith, amnesiac, pulled by الملك السابع through الحِجاب العظيم into أرض المَارِج, kingdom of the Jinn (عالم الجن). Jinn = smokeless fire, cannot forge cold matter; clay hand + cold iron can claim 6 Seal Shards from 6 regional kings; any 3 unlock عرش الحِجاب. Endgame شجرة الرماد الخالد: refuse → الثابت/أرض البوار/مسمار الختم/reseal/home; eat → الساقط/Mark of the Fruit/Rebirth NG+.
- Pillar (Lucas): **the story follows the player, not the opposite.** Zero story gates, all regions minute one, soft difficulty, any-order bosses, reactive NPCs never gate, strict ProgressionData/NarrativeData separation.
- Cultural rules: no shirk, no prophets; الهمّاس original figure.
- Art direction (established, do not redesign): dark fantasy Jinn world; dark copper/ash grey/charcoal, cold blue flame, ember particles; painted 3/4 overhead, warm forge/torch pools vs cold ambient, muted weathered biomes, ornate stone/bronze/gold-black UI. References inspiration only: Curse of Aros systems, Elden Ring, Skyrim, Vampire's Fall weapons/art lessons. All names/art/lore original.
- Unique: Arabic-first RTL offline ARPG, Jinn mythology without shirk/prophets, forge-vs-fire core, zero-gate open world, discoverable boss weaknesses.

## 2. Asset inventory [Verified counts]
- `game/` 87MB; assets 3,118 files: sprites 2,908, audio 156, ui 52, fonts 2 (Noto Sans Arabic). ~1,480 png/webp images.
- Characters: hero + hub NPCs رَاسِف/قَطِير/بَرْبُور/شُعَاع + region NPCs, v04 premium frames re-matted complete (54 frames), scale 0.62, shadows/Y-sort. Status: complete-ish; derived from concept poses, not hand-painted true 3/4 walk cycles [Screenshot+reports].
- Enemies/bosses: ~30 mob types, 7 kings + 8 wardens + tower/endgame bosses; 279 mob/boss/pet/mount frames foreshortened 3/4, anchored. Complete functionally; silhouette/pose quality partial.
- Environments: world 18,000×10,800, 7 kingdoms + hub عَتَبَة الرَّماد, 7 towns/outpost, 8 dungeons, 24 sub-areas, 24 secrets, 23 shrines, برج الحِجاب 9 floors. Tiles: 120 variants/15 biomes + detail overlays, luminance-normalized/seamless wrap. Props: stalls/houses/fences/barrels/crates/lanterns/well/signpost/rocks/vegetation scatter.
- Animations/VFX: idle/walk/attack frames, hit-stop, footstep dust, ember motes, region grade/fog, light pools, loot beams/frames. Partial: some frames derived, fog not visually confirmed in forest earlier.
- Audio: 156 files, original synthesized SFX + OGG ambience/music, region audio, combo/dodge/pity cues. Complete set; quality unproven on device [Unverified].
- UI: premium title/HUD/minimap/full map, ornate circular buttons, icons incl. weapon/item icons, Arabic panels. Complete functionally.
- Placeholders/unfinished: release screenshot placeholders (replace with device captures), cobble-vs-slab tile families, grey-jagged rock/node silhouettes, flat crates/stalls, simple bushes, pale signpost. No white missing-texture placeholders confirmed — pale sprites were root cause [Verified reports].

## 3. Gameplay systems
Complete [Verified code/tests/reports]: movement/dodge (buffering, perfect-dodge slow-mo), real-time combat, combo meter, classless skills cap 60 learn-by-doing + perks 5/15/30/45/60 + respec, gather (mine/wood/fish) → craft/smith/cook/alchemy/carve/spellbind, inventory/equipment/hotbar, loot rarity + item-display drops + pity/Ashen Luck + duplicate protection, weapons blunt/slash/pierce/staff+tome-fuel, upgrades +1..+5/enchant risk/gems/sockets, tower guaranteed enchant once/run, pets/mounts/cosmetics/stable, bank/board/shrine teleport/shop, NPC dialogue reactive, quests/board/radiant, living world schedules/reputation/rumors/payback, 12 random events, day/night, rotating regional bonus, autosave + backup fallback (save v10), settings audio/vibration/graphics/touch layout, Android Back pause/confirm.
Partial: boss fun/balance (sim + playtest agent only), economy tuning, phone performance, true painted animation, adaptive music/dynamic lights/fog layers (deferred), swipe hotbar (deferred).
Planned/deferred: hand-painted repaint tiles/rocks, device-capture store shots, final device/browser proof.

## 4. Technical architecture [Verified]
- Godot 4.8 stable, GDScript, GL Compatibility, viewport 1600×900 canvas_items stretch, landscape.
- Code: `game/scripts/main.gd` 11,724 lines / 476 functions (monolith with modular appended sections: _idea_/_vr_/_mo_ etc.), `progression_data.gd` 422 lines, `narrative_data.gd` 25 lines; `game/main.tscn`, `game/data/narrative_data.json`, `game/export_presets.cfg`.
- Rendering: 2D sprites, LINEAR filtering illustrated assets, ground z=-1, Y-sort feet origin, contact shadows, CanvasModulate/light pools/fog, chunk culling.
- Terrain: tile scatter + biome crossfade + wash patches (not a formal TileMap chunk system in evidence) [Verified reports; exact internals in main.gd].
- UI: manually positioned Controls, LTR layout + right-aligned Arabic (RTL layout_direction caused clipping — locked lesson).
- Input: touch joystick/buttons + keyboard actions in project.godot, multi-touch, touch-layout customization, hitboxes +20%.
- Android: arm64, minSdk 24 target 36, package com.lucas.beyondtheveil, zero permissions/offline, JDK17 + SDK, release keystore outside repo (secret never in deliverables), themed-icon fix script.
- Tests: `game/tests/smoke_test.gd` (526+ PASS latest), `playtest_agent.gd`, `shot_cycle.gd` + shot_map/vf2/vf3 harnesses.
- Risk: monolith main.gd maintainability; appended modules; pre-existing freed-object error in shot-cycle transitions.

## 5. HUD & controls [Verified latest master-overhaul]
- Top: slim status card 542×118 (HP/stamina/weapon/iron), clock pill, seal pips, bonus-region label, boss portrait bar only in boss, subtitle scrim, low-HP vignette, combo label.
- Left: compact joystick 136/60, minimap 176 wide framed + الخريطة header, tap → full-screen map; أدوات drawer (مطية/رفيق/كتاب), navigation inventory/skills.
- Right: attack 132 dominant, dodge/heavy 104, interact 92, تبديل small, clearances 18–110px zero overlap, all targets ≥48px safe area; Yassine control lead, Hajar audit.
- Bottom: quick bar uniform 104×52, كتاب corner badge.
- Customization: touch layout, idle opacity 0.60–0.72/press 1.0, graphics/audio/vibration settings.
- Limitations: top HUD still larger than competitor [Screenshot]; ergonomics geometry-verified, not real thumbs/device [Unverified].

## 6. History & locked decisions
2026-12-28 prototype→vertical slice; 2026-12-29 regions A/B/C/endgame, alpha, v1.0.1 + v1.1.0 delivered muse.ai (expire 2026-12-31), map/staff/tower/pets/mounts, big map/living world/events, premium art v02–v05, UI/minimap/VF2 lessons, brainstorm ideas, visual polish/repair/master overhaul. Smoke grew 125→526+.
Locked: offline solo, real-time, Arabic RTL, zero gates, any-3-shards, boss weaknesses + Nydrax fun bar, quality > speed, 99% final bar, no uploads/browser until final (95% usage exception), muse.ai delivery not MediaFire (HANDOVER delivery section is stale on this), screenshots ~500KB only when Lucas asks, VF2 refs team-only, existing Jinn art identity — technical quality only.

## 7. Visual defects: classification
Technical defects (confirmed/fixed): mob anchor float 256px, NPC matting eating robes/legs, hard biome seam x=800 grey strip, tile luminance mismatch/checker, HUD overlaps (meter/weapon, boss/status, dialogue/subtitle), touch targets <48px, stray full-HP red bars, cosmetics overwriting hero tint, save backup/new-game reset/whiff cadence (playtest).
Artistic choices (not bugs): dark muted palette, sparse cryptic presentation, ornate gold-black UI, derived painterly sprites.
Improvements (not defects): hand-painted tile/rock repaint, true 3/4 walk cycles, denser vegetation, smaller top HUD, adaptive music, dynamic lights.
Remaining [Screenshot]: tile repetition/families visible, grey-jagged rock silhouettes, flat stall/crate silhouettes, simple bushes, pale signpost.

## 8. Health/status
- Not a git repo: no branch/commit/push possible [Verified]. Working tree = filesystem only.
- Builds: v2.0.1 local release-signed candidate (51.8MB, smoke 406 then) held local, now stale vs later code; must rebuild. Latest code smoke 526+ PASS failures=0.
- Hajar gate: PASS content-complete RC/local increments, FAIL true final — no device proof, balance/perf untested on phone.
- Android: earlier MyAndroid tests PASS/PARTIAL no crashes (v0.3 8/8, v1.1-dev2 partial); current build untested on device/browser per Lucas ban [Unverified].
- Risks: monolith, derived art quality ceiling, performance on low-end phones, save migration, Arabic shaping on device, store assets placeholders.

## 9. Recommendations (next stage, no implementation here)
1. Freeze scope; rebuild fresh candidate + source/HANDOVER refresh (fix stale delivery).
2. Hand-painted repaint only where Lucas approves within existing identity: tiles/rocks/bushes/stalls; true walk cycles if budget allows.
3. Final-stage device/browser proof, boss-fun/balance playtest, performance profiling.
4. Hajar final gate; only then upload final APK → source muse.ai with sizes/SHA256.
5. Longer term: split main.gd modules, git repo, device screenshot store kit.

Unverified explicitly: real-device feel/perf, boss fun vs Nydrax, audio quality on phone speakers, final APK size, store readiness.
