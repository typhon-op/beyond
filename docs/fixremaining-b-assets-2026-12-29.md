# Task B-assets — boss frames / biome tiles / item icons (2026-12-29)

Backup (all 170 overwritten originals + manifest.json with before/after sha256): `backups/fixremaining-b-20261229T152142Z/` (171 files incl. manifest). Re-runnable deterministic pass: `tools/fixremaining_b_assets.py`. All art procedurally derived from existing original painted frames/icons/tiles — honestly NOT hand-painted; no copied/external assets. No main.gd edits, no upload/browser.

## 1. Boss move/death frames (50 files overwritten, same names)

Audit before: for all 10 bosses `move_1_v04` was byte-identical to `idle_v04`; `move_2_v04` near-identical for 6/10 (max channel diff <=5 for albanna/alghawwas/nassaj_alzill/qalb_aljidhr); `death_1/2/3_v04` were one identical grey pose x3. Code never referenced move frames; death used only death_2.

Now per boss (256x256, feet anchored): move_1 = stride-A lean/squash/lower-body step + ash ghost; move_2 = stride-B opposite lean/stretch/bob + ghost; death_1 = recoil tilt + desat/darken; death_2 = ash pose toppling + squash; death_3 = collapsed ash heap (0.52 squash, widen, dissolve, ash mound). Verified: 6 unique hashes per boss (idle/move1/move2/death1/2/3), consecutive-frame diff 16.5k-26.4k px (>8/255) per boss. Contact sheets inspected locally.

- albanna: `btv_boss_albanna_move_1_v04.png`, `btv_boss_albanna_move_2_v04.png`, `btv_boss_albanna_death_1_v04.png`, `btv_boss_albanna_death_2_v04.png`, `btv_boss_albanna_death_3_v04.png`
- alghawwas: `btv_boss_alghawwas_move_1_v04.png`, `btv_boss_alghawwas_move_2_v04.png`, `btv_boss_alghawwas_death_1_v04.png`, `btv_boss_alghawwas_death_2_v04.png`, `btv_boss_alghawwas_death_3_v04.png`
- almalik_alsabi: `btv_boss_almalik_alsabi_move_1_v04.png`, `btv_boss_almalik_alsabi_move_2_v04.png`, `btv_boss_almalik_alsabi_death_1_v04.png`, `btv_boss_almalik_alsabi_death_2_v04.png`, `btv_boss_almalik_alsabi_death_3_v04.png`
- almarid: `btv_boss_almarid_move_1_v04.png`, `btv_boss_almarid_move_2_v04.png`, `btv_boss_almarid_death_1_v04.png`, `btv_boss_almarid_death_2_v04.png`, `btv_boss_almarid_death_3_v04.png`
- almutakabbir: `btv_boss_almutakabbir_move_1_v04.png`, `btv_boss_almutakabbir_move_2_v04.png`, `btv_boss_almutakabbir_death_1_v04.png`, `btv_boss_almutakabbir_death_2_v04.png`, `btv_boss_almutakabbir_death_3_v04.png`
- haris_aljisr: `btv_boss_haris_aljisr_move_1_v04.png`, `btv_boss_haris_aljisr_move_2_v04.png`, `btv_boss_haris_aljisr_death_1_v04.png`, `btv_boss_haris_aljisr_death_2_v04.png`, `btv_boss_haris_aljisr_death_3_v04.png`
- katib_alahd: `btv_boss_katib_alahd_move_1_v04.png`, `btv_boss_katib_alahd_move_2_v04.png`, `btv_boss_katib_alahd_death_1_v04.png`, `btv_boss_katib_alahd_death_2_v04.png`, `btv_boss_katib_alahd_death_3_v04.png`
- nassaj_alzill: `btv_boss_nassaj_alzill_move_1_v04.png`, `btv_boss_nassaj_alzill_move_2_v04.png`, `btv_boss_nassaj_alzill_death_1_v04.png`, `btv_boss_nassaj_alzill_death_2_v04.png`, `btv_boss_nassaj_alzill_death_3_v04.png`
- qabid_alramad: `btv_boss_qabid_alramad_move_1_v04.png`, `btv_boss_qabid_alramad_move_2_v04.png`, `btv_boss_qabid_alramad_death_1_v04.png`, `btv_boss_qabid_alramad_death_2_v04.png`, `btv_boss_qabid_alramad_death_3_v04.png`
- qalb_aljidhr: `btv_boss_qalb_aljidhr_move_1_v04.png`, `btv_boss_qalb_aljidhr_move_2_v04.png`, `btv_boss_qalb_aljidhr_death_1_v04.png`, `btv_boss_qalb_aljidhr_death_2_v04.png`, `btv_boss_qalb_aljidhr_death_3_v04.png`

WIRING NEEDED (code agent): in boss chase states alternate `%s_move_1_v01.png`/`%s_move_2_v01.png` (~280ms, like mobs; _tex upgrades v01->v04, works even where no v01 file exists); on death sequence death_1->death_2->death_3 over ~0.9s and hold death_3 (currently only death_2 is set). Applies to haris_aljisr bespoke boss + generic def bosses + wardens reusing boss files.

## 2. Biome tiles (120 files overwritten, same names)

15 biomes x 8 variants `btv_tile_<biome>_<a-h>_v05.png` (128x128). Pass: per-variant toroidal roll (breaks aligned slab/frame motif), FFT low-frequency attenuation (frame/vignette flatten, DC kept = mean luminance exact), unique zero-mean periodic grain per biome (decorrelates duplicated bases), shared-edge profile blend (cross-variant seams). No wiring change.

| biome | mean lum before->after | frame center-edge before->after | cross-variant seam before->after | internal grad after |
|---|---|---|---|---|
| ash_ground | 68.78->68.78 | 4.15->0.58 | 2.35->1.73 | 3.35 |
| scorched_ground | 49.07->49.07 | 4.15->0.44 | 1.69->0.99 | 1.88 |
| forest_ground | 30.32->30.32 | 4.09->0.66 | 3.87->2.81 | 4.91 |
| marsh_mud | 41.0->41.0 | 1.77->0.63 | 5.13->3.03 | 4.68 |
| marsh_water | 39.67->39.67 | 1.52->0.7 | 4.92->2.7 | 4.66 |
| drowned_water | 44.01->44.01 | 4.47->0.48 | 4.18->2.75 | 5.47 |
| sand | 113.73->113.73 | 7.11->1.33 | 6.33->3.41 | 5.34 |
| copper_salt_ground | 38.54->38.54 | 0.82->0.71 | 4.51->2.91 | 4.48 |
| ice | 109.94->109.94 | 5.86->1.36 | 6.54->4.18 | 7.05 |
| frost_rock | 106.97->106.97 | 6.25->1.32 | 6.75->3.37 | 6.82 |
| iron_stone | 44.41->44.41 | 3.83->0.76 | 4.31->2.72 | 5.57 |
| ember_rock | 29.71->29.71 | 5.02->0.45 | 1.95->1.31 | 2.28 |
| drowned_stone | 43.68->43.68 | 3.96->0.36 | 4.7->3.43 | 5.43 |
| void_floor | 38.44->38.44 | 4.31->0.81 | 5.23->3.59 | 6.06 |
| waste_ash | 74.27->74.27 | 6.39->1.31 | 4.93->3.33 | 5.8 |

Wrap seam after: 0.82-4.60 (all below internal gradient; before was 0.0 = duplicated edge column). Duplicated-base luminance correlation (variant a): ash/waste 0.645->0.545, scorched/ember 0.585->0.342, ice/frost_rock 0.684->0.648. Mosaic contact sheet inspected: aligned grid/frame gone; sporadic slab dashes remain as texture.

## 3. Item icons — 60 generic fallbacks (60 new files)

Audit: ITEM_AR items falling to generic branches in `_polish_item_icon` = exactly 60 (mat_->ore 23, armor/helm_->perk_defence 17, fish_ 8, food_ 8, inventory 4). New 128x128 bronze/iron/gold medallions: inner glyph derived from a semantically-near existing icon, target-hue graded, distinguishing badge (flame/snow/diamond/eye/...) + ring tint. 60/60 unique hashes. WIRING NEEDED (code agent): at top of `_polish_item_icon`, `var p := "res://assets/sprites/btv_icon_item_%s_v04.png" % id; if ResourceLoader.exists(p): return p` — covers all 60 by naming convention. New PNGs need Godot import (.import generated on import).

| item | new file | derived from | badge |
|---|---|---|---|
| mat_warm_ash | `btv_icon_item_mat_warm_ash_v04.png` | btv_icon_shard_v04.png | flame |
| mat_smoke_thread | `btv_icon_item_mat_smoke_thread_v04.png` | btv_icon_shadow_silk_v04.png | crescent |
| mat_ember_iron | `btv_icon_item_mat_ember_iron_v04.png` | btv_icon_ore_v04.png | flame |
| mat_cold_iron_bar | `btv_icon_item_mat_cold_iron_bar_v04.png` | btv_icon_ore_v04.png | bar |
| mat_salt | `btv_icon_item_mat_salt_v04.png` | btv_icon_mud_pearl_v04.png | diamond |
| mat_palm_wood | `btv_icon_item_mat_palm_wood_v04.png` | btv_icon_wood_v04.png | leaf |
| mat_sand_hide | `btv_icon_item_mat_sand_hide_v04.png` | btv_icon_shade_cloth_v04.png | triangle |
| mat_frost_wood | `btv_icon_item_mat_frost_wood_v04.png` | btv_icon_darkwood_v04.png | snow |
| mat_iron_fang | `btv_icon_item_mat_iron_fang_v04.png` | btv_icon_seal_nail_v04.png | triangle |
| mat_cold_chisel | `btv_icon_item_mat_cold_chisel_v04.png` | btv_icon_seal_nail_v04.png | bar |
| mat_drowned_wood | `btv_icon_item_mat_drowned_wood_v04.png` | btv_icon_darkwood_v04.png | drop |
| mat_sealed_hide | `btv_icon_item_mat_sealed_hide_v04.png` | btv_icon_shade_cloth_v04.png | ring |
| mat_lightning_scale | `btv_icon_item_mat_lightning_scale_v04.png` | btv_icon_pristine_gem_v04.png | star |
| mat_void_wood | `btv_icon_item_mat_void_wood_v04.png` | btv_icon_darkwood_v04.png | diamond |
| mat_void_thread | `btv_icon_item_mat_void_thread_v04.png` | btv_icon_shadow_silk_v04.png | diamond |
| mat_whisper_page | `btv_icon_item_mat_whisper_page_v04.png` | btv_icon_contract_page_v04.png | crescent |
| mat_waste_ash | `btv_icon_item_mat_waste_ash_v04.png` | btv_icon_shard_v04.png | ring |
| mat_root_heart | `btv_icon_item_mat_root_heart_v04.png` | btv_icon_heat_heart_v04.png | leaf |
| mat_mirror_crystal | `btv_icon_item_mat_mirror_crystal_v04.png` | btv_icon_ice_crystal_v04.png | eye |
| mat_salt_brine | `btv_icon_item_mat_salt_brine_v04.png` | btv_icon_water_flask_v04.png | drop |
| mat_reed_silk | `btv_icon_item_mat_reed_silk_v04.png` | btv_icon_reed_v04.png | leaf |
| mat_tide_ink | `btv_icon_item_mat_tide_ink_v04.png` | btv_icon_contract_page_v04.png | drop |
| mat_root_small_heart | `btv_icon_item_mat_root_small_heart_v04.png` | btv_icon_fruit_ash_v04.png | leaf |
| chain_cold | `btv_icon_item_chain_cold_v04.png` | btv_icon_seal_nail_v04.png | ring |
| scrap_copper | `btv_icon_item_scrap_copper_v04.png` | btv_icon_ore_v04.png | cross |
| item_mirage_lens | `btv_icon_item_item_mirage_lens_v04.png` | btv_icon_mud_pearl_v04.png | eye |
| item_pet_food | `btv_icon_item_item_pet_food_v04.png` | btv_icon_fruit_ash_v04.png | star |
| fish_ash | `btv_icon_item_fish_ash_v04.png` | btv_icon_fish_raw_v04.png | ring |
| fish_smoke | `btv_icon_item_fish_smoke_v04.png` | btv_icon_fish_raw_v04.png | crescent |
| fish_memory | `btv_icon_item_fish_memory_v04.png` | btv_icon_fish_raw_v04.png | eye |
| fish_copper | `btv_icon_item_fish_copper_v04.png` | btv_icon_fish_copper_v04.png | cross |
| fish_mirage | `btv_icon_item_fish_mirage_v04.png` | btv_icon_fish_raw_v04.png | diamond |
| fish_ice | `btv_icon_item_fish_ice_v04.png` | btv_icon_fish_raw_v04.png | snow |
| fish_lightning | `btv_icon_item_fish_lightning_v04.png` | btv_icon_fish_raw_v04.png | star |
| fish_veil | `btv_icon_item_fish_veil_v04.png` | btv_icon_fish_raw_v04.png | crescent |
| food_ash_fish | `btv_icon_item_food_ash_fish_v04.png` | btv_icon_fish_cooked_v04.png | ring |
| food_smoke_fish | `btv_icon_item_food_smoke_fish_v04.png` | btv_icon_fish_cooked_v04.png | crescent |
| food_salt_cure | `btv_icon_item_food_salt_cure_v04.png` | btv_icon_fish_cooked_v04.png | diamond |
| food_ash_date | `btv_icon_item_food_ash_date_v04.png` | btv_icon_fruit_ash_v04.png | leaf |
| food_stuffed_date | `btv_icon_item_food_stuffed_date_v04.png` | btv_icon_fruit_ash_v04.png | star |
| food_frost_soup | `btv_icon_item_food_frost_soup_v04.png` | btv_icon_water_flask_v04.png | snow |
| food_lightning_fish | `btv_icon_item_food_lightning_fish_v04.png` | btv_icon_fish_cooked_v04.png | star |
| food_veil_fish | `btv_icon_item_food_veil_fish_v04.png` | btv_icon_fish_cooked_v04.png | crescent |
| armor_bridge_ash | `btv_icon_item_armor_bridge_ash_v04.png` | btv_icon_perk_defence_v04.png | ring |
| helm_bridge_keeper | `btv_icon_item_helm_bridge_keeper_v04.png` | btv_icon_perk_defence_v04.png | cross |
| armor_shadow_cloak | `btv_icon_item_armor_shadow_cloak_v04.png` | btv_icon_shade_cloth_v04.png | crescent |
| helm_veil | `btv_icon_item_helm_veil_v04.png` | btv_icon_perk_defence_v04.png | crescent |
| armor_salted_copper | `btv_icon_item_armor_salted_copper_v04.png` | btv_icon_perk_defence_v04.png | diamond |
| helm_diver_mask | `btv_icon_item_helm_diver_mask_v04.png` | btv_icon_perk_defence_v04.png | drop |
| armor_shade_cloth | `btv_icon_item_armor_shade_cloth_v04.png` | btv_icon_shade_cloth_v04.png | triangle |
| armor_marid | `btv_icon_item_armor_marid_v04.png` | btv_icon_perk_defence_v04.png | flame |
| helm_marid | `btv_icon_item_helm_marid_v04.png` | btv_icon_perk_defence_v04.png | triangle |
| armor_frost_fur | `btv_icon_item_armor_frost_fur_v04.png` | btv_icon_frost_fur_v04.png | snow |
| armor_frost_iron | `btv_icon_item_armor_frost_iron_v04.png` | btv_icon_perk_defence_v04.png | snow |
| helm_builder | `btv_icon_item_helm_builder_v04.png` | btv_icon_perk_defence_v04.png | bar |
| armor_archive | `btv_icon_item_armor_archive_v04.png` | btv_icon_contract_page_v04.png | eye |
| helm_katib | `btv_icon_item_helm_katib_v04.png` | btv_icon_contract_page_v04.png | star |
| armor_void | `btv_icon_item_armor_void_v04.png` | btv_icon_perk_defence_v04.png | diamond |
| armor_nebula_cloak | `btv_icon_item_armor_nebula_cloak_v04.png` | btv_icon_shade_cloth_v04.png | star |
| armor_balcony | `btv_icon_item_armor_balcony_v04.png` | btv_icon_perk_defence_v04.png | eye |

## Remaining gaps (honest)

- Boss move/death are warp/grade derivations, not hand-painted articulation (no leg cycle); attack/telegraph/hurt untouched.
- Tiles still derived from the same painted bases; ice/frost_rock remain correlated (0.648); true hand-painted biome repaint still open.
- Icons are derived medallions; some inherited glyphs are blob-like (hide/cloth/fur). Out of the 60 scope: 11 weapons sharing cousin icons in `_weapon_icon_path` and shared mapped icons (gems x7, lantern/flask/boots/contract/key pairs) still share.
- No in-engine/device verification (assets only; code agent wires + smoke/shots).
