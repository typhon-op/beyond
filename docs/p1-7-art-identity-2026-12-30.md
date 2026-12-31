# P1-7 — Minimum art identity

Date: 2026-12-30  
Scope: 8 wardens, 2 tower bosses, 3 formerly-aliased mobs, facing, warden
signature attacks, tests and screenshots. No upload, no emulator.

## What was wrong

- All 8 wardens reused a king/root sprite and portrait.
- Tower bosses الملك المتكبّر and قابض الرماد had distinct assets in the tree
  but their spawn calls still reused البنّاء / الغوّاص sprites.
- `haris_alarchive`, `qadi_ghariq`, and `haris_albawwar` reused other mob
  sprite sets.
- Mobs never flipped to face horizontal movement.
- Wardens rendered idle only, with a wrong sprite anchor in physics, and
  had no signature attack beyond the shared melee/projectile pattern
  (the separate `_bm_` mechanism overlay already existed).

## Art

Three original AI-painted sheets were generated in the existing Jinn
dark-fantasy style and processed by `tools/p1_7_art_pass.py`
(provenance: `art-p1-7/README.md`, hashes: `art-p1-7/manifest.json`).

New warden identities:

- حارس السديم — indigo star-veil astronomer, cracked mirror halo, blue braziers.
- أمير الملح — white salt-crystal prince, salt sword and basin shield.
- سيّدة القصب — reed-woven lady, water veil, reed spear, copper fish.
- حدّاد القمم — frost/iron smith, anvil fist, forge-core chest, hammer.
- كاتب الآبار — scroll-wrapped scribe, giant quill, well bucket, ink vial.
- حارس الشرفة — cold balcony sentinel, railing crown, three floating seats.
- قاضي المدّ — copper diving-helmet tide judge, lightning staff, tide tablets.
- جذر البوار — ash-white root golem, furnace chest, three root arms.

Each warden has idle/move_1/move_2/telegraph/attack/hurt/death_1/death_2/
death_3 frames plus a distinct portrait. The three mobs
(حارس الأرشيف / القاضي الغارق / حارس البوار) each have
idle/move_1/move_2/telegraph/attack/hurt/death frames.

Honest limit: motion frames are registered transforms/tints of each new
master, not separately hand-painted animation poses.

## Code

- `FR_WARDENS[*].file` now points at `btv_boss_warden_<key>`.
- `_boss_portrait_path()` returns distinct warden portraits.
- Tower spawn calls use `btv_boss_almutakabbir` / `btv_boss_qabid_alramad`;
  tower AI syncs frames, facing and feet anchor.
- `_add_monster()` alias map keeps only the three one-to-one starter names.
- `_sync_monster()` tracks horizontal travel with hysteresis and sets
  `flip_h`; vertical/idle movement keeps the last facing.
- `_p17_sync_warden()` wires warden idle/move/telegraph/attack/hurt/death
  frames, facing, echo/flash/death tint and the correct 256px feet anchor.
- `_p17_warden_signature(key, phase)` fires exactly once per phase:
  mirror blink, salt-shell radial volley, flood lanes, forge leap,
  ink-echo desk fire, falling cold seats + wind shove, lightning rails,
  and predicted root grasp. All are telegraphed zones/projectiles;
  weaknesses and the `_bm_` mechanisms are unchanged.

## Tests

New `game/tests/audit_p1_7_test.gd`:

- 18 named bosses → 18 distinct sprite files and byte-distinct idle images.
- Every boss frame exists; tower spawn calls use their own sprites.
- 18 distinct, byte-distinct boss portraits.
- 30 mob types → 30 distinct sprite paths and byte-distinct idle images;
  every mob frame exists.
- Mob facing flips left/right and stays feet-centred.
- Warden telegraph/attack/hurt frames and facing flip both ways.
- Every warden signature fires once in phases 1, 2 and 3, never refires
  in the same phase, and creates telegraph zones/projectiles.

Fail-before: 387 PASS / 42 FAIL.  
Pass-after: **525 PASS / 0 FAIL**, `AUDIT_P1_7 failures=0`, exit 0.

Smoke also gained compact P1-7 identity checks.

## Screenshots

Evidence in `shots-p1-7/` (harness `game/tests/shot_p1_7.gd`):

- `01-new-identities.png` — all 11 new masters.
- `02-warden-nebula-signature.png`
- `03-warden-salt-signature.png`
- `04-warden-anvil-signature.png`
- `05-warden-drowned-signature.png`
- `06-mobs-facing-left-right.png`
- `07-warden-frames.png` — frame contact sheet.

## Final verification

- Godot import: 112 new assets imported, exit 0; `.import` sidecars present.
- `main.gd`, audit test and screenshot harness parse-check clean.
- P1-7 audit: **525 PASS / 0 FAIL** (fail-before 387 PASS / 42 FAIL).
- Screenshots captured under Xvfb at 1600×900 and visually inspected;
  ≤256KB JPG copies sit beside each PNG.
- Full smoke on the shared tree: 668 PASS / 28 FAIL. Every P1-7 and `_bm_`
  smoke check passed. The 28 failures are concurrent P1 work in heavy
  strike, pause, cooking/hotbar, staff casting, Back handling and layout;
  one stale portrait-reuse expectation was updated to the new warden
  portrait after that run. Full smoke must be rerun once the tree is idle.
- No upload and no emulator were used, per task boundaries.
