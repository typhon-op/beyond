# P3-6 Release hygiene — 2026-12-30

Local only. No upload, no emulator (emulator is the final step after the
final APK, per Lucas, then fix findings).

## Licenses
- `LICENSE` + `game/LICENSE.txt` — proprietary original game content,
  Lucas / TYPHON, third-party carve-out.
- `NOTICE` + `game/NOTICE.txt` — Godot Engine 4.8 (MIT), Noto Sans and
  Noto Sans Arabic (Google LLC, OFL 1.1).
- `licenses/OFL-1.1.txt` + `game/licenses/OFL-1.1.txt` — full SIL Open
  Font License 1.1 text with Noto copyright lines (verified against
  font name-table metadata).
- Export `include_filter` ships them in the APK/AAB:
  `assets/LICENSE.txt`, `assets/NOTICE.txt`, `assets/licenses/OFL-1.1.txt`
  (verified in APK listing).

## Version / SDK pinning
- `game/export_presets.cfg`: versionName **2.2.0**, versionCode **220**
  (both presets), package `com.lucas.beyondtheveil`, arm64-v8a only.
- Preset 0 `Android` (APK, template export): Godot rejects min/target
  overrides without Gradle, so values are empty there; the 4.8 template
  itself is minSdk 24 / targetSdk 36, verified by `aapt2 dump badging`.
- Preset 1 `Android AAB` (Gradle, export_format=1): **min_sdk="24",
  target_sdk="36" pinned** in the preset.
- `android/*` added to export exclude_filter; `game/android/.gdignore`
  added (Gradle build template installed during the attempt; exclude
  `game/android/` from any source zip).

## Artifacts (local, signed)
- `builds/beyond-the-veil-2.2.0.apk` — 61,183,468 B
  SHA256 `be8ef6c577b68d06e9add4f5304eb91c680713812c10f9326a870d1fe8a2b1bd`
- `builds/beyond-the-veil-2.2.0.aab` — 60,916,685 B
  SHA256 `5b591c22e0a8845577a58cd1fb0b0f191eff129bb00a56998838bd43e68dce86`

Signing: external release keystore (alias `beyondtheveil`, cert
CN=Beyond the Veil, O=Lucas Studio, C=MA); password used via env/file
reference only, never printed or stored in repo. APK: provider-authority
dedup + compiled themed icon (`tools/fix_apk_release.py`), zipalign,
apksigner. AAB: see method note.

## Verification (internals)
- `apksigner verify`: v2 + v3 true, 1 signer, cert SHA-256
  `1d4503a0994795d71f5a9cf3fe2bea0cb60ae8700b288632af6b62dd948cf100`.
- `aapt2 dump badging`: versionCode 220, versionName 2.2.0,
  minSdkVersion 24, targetSdkVersion 36, compileSdk 36,
  native-code arm64-v8a.
- `aapt2 dump permissions`: none (zero permissions, no INTERNET).
- `zipalign -c -p 4`: OK.
- APK listing: 2,931 entries, no duplicates, no zero-size, no
  backups/tests/keystore/reference leaks; global script class cache
  points to `res://scripts/...` (no backups hijack); provider
  authorities unique (fileprovider + initprovider); themed_icon.xml is
  compiled binary XML; not debuggable; licenses + both Noto fonts +
  theme font + intro.ogv present.
- AAB: `jarsigner -verify` OK (self-signed cert warning expected);
  `bundletool dump manifest`: versionCode 220, versionName 2.2.0,
  minSdk 24, targetSdk 36; `bundletool build-apks --mode=universal`
  succeeded and the generated universal APK badging matches
  (2.2.0/220, min 24, target 36, arm64, zero permissions).
- `main.gd --check-only`: PASS before export.

## Method note / honest limits
- Gradle export (APK and AAB preset) could not run in this sandbox:
  the Gradle daemon starts but the client cannot receive messages from
  it ("Could not receive a message from the daemon"), even
  `--no-daemon`; wrapper distribution was seeded manually via curl
  (Java cannot use the egress proxy). This is an environment limit,
  not a project config error; preset 1 is ready for a normal machine.
- Therefore the APK was built with the Godot template export
  (`--export-release`, unsigned) then fixed/aligned/release-signed
  locally — same signer and internals as previous verified builds.
- The AAB was produced from that signed APK via
  `aapt2 convert --output-format proto` + `bundletool build-bundle`,
  then jarsigner-signed with the same release key. It validates and
  generates installable APKs, but a Gradle-built AAB from preset 1
  should replace it before any store submission.
- Manifest still carries Godot's `profileable android:shell="true"`
  (release template default; not debuggable).
- APK grew vs 2.1.9 (54.6 MB -> 61.2 MB), mainly intro.ogv
  2.4 MB -> 4.4 MB (P3-3) and content additions; P3-4 size work may
  still trim.
- No install/launch/Back/save test here: that is the final emulator
  step, after which findings get fixed and artifacts rebuilt.
- Changelog updated (`release/VERSION-CHANGELOG.md`): v2.2.0 current,
  emulator verification pending, not final.
- Backup: `backups/p3-6-release-20261230/`.
