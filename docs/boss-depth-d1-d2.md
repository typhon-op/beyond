# D1/D2 Boss depth + bot balance (v2.6 Stage 4, Team D, 2027-01-01)

Story bosses = Bridge Keeper + 7 kings: bridge, nassaj, ghawwas, marid,
banna, katib, seventh, rootheart. No phone test (Lucas order). No APK.

## D1 audit (before)

Already present: unique boss music theme per boss (`mus_boss_<region>_loop.ogg`,
wired in `world_regions.gd`), region intro sting for 7 kings, generic splash
(name/title/level/rank/weakness), signature loot + heart + pet per boss,
boss intro line + court title.

Gaps found and fixed:

1. **Splash was generic and consumed early.** Same gold panel for every boss,
   1.0s, and shown at lair-door entry, so the once-per-session flag meant no
   splash at the actual fight start. Now: unique tint + unique Arabic entrance
   line per boss (`D1_ENTRANCE` in `lair_system.gd`), 2.2s, door splash once
   plus a forced entrance splash at fight start. Echo fights still skip.
2. **Bridge Keeper had no unique sting** (generic `boss_intro`, no valley
   file). Added procedural `boss_intro_valley` (anvil toll + chain rattle,
   code-generated in `core_util.gd`, no binary asset) and a `boss_roar` on
   every story-boss entrance.
3. **No arena seal.** Hero could leave the arena; only a retreat-reset at
   arena+160px existed, so kiting from outside / walk-outs were possible.
   Now while a story boss is active the hero is clamped inside its arena
   (Bridge seals the deck rect, others the `BOSS_LAIR` arena) with a glowing
   4-edge seal in the boss colour. Death releases the seal.
4. **Signature rewards did not change boss fights.** `_sig_on_hit` was wired
   only on monster hits, and shield-absorbed hits returned before it, so
   shield-strip signatures (diver spear, builder hammer) could never strip
   a shield. Now wired in all four story-boss damage paths
   (`_vs/_ra/_rb/_rc_damage_boss`) on shielded and landed hits, with
   shielded hits limited to shield-strip effects (no lifesteal/echo through
   shield).
5. **Two rewards had no effect at all:**
   - `wpn_crossing_hammer` (Bridge): now strips 12 shield/hit, every 3rd
     hit staggers a boss 0.6s / stuns a monster.
   - `crown_void` (Seventh, a helm so it cannot ride the weapon match):
     worn crown echoes every 4th landed hit for +25% void damage, on top
     of defence 12 and the existing +10% combat XP.
   Verified existing effects: darkwood bow stun, diver spear shield-20,
   shadow dagger 5% lifesteal, builder hammer shield-by-hit, storm pen
   +10% echo, heartroot maul 3rd-hit stagger (now also vs bosses).

Test: `game/tests/audit_d1_entrance_reward_test.gd` — 57 checks PASS
(entrance uniqueness 8/8/8 colour/line/sting, music files, splash rules,
seal clamp/edges/release, every signature effect, real boss damage path,
marksmanship scaling below).

## D2 balance with bots (no people)

`game/tests/audit_d2_balance_bot_test.gd`: seeded analytic bot variants
melee/mage/archer x heavy/leather/cloth, 5 bots per cell, 72 cells.
Hero at boss level (Bridge at lvl-1 starter), plausible pre-boss loadout
(this boss's signature excluded), stat points 60/25/15 class/vitality/
agility, game formulas (`mitigate`, `hit_chance`, weapon/tome dmg, potion
35% max HP, armor dodge/magic multipliers from S03). A try ends in kill or
death; retries learn +6% dodge (cap +18%). This is a model, not a human
playthrough: uptime/stagger-window assumptions are in the test header.
The in-engine Bridge bot (`audit_boss_kill_test`) remains the real-input
gate for the first boss.

### Before (median tries / kill seconds, class medians)

| Boss | mean tries | worst cell | melee | mage | archer | spread |
|---|---|---|---|---|---|---|
| bridge | 1.89 | 5 (mage/heavy) | 88s | 114s | 54s | 2.12x |
| nassaj | 1.00 | 1 | 51s | 68s | 54s | 1.33x |
| ghawwas | 1.00 | 1 | 46s | 50s | 40s | 1.26x |
| marid | 1.00 | 1 | 52s | 71s | 61s | 1.37x |
| banna | 1.00 | 1 | 58s | 74s | 76s | 1.31x |
| katib | 1.00 | 1 | 38s | 50s | 56s | 1.46x |
| seventh | 1.00 | 1 | 55s | 68s | 90s | 1.64x |
| rootheart | 1.00 | 1 | 30s | 38s | 52s | 1.78x |

Outliers only, adjusted with that data:

- **Rootheart weakest boss in the game** (lvl 60 final, 30s melee, HP 4200
  = same as lvl-48 Katib): HP 4200 -> 5800, echo 3570 -> 4930.
- **Katib second weakest** (38s melee vs Banna 58s one tier earlier):
  HP 4200 -> 5000, echo 3570 -> 4250. Smoke pin updated to 5000.
- **Bridge mage 4-5 tries** (heavy/leather): `wpn_staff_ash` dmg 5 -> 7.
- **Archer late falloff root cause:** hero screen promises marksmanship
  +0.5 bow damage/point, but `hero_damage()` used the strength stat for
  every weapon, so a pure archer gained nothing. Ranged weapons now scale
  with marksmanship. (The bot model already assumed the promised scaling;
  the real game was worse than the table for archers.) Archer still
  slowest late (only one bow in the game, dmg 17) but safest at range;
  tries stay 1 in every late cell, so no bow buff beyond the bug fix.

### After

| Boss | mean tries | worst cell | melee | mage | archer | spread |
|---|---|---|---|---|---|---|
| bridge | 1.56 | 4 (mage/heavy) | 88s | 97s | 54s | 1.80x |
| nassaj | 1.00 | 1 | 50s | 68s | 54s | 1.35x |
| ghawwas | 1.00 | 1 | 46s | 50s | 40s | 1.25x |
| marid | 1.00 | 1 | 52s | 72s | 62s | 1.38x |
| banna | 1.00 | 1 | 58s | 74s | 75s | 1.30x |
| katib | 1.00 | 1 | 45s | 60s | 66s | 1.48x |
| seventh | 1.00 | 1 | 55s | 67s | 90s | 1.65x |
| rootheart | 1.00 | 1 | 40s | 52s | 72s | 1.78x |

Gate in test: every cell <= 5 tries, mean <= 3, class spread <= 2.2x.
All PASS. Armor read: heavy survives by defence but dodges worst (Bridge
mage/heavy is the only >2-try cell); cloth mage kills fastest (S03 magic
mult) and dodges best; leather is the middle everywhere. No armor cell is
an outlier after the staff fix, so armor numbers were not touched.

## Honest gaps

- Bot tries are model tries, not human tries; real difficulty (telegraph
  reading, touch controls, feel) still needs Lucas/device + player gates.
- Entrance splash/seal/roar verified headless only; not seen/heard on a
  phone. Splash panel position is the old fixed rect (350,270 900x290) —
  check on 20:9 with the HUD team.
- Archer has exactly one bow all game; late archer is viable (1 try) but
  slow. A late bow is a content decision, not a balance tweak.
- Warden/tower bosses (nebula..qabid) were out of D1 scope; their
  signature effects ride the same `_sig_on_hit` monster path, and
  armor signatures (nebula cloak, balcony) still have no on-hit effect.
