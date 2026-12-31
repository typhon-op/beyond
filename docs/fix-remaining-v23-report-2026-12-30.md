# Fix-remaining v2.3.0 — execution report (2026-12-30)

Local only. No upload, no WasmDroid, no pictures to Lucas. Sequential,
single integrator. Backup: `backups/fix-remaining-v23-20261230/game-copy`.
Version kept **2.3.0 / code 230** (no bump needed).

## Done (all remaining items from boss-lair-v23-report)

- **Signature heart-upgrade at forge**: `_upgrade_signature` in
  `lair_system.gd`, +0..+5, cost hearts [1,1,2,2,3] + dinars
  [20,40,80,150,300] using that boss's own heart; wired into Qatir and
  town-forge menus with Arabic label showing tier/cost. Tier already
  feeds weapon damage (+2/tier) and gear defence (+1/tier).
- **Cross-lair shortcuts Z6** (optional, weakness objects remain):
  Crossing Hammer heavy vs canyon well desks, Bellringer vs balcony
  cold seats, Anvil's Verdict instant-charges drowned lightning rods
  (weakness timer 25→75s + Arabic popup), Verdict of the Tide lights a
  waste_deep root brazier from ≤420px through the real weakness trigger.
- **Boss splash**: 1s panel (title/level/rank/weakness, Arabic) on lair
  enter and boss starts (bridge, RA/RB/RC, wardens); echo skips; once
  per boss per session.
- **NPC "!" mark**: gold "!" over any NPC (hub + town) with an available
  unaccepted quest, refreshed 2Hz, follows town schedules.
- **Full-map lair pins**: discovered/opened lairs only (orange, green if
  defeated) with name+level label and legend row; none before discovery.
- **Pet bonuses un-proxied**: lantern moth light radius, salt gecko
  thirst resist (all thirst sites), reed heron fishing speed, ember fox
  forge material-refund chance, well toad +1 free flask use (refills at
  well), ash beetle ash-yield chance, cinder imp ember damage, storm eel
  shield-break on shielded hits. (Dinars/gather/speed/xp/crit/dodge/
  regen/max-hp/ambush were already wired.)
- **Hero screen confirm + HUD badge**: "+" stages pending points
  (not applied), confirm/cancel buttons apply or discard; gold
  "+ نقاط خصائص: N" HUD badge while points unspent.
- **AAB regenerated matching exact build**: bundletool from the signed
  APK (aapt2 proto convert → module → build-bundle → jarsigner, same
  release cert), `bundletool validate` PASS, manifest 230/2.3.0.
  Honest limit: not a Gradle-preset AAB (Gradle export stops at missing
  release keystore config); replace before store submission if Play
  rejects the bundletool structure.
- **Store screenshots refreshed locally** from this build (1600×900,
  team only): `release/screenshots/01..09`, plus team shots
  `shots-store-v23/10..12` (badge/NPC mark, hero confirm, splash).
  Inspect-fix: badge moved off minimap, splash panel enlarged so the
  weakness line is not clipped; re-rendered and re-inspected.

## Tests (all PASS, sequential, full suite)

smoke 716 · world invariant 8 · font 7 · touch 27 · layout 42 ·
inventory 56 · narrative 173 · p0_6 30 · p1_3 108 · p1_4 66 · p1_5 61 ·
p1_7 525 · p2_1 393 · p2_2 171 · p2_3 135 · p2_4 361 · p2_5 478 ·
p2_6 235 · p2_7 38 · balance 21 · boss-kill bot · fresh bot 14 ·
playtest_agent · qst_runtime 9 · stats 12 · save_v11 6 · lair 45 ·
loot_pets 25 · lair_interior 12 · art_v23 139 ·
**new audit_fix_remaining 29** (added to `tools/run_all_tests.sh`).

## Artifacts

- APK `builds/beyond-the-veil-2.3.0.apk` — 65,644,244 bytes,
  SHA256 `07707b2f63c63235218f32290f3c5ff64d5fb5789887feeb68e29edd483c0ec4`,
  230/2.3.0, minSdk 24, targetSdk 36, arm64-v8a, zero permissions,
  release-signed v2+v3, zipalign OK, 3,897 entries, no duplicates/leaks,
  class cache `res://scripts/...`, `lair_system.gdc` ships.
- AAB `builds/beyond-the-veil-2.3.0.aab` — 65,328,713 bytes,
  SHA256 `59eec091a5ae4a2247ab6ff2010110c17104d5adc008602ee358d181a446285f`,
  bundletool validate PASS, jarsigner verified (self-signed cert).
- Source `builds/beyond-the-veil-source-v2.3.0.zip` refreshed clean
  (see HANDOVER for size/SHA; no keystore/credentials/builds/backups/
  reference/APK/AAB/android template/.godot).

## Remaining / device gaps

- Not final/premium until Lucas device verdict. Still needs real-device
  proof: touch/3-finger, performance/thermals, audio, boss fun, Arabic
  keyboard, Back, intro/voice, TYPHON animation, lair human playtest,
  v10/v11 save load, FPS 30/60 feel, splash/badge/mark readability on
  phone, store screenshots recapture on device before submission.
- Derived art limits from v2.3 report unchanged (tint/transform masters,
  not hand-painted).
