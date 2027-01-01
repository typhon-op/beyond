# Boss Music Themes — Beyond the Veil (Nour / audio sub 2, 2027-01-01)

Replaces the single shared `mus_boss_loop.ogg` (currently pitch-shifted per
region in `world_regions.gd`, comment "A05") with a unique procedural theme
per story boss, plus the Bridge Keeper. **No game code edited** — files are
additive and unreferenced until integration below is applied.

Generator: `tools/generate_boss_themes.py` (numpy/scipy + ffmpeg, same stack
as `generate_region_audio.py`; original synthesis, no samples, fixed
per-boss seeds). Re-run: `python3 tools/generate_boss_themes.py [region ...]`

Design: a shared 4-note "seal motif" (scale degrees 0-2-1-3) is transformed
per boss (inverted for the Weaver, expanded to 7 notes for the Seventh King)
so the set coheres, while tempo, metre, scale, lead voice, percussion and
texture are distinct. Seamless loops: wrap-around events, cycle-quantized
drones, circular echo. Stereo 44.1kHz Vorbis q5, RMS 0.160 (matched to
region music 0.12–0.19), peak ≤0.71, seam ≤0.015.

| File | Boss | Tempo/metre | Character |
|---|---|---|---|
| `mus_boss_valley_loop.ogg` 30.0s 401KB | حارس الجسر Bridge Keeper | 112 BPM 4/4, D | anvil+pluck lead, chain rattle, driving ostinato |
| `mus_boss_forest_loop.ogg` 30.6s 397KB | نسّاج الظلّ Weaver of Shadow | 96 BPM 7/8, D | loom ostinato thrown L/R, inverted motif, leaf noise |
| `mus_boss_marsh_loop.ogg` 30.0s 276KB | الغوّاص the Diver | 72 BPM 6/8, C | sonar-bell lead, pitch-diving plucks, bubbles |
| `mus_boss_desert_loop.ogg` 32.7s 435KB | المارِد the Marid | 132 BPM 4/4, D hijaz | ney lead, driving frame drum, hot wind |
| `mus_boss_heights_loop.ogg` 34.3s 371KB | البنّاء the Builder | 84 BPM 4/4, E | anvil hammer 3+3+2, cold bells, iron clinks |
| `mus_boss_ruins_loop.ogg` 33.6s 423KB | كاتب العهد Scribe of the Covenant | 100 BPM 4/4, C♯ tritone | bell toll, quill-scratch ticks, tritone drone |
| `mus_boss_throne_loop.ogg` 38.2s 389KB | الملك السابع Seventh King | 66 BPM 7/4, A | ney over void drone, 7-note motif, seven seat tolls |
| `mus_boss_waste_loop.ogg` 33.1s 333KB | قلب الجذر Rootheart | 58 BPM 4/4, G | heartbeat double-thump, root creaks, ember crackle |

Total +3.0MB in `game/assets/audio/` (q4 would cut ~25% if APK size bites).

## Verification (measured, not listened to — no human ear)
- Deterministic: two full runs byte-identical (`sha256sum -c` all OK;
  tool pins the random Ogg stream serial + page CRCs ffmpeg writes).
- All 8 decode clean (ffprobe/ffmpeg), stereo 44.1kHz Vorbis,
  RMS 0.158–0.160, peak 0.49–0.74 post-decode, loop seam ≤0.020.
- Distinctness: spectral centroid 2524Hz (throne) … 4936Hz (valley);
  tempos 58–132 BPM, metres 4/4 · 7/8 · 6/8 · 7/4.
- Still needs: device/headphone listen, mix vs SFX/ambience in arena,
  Lucas/Nour verdict. Prototype quality — synthesis, not recorded oud/ney.

## Integration (for Amine/Nour, not applied)
In `game/scripts/systems/world_regions.gd` `_set_music()`: when
`mus_file == "boss"`, load `mus_boss_%s_loop.ogg` % parent region of
`amb_region` (fallback `mus_boss_loop.ogg`), set `pitch_scale = 1.0`
(drop the A05 pitch-shift table), keep boss gain +1.5dB and `loop = true`.
Godot will generate `.import` files on editor import, as with region loops.
Old `mus_boss_loop.ogg` can stay as fallback for lair/echo fights.
