# B01 — Boss sheet: all 18 lairs

Research only (no code changed). Sources: `game/scripts/systems/state_data.gd`
(`BOSS_LAIR`, `RA/RB/RC_BOSS_DEFS`, `FR_WARDENS`, `BM_DEFS`, `P2_PETS`),
boss AI in `towns_dungeons_tower.gd` / `services_ui.gd` / `mobs_bosses.gd` /
`quests_replay.gd`, rewards in `economy_inventory.gd` + `lair_system.gd`,
lore lines in `game/data/narrative_data.json` (`boss_lines`, 18 entries).
Attack-by-attack damage/warning/avoid for shared patterns: `docs/attacks.md`.

**Common to all 18:** 3 phases (phase 2 ≤66% HP, phase 3 ≤33% HP); shield
blocks normal damage until broken by heavy/weakness (stagger = ×2 damage
taken, ×2.5 qabid exposed); a mechanism pattern (`BM_DEFS`) of exact-shape
ground zones every `cd` s (first at 3.5 s, acc 30, gap to stand in, every 3rd
pattern = 1.2 s stagger punish); NG+ adds an extra ring + predicted zone.
Echo rematch: lower HP (story bosses ~85%), higher level label, reduced loot.
Generic lair loot on defeat (`_lair_boss_loot`): signature item, 1–2 boss
hearts (signature upgrade currency), boss pet by pity roll. Story-boss
phase-up also restores shield (+40 RA / +75–100 RB / RC) and summons adds;
wardens/tower bosses summon nothing. "What's weak" = design gaps vs the B02+
bar (own idea, 2–3 behaviour-changing phases, ≥4 attacks incl. delayed,
watchable weakness, heat/quench use, own music/entrance, play-changing reward,
all classes) — heat/quench (K05) exists: perfect-dodge marks spent by iron strike break boss shields + stagger (Bridge Keeper V04; RA/RB/RC story bosses B02 2027-01-01).

---

## 1. حارس الجسر — Bridge Keeper (`bridge`, valley, Lv3, rank 1, no key)
- **Stats:** HP 1050 (echo 893), shield 60. Arena deck Rect2(1920,354,448,192).
- **Phases:** P1 sweep/slam; P2 +charge, +toll, adds (2 crawler); P3 +rain,
  +20% speed, cooldowns ×0.8, adds (2 crawler + dancer, cap 3). All anchors
  broken: +15% speed.
- **Attacks/warnings:** Sweep 12 (P1) / 16, 0.8 s fill-circle r100, hits ≤100,
  knockback 40. Slam 16/20 acc99, 0.9 s fill-circle r56 locked on hero pos.
  Charge 20, 0.9 s fill-lane, 260 px/s horizontal, wall hit = 2.0 s stagger.
  Toll 3×10 projectiles 200 px/s, 0.6 s sprite only. Rain P3 6×12 acc99, no
  ground marker. Mechanism رنين السلاسل: 3 of 4 horizontal lanes (560×74,
  one safe row), 1.0 s, dmg 12, CD 7.0 s.
- **Weakness:** 4 cold anchors (50 HP each) + 2 braziers (30 HP, breaking one
  within 64 px hurts hero 8, deals boss 18 guaranteed). Each anchor: 3.0 s
  stagger, shield 0.
- **Reward:** shard_bridge, 300 seals, 400 XP, wpn_crossing_hammer, armor
  recipe; lair: heart_bridge, pet_ash_pup (+10% seals, bite 4).
- **Lore:** «قف. كل عبور له ثمن.» / defeat «أخيرًا... سقط شيء.»
- **What's weak:** Best-telegraphed boss in the game (only fill-progress
  ground shapes) — the model for others. But toll/rain lack ground warning;
  V04: competent bot 50.7 s, 1 try, 0 potions (new-player 2-4 min is learning time; do not raise HP) vs
  2–4 min target); phases add attacks but behaviour otherwise identical.

## 2. نسّاج الظلّ — Nassaj al-Zill (`nassaj`, forest, Lv10, key_lair_forest)
- **Stats:** HP 1600 (echo 1360), shield 100, dmg 20, acc 20, def 10.
- **Phases:** P2 adds 2×ayn_alzill, shield +40; P3 +nasij_saghir add, rain,
  +25% speed, **lights-out hunt**: only tracks a moving hero outside light —
  stand still or in light and it cannot find you.
- **Attacks/warnings:** Sweep 20 + poison 4 s, 0.6 s sprite, hits ≤115.
  Fan 5×16 poison, 0.65 s sprite. Rain P3 7×14 poison acc99, no marker.
  Mechanism انكماش الظلّ: ring of 8 circles r78 around hero at 150 px, 1.1 s,
  dmg 18, CD 8.0 s — escape through centre/light.
- **Weakness:** Light 4 braziers → blinded, 4.0 s stagger, shield 0.
- **Reward:** shard_darkness, 450 seals, 1200 XP, armor_shadow_cloak, bow
  recipe; signature wpn_darkwood_bow, heart_nassaj, pet_shadow_owl (ambush
  warn, mark 5). Echo: 200 seals, silk, 10% helm_veil.
- **Lore:** «أرى كل ما يختبئ. إلا أنت... لماذا؟» / «النور... كان يختبئ مني.»
- **What's weak:** P3 sound-hunt is a real behaviour change — good. But only
  B02 (2027-01-01): 4th direct attack added — delayed thread snare (1.1 s
  locked circle, slow+poison, 1.2 s punish opening), phase 2+. Signature
  bow is now truly ranged (K07: range 340, arrows, lock aim).

## 3. الغوّاص — al-Ghawwas (`ghawwas`, marsh, Lv18, rank 2, key_lair_marsh)
- **Stats:** HP 2400 (echo 2040), shield 120, dmg 26, acc 21, def 12.
- **Phases:** P2 whirlpool pull 42 px/s (<260 px, no warning), adds
  2×ghatis_saghir; P3 +sayyad_alqasab, rain, +25% speed.
- **Attacks/warnings:** Sweep 26, 0.6 s, ≤115. Fan 5×22, 0.65 s. **Dive 30:
  0.9 s warning then teleports to hero+60 px — position cannot avoid it.**
  Rain P3 7×20 acc99, no marker. Mechanism حلقات المدّ: 3 expanding rings
  (r110/205/300, 9 of 10 circles r52 each, rotating gap), 0.8/1.25/1.7 s,
  dmg 20, CD 7.5 s.
- **Weakness:** Ring copper bell → 2.0 s stagger; bait pools (fish or 20
  seals) draw it up exposed.
- **Reward:** shard_marsh, 700 seals, 2200 XP, wpn_diver_spear, armor recipe;
  heart_ghawwas, pet_copper_crab (+10% gather, bite 5). Echo 10% diver mask.
- **Lore:** «كل ما يغرق لي. وأنت... ستغرق.» / «كل ما غرق... يطفو أخيرًا.»
- **What's weak:** Dive fixed B02 (2027-01-01): target locked at telegraph start with ground decal, dodgeable; pull has no
  onset cue; otherwise same template as nassaj with different numbers.

## 4. المارِد — al-Marid (`marid`, desert, Lv28, rank 2, key_lair_desert)
- **Stats:** HP 3800 (echo 3230), shield 150, dmg 34, acc 24, def 30.
- **Phases:** P2 thirst-drain channel (+7 thirst/s if hero outside shade
  <340 px, silent), adds 2×sand_crawler; P3 +shade_thief, rain, +25% speed.
  Shield does **not** reform on phase-up if hero stands in shade.
- **Attacks/warnings:** Sweep 34, 0.6 s, ≤125. Fan 5×28, 0.65 s. Rain P3
  8×26 acc99, no marker. Mechanism سراب الحرارة: alternating vertical heat
  lanes (70×520, 2–3 of 5), 1.0 s, dmg 24, CD 7.0 s — shade/well is refuge.
- **Weakness:** Pour flask water into dry well → 4.0 s stagger, shield 0,
  thirst reset. Standing in shade blocks shield reform.
- **Reward:** shard_desert, 1200 seals, 4000 XP, wpn_mirage_spear, armor
  recipe; signature in lair table is wpn_shadow_dagger (mismatch: first-kill
  grants mirage spear), heart_marid, pet_sahd_falcon (+5% speed, ranged 6).
- **Lore:** «أنت عطشان. أعرف رائحة العطش.» / «ماء... أخيرًا، ماء.»
- **What's weak:** Thirst/shade/well is a genuine arena idea. No unique
  direct attack (no slam/dive equivalent); signature-item mismatch above.

## 5. البنّاء — al-Banna (`banna`, heights, Lv38, rank 3, key_lair_heights)
- **Stats:** HP 4800 (echo 4080), shield 200, dmg 42, acc 26, def 38.
- **Phases:** P2 adds 2×foundry_guard, shield +100; P3 +frost_wolf, rain,
  +25% speed.
- **Attacks/warnings:** Sweep 42, 0.6 s, ≤125. Fan 5×36, 0.65 s. **Slam 50,
  0.8 s + floater, ≤140 px, then hands stuck 3.0 s (×2 damage punish)** —
  the clearest delayed-attack/opening in the story bosses. Rain P3 8×34
  acc99. Mechanism سندانات ساقطة: checkerboard 8 of 16 circles r58, 1.1 s,
  dmg 28, CD 8.0 s.
- **Weakness:** The slam itself — bait it, dodge, break the stuck hands.
- **Reward:** shard_heights, 1800 seals, 6000 XP, wpn_builder_hammer, armor
  recipe; heart_banna, pet_frost_pup (bite 9). Echo 10% helm_builder.
- **Lore:** «انظر ما بنيت بيدين تحترقان.» / «الحديد... يبقى بعدي.»
- **What's weak:** Slam opening is good; rest is template. Ice/vent arena
  hazards exist in region but boss does not use them.

## 6. كاتب العهد — al-Katib (`katib`, ruins, Lv48, rank 4, key_lair_ruins)
- **Stats:** HP 4200 (echo 3570), shield 160, dmg 34, acc 40, def 30.
- **Phases:** P2 summon on 16 s CD in AI + phase adds 2×shahid_alhibr;
  P3 +kalb_alahd, rain, +25% speed, ruins lightning storm speeds up (9→6 s).
  **Channel cycle:** every ~25 s teleports to a living desk, writes 4.0 s
  with shield 0; finishing restores +80 shield.
- **Attacks/warnings:** Sweep 34, 0.65 s, ≤135. Fan 5×26, 0.7 s. Rain P3
  9×24 lightning acc99. Mechanism سطور العقد: rotating cross of circles r44
  (7+7, second arm delayed 1.25 s vs 1.0 s), dmg 26, CD 7.5 s.
- **Weakness:** Interrupt channel / break desks (desk break: 3.5 s stagger,
  shield 0); lightning rods in arena.
- **Reward:** shard_covenant, 1800 seals, 8000 XP, wpn_storm_pen;
  heart_katib, pet_ink_wisp (+5% XP, mark 6). Echo 10% helm_katib.
- **Lore:** «وقّع، أو ارحل. لا ثالث لهما.» / «العقد... اكتمل.»
- **What's weak:** Channel is a real watchable weakness. Teleport to desk is
  instant/unwarned (not damaging, but reads as a glitch); template attacks.

## 7. الملك السابع — Seventh King (`seventh`, throne, Lv55, rank 4, any-3-shards gate)
- **Stats:** HP 6500 (echo 5525), shield 240, dmg 42, acc 46, def 34.
- **Phases:** P2 summons (AI 16 s + adds 2×zill_al_arsh); P3 +hamsa_saghira,
  rain, +25% speed. Void rifts fall in throne region throughout.
- **Attacks/warnings:** Sweep 42 + **empties iron meter**, 0.65 s, ≤135.
  Fan 5×34, 0.7 s. Rain P3 9×32 void acc99. Mechanism مرسوم العرش: ring of
  11 circles r56 at 190 px (1.1 s) + delayed circle r70 on hero (1.4 s),
  dmg 32, CD 8.5 s.
- **Weakness:** Break cold seats around throne; 2 broken → 4.0 s stagger,
  shield 0.
- **Reward:** No shard; 3000 seals, 12000 XP, crown_void, seal-nail recipe,
  3×mat_root_heart; heart_seventh, pet_throne_hound (+15 max HP, taunt 8).
- **Lore:** «أنت... يدي التي سرقتُها.» / «الهمس... كان أعلى مني.»
- **What's weak:** Meter-steal sweep is a nice identity touch but only one
  such twist; final boss is template + bigger numbers, no arena transformation
  or delayed combo; seat weakness is same "break 2–4 props" as bridge/katib.

## 8. قلب الجذر — Rootheart (`rootheart`, waste, Lv60, rank 5, post-ending gate)
- **Stats:** HP 4200 (echo 3570), shield 200, dmg 44, acc 48, def 32, speed 48.
- **Phases:** P2 summons + adds 2×ramad_mashi; P3 +jidhr_jai, rain, +25% speed.
- **Attacks/warnings:** Sweep 44, 0.65 s, ≤135. Fan 5×36, 0.7 s. Rain P3
  9×34 acc99. Mechanism ممرات الجذور: 4 horizontal lanes (560×54) staggered
  0.7/1.05/1.4/1.75 s, dmg 30, CD 8.0 s — first lane is the fastest warning
  of any mechanism.
- **Weakness:** Light root braziers (timed, they go out) to expose/stagger.
- **Reward:** No shard; 3000 seals, 12000 XP; signature wpn_heartroot_maul,
  heart_rootheart, pet_root_sprout (regen, root 6).
- **Lore:** «اقترب. الجذور جائعة.» / «النار... في قلبي...»
- **What's weak:** Slowest boss, same template; braziers repeat nassaj;
  gated behind refusing the fruit, so many players may never see it.

## 9–16. The 8 wardens (shared AI, `_fr_warden_physics` + `_p17_warden_signature`)
Shared: sweep (0.6 s, ≤135, knockback 46), **instant** 3-projectile volley
(dmg−6, CD 4.5/3.2 s), mechanism pattern, and a **signature once per phase**
(zones 0.95–1.35 s, dmg = BM dmg +4/phase). Weakness: 3 themed objects;
lighting/using all 3 exposes boss (×2, popup). No summons, no rain; phase 3
= +25% speed + faster volley only. Reward: seals/XP below + signature loot +
heart + pet (pity). What's weak (all): identical AI skeleton — identity is
only signature + mechanism + weakness objects; volley has no warning;
signature fires once per phase then never again, so long phases lose their
best attack.

### 9. حارس السديم — Nebula Warden (`nebula`, Lv35) HP 3120, shield 180, dmg 36
- Mechanism سقوط النجوم: 7 circles r60 sequential 0.6+0.22i s, dmg 26, CD 7.5.
- Signature قفزة المرآة: mirror-blink to hero's other side + star cross lanes
  on hero (520×68 at 1.0 s, 68×440 at 1.2 s), dmg 26+4/phase.
- Weakness: light 3 mirror braziers. Reward: 1600 seals, 6500 XP,
  armor_nebula_cloak, heart_nebula, pet_lantern_moth (lantern+, glow 5).
- Lore: «النجوم تراك. وأنا أراها قبلك.» Weak: blink + cross is strong;
  volley poison is its only other identity.

### 10. أمير الملح — Salt Prince (`salt`, Lv40) HP 4080, shield 200, dmg 40
- Mechanism أشواك القشرة: salt-spike grid 5×3 r54, alternating safe row,
  1.0 s, dmg 28, CD 7.5.
- Signature انفجار القشرة: **instant** 12-projectile radial (dmg−6) + r150
  zone 1.05 s.
- Weakness: wet 3 salt pans. Reward: 1900 seals, 7500 XP, wpn_salt_sword,
  heart_salt, pet_salt_gecko (thirst resist, soften 6).
- Lore: «هذه الأرض ملحي. لا تعبرها جافًّا.» Weak: radial volley unwarned.

### 11. سيّدة القصب — Reed Lady (`reed`, Lv44) HP 3600, shield 190, dmg 38
- Mechanism موجة القصب: 4 of 5 vertical flood lanes staggered 0.8+0.25i s,
  dmg 26, CD 7.0.
- Signature فيضان الأحواض: flood lane from each bait pool (84 wide, 1.0 s)
  + r76 circle on hero 1.25 s.
- Weakness: bait 3 pools so she surfaces exposed. Reward: 1800 seals,
  7000 XP, wpn_reed_spear, heart_reed, pet_reed_heron (fishing+, ranged 8).
- Lore: «القصب يهمس باسمك. الماء ينتظر.» Weak: repeats ghawwas bait idea.

### 12. حدّاد القمم — Anvil Smith (`anvil`, Lv45) HP 4200, shield 220, dmg 44
- Mechanism مطارق المسبك: cross lanes on hero (1.0/1.3 s) + 5 diagonal
  circles r48 at 1.55 s, dmg 30, CD 8.0.
- Signature قفزة السندان: r112 slam zone on hero 1.05 s, dmg+6; boss
  teleports beside the mark.
- Weakness: let hand stick in anvil ice, break joints. Reward: 2200 seals,
  9000 XP, wpn_anvil_hammer, heart_anvil, pet_ember_fox (forge+, burn 7).
- Lore: «يدي على السندان. ويدك... ستتعلّم.» Weak: repeats banna stuck-hand;
  teleport beside mark can body-block the escape route.

### 13. كاتب الآبار — Canyon Scribe (`canyon`, Lv48) HP 3800, shield 210, dmg 42
- Mechanism صدى الآبار: blasts r74 where hero stood (past-position history,
  0.9 s) + on hero 1.2 s, dmg 28, CD 6.5 (fastest) — never stop moving.
- Signature صدى الحبر: r72 zone at each desk/well 0.95 s + **instant**
  projectile from each (dmg−5).
- Weakness: interrupt writing, break 3 desks. Reward: 2100 seals, 8500 XP,
  wpn_well_quill, heart_canyon, pet_well_toad (extra flask, soak 6).
- Lore: «كل بئرٍ عقد. وكل عقدٍ عطش.» Weak: repeats katib desks; instant
  desk projectiles unwarned. Past-position mechanism is genuinely original.

### 14. حارس الشرفة — Balcony Warden (`balcony`, Lv55) HP 4600, shield 240, dmg 46
- Mechanism ريح الشرفة: 8 random circles r56 on/around hero 1.0 s + constant
  wind push 34 px/s (direction flips per pattern, popup), dmg 30, CD 7.5.
- Signature سقوط المقاعد: r86 zone at each seat 1.0 s + r82 on hero 1.2 s +
  **instant 72 px push** (direction by phase parity).
- Weakness: break 3 cold seats. Reward: 2400 seals, 10000 XP, armor_balcony
  (blocks one hit), heart_balcony, pet_veil_cat (dodge+, trip 7).
- Lore: «من هنا أرى العرش. أنت لا ترى إلا السقوط.» Weak: repeats seventh
  seats; instant push into zones is the unfair part.

### 15. قاضي المدّ — Tide Judge (`drowned`, Lv56) HP 4400, shield 230, dmg 45
- Mechanism حكم المدّ: 3 contracting rings (r300/215/130, gap each),
  0.7/1.2/1.7 s, dmg 30, CD 7.5.
- Signature قضبان البرق: full-arena cross lanes on hero (1.0/1.22 s) + r64
  zone at each lightning rod 1.35 s.
- Weakness: activate 3 lightning rods so tide shocks him. Reward: 2300
  seals, 9500 XP, wpn_tide_hammer, heart_drowned, pet_storm_eel
  (shield-break, chain 8).
- Lore: «حكمي صدر. المدّ ينفّذه.» Weak: cross+rods is good; still shared AI.

### 16. جذر البوار — Waste-Deep Root (`waste_deep`, Lv60, rank 5) HP 5200, shield 260, dmg 50
- Mechanism قبضة الجذور: r82 on hero 0.9 s + r82 at hero+facing×130 1.15 s
  (predicts movement) + 4 r64 around boss 1.3 s, dmg 34 (highest), CD 7.0.
- Signature قبضة الجذور: same grasp wider (r88/r88, facing×145) + 4 r62.
- Weakness: light 3 root braziers to expose heart. Reward: 2800 seals,
  12000 XP, wpn_ruinroot_scythe (lair) / mat_root_small_heart (warden loot
  table), heart_waste_deep, pet_ash_beetle (ash yield, roll 9).
- Lore: «نزلتَ عميقًا. الجذور أعمق.» Weak: signature ≈ mechanism (same attack
  twice); repeats rootheart braziers; highest stats but no new behaviour.

## 17. الملك المتكبّر — Proud King (`proud`, Veil Tower floor 6, Lv58, rank 5)
- **Stats:** HP 2600, shield 100, dmg 34, def 14 (acc 26 sweep / volley).
- **Phases:** P2 +volley; P3 faster (speed 55+12×phase). No summons/rain.
- **Attacks/warnings:** Sweep 34, 0.6 s, ≤130. Volley 3×24 **instant**,
  300 px/s, CD 3.0 s. Mechanism شظايا المرآة: 6 circles r62 around hero
  sequential 0.7+0.18i s, dmg 26, CD 7.5.
- **Weakness:** Stand still in light circle 2.0 s → blinded, 4.0 s stagger,
  shield 0 (×2). Lair table says "break true mirror shards" — code uses
  stillness-in-light; shards are floor-4 stones, not this fight.
- **Reward:** Tower floor 6 reward (600 seals × modifier, silent smith
  appears); lair: wpn_mirror_kingslayer, heart_proud, pet_mirror_wisp
  (crit+, copy 8).
- **Lore:** «اقتل خدمي أولًا إن شئت. أنا آخر ما ترى.» / «آخر ما رأيتُه... كان نفسي.»
- **What's weak:** Stillness weakness is the most original in the game, but
  fight is otherwise sweep+instant volley; HP low for Lv58 label; weakness
  text in lair table does not match code.

## 18. قابض الرماد — Ash Grasper (`qabid`, Veil Tower floor 9, Lv60, rank 5)
- **Stats:** HP 4200, shield 140, dmg 42, def 18. HP scales +60%/rebirth cycle.
- **Phases:** P2 +volley; channel cycle every 16 s in all phases.
- **Attacks/warnings:** Sweep 42, 0.6 s, ≤130. Volley 3×29 **instant** CD
  3.0 s. **Channel: 7.0 s, braziers reset, popup warning; if it completes,
  arena-wide 84 dmg acc30, no range check.** Vacuum pull 26 px/s always.
  Mechanism دوّامة الرماد: 9 random circles r58 around hero, 1.0–1.6 s,
  dmg 30, CD 8.0.
- **Weakness:** Light all 3 braziers during channel → exposed 4.0 s, shield
  0, ×2.5 damage.
- **Reward:** Tower clear: 5000 seals first (4250 repeat, +1000 if <25 min),
  wpn_staff_tower, title صاعد البرج, void lantern; lair: wpn_ashgrip_greatsword,
  heart_qabid, pet_cinder_imp (ember dmg+, burn 9).
- **Lore:** «كل رمادٍ يعود إلى يدي.» / «قبضتي... فرغت.»
- **What's weak:** Channel-or-84 is a real timer mechanic, but 84 arena-wide
  with no positional answer is a hard DPS/objective check; vacuum + random
  rain zones stack movement denial; instant volley again.

---

## Cross-boss gaps (for B02+ planning)

1. **One skeleton, 18 skins.** Story bosses = sweep/fan/(special)/rain;
   wardens = sweep/instant volley/signature-once-per-phase; tower = sweep/
   instant volley. Mechanism zones carry most of the identity. Only nassaj
   P3, katib channel, qabid channel, proud stillness change *behaviour*.
2. **Phase = +shield +adds +speed**, not new behaviour (except above).
   Warden signature once-per-phase means phases 2–3 briefly spike then revert.
3. **Warnings:** only bridge has ground fill-progress; rain and warden/tower
   volleys have none; ghawwas dive cannot be out-positioned (attacks.md).
4. **Weakness repetition:** break props (bridge anchors, katib/canyon desks,
   seventh/balcony seats), light braziers (nassaj, rootheart, nebula,
   waste_deep, qabid), bait pools (ghawwas, reed), stuck hand (banna, anvil).
5. **Reward identity:** signature weapons are stat sticks today (bow not
   ranged, K07); pets are the most play-changing rewards. Marid signature
   mismatch (lair table dagger vs granted mirage spear); waste_deep loot
   mismatch (scythe vs root heart material); proud weakness text mismatch.
6. **No heat/quench interaction** (K05 not built), no per-boss music verified
   in code beyond region/boss intro stingers, entrance = splash + intro line.
7. **Balance unverified on device:** first boss bot-killed in 54 s; no boss
   has a recorded human clear time vs the 2–4 min target (V04/B02 gate).

## B01 verification (2027-01-01)
Re-checked against code after K05/K07/V04/B02: 18 lairs present (7 story +
rootheart + 8 wardens + 2 tower). Stale claims corrected above (quench, bow,
ghawwas dive, bridge bot time). Still open per B02 bar: marid/banna/katib/
seventh delayed attacks + own-music/entrance per boss (shared boss loop +
regional intro/defeat stings only), warden distinctness, device timing.
