# Vampire's Fall 2 screenshot study (Lucas: show it to the team)

Reference (Steam screenshot, mood/composition only — **original art, no copying**):
painted isometric village, muddy unified ground, timber buildings framing
the hub, forge/shrine focal points, warm torch/forge light vs cool ambient,
clutter (barrels, fences, well), muted desaturated palette, soft shadows.

## Lessons applied to عَتَبَة الرَّماد (_vf2_ module, tools/make_vf2_hub.py)
1. **Unified ground**: mottled ash/brown wash overlay over checker tiles
   (z=-84) breaks the grid, one muddy village floor.
2. **Muted stalls**: merchant stall v05 — bright red/white stripes
   desaturated to worn rust leather + weathered linen (all stalls swapped).
3. **Buildings frame the village**: 3 timber houses (shingled roofs, warm
   windows) along the hub north edge, depth-z so hero walks behind them.
4. **Warm vs cool light**: flickering warm light pools at flame shrine,
   forge, market, merchant, bank over the cool ground wash.
5. **Clutter density**: well, barrel clusters, crate stacks, fence row,
   lantern posts — each with 0.35-alpha contact shadow, depth-z sorted.

## Verification
- Smoke tests failures=0 (+3 vf2 checks: stalls muted, houses+clutter,
  wash+light pools).
- Screenshot cycle rendered locally (shots-cycle/vf2/02-hub.png),
  inspected, iterated (lantern scale, house placement into frame).
- No upload, no browser, no pictures to Lucas.

## Honest gaps
- Props/houses are procedural-painted, not hand-painted VF2 tier.
- Ground still shows tile structure under the wash; cobble path regular.
- Houses are visual only (no collision/doors/interiors).
