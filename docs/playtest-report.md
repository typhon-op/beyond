# Automated Playtest Report — Beyond the Veil (Godot headless)

Date: 2026-12-29 · Agent: `game/tests/playtest_agent.gd` · Seed 12345 · Manual 60 Hz physics ticks with simulated keyboard + thumbstick input · No upload, no browser, no pictures.

Run: `Godot_v4.8-stable_linux.x86_64 --headless --path game -s res://tests/playtest_agent.gd`
Result: **68.1 sim-seconds, 1 hard failure** (corrupt-save backup, Bug 1). Smoke suite re-run after: **415 PASS, failures=0** (an earlier 1-FAIL run was mid-polish-edit state; ceremony phase 3 tracked correctly in the real boss fight).

## Sequences played

| Sequence | Result |
|---|---|
| Movement keyboard 2 s | dx=280.0 px = 140 px/s exact |
| Diagonal 1 s | 140.0 px (normalized, no diagonal speed exploit) |
| Dodge | 90.7 px burst, cooldown active (0.40 s left at 0.5 s) |
| Collision (blue flame) | stops at 34.0 px = obstacle radius |
| Waste gate | clamps at x=-2400 pre-Steadfast |
| Gather iron ×2 (hold interact) | 2.42 s/node, ore 2+1=3, mining XP 20 |
| Gather ash tree | 3.02 s, wood +3, woodcutting XP 10 |
| Craft at anvil (C key) | cold sword crafted + auto-equipped, smithing XP 25, hero dmg 14→17 |
| Combat crawler (sword) | TTK 1.25 s, hero HP 100→100, dinars +1 |
| Combat dancer | TTK 2.32 s, hero HP 100→88, dinars +6 |
| Combat blower (shield 30) | TTK 5.57 s with meter-heavy shield strip, hero HP 100→97, dinars +10 |
| Boss حارس الجسر (anchor weakness) | **killed attempt 1 in 35.4 s**, phases 1→2→3, 4/4 anchors broken, hero HP 105→33, 0 deaths, shard_bridge awarded, ceremony phase 3 tracked |
| Save/load | pos/HP/inventory restored exactly, meter resets |
| Corrupt save → backup | **FAIL (Bug 1)** |
| Main menu → new game | progression resets, **world state does not (Bug 2)** |

## Bugs found

1. **Save backup rotation can destroy the only backup (medium).** `save_game()` renames `save_backup.json` → `save_backup.json2`, then recreates the backup only if the target path already exists. On a first save to a path (or autosave when `save.json` is missing), no new backup is written, and `load_game()` never reads `save_backup.json2` — it is write-only. Playtest: corrupt `playtest_save.json` after one save → load fails instead of falling back. Fix: only rotate when a replacement backup will be written, and/or fall back to `save_backup.json2` in `load_game()`.
2. **New game does not reset world state (medium).** `start_new_game()` resets progression/narrative/meter but not monsters, nodes, boss, or projectiles. Staged probe: dead crawler stays dead, depleted iron node stays depleted, defeated boss stays defeated in a fresh game (until respawn timers). Also `autosave()` fires immediately, pushing the previous save to backup. Fix: reset boss/monsters/nodes/events in `start_new_game()` (boss reset functions exist; monsters/nodes need hp/alive/depleted restore).
3. **Whiffed attacks have no swing (low, feel/exploit).** Hold-attack in empty space for 2 s never sets `attack_timer` — no swing animation, sound, or cadence. A player can hold attack and hit the instant a target enters arc/range, bypassing the 0.60 s swing rhythm. Fix: set `attack_timer`/`attack_flash` on any swing attempt, hit or miss.
4. **Interact priority: Rasif blocks flame rest/buy on the east side (low UX).** Flame (400,430) and Rasif (500,380) ranges overlap; standing east of the flame, interact always opens dialogue, never rest/potion. West side works. Fix: nearest-interactable priority, or shrink dialogue range.
5. **Cleave hits everything in arc (design check).** One swing damaged two crawlers simultaneously (30→10 and 30→10, crit). Combined with Bug 3, hold-attack in a pack is very strong. Confirm intended; consider falloff/target cap.

## Balance notes

- **First-sword loop is tight and good:** ~8 s of gathering (2 iron + 1 tree) guarantees 3 ore + wood, craft is instant. No grind wall.
- **Early mobs melt once the sword is crafted:** crawler 1.25 s, dancer 2.32 s TTK. Fine for valley trash, but dancer (the "skill" mob) dies before its dash pattern matters much.
- **Blower shield is a knowledge gate, not a stat gate:** normal hits are fully absorbed and the shield never depletes; only meter-heavy (100) strips it. Agent with full meter killed in 5.57 s; a fresh player who doesn't know heavy = infinite fight. Heavy button exists on HUD (ضربة الحديد, disabled until meter full) but nothing in-world teaches "shield → heavy". Add a hint floater on first shield absorb.
- **Boss حارس الجسر: 35.4 s kill with just the crafted sword**, optimal anchor-rush + stagger punish, hero ended at 33/105 HP, 0 deaths. Fun length for a first boss, but far below the 1.85–3.51 min king TTK in balance-sim — sim assumes much lower uptime than an optimal agent. A first-time human will be slower; still, consider +HP or anchor HP 60→80 if first boss should feel weightier.
- **Movement 140 px/s vs 18000×10800 world:** hub→boss deck ≈12 s, crossing the full map ≈129 s on foot. Mounts/shrine travel exist, but early-game traversal before unlocks will feel slow. Consider 150–160 px/s base or earlier mount.
- Meter economy is generous: crawler+dancer built 24→88 meter. Heavy will be available most fights.

## Not covered

Touch feel, phone GPU performance, boss fun for a human, audio, Arabic UI layout on device — still needs final-release device proof per Lucas's order (no browser/upload until final).
