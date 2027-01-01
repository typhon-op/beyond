# W01 + W03 — Team World design audit (docs only)

Date: 2027-01-01. Branch context: `arabian-jinn-slice`. **No game code edited.**
Sources: master plan Phase 6 (`beyond-agent-tasks.md`), existing
`docs/regions.md` (373 lines, 2026-12-31), and code search in
`game/scripts/systems/` (`world_regions.gd`, `state_data.gd`,
`services_ui.gd`, `quests_replay.gd`, `lair_system.gd`,
`progression_data.gd`). Code audit only — no screenshot/phone verdict.

## W01 region sheet — verdict: exists, mostly current, 3 stale points

`docs/regions.md` already covers every region the plan asks for, and more:
hub + 8 core (valley, forest, marsh, desert, heights, ruins, throne,
waste) + 7 outer bands (nebula, salt, reed, anvil, canyon, balcony,
drowned), each with palette / landmark / weather-hazard / enemies+roles /
secret / shortcut / unique mechanic / biggest gap, plus a W02 order.
Do not rewrite it; patch these stale points when W02 starts:

1. **Valley is no longer the gap it was.** V02 landed after the sheet:
   chain-anchor landmark (1500,110, culling-exempt), 2 side paths,
   hidden cave (1880,150), elite dancer, 3 lore tablets, and the game's
   first physical shortcut (950,720)↔(1900,720) opened from the far side
   (`services_ui.gd` `_v02_build_world`, state in `narrative.lore_flags`).
   The sheet's valley row ("no landmark near hub, no cave/shortcut") and
   its global claim "no physical shortcut anywhere" are now false for
   valley, still true for every other region.
2. **Enemy roles:** K04 landed — roles/answers are derived and shown
   in-game; sheet's role mixes remain accurate as data.
3. **Readability:** H04 capped dusk tint (0.44→0.34) and added ground
   rings; sheet palettes are code colours, still not phone proof.

Standing W01 findings that still hold (from the sheet, re-verified):
- Outer bands inherit parent palette/enemies; hazards do **not** inherit
  (salt/canyon: no thirst; reed: no mud; anvil: no frost; balcony: no
  rifts; drowned: no storm). Identity pass needed per band.
- Forest darkness keyed to `player_pos.y < 0`, not region id — also
  darkens heights/throne/nebula/anvil/balcony. Fix keying before tuning.
- Landmarks sit at far edges (forest web arch, marsh bell tower, desert
  ribcage south); none guaranteed visible from region entrance.
- No time-varying weather anywhere; fog/hazards static per region.
- Desert well is boss-arena centre, not a route refill resource.

## W03 map — audit: what exists vs plan

Plan W03: *fog that clears, player pins, found secrets marked, keep
shrine travel.*

### Exists today
- **Minimap:** bronze frame, الخريطة header, region-colour cells
  (18×12), silhouette detail texture, landmark/NPC/quest markers,
  directional player arrow, pulsing quest diamond, shrine dots
  (blue = lit), 1x/2x scale, tap → full map (also drawer الخريطة button;
  H03 hides it in combat).
- **Full map** (`_map_build_full`, `services_ui.gd`): 36×24 region cells
  over `WORLD = Rect2(-8400,-5400,18000,10800)`, detail texture, all
  shrines (gold = lit/hub, pale = unlit — shown before discovery),
  hub landmarks, town name labels (all `FR_TOWNS`, shown undiscovered),
  quest diamond + player arrow live via `_map_tick`, Arabic legend,
  close button + Back handling.
- **Discovered-only lair pins** (`_map_lair_pin_keys`, `lair_system.gd`):
  pins + labels only for `lair_discovered`/`lair_opened` — correct
  fog-of-war behaviour, already the model to copy.
- **Discovery state already saved:** `visited_regions`, `mx_discovered` /
  `mx2_discovered` (sub-areas), `mx_secret_loot` / `mx2_secret_loot`
  (claimed secrets: 9 core + 21 outer), `lit_shrines`,
  `lair_discovered/opened`. All in `ProgressionData` save/load with
  old-save defaults. **W03 needs no new save fields except pins.**
- **Shrine travel:** rest + travel to any lit shrine (`_mx_travel`,
  paged menu). Keep as-is per plan.

### Missing (the actual W03 work)
1. **No fog-of-war.** Full map + minimap show the whole world from
   minute one: every region cell, town name, and unlit shrine. Nothing
   reads `visited_regions`/`mx_discovered` for display.
2. **No player pins.** No pin data, no tap-to-place, no pin legend entry.
   (`map_lair_pins` are system pins, not player pins.)
3. **Found secrets not marked.** Claimed secrets exist in save data but
   never render on either map; undiscovered secrets correctly hidden
   (by absence).
4. **Undiscovered POIs leak:** town labels + unlit shrines + hub
   landmarks render regardless of discovery — conflicts with fog goal
   and with the lair-pin precedent.

### W03 design (ready to implement, smallest first)
1. **Fog cells:** reuse the 36×24 full-map grid (and 18×12 minimap).
   A cell is revealed when the player has been within ~700px of its
   centre; store revealed cell indices as one new saved array
   `map_revealed` in ProgressionData (old saves: seed from
   `visited_regions` + lit shrines so nobody loses their map).
   Unrevealed cells render dark ash `#141210` with no detail texture
   (detail texture needs a fog mask or per-cell overlay — overlay
   ColorRects are the cheap route, same nodes as cells).
   Reveal check throttled (every ~0.5s or on cell change), not per frame.
2. **POI gating:** town labels, shrine dots, landmarks render only if
   their cell is revealed (shrines: lit shrines always show — travel
   targets must stay findable; unlit only when revealed). Lair pins
   unchanged. Quest diamond always shows (story follows player; never
   hide the objective).
3. **Found secrets marked:** for each id in `mx_secret_loot` +
   `mx2_secret_loot`, draw a small gold ✦/diamond + legend row
   «سرّ وُجد». Claimed only — never hint unclaimed secrets.
4. **Player pins:** tap full map → place pin (max 5, FIFO replace),
   tap pin → remove; 3 pin colours cycled by long-press or a small
   colour row; pins saved as `map_pins: [[x,y,color],…]` in
   ProgressionData; pins also show on minimap; legend row «علاماتك».
   Touch target ≥44px at full-map scale; pins never block close button.
5. **Tests (plan routine):** `audit_w03_map_test.gd` — fresh save map
   mostly fogged except hub cells; walking reveals; old-save seeding;
   secret mark appears only after claim; pin place/remove/save/load;
   lit shrine visible through fog; quest diamond visible through fog.
   Screenshot before/after team-only.

### Risks / decisions for integrator
- Detail texture is one stretched image; fog overlay must sit above it
  but below markers — node order in `_map_build_full` already allows it.
- Minimap fog at 18×12 may look blocky; consider fog on full map only,
  minimap shows revealed-or-current-region. Recommend: both, same data.
- Do not gate shrine *travel* behind fog — only display of unlit shrines.
- Arabic: legend/pin labels فصحى مبسّطة, LTR layout + right-aligned text
  (existing legend pattern).

## Recommended order
W03 fog+secrets first (data already saved, one new array), pins second,
then W02 region-by-region using `docs/regions.md` order (valley done;
next: darkness keying fix, then forest/marsh mechanics).
