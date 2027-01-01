# Beyond the Veil (ما وراء الحِجاب)

Source repository — TYPHON.

**Latest build: v2.6.0** (versionCode 260, master-plan final candidate, 2027-01-01, branch arabian-jinn-slice)

- Fully offline, single-player, Arabic RTL dark-fantasy action RPG
- Godot 4.8, real-time 2D 3/4 top-down combat / harvest / craft
- Package: `com.lucas.beyondtheveil`, arm64-v8a, minSdk 24, targetSdk 36, zero permissions
- APK v2.6.0 (72,198,976 B, SHA256 `151ac610d7df242a44bbb17bce62869f265b22a204c96aef4b196dc044f66a6d`); v2.5.0 APK/source on Gofile:
  and full source zip (with binary assets) are stored on Gofile:
  https://gofile.io/d/mpyvFaJd

## Repository contents

- `game/` — Godot project text source: GDScript, scenes, data JSON, tests,
  export presets, `.import` / `.uid` metadata, licenses and notices.
- `docs/` — design, lore, plans, gate reports and handover documents.
- `tools/` — build / art / balance helper scripts.

## Not in this repository

Binary assets (sprites `.png`/`.webp`, audio `.wav`/`.ogg`, intro video
`.ogv`, fonts `.ttf`), the Android build tree, APK/AAB builds, backups,
reference material, and signing keystores/secrets are **not** committed here.
They live in the full source zip on Gofile (link above) and in the local
workspace. The `.import` files are kept so asset import settings are
preserved when the binary assets are restored next to them.

## Build

Open `game/project.godot` in Godot 4.8 with the binary assets restored,
then export the Android preset in `game/export_presets.cfg`
(release signing keystore is kept outside this repository).

Design pillar: *the story follows the player, not the opposite.*

## Full APK build from this repo (art and everything)

Binary assets (2,626 files: sprites, audio, fonts, intro video, icons) are
stored in `assets-archive/` as 20 base64 chunks of a zstd archive
(60.9 MB archive, SHA256 in `assets-archive/ARCHIVE.sha256`, per-file
manifest in `assets-archive/MANIFEST.sha256`). They are chunked because
binary files cannot be pushed through the text-only snapshot tool that
seeded this repository. Store screenshots/feature graphic are not needed
to build and are not included.

**GitHub Actions (easiest):** open the **Actions** tab → **Build APK** →
**Run workflow** (it also runs on every push to `main`). It reassembles
and verifies the assets, installs Godot 4.8 + export templates + JDK 17 +
Android SDK, exports the APK and uploads it as the `beyond-the-veil-apk`
artifact (30 days). Pushing a `v*` tag also publishes a GitHub Release
with the APK attached.

**Signing:** without secrets the APK is debug-signed (installable for
testing, not for store/update over the release build). For release
signing add repository secrets `RELEASE_KEYSTORE_BASE64`,
`RELEASE_KEYSTORE_USER`, `RELEASE_KEYSTORE_PASSWORD`. The keystore is
never committed.

**Local build:**
```bash
bash scripts/reassemble-assets.sh   # restores game/assets binaries, verified
# open game/project.godot in Godot 4.8, export the Android preset
```
After changing art/audio, run `bash scripts/pack-assets.sh` and commit
the updated chunks.

> One-time setup: the workflow file is at `docs/github-actions-build-apk.yml`
> because the Muse GitHub App cannot write `.github/workflows/`
> (403, no workflows permission). In the GitHub web UI, create
> `.github/workflows/build-apk.yml` with that file's contents once;
> after that, Actions → Build APK → Run workflow builds the full APK.
