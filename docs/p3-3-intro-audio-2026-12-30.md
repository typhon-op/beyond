# P3-3 Intro + Audio Check Sheet (2026-12-30)

## Intro

- Re-rendered from 2048x1152 sources at **1280x720, 24fps, 41.0s** (was 640x360). Theora q4 master 17.7MB -> ship transcode hqdn3d + Theora q1 = **4,399,943 B** `game/assets/video/intro.ogv` (+~2.0MB vs old 2.4MB, budgeted).
- Audio: **stereo Vorbis 96k** (was mono 64k), approved raw voice files unprocessed (no pitch/formant/tempo — Lucas-approved shards voice), throne music at 0.13 under voice, limiter 0.89. Measured mean -24.7dB, max -3.7dB, no clipping.
- Arabic subtitles: in-game `INTRO_SUBS` 9 lines synced to scene windows (0/9.5/12.9/15.1/18.2/20.6/23.3/26.1/29.8s), 34px, outline 10, centered; shards story, no player mention. Layout test covers intro bg at 20:9 expand.
- TYPHON logo/fire untouched. Frames inspected at 5s (seal shatter) and 27s (Seventh King): sharp, letterbox intact, shard glow/embers scaled.
- Rebuild: `tools/make_intro_cinematic.py` now 1280x720 scaled effects; then transcode step above.

## Mix (measured, all 78 tracks)

- Buses: Master (settings 0.9 = -0.9dB), Music 0.8 (-1.9dB), SFX/UI 0.9 (-0.9dB), Ambience 0.8 (-1.9dB); crossfades 1.5s, ambience duck on events, 12-voice SFX pool.
- **Clipping: 0 samples >=0.999 in all 78 tracks**, before and after. Peaks: music -5.1..-2.1dB, ambience -7.2..-2.2dB, SFX -9.0..-3.7dB.
- Normalization: music loops to RMS -17dB (peak-capped; boss/desert/hub/valley land -18.1..-19.9 due crest), ambience to RMS -22dB (ruins -25.4 peak-capped), i.e. ambience ~5dB under music. Before: music spread 6.5dB, ambience spread 9.6dB.
- Loop seams: mus_hub clicked (seam 0.349, head -11.2 vs tail -27.4dB) -> circular-crossfade repair, seam now 0.0074, loop 29.5s. Boss/desert/throne/valley seams repaired to <=0.0073 (30s loops). All 19 loops seam <=0.0222. Loop flag set in code (`loop=true` on stream) for music+ambience.
- Quiet SFX boosted: ui_click +3dB, tome_saved +5dB, tome_empty +3dB. Cast/nova/blips left (low peak but hot RMS -13.8..-16.2).
- Boss cues: 7 region intro + 7 defeat + generic intro measured above, peaks -3.7/-4.1dB consistent. Event cues reuse board/coin/shard/shrine SFX, all in table. `boss_roar.ogg` absent by design: code falls back to shard_pickup.
- Backups: `backups/p3-3-intro-audio-20261230/` (old intro.ogv, renderer, pre-fix audio).
- Honest limit: levels measured numerically; phone-speaker/headphone listen still required at device gate (emulator is final step per Lucas).

## Per-track levels (final)

| Track | Bus | Dur s | Peak dB | RMS dB | Seam |
|---|---|---|---|---|---|
| amb_desert_loop.ogg | Ambience | 24.0 | -5.78 | -21.87 | 0.0143 |
| amb_forest_loop.ogg | Ambience | 24.0 | -5.74 | -22.08 | 0.0182 |
| amb_heights_loop.ogg | Ambience | 24.0 | -5.96 | -21.72 | 0.0222 |
| amb_hub_loop.ogg | Ambience | 24.0 | -2.21 | -21.99 | 0.0054 |
| amb_marsh_loop.ogg | Ambience | 24.0 | -6.64 | -22.03 | 0.0047 |
| amb_ruins_loop.ogg | Ambience | 24.0 | -2.48 | -25.39 | 0.0035 |
| amb_throne_loop.ogg | Ambience | 24.0 | -7.23 | -22.1 | 0.0055 |
| amb_valley_loop.ogg | Ambience | 24.0 | -4.3 | -21.78 | 0.0122 |
| amb_waste_loop.ogg | Ambience | 24.0 | -6.45 | -21.82 | 0.0158 |
| mus_boss_loop.ogg | Music | 30.0 | -2.59 | -19.92 | 0.006 |
| mus_desert_loop.ogg | Music | 30.0 | -2.21 | -19.16 | 0.0037 |
| mus_forest_loop.ogg | Music | 32.0 | -5.09 | -17.0 | 0.0161 |
| mus_heights_loop.ogg | Music | 32.0 | -2.3 | -16.76 | 0.0069 |
| mus_hub_loop.ogg | Music | 29.5 | -2.9 | -18.87 | 0.0074 |
| mus_marsh_loop.ogg | Music | 32.0 | -3.82 | -16.98 | 0.0159 |
| mus_ruins_loop.ogg | Music | 32.0 | -2.33 | -17.16 | 0.0044 |
| mus_throne_loop.ogg | Music | 30.0 | -2.31 | -18.18 | 0.0073 |
| mus_valley_loop.ogg | Music | 30.0 | -2.13 | -18.89 | 0.0001 |
| mus_waste_loop.ogg | Music | 32.0 | -3.74 | -17.0 | 0.014 |
| sfx_bank_deposit.wav | SFX | 0.9 | -4.42 | -18.65 | 0.0 |
| sfx_bank_withdraw.wav | SFX | 0.9 | -4.73 | -21.23 | 0.0002 |
| sfx_board_accept.wav | SFX | 0.8 | -4.42 | -20.39 | 0.0051 |
| sfx_board_complete.wav | SFX | 1.2 | -4.22 | -17.74 | 0.0 |
| sfx_board_open.wav | SFX | 0.6 | -5.51 | -22.13 | 0.0 |
| sfx_boss_defeat_desert.wav | SFX | 2.6 | -4.12 | -17.95 | 0.0086 |
| sfx_boss_defeat_forest.wav | SFX | 2.6 | -4.12 | -18.01 | 0.0086 |
| sfx_boss_defeat_heights.wav | SFX | 2.6 | -4.12 | -18.15 | 0.017 |
| sfx_boss_defeat_marsh.wav | SFX | 2.6 | -4.12 | -18.81 | 0.0094 |
| sfx_boss_defeat_ruins.wav | SFX | 2.6 | -4.12 | -17.86 | 0.0177 |
| sfx_boss_defeat_throne.wav | SFX | 2.6 | -4.12 | -18.05 | 0.0005 |
| sfx_boss_defeat_waste.wav | SFX | 2.6 | -4.12 | -16.89 | 0.0217 |
| sfx_boss_intro.wav | SFX | 2.6 | -3.73 | -20.05 | 0.0051 |
| sfx_boss_intro_desert.wav | SFX | 2.8 | -3.73 | -20.7 | 0.0021 |
| sfx_boss_intro_forest.wav | SFX | 2.8 | -3.73 | -20.28 | 0.0022 |
| sfx_boss_intro_heights.wav | SFX | 2.8 | -3.73 | -20.4 | 0.0031 |
| sfx_boss_intro_marsh.wav | SFX | 2.8 | -3.73 | -20.33 | 0.0042 |
| sfx_boss_intro_ruins.wav | SFX | 2.8 | -3.73 | -22.58 | 0.0027 |
| sfx_boss_intro_throne.wav | SFX | 2.8 | -3.73 | -22.05 | 0.0007 |
| sfx_boss_intro_waste.wav | SFX | 2.8 | -3.73 | -22.37 | 0.0022 |
| sfx_cast_ash.wav | SFX | 0.28 | -8.07 | -15.83 | 0.0 |
| sfx_cast_ember.wav | SFX | 0.28 | -8.08 | -15.83 | 0.0 |
| sfx_cast_frost.wav | SFX | 0.28 | -8.06 | -15.83 | 0.0 |
| sfx_cast_heat.wav | SFX | 0.28 | -8.07 | -15.83 | 0.0 |
| sfx_cast_lightning.wav | SFX | 0.28 | -8.07 | -15.83 | 0.0 |
| sfx_cast_poison.wav | SFX | 0.28 | -8.08 | -15.83 | 0.0 |
| sfx_cast_shadow.wav | SFX | 0.28 | -8.09 | -15.83 | 0.0 |
| sfx_cast_void.wav | SFX | 0.28 | -8.1 | -15.83 | 0.0 |
| sfx_chop.wav | SFX | 0.25 | -4.02 | -18.59 | 0.0 |
| sfx_craft.wav | SFX | 0.7 | -4.02 | -22.62 | 0.0 |
| sfx_dodge.wav | SFX | 0.32 | -4.95 | -19.27 | 0.0 |
| sfx_fishing_cast.wav | SFX | 0.9 | -4.73 | -21.0 | 0.0 |
| sfx_fishing_catch.wav | SFX | 1.1 | -4.22 | -19.3 | 0.0 |
| sfx_fishing_splash.wav | SFX | 0.7 | -4.42 | -20.9 | 0.0018 |
| sfx_heavy_strike.wav | SFX | 1.0 | -4.02 | -20.94 | 0.0 |
| sfx_hit.wav | SFX | 0.22 | -4.02 | -22.98 | 0.0 |
| sfx_merchant_coin.wav | SFX | 0.7 | -4.42 | -19.38 | 0.0 |
| sfx_meter_full.wav | SFX | 0.9 | -4.42 | -17.69 | 0.0 |
| sfx_mine.wav | SFX | 0.4 | -4.02 | -21.67 | 0.0 |
| sfx_monster_death.wav | SFX | 0.85 | -4.02 | -20.71 | 0.0 |
| sfx_nova_ash.wav | SFX | 0.55 | -7.13 | -16.2 | 0.0 |
| sfx_nova_ember.wav | SFX | 0.55 | -7.14 | -16.2 | 0.0 |
| sfx_nova_frost.wav | SFX | 0.55 | -7.12 | -16.2 | 0.0 |
| sfx_nova_heat.wav | SFX | 0.55 | -7.13 | -16.2 | 0.0 |
| sfx_nova_lightning.wav | SFX | 0.55 | -7.13 | -16.2 | 0.0 |
| sfx_nova_poison.wav | SFX | 0.55 | -7.13 | -16.2 | 0.0 |
| sfx_nova_shadow.wav | SFX | 0.55 | -7.14 | -16.2 | 0.0 |
| sfx_nova_void.wav | SFX | 0.55 | -7.15 | -16.2 | 0.0 |
| sfx_npc_blip_bright.wav | SFX | 0.11 | -8.2 | -14.7 | 0.0 |
| sfx_npc_blip_low.wav | SFX | 0.14 | -7.45 | -13.83 | 0.0 |
| sfx_npc_blip_soft.wav | SFX | 0.16 | -9.03 | -15.37 | 0.0 |
| sfx_pickup.wav | SFX | 0.35 | -4.95 | -17.18 | 0.0 |
| sfx_region_title.wav | SFX | 1.8 | -4.53 | -19.44 | 0.0 |
| sfx_shard_pickup.wav | SFX | 2.0 | -3.93 | -19.19 | 0.0023 |
| sfx_shrine_rest.wav | SFX | 2.2 | -4.73 | -20.85 | 0.0 |
| sfx_swing.wav | SFX | 0.28 | -4.02 | -17.9 | 0.0 |
| sfx_tome_empty.wav | SFX | 0.15 | -6.47 | -14.17 | 0.0 |
| sfx_tome_saved.wav | SFX | 0.35 | -5.94 | -13.75 | 0.0 |
| sfx_ui_click.wav | UI | 0.08 | -4.49 | -20.02 | 0.0 |
- Smoke after P3-3: **703 PASS, failures=0** (intro play/subtitle/skip/replay checks PASS, isolated HOME).
