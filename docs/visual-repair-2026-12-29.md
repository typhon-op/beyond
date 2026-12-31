# Complete Visual Repair — Both Screenshots (hub+combat) 2026-12-29

## Root causes
- White jagged structures: pale veg-rock + iron/salt/frost node sprites (near-white, hard alpha) vs dark ground — not missing textures/atlas errors.
- Grey vertical strip + dark patches: hard biome boundary x=800, ash slab tiles much lighter/cooler than scorched tiles; narrow seam crossfade.
- Tile seams/checker: ash vs scorched luminance gap + cobble path ribbon alpha.
- Flat bush stickers: flat green blobs, hard alpha, no base shading/texture.
- Orange sticker patches: ember burn decal too saturated/opaque.
- HUD overlap: iron meter text (16px in 14px bar) over weapon line; status VBox at y=60 under meter.
- Loot covering hero: 48px frame, tall beam, 19px labels.
- Detached dark shadows: contact shadow alpha 0.34-0.45.

## Fixes (source, original assets preserved)
- tools/visual_repair_pass.py: ash/scorched v05 tiles luminance-converged warm; cobble path darkened/desaturated; rock/node/signpost/ash-tree graded into palette; bush speckle+base shade, veg desaturated + alpha feather; detail overlays + ember decal quieted.
- game/scripts/main.gd _vr_ module: widened seam crossfade (640-1024), unified prop/veg grade + LINEAR filtering, path alpha 0.62, decal alpha 0.42, softer shadows (0.24/0.32), hero warm read, slimmer status card, VBox below meter, meter text 10px, minimap quieter; loot frame/beam/label smaller; light pools gentler; combat buttons idle 0.72.
- game/tests/smoke_test.gd: 3 vr checks + updated opacity/shadow expectations.

## Verification
- Shot cycle 7 scenes at 1536x864 (shots-visual-repair/): title/hub/combat/boss/inventory/skills/pause. Hub+combat inspected before/after; HUD overlap fixed, loot smaller, orange decals integrated, terrain seam softened.
- Smoke: 523 PASS, failures=0.
- Before (1536x864, <=500KB): shots-visual-repair/before-hub-500kb.jpg, before-combat-500kb.jpg
- After (1536x864, <=500KB): shots-visual-repair/after-hub-500kb.jpg (394KB), after-combat-500kb.jpg (344KB) — SEND THESE TWO TO LUCAS.
- No upload/browser. Pre-existing freed-object script errors in shot cycle unchanged.

## Remaining honest issues
Iron-node/rock sprites still grey-jagged in silhouette (needs hand-painted repaint); cobble-vs-slab tile families still visible in places; bushes simpler than hand-painted; top HUD card still larger than competitor; no device proof (banned until final).
