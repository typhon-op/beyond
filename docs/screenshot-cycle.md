# Screenshot Inspect-Fix Cycle — Beyond the Veil

Lucas order: team must inspect screenshots and fix the game in the cycle.
Harness: `game/tests/shot_cycle.gd` (Xvfb windowed render, NOT headless —
dummy renderer captures black). States: title / hub / combat+drops / boss /
inventory / skills / pause-settings. Evidence: `shots-cycle/before/`,
`shots-cycle/after/`, `shots-cycle/contact-before.jpg`, `contact-after.jpg`.
No upload, no browser, no pictures to Lucas unless he asks.

Run:
```
BTV_SHOT_DIR=$PWD/shots-cycle/after xvfb-run -a -s "-screen 0 1600x900x24" \
  godot --path game --resolution 1600x900 -s res://tests/shot_cycle.gd
```

## Issues found by inspection (before) → fixed (after, re-render verified)

1. **Title text duplicated** — baked calligraphy logo/tagline in key art +
   UI labels overlapping it. UI labels now transparent; painted logo is title.
2. **Hero invisible at spawn** — market stall ring (400,720 r150×70) covered
   spawn (400,680). Ring widened/south (400,780 r210×80); hero visible.
3. **Flat beige path rectangles** — new painted cobblestone tile
   `btv_mx_tile_path_v04.png` (128px, `tools/make_path_tile.py`, original
   procedural from ash v05), `_mx_path_line` routed to it.
4. **Inventory icons overflowed slots** — 128px v04 TextureRect minimum size
   inflated past 54×48 frame. `custom_minimum_size=ZERO`, size set post-add.
5. **Menus floated over live HUD/controls** — dim backdrop (`_shot_tick`)
   under service/pause panel, above HUD/touch cluster.
6. **Clock collided top-center** with compass prop/event banner — moved
   under HUD card with outline.
7. **Hotbar tome label clipped** (كتاب → كتا) — button icon + long element
   text removed; short `كتاب ×N`, ctl child icon carries art.
8. **Pause bottom row overflowed panel** (رسوم/لمس/هروب لمقام) — repositioned
   inside panel bounds.
9. **Freed-object cast error** on service close — `is_instance_valid` guard.

Verified in after-shots: drops display item icon + Arabic name + rarity
(سيف العاصفة ملحمي / جوهرة الجمر نادر), boss bar + portrait + v04 boss,
premium ornate controls, inventory icons inside slots, menu dim.

## Remaining gaps vs premium / Vampire's Fall world bar (honest)

- Market stalls, forge/anvil, bridge planks/anchors still pixel-basic vs
  painted characters/tiles — next art pass.
- Minimap flat color blocks; skills menu plain text list; service panel
  large empty bottom half at low item counts.
- Ember ground very saturated/checkered; monster HP bars read detached
  where bodies camouflage into ground.
- Cobble path still slightly regular/egg-like; hand-painted variant set
  would raise it further.
- No device proof (browser banned until final release per Lucas).

Smoke tests: failures=0 after fixes.

## Cycle 2 (next): painted props / minimap / skills icons / ember ground
Evidence: `shots-cycle/before-next/`, `shots-cycle/after-next/`,
`contact-before-next.jpg`, `contact-after-next.jpg`. Generator:
`tools/make_painted_props_sc2.py` (original procedural painting, rerunnable).

1. **Painted stalls/forge/bridge props** — v04 at 4x v01 footprint, routed
   in `_tex`/`_sprite` (`btv_prop_` added, scale x0.25, same footprint):
   merchant stall (muted striped canopy, jars, sacks, lanterns), stone forge
   (hearth, coals/flames, bellows, barrel), anvil on stump with glowing
   workpiece, bridge planks a/b (weathered, nails), bridge rail (posts,
   sagging chain), bridge gate (stone pillars, chain curtain, seal
   medallion), chain anchor (plinth, iron ring, gold pin = weakness read).
2. **Minimap premium** (`_sc2_` module) — muted parchment region palette,
   parchment/contour/compass-rose overlay (`assets/ui/minimap_parchment_sc2.png`),
   gilt inner frame + shadowed border, label pill (ordering fixed after
   inspection: pill covered label text), diamond hero/boss/tower markers,
   gold lit-shrine dots. Overlay/frame/pill sync 1x/2x/hidden in tick.
3. **Skills icons** — 9 painted skill emblems (`btv_icon_skill_*_v04.png`);
   skills menu is now a 3x3 icon-card grid (icon, Arabic name, level, RTL
   XP bar + count, gold border/star on perk-ready), combat-level note,
   perk buttons moved below grid; text body retained hidden for tests.
4. **Ember ground desaturate/dechecker** — ember_rock + scorched_ground
   v05 variants rebuilt from v04: saturation 46%, brightness 82%, contrast
   92%, 42% cross-blend toward common base, sparse muted glow flecks,
   seamless wrap. Mean chroma ~10/255 (smoke check <0.12, measured 0.040).
   Combat/boss shots: dark ash-brown ground, no saturated checkerboard.

Verified: re-rendered hub/combat/boss/skills inspected; smoke failures=0
(+22 sc2 checks). Honest gaps: props are procedural-painted, not
hand-painted; braziers/bank/board/chest still pixel v01; minimap cells
still region blocks under parchment; service panel bottom still empty on
skills at no-perk state; no device proof (banned until final).
