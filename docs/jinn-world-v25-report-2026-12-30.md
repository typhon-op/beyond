# Beyond the Veil v2.5.0 — Jinn world + seal currency (2026-12-30)

Lucas order (Arabic): change the game world to match the Jinn guide
(`JINN-WORLD-GUIDE-REF.md`), expand on it, and change the currency.
Local only: no upload, no WasmDroid, no pictures to Lucas. TYPHON kept,
offline, zero permissions, zero story gates.

## World changes
- **Perpetual dusk**: day/night wash never lifts to daylight. Phases are
  غسق عميق / فجر رمادي / غسق / غسق الجمر; brightest grey dawn alpha 0.16,
  deepest dusk 0.44, ember tint near 18:00. Fresh hero wakes at 17.6;
  rest returns to grey dawn/dusk. Clock/schedules still turn.
- **Ground**: ash + black-sand + basalt wash over hub/valley approach.
- **Architecture/materials**: copper/bronze dome houses, basalt wall and
  columns, black-marble shrine slabs in hub and every town.
- **Sealed doors/covenants**: seal disc + sealed door + covenant tablet at
  every boss lair door; covenant tablets in towns.
- **Incense**: stalls + burners + smoke in hub market/forge and every town.
  بخور اللبان buyable (5 fals) at blue flame and town NPCs; كعكة البخور
  crafted at the flame (incense + warm ash), eaten via hotbar (+45 HP,
  +meter). Incense is Jinn food/hospitality, never a gate.
- **Ambient fauna**: ash birds, copper beetles, mist wolves (28 ambient,
  non-hostile, no collision/gates) in hub/towns/dark edges.
- **Sensory light**: market/forge/home light pools + incense smoke;
  falling ash screen layer (34 motes, no input block).
- **Jinn flame classes**: colour by region (ember/green/blue/violet) and
  density sparse/dense auras on hub + town NPCs (32 auras). No
  demons/angels/prophets/shirk imagery.
- Dressing built: 187 props. Screenshot cycle `shots-v25/` inspected
  team-only (hub dusk, wallet line, stall/tablet/shrine/beetle readable).

## Seal currency (replaces dinars)
- فلس الختم (dark copper, square hole) = 1; درهم الختم (burnt bronze) = 10;
  حلقة الجمر (black iron, copper band, warm) = 100.
- Wallet stored once as fals; dirham/ring are derived denominations.
  HUD wallet line, board/boss rewards and service bodies format in
  denominations (`ProgressionData.format_seals_ar`).
- All prices/rewards converted 1:1 (1 old dinar = 1 fals), balance kept.
- Save migration: old `copper_dinars` inventory/bank, ash-pile dinars and
  board `reward_dinars` migrate 1:1; saved denominations fold into wallet.
- NPC lines: 30 rotating Jinn-world barks (currency/incense/covenant) in
  town NPC dialogue; currency lore in narrative item descriptions (204).

## Lore expansion
- `game/data/jinn_world.json` + `JINN-WORLD-EXPANSION.md`: currency,
  6 flame classes, 10-region material/flame/fauna table, 30 NPC barks,
  9 journal entries, 6 item descriptions, 4 sensory scenes. فصحى مبسّطة,
  STORY-AR standard.

## Art + licenses
- 51 new `btv_jinn_*.png` (2.40 MiB) via `tools/make_jinn_world_art.py`.
- Wave-2 best-only sources, processed never raw: vinish.dev CC BY 4.0
  (ground/ashfall/fog), Kenney CC0 (smoke/light masks), Delapouite
  game-icons CC BY 3.0 (dirham motif), chabull CC-BY 3.0 (ash canopies).
  Credits in `NOTICE` + `game/NOTICE.txt` (inside APK). Record:
  `assets-open-source-wave2/JINN-V25-USED.md`. No CraftPix/Sova anywhere.
- Honest limit: procedural/derived painterly art, not hand-painted;
  fauna are readable material silhouettes, simpler than boss art.

## Tests (all PASS, sequential, isolated HOME)
- Default runner 21 suites: smoke 716, world_invariant 8, font 7,
  touch 27, layout 42, inventory 56, narrative 173, p2_6 235,
  balance 21, boss_kill, fresh_bot 14, qst 9, stats 12, save_v11 7,
  lair 45, loot_pets 25, lair_interior 12, art_v23 139,
  fix_remaining 29, v24 10, **audit_jinn_world 42** (new).
- Extra suites: p0_6 30, p1_3 108, p1_4 66, p1_5 61, p1_7 525,
  p2_1 393, p2_2 171, p2_3 135, p2_4 361, p2_5 478, p2_7 38,
  playtest_agent PASS.
- Design-change assertions updated only where Lucas's order changed the
  design (dusk phases/default, item universe 197→202, flame menu +2
  incense options).

## Artifacts (local only, not uploaded)
- APK `builds/beyond-the-veil-2.5.0.apk` 71,404,654 B, SHA256
  `d480407bfd6db0b14f2c87d2fa40cac1f6ae4e26bee7c53a6507c7e07bc5cd37`,
  code 250/2.5.0, release-signed v2+v3, zipalign OK, zero permissions,
  arm64, minSdk 24/targetSdk 36. Inside verified: jinn assets/data,
  NOTICE credits, intro, class cache; no tests/backups/keystore/
  reference/CraftPix/Sova, no duplicates.
- AAB `builds/beyond-the-veil-2.5.0.aab` 71,064,663 B, SHA256
  `2ded8781f4b62dcd69aff6d7b56c3d8eefc052d14b2919838f60a8275724a26b`,
  bundletool from exact signed APK + jarsigner same cert, validate PASS,
  manifest 250/2.5.0. Not a Gradle-preset AAB.
- Source bundle: see HANDOVER v2.5 section (clean, verified namelist).

## Remaining device gaps (not faked, not final)
Lucas phone verdict; dusk readability on device; touch/3-finger;
performance/thermals/cold start; audio listen; boss/lair fun; Arabic
keyboard; Back behaviour; intro/voice; TYPHON animation; save migration
on device; FPS feel; store screenshot recapture on device; Gradle AAB;
exit leaks/perf spikes from v2.4 audit still open. Not premium/final
until Lucas device verdict.
