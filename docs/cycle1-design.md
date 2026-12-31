# Cycle 1 Prototype — Design Data v0 (Hamza + Mehdi)

Scope: عَتَبَة الرَّماد stub + وادي الجَمْر stub. Wake → walk → fight → harvest → craft → save, in Arabic, on APK.
Rules: zero story gates; `ProgressionData` never reads `NarrativeData`; all numbers below are constants for Amine to implement today (Godot 4.8, 32×32 px tiles). Tune by feel after Soufiane/Hajar test — change values, not formulas, in v0.

---

## 1. Combat numbers v0 (Hamza)

### Hero (level 1)
| Stat | Value | Notes |
|---|---|---|
| HP | 100 | +5 per Melee level above 1 (`max_hp = 100 + 5*(melee_level-1)`) |
| Move speed | 140 px/s | ≈4.4 tiles/s; thumbstick, 8-way facing, sprite 4-dir |
| Accuracy | 10 | +1 per Melee level above 1 |
| Strength | 10 | +1 per Melee level above 1 |
| Defence | 5 | gear adds flat later |
| Attack | hold button | swing every 0.60 s, range 44 px, arc 110° in facing dir, hits ALL enemies in arc (CoA style) |
| Dodge | tap button | roll 0.28 s at 320 px/s, i-frames whole roll, cooldown 0.90 s, no stamina in v0 |
| Crit | 5% base | ×1.6 damage |
| HP regen | none | heal at blue flame/shrine (full) — food/potions are Vertical Slice |

### Formulas (implement exactly)
- Hit chance % = `clamp(75 + 2*(attacker_accuracy - defender_evasion), 50, 95)`. Miss = floating «أخطأت» text, no damage, no meter gain.
- Raw damage = `weapon_damage + strength * 0.6`, variance ±10% (round to int, min 1).
- Mitigation: `final = max(1, round(raw * 50 / (50 + defender_defence)))`.
- Enemy attacks are telegraphed (flash/wind-up ≥0.45 s) and dodgeable; no contact damage — damage only on the strike frame if hero still in range/arc.
- Death v0: respawn at عَتَبَة الرَّماد blue flame, full HP, keep everything (ash-pile dinar drop is Vertical Slice).
- Enemy respawn: at spawn point, only if hero >320 px away; timers per monster below.
- Aggro: chase if hero within aggro radius; leash back if hero >420 px from spawn or in hub safe zone; heal to full on leash reset.

## 2. Clay/Iron Meter v0
- Runtime state only — never saved. Range 0–100, starts 0, HUD bar under HP.
- Gain: +8 per landed hit (per swing, not per enemy), +12 when hero takes a hit, +6 on kill.
- Decay: after 6 s without gain, −5/s. Death/respawn resets to 0.
- At 100: heavy button lights up. Tap = **ضربة الحديد البارد**: 0.35 s wind-up, radius 64 px full circle, damage = 2.5× normal hit, guaranteed hit, consumes all 100.
- Heavy strips **elemental shield** completely (see نافخ الجمر) and staggers normal enemies 1.0 s. Normal hits do NOT damage elemental shield (shield absorbs, shows grey numbers) — this teaches the meter in the prototype.
- If meter <100, heavy button does nothing (greyed). No partial spend in v0.

## 3. Weapon types v0 (Vampire's Fall reference, real-time adaptation)
Status buildup per enemy: threshold 100, decays 5/s after 3 s without a hit of that type. Buildup shown as small icon ring over enemy (prototype: colored pips OK).

| Type | Effect | Buildup/hit | On trigger |
|---|---|---|---|
| **Blunt** (ضارب) | Stun | +25 | Stun 1.2 s, buildup resets; enemy gains stun immunity 4 s after |
| **Slashing** (قاطع) | Bleed | +20 | Burst = 8% of enemy max HP (cap 30), buildup resets |
| **Piercing** (ثاقب) | Crit + poison | +15 poison | Poison: 1.5 dmg/s for 6 s, stacks to 5, refresh on trigger; weapon also +10% crit chance |

Weapons in prototype data (IDs for Amine):
| ID | Name (AR) | Type | Weapon dmg | Acc bonus | Source |
|---|---|---|---|---|---|
| `wpn_cold_hammer` | مطرقة الحديد البارد | Blunt | 8 | +0 | Starter (in inventory at wake; description in narrative_data.json `item_cold_iron_hammer`) |
| `wpn_cold_sword` | سيف الحديد البارد | Slashing | 11 | +2 | First smithing recipe (§6) |
| `wpn_ash_spear` | رمح خشب الرماد | Piercing | 9 | +4 | Data only v0 — debug spawn / شُعَاع later; reach 56 px instead of 44 |

Starter hit check: hammer raw = 8 + 10×0.6 = 14 → vs Defence 2 ≈ 13 dmg/hit, 0.60 s/swing.

## 4. Monsters — وادي الجَمْر (3)
All names original. Drops go to inventory (36 slots); dinars = الدنانير النحاسية.

### 4.1 جمرة زاحفة — Jamra Zāḥifa (Ember Crawler) — Lv1, tutorial monster
- HP 30, dmg 6, speed 55 px/s, Accuracy 8, Evasion 6, Defence 2, aggro 160 px, respawn 45 s, Melee XP 12.
- Behavior: wanders near spawn; on aggro crawls at hero; at 36 px stops, glows 0.50 s (telegraph), bites (arc 90°), cooldown 1.4 s.
- TTK: 3 hammer hits. Hero takes ≈5 dmg per landed bite (Defence 5).
- Drops: رماد دافئ `mat_warm_ash` 70% ×1; dinars 1–3 (100%).

### 4.2 راقص الدخان — Rāqiṣ al-Dukhān (Smoke Dancer) — Lv3
- HP 48, dmg 9, speed 85 px/s, Accuracy 12, Evasion 11, Defence 4, aggro 200 px, respawn 60 s, Melee XP 22.
- Behavior: approaches to 90 px, strafes sideways 1.0 s, then telegraphs 0.45 s (leans back, smoke trail) and dashes through hero's position dealing damage on pass; cooldown 2.2 s. Punish window: 0.8 s recovery after dash.
- TTK: 4 hammer hits (bleed sword: 3 + burst). Teaches dodge timing.
- Drops: خيط دخان `mat_smoke_thread` 50% ×1; رماد دافئ 40% ×1; dinars 3–6.

### 4.3 نافخ الجمر — Nāfikh al-Jamr (Ember Blower) — Lv5, meter teacher / mini-elite
- HP 85 + **elemental shield 30** (immune to normal hits until stripped by Clay/Iron heavy), dmg 13, speed 45 px/s, Accuracy 11, Evasion 7, Defence 6, aggro 240 px, respawn 90 s, Melee XP 45.
- Behavior: keeps 140–180 px distance; every 2.6 s telegraphs 0.60 s (cheeks glow) and spits an ember projectile (speed 220 px/s, radius 10 px, dodgeable, blocked by walls). If hero within 60 px, slow melee swipe (telegraph 0.55 s, arc 120°).
- Fight flow: build meter on crawlers/dancers or by dodging in and landing shielded hits (+8/hit still counts) → heavy strips shield + stagger → burst window. After shield breaks it does not regenerate in v0.
- TTK after shield strip: ≈7 hammer hits.
- Drops: قلب جمرة `mat_ember_heart` 25% ×1 (rare, Vertical Slice crafting); خام الحديد البارد 60% ×1; dinars 8–14.

Placement v0: 4 crawlers near valley entrance, 3 dancers mid-valley, 1 blower guarding the rich iron node (§5). Ember burn patches (hazard): standing in patch = 4 dmg/s, clear visual edge; prototype has 2 patches, avoidable.

## 5. Gathering nodes
Tools: hero starts with معول بسيط `tool_simple_pickaxe` and فأس بسيط `tool_simple_axe`. Hold action button near node; each strike = progress tick + shake + SFX; node depletes → grey/cracked sprite, respawn timer starts.

| Node ID | Name (AR) | Skill | Strikes | Yield | XP | Respawn |
|---|---|---|---|---|---|---|
| `node_cold_iron` | صخرة الحديد البارد | Mining | 3 × 1.2 s | خام الحديد البارد `mat_cold_iron_ore` ×1–2 | 10 | 60 s |
| `node_cold_iron_rich` | عرق حديد غني | Mining | 4 × 1.2 s | خام الحديد البارد ×3–4 | 20 | 180 s (guarded by نافخ الجمر — risk node) |
| `node_ash_tree` | شجرة رماد | Woodcutting | 4 × 1.0 s | خشب الرماد `mat_ash_wood` ×2–3 | 10 | 75 s |

Placement v0: 3 iron rocks + 4 ash trees between hub and valley; 1 rich node in valley. No tool gating in v0 (all nodes usable at skill Lv1 — zero gates).

## 6. First smithing recipe
At anvil in عَتَبَة الرَّماد (station usable from minute one, no NPC talk required):
- **سيف الحديد البارد** `wpn_cold_sword`: 3× خام الحديد البارد + 1× خشب الرماد, Smithing Lv1, craft time 2.0 s, Smithing XP 25.
- Repeatable (sell/dismantle later; v0 just allows duplicates). Recipe known from start (hands remember the forge).
- Prototype shortcut: ore → weapon directly. Smelting bars is Vertical Slice; do not build it now.
- Loop check: 2 iron rocks (≈3 ore) + 1 ash tree = first sword in ≈3–4 minutes including first fights. 

## 7. XP v0 — Melee / Mining / Woodcutting / Smithing
One shared curve for all four skills (CoA-style, softened for solo):
`xp_to_next(level) = 40 + (level-1)*35 + (level-1)^2 * 5`

| Level | XP to next | Cumulative |
|---|---|---|
| 1 | 40 | 0 |
| 2 | 80 | 40 |
| 3 | 130 | 120 |
| 4 | 190 | 250 |
| 5 | 260 | 440 |
| 6 | 340 | 700 |
| 7 | 430 | 1,040 |
| 8 | 530 | 1,470 |
| 9 | 640 | 2,000 |
| 10 | 760 | 2,640 |

- Awards: Melee = monster XP on kill (§4); Mining/Woodcutting = node XP on depletion (§5); Smithing = recipe XP (§6).
- Pacing check: Melee Lv2 = 4 crawlers; Mining Lv2 = 4 rocks; first sword ≈ Smithing 25/40 (Lv2 after 2 crafts). Prototype target: any skill Lv3 within ~20 min of focused play.
- Level-up: floating Arabic text + sound; Melee level applies stat gains in §1 immediately (heal +5 HP for the new max, not full heal).
- Cap v0: none coded (curve continues); balance cap decided at Vertical Slice lock.

## 8. رَاسِف — placement & dialogue usage (Mehdi)
- Placement: standing beside the blue flame in عَتَبَة الرَّماد, facing the cracked stone circle (spawn), interact radius 56 px, prompt «تحدّث» when in range. He never blocks movement (no collision) and gates nothing.
- Dialogue source: `narrative_data.json` → `npc_dialogue`, `npc_id: "rasif"`. Selection reads **ProgressionData only** (`seal_shards_held`, `kings_defeated`, `mark_of_the_fruit`); seen-flags written to **NarrativeData** (`seen_npc_rasif_<stage>`).
- Prototype will only reach stage 1: `npc_rasif_first_visit` (trigger `seal_shards_held == 0`):
  > «ثقل... ورائحة طين... منذ قرون لم تطأ هذه الأرض قدم من لحم ودم.»
- Repeat talk (after seen, same stage) — new v0 line, فصحى مبسّطة, add to JSON as `npc_rasif_repeat_early`:
  > «النار الزرقاء لا تحرقك. اجلس قربها إن تعبت، وامضِ متى شئت.»
  (Teaches rest/heal + zero-gate freedom in one line.)
- UI: bottom dialogue box, RTL, name «رَاسِف», tap to close; no choices in v0; game does not pause enemies outside hub (hub is safe zone anyway).

## 9. First memory fragment (Mehdi)
- ID: `memory_fragment_01_anvil`. Trigger (whichever first): first `mat_cold_iron_ore` gained OR first anvil craft started. Fires once; flag in NarrativeData `memory_fragment_01_seen`. No reward, no gate — pure story-follows-player.
- Presentation: screen-edge vignette pulse + centered RTL text card, tap to dismiss, title «ذكرى»:
  > «صوت مطرقة على حديد بارد. يداك تعرفان هذا الصوت.
  > كنت تُصلح أداة مكسورة لشخص غريب، في ليلة عادية.
  > ثم انفتح الشقّ فوق سندانك، وسقط الضوء على وجهك.»
- Why this fragment: hands remember the forge (locked identity), hints how he was taken without naming الملك السابع, any-order safe.

## 10. Amine implementation checklist (today)
1. Constants above in one `balance_v0` resource/dict; no magic numbers in scenes.
2. IDs exactly as written (`wpn_*`, `mat_*`, `node_*`, `tool_*`, `memory_fragment_01_anvil`) — designers/Nour/Mehdi key assets, SFX, and text to these.
3. Save: ProgressionData (skills XP, inventory, position, dinars) separate from NarrativeData (seen flags); meter/status/aggro never saved.
4. Hajar test hooks: debug spawn `wpn_ash_spear`, meter fill cheat, node respawn timer visible in debug overlay.
