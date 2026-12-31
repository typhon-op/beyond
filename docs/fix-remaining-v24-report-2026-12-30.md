# Fix-remaining v2.4.0 — execution report (2026-12-30)

Plan: `PLAN-FIX-REMAINING-20261230.md` (P0–P4). Local only: no upload, no
WasmDroid, no pictures to Lucas. Backup `backups/fix-remaining-v24-20261230/`.

## Artifacts
- APK `builds/beyond-the-veil-2.4.0.apk` — 69,279,182 B (≤86MB budget),
  SHA256 `181317579fa4788a01c3c4d5cfc8d0f5947921797196fb125f95da3d71a4173b`,
  code 240 / 2.4.0, minSdk 24, targetSdk 36, arm64, zero permissions,
  release-signed v2+v3 (same cert), zipalign OK, 4,045 entries, no dupes,
  verified inside (lair_system.gdc, heart_qabid icon, pet attack_2, stat
  icons, intro.ogv, LICENSE, TYPHON anim).
- AAB `builds/beyond-the-veil-2.4.0.aab` — 68,938,599 B,
  SHA256 `8ab9975b81c197fac2647a44303d7341c40b638eea05ce28f03d84b1291fadfd`,
  bundletool validate PASS, jarsigner same cert. **A3 Gradle attempt made**
  (keystore via env only) twice: blocked by sandbox SSL/network
  (`SSLException: Unsupported or unrecognized SSL message`, broken pipe
  fetching Gradle deps). Bundletool AAB kept; replace with Gradle AAB
  before Play submission if rejected.
- Source: see HANDOVER v2.4.0 section (clean zip, no secrets/builds).

## Verified already done in v2.3.0 (not redone, not false-claimed)
- E2 events: 12 playable beats (kill/escort/zone/travel), audit_p1_3 108 PASS.
- E3 mobs: 8 trick archetypes (charger/ambusher/kiter/poisoner/volley/
  shielded/summoner/splitter) across 30 types.
- E4 wardens: 8 distinct sprite sets `btv_boss_warden_*`.
- E5 towns: 7 distinct layout_id/prop_set/service/NPC sets (P21_TOWNS).
- E6 intro: already 1280×720 Theora 24fps 41s + Vorbis (ffprobe), not 640×360.

## Done this run
- B1: `heart_ashgrasper` → `heart_qabid` everywhere (code, ITEM_AR,
  narrative JSON both copies, icon file); LEGACY_IDS migration merges
  old+new in inventory and bank; save test +1 check.
- B2: all 18 pet bonus kinds verified wired (dinars/ambush/gather/speed/
  bite/xp/max_hp/regen/lantern/thirst/fishing/forge/flask/dodge/
  shield_break/ash_yield/crit/ember_dmg); pet attack/attack_2 frames now
  shown on bite, move_1/move_2 alternate.
- B3/E1: side room now 2 hearts + 2 pet food + tablet (never gates boss).
- A2/C1–C6 art (`tools/make_v24_art.py`, deterministic): pet attack_2+hurt
  for all 18 pets (6 frames each); 5 stat icons, 5 rank badges, lair-key
  slot, pet silhouette, confirm/cancel buttons; 3 weapon glow masks +
  7 gem tints; 4 lair floor tiles + 4×2 props + mural frame (wired into
  lair interiors, screenshot inspect-fix: mural frame shrunk/alpha);
  painterly grade (saturation/contrast/sharpen/brush-noise/warm rim) on
  496 armor/helm/held/lair/pet/warden files in place (v04 names kept).
  **Honest limit: derived/generated painted-style, NOT hand-painted** —
  a human artist pass is still the only way to close A2 fully.
- A5 audio: all 78 tracks measured, no clipping (peaks ≤−2.2dB); 19 OGG
  loops peak-normalized toward −2dB + 80ms seam fades. `AUDIO-REVIEW-v2.4.0.md`.
  No human ear; device listen pending.
- A1/A4/D1/B6 device-only: `DEVICE-PROOF-v2.4.0.md` 13-step sheet +
  profiling budgets + store recapture list. **Not faked.**
- B4/B5/D2/D3 leaks/spikes: NOT closed this run (helper result removed;
  screenshot run still shows ~108 RID/resource exit leaks, harness-side).
  Documented open; do not claim fixed.

## Tests — all PASS sequential
smoke 716, world 8, font 7, touch 27, layout 42, inventory 56, narrative 173,
p2_6 235, balance 21, boss-kill bot, fresh bot 14, qst 9, stats 12,
save_v11 7, lair 45, loot_pets 25, lair_interior 12, art_v23 139,
fix_remaining 29, **new audit_v24 10**, p0_6 30, p1_3 108, p1_4 66, p1_5 61,
p1_7 525, p2_1 393, p2_2 171, p2_3 135, p2_4 361, p2_5 478, p2_7 38, playtest.
Screenshots team-only `shots-v24/` inspected (door/interior/hero).

## Remaining
Device proof + store recapture + phone profiling (sheet ready), human
artist pass, Gradle AAB (network), exit leaks/perf spikes, audio listen.
Not final/premium until Lucas device verdict.
