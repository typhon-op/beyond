# Gameplay log
## 2026-12-31 master plan start
P02, P03, H01, H02, K01, K02 done locally; tests above. Push branch only. No APK/Actions.
## H03 combat HUD (2026-12-31)
Combat shows only health/meter/potions/boss bar/buttons: stats/seals card, bonus pill, drawer, minimap, tracker, region, name/clock pills hidden via _h03_tick (last HUD tick); stats/seals/weapon added to hero screen. Tests: audit_h03 10 PASS (fail-before confirmed), smoke 716 PASS. Screenshot team-only inspected (clean). Needs phone: combat readability/feel.
## H04 readability (2026-12-31)
Hero gold + enemy red ground rings (nearby alive), telegraph bright rim + pulse floor 0.42, deepest dusk tint capped 0.44->0.34, HUD labels black outline. Tests: audit_h04 7 PASS, smoke 716 PASS. Dusk screenshots hub/valley/forest team-only inspected: rings/enemies readable. Needs phone: 6-inch text/ring feel.
## S03/S05/S06/S07 (2027-01-01)
S03 armor weights: heavy dodge cd x1.25/magic x0.95, leather x1.0/x1.05, cloth x0.90/x1.15; no lockout; inventory compare ▲/▼ + weight, detail green/red. S05 class follows weapon (melee/mage/archer), skills at 5/15/30 (whirlwind/shield-break/leap, burst/frost-ring/blink, triple/trap/back-step) via try_class_skill 6s cd, perk choice of 2 per tier defined. S06 balance print _s06_balance_lines + docs/balance-s06.md; crawler hp 30->45, dancer 48->60 (3.2/4.3 starter hits, target 3-6); class kill times within table at 1/15/30/45/60. S07 sell-all-junk keeps equipped/hotbar/accepted-quest items, loot one line helper, board hunt+boss_echo repeatable verified. Tests: audit_s03_s07 failures=0, smoke failures=0. Needs phone: class skill button/feel (no HUD button wired yet), weight feel.
## V02 valley layout (2027-01-01)
Tall chain-anchor landmark (1500,110, culling-exempt), north side path to hidden cave+elite, south side path to lore+shortcut. Cave behind ash trees (1880,150) loot once: ember iron x2 + potion. Elite dancer at cave mouth hp x6 (360, hp_mult survives reset/respawn). 3 lore tablets (anchor/toll/cave hint). Shortcut doors (950,720)<->(1900,720): locked from west, opened from far/east side, then both ways; state in narrative lore_flags (saved). Tests: audit_v02_valley failures=0 (reachability walk hub->lore/cave/shortcut/boss, no traps), smoke failures=0. Needs phone: landmark visibility from hub, path readability.
## V06 sound + B01/B02 story bosses (2027-01-01)
V06: verified explore/ambience loops all 9 regions + boss loop on disk; fixed silent "heavy" sfx (alias heavy_strike); added original procedural footstep (generated noise crunch, 0.34s cadence while moving, silent still/dead). Boss phase music = shared mus_boss + regional intro/defeat stings; per-boss music still open. Owner listen still needed.
B01: bosses.md re-verified vs code (18 lairs), stale quench/bow/dive/bot-time claims corrected.
B02 nassaj/ghawwas: quench now breaks RA/RB/RC story-boss shields + stagger (was Bridge Keeper only); nassaj 4th attack delayed thread snare P2+ (1.1s locked circle, slow+poison, punish opening); ghawwas dive target locked at telegraph + ground decal (dodgeable). Tests: audit_v06 failures=0 (fail-before confirmed), audit_b02 failures=0, smoke failures=0. Valley screenshot team-only inspected. Needs phone: footstep volume, snare/dive feel, boss timing.
## B02 marid/seventh (2027-01-01)
Marid unique delayed mirage fist P2+ (1.2s locked circle, shade-safe, +thirst, 1.3s opening). Seventh delayed decree P2+ (1.4s locked void circle, meter steal, 1.4s opening). Banna slam/hands-stuck and katib channel/desk already meet delayed+opening bar; quench covers all story bosses. Tests audit_b02 + smoke failures=0. Needs phone: boss feel/timing, per-boss music.
## V03 valley life (2027-01-01)
3 named valley people: وَهَج (jinn apprentice, landmark), سُهَيْلَة (incense gatherer, ash trees), عَتِيق (old toll-keeper, bridge approach). Daily places by day_time: work grey dawn/dusk, social at ember brazier (1550,600) in ember dusk 17-19, home deep dusk; sprites/labels move via _fr_update_schedules override. 2 فصحى lines each before/after حارس الجسر falls (rotated by visits, lw_npc_memory), ask-about-bridge action, never a gate. Arabic sub-review fixes applied (grammar/vocalization, no promised item). Tests: audit_v03_valley failures=0, smoke failures=0 (social spots moved north of brazier so عتيق no longer shadows ash-pile interact). Needs phone: schedule feel, sprite tint vs town NPC reuse.
## W03 map fog/secrets/pins (2027-01-01, local only — no push per Lucas)
Fog 36x24 full map + 18x12 minimap, reveal ~700px throttled 0.5s, map_revealed/map_pins saved (additive), old saves seed from visited_regions+lit shrines. POI gating: towns/landmarks/unlit shrines only when revealed; lit shrines + quest always visible. Claimed secrets gold star (mx+mx2), unclaimed never hinted. Player pins tap full map max5 FIFO, tap pin removes, 3 colours cycle, minimap echo, legend سرّ وُجد/علاماتك. Tests audit_w03 failures=0 (18 checks), smoke failures=0. Needs phone: pin tap size/feel, fog look.

## N02/N03/N04 story (local, no push)
- N02 Whisperer: 18 Arabic lines, triggers shards/boss order/deaths/mercy/helped/listened/class/NG+, once per id in memory.whisper_heard, 20s tick, gates nothing.
- N03 reactions: NPC line by bosses/mercy/N04 choices, shown in valley dialogue.
- N04 valley وهج teach/refuse cold iron; forest نَسّاجة الغابة return/trade memory thread. Rewards, helped recorded, visible reaction.
- Tests: audit_n02_n04 failures=0 (15 PASS). Smoke failures=1 (fr2 12 global events — parallel team tree, not story files).

## W02 regions + W04 events (2027-01-01, local only — no push per Lucas)
W02 valley standard applied to forest/marsh/desert/heights/ruins (W02_REGIONS in services_ui.gd): entrance landmark, side path, hidden cave+elite (hp x5), 3 Arabic lore, far-side shortcut, region mechanic — forest light brazier (darkness now keyed forest/nebula+legacy rect, lit brazier alpha x0.6), marsh reed boat both ways, desert route well (thirst reset +25hp), heights wind-ledge lift, ruins covenant-rods puzzle (3 touches, tide ink+storm ore). Flags in narrative lore_flags, never a gate. Outer bands/throne/waste not yet valley-standard (gap).
W04: existing 12 events already one-at-a-time (fr_event guard) incl ambush/wounded traveller; added 13th rare_beast وحش نادر (hunt elite / track / spare, reward row, cooldown 2400). Smoke/v24 event-count checks extended 12->13.
Tests: audit_w02_w04 failures=0 (68 PASS), audit_p1_3 failures=0, smoke failures=0. Needs phone: landmark visibility, boat/wind feel, rare beast balance.

## R06 saves hardening (2027-01-01, local only — no push per Lucas)
Forced close: load recovers save.json.old (crash between renames), partial .tmp ignored, corrupt main -> backup/backup2. Low storage: atomic write verifies error+length before rename (partial tmp deleted, previous save untouched), save failure HUD warning, settings now same atomic path. Update migration: v1 minimal/unknown fields load with defaults and rewrite at v11; future v99 never overwritten, bytes preserved + archived save_future_v99.json.
Tests: audit_r06_saves_test 15 PASS failures=0, audit_save_v11 failures=0, smoke failures=0 (isolated HOME). Needs phone: real forced-kill/low-storage on device.

## N04/N05/N06 story complete (2027-01-01, local, no push)
- N04: 3-step side stories all 7 core regions (valley وهج, forest weaver, marsh diver bell, desert two clans well, heights wounded foe, ruins last wall, throne scribe erase-deed). Step1 hear, step2 choice + visible result prop in world (dim if refused/traded), step3 callback + reward. Legacy valley/forest flags migrate to step3.
- N05: journal «حكايتي» chronicle tab default — ما حدث (boss order/class/deaths/mercy/helped) + ما تغيّر (N04 outcomes, title/cycle/reseal); no objectives/markers on story tab; untrack toggle; no auto-track next quest.
- N06: ending scenes from choices — snapshot before NG+ clear, 4 paged panels (road/hand/people/choice) for fallen/steadfast/resealed, skippable.
- Tests: audit_n04_n06 95 PASS failures=0, audit_n02_n04 failures=0, smoke failures=0. Fixed concurrent core_util saw type parse error.
- Needs Lucas: new Arabic approval (plan Phase 7 ASK), phone feel.
- Audit fixes: N04 result props refresh on load/new-game, prompt priority, leave-and-return callback gate, throne erase removes helped deed + mercy toward 0, mercy rep on choices, generic N03/N06 story lines. audit_n04_n06 failures=0, smoke 716 PASS.
- R07: credits/licenses screen «الاعتمادات والرخص» from title (bottom-right) + pause (beside help); scrollable panel with TYPHON/Lucas credits + NOTICE.txt + LICENSE.txt + OFL-1.1 full text + Godot Engine license text; Back closes credits first. audit_r07_credits 16 PASS failures=0, smoke failures=0. Local only, no push until final game.

## A04 cutscenes (2027-01-01, local only — no push per Lucas)
Opening intro already skippable (تخطي button + Back). Added one skippable 2-page panel per Seal Shard (6: bridge/darkness/marsh/desert/heights/covenant, Arabic lore + x/6 progress + throne note), queued behind service/boss panels, once per shard id, loaded shards never replay, new-game/NG+ reset, gates nothing. Endings (fallen/steadfast/resealed) now have explicit «تخطي »» beside التالي (close/Back also skip).
Tests: audit_a04_cutscenes 37 PASS failures=0, smoke failures=0. Pre-existing parallel-tree SCRIPT ERROR in _apply_language (core_util) noted, not A04. Needs phone: panel timing after boss kill.

- R02 English toggle: settings language ar(default)/en, core title/pause/settings/help strings, saved; audit_r02_language 7 PASS, smoke failures=0. Story/world text still Arabic. Local only, no push.

## R05 performance (2027-01-01, local only — no push per Lucas)
Profile (perf_profile, headless CPU sim, desktop — not phone): before hub avg 4.737/p95 6.853/max 58.7ms, mob30 6.909/10.844/42.8, boss 5.385/7.318/30.9. Hottest ticks _vfq 0.376, _cf 0.297, _sf 0.140, _map 0.127 ms/frame.
Fixes: _tex v01/v02->v04 resolve-cache + _res_exists memo (was up to 2 ResourceLoader.exists per _sync_monster per active mob per frame); _vfq/_h04 rings/_cf telegraphs iterate fr_active_monsters (1100px) not all 401; _sf town-NPC idle loop gated to 900ms phase + pet frame cached; _map minimap fog/pins rebuilt only on revealed/pins/scale/visibility change (pin nodes were freed+recreated every frame); chunk spawn-queue budget 96->40/frame.
After (2 runs): hub avg 3.51-3.61/p95 4.66-4.72, mob30 avg 5.13-6.23/p95 6.73-11.45 (noisy, parallel teams), boss avg 3.81-3.89/p95 5.11-5.15/max 13.4-17.6. Ticks _vfq 0.181, _cf 0.070, _sf 0.003, _map 0.020.
Tests: smoke failures=0, audit_w03_map/audit_h04/audit_k03_k08 failures=0. Still needs phone: real 30/60 FPS, thermals, chunk-cross pop-in at budget 40.

## F4 gathering grind (2027-01-01, v2.6 plan)
Node XP in NODE_TYPES scaled by region band (valley 20, forest 60-80, marsh 140, desert 220, outer 280-320, heights/ruins 450-650, void 850, waste ash 950; ice crystal 850 = carving's best node, no later carving node exists). Was ~105 nodes/level at Lv59 (18890/180). Now best node per gathering skill at Lv59: mining 19.9, woodcutting 22.2, carving 22.2 — inside 15-25. balance_sim_test asserts from real NODE_TYPES data; smoke level-up check made level-relative (old check assumed pre-F4 mining XP). Tests: balance_sim failures=0, smoke failures=0, audit_p2_5 failures=0.

## F3 lair names banner (2027-01-01)
- World door label (cut at screen edge) replaced by clamped HUD banner under top HUD, shown within 560px of lair door, hidden far/paused/service/map.
- Map lair pin labels clamped inside map inner rect.
- Test audit_f3_lair_banner_test: 1280x720, 1600x900, 2400x1080 rendered banner inside viewport+safe, failures=0; smoke failures=0. Screenshots shots-f3/ before/after inspected team-only.

## L3 light / dusk visibility (2027-01-01, v2.6 plan)
Audit: H04 rings existed but tint cap 0.34 was majority state (30s/hour clock, start alpha 0.292), bosses/wardens unringed, no per-region proof. Fix: dusk curve lightened ~38% (deepest 0.34->0.21, grey dawn 0.16->0.10, start ~0.18), region fog targets lowered (marsh 0.22->0.15, forest 0.20->0.14, hub/valley 0.08->0.05), rings width 3->4 alpha 0.75/0.85->0.95 + dark under-ring, boss/warden ground rings (bridge/tower/ra/rb/rc/fr_wardens, r68). Test audit_l3_light: tint curve + enemy ring visible at deepest dusk in all 16 regions + boss/warden rings, failures=0. Screenshots team-only shots-l3/before/hub.png (alpha 0.34) vs after. Needs phone: dusk readability verdict.
## L1 HUD size (2027-01-01)
- Key HUD text enlarged for 6-inch phone (2400x1080): HP 27, goal/status/prompt/boss 24-26, meter 20, hotbar/button labels 17-19 design px.
- Stats/materials/seals/name off HUD card; materials line added to hero screen. Card slim 542x104, HP+meter only.
- Goal banner 24px, fades to 45% after 5s unchanged.
- Tests: audit_l1_hud_test failures=0, audit_h03_test failures=0; smoke L1 checks updated (dusk alpha failure is L3 light change, not L1).
- Screenshots team-only shots-l1/before-phone.jpg, after-phone.jpg (1200x540 from 2400x1080).

## C1/V1/V3/V4/V5 (2027-01-02, improvement plan Stage 1-2)
- C1: boss card 2.2s already intended/fixed in audit_fix_remaining (visible 1.1s, hidden after 2.2s); verified, no change needed.
- V1: key HUD text 27 design px (~12sp 6-inch): HP/meter/status/prompt/boss/goal/blessing; goal backing solid alpha 0.96 gold border, panel no longer fades (label fades to 0.5 after 5s); card 128 tall, tracker below it.
- V3: actor ground rings width 5, dark under-ring 9/0.65, new soft contact shadow ellipse under hero/enemies/bosses.
- V4: blessing line «المنطقة المباركة اليوم: X», hub + full map only, never combat/boss bar; pill widened for 27px.
- V5: hazard pools tiled v05 variants (was stretched flat rect); mx landmarks v04 + routing; almarid/qabid underlay/rim/grade. Doc docs/v5-art-sweep.md, sheets shots-v5/ team-only.
- Tests: audit_l1_hud (V1/V4 floors raised), audit_l3_light (ring width/shadow), audit_fix_remaining, audit_overlap, smoke.

## G4 warden arena rules (2027-01-02, improvement plan Stage 4)
- Audit: wardens already had BM zone patterns + once-per-phase signatures + weakness objects, but shared movement/melee/projectile AI. Added ONE persistent arena rule per warden (`_g4_warden_tick` in towns_dungeons_tower.gd, hinted once per fight ar+en, visible ground polygon, dodge avoids slow, pauses in stagger punish window, cleared on death/retreat/reset):
  - nebula ظلمة السديم: moving starlight disc r140 safe ground, darkness slows outside, lit mirrors are safe pools, 2s grace.
  - salt قشرة الملح: crust builds 4.0/3.7/3.4s by phase, slows, dodge cracks it, 1.5s first-cycle grace, capped gauge.
  - reed فيضان القصب: flooded columns, one dry safe column ping-pongs adjacent every 4s, water slows (no damage).
  - anvil حرارة المسبك: heat builds 10s within 180px, cools 3x outside, full = mitigated burn + 90px eject; hit-and-run.
  - canyon أثر الحبر: ink trail r26, aged (>2.5s) crossing slows, consumed on cross, 2.5s ICD, 12s expiry.
  - balcony جاذبية الشرفة: 30px/s north pull, shelter only by intact (unlit) cold seats r90, 2s grace.
  - drowned مدّ القاضي: tide line sine amplitude 125px, below-line water slows, safe ground migrates.
  - waste_deep جذور متكاثرة: root patches r68 ellipse grow at hero every 5s (first 2.5s), cap 5 then wither-clear with breather, standing in patch slows.
- 8 design subs (one per warden) validated/tuned numbers; incorporated grace/caps/ellipse/shelter-tradeoff/eject fixes.
- Test audit_g4_wardens_test: all 8 rules deterministic, failures=0. Known gaps: slow is shared x0.55 (ra_hero_slow), reed mud-zone stacking in west columns, no phone feel verdict.
