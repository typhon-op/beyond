# Sprite Forge audit + upgrade 2026-12-29
Backup: backups/sprite-forge-20261229T150615Z/
Divisions: sprites/animation, maps/terrain, UI/media/codeart, technical.
Key findings: fake duplicate move/death frames, unwired mob/pet/NPC frames, grounding offsets, tile cross-variant seams + duplicated biome bases, 32px placeholder icons/tomes/weapon fallbacks, wrong speaker portrait, permanent subtitle/bottom stacking, bar overflow, freed-object casts.
Implemented: 61 icon v04 optical-normalized bronze medallions, 6 painted tome variants, 9 weapon tint variants, 130 tiles shared-edge profile, mob move/hurt/death/telegraph wiring, NPC idle cycle, pet move + pet/mount shadows, speaker portraits, bottom-center arbiter + 5s subtitle expiry, boss bar clamp, freed-cast guards in _vfq_tick/_fr_chunk_manager, smoke checks.
Tests: smoke 543 PASS failures=0 SCRIPT ERROR 0; playtest failures=0; shot cycle 7 scenes hub/combat/boss/menus, compressed <=256KB in shots-sprite-forge/.
Remaining: true hand-painted 4-dir hero walk/attack, boss move/death distinct frames, biome base repaint, towns houses/collision, item icon coverage 60 fallbacks, device/perf/boss-fun proof. Hajar FAIL true final.
