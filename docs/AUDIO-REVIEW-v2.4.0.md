# AUDIO-REVIEW v2.4.0 (A5) — measured, not listened to

Honest limit: **no human ear.** All 78 tracks (59 WAV SFX + 19 OGG loops)
measured with ffmpeg volumedetect/ffprobe 2026-12-30. Phone speaker/headphone
listen remains in DEVICE-PROOF-v2.4.0.md step 13.

## Findings (before fix)
- Clipping: **none** — every track peak ≤ −2.2 dBFS.
- Quietest: ambience loops, mean −21.8…−25.4 dB (amb_ruins −25.4, peak −2.5);
  several loops peaked at −5.7…−7.2 dB (forest/throne/marsh/waste/desert),
  i.e. noticeably under music/SFX.
- Loudest mean: short SFX −10.7…−12.8 dB (tome_saved, npc blips, casts),
  peaks −3.0…−6.0 dB — acceptable, no change.
- Loops: 9 ambience ×24s, 10 music ×29.5–32s; hard loop seam possible.

## Fixes applied
- All 19 OGG loops: peak-normalized toward −2 dB (gain 0…+4 dB, capped;
  ambience mostly +2.3…+4, music 0…+3.1), 80ms fade-in/out at seam to
  soften loop click, re-encoded Vorbis q5. Backup:
  `backups/fix-remaining-v24-20261230/audio-before/`.
- WAV SFX unchanged (no clipping, levels consistent).
- Door/pet/boss-splash/forge SFX are in the WAV set measured above
  (peaks ≤ −3 dB); no separate defect found by measurement.

## Still unverified
Mix balance in gameplay, speaker intelligibility, intro voice vs music on
device, loop audibility over minutes — device listen required.

## Detailed audit addendum (78 tracks, LUFS/true-peak/spectra)
- Zero clipping; highest peak boss_intro group −0.72dBFS → lowered −0.5dB.
- Loudness spread ~6.7dB; ambience masked music in desert/heights; boss
  music quietest. Fixed with runtime per-region volume offsets in
  `world_regions.gd` (ambience −3.6…+1.1, music boss +1.5 … heights −2.5;
  buses already Ambience −10 / Music −8 / SFX −2 headroom). Earlier OGG
  peak-normalization reverted in favor of these offsets.
- Music loop envelope restart (+2…+14dB jump): 400ms head/tail fades on
  all music loops except hub (already seamless).
- Silence trims: bank_deposit head/tail, board_complete, fishing_*,
  merchant_coin, region_title, meter_full, board_open, shrine_rest,
  bank_withdraw, dodge. Fade-outs boss_defeat×7 (15ms) + board_accept/
  boss_intro/shard_pickup/monster_death (5ms). tome_saved −4dB,
  board_open +1.5dB.
- Phone-speaker: cast×8/nova×8/tome_empty/blip_low/chop got octave-up
  highpassed harmonic layer (−14dB, limiter) + 44100Hz.
- Still open: desert/forest boss intro/defeat near-duplicates (re-voice),
  hit/ui_click compression, device listen.
