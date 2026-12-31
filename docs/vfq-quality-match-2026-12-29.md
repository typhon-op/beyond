# VF Quality Match Pass — 2026-12-29 (Lucas: NPCs incomplete, mobs not top-down, match competitor)

## Root causes found
1. **NPCs incomplete**: v04 slicing matting (`lum>=52`) ate dark robes/legs against the near-black sheet — Rasif shredded, Qatir/Barbur/Shuaa/Hajar/hero legs missing. Source sheet bodies were complete.
2. **Mobs not top-down + floating**: v04 mob/boss art is side/front concept pose; plus `_sync_monster` anchored sprites at `texture_height*2` (256px) instead of displayed height (64px) — mobs floated far above their logical position/shadow.

## Fixes (original art only, identity/mechanics/Arabic preserved)
- `tools/fix_npc_mob_topdown.py`: hero+6 NPCs re-matted with row-silhouette fill + dark-slab removal + outline, complete heads/arms/legs/clothing, feet at canvas bottom (54 frames regenerated incl. hero walk/attack/hurt/death).
- All 279 mob/boss/pet/mount v04 frames: 3/4 top-down foreshorten (Y×0.80), top-light gradient, dark outline, feet bottom-center. NOTE: do not re-run mob section (guarded by SKIP_MOBS) or it double-squashes.
- 6 new original vegetation sprites (grass×2, flowers, rock, bush, moss), muted to ash-medieval palette.
- `main.gd` `_vfq_` module: hero/NPC/town-NPC/mob scale 0.62 complete-body world scale, feet anchoring, contact shadows (alpha 0.34), Y-sort by feet; deterministic vegetation/rock/moss scatter (~42% of 110px cells, hub+valley+7 town areas, moss soft-ground patches break tile grid); monster anchor bug fixed.
- HUD: large circular ornate cluster enlarged (attack 176, dodge 132, heavy 124, interact 112, within safe margins, no overlaps), status card more transparent (minimal top).

## Ours vs Vampire's Fall reference
| Aspect | Reference | Ours now | Gap |
|---|---|---|---|
| Characters | small, complete, readable | complete bodies, 0.62 world scale, shadows | painted front pose, not true 3/4 walk cycles |
| Mobs | top-down, grounded | foreshortened 3/4, feet+shadow grounded | still derived from concept pose, not hand-painted top-down |
| Vegetation | dense flowers/rocks | dense scatter all towns/hub | procedural sprites simpler than hand-painted |
| Ground | soft, no tiles | moss/wash/detail soften grid | tile families still visible in places |
| HUD | big round buttons, minimal top | big ornate cluster, slimmer card | top card + minimap still larger than reference |

## Verification
- Screenshot cycle 8 shots 1600×900 (`shots-vfq/`): hub (hero/Shuaa/Qatir complete, vegetation, big buttons), combat (crabs/eye grounded with shadows), boss (foreshortened, grounded).
- Smoke: **failures=0** (4 new vfq checks: vegetation count, hero scale, NPC scale, attack button size).
- Compressed for Lucas: `shots-vfq/02-hub-500kb.jpg` (423KB), `shots-vfq/03-combat-500kb.jpg` (386KB).
- No upload/browser. Pre-existing freed-object script error in shot cycle unchanged.

## Remaining honest gaps
True hand-painted 3/4 top-down mob/boss/NPC animation sets; cobble-vs-slab ground repaint; bush sprites still blobby; top HUD card still big; no device proof (banned until final).
