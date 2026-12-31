# Fix Remaining — 2026-12-29 (standing order loop)

## Done locally
- A1–A8: framing/boss-bar margins, awakening one-shot, toast flush, boss bark queue/dismiss, loot beam/labels/weapon sprite, tower readability, controls (drawer auto-collapse, interact padlock, joystick contrast), forest fog, shot_cycle zero script errors.
- Boss frames: 10 bosses distinct move_1/move_2/death_1/2/3 (procedural derivation, wired chase alternation + death sequence).
- Biome tiles: 120 tiles seam/repetition pass, luminance preserved.
- Item icons: 60 fallback items now distinct medallions, wired in `_polish_item_icon`.
- Towns: 17 houses (2/town added), 79 collision footprints (houses/stalls/shrine/well/forge/barrels/crates/fences), doorsteps, spawn/node nudges.
- Playtest staging updated for town collision (open-valley movement, clear ash tree).

## Verification
- Smoke: 581 PASS, failures=0, SCRIPT ERROR 0.
- Playtest agent: failures=0.
- Shot cycle: 7 scenes 1600×900, 0 script errors; hub/boss inspected (full framing, single dialogue, drawer collapsed in boss). Compressed ≤256KB in `shots-fixremaining/`.
- Local candidate APK: `builds/beyond-the-veil-2.1.0.apk`, 70,781,866 B, SHA256 af6da00905e6a26615d44527abd74e5c4f5d8f7f1caed826dbd9a86879a33b4e, versionCode 210, minSdk 24, targetSdk 36, arm64, themed icon injected, apksigner verify OK. DEBUG-signed: release export failed config (release keystore password not available in this environment; not hunted/echoed). Release-sign before final delivery.

## Only external remaining
- Real-device proof (touch feel, perf/thermals, audio, boss fun vs Nydrax bar) — banned until final release per Lucas.
- Release signing with vault password at final delivery.
- Hand-painted (human) repaint tier: boss leg articulation, biome bases, rock/stall silhouettes — procedural/AI-painted derivations in place.
- Hajar gate: PASS local candidate, FAIL true final until device proof.
