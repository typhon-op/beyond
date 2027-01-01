# Audio redesign — Nour + 3 subs (2027-01-01)
All 86 original files redesigned: 59 SFX (tools/redesign_sfx.py), 18 music
(tools/redesign_music.py, 44-51s loops), 9 ambience (tools/redesign_ambience.py,
30s layered). Plus 43 new missing-event SFX + water/rain proximity loops
(tools/add_missing_sfx.py): hero hurt/death, level-up, potion, equip/swap,
UI open/close/denied/confirm, save, quest, map open/close/pin/unpin/zoom/
discovery, door/chest/teleport/shrine-light, crit/miss/shield-break,
boss phase, pet/mount, buy/sell/upgrade/enchant/cook/eat, well drink,
splash step, gather, error. Water proximity volume by distance to water
zones/hub well/marsh-reed-drowned-ruins + splash steps. Mix P0 fixed:
bus design offset + slider, master limiter -1dB.
Tests: audit_a05 failures=0, audit_v06 failures=0, smoke 1 known L3 dusk fail.
Binary audio local until assets-archive repack. Cannot hear — Lucas phone verdict.
