# Project Specification: Beyond the Veil (ما وراء الحِجاب)
Presented by Lucas at the brainstorming meeting, 2026-12-28. Status: under team discussion, not yet locked.

**Engine:** Godot 4, 2D top-down open world ARPG, fully offline.
**Skeleton:** Curse of Aros-inspired (seamless single open map, grinding, mining, woodcutting, fishing, cooking, smithing, trading, leveling, bossing).
**Tone/story/assets:** Elden Ring-inspired dark mythic fantasy, environmental storytelling, sparse cryptic dialogue, item-description lore, moody lighting. Inspiration only — no copied names/content.
**Localization:** ALL in-game UI, NPC dialogue, item names/descriptions, region titles, boss intros in **Arabic**, proper RTL layout + Arabic font in Godot 4. Audio: haunting mystical Arabic/North African dark fantasy.

## Cultural rules (strict)
- No polytheism (Shirk), no religious prophets. Conflict: clay/iron (human) vs smokeless fire/smoke (Jinn).
- Humans and Kingdom of the Jinn (أرض المَارِج) separated by The Great Veil (الحِجاب العظيم). Jinn cannot forge/work cold solid matter without burning/weakening themselves.
- Hook: the 7th King (ruler of the Void) cracked the Veil and pulled the first living human (player) into the Jinn realm. Only a hand of clay holding cold iron can collect the 6 Seal Shards and shatter the final seal to open the door home.
- Awakening: cracked stone circle in عَتَبَة الرَّماد (The Ash Threshold), ruined circular safe hub, blue resting flame.

## World: seamless single map, 7 regions + hub, no loading screens
Area2D triggers transition CanvasModulate lighting, GPUParticles2D, ambient audio, elemental mechanics.
- Hub عَتَبَة الرَّماد — safe, flame, NPCs, crafting/market.
- 1 Near East وادي الجَمْر — fire/smoke, ember burn patches, Lv1–10, boss حارس الجسر.
- 2 North غابة العُتْمَة — shadow/poison, darkness needs brass lantern, Lv10–20, boss نسّاج الظل.
- 3 South سَبْخَة النُّحاس — water/mud slow, ambushes from water, Lv20–30, boss الغوّاص.
- 4 West صحراء الصَّهْد — heat/thirst, stamina drains outside shade, Lv30–40, boss المارِد.
- 5 North-East مرتفعات الحديد — ice/cold, slippery, frost slow, Lv40–50, boss البنّاء.
- 6 South-West أطلال المدينة الغارقة — telegraphed lightning AoE, Lv50–65, boss كاتب العهد.
- 7 Far North-West عرش الحِجاب — void, combined hazards, Lv65+, boss الملك السابع.

## Gathering/crafting loop (lore-integrated)
- Mining & Smithing (التعدين والحدادة): cold iron, salted copper, frost steel, storm ore. Only the human can forge weapons that truly hurt Jinn.
- Woodcutting (قطع الأشجار): ash wood, darkwood, frost timber — fuel, hilts, marsh rafts.
- Fishing & Cooking (الصيد والطبخ): spirit/copper/shadow fish from glowing pools; cooking heals + elemental resistance; rare fish carry lore fragments.
- Trading (التجارة): sell resources to peaceful Jinn merchants for copper dinars (الدنانير النحاسية) and rare blueprints.

## NPCs (minimal cryptic Arabic dialogue, Resource states evolve per Seal Shard)
- رَاسِف the Forgotten Gatekeeper — by the blue flame, cryptic guide. Opening: «ثقل... وريحة طين... منذ قرون لم تطأ هذه الأرض قدم من لحم ودم.»
- الحَدّاد قَطِير the Chained Smith — unlocks higher crafting tiers as ores arrive.
- الصيّاد بَرْبُور the Secret Fisher — lore + better rods for rare region fish.
- التاجر شُعَاع the Wandering Merchant — travels hub/regions, buys materials, sells keys/lantern upgrades/potions.

## Storytelling rules
- No long cutscenes. Arabic item descriptions (1–2 poetic sentences), boss entry/death lines (1 each), environmental storytelling.
- Twist: by region 5–6, learn the 7th King pulled you in to gather the shards.
- Endings: إغلاق الحِجاب (reseal, return home) / الحارس الجديد (stay and rule with iron and clay).

## Visual/audio
- Palette: dark copper, ash grey, deep charcoal, cold blue/white flames, ember/dust particles, PointLight2D lantern gameplay.
- Audio: sparse oud/ney drones, desert wind, ember crackle, hollow bells, frame-drum boss tension; heavy metallic human foley vs smoky Jinn SFX; Arabic-flavored whispers for boss intros/flames.

## Technical
- Arabic RTL rendering across all UI/tooltips/descriptions/dialogue.
- Resource architecture: ItemData, RegionData, DialogueState, BossData.
- 60 FPS mobile: lightweight shaders, pooled audio, chunked/culled tile layers.

## Update v2 (Lucas, 2026-12-28): Decoupled progression — CRITICAL
- **Zero story gates:** all 7 regions physically accessible from minute one. No invisible walls, no mandatory NPC talks, no forced quest order.
- **Soft difficulty gating only:** enemy level, hazards, gear tier. A Lv1 player may sprint into مرتفعات الحديد (Lv40–50) for frost ore if they survive.
- **Any-order bosses, optional shards:** 6 regional kings in any order or ignored (pure skilling/trading playstyle valid). عرش الحجاب unlocks with **any 3 Seal Shards**, not all 6.
- **Reactive NPCs:** never gate stations/tools/regions; dialogue reacts to ProgressionData (bosses/shards/items), skipping ahead if player returns with a shard.
- **Strict state separation:** `ProgressionData` (level, skill XP, inventory, recipes, defeated bosses, shards) vs `NarrativeData` (seen dialogue, lore flags, NPC counters). Nothing in progression/combat/crafting/region access may read NarrativeData.
- Skills immediately usable, no quest prerequisites. Twist learned via shard/item lore exploration.

## Design pillar (Lucas, 2026-12-28)
**"The story should follow the player, not the opposite."** القصة تتبع اللاعب، لا العكس.
Every system is judged against this: if a feature forces the player to follow the story (gates, mandatory dialogue, quest order), it is redesigned or cut. Guidance is allowed; compulsion is not.

## Update v3 (Lucas, 2026-12-28): Seven Kingdoms + Amnesia
- **Seven Kings system confirmed:** each of the 7 regions is a Jinn kingdom ruled by its king (6 regional kings + الملك السابع in عرش الحجاب). Each kingdom has its own court/tribes, social law, and customs.
- **Player amnesia:** the player has lost their memory, wakes in the Jinn world not knowing who they are or how they arrived.
- **Journey:** during play the player lives what happens to them, searches for answers, gradually **remembers their past in the human world and how they got here**, and tries to **leave this world** and return home.
- Memory recovery must obey the pillar: fragments return through what the player does/explores (places, items, shards, kings) in any order — story follows the player, no gates.

## Proposal (Lucas, 2026-12-28): Endgame — "The Test of the Tree"
Status: brainstorming, not locked. After final boss/throne, a single irreversible choice at شجرة الرماد الخالد (Tree of Eternal Ash): eat ("Yes") or refuse ("No"). No sword fight.
- **No — Steadfast Path:** reject false immortality, keep humanity. Unlocks Second Map (Beyond the Threshold / Land of Waste) without resetting 7 regions; new bosses, Pristine/Mythic gear, anti-corruption recipes from hub NPCs.
- **Yes — Fallen Path (Rebirth/NG+):** eat fruit, time fractures; bosses + Seal Shards reset, return to عتبة الرماد, difficulty tiers Kindled Ash -> Black Ember -> The Abyss. Keep level/skills/gear/crafting; "Mark of the Fruit" buff (+damage, -defense, +enemy aggression). NPCs react fear/caution/regret.
- Proposed data: `enum EndgamePath { NONE, STEADFAST, FALLEN }`, `rebirth_cycle`, `second_map_unlocked` in ProgressionData; scaling HP 1+0.6*cycle, DMG 1+0.35*cycle, XP 1+0.5*cycle.
- Open: telegraphing irreversibility without spoiling; whether Steadfast can later enter Rebirth or paths permanently locked.
- ⚠️ Cultural-rule flag: pitch names Iblis and mirrors test of Adam. Lucas's strict rules: no prophets, no shirk. Needs Lucas decision: keep explicit, or rename to original whisperer figure (e.g. the Seventh King's true form / الهمّاس) with tree test as echo, not depiction.

## The 7 Kings — corruption traits (draft, Mehdi, 2026-12-28)
Correction (Lucas): 7 Kings total, including الملك السابع at عرش الحجاب. Each was promised something by الهمّاس (The Whisperer):
1. حارس الجسر (وادي الجَمْر) — promised a bridge that never falls and a fire that never dies; now he cannot leave the bridge, even to die.
2. نسّاج الظل (غابة العُتْمَة) — promised to see everything that hides; now he sees only hiding things, and weaves darkness so nothing can look back.
3. الغوّاص (سَبْخَة النُّحاس) — promised everything the drowned ever lost; now he pulls the living down to keep his collection complete.
4. المارِد (صحراء الصَّهْد) — promised a body that never thirsts; now the desert drinks through him, and shade itself flees his kingdom.
5. البنّاء (مرتفعات الحديد) — promised that cold iron would obey his hands like clay; it does, a little more each century, and each century it takes a little more of his hands.
6. كاتب العهد (أطلال المدينة الغارقة) — promised contracts binding even on kings; now he cannot break, bend, or stop writing them — including his own.
7. الملك السابع (عرش الحِجاب) — promised a throne above the six and a door no king could open; the door needed a hand of clay, so he reached through the Veil and stole one.

## Second Map premise draft (Mehdi, 2026-12-28): أرض البوار (Land of Waste)
- **What it is:** the land on the far side of the Veil's wound — not an eighth kingdom but the ash-field where broken covenants settle. The Tree of Eternal Ash grows there; its ember roots run under all 7 kingdoms, which is how الهمّاس whispered to every king. He is not a king: he is the voice of the Waste itself, hunger given grammar. Every promise he kept fed the roots.
- **Why only the steadfast enter:** the fruit's Mark binds the eater to the cycle and the Waste claims them as its own — they can never cross, only repeat. Refusing leaves the player's clay unmarked and unowned; the Waste has no claim, no name, no hook. Anti-corruption recipes from hub NPCs (راسف، قطير، بربور، شعاع) are tools for walking land that tries to bargain at every step.
- **Final goal:** carry the Seal Shards to the Tree's root-heart and forge them, with cold iron only a clay hand can work, into a single seal-nail (مسمار الختم). Drive it into the root-heart from the Waste side — resealing الحجاب العظيم from within — then walk the closing Veil home before it shuts. True ending: إغلاق الحجاب. The throne is left empty; the kings' promises wither with the roots.

## Mechanics candidates (Lucas, 2026-12-28) — CEO gut check
1. Hidden "Brutals": 7 secret cursed beasts, one per kingdom, drop rare iron/ash for قطير top-tier crafting. Optional.
2. Human Origins: pick past craft (Smith/Fisher/Wanderer) at start or new cycle, passive bonuses.
3. Board of Whispers: bounty board by راسف, one random region per cycle, tougher variant, bonus ash/ores.
4. Clay/Iron Meter: hits fill meter, heavy cold-iron strike strips Jinn elemental shields.
5. Endless Pit under عتبة الرماد: repeatable escalating endgame dungeon.
Recommendation: launch = Clay/Iron Meter (core combat, runtime state only), Board of Whispers (cheap, reuses variants), Brutals (reuse boss framework; art cost is the risk). Post-launch = Human Origins (conflicts with amnesia identity reveal; revisit as memory-unlocked origin), Endless Pit (room generation + balance scope).

## Mechanics candidates batch 2 (Lucas, 2026-12-28) — CEO gut check
1. Pristine & Mythic item tiers in Second Map / higher Rebirth cycles.
2. Familiar slot (ember moth / iron automaton / lantern spirit, passive help).
3. Fast-travel Flame Shrines in each kingdom, discovered then hop.
4. Cursed risk-reward gear from Second Map / Brutals.
5. Riddle doors / lore vaults with Arabic riddles, item clues.
Recommendation: build now = Flame Shrines (map pacing, tiny data: lit_shrine_ids) + Pristine/Mythic tiers (one tier field on item instance + loot roll weights; powers endgame hunt). Backlog = Familiar (AI/pathing/animation scope), Cursed gear (needs affix system; add as affix flag on tier system later), Riddle doors (cheap code, expensive Arabic writing/QA per door; add few post-launch).

## Combat correction (Lucas, 2026-12-28)
Combat is **real-time 2D top-down like Curse of Aros** (action, positioning, direct hits on map, gathering/crafting loop), NOT turn-based like Vampire's Fall. Vampire's Fall is an endgame-structure reference only.

## Mechanics candidates batch 3 (Lucas, 2026-12-28) — CEO gut check
1. Risk-scaled gathering nodes inside boss territories/hazard zones.
2. Rare real-time pet/companion drop from Kings/Brutals.
3. Boss respawn timers + rare drop-table grinding.
4. Potion/lantern hotbar, real-time food healing.
5. Safe-zone bank chest in عتبة الرماد.
Recommendation: launch = Hotbar/food healing (core real-time combat), Bank chest (core CoA loop, reuses inventory), Risk nodes (placement design, no new systems). Near-launch = Boss/Brutal respawn grind (cheap timers; Kings as "echo" rematches to protect lore, Brutals respawn freely; duplicate-shard protection). Post-launch = Pet companion (follow AI/pathing/animation).
- **Arabic flavor locked (Lucas, 2026-12-28): فصحى (MSA)** for all in-game text. No Darija in UI/dialogue/lore.
- **Plot locked (Lucas, 2026-12-28):** story structure, 7 Kings' promises, NPC secrets, both endings exactly as in STORY-AR.md / LORE-BIBLE.md. Arabic tone standard: **فصحى مبسّطة وسلسة** (clear smooth MSA for fast mobile reading, dark weight kept) for all dialogue/item descriptions.
- **Hybrid systems (Lucas, 2026-12-29):** Curse of Aros wiki skeleton + Elden Ring soul + Skyrim freedom; boss/monster fights like Curse of Aros; Vampire's Fall weapon reference (blunt/slashing/piercing, status builds, anvil upgrades, Brutals). Full design: HYBRID-SYSTEMS.md.
