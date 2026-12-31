# Region Audio — Beyond the Veil
All original, synthesized in Python (numpy/scipy), no samples. Generator: `tools/generate_region_audio.py` (deterministic seed, re-runnable). Files in `game/assets/audio/`. 28 files, ~8.2 MB total.

Per region: `mus_<region>_loop.ogg` (32.0s stereo, Music bus, loop=true), `amb_<region>_loop.ogg` (24.0s stereo, Ambience bus, loop=true), `sfx_boss_intro_<region>.wav` (2.8s mono, SFX bus), `sfx_boss_defeat_<region>.wav` (2.6s mono, SFX bus).

| Region | Boss | Music character | Ambience |
|---|---|---|---|
| forest غابة العُتْمَة | نسّاج الظلّ | sparse oud plucks, D minor, dissonant drone, light drum | leaf wind, drips |
| marsh سَبْخَة النُّحاس | الغوّاص | pentatonic plucks, soft drum | water, bubbles |
| desert صحراء الصَّهْد | المارِد | hijaz oud, driving frame drum | hot wind gusts |
| heights مرتفعات الحديد | البنّاء | cold bells, sparse, no drive | high wind, iron clinks |
| ruins أطلال المدينة الغارقة | كاتب العهد | bells + tritone drone | water, lightning crackle |
| throne عرش الحِجاب | الملك السابع | ney-led, dissonant void drone, slow drum | void hum, distant ney |
| waste أرض البوار | قلب الجذر / Tree | very sparse plucks, low drone | ash wind |

## Integration (Amine)
- Region enter: crossfade music 1.5s + ambience 1.5s (same as hub/valley). Boss aggro: `sfx_boss_intro_<region>` + crossfade to existing `mus_boss_loop.ogg`, duck ambience −6 dB. Boss death: `sfx_boss_defeat_<region>`, then `sfx_shard_pickup.wav`, crossfade back to region music.
- Buses/volumes per cycle1-audio.md (Music −8 dB, Ambience −10 dB, SFX −2 dB). Peaks: music 0.76, ambience 0.72, intro 0.92, defeat 0.88. RMS music 0.12–0.19, ambience 0.04 (ruins, intentionally quiet) –0.13.
- Loop seams verified ≤0.037 (music ≤0.008); drones quantized to integer cycles, ambience circular-crossfaded.
- Godot `.import` files generate on editor import; set loop=true on all `*_loop.ogg` streams in code as with hub/valley.
