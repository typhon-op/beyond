# Cycle 1 Audio — Nour (99% final bar)
All sounds original, synthesized in Python (numpy/scipy), no samples. 44.1 kHz, 16-bit WAV SFX (mono), stereo ambience loops WAV + OGG Vorbis q5.
Path: `game/assets/audio/`. Amine: use OGG for ambience in APK (smaller), WAV for SFX. Set loop=true on ambience streams in Godot (seamless, 2 s circular crossfade baked in; seam jump ≤0.004).

## SFX (peak-normalized −1 dBFS ≈0.89 unless noted)
| File | Dur | Use |
|---|---|---|
| sfx_swing.wav | 0.28s | hold-attack swing whoosh |
| sfx_hit.wav | 0.22s | melee hit connect (thump+crack+iron) |
| sfx_monster_death.wav | 0.85s | Jinn dissolve (descending smoky growl) |
| sfx_mine.wav | 0.40s | pickaxe on cold-iron rock |
| sfx_chop.wav | 0.25s | axe on ash wood |
| sfx_craft.wav | 0.70s | anvil hammer, smithing complete |
| sfx_pickup.wav | 0.35s | item pickup two-note pluck (peak 0.80) |
| sfx_ui_click.wav | 0.08s | UI tap (peak 0.60) |
| sfx_dodge.wav | 0.32s | dodge roll whoosh (peak 0.80) |
| sfx_meter_full.wav | 0.90s | Clay/Iron Meter full chime (peak 0.85) |
| sfx_heavy_strike.wav | 1.00s | ضربة الحديد البارد boom+clang |

## Ambience loops (24.0s, peak 0.70)
| File | RMS | Character |
|---|---|---|
| amb_hub_loop.ogg/.wav | 0.068 | عَتَبَة الرَّماد: calm wind, low D2 drone, soft ember crackle |
| amb_valley_loop.ogg/.wav | 0.082 | وادي الجَمْر: hotter stronger wind, C2 drone, dense ember pops |

## Godot buses / volumes (Amine)
- Master 0 dB
- SFX bus −2 dB → Master; combat one-shots pitch-randomize ±6% (swing/hit/mine/chop) to avoid repetition; pool ≥8 players.
- Ambience bus −10 dB → Master; crossfade hub↔valley 1.5 s on region change; duck ambience −4 dB for 0.8 s on heavy strike / meter full.
- UI bus −6 dB → Master (click already quieter).
- Music bus reserved −8 dB (hub/valley music loops next cycle; drone in ambience carries mood meanwhile).
- Update: mus_hub_loop.ogg + mus_valley_loop.ogg (32s synth oud pluck + ney + frame drum valley, Hijaz-ish, seamless crossfade) on Music bus, crossfade by region. Ambience WAV duplicates removed from export.
