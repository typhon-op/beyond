# Beyond the Veil (ما وراء الحِجاب) — Full Report

**Date:** 2026-12-29 · **Owner/founder:** Lucas · **Studio:** TYPHON · **Head CEO:** Muse
**Current build:** v2.1.9 (versionCode 219), release-signed, 54,597,532 bytes (~52.1 MiB / 54.6 MB)
**APK:** `builds/beyond-the-veil-2.1.9-small.apk` · SHA256 `d9b394ed041ff199fda7ea77be14c5c90e5deb4b5263ed71b724cbbbaec1c2e0`
**Package:** `com.lucas.beyondtheveil` · arm64-only · minSdk 24 / targetSdk 36 · zero permissions · fully offline
**Status honesty:** content-complete, playable, emulator-verified candidate. **Not yet a proven 99% final release** — Lucas tested it on his phone 2026-12-29 and said it "looks like a prototype." Hajar gate: PASS local candidate, FAIL true final until premium polish + real-device proof. This report separates what exists from what still feels prototype.

---

## 1. Identity & Pillars

- Fully offline, single-player, **2D top-down (3/4 overhead, not isometric) real-time action RPG**, seamless open map, mobile-first landscape, **Arabic RTL in clear smooth فصحى مبسّطة وسلسة**.
- Engine: **Godot 4.8**, GL Compatibility renderer, viewport 1600×900.
- Pillar (Lucas): **the story follows the player, not the opposite** (القصة تتبع اللاعب، لا العكس).
- **Zero story gates:** all 7 kingdoms accessible from minute one, any-order bosses, soft difficulty only, reactive NPCs never gate progress.
- **Any 3 of 6 Seal Shards unlock عرش الحِجاب** (Throne of the Veil).
- Strict `ProgressionData` / `NarrativeData` separation: progression never reads narrative.
- Cultural rules (strict): **no shirk/polytheism, no prophets.** الهمّاس (the Whisperer) is an original figure, never named Iblis in-game. The Tree is an echo of a test, not a depiction of one.
- Established dark-fantasy Jinn art identity (عالم الجن) must be preserved — technical/presentation fixes only, no redesign, no medieval-fantasy reinterpretation (Lucas, 2026-12-29).

## 2. Story & Lore

- **Hero:** ordinary human smith, amnesiac, named by the player in Arabic letters only. Pulled by الملك السابع (the Seventh King) through الحِجاب العظيم (the Great Veil) into أرض المَارِج, the Jinn realm.
- **Core contrast:** humans are clay/iron — heavy, cold, solid. Jinn are smokeless fire — swift, bright, unbound. Jinn cannot forge cold matter without dimming themselves; hence no Jinn smiths, and only a clay hand holding cold iron can claim Seal Shards. Gathering/crafting is therefore lore, not filler.
- **The Seal:** seven Jinn kings warred over a door between worlds; the Covenant of Ash (عهد الرماد) ended it — each king surrendered a piece of his name/fire, forged into the seal. Six pieces became the **Seal Shards** held by six regional kings; the seventh became the **throne**, kept by the Seventh King. Any 3 shards suffice because a door held by seven locks opens when a majority of keepers are gone.
- **The trap:** every king's promise from الهمّاس was kept — and the kept promise was the trap.
- **Awakening:** عَتَبَة الرَّماد (Ash Threshold), ruined circular safe hub, blue resting flame.
- **Endgame:** شجرة الرماد الخالد (Tree of Eternal Ash). Refusal/Steadfast path (الثابت): أرض البوار, forge مسمار الختم, reseal, return home. Acceptance/Fallen path (الساقط): eat the fruit (3-second hold), Mark of the Fruit, Rebirth NG+ cycles; convergence is refusing in a later cycle. Permanent first title: الثابت or الساقط.
- **Storytelling:** sparse Arabic item descriptions, environmental clues, memory fragments, one boss entry/death line each, reactive NPC dialogue. No exposition dumps, no forced cutscenes (intro is skippable).
- **Intro cinematic (current):** 41s animated painted short film, Seal Shards story central, Arabic voiceover, kings speak their lines, **no mention of the player role** (Lucas direction). Skippable (تخطي/Back), replayable from title (▶ المقدمة). In-game `intro.ogv` 2.4MB Theora 640×360. Honest limit: AI video generation is blocked in Lucas's region, so it is an animated painted cinematic (camera push/pan, speaking bob/pulse, embers, letterbox), not true lip-sync film footage. Voice is the approved deep adult narrator voice, unprocessed.

## 3. World

- Seamless single map **18,000 × 10,800**, no loading screens, chunk culling, region lighting/fog/grade transitions.
- **Hub:** عَتَبَة الرَّماد — safe zone (hostile-mob guard relocates intruders), market stalls, forge, shrine landmark, well, fences, lanterns, NPCs.
- **7 kingdoms:** وادي الجَمْر (ember valley) · غابة العُتْمَة (shadow forest) · سَبْخَة النُّحاس (copper marsh) · صحراء الصَّهْد (heat desert) · مرتفعات الحديد (iron highlands) · أطلال المدينة الغارقة (drowned city ruins) · عرش الحِجاب (throne, final).
- 7 towns/outpost with houses + collision footprints (79 footprints: houses/stalls/shrine/well/forge/barrels/crates/fences), 8 dungeons, 24 sub-areas, 24 secrets, 23 flame shrines (rest/fast-travel/respawn).
- **برج الحِجاب (Veil Tower):** 9 floors, tasks per floor, floor-6 blacksmith **guaranteed enchantment once per run** (dinars only 500–7,500 + 20-min cooldown) — Lucas's adaptation of Metin2 Demon Tower (where success is not guaranteed).
- Living world: NPC schedules, memory, reputation, rumors, payback encounters, contextual barks; 12 global random events; day/night cycle; rotating regional bonus (deterministic offline, advantage never a gate).
- Terrain: 120 painted tile variants / 15 biomes, luminance-normalized, wrap-seamless, shared-edge profile, biome crossfade, worn paths, vegetation/rock scatter, soft ground patches.

## 4. Bosses & Combat

### Kings, wardens, tower/endgame bosses (18 unique mechanisms)
Research basis: 127 catalog entries across >100 top-down games (boss-research-a/b/c/d.md), including Curse of Aros. CoA **Mummy** found (key-awakened tomb boss, curse prep, anti-safe-spot); **Nydrax/Umbral not found in public search — not invented.** No names/art/patterns copied; hybrids original.

| Boss | Unique mechanism | Discoverable weakness |
|---|---|---|
| حارس الجسر | رنين السلاسل — alternating tolling lanes, one safe row | 4 chain anchors |
| نسّاج الظلّ | انكماش الظلّ — shadow ring closing, flee to brazier light | light braziers |
| الغوّاص | حلقات المدّ — expanding tide rings, rotating gap | bait surfaces |
| المارِد | سراب الحرارة — alternating heat lanes, shade/well safe | shade / dry well |
| البنّاء | سندانات ساقطة — checkerboard falling anvils | stuck hands |
| كاتب العهد | سطور العقد — rotating ink cross lines | interrupt writing/desk |
| الملك السابع | مرسوم العرش — radial decree ring + targeted blast | throne seal / cold seats |
| قلب الجذر | ممرات الجذور — sequential root lanes | — |
| الملك المتكبّر (tower 6) | شظايا المرآة — sequential mirror-shard bursts | — |
| قابض الرماد (tower 9) | دوّامة الرماد — vacuum pull + ember rain | light 3 braziers |
| حارس السديم | سقوط النجوم — constellation starfall | — |
| أمير الملح | أشواك القشرة — salt-spike grid | — |
| سيّدة القصب | موجة القصب — sweeping flood lanes with gap | — |
| حدّاد القمم | مطارق المسبك — intersecting hammer lines | — |
| كاتب الآبار | صدى الآبار — blasts where hero stood (keep moving) | — |
| حارس الشرفة | ريح الشرفة — wind push + falling shards | — |
| قاضي المدّ | حكم المدّ — contracting judgement rings | — |
| جذر البوار | قبضة الجذور — grasp at hero + predicted position | — |

- Pattern grammar: telegraph zones 0.6–1.55s → dodge (i-frames respected) → punish stagger every 3rd pattern. Arabic hint popup on first encounter (mechanism + weakness). Weakness exploitation optional, never a gate.
- Boss-fun bar (Lucas): "fun like the Nydrax fight in Curse of Aros" — multi-phase, movement-heavy, telegraphed AoE/projectiles, adds, punish windows, arena hazards, rare loot with duplicate protection, no HP sponges.
- Honest: mechanisms are overlay patterns on existing boss AI; playtest bot died 3× to new zones (balance/bot skill, not crash). Human boss-fun proof pending.

### Player combat
- Thumbstick + hold-attack (hits all in melee range), dodge with 180ms input buffering toward joystick direction, perfect-dodge slow-mo + ring cue, combo counter/meter with pitch-ladder cue, crit/kill hit-stop.
- **Painted fight cycles:** 64 frames, 4 directions (idle/idle_2/walk 1–4/atk1 windup+strike/atk2/atk3/heavy windup+slam/dodge/hurt/death 1–2), each pose redrawn, feet grounded on contact shadow. Honest: AI-painted via image model, not literal human hand-drawing; a few poses weaker; hammer baked into frames.
- Three-hit directional combo (coil → lunge → recover, backhand, chop finisher, 0.95s chain window), sweeping weapon arc coloured by type, heavy windup/slam + squash + 70ms hit-stop, dodge ghost trail, hurt recoil/flash, death ghost settle.
- Weapon types (Vampire's Fall reference): blunt stun, slashing bleed, piercing crit/poison; shields; upgrades +1..+5 at anvil, Pristine/Mythic tiers; ضربة الحديد (Iron Strike) meter heavy, icon tracks equipped weapon.
- Mobs: ~30 types, respawn timers at spawn point (weak 45–90s, strong 3–10 min), idle/move/hurt/death/telegraph animation wired, contact shadows, Y-sort, safe-hub guard.

## 5. Systems & Mechanics

- **Classless progression:** independent skills cap 60, learn-by-doing, perk choices at 5/15/30/45/60, shrine respec. Skills include combat/defence/magic/archery/stealth/smithing/mining/woodcutting/fishing/cooking/carving/spellbinding/alchemy (exact list varies by doc/build).
- **Gather → craft loop:** mining, woodcutting, fishing, cooking, smithing, alchemy; tiered unlocks; tools gate tiers/speed; skilling sets.
- **Staff + tome fuel:** 9 staves, 8 tome fuels (6 painted tome variants: ash/ember/frost/heat/shadow/void), matching staff+tome buff + chance not to consume, nova, hotbar.
- **Enchantment:** risk/gems/sockets/fail/protection + guaranteed tower enchant once per run.
- **Loot:** rarity frames/beams/glow, drops display actual item icon + Arabic name/count, magnet pickup, anti-loss save flush, Ashen Luck pity (+25 dinars after 25 kills), duplicate protection.
- **Economy/services:** copper dinars, merchant, bank, Board of Whispers tasks, shrine teleport, shop.
- **Pets/mounts/cosmetics:** 5 pets, 4 mounts, stable, cosmetics; pet move frames + contact shadows.
- **Character naming:** New Game → «ما اسمك أيها الحدّاد؟», **Arabic letters only** (Latin/digits incl. ١٢٣/symbols rejected live with Arabic message), suggested-names button (8 Arabic smith names), default «حَدّاد الرماد», saved in save v10, HUD name pill, NPCs address hero by name, rename in settings.
- **Save:** autosave, versioned (v10), checksum, atomic tmp+rename with rollback, backup fallback/rotation, fresh load objects, future-save protection/archive, New Game overwrite warning, one-shot awakening message, stale-toast flush on transitions.
- **Death:** respawn at nearest lit shrine; ash-pile dinar recovery.

## 6. Art & Visuals

- Palette: dark copper/ash grey/charcoal, cold blue flame, ember particles; painted 3/4 overhead; warm forge/torch light pools vs cold ambient; muted weathered biomes; ornate stone/bronze/gold-black UI. Vampire's Fall 2 lessons applied (40 reference pictures reviewed, team-only, original art only).
- Assets on disk: `game/` 101MB; **3,546 asset files** — sprites 3,330, audio 156, ui 56, video 2, fonts 2 (Noto Sans Arabic).
- Hero + 6 NPCs complete re-matted (heads/arms/legs/clothing, feet grounded); 279 mob/boss/pet/mount frames 3/4 top-down foreshortened, anchored (anchor float bug fixed); boss distinct move/death frames (procedural derivation, honest).
- 61 new 128px bronze-medallion icons + all 60 item-icon fallbacks now distinct medallions; weapon tint variants; speaker portraits follow dialogue.
- TYPHON company logo: premium AI-painted dragon-in-broken-seal emblem, carved bronze TYPHON letters, **company logo only (no game name)**; boot splash replaces Godot logo; animated dragon fire-breath logo sequence 2.8s in-game, skippable; APK adaptive/themed/monochrome icons from emblem.
- Live title background: hub world live behind menu, slow 24s camera pan, NPC idle-bob, wandering mobs, ember motes, readable menu card.
- Multiple visual passes: polish, competitor-quality match, repair, master overhaul, Sprite Forge audit, hub fixes (stalls toned/varied, path softened, NPC outline/scale, shadows, crab safe-zone).

## 7. UI / HUD / Controls

- Arabic RTL via **LTR layout + right-aligned Arabic text** (never Godot `layout_direction` RTL — clipping lesson).
- Clean 4-button radial: هجوم / تفادي / ضربة الحديد / تفاعل; تبديل small near weapon; أدوات drawer (مطية/رفيق) auto-collapses in combat/boss; quick bar with كتاب corner badge (hidden at zero); clock pill; slim status card; seal-shard pips glow at 3+; combo label; low-HP vignette; bonus-region dark pill; boss portrait bar only during boss, fill clamped.
- Minimap: bronze/gold frame, roads/water/buildings, directional player arrow, forge/stall/NPC/quest markers; tap opens full-screen world map with labels/legend/close.
- Bottom-center single-owner arbiter (dialogue > bark > subtitle), subtitle 5s expiry, boss dialogue/bark queue + tap/move dismiss.
- Controls accountability: **Yassine** Control/Ergonomics lead, **Hajar** independent audit. Geometry: joystick 136/60, attack 132 dominant, dodge/heavy 104, interact 92, zero overlap, all targets ≥48px safe area, hitboxes +20%, idle opacity 0.60/press 1.0, touch-layout customization, multi-touch preserved.
- Settings real: audio/music/SFX/ambience sliders, mute, vibration, graphics settings, rename, control layout. Android Back unwinds one layer at a time (logo → warning → intro → name → map → dialogue → service → pause → title confirm).

## 8. Audio

- 156 audio files: original synthesized SFX + OGG ambience/music, region audio, combo pitch-ladder, perfect-dodge ring, pity coin cues. Intro voiceover + throne music. Honest: quality unproven on phone speakers; adaptive music/shard-built theme deferred.

## 9. Team & Skills

- **Lucas** owner/founder; **Muse** Head CEO; sub-CEOs (Art/Premium, Engineering/Map, Design/Systems, Story/Events/Ideas, QA/Stability/Release). Nominal roster expanded to 3,792 agents; Lucas approved lean core ~96–192 active, rest reserve.
- Core named team (Moroccan first names): designers Yasmina/Omar/Salma/Youssef/Zineb (same role, parallel), Amine (Godot dev), Hajar (QA/audit, PASS/FAIL release gate), Nour (sound), Ilyas (build/emulator), Mehdi (story/lore), Hamza (mechanics/bosses/skills), Soufiane (MyAndroid.org tester), Yassine (controls).
- Skills installed at Lucas's direction: `wyatt_cheng_game_design` (Wyatt Cheng/candlesan lessons, ~25 reels summarized), `godotprompter` v1.19.0 (60 sub-skills, text-only, no hooks), `agent_sprite_forge` umbrella + 5 sub-skills (generate2dsprite/video2dsprite/generate2dmap/generate2dmedia/codeart2d), `arabic_writing`, godot_* role skills, planning/token skills. All with adaptation headers: offline/Arabic RTL/Jinn rules override, no paid keys/external CLIs without approval, review scripts before running.
- Workflow: sub-CEOs → team bosses → pipeline queues → single integration owner per system → batch reviews → candidate → local tests/playtest/screenshot inspect-fix cycle → Hajar gate → release. Standing order (Lucas): **fix remaining, always fix remaining until everything is done.** Quality wins over speed; first/final APK ≥99% final-release, premium AAA bar.

## 10. Architecture & Build

- `game/scripts/main.gd` **13,792 lines** monolith with modular appended sections (`_idea_`, `_vr_`, `_mo_`, `_hubfix_`, `_lt_`, `_fa_`, `_sf_`, `_bm_`, `_name_`, `_intro_`, `_tf_`, `_vrisk_`…); `progression_data.gd` 429 lines; `narrative_data.gd` 25 lines. Not a git repo — filesystem tree with timestamped backups before edits.
- Tests: `smoke_test.gd` 1,570 lines, `playtest_agent.gd`, `shot_cycle.gd` (7 scenes).
- **APK size method:** 70.8MB → ~50MB (−29.4%) via lossy WebP texture import q0.92 (visually lossless, hub pixel diff 0.95/255) + excluding unused source sheets/backups/tests from export. Floor: Godot engine lib ~25.1MB + audio 8.4MB + dex 2.2MB.
- **Grey-screen root cause (fixed):** `game/backups/` duplicate `class_name` scripts hijacked global class cache; small APK excluded backups so exported cache was empty, `main.gd` failed on device → grey clear color after Godot logo. Fix: `backups/.gdignore`, regenerated caches, dark clear/splash color, duplicate UID strip. Lesson: verify inside APK + clean export before upload.
- Release hygiene: `--export-release`, no debuggable, release-signed (external keystore, password never in repo/chat), apksigner v2+v3 verify, zipalign, duplicate provider authority fixed, compiled themed icon injected, class cache points to `res://scripts/...`, zero permissions, no INTERNET.
- Staged boot loading overlay «جارٍ فتح الحِجاب…» with frame yields (honest: chunks still synchronous, not full async streaming; desktop startup was 10.6–16.6s under load before).
- Version history: v0.1 prototype → v0.3 MyAndroid 8/8 → v0.7 content-complete → v1.0.1/v1.1.0 delivered muse.ai (links expired 2026-12-31) → v2.0.1 candidate (stale) → v2.1.0 small → v2.1.1 greyfix → v2.1.3 TYPHON splash/icon → v2.1.4 premium logo → v2.1.6 release-signed/verify-risks → **v2.1.9 current** (intro voice restore). Delivery via muse.ai only, never MediaFire.

## 11. Tests & Verification

- **Smoke: 661 PASS, failures=0**, script errors 0 (latest clean runs).
- **Playtest agent: failures=0** (movement/dodge/collision, gather/craft, combat, boss kill, save/load; boss bot deaths to new mechanisms = balance, not crash).
- **Shot cycle: 7/7 scenes** (title/hub/combat/boss/inventory/skills/pause) inspected; screenshots compressed ≤256KB, sent to Lucas only when he asks.
- **WasmDroid emulator test (2026-12-29):** APK installed/launched, no grey-screen hang, no app crashes; New Game → Arabic name «سيف الدين» → hub, joystick movement works, pause/settings/resume works. Very slow in emulator (~4–5 min to menu, seconds of input lag; Android still downloading in background — not native FPS). Landscape game rendered top ~40% of portrait phone, bottom black (emulator orientation), pause bottom clipped, vertical translucent bands/tile seams visible in hub. Combat/interact inconclusive (lag, no enemy engaged).
- **Lucas device test (2026-12-29):** game runs; verdict **"looks like a prototype."** This is the current quality truth that overrides test counts.
- Earlier MyAndroid.org tests: v0.3.0 8/8 PASS; v1.1-dev2 partial pass, bugs fixed in dev3. Browser/MyAndroid tests banned until final release except Lucas-ordered WasmDroid check; no WasmDroid tests until Lucas asks for an APK to install; no cards, screenshots kept ready.

## 12. Known Issues & Prototype Gaps (honest)

**Why it can feel like a prototype:**
1. Art is AI-painted/procedural-derived, not hand-painted: mob/NPC poses derived from front concept art, boss move/death frames procedural, bushes blobby/simple, crates/stalls flat in silhouette, rock/node silhouettes grey-jagged, tile families/repetition visible in places, cobble-vs-slab contrast. Full fix = hand-painted repaint tier.
2. Intro is animated painted scenes, not true film/lip-sync (video-gen blocked in region).
3. Boss mechanisms are overlay telegraph patterns on existing AI; boss fun/balance/TTK/economy simulation- and bot-tested only, not human-playtested to Nydrax bar.
4. Startup still heavy synchronous chunks; low-end phone ANR/slow-start risk; phone performance/thermals unproven.
5. Audio quality unproven on device; adaptive music/dynamic lights/fog layers deferred; forest fog visibility historically uncertain.
6. HUD top card larger than competitor reference; ergonomics verified by geometry/screenshots, not real thumbs over long sessions.
7. Store screenshots are placeholders — replace with real device captures.
8. Exit-time leak warnings in test harnesses; `main.gd` monolith (13.8k lines) is a maintenance risk.
9. Arm64-only excludes 32-bit devices. Arabic keyboard layout depends on device keyboard.
10. HANDOVER.md delivery section refreshed but smoke count placeholder; source zip not refreshed for v2.1.9.

**Fixed already (do not regress):** grey screen/class cache, hero floating/grounding, NPC completeness, mob top-down anchoring, hub icon/padlock/quick-bar issues, bottom-center stacking, stale toasts, loot display, tower readability, drawer collapse, save overwrite/future/atomic, Back layers, provider authority, themed icon, warden-loot deletion, tile export warning.

## 13. Remaining Work (fix-remaining loop)

1. **Premium polish pass** (Lucas paused it with "Just stop" 2026-12-29 — resume only on his order): world density, prop/vegetation repaint, tile family repaint, character/mob true 3/4 cycles, VFX, UI refinement — until it no longer reads prototype on a real phone.
2. Human/device playtest: boss fun, balance, touch feel, performance/thermals, audio, Arabic shaping, kill-and-relaunch, long-session stability.
3. Startup async streaming / load-time reduction for low-end phones.
4. Adaptive music, dynamic lights, fog layers (deferred brainstorm items).
5. Refresh source zip + HANDOVER for current version; replace store screenshot placeholders with device captures.
6. Hajar final gate PASS as true final (not candidate), then final delivery: APK first, then source+handover via muse.ai, sizes/SHA256/expiry reported. No uploads/browser tests until final release except Lucas's explicit orders; 95%-usage upload exception only if Lucas reinstates watcher.

## 14. Key Files

- Design/lore: `SPEC.md`, `LORE-BIBLE.md`, `STORY-AR.md`, `HYBRID-SYSTEMS.md`, `narrative_data.json`
- Reports: `project-discovery-2026-12-29.md`, `boss-mechanisms-2026-12-29.md`, `verify-risks-2026-12-29.md`, `greyfix-2026-12-29.md`, `hero-name-2026-12-29.md`, `intro-video-2026-12-29.md`, `sprite-forge-audit-2026-12-29.md`, `master-overhaul-2026-12-29.md`, `fix-remaining-2026-12-29.md`, `HANDOVER.md`, `OFFICE.md`, `PLAYBOOK.md`
- Game: `game/project.godot`, `game/main.tscn`, `game/scripts/main.gd`, `game/scripts/progression_data.gd`, `game/scripts/narrative_data.gd`, `game/tests/smoke_test.gd`, `game/tests/playtest_agent.gd`, `game/tests/shot_cycle.gd`, `game/export_presets.cfg`
- Builds: `builds/beyond-the-veil-2.1.9-small.apk` (current), earlier candidates retained locally (builds/ 1.1GB)
- Tools: Godot 4.8, export templates, JDK17, Android SDK, release keystore outside repo/source (never in deliverables)

---

*Generated 2026-12-29 from project docs/reports and verified current files (APK size/SHA256, script line counts, asset counts, project/export config). No upload performed for this report.*
