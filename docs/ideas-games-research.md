# Ideas Team Research — Systems From Other Games Worth Adapting

**Project:** Beyond the Veil (ما وراء الحِجاب) — offline, single-player, Arabic RTL (فصحى مبسّطة), Godot 4.8, 2D top-down real-time ARPG.
**Pillar:** القصة تتبع اللاعب، لا العكس — zero story gates, any-order bosses, any 3 of 6 Seal Shards unlock the throne, reactive NPCs never gate, `ProgressionData`/`NarrativeData` strict separation.
**Rule:** systems/feel only. No copying art, names, lore, text, code, or exact numbers from any reference game. Every adaptation below is original-named and rebalanced for offline solo.
**Method:** web research 2026-12-29 across ARPG/MMORPG/mobile (Metin2, Curse of Aros, Vampire's Fall: Origins, Elden Ring, Skyrim, Diablo IV, Path of Exile, Albion Online, RuneScape/OSRS, Genshin Impact, Hades-style roguelites, mobile idle ARPGs). Sources listed at end.

---

## Master table

| # | Game | System | Why it's fun | Our original adaptation | Effort | Impact |
|---|------|--------|--------------|--------------------------|--------|--------|
| 1 | Metin2 | Demon Tower (9 floors, floor-6 smith) | Escalating varied tasks, one coveted upgrade chance mid-run, final boss | **برج الحِجاب** (already designed): 9 floors, الحدّاد الصامت gives **one guaranteed enchant per run**, dinars only | M (designed) | ★★★★★ |
| 2 | Metin2 | Biologist collection quests | Long-horizon permanent bonuses; hunting specific mobs always matters | **أبحاث رَاسِف**: hand in region mob drops in stages → permanent small bonuses (+speed, +attack speed, +defence…), soft pacing, no daily lock | M | ★★★★☆ |
| 3 | Metin2 | Upgrade risk (+0→+9, scrolls) | Tension, economy sink, bragging rights | Risky enchantment (Lucas order): shown %, fail eats materials, protection item, tower = safe path | M | ★★★★☆ |
| 4 | Curse of Aros | Independent skills, tomes as ammo, skilling sets, board tasks | Every activity levels; gear for each job; always a goal | Already core: 9 skills cap 60, staff/tome-fuel (v1.1), skilling sets, notice board | Done | ★★★★★ |
| 5 | Vampire's Fall | Weapon types (blunt stun / slash bleed / pierce crit), Brutals, quality tiers + aura | Build identity from weapon; elite variants; set-quality chase | Already core + Brutal elites; add **quality aura** when all gear same tier (Pristine/Mythic) | S | ★★★★☆ |
| 6 | Vampire's Fall | Bloodline trees + respec, lineage starting bonus | Three build trees, cheap experimentation | Perk choices Lv5/15/30/45/60 + shrine respec (done); add **origin trait** choice at new game (smith family bonuses) | S | ★★★☆☆ |
| 7 | Elden Ring | Ashes of War (swappable weapon skill + affinity) | One weapon, many playstyles; loot changes moveset | **أختام السلاح**: socketable seal changes heavy attack + element affinity, swap free at shrine | M | ★★★★★ |
| 8 | Elden Ring | Spirit Ashes (summon ally in boss arenas) | Solo players get help; collectible helpers | **أطياف الرماد**: summon a fallen smith's echo in boss arenas, upgradeable, limited charges | M | ★★★★☆ |
| 9 | Elden Ring | Talismans, item lore, legacy dungeons, stance-break | Build passives; story in items; dense handcrafted areas; posture reward | Talisman slots (done-ish), Arabic item lore lines (expand), sub-area mini-dungeons, stagger meter (done) | S–M | ★★★★☆ |
| 10 | Skyrim | Radiant quests (generated from components, sends you to undiscovered places) | Infinite directed exploration, never same twice | **مهام اللوحة المولّدة**: board tasks generated from region/enemy/reward, bias to undiscovered sub-areas | M | ★★★★★ |
| 11 | Skyrim | Alchemy discovery (hidden ingredient effects, eat to learn) | Experimentation is gameplay; knowledge = power | **كيمياء الاكتشاف**: ingredients hide 3 effects; eat/taste or combine to reveal; codex records discoveries | M | ★★★★☆ |
| 12 | Skyrim | Learn-by-doing + perk trees + trainers/books | Freedom, no class lock | Already core; add **skill books** in ruins/secrets (+XP) and NPC trainers (dinars, capped) | S | ★★★☆☆ |
| 13 | Diablo IV | Nightmare Dungeons (sigil + affixes modify dungeon) | Same content, new rules; difficulty/reward dial | **أختام الكابوس**: apply seal to tower/echo runs → affixes (extra adds, poison rain, no potions…) for better loot | M | ★★★★★ |
| 14 | Diablo IV | Helltide (timed dangerous zone, currency → chests) | Open-world event changes familiar map | **مَدّ الجمر**: rotating region gets ash-storm event, tougher mobs drop جمرات → sealed chests; offline timer, no FOMO lock | M | ★★★★☆ |
| 15 | Diablo IV | Tree of Whispers bounties → cache choice | Bounties ride along with normal play; choose reward type | Board bounties accumulate **أصداء**; turn in for cache of chosen type (gear/tomes/gems/dinars) | S | ★★★★☆ |
| 16 | Diablo IV | Aspects/Codex (extract legendary power, imprint) | Bad drop still useful; build powers collectible | **نقش القوى**: extract boss/legendary power into codex, imprint onto gear at قَطِير for materials | M | ★★★★☆ |
| 17 | Path of Exile | Skill gems + support links | Skills are loot; supports rewrite behavior | **أحجار الدعم** for staff/heavy: chain, split, echo, leech supports socketed into weapon | L | ★★★★★ |
| 18 | Path of Exile | Atlas endgame (maps as items, atlas passive tree) | Endgame you shape yourself; infinite scaling | **خريطة الحِجاب**: post-game rift maps with modifiers + small atlas perk tree (choose which events spawn) | L | ★★★★☆ |
| 19 | Path of Exile | Currency = crafting material, essences/fossils targeted crafting | Every drop is a crafting decision | Gems/essences from regions guarantee one affix when enchanting; dinars stay simple | M | ★★★☆☆ |
| 20 | Albion | Destiny Board (you are what you wear, fame per node, spec) | Classless mastery visible; specialization depth | Visual **لوحة المصير** screen over existing 9 skills + weapon/armor spec nodes (small bonuses) | M | ★★★★☆ |
| 21 | Albion | Refining chain + city/biome bonuses + resource return | Geography matters; crafting trips have purpose | Region shrines give return bonus for local material (e.g. marsh copper), encourages travel | S | ★★★☆☆ |
| 22 | RuneScape | Slayer (assigned monster tasks, points, unlocks, on-task-only drops) | Directed grind variety; points shop; streak bonuses | **مهام الصيّاد بَرْبُور**: assigned mob, Slayer-like skill/points, block/prefer, on-task rare drops, streak bonus every 10th | M | ★★★★★ |
| 23 | RuneScape | Clue scrolls (treasure trails: riddles/maps → casket) | Exploration puzzle breaks grind; cosmetics chase | **لفائف الكنز**: Arabic riddle/map clues from drops → dig spot → casket (cosmetics, gems, dinars) | M | ★★★★☆ |
| 24 | Genshin | Elemental reactions (aura + trigger = reaction) | Combat chemistry; team/build combos | **تفاعلات العناصر**: staff element + weapon status react (ember+poison=burst, frost+blunt=shatter, lightning+water=chain) — solo via weapon swap/pet | M | ★★★★★ |
| 25 | Genshin | Domains / Spiral Abyss (timed chambers, stars, rotating buffs) | Benchmark challenge, repeatable | **قاعات النجوم**: timed arena chambers, 3-star ratings, rotating blessing; rewards cosmetics/materials, no stamina | M | ★★★☆☆ |
| 26 | Hades / roguelites | Boons: choose 1 of 3 run-only powers | Every run builds differently; draft decisions | **بركات الرحلة** in tower/rift runs: pick 1 of 3 temporary powers per floor | M | ★★★★☆ |
| 27 | Mobile ARPGs | Offline/idle rewards, sweep, daily quests, season path | Respect short sessions; return hook | **غنائم الغياب** capped offline earnings (no ads), board dailies, free season path (offline, no premium track pressure) | S–M | ★★★☆☆ |
| 28 | Mobile ARPGs | Bestiary/codex, achievements, death report | Collection completion; learn from death | **سجلّ الوحوش** codex + achievements + death recap (what killed you, weakness hint) | S | ★★★★☆ |
| 29 | Diablo/PoE | Loot filter, salvage/reroll affix with lock | QoL at scale; bad loot → progress | Auto-salvage settings, reroll one enchant affix with lock option at قَطِير | S | ★★★☆☆ |
| 30 | Albion/RS | Farming/herb patches, player house/island | Cozy long-term goals, sink + identity | **حديقة العتبة**: plant herbs at hub, upgrade smithy/house rooms, display boss trophies | M | ★★★☆☆ |

---

## Top 10 recommendations (ranked fun × fit ÷ effort)

### 1. أختام السلاح — swappable weapon seals (Elden Ring Ashes of War)
Socket a seal into any weapon: changes heavy attack (slam, dash-slash, nova, parry-counter…) and element affinity. Swap free at shrines. Loot that changes moveset is the highest-value drop type we don't have yet; pairs perfectly with staff/tome and boss weaknesses (bring the right seal). Effort M, impact ★★★★★.

### 2. مهام الصيّاد — Slayer-style assigned hunts (RuneScape)
بَرْبُور assigns a monster + count scaled to you; on-task kills give hunt XP + points + exclusive drops; streak bonus every 10th; spend points to block/prefer species and buy unlocks (teleport to hunt, double-drop charm). Turns grinding into directed variety and uses all 30+ mob types. Effort M, impact ★★★★★.

### 3. تفاعلات العناصر — elemental reactions (Genshin)
Status aura from one source + trigger from another = reaction: ember on poisoned = burst, frost + blunt = shatter, lightning in water/marsh = chain, shadow + lantern light = blind explosion. Solo-friendly via weapon swap, pet, or environment (braziers, pools). Makes staff + melee hybrid builds sing. Effort M, impact ★★★★★.

### 4. أختام الكابوس — nightmare modifiers for tower/echo/rift (Diablo IV)
Consumable seals add affixes (adds, hazards, no-potion, faster boss) and multiply loot quality. One system replays all repeatable content at any difficulty — essential offline endgame. Effort M, impact ★★★★★.

### 5. مهام اللوحة المولّدة — radiant board quests (Skyrim)
Generate board tasks from components (verb × region × target × reward), biased toward undiscovered sub-areas/secrets. Infinite directed exploration that respects the pillar (story follows player). Effort M, impact ★★★★★.

### 6. أبحاث رَاسِف — permanent-bonus collection stages (Metin2 Biologist)
Stage hand-ins of specific mob drops → permanent account-of-character bonuses. Long-horizon goal spanning whole game; soften Metin2's daily lock to soft pacing (no real-time gate, or short cooldown only). Effort M, impact ★★★★☆.

### 7. لفائف الكنز — clue-scroll treasure trails (RuneScape)
Drop-sourced Arabic riddles / sketch maps / "dig where ash meets water" → multi-step trail → casket with cosmetics/gems. Pure exploration joy, cheap content, fits secrets system. Effort M, impact ★★★★☆.

### 8. كيمياء الاكتشاف — alchemy effect discovery (Skyrim)
Ingredients hide effects; tasting/combining reveals them into a codex. Experimentation gameplay + reason to gather everything. Cap power to avoid fortify-loop exploits. Effort M, impact ★★★★☆.

### 9. أطياف الرماد — summonable echo allies (Elden Ring Spirit Ashes)
Collect echoes of fallen smiths/hunters; summon in boss arenas (limited charges, upgradeable). Solo accessibility + collectible chase; lore-friendly (ash echoes already in fiction). Effort M, impact ★★★★☆.

### 10. بركات الرحلة — 1-of-3 run boons (Hades/roguelites)
In tower/rift runs, each floor offers 3 temporary powers to draft. Every run builds differently; zero permanent power creep. Effort M, impact ★★★★☆.

**Quick wins (S effort, do anytime):** quality aura (Vampire's Fall), bestiary + death recap, bounty cache choice (Diablo), region refining return bonus (Albion), skill books/trainers (Skyrim), loot filter/auto-salvage.

---

## Anti-patterns — do NOT adapt
- **Gacha / resin stamina / FOMO dailies** (Genshin/mobile): conflicts offline respect; no energy gates ever.
- **Full-loot PvP, player economy, auction house** (Albion/PoE trade): no multiplayer by design.
- **Hard level/story gates** (Metin2 tower lv75, campaign locks): violates pillar; soft difficulty only.
- **Daily real-time locks** (Biologist until-05:00): soften to play-based pacing.
- **XP loss on death / item destruction as default** (PoE/Metin2 harshness): ash-pile recovery stays forgiving; risk lives in opt-in enchantment.
- **Battle-pass premium pressure / ads**: cosmetics earned in-game only.

## Suggested sequencing
- **v1.1 (running):** map, staff/tome, tower + guaranteed enchant, risky enchant, pets/mounts/cosmetics.
- **v1.2:** weapon seals, Slayer hunts, elemental reactions, radiant board, bestiary/death recap, quality aura.
- **v1.3:** nightmare seals, clue scrolls, alchemy discovery, echo allies, boons, مَدّ الجمر event.
- **v2.0:** رift atlas endgame, support gems, destiny-board screen, house/garden.

## Sources (research only, no content copied)
- Metin2 Demon Tower / Biologist: forum.metin2sg.com, eldoria2.com/blog/biologist, en-wiki.metin2.gameforge.com
- Path of Exile Atlas/gems/crafting: poewiki.net, oxogames.gg
- Albion Destiny Board/refining: wiki.albiononline.com, albiononline.com/news/guide-crafting, valorogg.com
- RuneScape Slayer/clues: runescape.wiki/w/Slayer, majestyrs.com
- Diablo IV endgame: gamespot.com, polygon.com, ntgame.com
- Elden Ring systems: gamevaultwiki.com/games/elden-ring, gamers.wiki
- Genshin reactions/artifacts/Abyss: gamevaultwiki.com/games/genshin-impact, ntgame.com
- Vampire's Fall: ps4blog.net review, trueachievements.com walkthrough
- Skyrim radiant/alchemy: en.uesp.net/wiki/Skyrim:Radiant, skyrim.wiki.fextralife.com/Alchemy
- Mobile ARPG patterns: App Store listings (roguelite/idle ARPGs)
