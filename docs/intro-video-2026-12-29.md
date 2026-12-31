# Introduction story cinematic — 2026-12-29

Lucas: intro story video, compressed as small as possible at acceptable quality.

## Video
- `game/assets/video/intro.ogv` — **1,245,864 bytes (1.19 MB)**, 31s
- Codec: Theora video (Godot-native `VideoStreamTheora`, no plugin) 640×360, 24fps, q3 (~270 kbps video) + Vorbis stereo 48 kbps; total ~320 kbps
- Size ladder tested from same frames: 854×480 q6 8.5MB / q5 5.5MB / q4 3.7MB; 640×360 q5 2.5MB / q4 2.1MB / **q3 1.19MB chosen** — frames inspected at smith + Seventh King scenes, soft cinematic look, acceptable on phone; subtitles are Godot overlay so text stays crisp regardless
- Content: existing key art crops (full world → smith → Seventh King → tree/veil heart → hub screenshot → title pull-back), Ken Burns pan/zoom, crossfades, ember motes, letterbox gradient, throne music + boss-intro sting in audio track
- Generator: `tools/make_intro_video.py` (PIL frames → ffmpeg), deterministic
- No voice narration (no offline Arabic TTS); Arabic subtitles + music instead

## Integration (`_intro_` module, `game/scripts/main.gd`)
- Plays after Arabic name entry, before new game starts; hero name inserted in subtitle 2
- 6 Arabic subtitles from STORY-AR (clay/fire, ordinary smith, Seventh King's hand, memory burned, woke in عَتَبَة الرَّماد, story follows player)
- Skippable: تخطي button + Android Back; missing video never blocks start
- Replayable: ▶ المقدمة button on title screen
- Backup: `backups/intro-video-20261229T1956Z/`

## Verification
- Smoke **619 PASS, failures=0** incl. 6 new intro checks (plays after name, stream loads, subtitle, skip→start with name, replay button, replay finish)
- Screenshot inspected: [shots-intro/intro-256kb.jpg](shots-intro/intro-256kb.jpg) 143KB — Seventh King scene, crisp subtitle, skip button
- APK: parallel TYPHON-logo build **v2.1.5** (55,015,720 B, code 215, minSdk24/target36, signature verify OK) already contains `assets/assets/video/intro.ogv` 1,245,864 B; SHA256 `9bddad5fa619a039ba217fe7e8759831c371cf8a9fcab54a6f6fee5c4cdb700f`
- Note: v2.1.5 APK currently lacks themed_icon.xml (fix_themed_icon.sh not yet run by logo team); later smoke runs were contended by parallel edits — intro checks passed in the clean 619 run
- No upload, no pictures sent

## v2 shards redo (Lucas 20:27 UTC)
- Story of Seal Shards central; NO hero/player mention in narration or subtitles.
- Arabic voiceover (deep regal TTS, speed 88) + low throne music; 40s, 640x360 Theora q3 + Vorbis 48k mono, intro.ogv 1.84MB in APK.
- Visuals: veil world -> seal breaks (7 animated glowing shards scatter) -> six kings sheet -> Seventh King/throne -> promise trap -> shards converge, any 3 open throne.
- Subtitles synced 6 lines; skippable/replayable unchanged.
- Preview <1MB: shots-intro/intro-shards-under1mb.mp4 (904KB).
- Smoke 661 PASS failures=0 incl. shards/no-hero check. APK v2.1.6/code216 debug-signed local 54MB sha256 80b09ee2... (release keystore unavailable in export shell).
- Backup backups/intro-shards-20261229T2028Z/
