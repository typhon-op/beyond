# Master Visual Overhaul + Mobile HUD Redesign — 2026-12-29

## Identity rule (Lucas clarification, obeyed)
Dark Fantasy Jinn world/art/identity already created. NO new art direction,
NO new/replacement assets, NO conventional-medieval reinterpretation.
Existing sprites graded in place only; HUD/control redesign preserves
functions, Arabic, mechanics, save compatibility.

## Control team accountability (Lucas: control team doesn't do good job)
- Previous control lead replaced. **Yassine** is now accountable
  Control/Ergonomics lead; **Hajar** independently audits (release gate).
- Independent audit measured every touch target/spacing/overlap.
  Faults found & fixed: swap 44px and drawer toggle 42px below 48px
  touch minimum (now 52/48), drawer buttons overlapping 2px (now 54px
  on 56px centers, 2px clear), pause/save cramped (now 56px),
  boss bar overlapping status card + bonus label (narrowed, bonus hides
  during boss), dialogue overlapping subtitle/combat (moved up/narrower).
- Verified geometry: joystick 136px base/60px knob center (112,764);
  attack 132 visible/148 touch dominant, dodge/heavy 104/116,
  interact 92/103; combat clearances 18–110px, zero overlaps;
  quick bar 4×104×52, 14px gaps; navigation minimap 176 wide,
  inventory/skills 80×60; all targets ≥48px, inside safe area.

## Root causes
- White jagged structures: pale hard-alpha rock/node sprites vs dark
  ground (not missing textures/atlas errors).
- Grey strip/dark patches/checker: tile families with mismatched
  luminance/contrast + hard tile edges + hard biome boundary x=800.
- Flat vegetation/stall clones: hard alpha, no base shade, identical
  tint/flip; clutter decals too saturated.
- Detached shadows: dark ovals alpha up to 0.45, offset from feet.
- HUD crowding: oversized joystick (176) + combat buttons (176/132)
  overlapping, left stack 224 wide, status card 640 wide, subtitle
  bar 740 wide, heavy gilt rings on every button.
- Loot covering hero: 40px frame, tall beam, 17px two-line labels.

## Fixes
- `tools/master_overhaul_pass.py` (309 existing files graded in place):
  all ground tiles contrast-compressed to one luminance family +
  wrap-edge seamless blending; rocks/nodes/signpost highlight-capped
  warm stone + alpha feather + base shade; vegetation feather/base
  shade/desat; market props one warm muted family.
- `game/scripts/main.gd` `_mo_` module + minimap/loot geometry edits:
  compact joystick, combat hierarchy (attack dominant), compact left
  navigation (minimap 176×145, aspect-correct inner 168×101), slim
  status card 542×118, uniform quick bar, narrower subtitle/region/
  popup, unified gold-black button language (thin border, hairline
  ring), +12% hitboxes, wider terrain seam crossfade + soft wash
  patches breaking tile grid, clutter/decals quieted, light pools
  gentler, contact shadows ≤0.30 attached, stall/prop tint variation,
  pale rock/node modulate into palette, loot frame/beam/label smaller,
  boss bar/dialogue de-overlapped. Input behavior, multi-touch,
  touch-layout customization, Arabic text all preserved.
- `game/tests/smoke_test.gd`: expectations updated to redesign spec +
  4 new mo checks (seam/HUD, joystick/hierarchy, no overlap, slim
  card/minimap). No gameplay checks weakened.

## Verification
- Smoke: **failures=0** (526+ PASS).
- Shot cycle 8 scenes at 1536×864 (`shots-master-overhaul/`):
  title/hub/combat/boss/inventory/skills/pause inspected; hub, combat
  and boss before/after compared vs `shots-visual-repair/`.
- Compressed ≤500KB: hub 423KB, combat 357KB (paths below).
- Pre-existing freed-object script error in `_vfq_tick` unchanged
  (not introduced here). No upload/browser/git push (not a repo).

## Remaining honest issues
- Tile pattern repetition still visible in places (existing tile art;
  full fix needs repaint, which Lucas ruled out as new artwork).
- Rock/node silhouettes still grey-jagged in shape, now darker/warm.
- Stalls/crates still flat/repetitive in silhouette (tint-varied only).
- Bushes simpler than hand-painted; hero shadow oval still visible.
- No device proof (banned until final release); ergonomics verified
  by geometry + screenshots, not real thumbs.
