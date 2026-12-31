# Alpha QA Audit — Beyond the Veil (1h push)
Date: 2026-12-29. QA team, no code edits made.
Snapshot: APK on disk v0.5.0 code5 (36,920,361 B, sha256 3888c673…26c17, arm64, minSdk24/target36, zero permissions);
code already ahead (export preset 0.6.0/code6, Region B merged, SAVE_VERSION 5) — integration teams editing concurrently, re-audit final build.

## Evidence
- Smoke tests on current code: **164/164 PASS, failures=0, exit 0** (incl. RA/RB bosses, weaknesses, shards, save v4/v5, migration).
- Headless run 180 frames: exit 0, no errors. Test-exit warnings: 20 ObjectDB leaks + 10 resources in use (test harness only, monitor).
- Expected JSON parse error in corrupt-save test only.
- No TODO/FIXME/placeholder/«قيد التطوير» in scripts. All 45 literal res:// refs exist.
- Assets: 970 sprites (4.0 MB), 120 audio files (13 MB) — many unused; APK bloat risk.

## VERDICT: FAIL for final/99% bar (alpha content incomplete). PASS as alpha candidate for hub+valley+RA+RB.
### Critical blockers
1. **Region C + endgame absent from code**: no أطلال المدينة الغارقة/كاتب العهد, عرش الحِجاب/الملك السابع, Tree choice, أرض البوار, Rebirth. Only 5 shards obtainable; game cannot be finished.
2. **APK stale vs code**: shipped APK v0.5.0 lacks Region B; no Soufiane MyAndroid screenshots/kill-relaunch proof for v0.5.0 or v0.6.0. G1/G2 evidence missing.
3. **Debug-signed, arm64-only**: release signing + version 1.0.0 pending (Ilyas/Lucas); no armeabi-v7a/x86_64.
4. **Save robustness gaps**: `WEAPONS[progression.equipped_weapon]` (main.gd:758,778) crashes on unknown/corrupt equipped id; `from_dict` doesn't clamp hero_hp (≤0 load), negative inventory/XP, unknown items, or player_pos (clamped only in movement tick). Backup restore covers corrupt JSON, not valid-but-wrong values.
5. **Death respawn ignores RA/RB shrines**: `_die()` respawns hub/valley only despite last_shrine forest/marsh/desert/heights — long walk back, boss-loop frustration (not soft-lock).

### Major
6. Balance unplaytested on device: estimates OK (Lv10 sword ~19/hit vs حارس الجسر 650+80 shield ≈ 25–35s with weakness windows; late elites 900–1500 HP ≈ 15–25s; monster dmg mitigated 50/(50+def) halves late-game), but meter fill (~13 hits), boss add pressure, potion economy, XP pacing to Lv30–50 need human playtest. Skill cap 60 not enforced in `skill_level()` (levels past 60 possible; perk table ends 60).
7. Performance unproven on phone: monolithic main.gd 3,790 lines/183 funcs, per-frame loops over all monsters/nodes/projectiles/floaters across 3600×3600 world, no chunking/culling evidence; 60 FPS target unverified. Minimap boss dot math wrong for expanded world (main.gd:2512).
8. Audio: region music/ambience for RA/RB wired per RB claim — verify on device; ruins/throne/waste audio exists but regions don't. WAV SFX in APK (41 files) vs OGG — size.
9. Animation: move frames transform-derived (bob/lean), boss single-direction; polish gap vs 99% bar.
10. themed_icon mipmap warning in aapt dump (missing res path) — fix before release.

### Minor
- ObjectDB/resource leaks at test exit; investigate before alpha sign-off.
- Duplicate/unused sprites inflate APK; atlas/pack per CoA study lesson.
- Board/perk effects: verify every perk stat-wired (VS audit noted data-only perks).

## Save/soft-lock checks (code-inspected)
Good: versioned atomic tmp+rename, backup on overwrite, corrupt-main→backup restore, autosave 30s+events, Progression/Narrative separation, old-save migration defaults, death ash-pile recovery, boss reset on death/load, world clamp, duplicate-shard protection claimed+tested.
Risks: blocker 4 above; ash pile in boss arena/hazard may be unrecoverable until echo/reset (dinars only, not soft-lock); bait/water consumables for boss weaknesses must never be sole-source (verify repeatable acquisition — fish/dinars/well refill).

## Gate to flip PASS
Region C+endgame integrated → final APK rebuilt → Soufiane MyAndroid full pass (title/all regions/bosses/settings/kill-relaunch) → Hajar re-audit → release signing. Fix blockers 4,5,10 in same pass.
