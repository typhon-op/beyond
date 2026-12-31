# P3-4 Performance — desktop profile, pooling, boot timing, APK shrink

Date: 2026-12-30. Scope: desktop/headless CPU profile + code fixes + export strip.
**No upload, no emulator** (emulator stays final step per Lucas). Device numbers
(cold start, p95 frame, thermal, memory on low/mid phone) still required for P3 gate.

## Harness

`game/tests/perf_profile.gd` (excluded from export via `tests/*`):

```bash
HOME=/tmp/btv-perf-home godot --headless --path game -s res://tests/perf_profile.gd
```

600 manual 60 Hz frames per scene (`_physics_process` + `_process` timed),
boot wall time + stage offsets, per-tick breakdown, pool counters, memory.
Headless = CPU sim only, **no GPU draw cost**; VM shared with other agents,
so treat absolute ms as upper-bound desktop, not phone prediction.

## Boot timing (instrumented)

`_vrisk_boot_begin/stage/finish` now record `boot_stage_ms` (stage start
offsets) and print `[perf] boot total_ms=… stages=…`.

Cleanest run: wall 9.5 s (engine start + scene load + boot), internal boot
5.23 s: settings/audio 0.09 s → **world build 3.42 s (65%)** → HUD 0.78 s →
final modules 0.93 s. Earlier loaded runs: internal 6.7–17.2 s, same proportions.
Budget cold start <8 s on mid-range phone: **unproven**; world build
(`_build_world` chain, 395 monsters / 305 nodes / 3,900–4,310 child nodes)
is the target. Boot nodes 3,900, objects ~25.9k, static mem ~188 MB,
texture cache 372 entries / 44.8 MB at title.

## Frame CPU (desktop headless, after fixes, cleanest run)

| Scene | avg | p50 | p95 | max | physics avg | process avg |
|---|---|---|---|---|---|---|
| Hub idle | 11.5 ms | 5.2 | 58.8 | 110.7 | — | — |
| 30-mob fight | 13.8 ms | 6.8 | 60.0 | 102.4 | 9.1 | 4.8 |
| Boss fight | 9.3 ms | 4.8 | 44.9 | 70.4 | — | — |

Before tick fixes (same harness): hub p50 8.2, 30-mob p50 11.7, boss p50 9.8.
p95 spike (~45–60 ms, ~5% frames) not isolated: chunk-manager force = 4.7 ms,
active-refresh 0.34, minimap 0.66, HUD 0.26 — none explains it; likely host
scheduling / first-use texture decode. Re-measure on idle VM + device.

## Hot ticks found & fixed

`_sync_boss_portrait()` is a dispatcher for 25 per-frame module ticks.
Measured individually (300 calls): **`_vfq_tick` 5.56 ms, `_hubfix_tick`
2.28 ms**, rest ≤0.34 ms.

- `_vfq_tick`: full prop scan + string checks + all 395 monsters every frame
  → cached NPC entry list, 1800 px distance cull for NPC/town/monster
  shadow+scale sync. **5.56 → 1.20 ms.**
- `_hubfix_tick`: full prop scan for شُعَاع, shadow recolor loop, hub-guard
  scan of all monsters every frame → cached entry, recolor once (new shadows
  spawn at final 0.38 alpha), guard scan only when hero can see hub.
  **2.28 → 0.016 ms.**

The plan's "drop the 7 boot UI-fix passes" is now 25 ticks; full collapse to
one HUD layout function remains P3-4/P3-5 work — not done here (risk).

## Pooling (projectiles + damage numbers)

- `_proj_sprite()` / `_release_proj_sprite()`: all 17 projectile spawn sites
  (16 `"poly":` + staff cast) and all 4 release sites (3 erase + clear) now
  reuse Sprite2D nodes (pool cap 128), same v01→v04 remap/scale/filter rules.
- `_floater()` reuses pooled Labels (cap 64); expiry releases instead of
  `queue_free()`.
- Profile evidence: 30-mob + boss fights created **35 nodes total, reused
  119** (peak 8 projectiles / 27 floaters). Previously every projectile and
  damage number allocated + freed a node.

## APK composition & shrink (v2.1.9-small = 54,597,532 B baseline)

| Bucket | Size |
|---|---|
| `libgodot_android.so` arm64 | 23.9 MB (43%, floor without custom template) |
| v04 textures | 7.74 MB |
| Audio loops (19 ogg) | 7.38 MB |
| Intro ogv | 2.40 MB |
| dex | 1.79 MB |
| Boot splash raw PNG + ctex | 1.46 + 0.27 MB |
| Shadowed v01/v02 textures | ~0.92 MB |
| Title key art (always hidden) | 0.67 MB |
| TYPHON logo anim (keep, Lucas) | 0.88 MB |

Applied:
1. **Export strip**: 595 shadowed v01/v02 sprites (v04 twin exists and
   `_tex`/`_sprite` remap always resolves to v04; v03 boss idle kept —
   directly requested) + `title_key_art.webp` added to `exclude_filter`.
   Source art untouched; only export shrinks.
2. **Title key art no longer loaded** at boot (live title hides it always):
   saves APK 0.67 MB + boot decode + texture-cache.
3. **Boot splash PNG quantized** 256-color: 1,456 → 677 KB
   (mean abs diff 1.04/255, original in `backups/p3-4-perf-20261230/`).

Measured in concurrent v2.2.0 export (`builds/beyond-the-veil-2.2.0.apk`,
61,183,468 B, SHA256 be8ef6c5…; class cache correct, no backups/tests leaked,
licenses present): strip verified — v01 ctex 517→168 files (−0.32 MB),
v02 −0.49 MB, title art absent (−0.67 MB), splash raw 1.49→0.69 MB.
Total P3-4 saving ≈ **2.3 MB**, plus P3-3 audio re-encode −1.59 MB.
APK still grew +6.59 MB vs 2.1.9 because P1-7 warden/mob v04 art added
+7.71 MB and 720p intro +1.96 MB — without the strip it would be ~63.5 MB.
Custom engine template decision still open for the 23.9 MB floor.

## Remaining for P3-4 gate

- Device report: cold start, hub/30-mob/boss frame p95, memory peak,
  20-min thermal, 60-min no-crash — low-end + mid-range phone.
- Collapse 25 boot/per-frame fix ticks into one HUD layout function.
- World-build boot cost (65% of boot) — lazy/deferred region build.
- Audio re-encode with listen-check; custom-template decision.
- Emulator test remains final step after final APK (Lucas order).
