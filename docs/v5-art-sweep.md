# V5 Art Sweep — 16 regions, 18 bosses (2027-01-02)

Improvement plan Stage 2 V5. Builds on `docs/l4-art-sweep.md`.
Screenshots team-only: `shots-v5/landmarks-before-after.jpg`,
`shots-v5/bosses-before-after.jpg` (inspected, none sent to Lucas).

## State found
- 16 regions: v05 painted ground everywhere; no flat cartoon ground.
  Remaining flat reads: faint tile grid desert/salt, outer bands
  (nebula/salt/reed/anvil/canyon/balcony/drowned) reuse parent ground
  and core props, primitive prop silhouettes.
- 18 bosses: painted v04; wardens true painted, story/tower/bridge
  painted detail over darker fill. L4 fixed worst five.
- Hazard pools (poison/shade/quicksand): one 32px sprite stretched
  over the whole rect — flat rectangle decal.
- mx landmarks: 32–64px v01 scaled 3.5–4x, and `btv_mx_` was missing
  from the v01→v04 routing lists, so they could never upgrade.

## Worst five — fixed
1. Poison pools — tiled 64px cells, painted v05 variants (`_v5_tile_pool`).
2. Shade pools — same tiling.
3. Quicksand — same tiling.
4. mx landmarks (9) — `_v04` generated at 4x (glaze/noise/rim,
   `tools/make_v5_art.py`), `btv_mx_` added to v04 routing in
   `_sprite`/`_tex`, same footprint/anchor.
5. almarid المارِد + qabid_alramad قابض الرماد — closing underlay,
   rim, grade (next tier after L4 worst five; originals `shots-v5/before/`).

## Honest limits
- Landmark silhouettes are still simple shapes; v04 is smoother
  painted surface, not new anatomy. Redraw is the real fix.
- Outer-region ground identity and tile-grid seams remain.
- Binary art (9 landmark v04 + 42 boss frames) is local until the
  assets-archive repack; code routing is guarded by existence check,
  so the branch stays correct without it.
- Not premium/final until Lucas device verdict.
