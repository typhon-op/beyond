# Hand-painted art redesign — 2027-01-01

Lucas order: install generative-painting + HiAPI hand-painted animation skills for the art team and redesign all art like hand-painted.

## Skills (text-only)
- `~/workspace/custom-skills/generative-painting/SKILL.md` — from debuu0007/generative-painting-skills (MIT), adapted: geometry vs material, layered glazes, tactile marks, ink contour, rim, pointillist accents, silhouette-first.
- `~/workspace/custom-skills/hand-painted-animation/SKILL.md` — from HiAPIAI/hiapi-hand-painted-animation-skill (MIT). API key is optional/song-only upstream; not used. No scripts, installers, hooks, npx, or API flows copied or run.
- Team: Yasmina (tiles), Omar (props), Salma (icons), Youssef (bosses), Zineb (UI/portraits + consistency review), plus hero/NPC/monster/pets-FX sub-teams.

## Repainted: 2,602 images
| Slice | Count |
|---|---|
| Yasmina tiles | 281 |
| Omar props/mx | 176 |
| Salma icons/items/UI/decal | 280 |
| Youssef bosses | 319 |
| Zineb portraits/UI/launcher/previews + title key art | 56 |
| Hero/char/armor/helm | 461 |
| NPCs/mounts | 199 |
| Monsters (incl. flat flame species) | 530 |
| Pets/weapons/held/VFX/FX/Jinn | 300 |

Not repainted: 9 files in `painted-fight-src/` — already hand-painted source masters/references, not runtime art.

Method per slice: own PIL tool in `tools/handpainted_*.py`, deterministic seeds, repaint always from backup (`backups/pre-handpainted-20270101/<slice>/`, never overwritten, re-runs never compound). Dimensions and alpha verified byte-identical vs backup in every slice — anchors, registration, silhouettes unchanged; only the material layer repainted. TYPHON logo/boot/launcher identity locked (subtle glaze/grain only). Contact sheets before/after in `shots-handpainted/` (team-only), each visually inspected and iterated.

## Honest limits
Code-painted, hand-painted-*looking* material over existing geometry — not literal human hand painting and not new silhouettes. Flat species/props keep simple shapes with painted surface. Preview sheets are stale vs new slices (regenerate or exclude from export). Boot splash mode P→RGB (same size). Not final/premium until Lucas's device verdict; in-game screenshot gate + smoke/art audits at integration.
