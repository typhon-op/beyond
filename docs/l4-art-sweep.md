# L4 Art Sweep — 16 regions, 18 bosses (2027-01-01)

Team + 2 subs (regions audit, bosses audit). Screenshots team-only:
`shots-a02/after-*.png` (regions), `shots-l4/before-bosses.png` /
`shots-l4/after-bosses.png` (worst five). Live region re-shots were
attempted; boot under parallel teams exceeded the shot window, so region
verdicts use the A02 after-shots of the same tree.

## 16 regions — flat list
hub, valley, forest, marsh, desert, heights, ruins, throne, waste,
nebula, salt, reed, anvil, canyon, balcony, drowned.
Ground: v05 painted variants load everywhere (A02 repaint); remaining
flat reads: faint tile grid in desert/salt, prop silhouettes primitive
in outer bands (nebula/salt/reed/anvil/canyon/balcony/drowned reuse
core props), dusk brown-on-brown in marsh/ruins (L3 owns light).
No region loads flat cartoon ground.

## 18 bosses — flat list
All 18 load painted v04 (256px, 9 frames); flat v01/v03 never load.
Two tiers: 8 wardens true painted; 10 story/tower/bridge painted detail
over flat dark fill (top-color share 9–19% vs wardens 0–3.5%), region
bosses displayed smaller (0.5 vs 0.75). Frames are derived transforms
of one master, not painted poses.

## Worst five — fixed
1. albanna البنّاء — disconnected chunks: closing underlay, desat, rim.
2. nassaj_alzill نسّاج الظلّ — thin web: underlay, violet rim, lift.
3. qalb_aljidhr قلب الجذر — low contrast blob: contrast, green rim.
4. almalik_alsabi الملك السابع — blue monolith: desat blue, gold rim.
5. haris_aljisr حارس الجسر — fragmented legs + anchor bug: underlay/rim
   and sprite anchor (48,144)->(96,190) so feet sit on logical pos.
Tool: `tools/make_l4_bosses.py` (45 frames), originals `shots-l4/before/`.
Honest: procedural readability pass, not repaint; almarid/qabid next tier;
region-boss display scale raise still open (balance/feel, owner gate).
