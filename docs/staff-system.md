# Staff System — Beyond the Veil (ما وراء الحِجاب)

**Status:** Design spec, implementable. **No `main.gd` edits until release gate clears** (Lucas order 2026-12-29: full staff system, tomes are the fuel like Curse of Aros).
**Owner:** Hamza (mechanics/balance) → Amine (integration) → Hajar (gate). Art: designers. Audio: Nour team.
**Reference rule:** Curse of Aros *systems/feel* only (magic-as-ammo, matching staff+tome buff + no-consume chance per `HYBRID-SYSTEMS.md`). All names, numbers, art, lore below are original.

---

## 1. Core loop (the one-sentence version)

Equip a **staff** (عصا) as your weapon + load a **tome** (كتاب) as fuel → hold attack to cast elemental projectiles → **each cast burns 1 tome page** (unless the no-consume roll saves it) → matching element staff+tome = more damage, stronger status, higher save chance. No tomes = staff still bonks weakly, never soft-locked.

Design pillars inherited, non-negotiable:
- **Story follows player / zero gates:** staves are an *alternative build*, never required. No boss, door, or region checks for a staff. Melee-only and magic-only both finish the game.
- **Boss weakness discoverable/exploitable:** elemental weakness is a *bonus* layer on top of each king's existing mechanical weakness (anchors, braziers, bait, shade/well, stuck hands, desk interrupt, throne seal). Magic never replaces the mechanical weakness; it rewards preparation.
- **Offline, single-player:** no mana server, no premium tomes. Fuel is gathered/crafted/bought in-world.
- **Arabic RTL فصحى مبسّطة:** all names/UI below; LTR layout + right-aligned Arabic text for manual controls (learned lesson).

### What exists today (tome-lite, to be replaced)
- Hotbar slot 2 burns `tome_ember`, instant-hits nearest target ≤320px for `8 + MagicLv`, +10 Magic XP (`_vs_use_hotbar` idx 2). `tome_poison`, `tome_lightning` exist as items with no cast path. `wpn_storm_pen` (قلم العاصفة) is piercing melee, not magic.
- This spec **replaces** that cast path. Item IDs `tome_ember / tome_poison / tome_lightning` are kept (save-compatible); قلم العاصفة stays as-is (melee loot) — do not retype it.

---

## 2. Elements (7 + neutral)

One element per kingdom, so every region teaches one staff/tome pair and drops its fuel. Neutral ash works everywhere at no bonus/no penalty — the safe starter fuel.

| Element id | Arabic | Kingdom | Status effect (buildup → proc) | Strong vs (×1.25 dmg) | Weak vs (×0.75) |
|---|---|---|---|---|---|
| `ash` | رماد | عَتَبَة الرَّماد (hub) | none — pure damage, +10% crit chance | — | — |
| `ember` | جمر | وادي الجَمْر | حرق Burn: 3 ticks × 15% hit dmg / 3s | shadow, frost | ember, heat |
| `shadow` | ظلّ | غابة العُتْمَة | عمى Blind: enemy acc −40%, 3s (نسّاج theme) | heat, lightning | shadow, ember (light) |
| `poison` | سمّ | سَبْخَة النُّحاس | تسمّم Poison: stacks ×5, tick 8% hit dmg/s, 6s | ember, heat | poison, frost |
| `heat` | صهد | صحراء الصَّهْد | إنهاك Exhaust: enemy speed/atk-rate −30%, 4s | frost, poison | heat, shadow |
| `frost` | صقيع | مرتفعات الحديد | تجمّد Chill→Freeze: slow 40%, proc = freeze 1.2s | ember, lightning | frost, heat |
| `lightning` | برق | أطلال المدينة الغارقة | صعقة Shock: chain to 2 nearby at 50%, brief stun 0.4s | poison, shadow | lightning, frost |
| `void` | فراغ | عرش الحِجاب / أرض البوار | محو Erase: strips enemy shield 8%/hit, meter drain on boss | all ×1.10 (no weakness) | void ×0.75 only |

Rules:
- Element multiplier applies to **damage only**, after defence. Status buildup is element-typed and separate from melee blunt/slashing/piercing buildup (both can run on one enemy; procs don't cancel each other).
- Void is endgame-only fuel (throne/waste/Rebirth). It is *not* strictly best: highest tome cost, no status damage, weak vs void enemies (throne/waste mobs) — ash/elemental remain correct there.
- Bosses: element multiplier capped at ×1.15 vs kings (preparation rewarded, mechanical weakness ×2 stagger remains the big window). Kings are never element-immune (no dead build), floor ×0.85 vs kings.

---

## 3. Tomes = fuel (ammo)

Tomes stack in inventory like potions. **1 cast = 1 tome consumed** (before no-consume roll, §5). Heavy/nova = 3 tomes (§7). Tome power adds flat damage so fuel tier matters even with an old staff — exactly the CoA feel: the book is the bullet, the staff is the gun.

| Tome id | Arabic | Element | Tome power | Magic Lv req* | Buy price | Sell | Craft (Spellbinding) → yield | XP/cast |
|---|---|---|---|---|---|---|---|---|
| `tome_ash` *(new)* | كتاب الرماد | ash | 4 | 1 | 6d | 2d | 2× `mat_warm_ash` + 1× `mat_ash_wood` → 5 | 6 |
| `tome_ember` *(exists)* | كتاب الجمر | ember | 6 | 1 | 10d (current shop) | 4d | 2× `mat_warm_ash` + 1× `mat_smoke_thread` → 3 (current recipe, keep) | 10 (current) |
| `tome_shadow` *(new)* | كتاب الظلّ | shadow | 9 | 10 | 22d | 9d | 2× `mat_shadow_silk` + 1× `mat_glowcap` → 3 | 16 |
| `tome_poison` *(exists)* | كتاب السمّ | poison | 11 | 18 | 30d | 12d | 2× `mat_poison_herb` + 1× `mat_reed` → 3 (forest shrine recipe exists → retarget yield) | 20 |
| `tome_heat` *(new)* | كتاب الصهد | heat | 14 | 28 | 45d | 18d | 2× `mat_heat_heart`† + 1× `mat_shade_cloth` → 3 | 28 |
| `tome_frost` *(new)* | كتاب الصقيع | frost | 17 | 38 | 60d | 24d | 2× `mat_ice_crystal` + 1× `mat_frost_fur` → 3 | 36 |
| `tome_lightning` *(exists)* | كتاب البرق | lightning | 20 | 48 | 85d | 34d | 2× `mat_ink_covenant` → 1 (current ruins recipe) **change to → 3**, +1× `mat_lightning_scale` optional ×2 yield | 46 |
| `tome_void` *(new)* | كتاب الفراغ | void | 26 | 55 | — (never sold) | 60d | 2× `mat_whisper_page` + 1× `mat_void_thread` → 2 | 60 |

\* Level req is a **soft** requirement: below req you can still cast, but damage ×0.6 and no-consume chance = 0. Never a hard lock (zero-gate pillar; a lucky early drop must be usable). Same rule for staves (§4).
† `mat_heat_heart` is a rare drop — if playtest shows starvation, alternate recipe: 3× `mat_salt` + 1× `mat_sand_hide` → 3. Decide at Hajar gate, not before.

**Fuel economy targets** (vs `balance-sim.md` income/hr: valley 350d → throne 3000d):
- A full-time mage burns ~1 tome / 0.9s of casting; at 30–45% combat uptime ≈ **1,200–1,800 casts/hr gross, ~700–1,100 net after no-consume** in active grinding. That is the sink that balances ranged safety.
- Crafted cost/tome must land at **30–45% of buy price** in material value; bought fuel for a full hour should cost **25–40% of that region's income/hr** (valley: ember 10d × ~35 bought-equivalent… see §10 — in practice players craft most fuel; shop is the convenience sink).
- Tome drops: caster-type mobs (نافخ الجمر, عين الظلّ, نافخ الصهد, نحّات الجليد, شاهد الحبر, همسة صغيرة) drop 1–3 region tomes at 25%; elites guarantee 5; kings drop 20 matching tomes + echo 10. Board tasks: "انسج N كتب" radiant variant pays ≥1.5× material value (anti-arbitrage rule from balance-sim).
- Bank: tomes bankable in stacks (existing 60-slot bank). Hotbar shows loaded tome count (§7).

---

## 4. Staves (magic weapons)

Staves live in the existing `WEAPONS` dict with `"type": "magic"` so equip/upgrade/inventory code paths keep working. New fields: `element`, `power` (= dmg field, reused), `save_chance`, `cast_time`, `range`, `buildup` (status buildup/hit, same field name as melee).

| Staff id | Arabic | Element | Power (dmg) | Acc | Range px | Cast s | Save % | Buildup | Magic Lv | Source |
|---|---|---|---|---|---|---|---|---|---|---|
| `wpn_staff_ash` | عصا الرماد | ash | 5 | 2 | 300 | 0.90 | 10% | 0 | 1 | شُعَاع shop 120d; craft: 3× `mat_ash_wood` + 1× `mat_warm_ash` (Carving) |
| `wpn_staff_ember` | عصا الجمر | ember | 8 | 3 | 310 | 0.90 | 15% | 25 | 5 | Craft at valley shrine: 2× `mat_ember_iron` + 2× `mat_ash_wood` + 1× `mat_ember_heart`; or حارس الجسر echo 10% |
| `wpn_staff_shadow` | عصا الظلّ | shadow | 12 | 5 | 320 | 0.85 | 20% | 30 | 12 | Craft forest shrine: 2× `mat_darkwood` + 2× `mat_shadow_silk`; نسّاج الظلّ loot alt-drop 25% (dup→dinars) |
| `wpn_staff_poison` | عصا السمّ | poison | 15 | 5 | 320 | 0.85 | 20% | 35 | 20 | Craft marsh shrine: 2× `mat_reed` + 1× `mat_mud_pearl` + 2× `mat_salted_copper`; الغوّاص echo 10% |
| `wpn_staff_heat` | عصا الصهد | heat | 19 | 6 | 330 | 0.80 | 25% | 35 | 30 | Craft desert shrine: 2× `mat_palm_wood` + 1× `mat_heat_heart` + 2× `mat_sandglass`; المارِد alt-drop 25% |
| `wpn_staff_frost` | عصا الصقيع | frost | 23 | 7 | 330 | 0.80 | 25% | 40 | 40 | Craft heights shrine: 2× `mat_frost_wood` + 2× `mat_ice_crystal` + 1× `mat_foundry_heart`; البنّاء echo 10% |
| `wpn_staff_lightning` | عصا البرق | lightning | 27 | 9 | 340 | 0.75 | 30% | 40 | 50 | Craft ruins shrine: 2× `mat_drowned_wood` + 2× `mat_storm_ore` + 1× `mat_lightning_scale`; كاتب العهد alt-drop 25% |
| `wpn_staff_void` | عصا الفراغ | void | 33 | 11 | 350 | 0.75 | 35% | 45 | 56 | Craft throne shrine: 2× `mat_void_wood` + 2× `mat_void_iron` + 1× `mat_whisper_page`; الملك السابع echo 10% |
| `wpn_staff_root` | عصا الجذر | ash/void† | 36 | 12 | 350 | 0.70 | 40% | 50 | 60 | قلب الجذر loot (Steadfast) / Rebirth cycle ≥1 echo — endgame chase staff |

† عصا الجذر counts as **matching both ash and void** tomes (the Tree fed on both). Only dual-element staff; flavor line in item lore.

- **Upgrades:** قَطِير +1..+5 like melee (existing `upgrades` dict, costs 20/40/80/150/300d region-scaled): each +1 = +8% power, +2% save chance (cap total save 60% with perks, §5). Pristine/Mythic endgame tiers apply identically if/when they ship for melee.
- **Bonk fallback:** staff equipped + 0 tomes loaded/owned → hold attack does a weak melee bonk (power ×0.5, reach 44, blunt buildup 10, 0.6s swing). HUD hint: «لا كتب — العصا وحدها لا تكفي. انسج أو اشترِ.» Never a dead weapon.
- **Soft level req:** below Magic Lv req → power ×0.6, save chance 0, cast time +0.15s. Tooltip shows req in amber, never red-locked.
- Duplicate boss staff drop → dinars (existing duplicate protection): 40% of region boss dinars.

---

## 5. Matching rule (the CoA heart)

On each cast, compare staff element vs tome element:

| Case | Damage | Status buildup | No-consume (save) chance |
|---|---|---|---|
| **Match** (same element; ash staff + any tome = match-lite) | **×1.20** | ×1.5 | staff `save_chance` **+10%** |
| Ash staff + any tome | ×1.10 | ×1.0 | staff `save_chance` +5% |
| Any staff + ash tome | ×1.00 | staff element at ×0.75 | staff `save_chance` |
| **Mismatch** (two different non-ash) | ×0.90 | tome element at ×0.75 | staff `save_chance` **−10%** (floor 0) |

- Status element = **tome element** (fuel decides the spell), except ash tome → staff element. This makes tome choice the tactical decision and staff choice the build commitment.
- Save roll happens **after** a successful cast (hit or miss — the page burned either way if roll fails; whiffing into a wall still costs, teach aim). Visual: saved tome = page-flutter VFX + soft chime + floater «حُفظت الصفحة» (throttled, max 1/2s).
- Save chance hard cap **60%** total (staff + upgrade + perks + match). Fuel must always matter.
- Perks add flat save % (§8): يد ثابتة +10%, etc. Stacking order: base → match/mismatch → upgrade → perks → cap.

---

## 6. Damage formula & balance vs melee

Mirror the melee model in `balance-sim.md` so one mental model covers both builds:

```
cast_damage = (staff_power × (1 + 0.08×upgrade_tier) + tome_power + MagicLv × 0.6)
              × match_mult × element_mult × 50 / (50 + enemy_def × 0.7)
```
- Magic pierces 30% of Defence (cold iron resists blades better than fire — lore-consistent: Jinn-fire vs clay/iron). This is the mage's compensation for fuel cost; it is why mage DPS can sit slightly *below* melee raw and still feel strong vs armored elites (سرطان النحاس def 16, حارس المسبك def 42).
- Accuracy: same hit model as melee, staff `acc` + MagicLv/4 vs enemy eva. Miss = projectile passes through, tome still burned (save roll still applies).
- Crit: 5% base + ash-tome bonus; crit = ×1.5, status buildup ×2 on crit. Piercing-melee crit identity is preserved by melee crits proccing poison; magic crits proc element status — different flavor, same numbers.

### DPS comparison (sim model: melee swing 0.60s, hit 92%, uptime 30% boss / mage cast ~0.85s, hit 90%, uptime 45% boss — ranged casts during telegraphs melee must dodge through; mage pays fuel + cast-root, §7)

| Stage | Melee reference | Hit dmg | Eff. boss DPS | Mage reference (matched) | Cast dmg | Eff. boss DPS | Verdict |
|---|---|---|---|---|---|---|---|
| Valley Lv7 | سيف الحديد البارد dmg11, Str 16 | 17.8 | 8.2 | عصا الجمر 8 + كتاب الجمر 6, Magic 7, ×1.2 match | ~18.5 | ~8.8 | Mage +7% — pays ~10d/cast fuel, fair |
| Marsh Lv24 | رمح الغوّاص dmg23 | 32.7 | 15.0 | عصا السمّ 15 + كتاب السمّ 11, Magic 24, ×1.2 | ~36 + poison ticks ~4/s | ~16.5 | Mage +10% incl. DoT, fuel-gated |
| Heights Lv44 | مطرقة حديد صقيعي dmg38 | 39.7 | 18.2 | عصا الصقيع 23 + كتاب الصقيع 17, Magic 44, ×1.2 | ~52 | ~19.5 | Mage +7%, freeze utility on top |
| Throne Lv60 | نصل الفراغ dmg56 | 67.2 | 30.9 | عصا الفراغ 33 + كتاب الفراغ 26, Magic 60, ×1.2 | ~78 | ~32.5 | Mage +5%, void tomes unbuyable |

Targets (Hajar playtest gates):
- Mage boss TTK within **±15% of melee TTK** at same level/gear tier, weakness exploited. Outside that band → tune tome power first, staff power second, never cast time (feel).
- Mage deaths/attempts ≤ melee +1 median (cast-root risk offsets range).
- Fuel: a boss kill at region level consumes **60–140 tomes** gross (2.5–4.5 min fight). If >160, raise save chances; if <40, fuel is meaningless — lower them.
- Trash clear: mage AoE-less single-target projectile must not out-clear melee heavy; chain/shock and burn spread are the only multi-target, capped (§2).

### Status proc thresholds
Buildup 100 = proc, decay 8/s after 3s idle (same as melee buildup). Bosses: threshold ×3, proc duration ×0.5, freeze/blind on kings = slow/acc-down only (no hard CC on kings — weakness stagger stays king). Poison stacks on bosses cap ×3.

---

## 7. Controls & hotbar casting

Mobile-first, thumbstick + hold-attack skeleton unchanged:

- **Staff equipped → hold هجوم button = cast repeatedly** at cast_time interval. Hero moves at 45% speed while casting (cast-root-lite; dodge cancels cast, no tome burned if dodge before release point at 60% of cast time — skill expression, CoA/Elden telegraph-dodge-punish).
- **Aim:** soft-lock nearest enemy within range + 30° cone of facing/move direction (same targeting feel as current tome-lite 320px nearest). Projectile speed 520 px/s, radius 10, lifetime = range/speed. No manual aim stick (mobile fun first).
- **Hotbar slot 2 becomes the tome slot** (replaces tome-lite cast): tap = cycle loaded tome element among owned tomes (ash→ember→shadow→poison→heat→frost→lightning→void, only count>0); long-press = open tome picker panel (icon, count, power, match indicator vs equipped staff: «مطابق +٢٠٪» green / «مختلف» amber). Slot shows tome icon + count; count 0 = red pulse + hint. Keyboard: `3` cycles, `Shift+3` picker (existing KEY_3 path retargeted).
- **Auto-fallback:** loaded tome hits 0 mid-fight → auto-switch to next owned tome (ash first) with floater «نفد الكتاب — بدّلتَ إلى …»; if none owned → bonk mode + hint. Never a dead button press.
- **Heavy (ضربة الحديد, meter 100):** with staff = **elemental nova**: consumes **3 tomes** of loaded element, AoE radius 150 around hero (or at soft-lock target if >120px away — decide in playtest, default hero-centered panic button), damage = cast_damage ×2.2, guaranteed status proc on trash / +100 buildup on boss, knockback. If <3 tomes: nova still fires at ×(0.7 + 0.1×tomes) and burns what's left — meter never wasted.
- **Weapon swap (تبديل السلاح)** keeps working: melee↔staff swap is the hybrid build (status from staff, stagger from hammer). Swap cooldown 0.4s, cannot swap mid-cast.
- HUD: equipped staff icon + loaded tome icon/count beside weapon line (top-right panel); match state shown as small element-colored dot. Element color language matches region palette (ember #E86A2C, shadow #6A4A8C, poison #7FB069, heat #F2B544, frost #5E8CA8, lightning #F2E28A, void #14161D w/ violet rim, ash #8A8D93).

---

## 8. Magic skill & perks

- **XP:** per successful cast (hit only — no wall-farming): tome XP from §3 table, ×1.5 on kill, boss hit ×2. Spellbinding XP on craft (existing: ember bind 15, lightning 200 → rescale: yield-3 crafts = 15/25/35/50/70/100/140 by tier, void 180). Skill cap 60, curve unchanged. Target pace: Magic 60 in 18–25h pure-mage (same as Melee per balance-sim); hybrid splits naturally.
- **Perks** (choose 1 of 2 at Lv 5/15/30/45/60; respec at shrine, existing dinar cost). Existing two perks are kept and placed:

| Lv | Choice A | Choice B |
|---|---|---|
| 5 | جمر أعمق: ضرر سحر +10% *(existing)* | يد ثابتة: فرصة حفظ الكتاب +10% *(existing)* |
| 15 | لهب سريع: زمن الإلقاء −12% | صفحات كثيرة: صنع الكتب +1 لكل نسج |
| 30 | حالة عميقة: تراكم الحالة +40%، مدتها +25% | خطوة خفيفة: سرعة الحركة أثناء الإلقاء 45%→70% |
| 45 | انفجار العنصر: النوفا +35% ضرر ونصف قطر +30 | اقتصاد النسج: مواد نسج الكتب −1 (حد أدنى ١) |
| 60 | سيد العناصر: المطابقة +30% بدل +20%، وحفظ +10% | قلب الجذر: كل رابع إلقاء مجاني دائمًا (لا يستهلك) |

- قلب الجذر deterministic free-cast stacks with save roll (free cast doesn't roll). Cap rule §5 still applies to the roll portion.
- Spellbinding perks (existing نسج محكم/خيط رفيع) unchanged and stack with صفحات كثيرة/اقتصاد النسج — total craft yield cap +2, material floor 1.

---

## 9. Crafting & loot summary per region

| Region | Staff source | Tome fuel source | Teacher hint (NPC/shrine line, Mehdi writes final) |
|---|---|---|---|
| Hub/valley | Shop عصا الرماد; craft عصا الجمر | Shop كتاب الجمر 10d; bind ember/ash tomes | شُعَاع sells first staff+tomes; رَاسِف hints matching |
| Forest | Craft عصا الظلّ; نسّاج alt-drop | Bind كتاب الظلّ; عين الظلّ drops | Shrine lore: light blinds, shadow hides |
| Marsh | Craft عصا السمّ; الغوّاص echo | Bind كتاب السمّ; ضفدع/غاطس drops | بَرْبُور fishing-adjacent poison hint |
| Desert | Craft عصا الصهد; المارِد alt-drop | Bind كتاب الصهد; نافخ الصهد drops | سَلامة shade/heat hint doubles as staff hint |
| Heights | Craft عصا الصقيع; البنّاء echo | Bind كتاب الصقيع; نحّات الجليد drops | حَجَر foundry hint |
| Ruins | Craft عصا البرق; كاتب العهد alt-drop | Bind كتاب البرق (yield fix §3); شاهد الحبر drops | Archive lore pages |
| Throne/waste | Craft عصا الفراغ; عصا الجذر endgame | Bind كتاب الفراغ (never sold); همسة صغيرة drops | Tree/whisper flavor, no tutorial |

Crafting stations: staves at region shrines (Carving XP) except عصا الرماد (anywhere/anvil) and عصا الجمر (valley shrine); tomes via Spellbinding at shrines + hotbar quick-bind **only for ash/ember** (early-game convenience, existing lite behavior preserved for tier 1–2). Recipe unlock: seeing the region shrine once (soft, no quest gate).

---

## 10. Economy check (worked example, valley)

- New mage: عصا الرماد 120d + 20× كتاب الجمر 200d = 320d ≈ 1h valley income (350d/h) — same gear-up pace as lantern+tools (balance-sim: ~1.6h). شُعَاع starter bundle: staff + 10 tomes = 180d (teaches the build, one-time).
- Sustained: crafting ember tomes costs 2 warm ash (sell 8d) + 1 smoke thread (15d) per 3 = ~10d/tome material value vs 10d buy — **too flat**; fix at integration: ember bind yield 3→**5** (craft ≈6d/tome, 60% of buy) or thread drop rate up. Flagged for Hajar economy gate; do not ship flat.
- Late game: lightning tome buy 85d, craft ≈ 2 ink + scale per 3 ≈ 45–55d value; throne income 3000d/h, mage burn ~900 casts/h × ~50% bought-equivalent… players will craft; shop price is a ceiling, not the expected cost. Void tomes unbuyable = endgame fuel is earned, Rebirth scaling (XP ×1+0.5c) keeps pace.

---

## 11. Implementation plan (Amine, post-gate; modular `_st_` section)

1. **Data:** add 8 tomes + 9 staves to `ITEM_AR`; staves into `WEAPONS` with `type:"magic"`, `element`, `save_chance`, `cast_time`, `range`. New consts `TOMES`, `ELEMENTS` (mult table, colors, status ids). Keep all existing IDs.
2. **Save v7:** `ProgressionData.equipped_tome: String = "tome_ember"`, inventory defaults for new ids (0), migration defaults = old-save safe (existing pattern). Validate `equipped_tome` in `from_dict` (unknown → tome_ember; hardening rule from alpha-qa). No NarrativeData reads — progression only.
3. **Cast path:** replace `_vs_use_hotbar` idx 2 tome-lite with tome cycle/picker; hold-attack branch: if `weapon().type == "magic"` → `_st_cast()` (soft-lock, projectile spawn into existing `projectiles` array with element payload, save roll, XP on hit). Bonk fallback when total tomes = 0.
4. **Projectiles/status:** extend projectile dict with `element`, `buildup`, `from_staff`; enemy status dict gains element buildup/procs reusing melee buildup machinery (decay/proc timers). Boss path via `_vs_damage_boss` with element mult capped §2.
5. **Heavy nova:** `try_heavy()` branch for magic type (§7). Meter gain unchanged (+8 hit/+12 taken/+6 kill; cast hit = +6, nova kill = +6 each, cap per nova +18 — no meter farming via chain).
6. **UI:** tome slot icon/count/match dot, picker panel, staff/tome lines in inventory + قَطِير upgrade panel (staves upgradeable), shop additions (عصا الرماد, bundle, region tomes at region merchants/shrines), Arabic strings MSA, RTL lesson applied.
7. **Audio hooks:** per-element cast/hit/save-chime/nova (Nour, §12).
8. **Smoke tests (extend, failures=0):** staff equip + cast consumes tome; save roll forced (test hook like `force_hit` → `force_save`); match ×1.2 / mismatch ×0.9 math; soft level req ×0.6; bonk at 0 tomes; auto-fallback tome switch; nova burns 3 / partial burn; element mult vs mob and capped vs boss; save v7 migration + corrupt `equipped_tome`; Magic XP only on hit; perk effects (save %, cast time, free 4th cast).
9. **Gates:** Soufiane MyAndroid (cast feel, hotbar picker RTL, count readability, projectile visibility per element) → Hajar (TTK band §6, fuel burn 60–140/boss, economy §10, no soft-lock, melee build unaffected regression).

**Explicit non-goals v1:** dual-wield staff+shield, charged casts, spell combos, staff durability, tome quality tiers, PvP anything. Roadmap candidates only.

---

## 12. Assets needed (designers + Nour; palette-locked, existing naming)

Sprites (`game/assets/sprites/`, 32×32 icon + held overlay where applicable):
- 9 staff icons: `btv_wpn_staff_{ash,ember,shadow,poison,heat,frost,lightning,void,root}_v01`
- 6 new tome icons: `btv_item_tome_{ash,shadow,heat,frost,void}_v01` (+ refresh ember/poison/lightning to one set style)
- 8 projectile sprites (16×16, element-colored core+trail): `btv_vfx_proj_{element}_v01`
- 8 impact bursts + 7 status icons (burn/blind/poison/exhaust/chill/shock/erase): `btv_vfx_impact_{element}_v01`, `btv_ui_status_{status}_v01`
- Nova ring per element (reuse 1 ring, tinted by element color in code — 1 asset): `btv_vfx_nova_ring_v01`
- Save-page flutter (1, tinted): `btv_vfx_page_flutter_v01`
- Hero cast pose: reuse attack frames v1; dedicated cast frame set = polish backlog, not blocker.
- Shop/bundle icon: reuse staff+tome composite in UI, no new asset.

Audio (`game/assets/audio/`, synthesized, no samples):
- Cast whoosh ×4 pitch families (fire/shadow-poison/frost-lightning/void-ash) — 8 files if cheap: `sfx_cast_{element}.wav`
- Impact ×4 families, save chime `sfx_tome_saved.wav`, nova `sfx_nova_{element}.wav` (min. 4 families), empty-click `sfx_tome_empty.wav`, tome-cycle UI tick (reuse `ui_click`).

Docs: HANDOVER.md staff section + store description feature line («عصيّ عنصرية وكتب وقود») after Hajar PASS only.

---

## 13. Open decisions for CEO/Hajar (defaults chosen, override at gate)

1. Ember tome craft yield 3→5 (economy §10) — **default: yes**.
2. Lightning tome yield 1→3 (§3) — **default: yes** (current 1 is tome-lite pricing).
3. Nova centered on hero vs soft-lock target — **default: hero** (panic button).
4. `mat_heat_heart` alternate recipe — **default: add if fuel starvation in playtest**.
5. Starter bundle 180d at شُعَاع — **default: yes** (build discoverability).

*Original system design for Beyond the Veil. Reference: Curse of Aros magic-as-ammo feel only; no copied names, numbers, art, or text.*
