# Beyond the Veil v2.6.0 final candidate (2027-01-01, local only)

Built from arabian-jinn-slice local tree after master-plan phases
(HUD/readability, combat buffers/warnings/roles/weapon identity/bow/
feedback, heat-quench, valley slice V01-V06, armor sets/weights,
enchantments, classes, balance, regions W02-W04, story N01-N06,
art A01-A05, accessibility/gamepad/achievements, English toggle,
perf, saves hardening, credits).

- APK `builds/beyond-the-veil-2.6.0.apk` 72,198,976 B, SHA256
  `151ac610d7df242a44bbb17bce62869f265b22a204c96aef4b196dc044f66a6d`
  code 260/2.6.0, com.lucas.beyondtheveil, minSdk 24, targetSdk 36,
  arm64-v8a only, zero permissions, not debuggable, release-signed
  v2+v3 (1 signer), zipalign OK, provider authorities unique,
  themed icon compiled.
- Inside verified: 4,283 entries, no duplicates, no tests/backups/
  keystore/reference/CraftPix/Sova; NOTICE + LICENSE + OFL inside;
  intro.ogv inside; class cache = ProgressionData/NarrativeData only
  (res://scripts/...), no backups hijack.
- Smoke failures=0 before export. Screenshots shots-v26/
  (hub/valley/forest) inspected team-only: Arabic readable, HUD clean.
- NOT pushed, NOT uploaded. Push/commit only after final game per
  Lucas; upload only when Lucas asks.
- Gaps: Lucas device verdict + gates G1-G4 still pending; art
  procedural not hand-painted premium; boss music shared composition;
  exit leaks/perf on phone unproven; profileable shell=true remains
  from Godot template; AAB not rebuilt for 2.6.0 (Gradle/bundletool
  route pending); store screenshots need device recapture.
