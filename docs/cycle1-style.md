# Cycle 1 Style Sheet — Beyond the Veil (ما وراء الحِجاب)
Design team: Yasmina, Omar, Salma, Youssef, Zineb (same role, batches divided). Briefs only — no final art in this document.
Direction: dark mythic pixel art, Curse of Aros readability + Elden Ring mood. Original art only.

## Palette (locked for Cycle 1)
### Core
- Charcoal deep: `#1B1E24` (void/shadow base)
- Charcoal mid: `#2A2E36` (stone shadow, UI panels)
- Ash grey dark: `#4A4A4F` (ruined stone)
- Ash grey light: `#8A8D93` (ash ground, highlights)
- Bone pale: `#D8D2C4` (text, bone, cloth highlights)
- Dark copper: `#8C5A2B` (copper, wood warm, UI trim)
- Copper bright: `#C47F42` (copper highlight, dinars)
- Cold blue flame: `#6FC7E8` (resting flame, shrine light)
- Cold blue deep: `#2E6E9E` (flame shadow, night accents)
- Ember orange: `#E86A2C` (ember, fire hazard)
- Ember yellow: `#F2B544` (ember core, sparks)
- Blood rust: `#7A2E22` (danger, rust, HP accents)
- HP red: `#C0392B` | Stamina green: `#5E9E4E` | Meter iron: `#B9C4CC`
### وادي الجمر additions
- Scorched ground: `#3A2A24`, cracked ember vein: `#FF7A33`, smoke: `#5A4A44` (alpha), lava glow: `#FF9A3C`
### Rules
- Max ~16 colors per sprite; no pure black `#000000` (use charcoal), no pure white (use bone).
- Cold blue = safety/rest; ember orange = danger/heat. Never swap meanings.
- Silhouette first: every sprite readable as solid charcoal shape at 1x.
- 1px darker outline (charcoal) on characters/monsters/icons; tiles no outline, value contrast instead.
- Light source top-left; consistent across all assets.

## Technical specs
- Tiles: 32×32 px, seamless edges, PNG, no transparency (except overlay decals: cracks, ash drifts, ember patches — transparent PNG).
- Characters: 32×48 px frames, feet at bottom center (anchor x=16, y=48), 4 directions (down/up/left/right), idle 2 frames + walk 4 frames minimum, transparent PNG sprite sheet, no padding drift.
- Monsters: fit 32×32 (small) or 32×48 (humanoid); boss حارس الجسر later 64×64. Idle + move + attack telegraph frame.
- Icons: 32×32 px, transparent PNG, readable at actual size, 1px outline, single focal shape, no text inside icon.
- Props/resources: 32×32 or 32×64 (trees), anchor bottom center.
- Export: PNG, nearest-neighbor scaling in Godot (no filtering blur). Deliver @1x only; engine scales.
- Every asset checked at 1x, 2x, 4x and on dark + light backgrounds before handoff to Amine.

## Hero brief — ordinary human smith
- Readable silhouette: broad shoulders, rolled sleeves, leather apron, hammer in hand (tool first, weapon second), headscarf/cloth wrap, satchel. No armor, no cape, no glowing eyes — he is ordinary.
- Palette: bone cloth shirt, dark copper apron `#8C5A2B`, charcoal trousers, skin warm tan, hammer cold iron `#B9C4CC` (brightest point = cold iron theme).
- Animations Cycle 1: idle, walk 4-dir, hold-attack swing (2 frames), mine, chop, hurt flash frame, death fall.
- Weapon variants later share same body; hammer → sword/spear/staff silhouettes must read at 32×48.

## Hub عَتَبَة الرَّماد tile/prop list
Tiles: ash ground (3 variants), cracked stone circle, ruined stone floor, broken wall (straight/corner/end), rubble, dead ash tree, blue flame brazier (animated 4f), crafting anvil + forge, bank chest, Board of Whispers board, merchant stall, fisher dead pool edge, shrine stone, path stones, ash drift decals, ember crack decals.
NPC sprites (32×48, idle+walk or idle-only if stationary): رَاسِف (gatekeeper, staff, hooded), قَطِير (chained Jinn smith, larger, ember cracks), بَرْبُور (fisher, rod, hunched), شُعَاع (merchant, packs, lantern).

## وادي الجمر tile/prop list
Tiles: scorched ground (3 variants), ember vein ground, lava/ember pool (animated 4f), basalt rock, bridge planks + bridge posts, ash dune, burnt tree, smoke vent (animated), hazard ember patch (telegraph decal), copper ore rock, cold iron ore rock, ash wood tree, shrine/flame point.
Transition set: ash ground → scorched ground edge tiles (all directions + corners).

## HUD / inventory icon list (Arabic RTL)
Layout note: RTL — HP/stamina top-right, minimap top-left, hotbar bottom-center (potions/lantern/food), thumbstick bottom-left, attack bottom-right; text right-aligned; icons mirror where directional (arrows/back).
Icons 32×32: HP heart/flask, stamina, Clay/Iron Meter, dinar (copper coin), inventory bag, character/stats, skills book, map, settings gear, potion (red), lantern (brass), food (cooked fish), hammer, pickaxe, axe, fishing rod, sword (slashing), mace (blunt), spear (piercing), staff + tome, shield, shard (Seal Shard, cold blue), shrine flame, quest/board scroll, bank chest, close/back arrows (RTL-mirrored).
Item icons Cycle 1: cold iron ore, salted copper ore, ash wood log, ember, raw fish, cooked fish, copper dinar, الفانوس النحاسي, مطرقة الحديد البارد, shard.

## Monster / resource sprite list (Cycle 1)
Monsters (Hamza stats; telegraph frame mandatory):
1. Ember imp (32×32) — fast melee, ember palette.
2. Ash hound (32×32) — charger, ash/charcoal, ember eyes.
3. Smoke wisp (32×32) — ranged, translucent smoke, cold blue core weak point.
Resources: cold iron node, copper node, ash wood tree, fishing pool sparkle, ember patch hazard.
All monsters: idle/move/attack-telegraph/hurt/death (dissolve to ash, 3f).

## Batch division (five designers, same role)
- Yasmina: palette/style enforcement + hero sprite + animations.
- Omar: hub tiles/props + transition set.
- Salma: HUD/inventory/item icons + RTL layout mock.
- Youssef: وادي الجمر tiles/props + resource nodes.
- Zineb: monsters + NPC sprites.
Cross-check: each designer reviews one other's batch at 1x before Amine integration; Muse CEO final quality bar; Hajar audits.

## Naming conventions
`btv_<category>_<name>_<variant>_v01.png`
Categories: tile, prop, char, npc, mon, icon, ui, fx.
Examples: `btv_tile_ash_ground_a_v01.png`, `btv_char_hero_walk_down_v01.png`, `btv_icon_shard_v01.png`, `btv_mon_ember_imp_idle_v01.png`.
Sheets: `btv_char_hero_sheet_v01.png` + frame size noted in delivery note. No silent overwrites — bump version. Folders: `assets/tiles/`, `assets/characters/`, `assets/icons/`, `assets/monsters/`, `assets/ui/`.
