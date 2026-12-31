# P1 — Boss lore data (v2.3 plan §5.3, §6, §7, §10, §11 P1)

Date: 2026-12-30. Data only; no code or other files edited.

## Files changed (only these)

- `game/data/narrative_data.json`
- `narrative_data.json` (root copy) — byte-identical to the game copy
  (MD5 `c56d6b6ebd3505b27f28d7e7cc36a408`, 119,455 bytes each).
- This report.

Existing content was not rewritten: the file round-trips exactly under
`json.dumps(indent=2, ensure_ascii=False)`, so the change is pure addition —
one new top-level array `boss_lore` inserted after `boss_lines`, and 51 rows
appended to the existing `item_descriptions` array (same
`id`/`name_ar`/`description_ar`/`source_ar` shape as all 148 existing rows).

## boss_lore — 18 packets

Keyed by `boss_id`, in the same order as `boss_lines` and `BM_DEFS`
(`state_data.gd:1764`); ids verified against `boss_lines`, `RA_/RB_/RC_BOSS_DEFS`,
`FR_WARDENS`, and the tower rows in `BM_DEFS`. Exact ids used, in order:

`bridge, nassaj, ghawwas, marid, banna, katib, seventh, rootheart, proud,
qabid, nebula, salt, reed, anvil, canyon, balcony, drowned, waste_deep`

(Tower bosses are `proud` = الملك المتكبّر, floor 6, and `qabid` = قابض الرماد,
floor 9 — there is no `ashgrasper` boss_id anywhere in the data/code.)

Each packet has exactly the 6 plan fields: `title_ar`, `inscription_ar`
(2 lines, `\n`-separated), `lore_ar` (4 sentences in every packet),
`weakness_reason_ar` (1 sentence), `loot_reason_ar` (1 sentence, covers the
§7.1 signature item and the §7.2 pet), `tablet_ar` (1 line, boss's own words,
weakness hint). Text follows the §5.3 story seeds, in clear فصحى مبسّطة;
weakness reasons match the actual weakness objects in `boss_lines`
`weakness_bark_ar` / `FR_WARDENS.weak_ar` / `BM_DEFS.hint`. No packet mentions
a boss's death, the Tree choice, or the player's future path; no shirk/prophets.

## item_descriptions — 148 → 199 rows (+51)

- 4 new signature weapons (§7.1): `wpn_heartroot_maul`, `wpn_ruinroot_scythe`,
  `wpn_mirror_kingslayer`, `wpn_ashgrip_greatsword` — descriptions state the
  plan's unique effect in lore terms.
- 18 heart materials: `heart_bridge, heart_nassaj, heart_ghawwas, heart_marid,
  heart_banna, heart_katib, heart_seventh, heart_rootheart, heart_nebula,
  heart_salt, heart_reed, heart_anvil, heart_canyon, heart_balcony,
  heart_drowned, heart_waste_deep, heart_proud, heart_ashgrasper` — each says
  it upgrades that boss's signature item at the forge; source = boss + echo.
- 16 lair keys: `key_lair_valley, key_lair_forest, key_lair_marsh,
  key_lair_desert, key_lair_heights, key_lair_ruins, key_lair_throne,
  key_lair_waste` (the 8 named in §5.1) plus the 8 East keys
  `key_lair_nebula, key_lair_salt, key_lair_reed, key_lair_anvil,
  key_lair_canyon, key_lair_balcony, key_lair_drowned, key_lair_waste_deep`
  (region ids from `_p24_region_defs` + `waste_deep`). Source text follows
  §5.1: region elites, region dungeon chest, or region NPC.
- 13 new pets (§7.2): `pet_ink_wisp, pet_throne_hound, pet_root_sprout,
  pet_lantern_moth, pet_salt_gecko, pet_reed_heron, pet_ember_fox,
  pet_well_toad, pet_veil_cat, pet_storm_eel, pet_ash_beetle,
  pet_mirror_wisp, pet_cinder_imp` — descriptions state each pet's bonus and
  fight behavior from the §7.2 table; source = rare boss/echo drop.

## Validation (scripted, all pass)

- Both files parse as JSON; byte-identical to each other.
- `boss_lore` = 18, ids exactly equal to `boss_lines` ids in order; every
  field non-empty; `lore_ar` = 4 sentences each (plan: 3–5);
  `weakness_reason_ar`/`loot_reason_ar` = 1 sentence each;
  `inscription_ar` = 2 lines; `tablet_ar` = 1 line.
- `item_descriptions` = 199 rows, all ids unique, no collision with the
  original 148; all 51 new rows have the same 4 keys, all non-empty.
- Glyphs: the new text introduces **zero** characters that were not already
  present in the old file (same Arabic letters, shadda/diacritics, `،`, `«»`,
  `\n`), and no Latin letters inside any new `_ar` field. Font/layout tests
  (`audit_font_test`, `audit_layout_test`) were not run — data task only;
  they remain the §11 P6 gate for the new screens.

## Flags for the code/P3–P5 teams

1. **Heart key mismatch (by design in the task):** the Ash Grasper's heart is
   `heart_ashgrasper` as specified, but his `boss_id` is `qabid`. Whoever
   wires heart drops/upgrades must map `qabid → heart_ashgrasper` (or rename
   the item) — a naive `"heart_" + boss_id` lookup will miss him. All other
   17 hearts match their `boss_id` exactly.
2. **Keys vs §5.1 exceptions:** all 16 region keys now have lore rows, but
   §5.1 says bridge has no key and throne/waste keep their existing gates
   (3 shards / endgame path), tower keeps floor keys. So `key_lair_valley`,
   `key_lair_throne`, `key_lair_waste` may end up unused/reserve unless P3
   decides otherwise; their rows are harmless if never granted.
3. **Rootheart weakness wording:** `boss_lines` bark says «أطفئها» (extinguish
   the braziers) while `BM_DEFS` hint and `FR_WARDENS.waste_deep.weak_ar` say
   light them; the lore packet says lighting the three braziers burns the
   roots and reveals the heart. P5 should confirm the real mechanic and, if
   it is extinguishing, flip `rootheart.weakness_reason_ar`/`tablet_ar` and
   the bark together.
4. These ids still need their code-side rows (name tables, icons, drop logic,
   `from_dict` accept-lists per §10) in P1/P4 — this task was narrative data
   only, so nothing in game reads `boss_lore` or the 51 new ids yet.
