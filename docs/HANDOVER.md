# Beyond the Veil (ما وراء الحِجاب) — Source Handover

Handover date: 2026-12-30. Owner/founder: Lucas. CEO: Muse. This document lets any developer pick up the project cold: build it, understand it, extend it, ship it.

Refreshed: 2026-12-30 UTC for Master Fix Plan P0-8 (docs only — no code, assets, tests, APK build, upload, or browser/emulator test in this task). Backup: `backups/p0-8-docs-20261230/`. Root `HANDOVER.md` and `game/HANDOVER.md` are kept identical.

## 0. Current status correction (2026-12-30 — read first, supersedes stale text below)
Historical sections and appendices below are kept for provenance. Where they conflict with this section on version, build status, delivery, or Lucas's boundaries, **this section wins**. The governing fix sequence is `MASTER-FIX-PLAN.md` (P0 → P1 → P2 → P3, exit gates in order). The external audit report referenced by that plan as `audit/AUDIT.md` is not present in this working tree; do not cite it as a local file unless it is added.

### Version truth
- Current local release candidate: **v2.2.0 / versionCode 220**, matching `game/export_presets.cfg` and APK badging. Rebuilt after P3-4/P3-5 on 2026-12-30; emulator verification is still the final step, so do not call it final until that pass and any fixes/rebuild are done.
- Local APK: `builds/beyond-the-veil-2.2.0.apk`, 61,242,761 bytes, SHA256 `def95d9d1955149a4eb191358d1e367a22c67798ad8b32c25f03441802f53583`. Release-signed (v2+v3), zero permissions, arm64-v8a, minSdk 24 / targetSdk 36. Report: `v2.2.0-final-rebuild-2026-12-30.md`. Emulator Back fix rebuild 2026-12-30: `quit_on_go_back=false` (project + runtime), Back handled in `_input` with notification/key dedupe; smoke **716 PASS, failures=0**, layout audit PASS incl. portrait letterbox; parent emulator retest still required for this exact APK.
- Previous device-tested build: v2.1.9 / code 219, `builds/beyond-the-veil-2.1.9-small.apk`, 54,597,532 bytes, SHA256 `d9b394ed041ff199fda7ea77be14c5c90e5deb4b5263ed71b724cbbbaec1c2e0`.
- Lucas tested v2.1.9 on device on 2026-12-29 and judged that it **looks like a prototype**. That verdict governs quality status. v2.1.9 is not premium, not final, and must not be shipped or described as a final release.
- Latest reported full smoke result for the v2.1.9-era tree was **661 PASS, failures=0**. This is a historical test count, not proof of readability, fairness, boss fun, phone performance, or premium quality, and it is not the frozen final-code count.

### Gate truth
- `final-gate.md` describes the old `finalpush2` candidate (debug-signed, preset then 1.1.0/code 120, 393 smoke checks). It is retained as historical evidence only and does **not** describe v2.1.9 or v2.2.0.
- Current gate status remains **FAIL for true final release**. Content breadth does not override Lucas's prototype verdict or the Master Fix Plan's P0 findings.
- Emulator testing is the **final step after the final APK is built**: test that APK in the web-browser emulator, fix what the test reveals, rebuild/re-verify as needed, and only then treat the build as release-ready. Do not use an emulator pass on an older APK as proof for a newer build.
- A settings choice for **30 FPS / 60 FPS** was ordered by Lucas on 2026-12-30. Verify it is implemented, saved, applied, and visible in Settings before claiming it in any release note.

### Identity and locked decisions
- **Keep TYPHON.** Lucas explicitly confirmed on 2026-12-30 that the TYPHON company logo stays, overriding the Master Fix Plan P3-1 suggestion to replace it. The boot/company presentation shows TYPHON only, without the game name.
- **The story follows the player, not the opposite:** zero story gates, all regions open from minute one, soft difficulty gating only, any 3 of 6 Seal Shards unlock the final region, bosses in any order.
- Fully offline, single-player, real-time 2D top-down (not turn-based, no server/accounts/multiplayer), zero permissions. Strict `ProgressionData`/`NarrativeData` separation — progression/combat/crafting/region access never read NarrativeData.
- In-game Arabic locked to clear, smooth فصحى مبسّطة وسلسة (`STORY-AR.md` is the lore/tone standard). No shirk, no prophets. Existing dark-fantasy Jinn art identity is locked.
- RTL lesson: do NOT set `layout_direction = RTL` on manually-positioned controls. Use LTR layout + right-aligned Arabic text.
- Every boss has a discoverable, exploitable, optional weakness; brute force stays viable. Quality wins over speed. Estimates must state scope, bottleneck, and missing proof.
- Full autonomy: Muse decides routine approvals and directs the team; do not ask Lucas to approve routine work.

### Delivery truth
- Earlier muse.ai and gofile links were for specific older builds/source snapshots; always state the exact version, size, and SHA256 with any new link and never reuse an old link as if it were the current build.
- Never MediaFire: Lucas ordered MediaFire login/upload stopped, and no MediaFire upload happened. Any MediaFire instruction in historical text below is superseded.
- Do not upload a new APK/source or run the final emulator step until Lucas orders that step for that build, except where his standing final-step instruction above applies. No signing secrets in any upload.

### Screenshots to Lucas
- Do **not** send Lucas pictures unless he explicitly asks. Reference pictures go to the team only.
- When screenshots are explicitly requested, compress each to **≤256KB** unless Lucas specifies another limit. The team inspects screenshots and fixes issues in-cycle before anything is claimed ready.

## 1. Project overview
- **Game:** Beyond the Veil — fully offline, single-player, 2D top-down real-time action RPG. Arabic RTL (فصحى مبسّطة وسلسة — simplified clear MSA). Mobile-first (Android), landscape.
- **Premise:** An ordinary human smith is pulled through الحِجاب العظيم (the Great Veil) into أرض المَارِج, kingdom of the Jinn. Jinn cannot forge cold iron/wood/stone; only a clay hand holding cold iron can claim the 6 Seal Shards from six regional kings. Any 3 shards unlock عرش الحِجاب and الملك السابع. Endgame: شجرة الرماد الخالد choice — refuse (Steadfast → أرض البوار → forge مسمار الختم → reseal → go home) or eat (Fallen → Rebirth NG+ cycles, Mark of the Fruit).
- **Design pillar (Lucas):** *The story follows the player, not the opposite.* Zero story gates; all regions accessible from minute one; soft difficulty gating only; bosses any order; NPCs react, never block.
- **Cultural rules (strict):** No polytheism (shirk), no religious prophets. Conflict is clay/iron (human) vs smokeless fire/smoke (Jinn). الهمّاس (the Whisperer) is an original figure.
- **References (inspiration only):** Curse of Aros (systems skeleton, via wiki + calculator + Lucas's offline APK structure study), Elden Ring (any-order bosses, item lore, telegraphs), Skyrim (learn-by-doing, perks, radiant board), Vampire's Fall (weapon types/status, upgrades, Brutals). **All names, art, lore, music, text are original.** See `HYBRID-SYSTEMS.md`, `REFERENCE.md`, `reference/coa-apk-study.md`.
- **Status at original handover (historical; see §0 for current):** All 7 kingdoms + endgame integrated. Release v1.0.1 (code 101, ~34 MB release-signed APK, arm64) with Soufiane v0.7 fixes: open-plaza spawn, minimap region tint, pure title settings, visible mute checkbox, larger HUD, inventory bidi counts. Smoke tests 209/209. Quality bar (Lucas): first/final APK ≥99% final-release quality; every boss has a discoverable/exploitable weakness; boss fun bar = Nydrax fight in Curse of Aros.
- **Delivery (Lucas, corrected — see §0):** Final APK → muse.ai, then source code → muse.ai. **Never MediaFire.** Delivered muse.ai links expire 2026-12-31. **No signing secrets in source upload** (see §11).

## 2. Tech stack
- **Engine:** Godot **4.8 stable** (official Linux x86_64 editor), GDScript, GL Compatibility renderer.
- **Platform:** Android (arm64-v8a), minSdk 24, targetSdk 36, landscape, immersive. Package `com.lucas.beyondtheveil`. Zero permissions (fully offline: no accounts, no server, no network calls, no trackers).
- **Language/UI:** Arabic RTL. Font: Noto Sans Arabic (bundled in `game/assets/fonts/`). **RTL lesson (important):** do NOT set `layout_direction = RTL` on manually-positioned controls — it mirrors positions and caused HUD/clipping bugs. Use LTR layout + right-aligned Arabic text; shaping is unaffected.
- **Assets:** Deterministic Python/Pillow code-art pixel sprites (palette-locked, nearest-neighbor). Audio: original Python synthesis (numpy/scipy), WAV SFX + OGG music/ambience loops. No third-party art/audio samples.
- **Toolchain:** Temurin JDK 17, Android SDK (platform 36/build-tools 36.1.0 required by Godot 4.8; platform 34 also present), Godot export templates 4.8.stable.

## 3. Repo layout
```
graphic-design-office/
  HANDOVER.md            <- this file (copy in game/HANDOVER.md)
  task_plan.md           master 0-to-done plan (Prototype→VS→Production→Alpha→Beta→Release, gates G0-G5)
  findings.md / progress.md   planning-with-files checkpoints
  SPEC.md                locked game spec (+ hybrid, boss weakness, quality bar, delivery)
  LORE-BIBLE.md          world bible, 7 kings' promises, NPC secrets, endings (locked)
  STORY-AR.md            locked Arabic story + tone standard (v1/v2 backups alongside)
  narrative_data.json    29 entries: NPC dialogue, item descriptions, boss lines, Tree UI
  HYBRID-SYSTEMS.md      CoA+Elden+Skyrim+Vampire's Fall hybrid design
  REFERENCE.md           Curse of Aros study; reference/ holds Lucas's offline APK + structure study (DO NOT copy assets/code)
  OFFICE.md / PLAYBOOK.md  team roster/roles, work cycle, rules, autonomy/approvals
  cycle1-*.md            prototype design/style/audio/audit
  vertical-slice-*.md    VS design/audio/audit (hub + وادي الجمر + حارس الجسر)
  region-design-a/b/c.md region designs (A forest/marsh, B desert/heights, C ruins/throne/endgame)
  region-audio.md, balance-sim.md, alpha-qa.md
  release/               store icon/feature graphic/screenshots, Arabic store description,
                         changelog, signing checklist, privacy/offline statement
  builds/                APK outputs (beyond-the-veil-cycle1-debug.apk, versioned)
  tools/                 asset/audio generation scripts (see §7)
  game/                  Godot project (the source)
    project.godot, export_presets.cfg, main.tscn
    scripts/main.gd            lifecycle only (319 lines, P3-5 split)
    scripts/systems/*.gd       game systems as one inheritance chain:
                               state_data -> core_util -> world_regions ->
                               mobs_bosses -> combat_player -> hud_dialogue ->
                               economy_inventory -> towns_dungeons_tower ->
                               services_ui -> quests_replay -> save_title_flow
    scripts/progression_data.gd
    scripts/narrative_data.gd
    data/narrative_data.json   copy used at runtime
    assets/sprites/ assets/audio/ assets/fonts/
    tests/smoke_test.gd        headless smoke tests
  agent-sprite-forge/ game-dev-agentic-skills/ claude-arabic-writing/
  planning-with-files/ token-optimizer/ coa-calculator/   <- skill/reference clones, not game source
```
Note: P3-5 split the old 17,346-line `main.gd` monolith into `scripts/systems/` (inheritance chain, shared state in `state_data.gd`; see `p3-5-module-split-2026-12-30.md`). True composition into scenes/nodes remains a post-launch task (§9). New functions must go in a file at or after every file whose functions they call.

## 4. Build instructions
Paths below are the studio VM layout; adapt to your machine.
- Godot editor: `~/workspace/tools/godot-4.8/Godot_v4.8-stable_linux.x86_64` (checksum-verified; `--version` = `4.8.stable.official.6b1d9928d`; symlink `~/.local/bin/godot`).
- Export templates: `~/.local/share/godot/export_templates/4.8.stable/` (android_debug.apk, android_release.apk, android_source.zip, linux_*, version.txt=4.8.stable).
- JDK: Temurin 17 at `~/workspace/tools/jdk-17`. Android SDK: `~/workspace/tools/android-sdk/` (cmdline-tools, platform-tools/adb, build-tools, platforms android-34 + android-36).
- Godot editor settings (`~/.config/godot/editor_settings-4.8.tres`): `java_sdk_path`, `android_sdk_path`, `debug_keystore` point to the above. Debug keystore: `~/.android/debug.keystore` (standard debug alias; debug only).
- Known quirk: `sdkmanager` cannot traverse this VM's authenticated proxy; SDK packages were fetched as official zips from dl.google.com and laid out manually. Future SDK updates need the direct-zip route here.
- Export preset: `game/export_presets.cfg` — Android, arm64-v8a only, landscape, immersive, ETC2/ASTC enabled in project.godot (required). Version fields bumped per build (e.g. v0.7.0 code 7).
- Commands (headless):
  ```
  godot --headless --path game --import
  godot --headless --path game -s res://tests/smoke_test.gd
  godot --headless --path game --quit-after 120
  godot --headless --path game --export-debug "Android" ../builds/beyond-the-veil-cycle1-debug.apk
  ```
  (Preset name per export_presets.cfg; use --export-release for release once signing is configured.)
- Verify APK: `aapt2 dump badging <apk>` (package/version/minSdk/targetSdk/native-code), `apksigner verify <apk>`.
- Release signing: follow `release/RELEASE-SIGNING-CHECKLIST.md`. Keystore lives **outside** the repo; passwords in vault only; never commit or upload signing material.

## 5. Architecture
### State separation (critical invariant)
- `ProgressionData`: level, skill XP, inventory, recipes, defeated bosses, shards, endgame path/cycle, bank/board/shrines/upgrades/perks/hotbar, ash pile, equipped weapon, HP. Save schema versioned (v6 at handover) with migration defaults for old saves.
- `NarrativeData`: seen dialogue, lore flags, memory fragments, NPC counters.
- **Rule:** nothing in progression/combat/crafting/region access may read NarrativeData. Dialogue selection reads ProgressionData; seen-flags write to NarrativeData.
- Save: JSON, atomic tmp+rename, previous save kept as backup, corrupt-save → backup restore, autosave (30s + pause/quit/craft/kill/region/potion events), pre-Tree backup `save_before_tree.json`. Runtime-only state (Clay/Iron Meter, status buildups, hazards) is never saved.
- Settings: `user://settings.json` (master/music/SFX/ambience sliders, mute, vibration), applied to audio buses (SFX −2dB, Ambience −10dB, UI −6dB, Music −8dB).

### Core systems
- Combat: thumbstick + hold-attack (0.60s swing, 44px/110° arc, all-in-arc), dodge roll i-frames, crit, exact hit/mitigation formulas, no contact damage (telegraphed strikes only). Clay/Iron Meter (0–100 runtime): ضربة الحديد البارد heavy strips elemental shields + stagger.
- Weapons (Vampire's Fall-inspired): blunt=stun buildup, slashing=bleed burst, piercing=crit+poison; upgrades at قَطِير +1..+5 guaranteed (ember iron); Pristine/Mythic tiers in design.
- Skills: 9 (Melee, Magic, Mining, Woodcutting, Fishing, Smithing, Carving, Cooking, Spellbinding), cap 60, shared softened XP curve + region multipliers (balance-sim.md), perk choices Lv5/10, respec at shrine. Combat level = sum of combat skills. Equipment-driven builds, switch anytime.
- Hub عَتَبَة الرَّماد: blue flame, NPCs رَاسِف/قَطِير/بَرْبُور/شُعَاع (reactive dialogue, never gating), bank chest, Board of Whispers (radiant hunt/gather/elite), Flame Shrine (rest/fast travel/respec), fishing/cooking, merchant economy (الدنانير النحاسية).
- UI: title/continue/new/settings (Arabic), RTL HUD top-right with dark backing, inventory/skills panels, 4-slot hotbar (potion/food/tome/lantern), minimap, pause/settings, touch buttons + keyboard (WASD, Space/J, E, C, Q, Shift/K, I/T/M/1-4, F5/F9, Esc). Camera2D follow zoom 1.5, collision, Y-sort depth.

### Regions & bosses (weakness rule: every boss discoverable/exploitable, optional)
| Region | Lv | Hazard | King | Weakness exploit |
|---|---|---|---|---|
| وادي الجَمْر | 1–10 | ember burn | حارس الجسر | break 4 chain anchors → yank/stagger ×2, shield strip |
| غابة العُتْمَة | 10–20 | darkness/lantern, poison | نسّاج الظلّ | light 4 braziers / stand in light → blind ×2 |
| سَبْخَة النُّحاس | 20–30 | mud slow, water ambush | الغوّاص | throw bait he must collect → surfaces exposed ×2; copper bells stun |
| صحراء الصَّهْد | 30–40 | heat/thirst, shade | المارِد | fight from shade; lure drain to dry well / water → stagger ×2 |
| مرتفعات الحديد | 40–50 | ice slide, frostbite | البنّاء | heavy his stuck iron hands / turn constructs → stagger ×2 |
| أطلال المدينة الغارقة | 50–65 | telegraphed lightning, water chain | كاتب العهد | interrupt contract channel / destroy desk → stagger, shield down |
| عرش الحِجاب | 65+ | void, hazard rotation | الملك السابع | meter-heavy throne seal / break cold seats → stagger ×2.2 |
- Unlock: عرش الحِجاب with **any 3 of 6 shards**. Bosses: 3 phases, telegraphed AoE/projectiles, adds, punish windows, arena hazards, rare loot + duplicate protection, echo «صدى الملك» respawn grind (85% HP). Balance: balance-sim.md (boss HP/XP/economy/potion 35% max HP, hit cap 25%).
- Discovery: item lore, NPC hints, observation (Mehdi plants hints; Hajar verifies discoverable + optional; brute-force remains viable).

### Endgame
- Tree of Eternal Ash: hold-to-eat vs walk-away refuse, «هذا القرار لا يُلغى», pre-Tree backup save, first-choice title الثابت/الساقط permanent, convergence (paths are order, not exclusion — CEO recommendation implemented).
- Steadfast: أرض البوار second map, root forge → مسمار الختم, قلب الجذر boss (light 3 braziers → exposed ×2.5), reseal ending إغلاق الحِجاب.
- Fallen: Rebirth cycles (Kindled Ash → Black Ember → The Abyss), bosses/shards reset, keep level/skills/gear/recipes, Mark of the Fruit derived (+dmg/−def/+aggro), scaling HP×(1+0.6c)/DMG×(1+0.35c)/XP×(1+0.5c) applied at spawn, new patterns per tier (design), NPC fear reactions.
- Data: `endgame_path`, `rebirth_cycle`, `second_map_unlocked`, `first_choice_title`, `resealed` in ProgressionData; Mark derived, not stored.

## 6. Data files
- `narrative_data.json` (root + `game/data/` copy): 29 entries, unique `id` + `trigger_flag` each — NPC dialogue (first/mid/Fallen), item descriptions (shards, lantern, hammer, seal nail, memory fish), 7 kings intro/defeat, Tree UI. Arabic punctuation, UTF-8.
- Design data in docs: cycle1-design.md (combat constants, monsters, nodes, XP), vertical-slice-design.md (boss/hub/skills/perks/economy), region-design-a/b/c.md (monsters/bosses/hazards/resources/recipes/lore/IDs), balance-sim.md (tuning tables). Stable IDs (`wpn_*`, `mat_*`, `node_*`, dialogue ids) — keep them stable; save migration depends on it.
- Lesson from reference study: fully data-driven content (items/NPCs/world/UI as data, generic engine) is the target architecture; new content = new data, not new code.

## 7. Assets & audio generation
All original, deterministic, re-runnable. Palette: dark copper/ash grey/charcoal/cold blue (safety) / ember (danger) — never swapped; no pure black/white; silhouette-first; top-left light. Specs: tiles 32×32 seamless, characters 32×48 feet bottom-center 4-dir, icons 32×32 readable at 1x, transparent PNG, nearest-neighbor, naming `btv_<category>_<name>_<variant>_v01.png`, version bumps, no silent overwrites.
Scripts in `tools/`:
- `generate_cycle1_assets.py` (hero/NPC/monsters/tiles/props/icons), `generate_vs_assets.py` (NPCs/boss/arena/hub/fishing/icons/flame anim), `generate_region_a/b/c_assets.py`, `generate_anim_polish.py` (move/death frames, hero mine/chop/death, VFX).
- `generate_vs_audio.py`, `generate_region_audio.py` (music/ambience/boss stings per region); Cycle 1 audio per cycle1-audio.md. Audio: 44.1kHz WAV SFX mono peak-normalized, OGG stereo loops (music 32s, ambience 24s, seamless crossfade), pitch-randomize ±6% repeated one-shots, ducking on heavy/boss.
- Contact-sheet previews in `game/assets/sprites/btv_preview_*` for visual QA (exclude previews from export to save size).

## 8. Testing & quality gates
- **Smoke tests:** `game/tests/smoke_test.gd` headless; 209 checks at v1.0.1 (formulas, meter, shield/weakness, boss loot/echo, save separation/migration/corrupt-backup, regions, endgame paths). Extend tests with every system; failures=0 required.
- **Device/emulator test (Soufiane):** historically uploaded test APKs to **MyAndroid.org** and screenshotted every UI screen vs intended UI (Arabic RTL, clipping, contrast, touch). **Currently banned until the final release (see §0)** — no uploads or browser/MyAndroid tests before then, except Lucas's 95%-usage muse.ai exception. When it resumes: file must not be rebuilt during upload (size-mismatch failure); emulator lag/zoom quirks are not game bugs.
- **QA gate (Hajar, independent):** binary PASS/FAIL per phase gate G0–G5 (task_plan.md); audits assets/audio/lore/balance/code/builds/performance/save integrity/offline/originality; crash-tests with repro steps/severity/evidence. Nothing is "done" without PASS or explicitly accepted blockers. Same failure twice → stop, root-cause, report options.
- **Work cycle:** Lucas brief → Muse task/spec/definition-of-done → parallel production → cross-check → Amine integrates → Ilyas builds APK → Soufiane MyAndroid screenshots (final-release stage only, see §0) → Hajar PASS/FAIL → fix/rebuild/retest → Muse reports to Lucas. One cycle = one outcome; no stand-in art in "done".

## 9. Known gaps (at handover, honest)
- On-device proof for latest builds pending (Soufiane pass + kill-and-relaunch); boss TTK/fun (Nydrax bar) unplaytested by human.
- Debug-signed, arm64-only; release signing/AAB pending (checklist ready). Version pre-1.0.
- Animation limits: move frames transform-derived (bob/lean), not hand-drawn leg cycles; some sprite reuse (archive warden/judge/waste guardian); boss single-direction arena-facing.
- Simplifications: darkness overlay-alpha (no true light cutout), shadow copies/construct-turning as adds, telegraph decals partly floaters/projectiles, magic tome-lite (no staff), carving/spellbinding minimal, perk effects partly data-only, minimap dots-only/rescale pending, mirage pools visual-only.
- Alpha QA blockers being fixed: save hardening (unknown weapon id, clamping), death respawn nearest shrine, skill cap enforcement, minimap math, asset bloat (~970 sprites/120 audio; atlases/packing recommended), themed_icon warning, Tree hold-to-eat literal, waste gating.
- Performance unproven on device: monolith per-frame loops, no culling evidence; target 60 FPS mobile, chunked TileMapLayer + pooled audio in design.
- Store screenshots are composed stand-ins — replace with device captures before publishing.

## 10. Roadmap
Pipeline: Prototype (G0) → Vertical Slice (G1) → Production (G2, all kingdoms+endgame — integrated) → Alpha (G3 feature-complete, crash campaign) → Beta (G4 polish) → APK Release (G5 signed, verified, Hajar PASS, muse.ai delivery — never MediaFire; see §0). Lucas does not playtest before the final APK.
Post-launch backlog: Human Origins, Endless Pit, Familiar/Pet, Cursed gear, Riddle doors/lore vaults, remaining Hidden Brutals, hand-drawn animation, sprite atlases/packed region data, English localization (if Lucas wants), monolith refactor to data-driven modules/scenes.
Open decisions: monetization/store priority (Lucas), final balance after device playtest, convergence already implemented (verify in playtest).

## 11. Team, roles, licenses, secrets
- **Lucas** owner/founder (vision; granted Muse full autonomy 2026-12-29: Muse decides approvals, directs team, reports progress. Delivery via muse.ai, never MediaFire; no uploads/browser/MyAndroid tests until final release except the 95%-usage muse.ai exception — see §0).
- **Muse** CEO (priorities, briefs, division, quality bar, plan files task_plan/findings/progress, reports).
- Leads: designers Yasmina/Omar/Salma/Youssef/Zineb (same role, batches divided), Amine developer, Nour sound, Mehdi story/lore/NPCs, Hamza mechanics/monsters/bosses/skills, Ilyas build/APK, Soufiane MyAndroid tester, Hajar audit/QA gate. Team expanded in sprints to 384 agents (same skills by role; region teams A/B/C + animation/audio/QA/polish/balance/release teams) — see OFFICE.md.
- Skills (custom, `~/workspace/custom-skills/`, adaptation headers): Agent Sprite Forge (designers), godot_master (devs), godot_audio_systems, godot_ability_system+rpg_stats, godot_dialogue+quest+arabic_writing (MSA only), godot_export_builds+platform_mobile, godot_testing+debugging, planning_with_files (Muse), Token Optimizer principles (all). Rules: no paid APIs/external CLIs/spending without Lucas; review scripts before running; no upstream hooks/config edits blindly.
- Licenses: game content original. Skill sources: planning-with-files MIT, claude-arabic-writing MIT, Agent Sprite Forge / Game-Dev-Agentic-Skills per their repos, Token Optimizer PolyForm Noncommercial (internal use; check before commercial reliance). Godot MIT. Noto Sans Arabic OFL. Reference games are inspiration only — do not ship their assets/code/text/data; Lucas's Curse of Aros offline APK in `reference/` is study-only and must not be included in source upload as game content.
- **No secrets:** signing keys/keystores/passwords never in chat, repo, docs, or uploads. Debug keystore is debug-only. Release keystore outside repo, vault-only passwords. Source upload must exclude: keystores, credentials, `.env`/secret files, reference APK, skill clones with their own licenses unless intended.

## 12. First steps for the next developer
1. Read SPEC.md, task_plan.md, HYBRID-SYSTEMS.md, this handover. 2. Import project, run smoke tests. 3. Build debug APK locally; device/MyAndroid screenshot pass only at final-release stage (banned before then — see §0). 4. Check alpha-qa.md + latest audit for blockers. 5. Fix → rebuild → retest → Hajar gate. 6. Release per checklist; deliver APK then source via muse.ai (never MediaFire), note link expiry, and report links/sizes/SHA256 to Lucas.
## v1.1 phase 1 (2026-12-29, dev)
- Map expansion: WORLD Rect2(-4200,-2700,9000,5400) 2.5x area, outer bands, 19 sub-areas, 8 outer shrines (`mx_*`), 9 one-time secrets, worn paths, landmarks, chunk culling (512px chunks, 1400px radius, monster AI sleep >900px), minimap shrine dots + 1x/2x/hidden toggle. Existing coordinates/bosses/gates unchanged; waste gate + any-3-shards unchanged.
- Staff system: 9 staves (`wpn_staff_*`, type magic), 8 tomes as fuel (1 cast burns 1, save roll cap 60%), matching x1.2/+10% save, mismatch x0.9, elemental status, nova burns 3, hotbar slot 2 cycle + long-press picker, shrine crafting, shop bundle, boss/mob tome loot, magic perks Lv5/15/30/45/60.
- Save v7: `equipped_tome`, `mx_discovered`, `mx_secret_loot`; 1.0.1 v6 saves migrate with defaults. Smoke tests 261/261. Debug APK `builds/beyond-the-veil-1.1.0-dev.apk` code 110. Next: Soufiane MyAndroid + Hajar gate, enchantment/pets/mounts/cosmetics phases.
## v1.1.0 release (2026-12-29)
- Phase 2: برج الحِجاب 9 floors + guaranteed-enchant smith (once/run, dinars only), enchantment risk (gems/sockets/fail/protection), 5 pets, 4 mounts, cosmetics. Save v8, v7 migration.
- Soufiane dev2 fixes (dev3): minimap aspect/overlap/tower marker, hero depth visibility, camera centering, fast panel fade, hotbar safe area, tower entrance labelled/reachable, Android Back pause/confirm.
- Release APK `builds/beyond-the-veil-1.1.0.apk` versionName 1.1.0 code 120, release-signed v2+v3 (same signer as 1.0.x), themed icon injected, 0 preview assets. Smoke tests 319 PASS failures=0.
- Designed, not yet integrated: map-expansion-2 (18,000x10,800), random events, RDR2 living world, ideas backlog/research, touch-controls customization, stability fixes 1-3 mandatory before bigger map.
## Final release push (2026-12-29, dev, local only)
- `_fr_` module appended to `game/scripts/main.gd` (8,760 lines): phase0 stability, East sector (غابة السديم/سهول الملح والشرارة/بحر القصب), premium title art `game/assets/ui/title_key_art.webp`, touch layout, graphics settings, 6-event core, day/night. WORLD `Rect2(-4200,-5400,13800,10800)`; inner coords unchanged; waste still x<-2400 gated.
- Save v9: `mx2_*`, `ev_*`, `day_time`; v8 migrates; checksum (canonical JSON) + future-version reject + backup rotation; settings atomic + graphics/touch keys.
- Smoke 358/358 PASS (`game/tests/smoke_test.gd`). Debug APK `builds/beyond-the-veil-finalpush-dev.apk` (40,989,732 B, sha256 b0153497d8f9ee9ba89649bf7b67a768fb32490cbd67d170fc13527990f91311, debug v2+v3, arm64). NOT uploaded; no browser/MyAndroid test (Lucas: final release only).
- Remaining: mx2 west/north/south towns/dungeons/wardens, v04 art slicing/animation, remaining 6 global + region-signature events, living-world systems, device perf/touch/boss-feel proof, Hajar PASS/FAIL gate, release version bump + release signing.

## v2.0.0 final release candidate (2026-12-29, local only)
- Map-expansion-2 complete: WORLD 18000x10800, 7 towns/outpost, 8 dungeons, 8 wardens with weaknesses, 23 mx2 shrines, 24 sub-areas/secrets. Living world (NPC schedules, mercy/awe reputation, rumors, memory, payback), 12 global random events, day/night, touch-layout customization, graphics settings, stability phase0. Save v10 (v9 migrates, checksum/future-reject/sanitize).
- Premium integration: v04 painted boss frames (90 sprites), hero/NPC/boss portraits, 13 weapon icons, seamless biome tiles, 23 VFX routed; warden balance +20% early sectors. Hero/NPC/mobs/pets/mounts in-world remain v02; boss attack/move derived from idle.
- Hajar final gate: FAIL final / PASS content-complete candidate — blockers device proof (banned until final per Lucas), premium completeness, balance unplaytested, phone perf unproven. No content/code/save blockers.
- Release candidate APK builds/beyond-the-veil-2.0.0.apk versionName 2.0.0 code 200, release-signed same signer as 1.0.x/1.1.0, themed icon injected. Source zip refreshed: game/ + HANDOVER + all docs + release kit + tools; excludes keystore/passwords, reference APK, previews, .godot cache, builds.
- Lucas orders: NO upload/browser test until final release; at 95% usage upload APK + current source with handover/all files to muse.ai.

## v2.0.1 local release candidate (2026-12-29, local only)
- Blockers pass integrated: in-world v04 hero/NPC/mobs/pets/mounts (243 sprites, silhouette matting), weapon icon HUD + hotbar tome, boss portrait bar, balance sims, headless perf checks.
- Smoke tests 406 PASS failures=0; headless runtime --quit-after 180 exit 0 (benign leak warnings).
- Release candidate APK builds/beyond-the-veil-2.0.1.apk versionName 2.0.1 code 201, 51,791,334 B, sha256 98e5bbeb7a2772f83547e2238d4ce1e22c027b1cd7fbc96f9e8041ccb7b9358c, release-signed v2+v3 same signer as 2.0.0/1.1.0, themed icon injected, 0 preview assets, arm64, targetSdk 36, no permissions in badging.
- Source zip refreshed: game/ + HANDOVER + all docs + release kit + tools + art-v04 + premium-pass; excludes keystore/passwords, reference APK, previews, .godot cache, builds.
- Still pending: Hajar final PASS, device/browser proof (Lucas: no upload/browser until final release; upload at 95% usage).

## Boss Lair v2.3 plan (2026-12-30)
P1 lore data done (18 boss_lore packets, item_descriptions 199); smoke 716 PASS, narrative/font PASS. Remaining P0/P1-code/P1b/P2-P7 blocked in this run (helper results removed, no code landed); v2.2.0 APK unchanged, no upload/WasmDroid. See boss-lair-v23-status-2026-12-30.md.

## v2.3.0 boss-lair build (2026-12-30 continuation)
- APK `builds/beyond-the-veil-2.3.0.apk` 65,631,956 B, SHA256
  `cafc9cdab2536adc19b92e32a73c42fa090673dd55c897a11cfea04cb15f8d8b`,
  code 230, release-signed, zero permissions. Local only, not uploaded.
- Source `builds/beyond-the-veil-source-v2.3.0.zip` (game/ excl. android
  template + .godot/backups, tools, release, docs; no keystore/reference/APK).
- Report: `boss-lair-v23-report-2026-12-30.md`. Save version 11.
  New module `game/scripts/systems/lair_system.gd` in inheritance chain
  (hud_dialogue -> lair_system -> economy_inventory).
- Not final until Lucas device verdict.

## Fix-remaining v2.3.0 (2026-12-30, later run)
- All remaining items from `boss-lair-v23-report-2026-12-30.md` done:
  signature heart-upgrade at forge (+0..+5), Z6 cross-lair shortcuts,
  1s boss splash (echo skips), NPC "!" quest mark, full-map lair pins
  (discovered only), pet bonuses un-proxied (lantern/thirst/fishing/
  forge/flask/ash/ember/shield-break), hero-screen confirm step + HUD
  unspent-points badge. New test `audit_fix_remaining_test` (29 checks).
- APK `builds/beyond-the-veil-2.3.0.apk` 65,644,244 B, SHA256
  `07707b2f63c63235218f32290f3c5ff64d5fb5789887feeb68e29edd483c0ec4`,
  code 230 (kept, no bump), release-signed v2+v3, zero permissions.
- AAB `builds/beyond-the-veil-2.3.0.aab` 65,328,713 B, SHA256
  `59eec091a5ae4a2247ab6ff2010110c17104d5adc008602ee358d181a446285f`,
  bundletool-built from exact APK + jarsigner; validate PASS. Not a
  Gradle-preset AAB; replace before store submission if needed.
- Store screenshots refreshed locally from this build in
  `release/screenshots/` (team only, not device captures).
- Report: `fix-remaining-v23-report-2026-12-30.md`. Local only, no
  upload/WasmDroid. Not final until Lucas device verdict.

## Fix-remaining v2.4.0 (2026-12-30, second audit plan)
- Plan `PLAN-FIX-REMAINING-20261230.md` P0-P4 executed locally. E2-E6
  verified already done in v2.3.0 (playable events, 8 mob tricks, 8 warden
  sets, 7 town layouts, intro already 720p) — not redone.
- B1 heart_ashgrasper->heart_qabid + save migration; B2 pet bonuses verified
  + attack frames wired; B3 side room 2 hearts + pet food; art pass
  `tools/make_v24_art.py` (pet 6 frames, UI/rank/stat icons, glow/gem,
  lair floors/props/mural, painterly grade 496 files; derived, NOT
  hand-painted); audio measured/normalized (`AUDIO-REVIEW-v2.4.0.md`, no
  human ear); device sheet `DEVICE-PROOF-v2.4.0.md` (A1/A4/D1/B6 not faked).
- A3 Gradle AAB attempted (keystore env only), blocked sandbox SSL/network;
  bundletool AAB kept.
- APK `builds/beyond-the-veil-2.4.0.apk` 69,279,182 B, SHA256
  `181317579fa4788a01c3c4d5cfc8d0f5947921797196fb125f95da3d71a4173b`,
  code 240, release-signed v2+v3, zero permissions, arm64.
- AAB `builds/beyond-the-veil-2.4.0.aab` 68,938,599 B, SHA256
  `8ab9975b81c197fac2647a44303d7341c40b638eea05ce28f03d84b1291fadfd`,
  bundletool validate PASS.
- Report `fix-remaining-v24-report-2026-12-30.md`. Local only, no
  upload/WasmDroid. Not final until Lucas device verdict.
- Source `builds/beyond-the-veil-source-v2.4.0.zip` 82,024,600 B, 5,322 files, SHA256 `25ee2d54e509d76c9182196b3197a3925057c600f17f798b0fba151a6801a6e6`, clean (no keystore/credentials/builds/backups/reference/APK/AAB/android template/.godot).

## Jinn world v2.5.0 (2026-12-30, Lucas guide order)
- World matches JINN-WORLD-GUIDE-REF.md + expansion: perpetual dusk
  (phases غسق عميق/فجر رمادي/غسق/غسق الجمر, wake/rest 17.6), ash/black-sand
  ground, copper/bronze dome houses, basalt wall/columns, black-marble
  shrines, sealed lair doors + covenant tablets, incense stalls/burners/
  smoke, market/forge/home light pools, falling ash, ambient ash birds/
  copper beetles/mist wolves, flame colour+density auras (187 props,
  28 fauna, 32 auras). Module `game/scripts/systems/jinn_world.gd`;
  lore `game/data/jinn_world.json` + `JINN-WORLD-EXPANSION.md`.
- Seal currency replaces dinars: فلس الختم=1, درهم الختم=10, حلقة الجمر=100;
  wallet stored as fals, denominations derived/formatted in HUD/board/
  boss/services; prices/rewards 1:1; old copper_dinars/bank/ash-pile/
  board reward_dinars migrate 1:1. Incense buy 5 fals, cake craft/eat.
- Art: 51 btv_jinn sprites via tools/make_jinn_world_art.py; wave-2
  vinish CC-BY, Delapouite CC-BY, chabull CC-BY, Kenney CC0 credited in
  NOTICE (in APK); no CraftPix/Sova raw or otherwise. Derived/procedural,
  not hand-painted.
- Tests PASS: default 21 suites (smoke 716, audit_jinn_world 42 new) +
  p0_6/p1_3-7/p2_1-5,7/playtest. Screenshots shots-v25 inspected team-only.
- APK `builds/beyond-the-veil-2.5.0.apk` 71,404,654 B, SHA256
  `d480407bfd6db0b14f2c87d2fa40cac1f6ae4e26bee7c53a6507c7e07bc5cd37`,
  code 250, release-signed v2+v3, zero permissions, arm64, zipalign OK.
- AAB `builds/beyond-the-veil-2.5.0.aab` 71,064,663 B, SHA256
  `2ded8781f4b62dcd69aff6d7b56c3d8eefc052d14b2919838f60a8275724a26b`,
  bundletool validate PASS (not Gradle AAB).
- Report `jinn-world-v25-report-2026-12-30.md`; device sheet
  `DEVICE-PROOF-v2.5.0.md`. Local only, no upload/WasmDroid/pictures.
  Not final until Lucas device verdict.
- Source `builds/beyond-the-veil-source-v2.5.0.zip` 84,627,720 B, 5,432 files, SHA256 `a7bce28e9617b30eb4f2d631f41d33c6b635274db729d6f26ef501eec7baadf6`, clean (no keystore/credentials/builds/backups/reference/APK/AAB/android template/.godot/raw asset packs).

## v2.6.0 final candidate (2027-01-01, local only, NOT pushed/uploaded)
- Master-plan work on arabian-jinn-slice tree; report
  `v26-candidate-report-2027-01-01.md`.
- APK `builds/beyond-the-veil-2.6.0.apk` 72,198,976 B, SHA256
  `151ac610d7df242a44bbb17bce62869f265b22a204c96aef4b196dc044f66a6d`,
  code 260, release-signed v2+v3, zero permissions, arm64, zipalign OK,
  inside verified (4,283 entries, no leaks/tests/backups/keystore).
- Source `builds/beyond-the-veil-source-v2.6.0.zip` 85,531,060 B,
  5,633 files, SHA256
  `750976e915b9c7665deef91054091c3c8f1660390b35e9a0bdd68d6cfedbbcaa`, clean.
- Smoke failures=0; screenshots shots-v26/ team-only inspected.
- Push/commit only after final game (Lucas); upload only when asked.
  Device verdict + gates G1-G4 pending; not final/premium until then.

## v2.7.0 R2/R3 (2027-01-01, local only, R1 phone test skipped per Lucas)
- Report `v27-release-r2-r3-2027-01-01.md`. Version 270/2.7.0 both presets.
- Exit leaks fixed in game code (`main.gd _exit_tree` frees off-tree tile
  templates; 12,466 CanvasItem RIDs -> 0, smoke 716/0, audits leak=0).
- profileable shell=true removed (Gradle manifest + template APK via
  `tools/remove_profileable.py`); L3 stale noon assert fixed to 0.09-0.105.
- APK `builds/beyond-the-veil-2.7.0.apk` 113,577,486 B SHA256
  `d678866a80dd42d038c6ca3a069287e65a3b7837f6d5f3d759bd88d498dfd583`;
  AAB `builds/beyond-the-veil-2.7.0.aab` 113,169,366 B SHA256
  `18302b07fcc53e7794b4014ceec70cd72742af9cdd083cc57b88cf563120daf8`
  (bundletool validate PASS; Gradle attempt blocked sandbox SSL).
  Zero permissions, signed v2+v3, LICENSE/NOTICE/OFL/intro/new art+audio inside.
- release/screenshots/ 9 refreshed local renders + feature graphic;
  team-only inspected, NOT phone captures. No upload. Device verdict pending.
