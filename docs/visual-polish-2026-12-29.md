# Visual Polish Pass — 2026-12-29 (Lucas order)

Reference: hub screenshot `shots-idea/02-hub.png` (1600×900). Same scene/resolution
before/after in `shots-visual-polish/` (compressed ≤500KB JPGs prepared, not sent).

## Root causes found in pipeline
- Ground checkerboard: per-tile tint range 0.90–1.06 × 8 variants with uneven
  mean luminance; detail overlays on 30% of tiles at alpha 0.55–0.95 (sparkle noise).
- Hard east seam: hub ground wash ended abruptly before scorched ground.
- White placeholders: ash-tree / salt / frost / iron node art and blank signpost
  board rendered near-white against the muted world.
- Identical stall clones in a ring; houses/fence oversized vs stalls/NPCs.
- Stray red bars: monster HP bars visible at full HP, even at screen edge.
- HUD: iron-meter text overlapped weapon line; seal pips clipped toward edge;
  bonus-region label unreadable over bright ground; minimap roads/water too loud.
- Lighting: warm pools + fog too strong; worn paths read as bright ribbons.

## Fixes (source, not overlays)
Assets (`tools/visual_polish_pass.py`, original art graded in place):
- 120 ground tiles / 15 biomes: per-biome luminance normalization, contrast
  compression, desaturation, wrap-edge blend (seamless tiling).
- 10 detail overlays quieted (alpha ×0.62, desaturated); hub wash softened.
- Stall/fence/crates/barrels/lantern/houses/well/shrine/brazier unified warm
  muted grade; signpost board wood-graded; cobble path tile muted toward ash.

Code (`game/scripts/main.gd`):
- Tile tint narrowed to 0.975–1.015; detail density 30%→14%, alpha 0.30–0.49;
  biome transition crossfade 0.38→0.50; path tiles alpha 0.82 warm tint.
- Pale node types graded into world palette + LINEAR filtering.
- Stall ring: varied flip/tint/scale, wider spacing; houses 0.92→0.80,
  fence 1.0→0.88 and grounded lower.
- Monster HP bars only when damaged.
- Hero warm visibility tint (also fixed cosmetics reset overwriting it),
  contact shadow alpha 0.35→0.45.
- Hub wash extended east with alpha fade (no hard seam); light pools
  0.32→0.22; fog density reduced; worn-path alpha/brightness reduced.
- HUD: meter text inside meter bar (12px), status VBox fit, seal pips moved
  clear of card/edge, bonus label outlined, minimap roads/water/buildings
  quieted. Arabic text, mechanics, controls, camera unchanged.

Tests (`game/tests/smoke_test.gd`): hero-shadow expectation updated to 0.45;
3 new visual-polish checks.

## Verification
- Shot cycle 7 scenes (title/hub/combat/boss/inventory/skills/pause) at
  1600×900, before vs after hub compared; combat checked for regressions.
- Smoke: **516 PASS, failures=0**.
- No upload, no browser test, no pictures sent to Lucas.

## Remaining visual issues (honest)
- Cobble path vs stone-slab ground families still contrast more than ideal;
  full hand-painted ground repaint is an art-stage task, not a grade fix.
- Crates still read flatter than barrels/stalls; signpost board still pale.
- Timber houses sit north of the hub frame; not visible in spawn shot.
- One pre-existing `SCRIPT ERROR: Trying to cast a freed object` during shot
  cycle inventory transition (present before this pass).
- No device proof (browser/device tests banned until final release);
  phone performance/balance still untested. Hajar final gate unchanged:
  local PASS, true final FAIL on evidence only.
- Not a git repo, so no commit; changes are in workspace files above.
