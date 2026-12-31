# Sprite Quality Upgrade v02 — Audit + Integration Plan

Lucas verdict on v01: "so basic" / "We have problems in sprites". This upgrade
covers every category. Bosses were done first (`boss-art-v02.md`); this pass
completes hero/NPC/mobs/pets/mounts and adds boss move frames.

## Audit of v01 (575 PNGs)
| Category | v01 count | Size | Problems found |
|---|---|---|---|
| Hero | 37 | 32×48 | tiny, ~13 colors, weak silhouette, hammer unreadable |
| NPC | 12 (4 NPCs) | 32×48 | only hub 4; region NPCs سَلامة/حَجَر reused شُعَاع/قَطِير art; tower smith reused قَطِير |
| Mobs | 182 (27 types) | 32×32/48 | ~4–6 colors, several near-invisible on dark ground (shadow/void types), transform-derived move frames |
| Bosses | 69 | 64×64 | basic shapes, no distinctive silhouette (fixed in boss v02) |
| Pets | 0 dedicated | — | reused mob sprites + tint (ash pup = ember crawler, falcon = shade thief) |
| Mounts | 0 dedicated | — | reused mob sprites (ash horse = smoke dancer), no saddle |
| Icons/tiles/props/vfx | rest | 32px | acceptable at HUD/world scale; not in this pass |

## v02 delivered (263 new sprites + 50 boss v02 = 313 `*_v02.png`)
Generator: `tools/generate_sprites_v02.py` (deterministic, Pillow, original,
palette locked to `cycle1-style.md`: charcoal outline, cold blue = safety,
ember = danger, top-left light, no pure black/white).
Verified: all files non-empty, sizes exact, previews inspected visually;
dark-on-dark mob palettes lightened after first preview pass.

- **Hero 64×96 ×36**: idle×2 + walk×4 + attack in 4 directions, hurt,
  mine×2, chop×2, death×3. Apron, head-wrap, beard, belt/pouch, big cold-iron
  hammer, attack arc. Ordinary smith, no armor/glow (style sheet).
- **NPC 64×96 ×18**: رَاسِف (hood+staff+blue flame), قَطِير (ember cracks),
  بَرْبُور (rod), شُعَاع (lantern+pack), **new سَلامة** (veil+scales),
  **new حَجَر** (stone hammer). Idle×3 each.
- **Mobs 64×64 ×162**: all 27 types, idle/move_1/move_2/telegraph
  (red warning ring)/hurt (red flash)/death (desaturated + ash).
  Distinct body plans: eye, camel, frog, golem, wolf, diver, wisp, spider,
  bear, crawler, root, dancer, crab, serpent, humanoid.
- **Pets 64×64 ×15**: dedicated art — ash pup, shadow owl (real owl now),
  copper crab, sahd falcon (bird, was shade thief), frost pup. Idle/move×2.
- **Mounts 96×64 ×12**: dedicated saddled art — ash horse (real horse),
  bone camel, iron wolf, marsh frog. Idle/move×2.
- **Bosses 128×128**: existing 50 (idle/attack/hurt/telegraph/death ×10)
  + **20 new move_1/move_2** (bob + ash dust) = full animation set.

## Previews (contact sheets, `btv_preview_*` = excluded from export)
- `btv_preview_v01_vs_v02_sheet.png` — before/after hero/NPC/mob/boss
- `btv_preview_hero_v02_contact_sheet.png`
- `btv_preview_npc_v02_contact_sheet.png`
- `btv_preview_mobs_v02_contact_sheet.png`
- `btv_preview_pets_mounts_v02_contact_sheet.png`
- `btv_preview_boss_v02_contact_sheet.png` + `btv_preview_boss_v02_move_sheet.png`

## Integration plan (Amine)
v01 files untouched. Swap `_v01` → `_v02` references; adjust scale because
v02 is 2× resolution (same on-screen size = half the scale):
- Hero/NPC: 32×48 @ scale 2.0 → 64×96 @ **scale 1.0**; hero offset
  `player_pos - Vector2(32,96)` stays correct (feet anchor bottom-center).
- Mobs: 32px @ 2.0 → 64×64 @ **1.0**. Telegraph swap path already exists
  (`btv_mon_%s_telegraph_v01` → `_v02`); wire move_1/move_2 + hurt/death
  into monster state machine (currently idle/telegraph only).
- Bosses: 64 @ 3.0 → 128 @ **1.5** same size, or **2.0** for imposing
  256px (CEO/Lucas playtest call). Tower bosses use dedicated
  almutakabbir/qabid_alramad art instead of albanna/alghawwas reuse.
- Pets: point `P2_PETS[*].file` to `btv_pet_<slug>_idle_v02`, scale **0.75**
  (48px, bigger/readable vs current 32px), drop tints.
- Mounts: point `P2_MOUNTS[*].file` to `btv_mount_<slug>_idle_v02`,
  scale **1.0** (96px wide, was 64px), drop tints.
- Region NPCs: سَلامة → `btv_npc_salama_idle_v02`,
  حَجَر → `btv_npc_hajar_idle_v02` (stop reusing shuaa/qatir).
- Godot import pass needed for new PNGs before export (`.import` generated).
- Gates: Soufiane MyAndroid screenshots (hero/NPC/mob/pet/mount/boss at
  gameplay scale, dark regions), Hajar readability/perf check
  (313 v02 sprites ≈ +few MB; v01 can be dropped from export after swap).

## Honest limits
Procedural vector-style pixel art, not hand-painted: silhouettes/details are
far stronger than v01 but still stylized-flat. Humanoid mobs share a body
template with palette/prop variation. Boss move frames are bob+dust, not
leg animation. Next art pass if Lucas wants more: hand-detail hero/bosses,
icons/tiles/props at 64px, held-weapon overlays per weapon type.
