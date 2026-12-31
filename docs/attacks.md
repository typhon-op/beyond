# K03 — Attack list: every enemy and boss attack

Research only (no code changed). Source: `game/scripts/` in
`~/workspace/graphic-design-office/` — `systems/state_data.gd` (data tables),
`systems/towns_dungeons_tower.gd` (monster AI + RA/RB/RC/warden/tower boss AI),
`systems/services_ui.gd` (Bridge Keeper), `systems/mobs_bosses.gd`
(boss-mechanism zones `_bm_*`, warden signatures `_p17_*`),
`systems/quests_replay.gd` (`_bm_physics`), `systems/combat_player.gd`
(`_cf_telegraph_decal`), `boss_telegraph.gd`, `main.gd` (projectiles/hazards).
Boss detail per lair is in `docs/bosses.md` (B01).

## How damage and warnings work today (read this first)

- **Damage shown is raw `dmg`** passed to `damage_hero(raw, acc)`
  (`towns_dungeons_tower.gd:21`). Actual HP lost =
  `mitigate(raw × (1 + 0.35 × rebirth_cycle), defence)` where
  `mitigate = max(1, round(raw × 50 / (50 + defence)))`. Before that, a hit
  roll: `hit_chance(acc, 6 + agility/2 + pet/armor dodge)` clamped 50–95%
  (`combat_player.gd:hit_chance`). Dodge i-frames (`dodge_timer > 0`) negate
  the hit entirely and trigger perfect dodge. So every attack below can also
  be avoided by dodging through it, or simply miss.
- **No contact damage.** Monsters only hurt via the strike below
  (`_update_monster`, comment "telegraphed, no contact damage").
- **Monster warning = `telegraph` state.** `_p23_try_telegraph(m, timer)`
  (`mobs_bosses.gd:92`) sets state + timer; at 0, `_monster_strike` fires.
  During it the sprite switches to the telegraph frame (`_sync_monster`) and
  `_cf_tick` (`combat_player.gd:1314`) paints a pulsing red ground ellipse via
  `_cf_telegraph_decal` — radius `max(size.x, 44)`, squashed ×0.42 vertically,
  centred on the monster. **That ellipse is not the hit footprint** (see gaps).
- **At most 3 melee monsters telegraph/dash at once**
  (`_p23_attack_slot_free`, cap `P23_MAX_MELEE_ATTACKERS`); ranged tricks
  (kiter/poisoner/volley) ignore the cap. Blocked monsters wait 0.35 s.
- **Projectiles** (`main.gd`): straight line, hit if within 24 px of hero,
  then `damage_hero(dmg, acc)`; `poison: true` sets `ra_hero_poison = 5.0`
  (see poison below). No homing.
- **Boss ground zones** (`_bm_zone`/`_bm_physics`): exact rect or ellipse
  (y squashed ×0.72) painted in the boss colour, alpha rising as the delay
  runs out; at 0, one hit `damage_hero(zone_dmg, 30)` if hero inside and not
  dodging. This is the fairest warning in the game — shape = hit area.
- **Bridge Keeper** is the only boss with a fill-progress ground telegraph
  (`boss_telegraph.gd` via `_vs_tele_sync`): circle/lane, bright fill reaches
  the edge exactly when it strikes. Other bosses show only a telegraph sprite
  frame for sweep/fan/slam — no ground shape.
- **Phases** (all bosses): phase 2 at ≤66% HP, phase 3 at ≤33% HP; phase-up
  usually restores some shield and summons adds. Phase 3: +25% move speed
  (most), rain attack unlocks (story bosses), cooldowns ×0.8 (bridge).

## Normal enemies — all 30 monster types

Warning = telegraph time before the strike fires. "Avoid" assumes no dodge;
dodge i-frames always work. Cooldown = time before it can telegraph again.

| Enemy (id) | Trick | Dmg / Acc | Attack | Warning | How to avoid | CD |
|---|---|---|---|---|---|---|
| عفريت الجمر `crawler` | charger | 6 / 8 | Melee bite, hits if ≤52 px | 0.50 s, red ellipse | Step back out of 52 px | 1.4 s |
| سِعلاة الدخان `dancer` | ambusher | 9 / 12 | Strafe sideways 1.0 s, then dash 380 px/s for 0.32 s (~122 px), hits once if <34 px during dash | **0.45 s** telegraph after strafe (strafe itself has no decal) | Move perpendicular; dash direction is locked at telegraph end | 2.2 s |
| مارد الجمر `blower` | shielded (30) | 13 / 11 | ≤60 px: melee (hits ≤76 px). Farther: ember projectile 220 px/s | 0.55 s close / 0.60 s far | Close: back off. Far: sidestep the shot | 2.6 s |
| غول الظلّ `ayn_alzill` | kiter | 10 / 15 | Projectile 240 px/s (keeps 150–210 px) | 0.55 s | Sidestep; close to <150 px to push it back | 2.4 s |
| ناسج صغير `nasij_saghir` | summoner | 12 / 14 | Melee ≤64 px; on strike also summons غول الظلّ (max 2 alive, 12 s summon CD); a landed hit poisons 5 s + slows 2 s | 0.50 s | Step out of 64 px; kill summons / interrupt by range | 1.8 s |
| ضفدع العتمة `difdaa_alatma` | poisoner | 14 / 14 | Poison projectile 240 px/s | 0.55 s | Sidestep; antidote auto-cures poison | 2.4 s |
| حارس الستار `haris_alsitar` | shielded (40) | 18 / 18 | Melee ≤64 px | 0.50 s | Step out; break shield with heavy | 1.8 s |
| غاطس صغير `ghatis_saghir` | ambusher | 16 / 17 | Lunge 120 px toward hero; hits if distance **before** lunge ≤90 px | 0.50 s | Be >90 px away when it fires (moving during lunge does not help) | 2.2 s |
| نسناس النحاس `saratan_alnuhas` | charger | 19 / 15 | Melee ≤64 px + knockback 36 px | 0.50 s | Step out of 64 px | 1.8 s |
| صيّاد القصب `sayyad_alqasab` | kiter | 18 / 19 | Projectile 240 px/s (code: **not** poison, despite comment) | 0.55 s | Sidestep | 2.4 s |
| وحش الطين `wahsh_altin` | splitter (shield 60) | 24 / 17 | Slam ≤110 px + vortex pull 50 px toward it; below 50% HP splits once, spawning غاطس صغير | 0.50 s | Be >110 px away — largest normal-enemy radius | 2.8 s |
| زاحف الرمال `sand_crawler` | ambusher | 22 / 20 | Burrow lunge 90 px; hits if pre-lunge distance ≤80 px | 0.50 s | Be >80 px away at fire time | 2.0 s |
| سارق الظلّ `shade_thief` | ambusher | 30 / 24 | Teleports to a random shade pool (only if standing in shade), then dash 380 px/s × 0.32 s, hit <34 px | 0.50 s, **before** teleport | Dash direction is computed pre-teleport, so it often misses its own line; sidestep anyway | 2.4 s |
| نافخ الصهد `heat_blower` | kiter (shield 40) | 28 / 22 | 1 projectile 240 px/s | 0.55 s | Sidestep | 2.6 s |
| جمل العظام `bone_camel` | charger | 36 / 23 | Dash 380 px/s × 0.45 s (~171 px), hit <34 px | 0.50 s | Sidestep the locked line | 3.0 s |
| ذئب الصقيع `frost_wolf` | charger | 32 / 26 | Melee ≤72 px + knockback 36 px (no dash despite trick) | 0.50 s | Step out of 72 px | 2.0 s |
| حارس المسبك `foundry_guard` | shielded (60) | 38 / 25 | Melee ≤72 px + knockback; heals +4/0.5 s near furnace vents | 0.50 s | Step out; pull it away from vents | 2.0 s |
| نحّات الجليد `ice_sculptor` | kiter | 34 / 27 | 3 projectiles 240 px/s at −0.3/0/+0.3 rad | 0.55 s | Move between the spread lines / close in | 2.6 s |
| دبّ الحديد `iron_bear` | charger (shield 35) | 46 / 26 | Dash 380 px/s × 0.45 s, hit <34 px | 0.50 s | Sidestep the locked line | 3.0 s |
| شاهد الحبر `shahid_alhibr` | poisoner | 18 / 30 | Poison projectile 260 px/s | 0.55 s | Sidestep | 2.6 s |
| كلب العهد `kalb_alahd` | charger | 24 / 34 | Dash 380 px/s × 0.38 s (~144 px), hit <34 px | 0.50 s | Sidestep | 2.4 s |
| ثعبان البرق `thuban_albarq` | kiter | 22 / 36 | Lightning projectile 260 px/s | 0.55 s | Sidestep | 2.6 s |
| حارس الأرشيف `haris_alarchive` | shielded (60) | 30 / 38 | Melee ≤86 px + knockback 40 px | 0.50 s | Step out of 86 px | 2.2 s |
| القاضي الغارق `qadi_ghariq` | volley (shield 80) | 38 / 40 | 3 lightning projectiles 260 px/s, ±0.3 rad | 0.55 s | Thread the spread / close in | 2.6 s |
| ظلّ العرش `zill_al_arsh` | ambusher | 28 / 42 | Dash 380 px/s × 0.38 s, hit <34 px | 0.50 s | Sidestep | 2.4 s |
| حارس الفراغ `haris_alfaragh` | summoner (shield 120) | 36 / 44 | Melee ≤86 px + knockback 40 px + drains 20 iron meter; summons همسة صغيرة (max 2, 12 s CD) | 0.50 s | Step out of 86 px | 2.2 s |
| همسة صغيرة `hamsa_saghira` | kiter | 26 / 44 | Projectile 260 px/s **and +34 fear instantly on cast**, hit or miss | 0.55 s for shot; **fear has no warning and cannot be dodged** | Sidestep shot; fear only decays (2/s) / shrine | 2.6 s |
| جذر جائع `jidhr_jai` | splitter | 40 / 46 | Dash 380 px/s × 0.38 s, hit <34 px; below 50% HP splits once, spawning رماد ماشٍ | 0.50 s | Sidestep | 2.4 s |
| رماد ماشٍ `ramad_mashi` | charger | 36 / 44 | Melee ≤86 px + knockback 40 px (no dash) | 0.50 s | Step out of 86 px | 2.2 s |
| حارس البوار `haris_albawwar` | shielded (100) | 48 / 48 | Melee ≤86 px + knockback 40 px | 0.50 s | Step out of 86 px; heavy vs shield | 2.2 s |

Notes: melee monsters only start telegraphing at ≤42 px (crawler ≤36 px) but
hit out to 52–110 px, so backing straight up slowly still gets hit — the
strike checks distance at fire time, not direction. There is no facing/arc
check on any monster melee: standing behind it does not help, only distance.
Ranged monsters telegraph from <300 px while keeping 150–210 px.

## Boss attacks (shared patterns)

Every boss also has a **mechanism pattern** (`_bm_spawn`, every `cd` seconds,
first at 3.5 s) of ground zones — listed per boss in `docs/bosses.md` with
damage/delay. Zone damage is fixed per boss (`BM_DEFS.dmg`, acc 30), delay
0.6–1.7 s depending on shape; avoid by standing in the gap. Every 3rd pattern
grants a 1.2 s stagger punish window (`_bm_punish`). NG+ (`rebirth_cycle ≥ 1`)
adds an extra ring + predicted-position zone (1.5 s / 1.7 s delay).

| Pattern | Used by | Damage | Warning | Avoid |
|---|---|---|---|---|
| Sweep (melee arc, really radius) | nassaj, ghawwas | boss dmg (20 / 26), nassaj + poison 4 s; knockback 44 px | 0.60 s telegraph sprite, **no ground shape**; starts <105 px, hits ≤115 px | Back beyond 115 px or dodge |
| Sweep | marid, banna | 34 / 42, knockback 48 px | 0.60 s sprite only; starts <115 px, hits ≤125 px | Beyond 125 px |
| Sweep | katib, seventh, rootheart | 34 / 42 / 44, knockback 52 px; seventh also empties iron meter | 0.65 s sprite only; starts <120 px, hits ≤135 px | Beyond 135 px |
| Sweep | 8 wardens | 36–50, knockback 46 px | 0.60 s sprite + "!" floater; starts ≤125 px, hits ≤135 px | Beyond 135 px |
| Sweep | proud, qabid (tower) | 34 / 42 (acc 26) | 0.60 s telegraph frame + "!" + red tint; starts ≤120 px, hits ≤130 px | Beyond 130 px |
| Sweep / slam / charge / toll | bridge | see bosses.md (12–20) | 0.8 / 0.9 / 0.9 s **with fill-progress ground shape**; toll 0.6 s sprite only | Leave the painted circle/lane |
| Fan (5 projectiles, ±0.4 rad) | nassaj, ghawwas | dmg−4 (16 / 22), 230 px/s, nassaj poison | 0.65 s sprite only, starts >150 px | Sidestep / thread gaps |
| Fan | marid, banna | dmg−6 (28 / 36), 240 px/s | 0.65 s sprite only, starts >160 px | Sidestep |
| Fan | katib, seventh, rootheart | dmg−8 (26 / 34 / 36), 255 px/s | 0.70 s sprite only, starts >170 px | Sidestep |
| Volley (3 projectiles, ±0.32 rad) | 8 wardens | dmg−6 (30–44), 250 px/s, nebula poison | **None — instant spawn**, CD 4.5 s (3.2 s phase 3), range ≤460 px | React to projectile travel only |
| Volley (3, ±0.28 rad) | proud, qabid | ~0.7×dmg (24 / 29), 300 px/s, phase ≥2 | **None — instant spawn**, CD 3.0 s | React to travel only |
| Rain (falling projectiles, phase 3) | bridge 6×, RA 7×, RB 8×, RC 9×, every 0.36–0.40 s | bridge 12; RA dmg−6; RB dmg−8; RC dmg−10; **acc 99** | **No ground marker.** Falls 220–240 px at 300–340 px/s ≈ 0.65–0.75 s travel; target = hero pos ± ~110×80 px random | Keep moving; dodge i-frames |
| Dive teleport | ghawwas | dmg+4 = 30 | 0.90 s sprite + floater, starts >180 px | **Position cannot avoid it**: boss teleports to hero+60 px, hit check ≤110 px always true. Dodge i-frames / hit roll only |
| Slam (hands stuck) | banna | dmg+8 = 50, hits ≤140 px, then 3.0 s punish (×2 damage) | 0.80 s sprite + floater, starts <150 px | Beyond 140 px, then punish |
| Channel blast | qabid (floor 9) | 2×dmg = 84 (acc 30), arena-wide, no range check | 7.0 s channel + popup; braziers reset | Light 3 braziers during channel to expose him instead |
| Warden signature (once per phase) | 8 wardens | `BM_DEFS.dmg + (phase−1)×4` (+6 anvil slam zone, −5/−6 its projectiles) | Zones 0.95–1.35 s exact shapes; **but** salt/canyon projectiles and balcony 72 px push are instant | Leave zones; see bosses.md per warden |
| Phase-up summons | bridge + RA/RB/RC | adds use normal-enemy attacks above | Phase line + popup; adds spawn ±120–160 px around boss | Kill adds or kite; cap 3 alive (bridge only) |
| Continuous forces | ghawwas pull 42 px/s (phase ≥2, <260 px); marid thirst +7/s outside shade (phase ≥2, <340 px); qabid vacuum 26 px/s; balcony wind 34 px/s after first pattern | No direct damage (thirst can tick HP at 100) | **No warning** except balcony popup on pattern | Dodge (pulls check `dodge_timer`), shade (marid), fight the drift |

## Other damage sources (not enemy/boss attacks, for completeness)

| Source | Damage | Warning | Avoid |
|---|---|---|---|
| Dungeon traps (`_p22_tick`) | 14, acc 60, once per cycle | 0.8 s orange warn in 3.2 s cycle (1.6 idle / 0.8 warn / 0.8 strike), exact rect | Leave rect before strike |
| Ruins lightning (`_rc_physics`) | 26 (×0.65 with archive armor), acc 99, r52 (r78 in water) | 1.1 s ground circle; rods attract strikes <96 px | Leave circle; stand near rods to bait |
| Throne void rifts | 30, acc 99, r56, −20 meter | 1.2 s ground circle | Leave circle |
| Poison (hero) | −2 HP per 0.5 s tick while `ra_hero_poison > 0` (5 s from projectile/melee, 4 s nassaj sweep, 3 s pools) | Green floater; antidote auto-consumed if carried | Antidote, shrine rest |
| Ember patches | −2 HP / 0.5 s standing in patch | Patch visual only | Step off; dodge pauses tick |
| Desert thirst / heights frost at 100 | −1 HP / 0.5 s | Meter + prompt at >60 | Shade/water; vents/fur armor |
| Waste ash storm | −1 HP / 0.5 s outside shelter | Region visual only | Shelters/shrine/tree/boss arena |
| Weather event hazard / zone | 4+2×region_idx every 4 s; 3+2×idx every 5 s (acc 30) | Event banner; **no per-tick warning** | Finish/leave event |
| Sandstorm gust (desert/heights) | No damage; instant push ±70×30 px every 9–14 s | **None** (comment says telegraphed; code is not) | Dodge i-frames only |
| Bridge brazier break | 8, acc 99, if ≤64 px when you break it | None — self-inflicted | Break from >64 px (reach permitting) or dodge |

## Missing / weak warnings — the K03 fix list

Ordered by fairness impact. K03 target: ≥0.5 s warning for normal enemies,
add warnings where missing (`_cf_telegraph_decal`).

1. **`dancer` telegraph is 0.45 s** — the only normal enemy below the 0.5 s
   floor. Its 1.0 s strafe precedes it but paints no decal and does not lock
   the dash line. Fix: 0.45 → ≥0.5 s and/or decal during strafe.
2. **Monster decal ≠ hit footprint.** `_cf_tick` paints radius
   `max(size.x, 44)` (44–76 px, squashed) at the monster for *every* trick:
   melee actually hits 52–110 px (wahsh_altin 110 vs ~58 decal), dashes hit
   along a 122–171 px lane, lunges/teleports land elsewhere, projectiles fly
   a direction, summon/split have no hit at the decal at all. Player reads
   "outside red = safe" and still gets hit. Fix: per-trick decal (true radius
   circle, dash lane, projectile lane) using `_cf_telegraph_decal` variants.
3. **Warden + tower volleys have zero warning** (instant 3-projectile spawn,
   CD 3.0–4.5 s). Every other boss ranged attack has 0.6–0.7 s. Fix: add a
   telegraph state like RA/RB/RC fan.
4. **Boss rain has no ground marker** and acc 99 (near-guaranteed if it lands
   on you); only ~0.7 s of falling-projectile visual, random spread around
   hero. Fix: ground circle at target when spawned (like lightning rifts).
5. **Boss sweep/fan/slam (all except bridge) have sprite-only warning**, no
   ground shape, and hit radius (115–140 px) exceeds the start range, so
   "I backed out of range" still gets hit. Bridge's `boss_telegraph.gd`
   fill-progress shape is the model to reuse.
6. **Ghawwas dive is position-unavoidable** (teleports relative to hero, hit
   check always passes). Only dodge/roll saves you, after a 0.9 s warning.
   Fix: lock target position at telegraph start (like bridge slam_pos).
7. **Instant signature parts**: salt radial volley (12 projectiles), canyon
   desk projectiles, balcony 72 px push — all fire with no warning inside an
   otherwise well-telegraphed signature. Balcony push can shove hero into a
   zone. Fix: delay projectiles/push or warn with floater + brief delay.
8. **Hamsa fear (+34) applies on cast, hit or miss, no warning, undodgeable.**
   Same class: summon/split spawns appear instantly at strike (floater only).
9. **Continuous forces start silently**: ghawwas whirlpool, marid thirst
   drain, qabid vacuum, balcony wind (popup only on pattern spawn). No
   onset cue; a player may not know why they are drifting/thirsty.
10. **BM zone alpha saturates early**: `0.22 + 0.30×clamp(1−timer)` reaches
    max opacity 1.0 s before impact regardless of total delay (up to 1.7 s),
    so long-delay zones look "about to hit" for most of their life — timing
    read is worse than bridge's fill progress. Fix: scale by delay fraction.
11. **Sandstorm gust**: comment claims telegraphed, code pushes instantly.
12. **Shade thief** telegraphs, then teleports and dashes along the
    pre-teleport direction — warning points at the wrong place (also makes
    the attack whiff; a correctness bug, not just warning).
13. Minor: `sayyad_alqasab` comment says poison, code does not poison;
    `frost_wolf`/`ramad_mashi` are "charger" trick but melee (no dash);
    blower melee branch `dist ≤ 60` then checks `≤ 76` (dead range).
    Ranged monsters ignore the 3-attacker cap, so volley + kiters can stack
    warnings beyond readability.
