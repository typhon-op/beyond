# Stability Report — Beyond the Veil (Stability Team, 20 agents)
Date: 2026-12-29. Audit only, no code edits. Evidence: main.gd 7,387 lines, progression 339, world 9000×5400, 524 sprites / 78 audio files, game 34MB, APK ~36MB, tests 301/301 (phase2).

## Verdict
Stable for release candidate; top risks are performance scaling (map expansion 2) and long-session memory, not correctness. Save system is strong.

## Ranked fixes (exact)
1. **CRITICAL for map-expansion-2: chunk manager cost.** `_mx_chunk_manager()` every 0.25s iterates ALL chunks + ALL nodes + ALL prop_sprites with distance_to (sqrt). At 18000×10800 chunks ~4×, nodes/props ~2-3× → hitch every 250ms. Fix: only re-evaluate when hero crosses chunk boundary; use distance_squared_to; spatial hash for nodes/props; stagger node/prop cull over frames.
2. **HIGH: per-physics-frame full loops.** `_physics_process` loops all monsters (≥150, `_update_monster` each), all nodes (≥90 respawn), projectiles, floaters, patches; plus 7 subsystem `_ *_physics` calls each scanning zones/bosses. AI sleep >900px exists but still pays distance+dict access per monster per frame (60Hz). Fix: active-set (only monsters within 1100px in list, refreshed 4Hz), node respawn timer heap/1Hz tick, zone checks 10Hz not 60Hz.
3. **HIGH: `_apply_depth()` every frame** sets z_index for every prop+node sprite. Fix: set once at build (static), only hero/pet/mount/monsters dynamic.
4. **HIGH: texture/string churn.** Hero texture reassigned every physics frame via `_tex(path % ...)` string formatting + cache dict; HUD text updates frequent. Fix: cache facing/anim textures in vars, only assign on change; HUD update on value change.
5. **MEDIUM: chunk spawn hitch.** Entering new chunk instantiates up to ~64 tile sprites in one frame (512px chunk, 64px tiles) + texture loads via cache. Fix: budget 16 spawns/frame queue, preload region tile set at region entry.
6. **MEDIUM: memory / asset bloat.** 524 PNGs + 78 audio (13MB audio, mostly loops+SFX wav uncompressed). All SFX loaded at start (`sfx_streams`), textures cached forever (`texture_cache` never evicted). Long session + bigger map → RAM growth, low-end Android kill. Fix: evict texture cache by region, stream music (already ogg), convert long SFX wav→ogg, cap cache size.
7. **MEDIUM: save integrity — good, two holes.** Atomic tmp+rename, backup restore, clamping/sanitization, autosave + pause/close hooks: strong. Holes: (a) backup overwritten before tmp write succeeds — crash mid-save can corrupt both if old main already bad; write backup only after successful rename, keep 2 rotating backups. (b) No checksum/version-reject: future-version save loads into old build silently; add version check + checksum field. (c) Settings save not atomic.
8. **MEDIUM: soft-lock risks.** Waste gate clamp x=-2400 + tower arena clamp + collision resolve could trap hero if obstacle overlaps gate line; mount/tower restrictions; boss arena seal with death respawn nearest shrine (fixed). Fix: stuck detector (no movement 3s while input → nudge to last safe pos), escape-to-shrine button in pause (cost dinars).
9. **LOW: projectile/floater allocation.** New Sprite2D/Label per projectile/floater, queue_free churn in boss fights. Fix: object pools (32 projectiles, 24 floaters).
10. **LOW: monolith risk.** 7,387-line main.gd, dict-based entities, string keys — typo = runtime crash only. Fix: smoke tests already 301; add fuzz save test, boss-fight soak test (10 min simulated), low-end device profile gate in Hajar checklist.

## Already good (verified in code)
- Chunk culling 1400px radius, AI sleep 900px, node/prop visibility culling 1500/1700px
- Save atomic+backup+clamp+migration, autosave, pause/close save
- Export excludes previews; APK 36MB reasonable; zero permissions
- Death/boss reset/shrine respawn paths tested

## Gate recommendations
- Before map-expansion-2 ships: fixes 1-3 mandatory, frame-time budget <16ms on low-end profile, chunk-crossing hitch <50ms.
- Soufiane: 10-min continuous play + tower run + kill/relaunch on MyAndroid; report FPS feel + memory.
- Hajar: add soak + corrupt-save fuzz + stuck-escape test to final gate.
