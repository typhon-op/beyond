# Beyond the Veil v2.2.0 — Boss Lair, Loot, Hero and Pet Plan

Date: 2026-12-30
Input: the v2.2.0 source and APK audit (`audit/NEW-BUILD-AUDIT-v2.2.0.md`), the boss access audit (`audit/BOSS-ACCESS-AUDIT-v2.2.0.md`), and the owner's new requests.
Status: **plan only.** No game code, data or APK was changed.

## 1. What this plan adds

| # | Request | Feature in this plan |
|---|---|---|
| A | Bosses behind a dungeon door with a key or item, like Nydrax, the Mummy or the Golem in Curse of Aros | Lair doors with a region key, then lair interiors |
| B | Every boss has a back story | A backstory packet for all 18 bosses: lore text, door inscription, mural, journal entry |
| C | Each dungeon fits the boss story: art and mobs come before the boss | Lair anatomy in 3 parts with boss-themed mobs, floor, props and mural |
| D | Boss loot is unique and makes unique weapons | 18 signature items, one per boss, each with one unique effect |
| E | Bosses have levels from weak to strong based on player progress | A fixed boss level ladder 3 to 60 with ranks, door warning and echo scaling |
| F | Player gains and distributes stat points on level up | 5 hero stats and 3 points per combat level, spent on a new Hero screen |
| G | Player look changes with armor; weapon look changes with upgrade or enchant | Layered hero armor sprites, held weapon sprite, glow for upgrade tier and gem |
| H | Pets are rare boss drops; each pet is unique and helps in a fight | 18 boss pets with a unique bonus, an attack and a drop rule |
| I | All of this needs sprites, art and animations | Asset list, counts, naming, order and cost in sections 8, 9 and 11 |
| J | Check that the quests work; fix what does not | Quest check result and 5 fixes in section 6c, work in phase P1b |
| K | Make the build stable and playable; check everything | Stability and playability rules, code touch map, test matrix, budgets and gates in section 14; work in phase P0 and in every phase gate |
| L | Use Zelda: A Link to the Past as a design reference | 8 lessons that fit the locked rules, 6 that do not, and the work they add (section 15) |

Every feature keeps the project's locked rules (`state_data.gd:625`): **offline, zero permissions, zero story gates, any boss order, every boss has a weakness.**

## 2. What the game has now (code reading of v2.2.0)

These facts come from the source in `audit/newgame/src220/game/`. I did not run a play session and did not test on a device.

| Area | Today | Where in code |
|---|---|---|
| Boss access | 14 of 18 bosses start on entering an open-world arena rectangle. Gates exist only on the Seventh King (3 shards), the Rootheart (endgame path), and the Tower floors (5 stone keys, `item_tower_key`). No boss is in a dungeon. | `services_ui.gd:809–812`; `towns_dungeons_tower.gd:399–403, 596–599, 818–831, 1796` |
| Boss backstory | Each boss has 3 short lines only: intro, phase, defeat. 18 entries in `boss_lines`; tower bosses use `BOSS_SAY` in `state_data.gd:1773–1774`. No origin story, no reason for the weakness, no journal page. | `data/narrative_data.json`; `state_data.gd:1773` |
| Dungeons | 8 dungeons. Interior is built from 3 visual families (cave, ruin, foundry) with flat-color wall polygons and 1 prop type per family. Mobs are 6 picks from the region list. The "mini-boss" is a normal mob ×3 HP. Reward is region materials and dinars. No named boss inside. | `FR_DUNGEONS` `state_data.gd:1034–1043`; `_p22_layout` / `_p22_build_interior` `towns_dungeons_tower.gd:2156–2350` |
| Boss levels | No boss level field. Bosses have fixed HP, damage and accuracy. Region bands exist (1, 10, 20, 30, 40, 50, 55, 58; East 35, 35, 35, 45, 45, 55, 55), but nothing shows them at the boss. | `RA_/RB_/RC_BOSS_DEFS` `state_data.gd:572–660`; `FR_WARDENS` `state_data.gd:1045–1063`; `_p24_region_defs` `economy_inventory.gd:2414–2438` |
| Boss loot | Bridge and region bosses: a staff at 0–100% chance (first kill), a helm at 8–10% on the echo, and materials. Wardens: one fixed item each (5 weapons, 2 armors, 1 material). Duplicates turn into dinars. Several bosses have no signature item. | `_st_boss_loot` `economy_inventory.gd:1343–1372`; `_st_boss_loot` calls at `:659, :837, :1088` |
| Hero stats | Skills (melee, magic and 7 trade skills) rise by use, cap 60. HP = `100 + 5 × (best combat skill − 1)`. Strength = `10 + melee − 1`. Accuracy = `10 + skill − 1`. Perks unlock at fixed skill levels. There is a `level` field, but no free points and no player-chosen stats. | `progression_data.gd:223–396` |
| Armor | 23 gear items in 4 slots (armor 11, helm 7, boots 2, trinket 3). Defence = 5 + equipped gear + upgrade tier. On the hero, an "outfit" cosmetic only tints the whole sprite color. Hero sprites are one base set (idle, walk 4, attack, heavy, dodge, hurt, work; 4 facings; 173 files). No armor overlay exists. | `GEAR_DEF` `progression_data.gd:72–96`; `P2_COSMETICS` `state_data.gd:857–867`; `towns_dungeons_tower.gd:1273–1274`; `assets/sprites/btv_char_hero_*` |
| Weapons on the hero | The hero does not hold a visible weapon. Weapon art is a HUD icon (29 icon files, many items share one icon through a fallback map). Upgrade tier changes damage only; the gem adds stats only. | `_weapon_icon_path` `core_util.gd:166–185`; `hero_damage` `combat_player.gd:37–45` |
| Pets | 5 pets (ash pup, shadow owl, copper crab, sahd falcon, frost pup), bought with dinars at the stable. Loyalty 0–500 in 5 levels. Effects: bite, coin bonus, ambush warning, gather bonus, +5% speed. Sprites: idle + 2 move frames. No pet drops from bosses. | `P2_PETS` `state_data.gd:842–848`; `_p2_tame_pet` `towns_dungeons_tower.gd:1165–1186`; `quests_replay.gd:685–730, :1448` |
| Map | Full map draws no bosses. The region board adds a boss task with the exact boss position from the first visit, so a tracked task pins the boss. | `services_ui.gd:1947–2081`; `economy_inventory.gd:2497–2500` |

## 3. Rules that must not break

1. **Offline, single-player, zero Android permissions.** No accounts, no network.
2. **Zero story gates.** No boss or region may need a story step to open. Lair keys come from the same region, with no story prerequisite.
3. **Any boss order.** Keys and levels give hints and warnings, never a hard lock, except the 2 gates that already exist (throne 3 shards, tower floors).
4. **Every boss has a weakness.** Lair design must keep and show the weakness object.
5. **Weakness objects stay reachable.** A lair must not hide the weakness behind a second gate.
6. **Old saves load.** Every new save field gets a default in `from_dict`.
7. **Balance floor.** The existing bot must still kill the Bridge Keeper and one region boss with the new systems. Existing suites must pass: `smoke_test` (716), `balance_sim_test` (21), `audit_boss_kill_test`, `p0_5_fresh_bot_test`, `audit_inventory_test` (56), `audit_narrative_test` (63), and the `audit_p*` suites.
8. **Optional stays optional.** A side room, a gate-room tool, a waystone, a cross-lair short cut and the quiet echo state never block a boss, a region or a key.

## 4. Design summary

Turn each of the 18 bosses into a **lair with a story**:

- Find the lair door in the region. Read the door inscription. Open it with the region key.
- Walk through a short themed interior. Beat 2 rooms of boss-themed mobs. The weakness is hinted by a mural and a first room prop.
- Enter the boss arena. Fight the boss at its fixed level and rank. The locked gate closes behind the hero.
- Win. Take the sigil (shard, key item), the **signature item** (first kill, always), a chance at the **boss pet** (rare), and a **heart material** (used to upgrade the signature item).
- The echo (replay) keeps the same lair and the same door. It drops the pet chance, the heart material and a small chance at the signature item again.

## 5. Feature A and C — Lair access, story and themed interior

Full access reasoning is in `audit/BOSS-ACCESS-AUDIT-v2.2.0.md`. This plan turns it into work.

### 5.1 Access staging

**Stage 1 (locked door, no new interior, about 1 week)**
- Move each open-world boss into a lair point 120–260 px behind a door prop near the current arena. Boss sprite, arena rectangle and weakness objects stay as they are, but they become invisible and inactive until the door opens. The fight starts on the door, not on a walk-in rectangle.
- One key per region: `lair_key_<region>` (`key_lair_valley`, `key_lair_forest`, `key_lair_marsh`, `key_lair_desert`, `key_lair_heights`, `key_lair_ruins`, `key_lair_throne`, `key_lair_waste`, plus 8 East keys). Boss keys: bridge has none (first boss); throne keeps the 3 shards as its key; waste keeps its endgame path gate; the tower keeps its floor keys.
- Key sources per region, no story step: region elites (about 8–10 kills, pity at 12), or the region dungeon chest (one key per clear, 10% chance to drop early), or the region NPC for dinars. Show the hint on the locked prompt.
- Door prompt: region name, key name, key source, **boss level and rank**, and the weakness hint. If the hero's combat level is 8 or more below the boss level, add a red warning line: "خطر: مستوى الزعيم ٤٥ — مستواك ١٢".
- **One key, one door.** The first key opens the lair for good. The key is spent once and `lair_opened` records it. Later entries are free. A death or a retreat inside the lair does not ask for a new key.
- **The key is the Big Key (Z1).** The region key is an ornate key. The door shows the boss emblem, the level, the rank and the weakness icon. The emblem stays lit after the first open, so the player can see which lairs are open.
- **Waystone after the first open (Z7).** An opened lair appears on the hub flame list ("طريق اللير") as free travel. A lair that was never opened does not show. This is a convenience, not a gate.
- No walk-in reset: while the fight is active, the arena is a hard clamp. Keep the pause-menu emergency escape so no soft-lock is possible.
- Map: no boss pin until the lair is opened once or the region NPC sells the rumor (for dinars). After the first kill, the echo may show a pin. The region board boss task shows the region and a hint, not coordinates, before discovery.
- Remove the `boss_echo` task `target_pos` or replace it with the lair door position; the full map draws the discovered lair door, not the boss.

**Stage 2 (lair interiors, 2–3 weeks)**
- Build 18 lair interiors (16 world bosses + 2 tower floors keep their rooms) with the existing dungeon builder (`_p22_layout`, `_p22_build_interior`, `_p22_enter`). Do not merge the 8 side dungeons into the boss lairs yet (Option C in the access audit).

### 5.2 Lair anatomy (every lair follows this)

| Room | Size | Content | Purpose |
|---|---|---|---|
| 1. Antechamber | 380 × 360 px | Entry door (rear), 2 mob waves (boss-themed set), mural with the backstory panel, 1 signature prop, 1 **optional** locked side door (small key from wave 2) | Show the story and the mob family before the boss |
| 2. Gate room | 420 × 360 px | Gatekeeper mini-boss (one elite of the lair family, name tied to the boss), a **weakness preview object** (one of the boss's weakness objects, safe to touch), the matching **weakness tool** (one use), 1 chest with 1–2 heart materials | Teach the weakness before the fight |
| 3. Arena | 560 × 540 px (exists) | The boss, all weakness objects, exit gate (opens on kill) | Reuse the current arena rect and trigger code unchanged |

- Text signs are Arabic, on the mural and at the door, in the same style as the shrine lore lines.
- **Optional side room (Z4).** 220 × 220 px, behind the side door. It holds 1 heart material and 1 lore tablet (`tablet_ar`). The small key drops from wave 2 of room 1 (guaranteed). The boss path never needs it. The room can be re-entered, so nothing is missable.
- **Weakness tool (Z2).** One tool per lair, guarded by the gatekeeper. It has one use in the arena, fires the boss weakness at once (for example, ring the copper bell, pull the cold anchor chain), then breaks. The arena weakness objects stay and work as today. The tool lives only in the lair session, so it is not saved.
- **Quiet echo (Z5).** After the first kill, the echo entry is quiet: room 1 has no waves, the gatekeeper is a statue, the mural glows. Echo HP and the loot table do not change.
- The 8 side dungeons keep their waves, mini-boss and chest. They get one change: their chests can drop the region lair key early, and their mini-bosses drop the 5 starter pets (see section 7). This gives the dungeons a role in the boss path without merging them.

### 5.3 Boss backstory system

Each of the 18 bosses gets a **backstory packet** in `data/narrative_data.json` (one new array, `boss_lore`, keyed by `boss_id`). A packet has 6 fields:

| Field | Length | Where the player sees it |
|---|---|---|
| `title_ar` | A short title | Boss bar subtitle, journal |
| `inscription_ar` | 1–2 lines | On the lair door, before entry |
| `lore_ar` | 3–5 sentences | Mural in room 1 and journal after the first kill |
| `weakness_reason_ar` | 1 sentence | Why the weakness exists (shown with the weakness hint) |
| `loot_reason_ar` | 1 sentence | Why the boss holds the signature item and the pet |
| `tablet_ar` | 1–2 lines | On the side-room tablet (Z4): one more weakness hint in the boss's own words |

Story rules:
- Each boss is tied to one world fact: the first forge, the Veil, the drowned city, the seventh line, the wells, the tower. Every lair explains why that boss guards that place.
- The backstory explains the weakness and the loot. The weakness is never random.
- No packet names a boss's death or the player's future choice (the endgame path stays open).
- 18 packets × 6 fields = 108 Arabic strings. One writer, one review pass with `audit_narrative_test` text checks.

**Working story seeds (English drafts; final text is Arabic in `boss_lore`).**

| # | Boss | Working story seed |
|---|---|---|
| 1 | Bridge Keeper | The valley's first smith bound the bridge to the ember forge with four cold anchors. He guards the toll so no one crosses the Veil unburned; his heart is chained to the same anchors. |
| 2 | Shadow Weaver | A weaver traded his shadow to keep the forest's light alive. Now he spins silk from stolen shadows and cannot leave the dark he made. |
| 3 | The Diver | A pearl diver dove to bring back the copper bell that warns the marsh. The water gave him gills and kept his name; he rings the bell to remember it. |
| 4 | The Marid | A water spirit sealed under the desert well. The sand stole his lake, so he steals the thirst of every traveler who comes for water. |
| 5 | The Builder | The smith who forged the first king's chain. His hands froze into the ice anvil; the forge still works, fed by what he grips. |
| 6 | Scribe of the Covenant | The king's scribe who wrote the contract that drowned the city. He still signs names, and every signature costs a year of someone's life. |
| 7 | The Seventh King | Seventh of the line that wore the Veil as a crown. He traded his name for the seal; now the throne wears him, and the seal keeps him seated. |
| 8 | Rootheart | The first tree the smiths cut. Its root drank the ash of every failed forge and grew a heart that beats only when the braziers burn. |
| 9 | Warden of the Nebula | Keeper of the first lantern who stared into the Veil to count the stars that answer. The stars looked back, and hung lamps in his eyes. |
| 10 | Prince of Salt | A caravan prince who taxed water. The salt kept him and his court as statues that still thirst. |
| 11 | Lady of the Reed | The ferrywoman who rang the bell for the drowned. The reed took her voice; the bell rings for her now. |
| 12 | Smith of the Peaks | The Builder's apprentice, the one hand that did not freeze. He keeps forging chain links he was never allowed to finish. |
| 13 | Scribe of the Wells | A contract scribe who wrote each well as a debt. When the water ran out, he kept the ledger and calls thirst "payment". |
| 14 | Keeper of the Balcony | The last watchman who sat on the cold seat and listened to the Veil until it answered with his own voice. |
| 15 | Judge of the Tide | The judge who sentenced the drowned city. He drowned with the verdict in his mouth, and the tide carries out his sentence. |
| 16 | Root of Ruin | The first root that ate a king's ash. Every fallen thing grows again through it; that is why the waste never empties. |
| 17 | The Proud King | A king who climbed the tower to own the sky. The mirror shards show him the one thing he cannot rule, and he breaks them on everyone who climbs. |
| 18 | Ash Grasper | The first smith who burned himself to feed the ember forge. He grasps every ash that leaves the forge, so the tower never cools. |

### 5.4 Themed lair table (art and mobs before the boss)

Every lair gets: 1 family (floor tile, wall pair, 2 props), 1 signature prop, 1 mural, 1 door prop, and a mob set from the boss's own region list. 4 lairs need a new mob type that appears only there (marked "new").

| # | Boss | Lair working name | Family / art | Room 1–2 mobs (from existing data unless marked) | Signature prop |
|---|---|---|---|---|---|
| 1 | Bridge Keeper | Bridge Watchtower | foundry + bridge gate | crawler, dancer, blower | The four cold anchors on a chain |
| 2 | Shadow Weaver | Shadow Web Den | cave, forest tint | ayn_alzill, nasij_saghir, difdaa_alatma, haris_alsitar | A loom of hanging shadows |
| 3 | The Diver | The Sunken Dredge | cave, marsh tint | ghatis_saghir, saratan_alnuhas, sayyad_alqasab, wahsh_altin | A copper bell half in water |
| 4 | The Marid | The Marid's Well | ruin, desert tint | sand_crawler, shade_thief, heat_blower, bone_camel | A dry well with a water stain |
| 5 | The Builder | The Peak Foundry | foundry | frost_wolf, foundry_guard, ice_sculptor, iron_bear | The ice anvil with a frozen hand |
| 6 | Scribe of the Covenant | Archive of Contracts | ruin | shahid_alhibr, kalb_alahd, thuban_albarq, qadi_ghariq | A desk with a wax seal press |
| 7 | The Seventh King | Throne Hall | ruin, void tint | zill_al_arsh, hamsa_saghira, haris_alfaragh | The seal nail and an empty crown stand |
| 8 | Rootheart | The Heart's Burrow | cave, ash tint | jidhr_jai, ramad_mashi, haris_albawwar | A root that beats under the floor |
| 9 | Warden of the Nebula | Lantern Observatory | cave, east-star tint | ayn_alzill, nasij_saghir, difdaa_alatma, haris_alsitar | A ring of hanging lanterns |
| 10 | Prince of Salt | The Salt Court | ruin, white tint | sand_crawler, shade_thief, heat_blower, bone_camel | A throne of salt with a dry cup |
| 11 | Lady of the Reed | The Bell Estuary | cave, reed tint | ghatis_saghir, saratan_alnuhas, sayyad_alqasab, wahsh_altin | A bronze bell on reed ropes |
| 12 | Smith of the Peaks | The Peak Anvil | foundry, frost tint | frost_wolf, foundry_guard, ice_sculptor, iron_bear | A row of unfinished chain links |
| 13 | Scribe of the Wells | The Well Ledger | ruin, canyon tint | sand_crawler, shahid_alhibr, kalb_alahd | A wall of well ledgers |
| 14 | Keeper of the Balcony | The Veil Balcony | ruin, void tint | hamsa_saghira, haris_alfaragh, zill_al_arsh | Three cold seats facing the Veil |
| 15 | Judge of the Tide | The Tide Court | ruin, drowned tint | shahid_alhibr, thuban_albarq, haris_alarchive, qadi_ghariq | A judge's bench under dripping water |
| 16 | Root of Ruin | The Root Grove | cave, ash tint | jidhr_jai, ramad_mashi, haris_albawwar | A hollow tree full of ash |
| 17 | The Proud King | Tower Floor 6 | existing tower room | tower mobs (existing) | Mirror shard cluster (exists in fight) |
| 18 | Ash Grasper | Tower Floor 9 | existing tower room | tower mobs (existing) | The first forge mouth (exists in fight) |

Lair families: 8 (foundry, cave-forest, cave-marsh, ruin-desert, ruin, cave-ash, cave-east, ruin-drowned). 4 families exist today; 4 need a tile and prop variant.

## 6. Feature E — Boss level ladder (weak to strong)

Bosses get a **fixed level** and a **rank**. The level comes from the region band and does not move with the player. The rank groups bosses so a player can see the ladder.

| Rank | Level range | Meaning |
|---|---|---|
| I — Weak | 1–15 | First steps; the hero can win with starter gear |
| II — Rising | 16–30 | Needs one region gear set and potions |
| III — Seasoned | 31–45 | Needs weakness use and a signature item or two |
| IV — Elite | 46–55 | Needs upgrades, a pet and a full gear set |
| V — Apex | 56–60 | Endgame; needs a built hero, enchant tiers and a pet |

| Boss | Today: region band | Plan: boss level | Rank | Echo |
|---|---|---|---|---|
| Bridge Keeper | 1 | 3 | I | 6 |
| Shadow Weaver | 10 | 10 | I | 14 |
| The Diver | 20 | 18 | II | 24 |
| The Marid | 30 | 28 | II | 34 |
| Warden of the Nebula | 35 (East) | 35 | III | 40 |
| The Builder | 40 | 38 | III | 44 |
| Prince of Salt | 35 (East) | 40 | III | 45 |
| Lady of the Reed | 35 (East) | 44 | III | 48 |
| Smith of the Peaks | 45 (East) | 45 | III | 50 |
| Scribe of the Covenant | 50 | 48 | IV | 52 |
| Scribe of the Wells | 45 (East) | 48 | IV | 52 |
| The Seventh King | 55 | 55 | IV | 58 |
| Keeper of the Balcony | 55 (East) | 55 | IV | 58 |
| Judge of the Tide | 55 (East) | 56 | V | 60 |
| The Proud King | Tower floor 6 | 58 | V | 58 |
| Rootheart | 58 | 60 | V | 60 |
| Root of Ruin | 55 (East) | 60 | V | 60 |
| Ash Grasper | Tower floor 9 | 60 | V | 60 |

Rules:
- **No level lock.** A low-level hero may still open a lair and try. The door shows a red warning at 8+ levels below.
- **Boss stats scale from the level table, not from the hero.** `hp`, `dmg`, `acc`, `def` stay in the data, keyed by level. A hero who levels up does not make old bosses weaker or stronger. The ladder is the guide.
- **Echo scales to the echo level.** Echo uses stronger phases (existing echo multiplier stays).
- **Show the ladder in game:** boss bar shows `Level 45 · Rank III · Smith of the Peaks`; the region board shows the region rank range; the journal lists all bosses by rank, low to high, and marks the beaten ones (Z8). A 1 s splash at the boss door shows the title, level, rank and weakness icon; the echo skips it.
- **Boss XP and dinars follow the level** (table above replaces the current flat `xp` per boss; keep the current values as the base and adjust by ±10% in the balance pass).
- **Hero progress = highest combat skill** (already `_p24_player_level()`). Level-up of that skill raises the hero level and gives stat points (section 6b).

## 6b. Feature F — Hero stats and points on level up

Today skills rise by use, and perks come at fixed levels. Add player-chosen stats on top.

| Stat | Effect per point | Cap |
|---|---|---|
| Strength | +0.5 melee weapon damage | 60 |
| Vitality | +3 max HP | 60 |
| Agility | +0.5% dodge chance and +0.25% attack speed | 60 |
| Spirit | +0.5 magic damage and +0.2% tome page save | 60 |
| Fortune | +0.1% boss unique and pet drop chance (additive, shown as a number) | 25 |

- **Points:** 3 points per hero level after level 1. At level 60 that is 177 points. Stats cap at 60 (Fortune at 25), so a level 60 hero fills 3 stats and spreads the rest.
- **Hero level** = the higher of melee and magic skill level (the same value the board uses today). Add 1 point per level change of that value, saved as `hero_level_seen` so points are never lost or doubled.
- **Spend screen:** new "البطل" tab in the existing menu (next to skills). Shows the 5 stats, points left, `+` buttons, the effect of each point on damage, HP, dodge and drop chance, and a confirm step. Also a small `+` badge on the HUD when points are unspent.
- **Respec:** at the hub flame for 500 dinars, full refund. Free before level 10.
- **Display:** character sheet shows `قوة ١٢ · حيوية ٨ · رشاقة ٦ · روح ١٠ · حظ ٤` and the derived numbers.
- **Balance rule:** a hero with zero points spent must feel the same as v2.2.0. The balance pass checks a 0-point bot and a spread-point bot. The existing bot script spends points by a fixed rule (Vitality first for the first boss, then Strength/Fortune) so `audit_boss_kill_test` and `p0_5_fresh_bot_test` keep their meaning.
- **Save:** `stat_points`, `hero_stats`, `hero_level_seen`, `respec_count`. Old saves get defaults; on first load the game grants points for the current hero level minus 1. New save version 11, defaults filter in `from_dict`.

## 6c. Quest system check (2026-12-30) and fixes

I ran the quest checks on `audit/testgame220/` with headless Godot 4.8: the team test `audit_p2_6_test.gd`, a data check of `data/quests.json`, and a new test `audit_qst_runtime_test.gd` that feeds real save state into the quest sync function. No device run and no touch input. Logs: `audit/qst_test.log`, `audit/qst_runtime.log`.

### What works

- `audit_p2_6_test.gd`: **197 PASS, 0 FAIL**. The test needs the ZIP-root `quests.json` copy beside the project (`testgame220/../quests.json`). Without it: 195 PASS, 1 FAIL (test setup only, not a game defect). In the ZIP, `src220/quests.json` and `game/data/quests.json` are identical (MD5 `387e2600a4aa6e30a78c4995359de7aa`).
- Data: 97 quests (13 main, 7 regional chains × 6, 24 side, 18 boss). One root for the main chain and one per chain. All prereqs exist, no cycles. All targets, reward items and positions are valid. Boss quests cover all 18 bosses.
- Flow: accept → objective event → complete → reward paid once → journal opens → tracker and minimap pin follow the tracked quest → save/load keeps state → old saves default `quest_state`. A scripted `region_valley` + `main` playthrough passes.
- Sync of deeds done before accept works for: a boss killed earlier (`boss_bridge` 1/1), mob kill counts, gathered items by possession, lit shrines, and talk events.

### Bugs found (4 FAIL in `audit_qst_runtime_test.gd`)

| ID | What happens | Cause in code | Fix |
|---|---|---|---|
| Q1 | `main_08_any_three` completes after the Bridge Keeper plus **one** more boss. A warden or tower boss also counts, but gives no seal shard. The text says "two more kings" and "three shards". | Sync uses `defeated_bosses.size()` against `need: 2` (`_qst_sync_objective`, `quests_replay.gd:1727–1729`). The event path counts 2 kills after accept. The two paths disagree. | Sync `boss:any` from `progression.seal_shards.size() >= 3`. Event path accepts only `boss:` kills of the 7 shard bosses (`RA_/RB_/RC_BOSS_DEFS` rows with non-empty `shard`). Fix the objective text to "two more shard-bearing kings". Edit `tools/make_quests.py`, then regenerate both `quests.json` copies. |
| Q2 | A cleared dungeon does not count for the "enter <dungeon>" side quests (`side_05`..`side_12`). The same happens for `side_13` "enter tower" after a climb. The hero must enter again. | Sync checks only `fr_dungeon_active` and `vt_active` (`quests_replay.gd:1738–1742`). | Add the cleared checks: `FR_DUNGEONS.has(target) and int(progression.mx2_dungeon_clears.get(target, 0)) > 0`; `target == "tower" and int(progression.tower_best_floor) > 0`. |
| Q3 | `main_13_steadfast` "enter waste" stays 0/1 when the hero already visited the waste area and left, or teleported to the hub. The light objective counts. | `enter` sync is `target == region` (`quests_replay.gd:1739`). | Add a saved `visited_regions` array (default `[]`), append the region on every region change (`main.gd:138`, `economy_inventory.gd:511, 674, 852, 916, 926, 1824`), and sync `enter` from it. Seed old saves with `[region]`. |
| Q4 | Crafted-then-used items do not count for their craft quests (`side_02` food, `side_15` stuffed dates, `side_17` poison tome, `side_18` salted fish). A re-cook works. | Craft sync uses inventory possession only (`quests_replay.gd:1723–1724`). The craft event fires only for `wpn_cold_sword` (`economy_inventory.gd:312`). | Add a saved `crafted_once` array, append the output id in every craft success (smithing, cooking, tome binding). Sync `craft` from possession **or** `crafted_once`. |

Two more findings, not failures:

- **Q5 — Quest and boss XP go to melee only.** `_qst_maybe_complete` calls `_gain_xp("melee", ...)` (`economy_inventory.gd:2764`). The boss-kill XP calls do the same (`:631, :657, :809, :835, :1062, :1077, :1482`). A magic hero gains no combat skill from quests or from boss kills. Fix: add one helper `_gain_combat_xp(amount)` that gives the XP to the higher of `melee` and `magic` (or splits 50/50), and use it at all of these call sites. Test both builds.
- **Q6 — Quest discovery is hidden.** Quests are accepted only from the journal (`_qst_open_journal`). Add an "!" mark on an NPC with an available quest and a small HUD hint ("مهمة جديدة متاحة") the first time a quest opens. This needs no new save field.

Regression tests after the fixes: `audit_qst_runtime_test.gd` must reach 0 FAIL (B, C, C2, E pass; add Q3 and Q4 cases), `audit_p2_6_test.gd` stays 197 PASS, and `smoke_test.gd` stays 716 PASS.

## 7. Feature D — Unique boss loot and Feature H — Boss pets

### 7.1 Signature items (one per boss)

Rule: the first kill of each boss always drops its **signature item**. An echo kill drops 1 heart material, and 10% chance of the signature item if not owned. A duplicate signature item turns into 2 heart materials plus dinars. `heart_<boss>` materials upgrade the signature item from +0 to +5 at the region forge (same `upgrades` dict, same cost curve as weapons).

- **No floor drop for new loot.** The current loot code turns new inventory gains into ground drops (`_td_convert_gains`, `economy_inventory.gd:2249`). A hero who dies or leaves the lair can lose them. Signature items, heart materials, lair keys and pets go straight to the inventory with a popup. The existing staff and helm table (`_st_boss_loot`, `economy_inventory.gd:1343–1372`) stays a separate channel, so the first kill gives its staff chance and its signature item. Test the total count of each item.

Existing items are kept and promoted; new ones need an icon, a held sprite and a small effect VFX.

| # | Boss | Signature item (working name) | Base | Unique effect |
|---|---|---|---|---|
| 1 | Bridge Keeper | Crossing Hammer | exists (`wpn_crossing_hammer`) | Heavy hit on an anchor stuns the boss 1.5 s |
| 2 | Shadow Weaver | Silkbow of the Seventh Thread | exists (`wpn_darkwood_bow`) | Arrows slow 15% for 2 s |
| 3 | The Diver | Bellringer Spear | exists (`wpn_diver_spear`) | Ringing hit knocks back and breaks 20 shield |
| 4 | The Marid | Mirage Fang | exists (`wpn_shadow_dagger`) | 5% lifesteal; doubles in shade zones |
| 5 | The Builder | Builder's Chainbreaker | exists (`wpn_builder_hammer`) | Heavy attack breaks shields ×2 |
| 6 | Scribe of the Covenant | Covenant Pen | exists (`wpn_storm_pen`) | Seals the target: +10% damage taken for 4 s |
| 7 | The Seventh King | The Unnamed Crown (helm) | exists (`crown_void`) | Immune to fear; +10% XP |
| 8 | Rootheart | Heartroot Maul | new | Every third hit roots the target 1 s |
| 9 | Warden of the Nebula | Starlit Shroud (armor) | exists (`armor_nebula_cloak`) | +2% dodge in the dark; lantern light +15% |
| 10 | Prince of Salt | Salt-Edge Saber | exists (`wpn_salt_sword`) | Brine burst: +15% damage to soaked/softened targets |
| 11 | Lady of the Reed | Reed-Song Spear | exists (`wpn_reed_spear`) | Hits mark the target; 3 marks = 1 s lift |
| 12 | Smith of the Peaks | Anvil's Verdict | exists (`wpn_anvil_hammer`) | +20% damage to frozen targets |
| 13 | Scribe of the Wells | Wellspring Quill | exists (`wpn_well_quill`) | Water flask restores +50%; hit splashes water |
| 14 | Keeper of the Balcony | Balcony Aegis (armor) | exists (`armor_balcony`) | First hit in a fight is blocked; +10 HP |
| 15 | Judge of the Tide | Verdict of the Tide | exists (`wpn_tide_hammer`) | Lightning rod charges faster; +10% damage in water |
| 16 | Root of Ruin | Ruinroot Scythe | new | Kills heal 3% HP; heavy attack hits all in 140 px |
| 17 | The Proud King | Mirror Kingslayer | new | Copies 10% of damage taken into the next hit |
| 18 | Ash Grasper | Ashgrip Greatsword | new | +10% damage per burning brazier; leaves embers on hit |

Existing signature items already have icons (`btv_wpn_*`, `btv_icon_*`). All 18 need a **held weapon sprite** (section 8). 4 new items need icons and 4 new effect VFX.

**Cross-lair short cuts (Z6).** A signature item may speed up another boss's weakness. It never replaces the weakness objects in the arena. Working pairs (P4 checks each against the weakness code):

| Signature item (from) | Helps | Optional short cut |
|---|---|---|
| Crossing Hammer (Bridge Keeper) | Scribe of the Wells | A heavy hit breaks a well desk in 1 hit (today 3) |
| Anvil's Verdict (Smith of the Peaks) | Judge of the Tide | A frozen lightning rod charges on the next hit |
| Bellringer Spear (The Diver) | Keeper of the Balcony | The ring cracks a cold seat in 1 hit (today 3) |
| Verdict of the Tide (Judge of the Tide) | Root of Ruin | The rod charge lights a root brazier from range |

### 7.2 Boss pets (one per boss)

Rule: each boss has one unique pet at a **2% drop** on kill, **4% on echo**, with a pity counter (`pet_pity_<boss>`): guaranteed at 50 kills. Fortune adds to the chance. A pet is never sold in the stable; the 5 current stable pets move to the 8 dungeon mini-bosses (each mini-boss drops one of the 5 at 15%, or the stable keeps them at a high dinar price as a fallback). The pet collection screen becomes the boss pet list, with empty slots (silhouette) for undiscovered pets.

- **One pet out.** `active_pet` already allows one pet, and the existing bonuses check it. Keep that rule. A pet bonus works only while the pet is out.
- **Pet ids come from one list.** `from_dict` keeps a hard-coded list of 5 pet ids and drops any other id on load (`progression_data.gd`, `pets_owned` block). Build that check from `P2_PETS.keys()` before adding 13 pets. The collection total `pet_total` uses `P2_PETS.size()` (`quests_replay.gd:1448`), so it follows the table on its own.
- **Pet collision.** The pet must not block the hero or the exit gate. Reset the pet to the hero after a teleport, a respawn and a room change.

Each pet has one **active bonus** and one **fight behavior**. All 18 use the same pet controller (loyalty, bite cooldown, move follow) with data fields: `bonus_kind`, `bonus_value`, `attack_kind`, `attack_damage`, `pet_level`.

| # | Boss | Pet (working name) | Bonus | Fight behavior | Art |
|---|---|---|---|---|---|
| 1 | Bridge Keeper | Ash Pup | +10% dinars | Bites for 4 + 3×lvl | exists (idle + move) |
| 2 | Shadow Weaver | Shadow Owl | Ambush warning | Bite + sees hidden mobs | exists |
| 3 | The Diver | Copper Crab | +gather yield | Bite + opens clams | exists |
| 4 | The Marid | Sahd Falcon | +5% move speed | Bite from range | exists |
| 5 | The Builder | Frost Pup | — | Strong bite | exists |
| 6 | Scribe of the Covenant | Ink Wisp | +5% XP | Marks a target (+5% damage taken) | new |
| 7 | The Seventh King | Throne Hound | +15 max HP | Taunts the boss 1 s every 12 s | new |
| 8 | Rootheart | Root Sprout | +1% HP regen / 5 s | Roots the target 1 s | new |
| 9 | Warden of the Nebula | Lantern Moth | +10% lantern radius | Glows; reveals weakness objects | new |
| 10 | Prince of Salt | Salt Gecko | +10% thirst resist | Throws salt that softens armor | new |
| 11 | Lady of the Reed | Reed Heron | +5% fishing speed | Long peck attack | new |
| 12 | Smith of the Peaks | Ember Fox | +5% forge upgrade chance | Burns the target for 3 s | new |
| 13 | Scribe of the Wells | Well Toad | +1 flask use | Spits water (soaks the target) | new |
| 14 | Keeper of the Balcony | Veil Cat | +3% dodge | Dodges and trips the boss | new |
| 15 | Judge of the Tide | Storm Eel | +2% shield break | Chain lightning for 3 targets | new |
| 16 | Root of Ruin | Ash Beetle | +10% ash yield | Rolls through mobs | new |
| 17 | The Proud King | Mirror Wisp | +3% crit | Copies the hero's next hit at 30% | new |
| 18 | Ash Grasper | Cinder Imp | +10% ember damage | Throws embers (burn) | new |

New pets: 13. Each needs 4 sprites (idle, move 1, move 2, attack) at the existing pet frame size, named `btv_pet_<id>_<state>_v04.png`, plus 1 icon. Total 13 × 5 = 65 new files. The 5 existing pets need 1 attack frame each (5 files).

## 8. Feature G — Armor look, weapon look, upgrade and enchant visuals

### 8.1 Hero armor look (layered sprites)

Today the hero is one base sprite set, and an outfit cosmetic only tints it. Add armor layers drawn on top of the base hero, in the same facing and frame:

- Keep the base hero body (skin, boots base, trinket). Draw **armor layer** (torso + arms) and **helm layer** (head) on top, depth-sorted with the hero.
- Each layer follows the same frame table as the hero: idle 2, walk 4, atk1 windup/strike, atk2, atk3, heavy windup/strike, dodge 1, hurt 1, mine 1–2, chop 1–2, for 4 facings.
- Group the 11 armor items and 7 helms into **6 visual sets** so art cost stays bounded:

| Set | Covers armor items | Covers helms | Look |
|---|---|---|---|
| Ash Smith | bridge_ash, shadow_cloak, salted_copper | bridge_keeper, veil | Leather and ash cloth, brass trim |
| Marsh | frost_fur (light), shadow_cloak (dark) | diver_mask | Bronze scales, reed weave |
| Desert | shade_cloth, marid, salted_copper | marid | Wrapped cloth, sand glass plates |
| Frost | frost_fur, frost_iron | builder | Fur mantle, ice iron plates |
| Archive | archive, balcony | katib | Ink-blue robes, bronze mask |
| Void | void, nebula_cloak | crown_void | Veil-touched dark plate, star seams |

- `GEAR_DEF` gets a `look` field (`armor_look`, `helm_look`). When empty, the hero is bare (today's look).
- **Upgrade tier effect:** +3 adds a metal sheen frame; +5 adds a thin ember rim. One overlay mask per set, not per tier.
- **Boots:** change the walk dust and step sound only (no new frames). **Trinket:** lantern color glow at the belt (exists for cosmetics).
- The 6 outfit cosmetics stay as dyes: a tint on top of the armor layer, not a replacement.
- Cost: 6 sets × 2 layers (armor, helm) × 4 facings × ~24 frames. To cut the cost: draw **armor layer only for 4 facings and 12 core frames** (idle 2, walk 4, atk1 2, heavy 2, dodge 1, hurt 1) and let the work animations (mine/chop) reuse idle. That is 6 × 2 × 4 × 12 = **576 frames**. Start with 2 sets (Ash Smith, Void) in phase 2 to prove it, then the other 4.

### 8.2 Weapon look on the hero

Today the hero holds nothing. Add one **held weapon sprite** attached to the hero's hand:

- One painted weapon sprite per weapon family look: 7 families (hammer, sword, spear, bow, staff, dagger, quill) + 4 new signature shapes (maul, scythe, greatsword, mirror blade) + 18 signature skins. Total about 29 held sprites, one each, rotated to the attack direction. No 4-facing redraw needed.
- 12 weapon items now share icons through fallbacks (`_weapon_icon_path`). Give each signature item its own icon and held sprite.
- **Upgrade tier look:** tiers 0–2 = base; 3–4 = thin glow edge; 5 = bright edge + small sparks. Show with 3 shared glow masks colored by gem socket (7 gem colors exist) and 1 ember particle.
- **Enchant look:** the socket gem color tints the glow and adds 1 orbiting mote. Enchant success plays the existing forge effect on the weapon in hand.
- The HUD attack button icon (exists) follows the same glow.

## 9. Asset list and naming

| Group | Files | Notes |
|---|---|---|
| Lair doors, keys and marks | 8 doors + 8 key icons + 8 region emblems + 1 small-key icon + 1 cleared seal | Reuse `btv_prop_bridge_gate_v01.png`; 4 new region gate variants, 8 key icons; the side-room tablet reuses the mural frame; the tool reuses the weakness object art |
| Lair families | 4 new floor tiles + 4 new prop sets (2 props each) | 3 families exist (cave, ruin, foundry) |
| Murals | 18 panels (or 1 panel + text overlay) | One per lair; text from `boss_lore` |
| Signature props | 16 world lairs (2 tower props exist) | From the table in 5.4 |
| Signature weapons | 4 new icons, 4 new held sprites, 4 effect VFX | 14 exist; all 18 need a held sprite (29 total in 8.2) |
| Hero armor layers | 576 frames (6 sets × 2 layers × 4 facings × 12) | 2 sets first (192 frames) |
| Hero weapon glow | 3 masks per family, 7 gem colors, 1 particle | Shared |
| Boss pets | 13 × 5 = 65 files + 5 attack frames | Frame size same as current pets |
| UI | 5 stat icons, rank badge (5), lair key slot, pet card silhouette, 2 new buttons | Reuse the existing UI kit |
| Sound | 8 region door open, 18 pet calls (optional) | Audio was not reviewed in this audit |

Naming follows the existing rule: `btv_<type>_<name>_v04.png`. `_tex()` auto-upgrades `_v01`/`_v02` paths to `_v04`, so new art drops in without code changes where the name matches.

## 10. Save data changes (version 10 → 11)

| Field | Type | Default for old saves |
|---|---|---|
| `hero_stats` | Dictionary (`strength`, `vitality`, `agility`, `spirit`, `fortune`) | all 0 |
| `stat_points` | int | points earned for current hero level − 1 × 3 |
| `hero_level_seen` | int | current hero level |
| `lair_keys` | Dictionary region → count | `{}` |
| `lair_discovered` | Array | `[]` |
| `lair_opened` | Array | `[]` |
| `lair_side_looted` | Array (lair id list, from Z4) | `[]` |
| `boss_lore_seen` | Array | `[]` |
| `signature_owned` | Array (or derive from inventory) | derive |
| `pet_pity` | Dictionary boss → kills | `{}` |
| `visited_regions` | Array (from P1b, fix Q3) | `[region]` |
| `crafted_once` | Array (from P1b, fix Q4) | `[]` |
| `look_cache` | not saved | derived from gear |

Add all fields to `from_dict`, `to_dict` and the defaults filter. A smoke test must load a v10 save and get the points.

Save safety facts from v2.2.0 (`economy_inventory.gd:319–470`): the save writes atomically through a `.tmp` and `.old` file, keeps two backups, carries a SHA-256 checksum, and archives a save from a newer version instead of overwriting it. Keep all of these in v11. Rules:
- Every new id that `from_dict` accepts (pets, gear, weapons, dungeons, bosses, lore keys) comes from the const tables, not from a new hard-coded list.
- A v10 save file and its v10 backup must load as v11 with defaults, a valid checksum and no lost item.
- A v11 save read by an older build must still land in the future archive, not get overwritten.
- New tests: `audit_save_v11_test` (v10 → v11, round trip of every new id, checksum, future save).

## 11. Phased plan

Effort is for one developer plus one artist. Art is the critical path. Each phase ends with a working build and the existing tests green.

| Phase | Work | Effort | Done when |
|---|---|---|---|
| **P0 — Stability baseline** | Freeze a test copy of v2.2.0. One runner script runs all suites and prints one exit status per suite. Record the baseline numbers. Make `audit_p2_6_test.gd` copy the root `quests.json` by itself. | 1–2 days | Baseline table in section 14.1 matches the runner output; every suite gives one PASS/FAIL line |
| **P1 — Design lock** | Write the 18 `boss_lore` packets (6 fields each, with `tablet_ar`), the level table, the 18 signature items, the 18 pets, the key table. Add numeric data fields only (no visuals). | 3–4 days | `audit_narrative_test` extended: 18 bosses × 6 lore fields non-empty; level table covers 18 bosses; every boss has a signature item and a pet id |
| **P1b — Quest fixes** | Q1 shard count for `main_08`, Q2 dungeon/tower clear sync, Q3 visited regions, Q4 crafted-once log, Q5 combat XP, Q6 quest hint. Add `visited_regions` and `crafted_once` to the save v11 defaults, to `from_dict` and to the section 10 table. Regenerate both `quests.json` copies. | 2–3 days | `audit_qst_runtime_test.gd` 0 FAIL with new Q3 and Q4 cases; `audit_p2_6_test.gd` 197 PASS; `smoke_test.gd` 716 PASS |
| **P2 — Hero stats and points** | Save fields, point grant, "البطل" screen, respec, `max_hp`/damage/dodge hooks, HUD badge, bot spend rule. | 5–7 days | New `audit_stats_test`: earn, spend, cap, respec, save/load, old save migration. `balance_sim_test`, `audit_boss_kill_test`, `p0_5_fresh_bot_test` pass with a 0-point and a spent-point bot; a v10 save loads with the right points, and every new id survives `to_dict` → `from_dict` |
| **P3 — Lair doors and boss ladder** | Door props and prompts, 16 region keys + sources, hard clamp during fight, no walk-in trigger, level and rank on the bar and the door, door emblem, boss splash, red warning, map and board pin change, journal boss page with 4 marks and rank order, hub waystone for opened lairs. | 7–10 days | New `audit_lair_test`: no fight without the key; key consumed; no exit during fight; warning at 8 below; no pin before discovery; re-entry needs no key; waystone lists only opened lairs; journal marks per boss; death in a lair keeps gear and the spent key; bot opens the first lair and kills the Bridge Keeper |
| **P4 — Unique loot and pets (logic)** | Signature item table, first-kill and echo drops, duplicate to heart materials, +0..+5 upgrade at the forge, cross-lair short cuts (Z6), pet drop with pity, pet controller bonuses and attacks, 5 stable pets moved. New pets reuse existing sprites until art lands. | 7–10 days | New `audit_loot_pets_test`: first kill gives signature; duplicate gives hearts; echo pet chance and pity; each pet bonus applies in a test fight; keys, hearts, signature items and pets never land as ground drops; 18 pet ids survive save/load; inventory and collection suites pass |
| **P5 — Lair interiors, story delivery and theming** | 16 lair interiors in the 3-room shape with the dungeon builder, themed mob sets, weakness preview, optional side room with the small key, gate-room tool, quiet echo state, mural and tablet text, 8 dungeon chests drop keys. | 10–14 days | New `audit_lair_interior_test`: enter, 2 waves, gatekeeper, arena, weakness preview, exit opens on kill; mob ids match the lair table; the boss falls to the arena weakness objects without the tool; the side room needs only the small key and never blocks the boss; the echo entry is quiet after a kill; mural and tablet text present |
| **P6 — Art and animation** | Armor layers (2 sets, then 4), held weapons + glow, 13 new pets + attack frames, 4 new signature icons, lair families, props, murals, doors, keys, UI icons. | 4–6 weeks with 1 artist | `audit_p1_7` style art test: every id has a file; no missing texture; hero look changes on equip in a headless check; screenshots reviewed; `audit_font_test` and `audit_layout_test` pass with all new text; size and frame budgets in 14.5 met |
| **P7 — Balance, device and store** | Re-tune boss HP/damage to the level table, bot runs with and without the signature items and pets, device pass (install, touch, 30/60 FPS, save), the 13-step playtest in 14.7, new store screenshots. | 4–6 days | All suites pass; all gates in 14.5 pass; the 13-step playtest in 14.7 is done on a phone; one full device playthrough from level 1 to the Rootheart; screenshots from the final build |

Order rule: P0 first, then P1 and P1b. P2 and P3 can run in parallel. P4 needs P1 and P3. P5 needs P3. P6 can start the armor sets after P2 and the pets after P4. P7 last.

## 12. Risks

| Risk | Mitigation |
|---|---|
| Art volume (about 700+ new frames) | 2 armor sets first; armor layer only on 12 core frames; pets and weapons share templates; 1 artist brief with a style sheet |
| Balance breaks (stat points add damage and HP) | Boss stats follow the level table; 0-point bot must match v2.2.0; re-tune in P7 |
| Key gates turn into story gates | Keys drop in the same region with no story flag; automated test walks key sources for every region |
| Hard clamp soft-locks the hero | Pause-menu emergency escape stays; test covers it |
| Level ladder feels like a lock | No hard lock; only a warning; any order still works |
| Old actions and tests assume open arenas | Update `audit_boss_kill_test`, `playtest_agent`, `smoke_test` paths in P3, not by weakening checks |
| Story text breaks the endgame choice | Lore review rule: no packet mentions the Tree choice or the hero's path |
| Quest edits drift between the two `quests.json` copies | Edit `tools/make_quests.py` only, then regenerate; add an MD5 check to the test |
| v11 load deletes new pets, keys or items (`from_dict` hard-coded lists) | Build every accept-list from the const tables; `audit_save_v11_test` round-trips every new id |
| New loot turns into a ground drop and is lost on death or exit | Keys, hearts, signature items and pets go straight to the inventory; test the drop totals |
| New items show as raw ids in the inventory | Each new id gets a name row (`ITEM_AR`, `INV_EXTRA_AR`, `WEAPONS` or `GEAR_DEF`), an icon and a lore line; art/name test loops over every new id |
| New Arabic text overflows or misses glyphs | `audit_font_test` and `audit_layout_test` are phase gates for every new screen and table |
| APK size, boot time and frame time grow with 700+ art files | Budgets in 14.5; lazy-load lair art; `perf_profile` rerun with a pet and armor layers on |
| Two loot channels pay the same item twice | One boss loot function, one result table; test the total per kill |
| Scope creep into online or MMO features | The plan stays offline; no account, no trade, no leaderboard |
| The side room or the gate-room tool turns into a second gate | The side door is optional; the small key drops in room 1; the tool breaks after one use; the arena weakness objects stay; test the boss with only the region key |
| The waystone marks hidden lairs or skips a region | Only lairs opened once are listed; no pin before discovery; the door warning still shows |
| The quiet echo state forks the fight or loot code | One flag hides the waves and freezes the gatekeeper; echo HP and the loot table do not change; test the echo drop totals |
| Cross-lair short cuts over-power a boss | A short cut is one hit or one timer off, never the only answer; P7 bot run with and without the items |

## 13. What I could not verify

- Any of this in a running game or on a phone. This is a plan from code reading.
- Curse of Aros current stats, pet and boss-drop details from a live source. Web search was unavailable in this audit. The comparisons use general knowledge of the game.
- Whether the existing balance tolerates 177 stat points without a re-tune. That needs the P2 bot runs.
- Art cost in real hours. The counts are from the current sprite frame tables, not from an artist estimate.
- Quest behaviour on a phone or with touch input. The quest check is headless: the team test passes 197 checks after the test copy fix, and my runtime test shows 4 real sync gaps (Q1–Q4). The quiz of every quest by a human player was not done.
- Phone install, touch feel, audio, phone FPS and memory, and the APK signature. Section 14 adds headless checks and budgets only. The device gate in P7 is still needed.
- Balance of the signature items and the 18 pets. That needs the P4 and P7 bot runs.
- Zelda: A Link to the Past details in section 15. They come from general knowledge of the game. Web search was not available, so the comparison is not live-verified.

## 14. Stability and playability check (2026-12-30)

This section is the "check everything" pass. I re-read the v2.2.0 source and ran the fast suites again on `audit/testgame220/` with headless Godot 4.8. These are rules for the plan, not code changes.

### 14.1 What I checked and saw today

| Check | Result | Note |
|---|---|---|
| `world_invariant_test.gd` | 8 PASS, 0 FAIL | hub guard holds |
| `audit_font_test.gd` | 7 PASS, 0 FAIL | covers current text only; new text needs a rerun |
| `audit_touch_test.gd` | 27 PASS, 0 FAIL | one finger owns the stick |
| `audit_layout_test.gd` | 42 PASS, 0 FAIL | 16:9, 20:9 and 4:3 fit |
| `audit_inventory_test.gd` | 56 PASS, 0 FAIL | item texts and slots |
| `audit_narrative_test.gd` | 63 PASS, 0 FAIL | text tables |
| `smoke_test.gd` | 716 PASS, 0 FAIL | main flow |
| `audit_qst_runtime_test.gd` | 9 PASS, 4 FAIL | Q1–Q4, fix in P1b |
| Other v2.2.0 suites (earlier run, not rerun today) | pass | `balance_sim` 21, `p0_5_fresh_bot` 14, `audit_boss_kill` pass, `playtest_agent` pass, `p1_3` 108, `p1_4` 66, `p1_5` 61, `p1_7` 525, `p2_1` 393, `p2_2` 171, `p2_3` 135, `p2_4` 361, `p2_5` 478, `p2_6` 197, `p2_7` 38, `perf_profile` ran |
| Save safety (code reading) | good base | atomic write, 2 backups, SHA-256 checksum, future-save archive (`economy_inventory.gd:319–470`) |
| Assets and size (disk reading) | read | source 59 MB: sprites 3,832 files / 37 MB, audio 156 files / 12 MB, UI 72 files / 4.3 MB, video 2 files / 4.3 MB; APK 61,242,761 bytes |
| Desktop perf (earlier `perf_profile.gd`) | read | boot 2.06 s internal; hub idle p95 3.56 ms; 30-mob fight p95 8.04 ms; boss fight p95 4.58 ms. VM desktop numbers, not a phone |
| Tables the plan touches | read | `WEAPONS` has 30 rows; `GEAR_DEF` has 23 rows (section 2 fixed from 22); `P2_PETS` has 5 rows; all 14 existing signature items have a weapon or gear row |

Not checked: phone install, touch feel, audio, phone FPS and memory, APK signature.

### 14.2 Stability rules (must hold in every phase)

| ID | Rule | Check |
|---|---|---|
| S1 | Save v11 keeps the atomic write, the two backups, the checksum and the future-save archive. A v10 save and its backup load with defaults; no item is lost. | `audit_save_v11_test` |
| S2 | No new hard-coded id list in `from_dict`. Accept-lists come from the const tables (`P2_PETS`, `GEAR_DEF`, `WEAPONS`, `FR_DUNGEONS`, boss tables). | round trip of every new id |
| S3 | Every new item id has a name and an icon. `mat_*` goes to materials and `key_*` to special (`_inv_category`, `economy_inventory.gd:1905`). A missing name shows the raw id (`_inv_name`, around `:1887–1897`). | loop over every new id |
| S4 | Keys, heart materials, signature items and pets go straight to the inventory. They never use `_td_convert_gains`. The staff/helm table stays a separate channel. | drop-count test |
| S5 | A lair stays open after the first key (`lair_opened`). Death in a lair resets the fight, keeps gear and respawns at the region shrine. The spent key is not asked again. | `audit_lair_test` |
| S6 | No soft-lock: escape works from every room, the gate menu and the pause menu (`save_title_flow.gd:817, 824, 1108–1126`); load mid-fight runs cleanup. | 4 cases: leave, die, close the app, load |
| S7 | One active pet. The bonus works only while the pet is out. The pet never blocks the hero or the exit and resets to the hero after a teleport, respawn or room change. | `audit_loot_pets_test` |
| S8 | Keys never need a story step. Every key has 3 sources in the same region (elites, dungeon chest, NPC for dinars). | test walks all 16 keys |
| S9 | A hero with 0 points spent matches v2.2.0. The balance bot ignores signature items and pets in the baseline checks. | `balance_sim_test`, bot tests |
| S10 | The 7 shard bosses, the throne 3-shard gate and the tower floor keys stay unchanged. | `audit_boss_kill_test`, `smoke_test` |
| S11 | Optional layers never gate: the side room, the gate-room tool, the waystone, the cross-lair short cut and the quiet echo never block the boss, a key, a region or the shard path. | `audit_lair_test`, `audit_lair_interior_test` |

### 14.3 Playability rules

1. **First-time hints.** One short line each, in the existing hint style: first stat point, first key, first pet, first lair door, first echo. Save the seen state in the existing `ev_seen` or `col_seen` dicts; no new screen.
2. **Door prompt is enough to act.** Region, key name, key count, key source, boss level, rank, weakness hint and the red low-level warning. The inventory shows the key count.
3. **Stat screen is clear.** Show the exact effect before spend, with a confirm step. Touch targets at least 48 px. New text must pass `audit_font_test` and `audit_layout_test`.
4. **Quests and bosses work for magic heroes too.** Fix Q5: quest XP and all 7 boss-kill XP calls (`economy_inventory.gd:2764, 631, 657, 809, 835, 1062, 1077, 1482`) give melee skill only. One helper sends the XP to the higher combat skill. Fix Q6 (quest hint on the NPC) in P1b.
5. **Death in a lair is clear.** Message, respawn point, door still open, drops kept.
6. **Map and journal.** Show discovered doors and beaten bosses. The pet list shows silhouettes for missing pets. All new text passes the font test.
7. **Audio stays optional.** Reuse the region ambience in lairs. Door and pet sounds come only after an audio review; they are not a gate.
8. **Offline only.** Zero permissions, no trade, no accounts.

### 14.4 Code touch map (P1b–P6)

| Phase | File | Function or table | Change | Test |
|---|---|---|---|---|
| P1b | `scripts/systems/quests_replay.gd` | `_qst_sync_objective` (1723–1742), `_qst_event` | Q1–Q4 fixes | `audit_qst_runtime_test.gd` |
| P1b | `scripts/systems/economy_inventory.gd` | XP call at `:2764`, `_qst_open_journal` | Q5, Q6 | runtime test, `smoke_test` |
| P1b + P2 | `scripts/systems/state_data.gd`, `scripts/progression_data.gd` | `SAVE_VERSION` (24), `to_dict` (399), `from_dict` (434) | `visited_regions`, `crafted_once`, v11 fields | `smoke_test`, `audit_save_v11_test` |
| P2 | `scripts/progression_data.gd`, `scripts/systems/combat_player.gd` | `max_hp`, `hero_damage` (37–45), dodge and attack speed | stat effects | `audit_stats_test`, `balance_sim_test` |
| P2 | `scripts/systems/services_ui.gd` | `_vs_open_inventory` (541), HUD buttons (239–258) | "البطل" tab, badge, respec | `audit_layout_test`, `audit_touch_test` |
| P3 | `scripts/systems/towns_dungeons_tower.gd`, `scripts/main.gd` | interact picker (`_fr_nearest_candidate`, 1684+), region change (`main.gd:138`) | door prop, prompt, key, `visited_regions` | `audit_lair_test` |
| P3 | `scripts/systems/services_ui.gd` | full map (1947–2081) | discovered door pin | `audit_lair_test` |
| P3 | `scripts/systems/state_data.gd`, `data/narrative_data.json` | `RA_/RB_/RC_BOSS_DEFS` (572–660), `FR_WARDENS` (1045–1063) | level, rank, XP by level | `audit_narrative_test`, `balance_sim_test` |
| P4 | `scripts/systems/economy_inventory.gd` | `_st_boss_loot` (1343–1372), `_td_convert_gains` (2249) | signature, hearts, direct-to-inventory | `audit_loot_pets_test` |
| P4 | `scripts/systems/state_data.gd`, `progression_data.gd`, `towns_dungeons_tower.gd`, `services_ui.gd` | `P2_PETS` (842–848), `from_dict` pet list, `_p2_tame_pet` (1165–1186), pet sprite update (1260–1264 and 2554–2557) | 18 pets, bonus, attack, one active | `audit_loot_pets_test`, `audit_inventory_test` |
| P5 | `scripts/systems/towns_dungeons_tower.gd`, `save_title_flow.gd` | `_p22_layout` / `_p22_build_interior` (2156–2350), `_p22_enter`, `_p22_cleanup` (824) | 3-room lairs, side room, small key, gate-room tool, quiet echo, exit cleanup | `audit_lair_interior_test` |
| P3 | `scripts/systems/services_ui.gd`, `scripts/systems/quests_replay.gd` | journal boss page (`_qst_open_journal`, 1894), hub flame list, boss bar | lair marks, rank order, waystone, boss splash | `audit_lair_test`, `audit_layout_test` |
| P5 | `data/narrative_data.json`, `tools/make_quests.py` → `data/quests.json` | new `boss_lore` array, `item_descriptions` | 90 lore strings and new item text | `audit_narrative_test`, `audit_font_test` |
| P6 | `assets/sprites/btv_*`, `core_util.gd` | `_tex` auto-upgrade to `_v04`, `_weapon_icon_path` (166–185) | armor layers, held weapons, pets | `audit_p1_7_test`, art count check, `perf_profile` |

Note: line numbers are from the v2.2.0 source in `audit/newgame/src220/game/`.

### 14.5 Budgets and release gates

| Gate | Limit | Today |
|---|---|---|
| APK size | 86 MB max (61.2 MB + 25 MB) | 61,242,761 bytes |
| Boot time | 3.5 s internal max on the VM | 2.06 s internal |
| Frame time, VM `perf_profile.gd` | p95 ≤ 12 ms in hub, 30-mob fight and boss fight; the 30-mob fight with a pet and armor layers stays ≤ 12 ms | worst 8.04 ms |
| Lair art load | on lair entry, not at boot; `texture_cache` stays | boot as today |
| Phone | 30 FPS minimum at cap 30, 60 FPS target on a mid phone, no thermal drop in a 10-minute fight | not measured |
| Tests | all existing suites pass + the new phase test + `smoke_test` 716 + `audit_font_test` + `audit_layout_test` + `audit_touch_test` + `audit_p2_6_test` 197 | see 14.1 |
| Release | a v10 save from the store build loads with the right points and no lost item; a 20-minute new-game run from level 1 to the second boss works on a phone; no crash | not done |

Stop rule: a failed gate stops the phase. Do not weaken a test to pass it.

### 14.6 New tests by phase

| Phase | New or changed test | Must check |
|---|---|---|
| P0 | runner script + baseline | all suites, one line each; auto-copy of root `quests.json` for `audit_p2_6_test` |
| P1 | `audit_narrative_test` extension | 18 lore packets × 6 fields (with `tablet_ar`); 18 levels; 18 signature items; 18 pet ids |
| P1b | `audit_qst_runtime_test.gd` | Q1–Q4 0 FAIL, Q3 and Q4 cases added; MD5 of both `quests.json` copies |
| P2 | `audit_stats_test.gd` | earn, spend, cap, respec, save/load, v10 save |
| P3 | `audit_lair_test.gd` | key needed, key spent once, free re-entry, no exit in fight, warning at 8 below, no pin before discovery, waystone lists only opened lairs, 4 journal marks per boss, rank order |
| P4 | `audit_loot_pets_test.gd` | first kill, echo, duplicate to hearts, pity, pet one-active bonus, no ground drop |
| P4 | `audit_save_v11_test.gd` | v10 → v11, round trip of every new id, checksum, future archive |
| P5 | `audit_lair_interior_test.gd` | room flow, mob ids from the lair table, weakness preview, boss beats with arena objects and no tool, side room needs only the small key and never blocks the boss, quiet echo after a kill, mural and tablet text, exit on kill, cleanup |
| P6 | art id test + `perf_profile.gd` | every id has a file, icon and name; perf with pet and armor layers; no missing texture |
| P7 | device sheet | install, touch, 30/60 FPS, save/relaunch, full run, the 13-step playtest |

### 14.7 Playtest script for a human (P7)

1. New game. Kill the first mobs to level 2. Spend 3 points on the "البطل" screen. Check that HP and damage numbers change.
2. Get a valley key from elites or the valley dungeon chest. Read the door prompt: level 3, rank I, weakness hint.
3. Try the Bridge Keeper door without a key: it refuses and shows the key source. Open it with the key. Win. Confirm the signature item is in the inventory, not on the floor.
4. Die once in a lair. Respawn. The door stays open and asks for no key.
5. Leave a lair mid-fight with the pause escape. Enter again for free. The gatekeeper does not appear twice.
6. Take the gate-room tool. Use it once in the arena: the weakness fires. Win the echo without the tool: the arena objects still work. The echo entry is quiet.
7. Find the small key in room 1. Open the side room for its heart material and tablet. Check that the boss door opens without the side room.
8. From the hub flame, pick the opened lair as a waystone. Check that no unopened lair is listed. Check the journal lair marks and the rank order.
9. Get a pet (boss drop or the stable fallback). Confirm one pet is out and its bonus shows on the character sheet. Fight with it.
10. Do one side quest of each type (kill, gather, craft, enter). Do the same with a magic hero (Q5).
11. Save, quit, reload. Check points, keys, pet, lore, quest state and map pins.
12. Load a v10 save from the store build. Check points and that no item is lost.
13. Climb the tower. Check that the two tower bosses keep their gates and show level and rank.

### 14.8 Old issues that stay open

- Q1–Q4 fail in the headless runtime test. P1b fixes them.
- Q5 and Q6 are not failures. They affect magic heroes and quest discovery. P1b fixes them.
- `audit_p2_6_test.gd` still needs the ZIP-root `quests.json` beside the project. P0 adds an automatic copy so the test does not depend on setup.
- The phone pass and the audio review from the v2.2.0 audit are still not done. This plan does not close them.

## 15. Zelda: A Link to the Past as a reference (2026-12-30)

What it is: a 1991 top-down action adventure. The hero moves between a Light World and a Dark World, opens dungeons with pendants and crystals, finds a dungeon item and a Big Key in each dungeon, and sees the world change after some wins.

This comparison comes from general knowledge of the game. Web search was not available in this audit, so the details are not live-verified (section 13).

### 15.1 What we take (8 lessons)

| ID | ALttP element | What ALttP does | Change in this plan | Rule check | Phase | Cost |
|---|---|---|---|---|---|---|
| Z1 | Big Key door | An ornate key opens the boss door; the door shows the boss mark | The region key is a Big Key; the door shows the boss emblem, level, rank and weakness icon; the emblem stays lit after the first open | No new gate; key sources stay the same (S8) | P3 | 8 emblems + 1 seal |
| Z2 | Dungeon item | Each dungeon gives the item that beats its boss | The gate room gives one tool with one use in the arena; it fires the boss weakness at once, then breaks | The arena objects stay (rule 5) | P5 | 0 new art (reuse the weakness object art) |
| Z3 | Map, compass and chest marks | Map and compass fill the dungeon map; chests get marks | The journal lair page lists visited rooms and 4 marks: signature item, heart material, pet, echo beaten | Display only | P3 (page), P5 (rooms) | 0 new art |
| Z4 | Small keys and side chests | Small keys open optional side rooms with a heart piece | One optional side room per lair; the small key drops from wave 2 of room 1; the room holds 1 heart material and 1 lore tablet | Side room never blocks the boss; re-enter any time | P5 | 1 tile reuse + 18 `tablet_ar` lines |
| Z5 | World change after a win | The swamp drains when its dungeon is cleared | After the first kill the echo entry is quiet: no waves, a gatekeeper statue, a glowing mural; the board shows a cleared seal | Cosmetic; no change to region mobs or the Tree choice | P5 | 0 new art |
| Z6 | Item reuse across dungeons | An item from one dungeon is the tool for another | 4 cross-lair short cuts (table in 7.1); a signature item speeds up another boss's weakness, never replaces it | The weakness object stays the answer | P4 (data), P7 (balance) | 0 new art |
| Z7 | Warp tiles | Warp points open after a region is cleared | An opened lair shows on the hub flame list as a free waystone; unopened lairs never show | Convenience only; no gate, no pin before discovery | P3 | 0 new art |
| Z8 | Numbered dungeon map and boss splash | The map numbers the dungeons and the boss gets a name splash | The journal boss list is ordered by rank; a 1 s splash at the boss door shows title, level, rank and weakness icon (skipped on echo) | Hint only, no lock | P3 | 0 new art |

### 15.2 What we refuse, and why

| ALttP element | Why it does not fit our locked rules |
|---|---|
| Pendants and crystals lock later dungeons | Breaks rule 2 (zero story gate) and rule 3 (any boss order) |
| One boss can be hurt only by the dungeon item (the Bow against the Armos Knights) | Breaks rule 5 (weakness objects stay reachable without a new item) |
| Seven crystals needed to open the final tower | Only the existing throne 3-shard gate and the tower floor keys stay (rule 3, S10) |
| A full second map (Light World / Dark World) | Too large; the game already has the STEADFAST/FALLEN world change after the Tree choice |
| Missable heart pieces and one-time rooms | Nothing in a lair is one-time; the side room can be re-entered |
| Key shuffle between regions | Keys stay in the same region (rule 2, S8) |

### 15.3 What the plan gains

- A reason to return to a lair after the kill: echo, side room, marks.
- A visible sign of progress on the door and in the journal, without a new gate.
- Optional depth (tool, side room, short cuts) that a low-level hero can skip and a careful hero can use.
- No new gate, no new lock, no online feature, no new permissions.

Tests for these lessons are in 14.6 (P3 and P5 rows) and S11 in 14.2.
