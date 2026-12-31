# Beyond the Veil — Master Fix Plan

Date: 2026-12-30
Inputs: `audit/AUDIT.md` (tested build v2.1.9), `audit/COA-GAP-AUDIT.md`, the project document pack (`audit/md-pack/pack/`, 77 MD files, same text as `audit/source/`), and the game source at `audit/source/game/`.
Status: **plan only.** I changed no game code, art, tests or APK. Line numbers refer to the v2.1.9 source; check them before you edit.

## Rules for the whole plan

1. Work in order. Do not start a phase until the exit gate of the phase before it passes.
2. Do not add content, regions, bosses or items until P1 is done. The game has enough names. It lacks delivery.
3. Every task has an automated check. A task is done when the check fails before the change and passes after it, and a rendered screen or device capture shows the result.
4. Keep the offline, zero-permission, no-account promise. It is the product's main advantage.
5. Keep the locked rules: zero story gates, any 3 shards, any boss order, every boss has a weakness, LTR layout with right-aligned Arabic text.

Test commands used below (run from the project root, on a copy):

```bash
GD=audit/tools/Godot_v4.8-stable_linux.x86_64
$GD --headless --path audit/source/game -s tests/smoke_test.gd
$GD --headless --path audit/source/game -s tests/playtest_agent.gd
# rendered capture (Xvfb + software GL):
$GD --path audit/playgame -s tests/shot_cycle.gd
```

New tests named below go under `tests/` and use the same pattern as `tests/smoke_test.gd`.

---

## P0 — Stop the bleeding and make the first hour fair (target: 3–5 days)

Goal: the build is readable, the starter valley is safe, and a new player can reach and beat the first boss with the starting loop.

| ID | Task | Where | Done when | Effort | Risk / depends on |
|---|---|---|---|---|---|
| P0-1 | **Fix the font key and add a fallback chain.** Change `gui/theme/default_font` to `gui/theme/custom_font`. Bundle a FontVariation with Noto Sans Arabic plus a Latin-complete fallback (Noto Sans Regular). Replace symbol glyphs in button text (slash, gear, icon placeholders) with words or icons. | `project.godot:28`; button strings in `main.gd` | New `tests/audit_font_test.gd`: for every char in every visible string table (`ITEM_AR`, `MONSTER_TYPES[*].name_ar`, service titles), the loaded theme font returns `has_char() = true`. Rendered title, hub, inventory, skills, pause, map, board show zero empty boxes at 1600×900 and 20:9. | 1–1.5 d | Low. Must be done first; all other UI checks depend on readable text. |
| P0-2 | **Limit the hub guard.** Do not move monsters from other regions. Move only a monster whose *spawn* is inside the hub rectangle, clamp it to the hub edge, never overwrite `m["spawn"]`. Let the existing leash code return far monsters to their spawn. | `main.gd` `_hubfix_tick()`, around lines 12874–12888 | New world invariant test (extend `tests/probe.gd`): hub spawn within 600 px has ≤ 1 starter mob; starter valley (1180, 470) within 600 px has only crawler/dancer/blower; no monster more than one region above the local band within 2,000 px of the hub; no duplicate x = 980 column. | 0.5–1 d | Low. Replaces smoke check `hubfix hostile mob relocated out of safe hub`. |
| P0-3 | **Track the joystick touch index.** Store the index of the finger that pressed the stick. Ignore other fingers for touch/drag/release of the stick. Clear only on that finger's release, pause, hide and focus loss. | `main.gd` `_unhandled_input`, around lines 2047–2055 | New event-level test `tests/audit_touch_test.gd` (copy exists under `audit/`): finger 0 holds stick and moves; finger 1 taps attack; finger 2 taps dodge; stick stays active and vector changes only from finger 0. Also: finger 1 release does not stop the stick. | 1 d | Low–medium. Must be checked on a real phone (P0 exit gate). |
| P0-4 | **First boss must pass a kill test.** Replace the "boss fight ran" assertion with "a competent scripted bot kills the Bridge Keeper from the starter loadout within 3 tries". Build that bot first; if it fails, tune the boss, not the assertion: lower phase-1 damage, make the 4 anchors easier to read, add 2 potions or an anvil restock before the arena. | `tests/playtest_agent.gd:295`; boss numbers in `main.gd` (`haris` / Bridge Keeper section) | The kill test passes with no HP top-up and no granted loadout. Record: tries, seconds, potions used, HP left. Human check later in P3. | 1.5–2 d | Medium. Depends on P0-2 and P0-3. Current naive bot dies 3 times in 25–40 s, so the tuning is real. |
| P0-5 | **Teach the heavy strike before the first shield mob.** The first blower (30 shield) sits in the starter valley with no lead-in. Trigger a short tutorial card ("holding the meter fills it; the heavy strike breaks shields") before the player reaches the first shielded mob, and place the first blower after the first sword craft. | Valley spawn data in `main.gd`; heavy hint in `_update_monster` | Fresh-start bot test: from title to first 5 minutes it crafts a sword, meets the heavy hint before the first shield mob, and kills one blower without dying. No endgame types inside the valley. | 1 d | Low. Depends on P0-2. |
| P0-6 | **Close the 4 defects found in the document pack** (all checked in source): (a) board "elite" task never gets progress — only `hunt` advances in `_kill_monster`, `main.gd:1378–1381`; the task is made at `3019` and `_vs_task_done` (`3043`) needs `have >= need`; (b) shrines shadow town NPCs — `FR_SHRINES` is checked at `8722` before `FR_TOWNS` NPCs at `8729`; (c) secrets shadow dungeon doors — `FR_SECRETS` at `8718` before `FR_DUNGEONS` at `8726`; (d) the hub flame cooks whenever the bag holds raw fish (`main.gd:2808–2810`) instead of opening a small menu. | `main.gd` lines above; or move the 3 shrine/NPC and secret/door prop positions at least 80 px apart | Tests: accept elite task, kill the elite dancer, task claims; each of the 26 town NPCs opens a service menu (not a shrine) at its own position; each of the 8 dungeon doors opens a dungeon the first time (not a secret); at the hub flame with fish and full HP, interact opens a 3-option menu (rest / cook / potion). | 0.5–1 d | Low. Independent. |
| P0-7 | **Screen fit and text clean-up.** Set `window/stretch/aspect="expand"` (or a safe-area layout) and replace the 8..1592 × 8..892 clamp with the real safe area from `DisplayServer.get_display_safe_area()`. Remove keyboard-only hints from Arabic mobile text (`(R)` for mount). | `project.godot` `[display]`; `main.gd` clamp and mount hint strings | New layout test at 1600×900, 2400×1080 (20:9) and 1024×768 (4:3): no HUD control outside the safe rectangle, no control under the notch band, no letterbox bars at 20:9. | 1 d | Low–medium. Do a rendered capture at 20:9 too. |
| P0-8 | **Make the docs tell the truth.** Refresh `HANDOVER.md`, `VERSION-CHANGELOG.md` (today says v1.0.1), remove the smoke-count placeholder, state that `final-gate.md` is for an old candidate, and mark the next build v2.2.0. Keep one report as the truth (`audit/AUDIT.md`). | `HANDOVER.md`, `VERSION-CHANGELOG.md`, `final-gate.md` | No version number in the docs differs from `export_presets.cfg` and the APK; no `PLACEHOLDER` text remains. | 0.5 d | Low. |

**P0 exit gate**

- `smoke_test.gd`, `playtest_agent.gd`, the new font, touch, world-invariant and boss-kill tests all pass, exit 0.
- Fresh profile on a real phone: readable Arabic on title, hub, inventory, skills, pause, intro subtitles; 20:9 uses the full screen; 3-finger play works; starter valley shows only low-level mobs.
- Save a screenshot set as evidence: title, hub, first combat, first boss telegraph, inventory, skills, map.

---

## P1 — Make the game readable, fair and connected (target: 2–3 weeks)

Goal: the player understands the loop, the story reaches the player, and the numbers match the project's own plan.

| ID | Task | Where | Done when | Effort | Risk / depends on |
|---|---|---|---|---|---|
| P1-1 | **Real inventory.** Replace the 42-cell icon-only grid (`_polish_inventory_grid`, `main.gd:9369`) with icon grid + item detail pane (name, stats, Arabic lore text, source), filters (weapons/gear/consumables/materials), sort, compare, equip/use/upgrade buttons. Add gear slots (one weapon, one armor, one helm, one boots, trinkets) so armor is a choice, not a passive list. | `main.gd:9369` and `_vs_open_inventory`; `progression_data.gd` armor sum in `defence()` | Every one of the 112 item IDs opens a detail pane with its description. Equipping armor A then B changes defence to B only. A smoke test walks all IDs and asserts a non-empty Arabic description and an icon path that exists. | 4–6 d | Medium. Fixes the biggest UX failure. Needs P0-1. |
| P1-2 | **One narrative source.** Load `boss_lines`, `item_descriptions` and `tree_choice_ui` from `narrative_data.json` at runtime (today only `npc_dialogue` is read, through `rasif_line()`, `main.gd:439–457`). Delete the hardcoded copies. Extend the JSON to all 18 named bosses and all 112 items. Add 8–10 memory fragments (one per region and per king) and a journal screen that lists what the player has remembered. | `narrative_data.json`; `main.gd:439–457`, `_maybe_memory_fragment` around `1553` | A test asserts every named boss and item has a line in the JSON and that the runtime read path returns it. A fresh playthrough shows at least 3 memory fragments before the first boss and 10 before the Tree. Journal opens from pause and lists them in order. | 4–6 d | Medium. Partly overlaps P1-1. |
| P1-3 | **Turn events into play.** 11 of 12 events are text menus that pay out at once (`_fr_open_event`, `main.gd:9061`). Convert at least 7 into short encounters: ambush wave, real duel enemy, guarded cache, timed escort, hazard crossing, pet follow, trap room. Scale rewards by region index and block void/storm-tier items in starter regions. Rename any remaining menu event to "rumor" and cut its reward. | `main.gd:9061` onwards; `FR_EVENTS` data | A test per event: the first button spawns a monster, a timed objective, or a zone; no event grants a reward on the first click without a kill, timer or travel. Income test: a starter-region event pays no more than 10 minutes of mob income. | 3–5 d | Medium. Needs a reward table first. |
| P1-4 | **Calm the HUD and add help.** Default layout: stick, attack, dodge, heavy, interact, potion, plus a drawer (أدوات) for mount/pet/tome/save/inventory/skills/minimap. Add a help page from pause that lists touch actions and keyboard actions. Move the daily bonus pill under the minimap so it does not look like a location banner. | `main.gd` HUD build, `_ctl_` layout section | Rendered 16:9 and 20:9 captures show ≤ 8 visible controls at rest and no overlap between clock, minimap, status card and region banner. Help page opens from pause and title. | 2–3 d | Low–medium. |
| P1-5 | **Combat feel pass.** Add tap-to-target / soft lock for touch (attack picks the nearest enemy in a cone, staffs lock to the tapped enemy). Make the 3-hit combo real: different damage, reach and status on hit 1/2/3 plus a finisher. Give each weapon family one active skill (blunt shockwave, slashing bleed lunge, piercing line thrust, staff nova). Add a ground telegraph decal for melee wind-ups and AoE, four distinct elemental projectile textures, and hit-stop on crit and kill. | `main.gd` attack, heavy, `_update_monster` wind-ups, FX routing | Tests: combo hits 1/2/3 apply different damage numbers; each family skill fires on button; a lock-on test switches target when the first dies; each element loads its own projectile texture. Manual feel check by a human on desktop, then phone. | 5–8 d | High. This is the main "beat Curse of Aros" gameplay item. Depends on P0-3. |
| P1-6 | **Balance to the project's own table.** `balance-sim.md` plans Lv60 = 395,890 total XP. The code adds a hidden ×1.12 per level above 20 (`progression_data.gd:137–140`), which I computed as 11,251,525 XP to Lv60 — 28× the plan. Remove the multiplier or replace the curve so total XP matches the table (or the reviewed target of ~1–1.5M). Make magic also raise HP and accuracy: `max_hp()` returns `100 + 5 * (skill_level("melee") - 1)` today (`progression_data.gd:175–176`), so a magic build stays at 100 HP. | `progression_data.gd:137–140`, `:175–176`; `main.gd` accuracy and defence sources | A simulator script prints time-to-level using real mob/boss XP and fails if Lv60 is not within 18–28 h of region-appropriate play or if a magic-only hero has < 250 HP at magic 60. Keep the balance-sim boss HP table, the 85% echo, and the 35% potion heal (`main.gd:2465`) as they are. | 2–3 d | Medium. Affects save data only in that existing high levels stay high; no save break. |
| P1-7 | **Minimum art identity.** Give the 8 wardens and the 2 tower bosses their own sprites (the v03/v04 sheets already in the source tree can be sliced), fix the 3 mobs that reuse another mob's sprite (`_add_monster`, `main.gd:720`), and flip side-view mobs to face their movement. Give each warden one signature attack beyond the shared AoE pattern (`_fr_warden_physics`). | `main.gd:720`, `FR_WARDENS` around `8097`, `_fr_warden_physics`; `assets/sprites/` | Test: 18 named bosses map to 18 distinct sprite files; no two mob types share a sprite path; the renderer shows a mob facing left and right when it moves in both directions. A warden test checks its signature attack fires once per phase. | 3–5 d | Medium. Slicing may reveal missing frames; keep the existing art style. |

**P1 exit gate**

- A new player on a phone can craft a sword, read item lore, finish a first event, equip armor, choose a weapon family, and beat the first boss without help.
- Every item and boss has visible lore from the JSON. XP to Lv60 matches the approved table. No warden or boss shares art.
- All tests from P0 still pass.

---

## P2 — Make the world and systems real (target: 4–6 weeks)

Goal: the listed content is real content. "Wide but shallow" ends here.

| ID | Task | Where | Done when | Effort | Risk |
|---|---|---|---|---|---|
| P2-1 | **Rebuild the 7 towns.** Each town gets 3–5 building footprints, a well, a forge, a board, a shrine, 4–5 named NPCs with distinct sprite art, a safe zone (no hostile spawns), a guard or two, and 1 unique local service (Lantern Town = enchanter, Salt Market = rotating stock, Reed Port = cooking trainer, Mine Village = smithing trainer, and so on). | `_fr_build_world` around `main.gd:8223`, `FR_TOWNS` | A test checks each town has ≥ 3 buildings, a safe flag and ≥ 1 unique service id; no two towns share the same prop set. Rendered captures of all 7 towns. | 6–10 d | Medium–high (art + layout + collision). |
| P2-2 | **Rebuild the 8 dungeons.** Interiors with walls and a path, traps or hazards, 2–3 enemy waves, one elite or mini-boss, a chest, a locked exit, and a reward list that matches the region. Use at least 3 layout families (cave, ruin, foundry) with variation. | `FR_DUNGEONS`, `_fr_dungeon_enter` | A test walks each dungeon and asserts: ≥ 2 waves, a mini-boss id, a chest, a non-empty loot table, and the exit unlocks only after the mini-boss dies. First-time players can enter without a secret stealing the prompt (P0-6c). | 8–12 d | High (largest content job). |
| P2-3 | **Mobs: fewer, better.** Cut or merge stat-only types until every remaining type has its own silhouette, facing, and one trick: charger, ranged kiter, summoner, ambusher, shielded, splitter. Cap simultaneous melee attackers at 2–3. Remove hardcoded mob bonuses from combat code and move weakness data to `MONSTER_TYPES`. | `_update_monster` `main.gd:1684–1798`, `MONSTER_TYPES` | Each mob type has a `trick` field, a sprite path used by no other type, and a test that triggers its trick once. A 60-second 8-mob brawl test asserts ≤ 3 mobs attack in the same 0.5 s window. | 8–12 d | High. Needs new art. |
| P2-4 | **Board and quest tracker.** Replace the 4 fixed starter tasks (`_vs_board_generate`, `main.gd:3009`) with tasks for every region: hunt, gather, craft, elite, dungeon clear, boss echo. Add a quest tracker line on the HUD that always shows the next useful goal and a marker on the minimap. | `main.gd:3009–3083` | A test generates 20 boards at level 1, 30 and 50 and asserts tasks match the region band and include at least 3 kinds. The tracker updates on accept, progress and claim. | 3–5 d | Medium. |
| P2-5 | **Tool tiers and skill cadence.** Pickaxe, axe, rod, hammer and cooking pot with tiers that gate node level and speed. Unlock one visible thing every 5 skill levels per skill (recipe, node tier, tool, or perk tier). Expand perks to 3 choices with descriptions. | `progression_data.gd`, node and craft data, `main.gd` gather code | A test table asserts every skill has an unlock at each 5-level step from 5 to 60, and a tier-1 tool cannot gather a tier-3 node. | 4–6 d | Medium. |
| P2-6 | **Quest engine and story chains.** Build a small data-driven quest system (objective types: kill, gather, craft, talk, light, enter). Author 1 main chain, 7 regional chains (5–8 quests each) and 20+ side quests, with rewards written in text. Every boss gets a pre-fight quest and a short aftermath that changes NPC lines. | New data file + `main.gd` quest reader; `narrative_data.json` | A test loads all quests and asserts each has a reachable objective target and reward; a scripted playthrough completes the valley chain and the main chain. Player can finish the game and explain the twist without external docs. | 10–15 d | High. This is the "beat Curse of Aros" story moat. |
| P2-7 | **Replay goals.** Collection log (mobs, fish, pets, boss drops), boss log (kills, fastest time, drops seen), tower floors with modifiers, NG+ with new attack patterns (not only bigger numbers), and 3 offline daily-style goals driven by the device date. | `main.gd` collections, tower and rebirth code | Each system opens from a menu, saves and reloads. A test asserts a second session has at least 4 open goals after the final boss. | 4–6 d | Medium. |

**P2 exit gate**

- No two towns or dungeons share a layout. Walking any region shows a landmark or encounter within about 20 s.
- Every event has gameplay. Every named boss has unique art, a weakness hint and a quest. Every region's board works.
- A 12–20 h main path exists and is tracked in the journal.

---

## P3 — Presentation, performance and release (target: 3–4 weeks)

| ID | Task | Where | Done when | Effort |
|---|---|---|---|---|
| P3-1 | **One identity.** Replace the TYPHON dragon app icon and boot logo (`project.godot:11`, `main.gd:599` and `13581–13600`) with the game mark (hero or masked King, «ما وراء الحِجاب»). Show painted key art on the title instead of the live hub with mobs. Remove the tagline from art. | icon files, `main.gd` `_tf_` section | APK icon and first in-game screen show the game mark only; title capture shows key art with no mobs behind the menu. | 1–2 d |
| P3-2 | **Store kit.** Delete the 4 placeholder screenshots and the pixel-art feature graphic. Capture real phone shots of title, hub, combat, first boss, inventory, skills, map, a town, a dungeon. Write an accurate store description and changelog. | `release/`, `screenshots/`, `STORE-DESCRIPTION-AR.md` | The release folder contains only real captures from the fixed build; no image contains a "temporary" footer or a missing-glyph box. | 1–2 d |
| P3-3 | **Intro and audio pass.** Re-render the intro at 1280×720 or 1920×1080 with correct Arabic subtitles. Listen to all audio on a phone speaker and headphones; fix mix, loops and clipping. Check the 12 event and boss cue sounds. | `assets/video/intro.ogv`, audio generation scripts | Intro plays sharp at 20:9 with readable subtitles; an audio check sheet lists each track, bus and level. | 2–3 d |
| P3-4 | **Performance on phones.** Measure cold start, frame time in hub, 30-mob fight and a boss fight, memory peak and 20-minute thermal drift on one low-end and one mid-range phone. Budget: cold start < 8 s, p95 frame < 16.7 ms on mid-range, no crash in 60 minutes. Pool projectiles and damage numbers; drop the 7 boot UI-fix passes (`_shot_fixes` … `_mo_fixes`); strip unused v01–v03 sprites from the export to cut the 54.6 MB APK. | `main.gd` boot sequence and UI fix passes; `export_presets.cfg` exclude filter | A written device report with numbers. The APK shrinks; the boot has one HUD layout function with named constants. | 4–6 d |
| P3-5 | **Module split.** Move `main.gd` (13,792 lines) into systems: Player, Combat, Mobs, Bosses, World, UI, Save, Regions, plus data tables. Do it after P1/P2 with the full test set as the safety net. | `scripts/` | Same tests pass before and after the split; `main.gd` < 1,500 lines. | 5–8 d |
| P3-6 | **Release hygiene and device gate.** Add LICENSE, NOTICE and the Noto Sans OFL text. Pin minSdk 24 / targetSdk 36. Build and sign the AAB and APK. Run install, launch, pause, Back, kill-and-relaunch save test on a phone. | `export_presets.cfg`, new license files, `builds/` | Clean install from the signed artifact passes; `aapt2 dump badging` shows the right version, SDK levels and zero permissions; licenses present. | 1–2 d |

**P3 exit gate:** Hajar-style gate is PASS on evidence: device report, human first-10-minutes test, one full human main-path playthrough, store page ready, signed artifact, licenses.

---

## Suggested order, dependencies, effort

| Phase | Time | Depends on | Exit gate |
|---|---|---|---|
| P0 | 3–5 days | — | Readable, safe first hour; tests pass; phone capture set |
| P1 | 2–3 weeks | P0 | Build, lore, events and balance work; boss and item checks pass |
| P2 | 4–6 weeks | P1 | Real towns, dungeons, mobs, quests; 12–20 h main path |
| P3 | 3–4 weeks | P2 | Device proof, store kit, signed build, licenses |

Total to a shippable build: about 10–14 weeks of focused work.

## Do not do

- Do not add another region, boss name or item ID before P1 ends.
- Do not copy a premium currency, energy timer or login-streak pressure. The offline, no-FOMO promise is the advantage.
- Do not add online, multiplayer, accounts or server features. The game is offline and single-player by design. Do not call it multiplayer or MMO in store text.
- Do not treat green test counts as proof of quality. The build passed 661 smoke checks while the text was unreadable and the starter valley held endgame monsters.
- Do not fix a failing bot test by weakening the bot or the assertion. Fix the boss, the layout or the hint.

## What can still go wrong

- Real phone timing and touch feel are untested by me. P0 and P3 device captures are mandatory before release.
- Warden and mob art depends on slicing existing sheets; some frames may be missing. Budget for new art.
- The hidden XP multiplier (P1-6) changes progression feel for existing saves; keep old saves loadable and tell the player in the changelog.
- Town and dungeon rebuilds touch collision and chunk culling; keep the performance budget in P3-4 in mind.
