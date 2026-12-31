# Fight animations fix (2026-12-29)
Diagnosis: directional attack frames = same front pose + baked gold arc, held static 0.25s; no combo/heavy/dodge/hurt/death motion.
Implemented `_fa_` module in game/scripts/main.gd (existing painted frames, design/mechanics/cadence unchanged):
- 3-hit directional combo: anticipation coil -> strike lunge -> recover; hit2 backhand reverse sweep, hit3 chop finisher; chain window 0.95s.
- Sweeping weapon arc polygon in facing direction, coloured by weapon type (blunt amber/slashing pale/piercing cyan).
- Heavy: windup lean-back, slam lunge+squash+wide arc+70ms hit-stop (nova unchanged).
- Dodge: lean into dodge direction, squash, fading ghost trail.
- Hurt: recoil + red flash, never interrupts strike/heavy; modulate always restored.
- Death: death_1..3 ghost settles/fades at death spot (respawn mechanics unchanged).
- Feet grounded: transform pivots at boot sole (region-cropped frame, FA_FEET 53.9), lunge moves hero+contact shadow together, Y-sort by feet.
Hooks: try_attack, try_dodge, try_heavy, _release_heavy, damage_hero, _die, per-frame _fa_tick.
Backup: backups/fight-anim-20261229T150131Z/ (main.gd + smoke_test.gd).
Tests: smoke 539 PASS failures=0 (11 new fa checks); Xvfb captures shots-fight-anim/ (attack/combo2/heavy-windup; capture timed out at 180s under Xvfb slow fps, pre-existing freed-object errors in _vfq_tick unchanged).
Remaining honest: body poses still derived front-pose frames (no hand-painted directional walk/fight cycles); procedural lean/lunge/arc carries the motion.
