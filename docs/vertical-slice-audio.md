# Vertical Slice Audio — Nour + Yassine
All sounds original, synthesized in Python (numpy/scipy), no samples. Generator: `tools/generate_vs_audio.py` (deterministic seed, re-runnable).
Path: `game/assets/audio/`. 44.1 kHz; SFX 16-bit WAV mono; music stereo OGG Vorbis q5. Peaks normalized as listed; durations ffprobe-verified 2026-12-29.

## Music
| File | Dur | Use |
|---|---|---|
| mus_boss_loop.ogg | 32.0s | Boss tension loop: frame-drum drive (120 BPM eighths, dum/tek), oud ostinato in D hijaz, D2/A1 drone, dissonant Eb ney pad, sparse ney phrases, heartbeat sub in drum breaks. Seamless wrap-add loop, seam jump 0.0016, peak 0.78, RMS 0.108. Music bus; set loop=true; crossfade 1.0s in from region music on boss aggro, duck ambience −6 dB during fight. |

## Boss / progression stings (SFX bus unless noted)
| File | Dur | Peak | Use |
|---|---|---|---|
| sfx_boss_intro.wav | 2.60s | 0.92 | Boss intro: boom + 3 drum hits + D/Eb ney cluster + low bell + riser. Play once on arena entry, before/at boss name card. |
| sfx_shard_pickup.wav | 2.00s | 0.90 | Seal Shard pickup fanfare: rising oud arpeggio D-A-D-A-D + bells + ney. Duck music −4 dB while playing. |
| sfx_shrine_rest.wav | 2.20s | 0.82 | Flame Shrine rest: warm bells + ney + soft wind. UI/SFX bus. |
| sfx_region_title.wav | 1.80s | 0.84 | Region title card sting: drum + ney phrase + bell. Play with title fade-in, not on every boundary cross (cooldown per region visit). |

## Bank / Board of Whispers (UI bus)
| File | Dur | Peak | Use |
|---|---|---|---|
| sfx_bank_deposit.wav | 0.90s | 0.85 | Coins into chest + lid thud |
| sfx_bank_withdraw.wav | 0.90s | 0.82 | Lid creak + coins out |
| sfx_board_open.wav | 0.60s | 0.75 | Parchment swish + pin tap (open board) |
| sfx_board_accept.wav | 0.80s | 0.85 | Stamp thud + confirm plucks (accept bounty) |
| sfx_board_complete.wav | 1.20s | 0.87 | Bounty complete mini-fanfare + coins |

## Fishing / merchant / NPC
| File | Dur | Peak | Use |
|---|---|---|---|
| sfx_fishing_cast.wav | 0.90s | 0.82 | Cast whoosh + plop |
| sfx_fishing_splash.wav | 0.70s | 0.85 | Bite/struggle splash (pitch-randomize ±8% on repeats) |
| sfx_fishing_catch.wav | 1.10s | 0.87 | Catch splash + happy pluck arpeggio |
| sfx_merchant_coin.wav | 0.70s | 0.85 | Merchant buy/sell coin cascade |
| sfx_npc_blip_low.wav | 0.14s | 0.60 | Dialogue blip, elder voice (رَاسِف) — repeat per ~2 chars, pitch ±10%, max ~12/s |
| sfx_npc_blip_bright.wav | 0.11s | 0.55 | Dialogue blip, trader voice (شُعَاع) |
| sfx_npc_blip_soft.wav | 0.16s | 0.50 | Dialogue blip, soft voice (بَرْبُور / default) |

## Integration notes (Amine)
- Buses unchanged from cycle1-audio.md: SFX −2 dB, UI −6 dB, Ambience −10 dB, Music −8 dB.
- Boss flow: region music → (aggro) sfx_boss_intro + crossfade to mus_boss_loop (loop=true) → (death) stop loop, sfx_shard_pickup on shard claim → crossfade back to region music.
- NPC blips on UI bus at low volume; stop blips when dialogue advances/closes.
- New files have no `.import` yet — Godot will generate on next import; OGG loop flag must be set on mus_boss_loop stream (loop=true, loop_begin=0).
