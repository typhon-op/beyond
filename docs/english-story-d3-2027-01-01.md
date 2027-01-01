# D3 — English Story Translation (2027-01-01)

Stage 4 D3 of the v2.6 plan: story text translated to English, wired to the
existing R02 language toggle. **Arabic remains the default and the source of
truth**; no Arabic line was changed. English shows only when
`settings["language"] == "en"`.

## Coverage (data)

Every `*_ar` story field has an `*_en` twin inserted immediately after it:

| File | `*_ar` fields | with `*_en` |
|---|---:|---:|
| `game/data/narrative_data.json` (+ root copy, byte-identical) | 1023 | 1023 |
| `game/data/quests.json` (+ root copy, byte-identical) | 482 | 482 |
| `game/data/jinn_world.json` | 275 | 275 |
| **Total** | **1780** | **1780 (100%)** |

That covers NPC dialogue, boss lines/lore, item names/descriptions/sources
(245 items), memory fragments, tree-choice UI, journal UI, all 97 quests
(title/body/objective/reward/NPC aftermath), quest-journal UI, jinn classes,
currency, regions, scenes, journal entries and 30 NPC barks. Meta
`register_en`/`rules_en`/`translation_en` notes added. Placeholders
(`{hero}`, `{count}`, `{total}`, `{order}`, `%s`) preserved and validated;
no Arabic script remains in any `*_en` field.

## Coverage (hardcoded story in GDScript)

- Endings (`_n06_ending_pages`, all 3 kinds) and the N05 chronicle journal:
  bilingual via `_tr`; stored Arabic first-choice titles display-localized
  only, save data unchanged.
- D1 boss entrance lines: `line_en` for the 8 story bosses.
- N04 side stories (7): full `*_en` twins incl. choice labels/results/
  callbacks; consumers use `_locf`.
- V03 valley people (Wahaj, Suhayla, Atiq): name/role/place + before/after
  lines in English.
- V02 lore tablets, N02 al-Hammas whisper lines (18, `N02_LINES_EN`),
  N03 reaction lines.
- Boss lair names/weaknesses/props (`name_en`/`weak_en`/`prop_en`, 18 lairs
  + 8 wardens), rank names (`RANK_EN`), class names, boss-bar names,
  item-name display (`_item_name` from narrative `name_en`), seal currency
  (`format_seals_en` / `_seals_text`).

## Wiring design

Central helper `_locf(entry, field)` in `core_util.gd`: in English mode it
returns the `*_en` twin of a `*_ar` field (or `field_en` for label fields),
otherwise the Arabic field. Call sites still ask for `*_ar`, so Arabic
default behavior and existing tests are unchanged. ProgressionData /
NarrativeData separation untouched; dialogue still only reads progression.

## Glossary

Atabat al-Ramad (Threshold of Ash) · Ard al-Marij (Land of Smokeless Fire) ·
the Veil · the Jinn, ifrit, marid, si'la · al-Hammas (the Whisperer) ·
fals/fulus, dirham of the Seal, Ember Ring · Seal Shard. Region/boss names
transliterated with a gloss where useful. No shirk/prophets content added;
Arabic فصحى tone untouched.

## Tests (headless, no phone test per Lucas order)

- `audit_english_story_test` (new): **failures=0** — 1780/1780 coverage,
  root copies identical, EN toggle returns English for boss lines (all
  bosses/fields), item lore/name, tree, journal, NPC, bark, quest, lore,
  endings, chronicle; Arabic default/restore verified.
- `audit_narrative_test` failures=0 · `audit_font_test` failures=0
  (extended to quests+jinn JSON; 18,750 strings, missing glyphs=0) ·
  `audit_jinn_world_test` failures=0 · `audit_p2_6_test` failures=0 ·
  `audit_qst_runtime_test` failures=0 · `smoke_test` failures=0 ·
  `audit_l3_light_test` failures=0 (known pre-existing L3 dusk failure did
  not reproduce in this run; nothing weakened).

## Honest gaps (not D3 story scope)

General gameplay UI beyond story text remains Arabic in English mode: town
service menus, HUD prompts/popups, weapon/monster definition names, region
banners, shop/craft labels. Jinn-world descriptive data (classes/regions/
scenes) is translated in JSON but only barks are consumed at runtime today.
English quality is a first full pass by the team; Lucas's device verdict
still gates any final/premium claim.
