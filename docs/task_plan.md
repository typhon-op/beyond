# Beyond the Veil (ما وراء الحِجاب) — Master 0-to-Done Production Plan

Owner: Lucas. CEO: Muse. Team: 12 agents.
Engine: Godot 4.8. Game: fully offline, single-player, 2D top-down real-time action RPG, Arabic RTL (فصحى مبسّطة وسلسة).
Pillar: **The story follows the player, not the opposite.** Zero story gates; ProgressionData never reads NarrativeData.
Sources of truth: SPEC.md, LORE-BIBLE.md, STORY-AR.md (locked tone), narrative_data.json, PLAYBOOK.md, OFFICE.md.

## Studio pipeline

Prototype → Vertical Slice → Production → Alpha → Beta → APK Release

## Current phase
Prototype (not started — awaiting Lucas's start order). Next Step: Cycle 1 kickoff (see below).

## Roles (owners)
- Lucas: vision, final decisions, approves spending/publishing/major direction.
- Muse (CEO): priorities, briefs, task division, quality bar, plan files, reports. Brings Lucas only real decisions + recommendation.
- Yasmina, Omar, Salma, Youssef, Zineb: graphic designers, same role; asset batches divided in parallel. 32×32 tiles, 32×48 characters, 32×32 icons, transparent PNG, consistent anchors.
- Amine: Godot developer; systems, integration, save/load, settings.
- Nour: sound/music/ambience; WAV SFX, OGG loops, loudness + loop points + bus notes.
- Mehdi: story/lore/NPCs/dialogue/quests as Godot-ready data; Arabic tone standard.
- Hamza: mechanics, monsters, bosses, skills/skill trees, balance tables.
- Ilyas: Android APK/AAB builds, export presets, versioning. Signing keys = secrets, never in chat/files.
- Soufiane: MyAndroid.org tester; uploads APK, screenshots every UI screen, compares to intended UI, bug evidence.
- Hajar: independent audit/QA/crash; binary PASS/FAIL release gate for every phase.

## The cycle (every phase, every cycle)
1. Lucas brief (plain language) → Muse writes task + style spec + definition of done.
2. Parallel work: designers split assets; Nour audio; Mehdi content; Hamza design/balance; Amine builds systems.
3. Cross-check: assets ↔ audio ↔ lore ↔ balance ↔ integration fit.
4. Amine integrates in Godot.
5. Ilyas builds APK → Soufiane tests on MyAndroid.org + UI screenshots.
6. Hajar audits/crash-tests → PASS or FAIL with blockers.
7. FAIL: fix by owner → rebuild → retest → re-audit. Same failure twice = Muse stops, root-causes, reports options to Lucas.
8. Muse reports to Lucas: shipped, audit verdict, screenshots, risks, next step. Lucas approves/redirects.

Rules: one cycle = one clear outcome. No placeholder art in "done". No spending/publishing/outside contact without Lucas. Test APK uploads to MyAndroid.org approved by Lucas; nothing else leaves the studio without approval.

---

## Phase 0 — Prototype
Outcome: prove the core loop on a phone, in Arabic. Ugly is allowed, broken is not.
Scope: عَتَبَة الرَّماد hub stub + وادي الجَمْر stub, hero movement, thumbstick + hold-attack, 1 monster, mining + woodcutting nodes, 1 smithing recipe, save/load, Arabic RTL HUD/inventory test.
Tasks:
- Amine: Godot project skeleton; Arabic font + RTL UI proof FIRST; movement/combat input; ProgressionData/NarrativeData split; atomic versioned save + backup.
- Hamza: combat numbers v0; Clay/Iron Meter v0; 2–3 monsters; node yields; first recipe.
- Designers (split): palette/style sheet; hero sprite; hub + ember tiles; HUD/inventory icons; monster + resource sprites.
- Mehdi: رَاسِف placement + dialogue from narrative_data.json; first memory fragment.
- Nour: core SFX (hit, mine, chop, UI) + hub ambience loop.
- Ilyas: JDK + Android SDK setup; first debug APK.
- Soufiane: MyAndroid.org run + screenshots of every screen; RTL/layout bug list.
- Hajar: gate audit; save kill-and-relaunch test; PASS/FAIL.
Quality gate G0: playable loop wake→walk→fight→harvest→craft→save on APK; screenshots verified; Hajar PASS. Lucas plays/approves feel before Vertical Slice.

## Phase 1 — Vertical Slice
Outcome: one full region at final quality = the template for all 7 kingdoms.
Scope: عَتَبَة الرَّماد complete (4 NPCs, bank chest, crafting stations, Board of Whispers, Flame Shrine) + وادي الجَمْر complete (Lv1–10, حارس الجسر boss + first Seal Shard), skills v1 (melee/magic, mining, woodcutting, fishing, smithing, carving, cooking, spellbinding — final list/cap/XP curve locked by Hamza + Muse, approved by Lucas), potion/lantern hotbar, food healing, risk-scaled nodes.
Tasks:
- Hamza: skill/XP/balance lock; boss pattern (telegraphed/dodgeable); loot tables; skill tree v1.
- Designers: final-quality hub + valley tiles/props/characters/icons; boss sprite; UI polish.
- Mehdi: hub NPC dialogue sets; item descriptions; boss intro/defeat lines; memory fragments (valley set).
- Nour: hub + valley music loops; boss tension track; full SFX set for slice.
- Amine: all slice systems; shrine fast travel; bank; board; shard unlock logic (any 3 → عرش الحِجاب, stubbed).
- Ilyas/Soufiane: APK + full MyAndroid.org screenshot pass.
- Hajar: balance audit (grind pacing for solo), save integrity, performance (60 FPS target), originality check.
Quality gate G1: slice is fun + final-quality template; Hajar PASS; Lucas approves template before mass production.

## Phase 2 — Production
Outcome: build the remaining 6 kingdoms + endgame, region by region, one cycle per region.
Order (difficulty): غابة العُتْمَة (نسّاج الظلّ) → سَبْخَة النُّحاس (الغوّاص) → صحراء الصَّهْد (المارِد) → مرتفعات الحديد (البنّاء) → أطلال المدينة الغارقة (كاتب العهد) → عرش الحِجاب (الملك السابع) → شجرة الرماد الخالد choice → أرض البوار (Steadfast) + Rebirth NG+ (Fallen).
Per-region cycle: Hamza hazards/monsters/boss/balance → designers tiles/props/sprites/icons → Mehdi lore/items/boss lines/fragments → Nour region audio → Amine hazards/systems integration → Ilyas APK → Soufiane screenshots → Hajar PASS/FAIL → Muse report → Lucas approve.
Also in Production: Pristine/Mythic tiers, Hidden Brutals (3 launch, 4 later), boss echo respawns «صدى الملك» + duplicate-shard protection, trading/economy (الدنانير النحاسية), settings/accessibility, map/minimap.
Open decision for Lucas before endgame build: path convergence (recommended) vs permanent lock.
Quality gate per region: region completable any-order, no story gates, boss fair solo, Hajar PASS. Gate G2: all 7 kingdoms + both endings playable start-to-finish.

## Phase 3 — Alpha
Outcome: feature-complete; find every break.
Tasks: Hajar full crash campaign (save corruption, offline behavior, edge cases, soft-locks); Hamza balance pass (XP curve, economy, boss difficulty); Amine performance pass (chunked TileMapLayer, culling, pooled audio, mobile 60 FPS); Mehdi Arabic proofread of ALL text against tone standard; designers consistency pass; Nour mix pass; Soufiane full-game MyAndroid.org screenshot sweep; Ilyas release-candidate build pipeline (AAB, versioning).
Quality gate G3: zero known crash/soft-lock/save-loss bugs; full playthrough both endings; Hajar PASS.

## Phase 4 — Beta
Outcome: polish + external-ready build.
Tasks: bug-fix only (no new features); UI/UX polish from Soufiane evidence; difficulty/accessibility tuning; store assets (icon, screenshots, Arabic description) by designers + Mehdi; final balance; privacy/offline verification (no accounts, no network calls); Lucas full playthrough approval.
Quality gate G4: Lucas approves release candidate; Hajar final PASS.

## Phase 5 — APK Release
Outcome: ship.
Tasks: Ilyas signed release APK/AAB (keys handled as secrets, Lucas present for signing decisions); Soufiane final MyAndroid.org verification of release build; Muse release report + version notes; publishing only on Lucas's explicit approval (store, price/monetization = Lucas decision, not yet made).
Quality gate G5: release build verified, Lucas sign-off, published. Post-launch backlog: Human Origins, Endless Pit, Familiar/Pet, Cursed gear, Riddle doors, remaining Brutals.

---

## Next Step
Lucas: start Cycle 1 (Prototype) — Muse creates cycle briefs + findings.md/progress.md and assigns the team. Also pending from Lucas: gofile contents; endgame convergence decision (needed by Production endgame, not now).
- **Quality bar (Lucas, 2026-12-29): first APK must be at least 99% final-release quality.** No rough/placeholder APK ships to Lucas. Prototype work is internal; first APK delivered = polished, final-quality slice (real assets, audio, Arabic UI, balanced, Hajar PASS, Soufiane screenshots). CEO enforces.
- **Delivery (Lucas, 2026-12-29): final APK uploaded to MediaFire, then source code uploaded to MediaFire.** CEO handles after Hajar final gate; report links to Lucas. No signing secrets in source upload.
- Enchantment risk (Lucas, 2026-12-29): enchantments can FAIL with risk/reward. Design: success chance shown, fail consumes gem/materials, higher tiers lower chance, protection item optional, no permanent item destruction unless highest tier gamble. Integrate v1.1 with staff/map.
- Graphics settings (Lucas, 2026-12-29): implement quality preset, particles/effects, shadows, FPS cap, resolution scale, screen shake, damage numbers, persisted settings, Arabic UI. With touch layout v1.2.

## Boss Lair v2.3 plan (2026-12-30)
P1 lore data done (18 boss_lore packets, item_descriptions 199); smoke 716 PASS, narrative/font PASS. Remaining P0/P1-code/P1b/P2-P7 blocked in this run (helper results removed, no code landed); v2.2.0 APK unchanged, no upload/WasmDroid. See boss-lair-v23-status-2026-12-30.md.
