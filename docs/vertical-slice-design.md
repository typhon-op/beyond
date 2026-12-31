# Vertical Slice Design v1 — Beyond the Veil (ما وراء الحِجاب)
Hamza+Walid (balance) + Mehdi+Dina (writing). Scope: عَتَبَة الرَّماد complete hub + وادي الجَمْر complete + boss حارس الجسر. Template for all 7 kingdoms.
Rules: zero story gates; ProgressionData never reads NarrativeData; story follows player; boss fun bar = Nydrax-like (multi-phase, movement, telegraphs, adds, punish windows, no HP sponge); every boss has discoverable/exploitable weakness; Arabic فصحى مبسّطة وسلسة. All numbers constants for Amine. Builds on cycle1-design.md (hero/combat/meter/weapons/monsters/nodes/XP v0 unchanged unless stated).

---
## 1. BOSS: حارس الجسر (Bridge Keeper) — وادي الجَمْر, Lv10
Promise/trap: bridge never falls, fire never dies; he cannot leave the bridge, even to die.
Intro «قف. كل عبور له ثمن.» Death «أخيرًا... سقط شيء.» (narrative_data.json boss_bridge_keeper)

### 1.1 Arena
- Bridge over ember chasm at valley far end: deck 14×6 tiles (448×192px), stone rails N/S (collision), open ends E (entry) / W (exit, sealed by ember wall during fight, opens on victory — exit is reward, not gate: player may retreat E anytime, boss resets).
- 4 chain anchors: 2 per rail (NW, NE, SW, SE), each a targetable prop HP 60, Defence 4. Visual: cold-iron chains from anchors to boss back. This is the weakness (§1.5).
- 2 ember burn patches on deck (4 dmg/s, cycle1 rule), positions shift per phase (telegraphed 1.0s glow before ignite).
- 2 braziers mid-deck: destructible HP 30; destroying = ember burst radius 64px, 18 dmg to boss+adds, 8 to hero if inside (telegraphed fuse 0.5s). Optional tool, respawn each attempt.
- Trigger: hero crosses deck x>25% → intro line, ember wall seals W end, boss HP bar top-center Arabic name. Retreat E past trigger −2 tiles for 5s = reset (full HP, chains restored, adds despawn).

### 1.2 Stats
| Stat | Value |
|---|---|
| HP | 650 (phases at 100–66 / 66–33 / 33–0%) |
| Elemental shield | 80, re-forms +40 at each phase change (meter heavy strips; teaches meter at boss scale) |
| Defence / Evasion / Accuracy | 8 / 8 / 16 |
| Speed | 60 px/s walk; charge 260 px/s |
| Melee XP | 400 (first kill); echo 250 |
| Recommended | Melee Lv6–8, cold sword, 3 potions. Solo-fair at Lv5 with weakness exploit; brute-force possible Lv9+ (weakness optional, never gate) |
TTK check: sword hit ≈ (11+15×0.6)=20 raw → vs Def8 ≈17; ~38 hits + bleed bursts + weakness windows ≈ 3.5–5 min fight. No HP sponge: damage comes from windows, not grind.

### 1.3 Attacks (all telegraphed ≥0.5s, dodgeable, no contact damage)
| Attack | Phase | Telegraph | Effect | Cooldown |
|---|---|---|---|---|
| Toll Sweep | 1+ | raises chain-arm 0.6s, arc decal 140°, r=72px | 16 dmg in arc, knockback 40px | 2.4s |
| Chain Slam | 1+ | target circle r=56px at hero pos, 0.7s | 22 dmg AoE, leaves burn patch 4s | 5s |
| Ember Toll (projectiles) | 2+ | bell toll SFX + cheeks glow 0.6s | 3 projectiles fan, 200px/s, 12 dmg each | 6s |
| Bridge Charge | 2+ | scrapes foot, line decal full deck width 0.8s | charges E–W 260px/s, 24 dmg, hits rail = self-stagger 2.0s punish window | 9s |
| Summon Toll-Keepers | 2+ | raises both arms 1.0s (interruptible by heavy) | spawns adds §1.4 | at 66% & 33% + every 45s P3 |
| Ember Rain | 3 | 6 target circles r=48px staggered 0.4s apart | 14 dmg each, burn patch 3s | 11s |
| Enrage (P3 <33%) | 3 | roar, chains glow | +20% speed, cooldowns ×0.8, sweep becomes double-sweep | — |
AI loop: walk to 90px → pick attack by range/cooldown (sweep if <80px, slam/projectiles if >140px, charge if hero aligned horizontally ±24px) → recovery 0.8s punish window after every attack. Never two undodgeable overlaps: attack lockout while telegraph active.

### 1.4 Adds
- P2 at 66%: 2× جمرة زاحفة (cycle1 stats, HP30). P3 at 33%: 2× جمرة زاحفة + 1× راقص الدخان (HP48). Cap alive adds 3. Adds drop nothing in arena (no farm), give meter on kill (+6) — intended meter fuel.
- Boss takes +25% damage while adds alive? NO — opposite: killing adds is optional; meter farming is the reward.

### 1.5 WEAKNESS — the chains (discover & exploit)
- Lore logic: promise binds him to bridge; chains are the binding made visible. He cannot leave; chains hold him, and hold the bridge.
- Discovery (any, none mandatory): (a) قَطِير hint line §5.1; (b) item lore on سلسلة باردة drop from valley monsters (10% from نافخ الجمر): «سلسلة لا تحرق اليد. من يقيّد ملكًا يقيّد نفسه أولًا.»; (c) observation: chains glow/flash when boss charges and when shield re-forms; anchor props have HP bars when hit.
- Exploit: destroy an anchor (HP60, normal weapons; heavy strike = instant break + consumes meter) → boss yanked toward that side, **staggered 3.0s, takes ×2 damage, shield stripped**; chain count −1. Each anchor once per attempt. 4 anchors = 4 windows. Destroying all 4: boss unbound P3 variant — faster (+15% speed) but Defence 8→2 permanently, line «لا... الجسر...» — risk/reward finish.
- Balance: window ≈ 5 sword hits ×2 ≈ 170 dmg; two windows + normal play ≈ kill at Lv6. Hajar verifies: discoverable without guide, optional at Lv9 brute force.

### 1.6 Loot / shard / echo
- First kill: **شظية الجسر** `shard_bridge` (1 of 6; any 3 unlock عرش الحِجاب), 300 dinars, سلاح: مطرقة العبور `wpn_crossing_hammer` (Blunt, dmg 15, Acc+3, stun buildup 35/hit, +10% dmg vs shielded), recipe unlock: درع رماد الجسر (Def+6, fire resist 20%), Melee XP 400. Duplicate protection: shard/weapon/recipe once only.
- **Echo respawn «صدى الملك»**: after first kill, boss returns as echo when hero rests at Flame Shrine or 10 min real time; HP 550, same moveset, no shard; loot: 120 dinars, حديد الجمر `mat_ember_iron` ×2–3 (قَطِير upgrade mat), 10% خوذة حارس الجسر (Def+4, Acc+2; duplicate → 150 dinars auto-convert), XP 250. Echo nameplate «صدى حارس الجسر», translucent blue-grey tint. Lore-safe grind.
- Death in arena: respawn hub flame, ash-pile dinars at bridge entry (not on deck), boss resets.

---
## 2. HUB SYSTEMS — عَتَبَة الرَّماد
All usable minute one, no NPC talk required. Stations never gated.

### 2.1 Bank chest `bank_chest`
- By blue flame. 60 slots, stack 99. Deposit/withdraw tap; «إيداع المواد» one-tap deposits all materials. Dinars not banked (ash-pile risk stays). Save: ProgressionData.bank[]. Expand +30 slots for 500 dinars (once, VS).

### 2.2 Board of Whispers `board_whispers` (لوح الهمس)
- By رَاسِف. 3 tasks shown, refresh on rest at shrine or all complete. Radiant templates VS (valley only; region flag scales later):
  1. Hunt: kill N (5–10) of monster type → dinars 40–90 + XP = monster XP×N×0.5
  2. Gather: deliver N (4–8) ore/wood/ash → dinars 30–70 (items consumed on turn-in at board)
  3. Elite: kill tougher variant (HP×1.8, dmg×1.3, name «همس» prefix, ember aura) → حديد الجمر ×1 + 100 dinars
- Accept max 3; no fail state; abandon free. Rewards claim at board. Handwriting/lore flavor line rotates (Mehdi §5.4). ProgressionData.board[].

### 2.3 Flame Shrine `flame_shrine` (مقام اللهب) — hub blue flame = first shrine
- Rest: full HP, potions refill charges (§3.4), respawn echoes/adds reset, board refresh, autosave. Fast travel between lit shrines (VS: hub + valley-end shrine before bridge; light by touch, permanent).
- Respec perks at shrine: cost 50×total perk points dinars, confirm dialog Arabic. Level/XP never lost.
- Death respawn = last rested shrine.

### 2.4 Merchant شُعَاع `npc_shuaa`
- Hub stall (wanders later regions in Production; VS hub only, present always).
- Sells: جرعة شفاء 25d, فانوس نحاسي 150d (light radius, VS cosmetic+valley dark corners), معول حديدي 200d (mining strike 1.2→0.9s), فأس حديدي 200d (chop 1.0→0.75s), خريطة الوادي 100d (minimap valley reveal), مفتاح صدئ 75d (optional loot caches).
- Buys materials at 40% sell value: ore 6d, wood 4d, warm ash 8d, smoke thread 15d, ember iron 60d (buy-back 150d). Weapons/armor buy 30% base. Never buys shard/quest items. Prices fixed VS (no haggling minigame).
- Duplicate sword dismantle at anvil: 2 ore back (Hajar fix retained).

### 2.5 قَطِير upgrades `npc_qatir` (anvil service, guaranteed, no gambling)
- Weapon/armor upgrade tiers +1..+5 at anvil; requires Smithing Lv = tier+1 and mats; guaranteed success:
  +1: 2 ore + 20d, +8% dmg/Def | +2: 3 ore + 1 ember iron + 40d, +16% | +3: 4 ore + 2 ember iron + 80d, +25% | +4: 2 ember iron + 1 smoke thread×3 + 150d, +35% | +5: 4 ember iron + 300d, +50% + ember trail VFX.
- Smelting (VS unlock of cycle1 shortcut): 2 ore → سبيكة حديد بارد `mat_cold_iron_bar` at furnace, Smithing XP 8, 3s. New recipes use bars: درع رماد الجسر = 4 bars + 4 warm ash; رمح خشب الرماد craftable 1 bar + 2 wood (spear acquisition fixed).
- Repair: none (no durability — mobile fun first).

### 2.6 بَرْبُور fishing `npc_barbour` + dead pool
- Pool by hub. Rod: قصبة بسيطة starter from بَرْبُور stall (free pickup, no talk gate); قصبة نحاسية 250d شُعَاع (bite 30% faster, rare +5%).
- Loop: cast → wait 3–8s → «!» prompt 0.8s window tap → catch. Fishing XP 12/catch, rare 30.
- Table VS: سمكة رماد `fish_ash` 60% (cook: +30 HP food), سمكة دخان `fish_smoke` 25% (cook: fire resist 15% 3min), سمكة الذكرى `fish_memory` 5% (lore item, sell 200d or give بَرْبُور → lore line + 300d), خردة نحاسية 10% (sell 20d).
- Cooking at flame: 2s, Cooking XP 15. Food hotbar §3.4. Rare fish carry description lore (Mehdi §6).

---
## 3. SKILLS v1 (Hamza+Walid lock)
### 3.1 List (9) — learn by doing, independent levels, combat level = Melee+Magic
| Skill | AR | VS status | Cap |
|---|---|---|---|
| Melee | القتال | full | 60 |
| Magic | السحر | tomes VS-lite: نار tome from شُعَاع 10d/cast ammo, staff craftable; full trees Production | 60 |
| Mining | التعدين | full | 60 |
| Woodcutting | قطع الخشب | full | 60 |
| Fishing | الصيد | full (§2.6) | 60 |
| Smithing | الحدادة | full (§2.5) | 60 |
| Carving | النحت | VS: carve wood → handles/arrows, XP; gear Production | 60 |
| Cooking | الطبخ | full (§2.6) | 60 |
| Spellbinding | نسج التعاويذ | VS: bind tomes (2 ash+1 smoke thread → 3 tomes); robes Production | 60 |
Cap 60 all (CoA-softened; Production may raise to 99 with new tiers). Tier unlocks every 5–10 lvls (tools/gear/recipes), never region gates.

### 3.2 XP curve (shared, extends cycle1)
`xp_to_next(l) = 40 + (l-1)*35 + (l-1)^2*5` to Lv20; from 21: `×1.12^(l-20)` multiplier on increment (soft exponential, solo-finishable). Cumulative checkpoints: Lv10 2,640; Lv20 ≈10,900; Lv30 ≈31,000; Lv60 ≈210,000. VS pacing: Melee Lv8 + 2 skills Lv5 in ~2–3h; boss-ready Lv6 in ~60–90min focused.

### 3.3 Perks (Skyrim-lite)
- 1 perk point per skill level-up in that skill (points are per-skill). Choose 1 of 2 at Lv5/10/15... (VS implement Lv5+10 nodes, 2 choices each, all 9 skills = 36 perks; respec shrine §2.3). No dead perks, no mandatory.
Examples (full table = balance_v1 resource): Melee5: «يد ثقيلة» +10% blunt stun / «جرح عميق» bleed burst +25%. Mining5: «عين الصخر» rich node +1 ore / «ضربة سريعة» strike −20% time. Fishing5: «صبر الماء» rare +5% / «يد خفيفة» bite window +0.4s. Smithing5: «اقتصاد» 20% mat refund chance / «حافة حادة» crafted +1 dmg.
- Stats: Accuracy/Strength +1 per Melee lvl (cycle1); Magic lvl +1 Magic Power (tome dmg = 8 + power×0.8); Defence gear-only.

### 3.4 Hotbar / consumables
- 4 slots: potion (heal 40, charges 3, refill shrine 10d/charge or buy جرعة 25d), food, tome, lantern toggle. Tap use, 1.0s shared cooldown, usable moving, not during dodge/heavy wind-up.

---
## 4. ECONOMY CHECK (Walid)
Income/h valley: monsters ~120d + board ~150d + materials sell ~80d ≈ 350d/h. Sinks: potions, tools (400d), lantern/map (250d), upgrades (to +3 ≈ 140d+ember iron), respec, bank expand. First hour: sword + 3 potions affordable; tools by hour 2. No premium currency, ever.

---
## 5. NPC DIALOGUE SETS (Mehdi+Dina) — فصحى مبسّطة, reactive, never gating
Selection reads ProgressionData (shards/kings/items/skills); seen-flags NarrativeData. Stages: first / mid (1–2 shards or boss killed) / fallen (mark). Repeat lines rotate.

### 5.1 قَطِير — الحَدّاد قَطِير
- First: «يدك لا تحترق. أتذكّر... لا. لا أتذكّر شيئًا.» / «سلاسلي؟ اخترتها. الحديد البارد يمسك ناري فلا تتشتّت.» / «اصنع ما تشاء. السندان لا يسأل.»
- Weakness hint (after first valley visit): «حارس الجسر مربوط بسلاسل باردة. من يقيّد ملكًا... يقيّد نفسه أولًا. انظر إلى السلاسل، لا إليه.»
- Mid (shard held): «تحمل شظية ملك. حديدها يغنّي قرب السندان. احذر أن تغنّي معه.»
- Upgrade +3 first: «الآن صار سلاحك يعرف اسمك. لا تدعه ينساه.»
- Fallen: «سلاسلي اخترتها بنفسي. أما سلسلتك، فمن اختارها؟»
- Repeat: «الحديد ينتظر. أنا أيضًا.» / «لا تطرق وأنت غاضب. الحديد يتذكّر.»

### 5.2 بَرْبُور — الصيّاد بَرْبُور
- First: «اجلس. الماء هنا ميّت، لكنه يسمع.» / «القصبة لك. الصبر عليك.»
- Rare fish: «هذه تحمل ذكرى. ليست ذكراك. بعد.»
- Memory fish given: «الماء يعيد ما أُخذ. ببطء. كالندم. خذ ثمنها، واترك لي الذكرى.»
- Mid: «سمعتَ صوت الجسر يسقط؟ الماء سمعه قبلك.»
- Fallen: «رائحتك حلوة اليوم. السمك لا يحب الحلو. ولا أنا.»
- Repeat: «اصطدتَ شيئًا؟ لا تخبرني. أخبر الماء.» / «كل شيء يعود. إلا ما نرميه عمدًا.»

### 5.3 شُعَاع — التاجر شُعَاع
- First: «أبيع ما تخلّى عنه أصحابه. أرخص، وأصدق.» / «اشترِ، بِع، وامضِ. لا أسأل عن الأسماء. الأسماء غالية.»
- Warning (once, unprompted, after first boss): «إن عرض عليك أحد ثمرة... فاسأل عن الثمن مرتين.»
- Mid: «شظية ملك! لا أشتريها. بعض الأشياء تشتريك أنت.»
- Fallen: «عيناك تغيّرتا يا صديقي. عندي مرآة... لكن ثمنها اسم. وأنا لا آخذ الأسماء.»
- Repeat: «كل شيء له ثمن. إلا ما لا يُباع. عندي واحد منه.» / «عدتَ حيًّا؟ إذن الأسعار كما هي.»

### 5.4 Board flavor (rotating, author unknown)
«من يقرأ هذا، فليقتل ما يزحف في الوادي.» / «الخطّ يتغيّر. المكافأة لا تتغيّر.» / «لا تسأل من كتب. اسأل كم يدفع.»

---
## 6. ITEM DESCRIPTIONS (Mehdi+Dina) — id, name, description_ar
- `shard_bridge` شظية الجسر: «قطعة من اسم ملك طلب جسرًا لا يسقط أبدًا. ما زالت دافئة، كأنها تنتظر من يعبر.» (locked, narrative_data.json)
- `wpn_crossing_hammer` مطرقة العبور: «كانت تطرق مسامير الجسر كل فجر. الآن تطرق ما يقف عليه.»
- `mat_ember_iron` حديد الجمر: «حديد ساخن من الداخل، بارد من الخارج. مثل كل شيء هنا.»
- `mat_cold_iron_bar` سبيكة حديد بارد: «ثقيلة وصامتة. يدك تعرف وزنها قبل أن ترفعها.»
- `mat_warm_ash` رماد دافئ: «رماد لم يبرد منذ قرون. لا تسأل ما احترق.»
- `mat_smoke_thread` خيط دخان: «خيط لا يُمسك، لكنه يُنسج. احذر أن تنسج به اسمك.»
- `fish_ash` سمكة رماد: «تعيش في ماء ميّت وتأكل رمادًا. طعمها مثل الخبز القديم.»
- `fish_smoke` سمكة دخان: «جسمها دخان وعيناها جمرتان. تأكلها فتبرد النار حولك قليلًا.»
- `fish_memory` سمكة الذكرى: «في بطنها صوت مطرقة بعيدة. ليست ذكراك. بعد.»
- `armor_bridge_ash` درع رماد الجسر: «صُنع من رماد عبورٍ لم يكتمل. النار تتردّد قبل أن تلمسه.»
- `helm_bridge_keeper` خوذة حارس الجسر: «ثقيلة كواجبٍ قديم. من يلبسها يسمع صوت سلاسل بعيدة.»
- `lantern_brass` فانوس نحاسي: «ضوؤه صغير وصادق. الظلام يكره الصدق.» (locked item, narrative_data.json)
- `tome_ember` كتاب الجمر: «كل صفحة جمرة. تقرأ واحدة، فتحترق. هكذا هي المعرفة هنا.»
- `chain_cold` سلسلة باردة: «سلسلة لا تحرق اليد. من يقيّد ملكًا يقيّد نفسه أولًا.» (weakness hint item)

---
## 7. AMINE CHECKLIST + HAJAR GATES
1. Boss as data (phases/attacks/cooldowns table §1.3), anchors targetable, echo variant flag.
2. Hub systems §2 as ProgressionData fields: bank[], board[], lit_shrines[], upgrades{}, hotbar[].
3. Skills/perks §3 in balance_v1 resource; IDs exactly as written.
4. Dialogue §5 → narrative_data.json new entries (npc_qatir_*, npc_barbour_*, npc_shuaa_*); items §6 descriptions.
5. Hajar gates: boss solo-fair Lv6 with weakness / Lv9 without; weakness discoverable in-game; no gate anywhere; economy hour-1 check; echo duplicate protection; save separation intact.
