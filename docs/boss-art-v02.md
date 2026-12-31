# Boss Art v02 — Integration Note

Redesign after Lucas verdict on v01 ("so basic"): larger, higher-detail,
distinctive silhouettes per boss, locked palette (cycle1-style.md).

## Assets
- Generator: `tools/generate_boss_v02.py` (deterministic, Pillow, original)
- 50 sprites, **128×128** (v01 was 64×64), in `game/assets/sprites/`:
  `btv_boss_<slug>_<frame>_v02.png`, frames: idle / attack / hurt / telegraph / death
- Preview: `game/assets/sprites/btv_preview_boss_v02_contact_sheet.png`
  (preview prefix — already excluded from export)

## Roster (10)
7 kings: haris_aljisr (horned stone guardian, chain anchors, ember core),
nassaj_alzill (6-legged veiled spider, silk threads, 6 eyes),
alghawwas (copper diving helm, tentacles, harpoon, bubbles),
almarid (sun disc, sand-tornado body, sun spear),
albanna (iron golem, crane beam, anvil chest, giant hands),
katib_alahd (scroll wings, contract + seal, quill spear),
almalik_alsabi (throne back, floating veil shards, cold-flame core, scepter).
Tower bosses (new dedicated art, previously reused v01 sprites):
almutakabbir (peacock-feather fan, mirror shield, tall crown),
qabid_alramad (ash wings, skull hood, ribcage, scythe).
Bonus: qalb_aljidhr (root-heart tree, glowing core).

## Integration (Amine)
- v01 files untouched; swap references `_v01` → `_v02` per boss.
- Tower: الملك المتكبّر → `btv_boss_almutakabbir_idle_v02`,
  قابض الرماد → `btv_boss_qabid_alramad_idle_v02` (was albanna/alghawwas reuse).
- Scale: v01 displayed at scale 3.0 (64→192px). For same on-screen size use
  **1.5**; for bigger, more imposing bosses use **2.0** (256px) — CEO/Lucas
  playtest call. Anchor: sprite feet at y≈116/128, center x=64.
- Frame hooks: attack = raised weapon + slash arc, telegraph = red warning
  ring + raised weapon, hurt = red flash + X eyes, death = desaturated,
  tilted, ash particles. Wire to existing boss state machine where present;
  idle-only swap is safe as a first step.
- Godot import: new PNGs need editor import pass before export (`.import`
  files generated on import).
