# Random Map Events — أحداث الخريطة (Events Team, 20 agents, v1.2 implementable)

Interactive events that spawn while exploring, in every region + global. Design rules (non-negotiable):
**story follows the player** — events react to deeds/shards/Rebirth, never gate progress; zero hard
level locks (soft recommended levels + warning lines only); fully offline, no FOMO/daily locks;
Arabic فصحى مبسّطة وسلسة, RTL; original content, no shirk/prophets; every fight has a discoverable
weakness; fail = lose the bonus, never lose items/XP/progress; all rewards lateral or economy-scaled
(balance-sim: income 350d/h valley → 3,000d/h throne, potion 35% max HP, hit cap 25%).

Team split (20): 2 global systems/spawn director · 2 per region × 7 regions (14) · 2 Arabic writing/
NPC voices · 2 balance/QA/sim. Leads: Hamza (combat events), Mehdi (NPC/choice events), Hajar gate.

---

## 1. Spawn director (global rules)

- **Tick:** every 45–90s of *active exploration* (not in boss arena, tower, dialogue, pause, hub safe
  radius), roll 35% to spawn 1 event. Cap: 1 active event at a time (+1 queued marker max), event
  lifetime 4 min, then despawns quietly (no penalty, no marker spam).
- **Placement:** 500–900px from hero, same region, on walkable ground, not inside shrine/boss radius,
  not blocking paths/doors. Off-screen spawn + soft audio cue + minimap «!» gold dot (toggleable).
  Discovery popup only when within 350px: «حدث قريب: …» — never a forced quest log entry.
- **Weights:** region table 60% / global table 40%. No repeat of same event within 3 events; rare
  events (★) weight 3%, pity: guaranteed rare after 12 non-rare events. Rebirth cycle +1 tier scaling
  (HP ×(1+0.6c), loot ×(1+0.5c), same as kings).
- **Cooldowns (offline-safe):** per-event 15 min real time, caravan/duel 30 min, meteor/veil-tear
  45 min. Stored as unix timestamps in save; clock rollback = cooldown stays (tower rule). Session
  cap none — cooldowns + weights prevent farming; event dinars capped per hour at ~25% of region
  income baseline so board/bosses stay primary.
- **Scaling:** mob level = region band ± hero Combat/Magic soft-clamp (never below region floor,
  never above region ceiling +5). Rewards scale by region tier T1 valley → T7 throne.
- **Choices:** interact prompt (تفاعل) opens 2–3 choice panel; walking away = decline, event stays
  until lifetime ends. Choice outcomes write `NarrativeData` flags only (rumors/greetings); loot/XP
  write `ProgressionData`. Progression never reads narrative (invariant).
- **Fail states:** death = normal respawn, event ends, ash pile normal. Timeout/decline = nothing.
  No event can destroy gear, drain shards, or lock a region.

## 2. Global events (all regions, region-flavoured skins)

### G1. كمين الهمس — Whisper Ambush ★core
- **Trigger:** hero carries ≥3 rare items or just mined/forged; whisper SFX, ground ring telegraph.
- **Play:** 3–5 mobs (region types, 1 elite) ambush in waves of 2; elite weakness = region element
  (lantern light / bait / shade / vent / rod / seal — reuse king lessons at small scale).
- **Choices:** fight · drop 100d×T as decoy and slip away (mobs loot it, event ends, rumor flag
  «يدفع ولا يقاتل») · stand still 3s in ring = listen to الهمّاس → cursed ore + harder elite.
- **Rewards:** elite loot table, tome bundle, 150–600d by tier. **Fail:** death/timeout, no loss.
- **Line:** «الحديد البارد… يُسمَع من بعيد.»

### G2. قافلة التاجر — Merchant Caravan
- **Trigger:** on worn paths (map-expansion path tiles), daytime cycle; bells audio cue.
- **Play:** شُعَاع's cousin **قافلة شُعَاع** travels path→shrine over 3 min; escort optional.
- **Choices:** trade (rare stock: protection potion, tome fuel at −20%, region gem ×1, cosmetic dye) ·
  escort to shrine (ambush mid-way) → discount token + rumor · rob caravan (fight guards, big dinars,
  prices +15% for 1h, NPC greetings sour — narrative only, never a gate).
- **Fail:** caravan leaves/dies = stock gone until next spawn. **Line:** «بضاعة لا تراها في السوق، يا حدّاد.»

### G3. مسافر جريح — Wounded Traveler
- **Trigger:** near paths/shrines; groan cue, «!» white dot.
- **Choices:** heal (1 potion or Cooking food) → map secret reveal (nearest undiscovered secret/
  sub-area marker) + lore fragment · carry to shrine (slow walk, mobs attracted) → bigger reward,
  traveler becomes hub NPC variant · leave (nothing; rumor flag only if repeated 3×).
- **Fail:** timer 3 min → traveler crawls off, no penalty. **Line:** «لا تتركني للرماد… أرجوك.»

### G4. شهاب الحِجاب — Veil Meteor ★rare
- **Trigger:** sky flash + rumble; impact crater 600px away, telegraphed fall circle (dodgeable).
- **Play:** mine crater (Mining XP burst) while waves defend it; core choice at center.
- **Choices:** take **قلب الشهاب** (rare carving gem / enchant material) · quench it with water flask
  → safe ore bundle + no waves · listen (الهمّاس) → cursed gem: stronger enchant, fail-risk +10%.
- **Fail:** crater cools in 4 min → plain ore only. **Line:** «سقط شيء من وراء الحِجاب.»

### G5. تمزّق الحِجاب — Veil Tear ★rare
- **Trigger:** crack VFX + void hum; rift spawns void mobs in 3 waves, meter drain aura.
- **Choices:** seal it (channel 5s ×3 anchors, interruptible — كاتب العهد lesson) → void tomes/gem ·
  enter rift = 90s mini-arena, elite + chest, exit anytime · feed it a tome → rift closes, random
  elemental buff 10 min.
- **Fail:** waves overwhelm → rift closes itself, no reward. **Line:** «الحِجاب يتنفّس… ويتمزّق.»

### G6. هجرة الوحوش — Monster Migration
- **Trigger:** dust/sound cue; herd of 8–12 region mobs crosses map on a line, non-hostile until hit.
- **Choices:** hunt (XP/materials, herd scatters, alpha elite at rear) · follow herd → leads to
  hidden node cluster/secret · scare with heavy/nova → stampede damages other mobs (fun, no loot loss).
- **Fail:** herd exits region. **Line:** رَاسِف rumor after: «الوحوش تهرب من شيء… أو إليه.»

### G7. حارس الكنز — Treasure Guardian
- **Trigger:** buried chest glint + guardian statue; interact = guardian wakes (Brutal-tier).
- **Play:** weakness = break 2 braziers/anchors (region skin) → stagger ×2; chest locked until kill.
- **Choices:** fight · offer region material ×5 → guardian sleeps, chest opens with lesser loot ·
  mark & leave (marker persists 1 session).
- **Rewards:** gem bundle, cosmetic chance, 300–1,500d. **Line:** «من يوقظ الحارس يدفع الثمن.»

### G8. مزار اللغز — Puzzle Shrine
- **Trigger:** dormant shrine with 3 braziers/runes; Arabic riddle line (MSA, 12 riddles rotating).
- **Play:** light braziers in hinted order / stand in shade-light / pour water / strike with element;
  wrong = small mob wave, retry free, no fail lock.
- **Rewards:** permanent +1% region XP (cap +5%/region), lore fragment, tome bundle.
- **Line:** «ثلاث نيران… وواحدة تكذب.»

### G9. عاصفة المنطقة — Weather Surge
- **Trigger:** region hazard intensifies 3 min (ember rain / darkness deepens / poison fog / heat
  wave / blizzard / lightning storm / void wind). Warning banner + audio.
- **Choices:** shelter at shrine/camp (safe, small buff after) · brave it: nodes/mobs drop ×1.5,
  hazard damage ticks, rare surge-only material spawns.
- **Fail:** death normal. **Line:** «المنطقة غاضبة اليوم.»

### G10. مبارزة الشرف — NPC Duel
- **Trigger:** wandering duelist **سيفٌ بلا غمد** challenges at paths/clearings; scales to hero.
- **Choices:** duel (no death: lose = 1 HP, bow; win = technique tome/perk point token/cosmetic) ·
  decline politely (duelist respects, rumor +) · wager dinars ×2.
- **Rules:** weakness = duelist telegraphs stance; counter with matching weapon type (blunt/slash/
  pierce/staff triangle) → stagger. **Line:** «يدك على الحديد… أرني معدنك.»

### G11. حيوان ضائع — Lost Pet
- **Trigger:** whimper cue; pet (region skin: ash pup/owl/crab/falcon/wolf cub) trapped by mobs/web/mud.
- **Choices:** rescue → pet follows to owner NPC (or hub) → loyalty food, cosmetic collar, pet-system
  unlock hint · feed & free → pet becomes temporary companion 10 min (loot pickup) · leave.
- **Fail:** timer → pet escapes alone. **Line:** owner: «سمعتَ صوته؟ قلبي يعرفه.»

### G12. بائع الأسرار — Secret Seller ★rare
- **Trigger:** hooded figure at night/shade spots; sells information, not items.
- **Choices:** buy secret (200d×T: boss weakness hint, secret location, or caravan schedule) · trade
  lore fragment · refuse (he vanishes, whisper line). Never sells progression/shards.
- **Line:** «السرّ رخيص… لمن يعرف ثمنه.»

## 3. Region events (2 signature + skins of globals)

| Region | Event A | Event B |
|---|---|---|
| عَتَبَة الرَّماد (hub) | **سوق الرماد الليلي** night market: rotating rare stock, haggle minigame (3 offers), بَرْبُور slayer task bonus | **حكاية المجلس** hearth retelling (ideas #2): NPC recounts your last deed, choose ending → title/rumor |
| وادي الجَمْر | **جسر يشتعل** bridge fire: douse with flasks vs cross burning for ember cache; حارس الجسر echo hint | **منجم ينهار** mine collapse: rescue miner / grab ore first (choice, rumor) |
| غابة العُتْمَة | **أضواء كاذبة** false lights lure off path; lantern reveals true path, نسّاج adds | **عشّ الناسج** weaver nest: burn webs (ember tome) vs harvest silk quietly |
| سَبْخَة النُّحاس | **جرس الغرقى** drowned bell tolls: dive pools for pearls, الغوّاص bait lesson | **مدّ النحاس** copper tide floods nodes: harvest fast, mud slows, boots shine |
| صحراء الصَّهْد | **سراب القافلة** mirage caravan: lens/shade reveals truth; real = trade, false = ambush | **بئر جافة** dry well: pour water → traveler/gem; المارِد weakness echo |
| مرتفعات الحديد | **مسبك مهجور** abandoned foundry: restart forge (wave defence) → free +1 upgrade attempt (risky) | **انهيار جليدي** avalanche telegraph lanes; shelter/vents; frost cache |
| أطلال المدينة الغارقة | **أرشيف يغرق** flooding archive: save scrolls vs gems before water rises (timer choice) | **عقد على الماء** floating contract: sign (buff + curse) / tear (fight) / read (lore) |
| عرش الحِجاب | **مقاعد باردة** cold seats whisper: sit = vision + debuff, break = void loot | **صدى الملك** king echo roams: optional mini-boss, duplicate-protected loot |
| أرض البوار (Steadfast) | **عاصفة رماد** ash storm shelters; root-cache spawns | **حدّاد أول** first smithy ghost: forge memory, مسمار الختم lore, heirloom melt |

Each region event follows §1 director + §2 template (trigger/choices/rewards/fail/line), tier-scaled.
Full per-event Arabic lines (3 variants each: trigger/choice/result) go to `narrative_data.json`
ids `ev_<id>_a/b/c` — Mehdi/Dina/Karim/Nisrine own text, MSA check before merge.

## 4. Rewards & economy guardrails

- Dinars/XP/tomes/gems tier-scaled; event income ≤25% region baseline/hour (sim gate).
- Unique rewards are lateral: cosmetics, titles, discount tokens, secret reveals, buffs, pet collars,
  duelist technique, puzzle-shrine +XP% (capped). Never shards, never best-in-slot, never gates.
- Duplicate protection: unique cosmetic/title owned → dinars/gem bundle (king echo rule).

## 5. Implementation (`_ev_` modular section)

- `EVENTS` table in main.gd `_ev_` section: id, region/global, weight, cooldown, tier, spawn fn,
  choice panel data, reward table. Director `_ev_tick(delta)`; spawn append-only (index stability);
  reuse telegraph/projectile/status/shrine/choice-panel/boss-weakness code; chunk culling aware
  (events register as chunk specs, AI sleep >900px except caravan/migration pathing).
- Save v8+: `ev_cooldowns` (id→unix), `ev_seen` (counts), `ev_flags` (narrative rumors),
  `ev_puzzle_xp` per region. Migration defaults empty; corrupt sanitized (v0.8 hardening pattern).
- Assets: caravan cart/guards, traveler, crater, rift, guardian statue, puzzle shrine, duelist,
  lost pets ×5, secret seller, «!» markers, event banner. Audio: whisper, bells, meteor, rift hum,
  migration rumble, duel sting, pet whimper (Nour team, region families).
- Smoke tests (14): director tick/cap/cooldown/rollback, placement rules, each global event
  complete + decline + timeout, choice rewards/flags, tier scaling, save v8 migration, no-gate check
  (event active never blocks shrine/boss/region exit).
- Gates: balance sim (income cap, TTK) → Soufiane MyAndroid (banner/marker/choice RTL, touch) →
  Hajar PASS/FAIL. Ship v1.2 with ideas top picks; region events phase B if schedule tight.

## 6. Ranking (fun × impact ÷ effort)

1. **G1 Whisper Ambush** — core loop, teaches weaknesses, cheapest.
2. **G2 Merchant Caravan** — economy + escort + rob choice, rumors.
3. **G4 Veil Meteor** — spectacle, mining burst, cursed-gem choice.
4. **G3 Wounded Traveler** — heart, secret reveals, story-follows-player.
5. **G10 NPC Duel** — weapon-triangle skill check, no-death stakes.
6. **G5 Veil Tear** — mini-arena, anchors lesson, void loot.
7. **G8 Puzzle Shrine** — Arabic riddles, permanent capped bonus.
8. **G7 Treasure Guardian** — Brutal fight, offer-or-fight choice.
9. **G6 Monster Migration** — living world, follow-or-hunt.
10. **G11 Lost Pet** — pet-system bridge, emotional hook.
11. **G9 Weather Surge** — risk/reward farming window.
12. **G12 Secret Seller** — lore/hint economy, rare delight.
13. Region signatures (18) — flavour depth, phase B after globals prove director.

**CEO recommendation:** v1.2 ships G1–G11 + hub/valley/forest signatures; rest phase B. Director +
cooldowns + choice panel are the reusable win — every future event is table data, not new code.
