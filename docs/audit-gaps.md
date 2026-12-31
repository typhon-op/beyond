# Beyond the Veil — Plan Audit: Code Gaps

Audit date: 2026-12-31. Scope searched: `~/workspace/graphic-design-office/game/scripts`
(17 `.gd` files, 21,182 lines). No code was changed. Paths below are relative to
`game/scripts/` unless stated. "No hits" means a case-insensitive grep over all
`.gd` files in scope returned zero matches for the listed patterns — negative
evidence, re-runnable with the patterns quoted per section.

## Summary

| # | Topic | Verdict | One-line finding |
|---|-------|---------|------------------|
| 1 | Set bonus | **Missing** | Gear has slot/defence/look only; no set id, no set-bonus logic anywhere. |
| 2 | Translation | **Missing** | Arabic strings are hardcoded (`name_ar` ×473 lines); no `tr()`, no locale switch. |
| 3 | Gamepad | **Missing** | Zero joypad code in scripts; input actions bind keyboard only, rest is touch. |
| 4 | Achievements | **Missing (proxies exist)** | No achievement system; daily goals / collection / boss log / titles partially cover it. |
| 5 | Text size | **Partial** | `text_scale` toggle exists but rescales only 3 HUD labels, 2 steps only. |
| 6 | Colour-blind | **Missing** | No colour-blind mode; rarity/element are colour-coded (text fallback only for rare+). |
| 7 | Difficulty | **Missing (proxies exist)** | No difficulty setting; NG+ scaling, boss echoes and tower modifiers raise difficulty only. |
| 8 | Bow reach | **Gap / misleading** | The only bow is a 72px melee-arc weapon; no arrow/projectile path for bows. |
| 9 | Upgrade success | **Exists, split** | Forge upgrade is 100% guaranteed; enchant shares the same tier pool with 90→30% success. |
| 10 | HUD overlap | **Exists, hand-tuned** | Safe-area layout + arbiter + many one-off fixes; no general overlap solver, positions duplicated. |

---

## 1. Set bonus — MISSING

Search: `set.?bonus|set_bonus|armor_set|gear_set|synergy` → **no hits**.

Evidence of what exists instead:

- `progression_data.gd:74-79` — four gear slots (`equipped_armor/helm/boots/trinket`), "armor is a choice, not a passive collection".
- `progression_data.gd:80-103` — `GEAR_DEF`: every piece has only `look`, `slot`, `defence`. No `set`/`set_id` field, so pieces cannot be grouped into sets.
- `progression_data.gd:396-404` — `defence()` = base 5 + sum of equipped pieces' `gear_defence()`. No conditional bonus term.
- `progression_data.gd:344-394` — `gear_slot/gear_defence/equip_gear/unequip_gear/auto_equip_best_gear`: equip logic has no set-completion check or notification hook.
- The `look` groups (`ash_smith`, `desert`, `frost`, `archive`, `void`, `marsh`) at `progression_data.gd:81-98` are the natural seed for sets, but are consumed only for hero colours: `systems/lair_system.gd:821-824` (`_apply_hero_gear_colors`).

Gap: adding set bonuses needs a `set` field in `GEAR_DEF`, a bonus table, a term in
`defence()` (or a stats aggregator), and UI text where gear is shown
(`systems/economy_inventory.gd:2019-2032` weapon/gear lines).

## 2. Translation — MISSING

Search: `translat|locale|i18n|TranslationServer|\btr\(|name_en|set_locale` → **no hits**
(the only `language` hit is a comment about button styling, `systems/services_ui.gd:2321`).

Evidence:

- All display strings are inline Arabic: 473 lines contain `name_ar` (266 in
  `systems/state_data.gd` alone); item names live in `ITEM_AR`, weapons in `WEAPONS`
  (`systems/state_data.gd:47-81`), dialogue/HUD text is literal Arabic throughout.
- `systems/state_data.gd:309` — the `settings` dictionary has no language/locale key.
- RTL is handled per-control (36 `layout_direction` assignments), not via a locale.
- Corroboration outside scope: `game/project.godot:109` sets `locale/default="ar"` and
  defines no translation resources.

Gap: a second language would require extracting every literal string behind keys
(`tr()` / `TranslationServer`) — currently zero infrastructure for it. This matches the
locked Arabic-only design; flagged only so the plan does not assume i18n exists.

## 3. Gamepad — MISSING

Search: `gamepad|joypad|controller|InputEventJoypad|joy_` → **no hits** in scripts.

Evidence of the actual input model:

- `main.gd:87` — movement via `Input.get_vector("move_left", …)`; `main.gd:169-171` and
  `main.gd:257-272` — actions `attack/interact/craft/dodge/heavy/swap_weapon/save_game/load_game/pause_game`.
- `main.gd:235-248` — hardcoded keyboard shortcuts (`KEY_I/T/M/R/1-4/ESCAPE`) bypass the
  action map, so they cannot be rebound to pad buttons without code changes.
- `main.gd:252-302` — touch/mouse virtual stick (`InputEventScreenTouch/Drag`, `InputEventMouseButton/Motion`).
- `systems/state_data.gd:1999` — `P14_HELP_TEXT` documents touch + keyboard only.
- Corroboration outside scope: `game/project.godot:32-108` `[input]` — all 19 bound
  events are `InputEventKey`; no `InputEventJoypadButton/Motion` bindings, so even the
  action-based paths receive nothing from a pad. (Relevant: a GameSir X5s Bluetooth
  controller was being shopped for on 2026-12-31 — it would not work with the game today.)

Gap: needs joypad bindings in `project.godot`, pad handling for the hardcoded keys and
for menu/service navigation (buttons are touch/mouse driven, e.g.
`systems/save_title_flow.gd:660-671`), plus help-text update.

## 4. Achievements — MISSING (proxies exist)

Search: `achievement|trophy|إنجاز` → **no hits**. (`badge` hits are UI count badges,
e.g. `systems/services_ui.gd:2244-2262` tome badge, `systems/lair_system.gd:776-787`
stat-points badge — not achievements.)

Closest existing systems:

- Daily goals + replay goals: state at `progression_data.gd:167-172`
  (`col_seen`, `boss_log`, `tower_mods_done`, `daily_goals`); UI at
  `systems/quests_replay.gd:1488-1512` (`_p27_collection_counts`),
  `systems/quests_replay.gd:1540-1595` (`_p27_open_goals_count/_p27_goals_text/_p27_open_goals`),
  claim flow `systems/quests_replay.gd:1526-1538` (`_p27_daily_claim`).
- Titles as cosmetic unlocks: `progression_data.gd:140,149` (`tower_title`, `equipped_title`);
  definitions `systems/state_data.gd:894-895` (`cos_title_tower`, `cos_title_kings`);
  award text `systems/towns_dungeons_tower.gd:1299-1302,1552`.
- Permanent choice title: `progression_data.gd:130` (`first_choice_title`).

Gap: no achievement list/definitions, no unlock toast, no persistent "achievements"
record separate from goals/titles, no platform (Google Play Games) integration.
The goal/collection/boss-log data above is sufficient raw material to derive most
achievements without new tracking.

## 5. Text size — PARTIAL

Evidence:

- `systems/state_data.gd:309` — `settings` includes `"text_scale": 1.0`.
- `systems/save_title_flow.gd:752-755` — graphics-settings button «حجم النص +/-» toggles
  only between `1.0` and `1.15` (two steps, despite the +/- label).
- `systems/world_regions.gd:748-751` — `_fr_apply_graphics()` clamps `text_scale` to
  `0.85-1.3` but applies it to exactly **3 labels**: `hud_inv` (16px base),
  `hud_status` (20px), `fr_clock_label` (20px). Called via `_apply_settings()`
  at `systems/world_regions.gd:117-118`.
- Everything else is hardcoded: 61 `font_size` overrides across scripts, e.g.
  dialogue/service/title text at `systems/services_ui.gd:2054,2112,2141,2155`,
  `systems/quests_replay.gd:50,60`, `systems/hud_dialogue.gd:554,669` — none scaled.

Gap: dialogue, menus, inventory, boss bar and prompts ignore `text_scale`; the
0.85/1.3 clamp bounds are unreachable from the UI. A real text-size option needs the
scale applied centrally (e.g. in `_hud_label`, `systems/core_util.gd:213-220`, and the
button/label factories) plus more steps.

## 6. Colour-blind — MISSING

Search: `colou?r.?blind|colorblind|deuteran|protan|tritan|accessib` → **no hits**.
No accessibility keys in `settings` (`systems/state_data.gd:309`) beyond
`screen_shake`, `damage_numbers`, `text_scale`, `vibration`.

Colour-only encodings that a colour-blind mode would need to address:

- Rarity: `systems/state_data.gd:1323-1329` (`TD_RARITY` colours: grey/green/blue/
  purple/gold); beam + frame colour at `systems/economy_inventory.gd:2213-2255`.
  Mitigation already present: rare+ drops also print the rarity word
  (`systems/economy_inventory.gd:2253-2254`); common/uncommon are colour-only.
- Elements: `systems/state_data.gd:780` (`ST_ELEMENT_COLOR`, 9 elements);
  status floater pairs colour with the element name (`systems/combat_player.gd:680`),
  but the staff ring (`systems/services_ui.gd:1123`) and projectile tints are colour-only.
- Minimap icons are described as "color icons (NPC/forge/stalls/quest)"
  (`systems/state_data.gd:1381`).

Gap: no palette swap, no icon/shape redundancy setting. Lowest-cost fix is extending
the existing text-label mitigation (rarity word for all tiers, element glyphs).

## 7. Difficulty — MISSING (proxies exist)

Search: `difficulty|hard_mode|easy_mode|صعوبة` → **no hits**; no difficulty key in
`settings` (`systems/state_data.gd:309`).

Difficulty-raising proxies that exist:

- NG+ / rebirth scaling: `progression_data.gd:111` (`rebirth_cycle`); boss HP scale
  `1.0 + 0.6 * rebirth_cycle` at `systems/world_regions.gd:377-378` and
  `systems/world_regions.gd:699`; described to the player at
  `systems/quests_replay.gd:1579` ("أنماط هجوم جديدة كل دورة").
- Boss echoes (harder rematches): `echo_hp`/`echo_level` per boss/lair at
  `systems/state_data.gd:587-686` and `systems/state_data.gd:1087-1104`.
- Tower modifiers (opt-in harder runs): `systems/state_data.gd:2007-2012`
  (`P27_TOWER_MODS`: +40% HP, +30% speed, +35% damage, no potions — all for more loot);
  applied via `systems/quests_replay.gd:1515-1524` (`_p27_tower_set_mod/_p27_tower_hp_scale`).

Gap: everything scales difficulty **up**; there is no player-facing difficulty choice
and no assist/easy path (damage taken, enemy HP, timing windows are fixed constants).
If the plan promises difficulty options, this is net-new work, not a setting flip.

## 8. Bow reach — GAP (bow is melee-range, no arrows)

Evidence:

- `systems/state_data.gd:50` — the only bow, `wpn_darkwood_bow` (قوس خشب الظلّ):
  `"type": "piercing", "dmg": 17, "reach": 72.0`. Compare staves at
  `systems/state_data.gd:63-81`: `reach`/`range` 300-350.
- `systems/quests_replay.gd:73-86` — `try_attack()`: only `type == "magic"` branches to
  the projectile path (`_st_try_cast`); every other weapon, bow included, falls into the
  melee cone (`_cf_acquire_lock(..., "melee: cone only")`).
- `systems/quests_replay.gd:99` — melee hit test: `distance > reach + 18 + reach_bonus`
  → bow hits at ≈90px (+16 finisher bonus, `systems/combat_player.gd:1162-1166`),
  barely beyond the longest spear (`reach 68`, `systems/state_data.gd:55,73`).
- Boss/warden/tower hit tests use the same `reach + 26..52` pattern:
  `systems/economy_inventory.gd:582,750,975,987,999,1516`,
  `systems/services_ui.gd:722,730,740`, `systems/quests_replay.gd:504,509`.
- The real projectile path exists but is staff-only: `systems/economy_inventory.gd:1175-1208`
  (`_st_try_cast`, projectile `life = range_px / 520`). No arrow spawn exists for the bow
  (search `arrow` → only map arrows, `systems/state_data.gd:1391-1403`, and the
  "WASD/arrows" comment, `main.gd:8`).
- Acquisition is fine: crafted at `systems/economy_inventory.gd:541-543`, recipe at
  `systems/economy_inventory.gd:652`, signature drop of نسّاج الظلّ
  (`systems/state_data.gd:1088`). Inventory advertises «مدى %d» from `reach`
  (`systems/economy_inventory.gd:2021`), which overpromises ranged behaviour.

Gap: either give the bow a ranged branch (reuse `_st_try_cast`-style projectile with
its own range/ammo rules) or reclassify/relabel it so players do not expect archery.
As-is, "bow reach" = longest melee reach, nothing more.

## 9. Upgrade success — EXISTS, split across three paths sharing one tier pool

All paths write the same `progression.upgrades[item_id]` tier (0-5):
declared `progression_data.gd:121` (`var upgrades`), clamped on load
`progression_data.gd:621`, consumed as +2 dmg/tier (`systems/economy_inventory.gd:1940`)
and +1 defence/tier (`progression_data.gd:350`).

1. **Forge upgrade — guaranteed (100%).** `systems/services_ui.gd:357-380`
   (`_vs_upgrade_weapon`): pays materials (`costs` table line 362), tier +1, no roll.
   Only randomness is the ember-fox pet refunding materials
   (`systems/services_ui.gd:372-374`; pet def `systems/state_data.gd:868`, `bonus_value 0.05`).
   Signature-loot upgrade is likewise guaranteed: `systems/lair_system.gd:604-622`.
2. **Field enchant — chance-based.** `systems/towns_dungeons_tower.gd:1021-1028`
   (`_p2_enchant_chance`): base `[90, 75, 60, 45, 30]%` by tier + carving bonus,
   clamped 5-95. Attempt/fail rules (gem consumed, protection stone, tier drop at
   tier ≥4) at `systems/towns_dungeons_tower.gd:1035-1080`; chance is shown to the
   player before committing (`systems/towns_dungeons_tower.gd:1113-1141`).
   Design intent recorded at `systems/state_data.gd:833-835`.
3. **Guaranteed enchant smith — paid certainty.** `systems/towns_dungeons_tower.gd:1572-1614`
   (`_p2_guaranteed_enchant`): seal cost `[500, 1200, 3000, 7500]` by tier
   (`systems/towns_dungeons_tower.gd:1573-1574`), once per tower run + 20-min cooldown.

Gap/risk: because forge, enchant and smith all raise the **same** tier, a player can
forge to +5 guaranteed and never face enchant risk (or vice versa); if the plan intends
enchant risk to gate top tiers, the shared pool defeats it. There is also no displayed
success chance on the forge path (none needed at 100%, but the UI does not say
"guaranteed" either — contrast the enchant UI above).

## 10. HUD overlap — EXISTS, hand-tuned; no general solver

What exists:

- Fixed design canvas + safe area: `systems/state_data.gd:1935` (`P07_DESIGN_SIZE`
  1600×900); layout transform and clamping of top-level HUD controls into the safe
  rect at `systems/core_util.gd:539-662` (`_p07_to_design/_p07_design_safe_rect/
  _p07_clamp_design_pos/_p07_compute_safe_rect/_p07_apply_safe_layout/_p07_apply_layout_for/_p07_expand_fullscreen`).
- Bottom-center arbiter: `systems/services_ui.gd:2583-2599` (`_sf_tick`) — subtitle
  lifetime, dialogue wins over status/prompt; intent noted at
  `systems/state_data.gd:1628` and `systems/hud_dialogue.gd:684`.
- Build + fix passes: `systems/save_title_flow.gd:48` (`_build_hud`),
  `systems/services_ui.gd:2208` (`_pol2_fixes`), `systems/quests_replay.gd:880-1035`
  (another full HUD reposition pass), touch layout `systems/world_regions.gd:724-736`.
- Many one-off de-overlap fixes with comments: stats line vs icon row
  (`systems/state_data.gd:1437`), status card below meter
  (`systems/world_regions.gd:1499-1516`), clock pill vs minimap
  (`systems/services_ui.gd:1795`), meter text inside bar (`systems/services_ui.gd:1818`),
  drawer buttons (`systems/services_ui.gd:2398` "audit: no overlap"), quick bar clear of
  stick/subtitle (`systems/services_ui.gd:2433`), boss bar vs status card
  (`systems/services_ui.gd:2467`), region title below boss frame
  (`systems/hud_dialogue.gd:519-530`), loot-label stagger (`systems/hud_dialogue.gd:660`),
  tome badge clear of icon (`systems/world_regions.gd:1779-1781`,
  `systems/mobs_bosses.gd:366-368`), enlarged map pushing panels down
  (`systems/world_regions.gd:594`).

Gaps/risks:

- No runtime overlap detection between arbitrary HUD elements; correctness rests on
  hand-placed coordinates in at least three competing passes. The same elements are
  repositioned with different values in different files — e.g. `hud_hp_text` at
  `systems/services_ui.gd:1813` (1034,24), `systems/services_ui.gd:2416` (1130,22) and
  `systems/quests_replay.gd:884` (1034,30) — so final layout depends on call order.
- `text_scale` (section 5) enlarges 3 labels inside fixed rects; combined with
  `clip_text` guards (`systems/core_util.gd:206,218`) the failure mode is clipped
  Arabic rather than overlap — worth a screenshot check at 1.15.
- Touch-layout customisation (`systems/save_title_flow.gd:663-671`, drag to reposition)
  clamps to the safe area but does not prevent user-created overlaps.

---

## Method note

Greps were run over `game/scripts/**/*.gd` only, per task scope; the two
`project.godot` citations (sections 2-3) are marked as corroboration outside scope.
Line numbers are from the working tree on 2026-12-31 and will drift as the game
changes; re-run the quoted patterns to refresh.
