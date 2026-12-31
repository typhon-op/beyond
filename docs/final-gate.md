# Final Gate Status — Beyond the Veil

## Current status (2026-12-30)
**FAIL for true final release.**

- Current tested build: **v2.1.9 / versionCode 219**. Lucas tested it on device on 2026-12-29 and judged that it looks like a prototype.
- Next planned build: **v2.2.0 / planned versionCode 220**. It has not been built yet.
- Governing sequence: `MASTER-FIX-PLAN.md` P0 → P1 → P2 → P3, with each phase exit gate passing before the next phase starts.
- Emulator testing is the final step after the final APK is built; findings from that test must be fixed and the fixed build re-verified.
- Keep the TYPHON company logo (Lucas, 2026-12-30), overriding the plan's P3-1 replacement suggestion.
- A 30 FPS / 60 FPS settings choice was ordered on 2026-12-30 and must be verified in the built game before it is claimed.
- Test counts alone do not pass this gate. Readability, first-hour fairness, touch feel, boss fun, phone performance, and Lucas's quality verdict are required evidence.

---

## Historical gate below — old candidate only
The report below describes the old `finalpush2` candidate (debug-signed; export preset then 1.1.0/code 120; 393 smoke checks). It is retained for provenance. It does **not** describe v2.1.9, does not describe the planned v2.2.0, and must not be quoted as the current gate evidence.

**Verdict: FAIL for final release. PASS as content-complete release candidate.**
Local audit only — no upload, no browser/MyAndroid test (per Lucas order).

## Evidence re-run
- Smoke tests: `SMOKE TEST DONE failures=0`, exit 0 (393 checks per progress log; benign ObjectDB leak warnings at exit).
- APK: `builds/beyond-the-veil-finalpush2-dev.apk`, 41,006,223 B, sha256 `f218d853…cfefd`, debug-signed, themed-icon fixed.
- World: `Rect2(-8400,-5400,18000,10800)` — map-expansion-2 complete (E/N/S/W, 8 wardens/dungeons, towns, shrines, secrets).
- Content: 7 kings + tower + endgame/Rebirth, staff/tome-fuel, enchant risk + guaranteed tower smith, pets/mounts/cosmetics, events 12 global, living world (schedules/rumors/reputation/memory), day/night, touch layout, graphics settings.
- Save v10: migration, corrupt sanitization, checksum, future-version reject, backup rotation, atomic settings (test-verified).
- Stability phase 0: boundary chunk manager, spawn queue, spatial culling, active monster set, static depth, texture cache cap, stuck escape.
- Premium in-build: title key art, panel/button trim, v02 hero/NPC/mobs/bosses/pets/mounts (320 v02 sprites), warden v03 idle (11 v03).
- No TODO/stand-in text found in scripts/data at that time.

## Exact blockers to final release
1. **Not release-signed / not final version:** finalpush2 is debug-signed; export preset still `1.1.0` code 120. Final needs release signing + final version bump + fresh source zip/handover.
2. **No device proof:** touch feel, performance/FPS, boss fun/TTK, presentation unproven on device/emulator. Browser/MyAndroid banned until final per Lucas — this gate cannot flip to PASS without that final proof (or Lucas playtest).
3. **Premium art incomplete vs ×1000/AAA bar:** v04 AI-painted sheets are concept tier, not sliced/animated/integrated; boss attack frames are v02 not v03; premium tiles/props/VFX/HUD sheets in `premium-pass/` are concepts, not in-build. In-game art is improved procedural, not premium-painted.
4. **Balance unplaytested:** boss TTK, tome fuel burn, economy, event income, warden difficulty are simulation/test-verified only.
5. **Performance unproven at full map scale:** chunk/culling logic test-verified headless; no frame-time/memory soak on phone; monolith main.gd 8,911 lines.

## Flip to PASS requires
Release-signed final APK + final version, Soufiane/device final pass (when Lucas lifts ban) or Lucas playtest verdict, boss-feel/balance confirmation, premium art integration decision (ship v02/v03 or slice v04), spot re-audit.

No content/code/save blockers remain.
