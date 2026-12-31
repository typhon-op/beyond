# Verification risks fixed — 2026-12-29

Backup: `backups/verify-risks-20261229T2008Z/`

## APK (release)
- `builds/beyond-the-veil-2.1.6-small.apk`, 54,036,380 bytes, SHA256 `b0a5a056201fa57db2017e8e844b87192461a31c20489f628ed099101bbd619d`
- Godot `--export-release` (release template, no `debuggable`, zero permissions), package `com.lucas.beyondtheveil`, versionCode 216 / 2.1.6, minSdk 24, targetSdk 36, arm64.
- Release-signed with external keystore (alias `beyondtheveil`, cert CN=Beyond the Veil, O=Lucas Studio, C=MA), apksigner v2+v3 verify OK, zipalign OK. Password never printed/stored in repo.
- Duplicate provider authority fixed: FileProvider=`...fileprovider`, InitializationProvider=`...initprovider` (unique). Post-process: `tools/fix_apk_release.py` (binary-manifest same-length patch), then zipalign + re-sign.
- Themed icon compiled: `res/mipmap-anydpi-v26/themed_icon.xml` is binary XML (548 B) referencing background/foreground/monochrome; verified with `aapt2 dump xmltree`. Note: Godot release export omitted the file while resources.arsc referenced it; script now injects the compiled adaptive icon.
- Class cache inside APK points to `res://scripts/progression_data.gd` / `narrative_data.gd` (grey-screen root cause gone). Intro video present full size (1,839,778 B). Warden loot defaults in source and rebuilt in.
- SDK pinning: preset `min_sdk/target_sdk` must stay blank with `use_gradle_build=false` (Godot rejects override); template defaults verified 24/36 via aapt2 badging.

## Code fixes (`game/scripts/main.gd`, `_vrisk_` module)
- Staged boot loading: Arabic «جارٍ فتح الحِجاب…» overlay, stages settings/audio → narrative/world → HUD/title → lazy modules, frame yields between stages; process/physics/Back gated until ready. Honest limit: internal chunks still synchronous; not full async streaming.
- New Game overwrite warning when any valid/future save exists; confirm required before Arabic name entry; cancel/Back safe.
- Fresh load objects: new `ProgressionData`/`NarrativeData` per load, runtime state reset.
- Future-save protection: version > SAVE_VERSION rejected on load, never overwritten without confirmation, archived to `user://save_future_v{version}.json` before confirmed overwrite.
- Atomic save/backup: write `.tmp`, rename with `.old` rollback, backup rotation only from valid saves, first save seeds backup.
- Back unwinding one layer at a time: loading ignore → TYPHON logo (title only) → overwrite warning → intro → name entry → exit confirm → full map → memory card → dialogue → service → pause → title exit confirm. Drawer is HUD, not modal (Back in game still pauses). Logo auto-skips when gameplay starts.
- Corrupt-save JSON parse no longer spams engine errors (quiet `JSON.parse`).
- Canyon boss echo-well telegraph guarantees ≥3 zones with sparse position history.

## Tests
- Smoke: **661 PASS, failures=0** (`test-outputs-vrisk/smoke-final.log`), incl. 15 new vrisk checks (boot, warning, future, atomic, fresh load, Back layers). Tile image export warning fixed by loading imported Texture2D in test.
- Playtest: **failures=0** (`test-outputs-vrisk/playtest.log`); gather 2 iron nodes (ore 3) + craft cold sword pass; boss bot died 3× to new boss-mechanism zones (fight ran, phases 1–3 seen) — balance/bot skill, not a crash.
- Shot cycle: **7/7 scenes** (`shots-vrisk/`, `test-outputs-vrisk/shot.log`), title waits out TYPHON logo; title/hub inspected visually.
- Remaining log noise: exit-time RID/ObjectDB leak warnings in test harnesses only.

## Not done / honest limits
- No upload/browser (per task; WasmDroid parent separate). No real-device proof: startup time, touch, thermals, boss fun still unproven.
- Atomic rename semantics on Android not device-verified.
- Concurrent agents were still landing intro/logo changes during the loop; final APK rebuilt after settle at v2.1.6 and smoke re-run on that source.
