# Painted player fight cycles (2026-12-29)

Lucas: "Make them do it" — true painted directional frames, not one
front pose leaned procedurally.

## Art (Agent Sprite Forge route)
- Route: Muse media image generation (host_image), 4 sheets
  (down/up/left/right), each strict 4x4, magenta key, hero master
  reference = existing v04 idle (identity/design/Jinn palette kept).
- Source sheets: `game/assets/sprites/painted-fight-src/sheet-{down,up,left,right}.webp`
  + `hero-master-reference.png`.
- Processing: `tools/painted_fight_frames.py` — magenta key + despill,
  slice, register 128x192, sole y=176, centre x=64, per-sheet scale
  from idle height (158px), wide poses capped 124px.
- Output: 64 frames `btv_char_hero_{action}_{dir}_v05.png`:
  idle, idle_2, walk_1..4, atk1_windup, atk1_strike, atk2_strike,
  atk3_strike, heavy_windup, heavy_slam, dodge, hurt, death_1,
  death_2 — x down/up/left/right. Every pose redrawn (arms/legs/
  torso/hammer differ); up = back view, left/right = profile.

## Integration (game/scripts/main.gd)
- Base hero texture: painted v05 idle/idle_2/walk (stride/passing/
  opposite/passing @8fps)/hurt/atk1_strike by facing.
- `_fa_` combo: anticipation painted windup (atk1_windup / idle /
  heavy_windup) -> strike atk1/2/3_strike -> recover walk_2;
  heavy_windup -> heavy_slam; dodge/hurt/death_1->death_2 all
  directional painted. Procedural lean halved (poses carry motion),
  lunge/arc/ghost/hit-stop kept; ghost copies region crop.
- Feet grounded: sole y176 anchor + contact shadow + Y-sort unchanged
  (FA_FEET pivot); mechanics/cadence/damage unchanged.
- Backup: `backups/painted-fight-20261229T151033Z/` (main.gd,
  smoke_test.gd). Note: parallel _sf_ audit edits were already in
  main.gd when this started; not part of this change.

## Verification
- Frame contact sheets inspected (all 64): identity consistent, no
  magenta fringe, baseline consistent, death grounded.
- In-game Xvfb captures `shots-painted-fight/` (idle-down,
  atk1-strike-right, atk2-backhand-right, walk-left,
  heavy-windup-down; full PNG + <=256KB JPG): poses read in world,
  boots on ground/shadow. Harness `game/tests/pf_shot.gd`.
- Smoke: 545 PASS, failures=0 (new: pf 64-frame existence,
  pf directional strike texture; fr2 hero check updated v04->v05).
- No upload/browser/pictures to Lucas.

## Honest limits
- AI-painted frames via image model, not literal human hand-drawing;
  a few poses are weaker (up atk3 chop narrow, right hurt plain,
  left idle_2 wide). Walk is 4 poses/direction, attack 2 poses/hit.
- Hammer is baked into frames (weapon swaps still show hammer body
  pose; arc colour/icon carry weapon type as before).
- No device proof (banned until final).
