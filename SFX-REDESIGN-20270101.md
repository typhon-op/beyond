# SFX Redesign — Beyond the Veil (Nour sub 1, 2027-01-01)

Lucas order: redesign ALL sounds fabulous/extraordinary. This pass covers
**SFX one-shots only** (`game/assets/audio/sfx_*.wav`, 59 files). Music
(`mus_*`) and ambience (`amb_*`) untouched; no game code edited; nothing pushed.

- Generator: `tools/redesign_sfx.py` (numpy/scipy, original synthesis, no
  samples/downloads; deterministic per-file seeds — two runs byte-identical).
  Re-run: `python3 tools/redesign_sfx.py [--dry-run] [substring ...]`
- Originals backed up: `backups/pre-audio-redesign-20270101/sfx/` (59/59)
  + `backups/pre-audio-redesign-20270101/sfx-sha256.txt`.
- Measurements: `SFX-REDESIGN-20270101.json` (per file peak/RMS/clipping/
  max-step/endpoint/DC).
- Same filenames and **exact original durations** (59/59 frame counts), so
  animation timing is unchanged. 44.1 kHz 16-bit; `sfx_tome_saved` normalised
  from 22.05 kHz. Long cinematic cues (15 boss + region_title + shard_pickup
  + shrine_rest = 18) are stereo with centred attack/decorrelated tail;
  the other 41 stay mono like the originals. Raw size 5.80 MB → 9.88 MB
  (+4.09 MB, mostly stereo; Godot QOA import compresses further — mono-ising
  boss cues would reclaim ~2.9 MB raw if APK size bites).

## Design
Every sound layered attack/body/weight/tail (generated ash/basalt reverb).
World materials as modal inharmonic partial sets: copper, bronze, black iron,
basalt, shard crystal, coin, wood; plus ash fall, incense embers, smokeless
flame whooshes. Variants where filenames already allow them (no new files —
`core_util.gd` loads a fixed list, extra files would be dead weight):
8 elements × cast/nova, 7 regions × boss intro/defeat, 3 NPC blips.

Boss cues quote the seal motif (degrees 0-2-1-3, BOSS-THEMES.md) in each
boss's root/scale/voice: desert D hijaz ney + hot wind, forest D inverted
motif + loom ticks, heights E anvil + cold bells, marsh C sonar + bubbles,
ruins C♯ tritone bell + quill, throne A 7-note motif + seven tolls,
waste G heartbeat + root creak/embers. Defeats resolve the motif home over a
collapse. Seal motif also threads board_complete, meter_full, shard_pickup,
region_title, shrine_rest.

## Verification (measured, not listened to — no human ear)
- 59/59 written; peaks 0.45–0.92 by class, RMS in class bands
  (boss −14.4 dB, cast/nova −13.6, combat/UI −16…−19.4), **zero clipped
  samples**, endpoints exactly 0 (no click truncation), DC ≤ 0.0026,
  max sample step ≤ 0.59 (no discontinuities; highest are frost/coin
  transients by design).
- Distinctness: spectral centroids cast 833 Hz (void) … 7097 Hz (frost);
  boss intros 508 Hz (waste) … 1631 Hz (forest).
- Stereo mono-compatibility: channel correlation ≥ 0.6 sampled (throne 0.601).
- ffprobe/ffmpeg decode clean on sampled files; durations match backup.
- Fixed during the pass: aliased partials >16 kHz removed, brickwall
  saturation replaced with peak-normalise + static expansion to RMS caps,
  boss/shard/shrine attacks made immediate, heavy_strike impact at 90 ms.

## Still needs Lucas (phone verdict)
Nobody on the team can hear these; measurements are not quality. Listen list
(keep/change/drop, over music, speaker + headphones): swing/hit/heavy_strike
in combat, cast+ nova of his main element, one boss intro + defeat (throne
and waste are the extremes), shard_pickup, shrine_rest, ui_click rapid
repeats, npc blips in dialogue, merchant_coin/bank, fishing trio.
Risks to judge: expansion may make tails feel short; stereo boss cues vs
mono combat cues balance; cast/nova loudness vs music (SFX bus −2 dB).
