# Cartoon-flat monster fix (2027-01-01)

Lucas: "Fix the cartoon flat". Five species still read cartoon/geometric
after the hand-painted surface pass because their silhouettes were simple
shapes. Redesigned with NEW alpha silhouettes (not surface repaint),
boss-style: irregular organic masses, tapered limbs, layered glazes,
ink contour, rim light, brush grain. Tool:
`tools/redesign_cartoon_mon.py` (deterministic, 4x supersample).

- jamra_zahifa: crawling molten-rock mound, basalt plates, glowing
  fissures, claw limbs, recessed ember eyes (was orange flame face).
- nafikh_aljamr: hunched smokeless-flame jinn, bronze bellows ribs,
  nozzle mask, wispy arms (was blue robot).
- saratan_alnuhas: copper crab-scorpion, segmented patina carapace,
  asymmetric claw, jointed legs, stinger tail (was orange robot).
- ayn_alzill: tattered shadow cloak mass with one great eye, tendril
  arms (was green goblin in purple robe).
- raqis_aldukhan: swirling smoke-column dancer, ribbon wraps, veiled
  head, ember jewelry (was flat purple robe figure).

30 frames (5 species x idle/move_1/move_2/telegraph/hurt/death),
128x128 v04 runtime set. Originals backed up locally
`backups/pre-cartoon-fix-20270101/`. Before/after sheets team-only
`shots-cartoon-fix/`. Binary art local until assets-archive repack.

Smoke: 715 PASS, 1 FAIL pre-existing L3 dusk assertion
(`v2.5 perpetual dusk never daylight`), not art-caused.
Honest limit: procedural painted silhouettes, not literal hand painting;
nafikh/saratan remain stylized. Device verdict pending.

Audit note: code plays `death_1..3_v01` sequence, bypassing v04 death;
those 15 files also replaced from the new death frame (progressive
flatten/fade), originals in same backup. Audit confirmed exactly these
5 species were cartoon-flat; other 25 painterly (21 are recolors of 5
shared silhouettes — secondary issue, not fixed here).
