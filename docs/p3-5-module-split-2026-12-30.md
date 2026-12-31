# P3-5 — Module split of main.gd (2026-12-30)

## Result

`game/scripts/main.gd`: **17,346 → 319 lines** (plan gate: < 1,500 ✓).
Lifecycle only: `_ready`, `_process`, `_physics_process`,
`_unhandled_input`, `_notification`.

Systems now live in `game/scripts/systems/` as **one inheritance chain**
(each file extends the previous; `main.gd` extends the last):

| File | Lines | Contents |
|---|---|---|
| `state_data.gd` | 2,084 | all 98 consts + 542 vars (shared state, data tables) |
| `core_util.gd` | 662 | audio, textures, labels, style, narrative/item lookup |
| `world_regions.gd` | 1,828 | regions, chunks, tiles, world building |
| `mobs_bosses.gd` | 653 | monster/boss spawn, sync, mechanisms, signatures |
| `combat_player.gd` | 1,382 | hero combat, staff/tomes, fight animation, combo |
| `hud_dialogue.gd` | 760 | HUD refresh, dialogue/say, service panel primitives |
| `economy_inventory.gd` | 2,813 | inventory, board, tools, events, save core |
| `towns_dungeons_tower.gd` | 2,443 | towns, dungeons, tower, pets/mounts, enchant |
| `services_ui.gd` | 2,759 | NPC services, menus, map, name entry, intro, TYPHON |
| `quests_replay.gd` | 1,987 | quest engine, collection/boss logs, replay goals |
| `save_title_flow.gd` | 1,120 | load/start/continue/pause/back flow |

## Why a chain, honestly

738 functions share 542 member vars. GDScript has no partial classes, and a
base script cannot call derived-only functions (verified: parse error
"Function not found in base self"). True composition (systems as nodes with
signals, state passed explicitly) is a multi-day refactor with real
behaviour risk; it was **not** done here. This split is file organisation
with exact behaviour preservation:

- Functions layered by dependency (call-graph analysis; largest cycle is
  4 functions). Callees always in the same or an earlier file.
- 208 of 738 functions sit in a later file than their semantic home because
  they call hub functions there (e.g. quest-event hooks). File names are
  therefore approximate, not strict boundaries.
- Shared state is still one class; any system can still touch any var.
  The chain removes the 17k-line file, not the coupling.

Splitter is reproducible: `tools/split_main_p35.py` (dry-run prints layer
assignment; `--apply` rewrites). It asserts every non-blank original line
is preserved exactly once (16,556 lines verified).
Backup: `backups/p3-5-module-split-20261230/` (main.gd + 4 test files).

## Rule for future edits

New function goes in a file **at or after** every file whose functions it
calls; new state/consts go in `state_data.gd`. Putting a function too
early is a parse error, caught by `--check-only`/smoke.

## Tests (sequential, isolated HOME each)

Before split: smoke **703 PASS, failures=0**.
After split: smoke **703 PASS, failures=0** (identical), plus all audit
tests exit 0 / failures=0: font, layout, narrative, p1_3, p1_4, p1_5,
p1_7 (525 PASS), touch, p0_6, inventory, balance_sim, world_invariant,
p2_1…p2_7, boss_kill, p0_5 fresh bot, playtest_agent.
`main.gd --check-only` clean.

Four tests that read `main.gd` as text (font/layout/narrative/p1_7) now
scan `main.gd + scripts/systems/*.gd` so coverage is not lost; font test
reads constants from `state_data.gd`. `tools/balance_sim_blockers.py`
updated to read tables from `state_data.gd`. HANDOVER.md (both copies)
updated. Export exclude filters do not cover `scripts/systems/` — files
ship in the APK. No upload, no emulator (final step per Lucas).
