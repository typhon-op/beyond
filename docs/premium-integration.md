# Premium Integration (local only, no upload/browser)
- Generator: tools/slice_premium_v04.py (deterministic, re-runnable)
- Bosses: 10 painted v04 idle sliced 5x2, bg flood-removed, 256px; derived attack(slash arc)/hurt(red)/telegraph(ring)/death(ash-desat)/move(bob) frames = 90 sprites. Routed in _tex/_sprite (v01->v04, scale x0.25, linear filter).
- Portraits: hero + 6 NPC + 10 boss framed/alpha portraits in game/assets/ui/; hero portrait in HUD, Rasif portrait in dialogue box.
- Weapons: 13 v04 icons sliced (hammers/sword/spear/bow/staves/tomes) 128px.
- Tiles: 8 biome panels from premium sheet -> seamless 128px a/b/c variants + aliases (ash/ember/forest/marsh/sand/ice/drowned/void), routed v01->v04 scale x0.25, procedural outer ground scale fixed.
- VFX: 23 premium 128px (hit/ember/nova/lightning/frost/poison/void/heal/projectiles x8) routed v01->v04.
- Balance sim: tools/balance_sim_premium.py. Kings TTK 1.85-3.51m weakness (healthy, no sponge). Wardens 1.48-2.93m; nebula/salt/reed HP +20% (3120/4080/3600) -> ~1.8-2.4m.
- Verification: Godot import exit 0; smoke tests pass incl. 5 new premium checks; headless runtime exit 0.
## Gaps
- Boss attack/move frames derived from idle (not true painted animation); hero/NPC/mobs/pets/mounts in-world remain v02 (v04 = portraits only, no directional frames).
- Tile panels estimated crop from concept sheet; seams cross-blended, not hand-authored autotiles; props/icons sheet not sliced (labels baked).
- Weapon icons not yet wired into inventory/hotbar UI (assets ready); boss portrait not in boss bar.
- Alpha bg removal may halo on dark silhouettes; needs device screenshot verdict (banned until final release).
- Balance sim only; boss fun/TTK unplaytested on device.

## Blockers pass (local only, no upload/browser)
- In-world v04: tools/slice_premium_v04_inworld.py -> 243 sprites. Hero 35 frames
  (idle/walk/attack x4 dirs derived flip/darken + hurt/chop/mine/death), 6 NPC x3 idle,
  27 mobs x6 (6 painted cells direct, 21 tint-derived from painted bases), 5 pets, 4 mounts.
  Routed _tex/_sprite char/npc/mon/pet/mount v01+v02 -> v04, same footprint (128x192/128x128).
- Matting fix: silhouette-fill (close+hole-fill+largest component) replaced dark-flood in
  BOTH slicers; hero opaque alpha 5% -> 26%, boss/weapon/portrait alpha regenerated too.
  Edge fringe/halo still possible; device screenshot verdict still banned until final.
- Weapon icons wired: HUD equipped-weapon icon (refreshes in _update_hud, all 30 weapons
  mapped, cousins share painted icon), hotbar tome button icon. Boss portrait in boss bar:
  _boss_portrait_path by Arabic name (10 kings/tower + 8 wardens), synced per-frame.
- Balance sims: tools/balance_sim_blockers.py (live tables: 30 weapons/30 mob types).
  Mob TTK median early 33.6s (late-region mobs vs starter weapon = soft difficulty by design),
  mid 7.7s, late 5.0s; iron_bear outlier 33.9s even late (hp1500/def40/shield80, elite).
  Kings TTK weakness 1.85-3.51m, wardens 1.48-2.93m (premium sim). Simulation only.
- Perf headless: import 21.9s exit 0; smoke failures=0 (+8 blocker checks) 18.4s wall;
  runtime --quit-after 600 exit 0, 16.0s wall / 5.5s user (startup+world build dominated;
  headless dummy renderer, NOT phone GPU proof). Sprites 1284 files 17.0MB, v04 428/13.7MB,
  ~48MB decoded if all resident; texture_cache cap 512 evict-64 bounds residency.
## Remaining gaps
- Derived frames/tints are not true painted animation/directional art; up-facing hero is
  darkened front pose. Props/icons sheet still unsliced. Inventory list itself still text
  (icons in HUD/hotbar). No device touch/perf/boss-fun proof; Hajar gate still FAIL final.

## Polish pass (local only, no upload/browser)
- Inventory icons: _polish_inventory_grid replaces text list — 14x3 icon grid,
  equipped gold frame/star, counts, _polish_item_icon maps items/weapons/tomes/
  fish/food/armor/gems (cousin fallbacks), cleared on service close.
- iron_bear outlier: hp1500/def40/shield80 -> hp820/def25/shield35 (dmg46/xp900
  kept). Sim: late TTK 33.9s -> ~15.5s, mid 52.1 -> ~24s; no longer max at any tier.
- Alpha fringe: tools/defringe_v04.py — 375/452 v04 images (opaque tiles/title
  skipped), alpha erode 1px + feather + interior colour bleed into edge px.
  NOT idempotent: run once per regenerated sheet.
- Texture budget: _tex LRU byte budget by quality (low48/medium72/high112MB,
  count cap 384/640, mipmaps +34% accounted); v04 .import mipmaps enabled
  (428 sprites) for 256->64 downscale shimmer/perf.
- Boss ceremony: central detection via boss bar (all kings/wardens/tower) —
  letterbox + portrait band intro, phase-change, defeat, shard fanfare.
- Tests: +9 polish checks, smoke failures=0 (one flaky 7-fail run on re-run,
  clean before/after; pre-existing rng sensitivity). Headless runtime exit 0.

## Tiles & Drops pass (_td_)
- v05 tiles: 8 variants/biome derived from painted v04 (transform/grade/detail/seamless), hash-picked per position + tint; detail overlay decals (crack/pebbles/rubble/scorch/sparkle/bones/motes/tufts/reeds) ~30% density; transition alpha blends at biome borders only.
- Drops display the item: icon in rarity frame, Arabic name/count/rarity label, rarity beam+glow, bob, magnet pickup; monster + boss loot converted via inventory-diff; save-flush anti-loss.
- Gaps: variants derived from v04 concept tiles (not new hand-painted biomes); gather/shop/secret loot still instant-grant with HUD text; drop visuals unverified on device (browser banned until final).
