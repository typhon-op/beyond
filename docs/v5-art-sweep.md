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

## Worst five — fixed (audit-ranked)
1. Hazard pools invisible: callers resized after chunk registration,
   chunk manager overwrote scale (~8px pools); outer/ink hazards had
   no visual. Now `_v5_tile_pool` tiles 64px v05-variant cells
   registered with correct scale/modulate; outer poison/shade/
   quicksand + all ink pools tiled too.
2. Mob death shrink-pop: death_1..3 were 32-48px v01 vs 128px body.
   Generated 90 death frames v04 (30 species, flatten/fade from
   death master, `tools/make_v5_death_hub.py`); routing prefers v04.
3. mx landmarks (9) — `_v04` generated at 4x (glaze/noise/rim,
   `tools/make_v5_art.py`), `btv_mx_` added to v04 routing in
   `_sprite`/`_tex`, same footprint/anchor.
4. Outer ground identity: salt -> copper-salt v05 family, reed
   alternate marsh water, drowned alternate drowned water
   (`_mx_tile_file`); was parent-region ground tile-for-tile.
5. Hub first-screen props (bank chest/board/desk) v04 4x glaze.
   Plus almarid + qabid underlay/rim/grade (next tier after L4).

## Honest limits
- Landmark silhouettes are still simple shapes; v04 is smoother
  painted surface, not new anatomy. Redraw is the real fix.
- Outer-region ground identity and tile-grid seams remain.
- Binary art (9 landmark + 90 death + 3 hub v04 + 42 boss frames) is local until the
  assets-archive repack; code routing is guarded by existence check,
  so the branch stays correct without it.
- Not premium/final until Lucas device verdict.
