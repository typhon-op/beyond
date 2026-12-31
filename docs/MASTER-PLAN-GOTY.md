# Beyond the Veil: master plan

Repo: https://github.com/typhon-op/beyond · Godot 4.8 · GDScript · Android · Arabic RTL

**Aim:** quality worthy of Game of the Year. No plan can promise an award. What we control is passing the gates below with real players.

---

## 1. Rules for the agent

1. Do tasks in file order, one at a time. A task is finished only when every "Done" line is true.
2. **Search before building.** Much of this game already exists (section 2). `grep -rn "word" game/scripts`
3. Never run `git add -A`, force-push, enable GitHub Actions, or build an APK.
4. Never delete a test or weaken it to make it pass.
5. Never copy art, names or text from another game.
6. Keep: offline, no permissions, no real-money purchases, old saves load.
7. Story: expand, don't rewrite. Story never blocks the player. No shirk, no prophets. Arabic uses LTR layout with right-aligned text.
8. Stop and ask the owner when: a push fails, a test still fails after 3 tries, a task says **ASK**, or something is unclear.

**Routine for every task**

1. `git pull`
2. Read the named code. Write 3 lines on how it works now.
3. Write or extend a test in `game/tests/` using the `check()` pattern in `smoke_test.gd`.
4. Make the smallest change.
5. Run your test and `godot --headless --path game -s res://tests/smoke_test.gd`
6. For anything visible, take before and after screenshots and look at them.
7. `git add <files>`, `git commit -m "H02: what changed"`, `git push`
8. In `docs/gameplay-log.md`, write: what changed, test results, what still needs a phone.

At the end of each phase, run every test.

---

## 2. What the audit found

### Already in the game. Improve it, don't rebuild it

- 34 weapons (10 magic, 8 blunt, 8 slashing, 8 piercing) and 8 tomes
- 30 monster types, 18 boss lairs, 18 pets, 9 skills
- Armor, helm, boots and trinket slots
- Combo, hold-to-attack, soft lock, hit-stop, dodge buffer (0.18 s), perfect dodge with slow motion
- Heavy "iron strike" with a meter, elemental shields
- Recovering seals from your ash pile after death
- Shrines with rest and travel, map, day and night
- Upgrades to +5, gems, upgrade protection item, task board, daily goals, pity timers
- Two endings and rebirth (see `docs/LORE-BIBLE.md`)

### Problems

| Problem | How it was found |
|---|---|
| HUD boxes overlap: the hero's name box covers the item counts | screenshots |
| Boss lair text runs under the attack buttons | boss screenshot |
| Dusk scenes are dark; enemies blend into the ground | screenshots |
| Painted hero and boss sit beside simple pixel props | screenshots |
| The bow is a short-range piercing weapon (reach 72), not a bow | weapon data |
| Upgrades always succeed; no luck | upgrade code |
| No set bonus found; armor pieces share only a few looks | code search |
| First boss falls to a test bot in 54 s, no potions | boss test |
| No translation, gamepad, achievements, text size, colour-blind or difficulty options found | code search |
| One test fails except on 2026-12-30 | test run (31 of 32 files pass) |
| Objects and resources leak at exit | test log |

**Not checked:** sound, frame rate on a phone, how it feels to play, most regions on screen.

---

## 3. The gates

| Gate | After | Passes when |
|---|---|---|
| G1 Slice | Phase 3 | 5 new players; 4 want to keep playing |
| G2 Systems | Phase 4 | no class, weapon or upgrade is required to win |
| G3 Content | Phase 7 | 10 players; half finish 3 shards |
| G4 Release | Phase 9 | no crashes or lost saves in 10 hours on 2 phones |

If a gate fails, fix and retest. Don't start the next phase. **ASK** the owner to run each player test.

---

## Phase 0: foundation

**P01. Restore and record.** First `git push --dry-run`. Run `bash scripts/reassemble-assets.sh` (needs `zstd`). Install Godot 4.8. Import twice: `godot --headless --editor --path game --quit`. Run every `game/tests/*_test.gd`.
Done: results in `docs/gameplay-baseline.md`.

**P02. Fix the date test.** In `tests/audit_p2_7_test.gd`, build test goals from `main._p27_today()`. Don't change game code.
Done: 0 failures.

**P03. Screenshot tool.** Save as `tools/screenshot.gd`:

```gdscript
extends SceneTree
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	var a := OS.get_cmdline_user_args()
	main.progression.player_pos = Vector2(float(a[0]), float(a[1]))
	for i in 90: await process_frame
	root.get_texture().get_image().save_png(a[2])
	quit()
```

Run: `xvfb-run -a godot --path game --rendering-driver opengl3 --audio-driver Dummy --resolution 1600x900 -s "$PWD/tools/screenshot.gd" -- 400 680 /tmp/hub.png`
Done: pictures of the hub and each region, listed in the baseline.

**P04. Art as normal files. ASK.** `cut -c67- assets-archive/MANIFEST.sha256 | sed 's|^|game/|' > /tmp/art.txt`, then `git add --pathspec-from-file=/tmp/art.txt`. Remove `assets-archive/` and the reassemble script in the same commit. Update `README.md`.
Done: a fresh clone passes the smoke test.

**P05. Exit leaks.** Run the smoke test with `--verbose`. Fix what you can prove.

---

## Phase 1: the player can read the screen

**H01. Overlap test.** Write `tests/audit_overlap_test.gd`: no two visible HUD boxes may intersect, at 1600x900, 2400x1080 and 1280x720. Include a boss fight.
Done: it fails on today's overlaps.

**H02. Fix the layout.** Move the name box and item counts apart. Lair names show at the top, under the boss bar. The goal banner shrinks after 5 s.
Done: H01 passes.

**H03. Less on screen.** In combat show only health, meter, potions, boss bar and buttons. Stats and seals move to the hero screen.
Done: screenshots approved by the owner.

**H04. Readability.** Hero and enemies get a thin outline or ground ring. Night tint never hides an attack warning. Text is readable on a 6-inch phone.
Done: every enemy is visible in a dusk screenshot of each region.

---

## Phase 2: combat that feels great

**K01. Attack and heavy buffer.** Dodge already buffers (`idea_dodge_buffer`). Give `try_attack` and `try_heavy` the same, 0.15 s.
Done: one press gives one action; cleared on death and pause.

**K02. Time safety.** Hit-stop and perfect dodge both change `Engine.time_scale`.
Done: it returns to 1.0 after overlapping effects, pause and death.

**K03. Attack list.** `docs/attacks.md`: every enemy and boss attack with damage, warning time and how to avoid it. Add warnings where missing (`_cf_telegraph_decal`), at least 0.5 s for normal enemies.

**K04. Enemy roles.** Sort the 30 monsters into: charger, ambusher, shooter, shield, summoner, poisoner, heavy. Each role needs its own answer. One role per commit.
Done: each region mixes at least 3 roles.

**K05. Signature move: heat and quench. ASK after prototype.** A perfect dodge heats the hero's iron (up to 3 marks). The next iron strike spends the marks: it breaks a jinn shield or stuns. Build on the existing perfect dodge and meter. Try it on one enemy first.
Done: owner says it's fun; then a clear sound and glow per mark.

**K06. Weapon identity.** Blunt breaks shields. Slashing hits wide and bleeds. Piercing reaches far and poisons. Magic uses elements. Each gets a different combo finisher.
Done: each type is the best choice against some enemy.

**K07. Real bow.** `wpn_darkwood_bow` becomes ranged: reuse the mage projectile, add arrow ammo and aiming at the locked target. Three commits: ammo, shooting, save and skill.
Done: hits from range; old saves keep the bow.

**K08. Hit feedback.** For each hit, kill, dodge and break: sound, flash, shake, vibration. Add off switches for shake and vibration.

---

## Phase 3: one perfect slice (valley + Bridge Keeper)

Finish this completely before touching other regions. It sets the standard.

**V01. First ten minutes.** Teach move, attack, dodge, perfect dodge, iron strike and upgrade by doing, one at a time. No text walls. Skippable.
Done: a new player reaches the boss without help.

**V02. Valley layout.** One tall landmark seen from the hub, 2 side paths, 1 shortcut opened from the far side, 1 hidden cave, 1 elite, 3 lore objects.
Done: a test reaches every point; no traps.

**V03. Valley life.** 3 named people with daily places and lines that change after the boss.

**V04. Bridge Keeper.** Read what exists first: it already has phases, a shield and anchors. Then make sure: 3 clearly different phases, at least 4 attacks, one delayed, an opening after the big attack, a quench finish, retry in under 10 s.
Done: a new player wins in 3 to 6 tries; the fight lasts 2 to 4 minutes. A bot time alone doesn't count.

**V05. Valley art.** One style matching the painted hero: ground, props, enemies, boss effects. **ASK** with one screenshot before doing the rest. If the generators in `tools/` can't match it, say an artist is needed.

**V06. Valley sound.** Explore, fight and boss phase music; footsteps; ambience. Original only. The owner listens and approves.

**Gate G1.** Record where players die, get lost or stop. Fix the top 3. Retest with new people.

---

## Phase 4: deep and fair systems

**S01. Luck upgrades to +10.** `_vs_upgrade_weapon` in `services_ui.gd` stops at +5. Find every limit: `grep -rn "upgrades\|tier >= 5" game/scripts`.

| Level | Success |
|---|---|
| +1 to +3 | 100% |
| +4 to +6 | 70% |
| +7 to +9 | 40% |
| +10 | 20% |

Failure uses materials and keeps the level. After 5 failures in a row, success is certain. Show odds before confirming. Save the failure count. **ASK** how the tower smith's guaranteed upgrade and `item_enchant_protection` should fit.
Done: tests for success, failure, pity and old saves.

**S02. Enchantments.** Damage, crit, health, defence, speed or loot; common 75%, rare 20%, legendary 5%. Show old and new; the player chooses. Read the gem code first.

**S03. Armor weights.** Heavy: most defence, slower dodge. Leather: middle. Cloth: little defence, stronger magic. No class is locked out. Show a green or red comparison before equipping.

**S04. Armor sets.** One set per region using the four existing slots. 2 pieces: small bonus. 4 pieces: a bonus that changes play, for example a longer perfect-dodge window. Every set has its own look. List them in `docs/armor.md` first.

**S05. Classes.** Class follows the weapon, so switching is free.

| Class | Damage | Toughness | Skills at levels 5, 15, 30 |
|---|---|---|---|
| Melee | 100% | high | whirlwind, shield break, leap |
| Mage | 110% | low | burst, frost ring, blink |
| Archer | 100% | medium | triple shot, trap, back-step |

One skill per commit. At each of these levels also offer a choice of 2 perks.
Done: a test at levels 1, 15, 30, 45, 60 shows kill times within 15% of the table.

**S06. Balance.** Print numbers before and after. Change data tables first.

| Area | Starting target |
|---|---|
| Normal enemy | dies in 3 to 6 hits |
| Hero | survives 6 to 10 normal hits |
| Boss | 2 to 4 minutes |
| Level | at most 15 kills or gathers |
| Upgrades | everything beatable at +5 |
| New gear tier | every 20 to 30 minutes |
| Rare drop | certain within 50 kills |
| Potions | limited, refilled at shrines |

**S07. Less chore.** Items stack. "Sell all junk" keeps equipped and quest items. Loot shows as one line. Repeatable hunt and boss tasks.

**Gate G2.**

---

## Phase 5: bosses

**B01. Boss sheet.** For all 18 lairs, `docs/bosses.md`: phases, attacks, warnings, weakness, reward, lore, what's weak.

**B02+. One boss per commit.** Each needs:
- its own idea (moving arena, mirrors, rising water, darkness), not just more health
- 2 or 3 phases that change behaviour
- 4 or more attacks, including a delayed one
- an optional weakness found by watching
- a use for heat and quench
- its own music and entrance
- a unique reward that changes how you play
- beatable by all three classes

Start with the story bosses: Nassaj al-Zill, al-Ghawwas, al-Marid, al-Banna, al-Katib, the seventh king. **ASK** the owner to play each.

---

## Phase 6: a world worth exploring

**W01. Region sheet.** For each region: palette, landmark, weather, enemies, secret, shortcut, unique mechanic.

**W02+. One region per commit.** Apply the valley standard from V02 and V03. Mechanics: forest light and dark, marsh water and boats, desert heat and wells, heights wind and ledges, ruins puzzles.

**W03. Map.** Fog that clears, player pins, found secrets marked. Keep the existing shrine travel.

**W04. Events.** Short optional surprises (ambush, lost traveller, rare beast), never more than one at a time.

---

## Phase 7: a story that follows the player

Read `docs/LORE-BIBLE.md` and `docs/STORY-AR*.md`. **ASK** before committing any new text.

**N01. Memory.** Save boss order, class, shards, people helped, mercy shown, deaths.

**N02. The Whisperer.** الهمّاس comments on what you actually did and tempts you differently each time.

**N03. Reactions.** Each king and townsperson has lines for your boss order and choices.

**N04. Side stories.** One per region, 3 steps, a choice, a visible result, a later callback. Proposals:

| Region | Story and choice |
|---|---|
| Valley | A jinn apprentice wants to learn cold iron: teach or refuse |
| Forest | A weaver's thread holds a child's memory: return or trade |
| Marsh | A diver guards a drowned family's bell: raise it or let them rest |
| Desert | Two clans claim one well: choose who keeps it |
| Heights | A wounded foe asks for shelter: help or leave |
| Ruins | A builder's last wall seals something: finish or break it |
| Throne | A scribe offers to erase one deed: accept or keep it |

**N05. Journal.** Shows what happened and what changed, without quest markers that force a path.

**N06. Endings.** Both existing endings get scenes built from your choices.

**Gate G3.**

---

## Phase 8: art and sound everywhere

**A01. Art sheet.** Which sprites the running game loads, marked keep, redo or unused.
**A02.** Redo by region in the approved valley style. Screenshot each.
**A03.** Animations: every enemy has idle, move, warning, attack, hit, death.
**A04.** Cutscenes: opening, each shard, both endings. Skippable.
**A05.** Music and sound per region and boss. The owner approves.

---

## Phase 9: finish

**R01.** Accessibility: text size, movable buttons, warnings that don't rely on colour, story difficulty.
**R02.** English translation; Arabic stays default. **ASK** to review.
**R03.** Gamepad support.
**R04.** Achievements, stored offline.
**R05.** Performance: steady 30 and 60 FPS on a low and a middle phone; check with `perf_profile.gd` and on the devices.
**R06.** Saves survive forced close, low storage and updates.
**R07.** Credits and licences.
**R08.** Trailer, screenshots and store text from real gameplay.

**Gate G4.** Then **ASK** the owner to choose a store release and which awards to enter.

---

## If time or money is short

Ship Phases 0 to 3 plus three regions that are excellent. A short great game beats a large average one.
