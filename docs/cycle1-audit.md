# Cycle 1 Audit — Hajar, Release Gate
Date: 2026-12-29. Build: builds/beyond-the-veil-cycle1-debug.apk (29MB, v0.1.0-cycle1, arm64).
Bar: Lucas — first APK ≥99% final-release quality. Standards: cycle1-design.md, cycle1-style.md, task_plan.md G0.

## VERDICT: FAIL (against 99% bar) — PASS as internal prototype
Core loop works and is verified, but placeholders, stub settings, missing final-release surfaces, and unproven on-device visuals keep it far from 99% final. Do not present to Lucas as near-final; fix blockers below, re-audit.

## Evidence (verified by Hajar)
- Smoke tests: 57/57 PASS headless (combat arc, meter, shield strip, dodge i-frames, death/ash pile, XP curve, save/load separation, meter runtime-only). Exit 0. Warnings: 17 leaked ObjectDB instances + 7 resources at exit (test harness; investigate, likely harmless).
- Save separation: progression_data.gd contains zero narrative references; save JSON has separate progression/narrative keys, versioned, tmp+rename, backup kept. Meter not saved. ✅
- Numbers match cycle1-design.md: hero HP100/speed140, swing 0.60s/110°, dodge, crit, meter gains, 3 monsters w/ telegraphs + shield, nodes, recipe 3 ore+1 wood, XP curve. ✅
- Real assets integrated: hero 4-dir idle/walk/attack, Rasif, 3 monsters + telegraph frames, tiles/props, 11 SFX + 2 ambience loops w/ buses/crossfade/duck. Palette respected. Arabic text correct فصحى مبسطة in sampled strings; Rasif line from narrative_data.json; memory fragment present.
- Originality: names/art/audio original; references are systems-only. ✅

## Blockers
### Critical (99% bar)
1. Settings stub: pause panel literally says «الإعدادات (قيد التطوير)» ×4 (main.gd:351-356). Final needs working volume/music/vibration + save/load/quit buttons (touch users have NO pause/save/swap/craft buttons — keyboard F5/F9/Q/Esc only; craft via interact works, swap/pause/save impossible on phone).
2. Placeholder remnants: ember patches = translucent orange rectangles + debug label «جمر حارق»; projectile = yellow square; ash pile = grey rectangle; thumbstick = plain circles; HUD/dialogue/memory = flat ColorRects; permanent world labels («لهب أزرق — راحة», «سندان — اصنع (C)», monster/node names) read as debug, and "(C)" is meaningless on touch.
3. No title/menu/continue/new-game flow; boots straight into world; no autosave (kill app = lose progress unless F5, unavailable on phone). Save kill-and-relaunch G0 test cannot pass for touch player.
4. No camera: entire 1600×900 world on one screen; hero/monsters tiny on phone; no walls/collision (walk through flame/anvil/NPC/nodes/monsters); no Y-sort depth. Not final-release feel.
5. On-device proof missing: no Soufiane MyAndroid screenshots yet; RTL rendering, touch controls, performance unverified on APK. G0 requires screenshots verified.

### Major
6. Animation gaps vs style sheet: walk 2 frames (spec 4), idle 1 (spec 2), no attack-up sprite (code skips), no mine/chop/hurt/death anims, monsters no move/hurt/death-dissolve, flame/ember not animated.
7. Icons produced (11) but unused in HUD; inventory is text-only; no hotbar/minimap/inventory screen.
8. Content thin for "99% final": 1 NPC (spec hub 4), no bank/board/shrine/merchant/fisher, no boss, spear unobtainable in normal play, no music (ambience only), duplicate swords stack with no sell/dismantle, dinars have no use.
9. APK packaging: debug build, version 0.1.0-cycle1, no launcher icon (export_presets empty icon paths), arm64-only, 29MB (audio WAV duplicates of ambience loops bloat: assets/audio 9.8MB incl. .wav+.ogg both shipped).
10. Balance pacing: first sword needs 3 ore; 2 hub rocks yield 2-4 ore — RNG can force valley trip before sword (design promised ~3-4 min); meter needs ~13 landed hits to fill vs crawler TTK 3 — blower shield lesson may frustrate; no heal except flame (patch+blower damage, long walk back). Playtest needed.

### Minor
11. load() called every physics frame for hero/monster textures (main.gd:556,880-884) — cache textures; perf risk low but sloppy for final.
12. Leash heal: monster heals full instantly when hero in hub — exploitable/frustrating edge; respawn only if >320px (good).
13. Craft instant (design 2.0s), harvest hold near NPC blocked within 72px (node near Rasif edge), dialogue box never auto-hides, memory card pauses nothing (monsters keep attacking while reading — soft-lock/death risk), pause doesn't stop tweens/ambience.
14. from_dict trusts arrays (ap[0] crash on corrupt save), no version migration check, backup never auto-restored on corrupt main save.

## Exact fixes to reach PASS (99%)
Amine: touch pause/save/load/swap buttons + working settings (persisted), autosave on craft/kill/region + on pause, title/continue screen, camera follow + zoom + Y-sort + collision, replace placeholder shapes w/ sprites (patch decal, projectile, ash pile), remove/convert debug labels to contextual prompts, cache textures, corrupt-save guard + backup restore, memory card pauses world.
Designers: walk 4f/idle 2f/attack-up/mine/chop/hurt/death, monster move/death, animated flame, HUD icon integration, launcher icon.
Nour: hub/valley music loops; drop WAV ambience from export.
Hamza: guarantee first-sword ore (hub rocks min yield), meter gain review.
Ilyas: release-signed build, icon, version 1.0.0, size trim.
Soufiane: MyAndroid screenshot pass every screen; Hajar re-audit + kill-and-relaunch save test.

## G0 checklist
Playable loop ✅ (headless) · APK exists ✅ · Screenshots verified ❌ · Hajar PASS ❌ (99% bar) · Lucas feel approval — not requested until blockers fixed.

---
## RE-AUDIT v0.2.0 — Hajar, 2026-12-29
Build verified: builds/beyond-the-veil-cycle1-debug.apk, aapt: com.lucas.beyondtheveil v0.2.0-cycle1 code2, minSdk24/target36, 29MB. Smoke re-run by Hajar: 81/81 PASS, failures=0, exit 0 (corrupt-save test logs expected JSON parse error, then backup restore PASS; 18 leaked ObjectDB/9 resources at exit — test harness, still open minor).

### Fixes VERIFIED in code/APK
1. Settings real: 4 sliders + mute/vibration toggles, persisted settings.json, applied to buses; pause panel with resume/save/load/swap/title/quit. «قيد التطوير» gone. Touch buttons: pause/save/potion/swap/dodge/heavy + thumbstick sprites. ✅
2. Placeholders replaced: ember decal, projectile sprite, ash-pile sprite, thumbstick sprites, styled panels; permanent debug labels/(C) gone → contextual Arabic prompt. Remaining flat ColorRects = HP/meter bars only (acceptable). ✅
3. Title/continue/new/settings flow; autosave 30s + craft/kill/region/pause/quit; corrupt main save → backup restore (tested). ✅
4. Camera zoom 1.5 follow+smoothing+limits; circle collision vs obstacles; Y-depth z_index hero/props/nodes/monsters. ✅
5. HUD icons integrated (ore/wood/dinar/potion/shard + heart); launcher icon set (192 + adaptive fg/bg in presets). ✅
6. Music: mus_hub/valley loops in APK, crossfade; ambience WAV duplicates removed (audio dir 2.5MB, OGG only in APK). ✅
7. Animation: walk 4f all dirs, idle 2f, attack-up, hurt sprite. ✅ (partial, see gaps)
8. First-sword ore guarantee in harvest code; potion buy/use gives dinars a use + heal. ✅
9. Texture/stream caches; dialogue auto-hides; memory card pauses world update. ✅

### VERDICT G0 (Prototype gate): FAIL — one item only
Playable loop ✅ · APK ✅ · Hajar tests ✅ · **Screenshots verified ❌** — no Soufiane MyAndroid.org screenshots exist yet (searched workspace: none). RTL/touch/perf on-device unproven; kill-and-relaunch on APK unproven. G0 flips to PASS the moment Soufiane evidence lands clean. Do not skip: title/settings/touch layout (1600×900 canvas, buttons at fixed coords) is exactly what breaks on real aspect ratios.

### VERDICT vs 99% final bar: FAIL
Remaining blockers, exact:
1. On-device proof missing (above) — blocks any "final" claim.
2. Content depth: 1 NPC only (راسف); no قَطِير/بَرْبُور/شُعَاع, bank, Board of Whispers, Flame Shrine, merchant/fisher, boss حارس الجسر/shard — this is Vertical Slice scope (G1), so v0.2.0 is a polished prototype, not 99% of final game.
3. Animation gaps: no mine/chop/death hero anims, monsters idle/telegraph only (no move/hurt/death-dissolve), flame not animated.
4. No inventory screen/hotbar/minimap; spear still unobtainable in normal play; duplicate swords stack, no sell/dismantle.
5. Packaging: debug-signed, version 0.2.0-cycle1, arm64-only, 29MB. Release signing + 1.0.0 + size trim pending (Ilyas).
6. Balance unplaytested on device: meter fill (~13 hits) vs crawler TTK 3, blower shield lesson, potion economy (10 dinars) — needs Soufiane/Lucas playtest data.
7. Minor: leaked instances at exit; from_dict array trust (partially guarded by backup restore); craft timing vs design 2.0s unverified in play.

### Next exact steps
Soufiane: MyAndroid.org upload v0.2.0, screenshot title/settings/HUD/dialogue/memory/pause + kill-and-relaunch save proof → Hajar G0 verdict. Then Vertical Slice (G1) for 99% path: 4 NPCs, boss+shard, bank/board/shrine, remaining anims, inventory/hotbar, release signing.
