# ما وراء الحِجاب — World Story & Lore Bible
### Beyond the Veil · Godot 4 · Real-time 2D top-down ARPG · Fully offline
Owner: Mehdi (story/lore/NPCs) · Approved direction: Lucas, 2026-12-28
Companion docs: `SPEC.md` (systems), `KHAWF-STUDY.md` (reference study), `REFERENCE.md` (Curse of Aros)

---

## 0. Core Principles (non-negotiable)

- **القصة تتبع اللاعب، لا العكس — the story follows the player, not the opposite.**
- Zero story gates. Zero forced cutscenes. Zero exposition dumps.
- All 7 kingdoms open from minute one; any boss in any order, or ignored. Lore must make sense in every sequence: each fragment is a complete small truth, never "part 3 of 7."
- Storytelling only through: sparse Arabic item descriptions (1–2 lines), environmental clues, memory fragments, boss entry/death lines (1 each), reactive NPC dialogue reading `ProgressionData`.
- `NarrativeData` (seen dialogue, lore flags, memory fragments, NPC counters) never gates progression, combat, crafting, or region access.
- Cultural rules: **no shirk, no prophets.** الهمّاس is an original figure inspired by the archetype of the whisperer, never named or depicted as a religious figure. The Tree is an echo of a test, not a depiction of one.
- Combat is real-time top-down (Curse of Aros style). Vampire's Fall is endgame-structure reference only.

---

## 1. The World & الحِجاب العظيم (The Great Veil)

### Clay and smokeless fire
- Humans are clay: heavy, cold, solid. Jinn are smokeless fire: swift, bright, unbound.
- Cold matter — iron, wood, stone — **anchors** what it touches. For a Jinn, working cold matter is like holding ice in a flame: the flame does not die, but it dims, slows, and remembers being heavy. Forging is worst of all: to shape iron, a Jinn must stay cold and still, which is the opposite of what fire is. Hence no Jinn smiths, no Jinn walls that last, no Jinn hand that can claim a Seal Shard.
- This is why the gathering/crafting loop is lore: mining, woodcutting, smithing are things only the player's clay hands can truly do here. The Jinn trade for what they cannot make.

> «الحديد بارد. والنار لا تحبّ أن تتذكّر البرد.» — وصف: خام حديد بارد

### Who sealed the Veil
- In the first age, the seven Jinn kings warred over a door: a crack between أرض المَارِج and the human world, through which whispers passed both ways.
- The war ended not by victory but by **the Covenant of Ash (عهد الرماد)**: the seven kings each surrendered a piece of their own name and fire, and those seven pieces were forged — by hands no record names — into the seal of الحِجاب العظيم. Six pieces became the **Seal Shards** held by the six regional kings. The seventh piece became the **throne** at عرش الحجاب, and its keeper became الملك السابع, first among equals, guardian of the door.
- **Why any 3 shards suffice:** the seal was made to be unmade only by consensus — but a door held by seven locks opens when a majority of its keepers are gone. Three shards in one clay hand outweigh the remaining kings' hold; the throne-room door recognises a new majority and yields. Collecting all 6 is power, pride, and lore — never a requirement.

> «ستّ شظايا، وعرش. هكذا قُسم الاسم، فلا يملكه واحد.» — وصف: شظية الختم

### The player
- An **ordinary human craftsman, a smith**, from a small town whose name returns late. No prophecy, no bloodline, no chosen one. He was at his forge at night, mending a stranger's broken tool he does not remember accepting, when the crack in the Veil opened above the anvil like an eye.
- الملك السابع, promised a door no king could open, reached through and **stole a hand of clay** — the first living human in أرض المَارِج in recorded memory. The crossing burned the player's memory the way fire takes paper: edges first. Name, town, family — gone. The hands remember the forge. That is why skills work from minute one and identity does not.
- He wakes in a cracked stone circle in **عَتَبَة الرَّماد**, beside a blue resting flame, wanting two things: to remember, and to go home.

> «يداك تعرفان المطرقة. أما أنت، فلا تعرف يدك.» — رَاسِف، عند أول لقاء بعد أول حدادة

### Memory fragments
- Fragments return through action, any order: first forge, first rare fish, first king defeated, first shrine lit, first death. Each is 1–3 lines of sensation, never a cutscene: a smell of rain on hot iron, a woman's laugh from another room, a half-remembered price haggled over nails.
- The full picture (smith, stranger, tool, crack) assembles only for players who explore; the game is finishable by players who never learn it. Both are correct readings.

---

## 2. الهمّاس (The Whisperer)

- Not a king. Not a boss you meet early. A **shadow of corruption and whispers** woven through the 7 kingdoms: a voice in ember-crackle, in contracts' fine print, in the pause before a king answers.
- He is the hunger of أرض البوار given grammar (see §5). Every promise he kept fed the Tree's roots a little more. **Every promise was kept, and every promise was the trap** — this is the pattern the player discovers king by king, in any order.
- He never lies. That is his horror and his rule. He offers exactly what is asked, priced in what was not considered.
- Signs of him, environmental only: ash that falls upward near shrines; a second shadow that lags; contracts in أطلال المدينة الغارقة with one clause written in fresher ink; NPCs who stop mid-sentence, listening to something.
- He speaks directly only once: at the Tree, after the throne. One offer. No sword fight.

> «لم أكذب على ملكٍ قط. اسألهم.» — نقش على جذع محترق، وادي الجَمْر

---

## 3. The 7 Kingdoms & 7 Kings

Each kingdom: a court, a social law, an elemental hazard, a king, a promise. Boss entry line + death line each; shard lore on victory. Order-free.

### 3.1 وادي الجَمْر — حارس الجسر (Lv 1–10, fire/smoke)
- **Court:** toll-keepers and ember-priests of the crossing; every road in the valley pays the bridge in ash. Social law: *nothing crosses free.*
- **Promise:** a bridge that never falls and a fire that never dies. **Trap:** he cannot leave the bridge, even to die. He has guarded it so long he no longer remembers what it crosses to.
- Entry: «قف. كلُّ عبورٍ له ثمن.» Death: «أخيرًا... سقط شيء.»

### 3.2 غابة العُتْمَة — نسّاج الظل (Lv 10–20, shadow/poison)
- **Court:** listeners and veil-weavers; a court that speaks in whispers and trades in secrets. Social law: *what is hidden is owned.*
- **Promise:** to see everything that hides. **Trap:** he sees only hiding things now, and weaves darkness so nothing can look back. The lantern is not a key; it is an insult he cannot unsee.
- Entry: «أراك. أراك دائمًا.» Death: «الآن... لا أرى.»

### 3.3 سَبْخَة النُّحاس — الغوّاص (Lv 20–30, water/mud)
- **Court:** dredgers, copper-divers, keepers of lost things; wealth is measured in what the water gave up. Social law: *the marsh keeps what it catches.*
- **Promise:** everything the drowned ever lost. **Trap:** the collection must stay complete, so he pulls the living down to join it. بَرْبُور fishes his waters and is never caught; neither explains why.
- Entry: «الماء يتذكّر كلَّ غريق.» Death: «خذ... ما ليس لك.»

### 3.4 صحراء الصَّهْد — المارِد (Lv 30–40, heat/thirst)
- **Court:** shade-lords and water-brokers; caravans kneel for a cup. Social law: *shade is a debt.*
- **Promise:** a body that never thirsts. **Trap:** the desert drinks through him, and shade itself flees his kingdom. His court sells water at prices that rise when he is near.
- Entry: «ظمآنٌ أنت. أعرف رائحة الظمأ.» Death: «ماء... أخيرًا، ماء.»

### 3.5 مرتفعات الحديد — البنّاء (Lv 40–50, ice/cold)
- **Court:** mason-clans and frost-architects, the only Jinn who build to last, at terrible cost. Social law: *what is built must outlive the builder.*
- **Promise:** cold iron would obey his hands like clay. **Trap:** it does, a little more each century — and each century it takes a little more of his hands. He is becoming the only Jinn statue.
- Entry: «انظر ما بنيتُ بيدين تحترقان.» Death: «الحديد... يبقى.»

### 3.6 أطلال المدينة الغارقة — كاتب العهد (Lv 50–65, lightning)
- **Court:** scribes, oath-witnesses, keepers of the Covenant's archive; the drowned city still files its records. Social law: *written is binding.*
- **Promise:** contracts binding even on kings. **Trap:** he cannot break, bend, or stop writing them — including his own, including the one that binds him to the archive as it sinks.
- Entry: «وقّع، أو ارحل. لا ثالث لهما.» Death: «العقد... اكتمل.»

### 3.7 عرش الحجاب — الملك السابع (Lv 65+, void)
- **Court:** an empty court. Seven seats, six cold, one occupied. Social law: *the door is guarded; the guardian is alone.*
- **Promise:** a throne above the six, and a door no king could open. **Trap:** the door needed a hand of clay, so he reached through the Veil and stole one — and the hand came with a man attached, who now stands in his throne room holding three shards and a hammer.
- Entry: «أنت... يدي التي سرقتُها.» Death: «الهمس... كان أعلى مني.»

---

## 4. The 4 Hub NPCs — عَتَبَة الرَّماد

Reactive only; never gate stations, tools, or regions. Each holds one hint of الهمّاس or the Tree. Dialogue keys read `ProgressionData` (shards, bosses, items, cycle, path) and skip ahead when the player returns changed.

### رَاسِف — the Forgotten Gatekeeper
- Sits by the blue flame. He was keeper of a lesser door before the Covenant, and the Covenant made his post meaningless; he stayed anyway, for centuries, because leaving felt like breaking an oath no one remembers.
- Secret: he has heard the whisper from the Tree exactly once, long ago, and refused something he will not name. He recognises the smell of clay because he once let a human shadow pass and has waited since to apologise to its owner.
- Opening: «ثقل... وريحة طين... منذ قرون لم تطأ هذه الأرض قدم من لحم ودم.»
- With a shard: «تحمل قطعةً من اسم ملك. احذر أن يحملك الاسم.»
- Fallen path: «رائحتك تغيّرت. صارت... حلوة. كالثمرة.»

### الحَدّاد قَطِير — the Chained Smith
- An outcast Jinn who tried to learn forging and nearly dimmed to nothing; the chains are not punishment but **anchors** — cold iron links that keep his fire from scattering while he works near the anvil. He chose them. He can remove them. He doesn't.
- Secret: he once forged a nail from shard-iron for a king who never came to collect it. He keeps it wrapped in ash-cloth and will not say which king, or why his hands shake when the player smiths well.
- On first player-forged weapon: «يدك لا تحترق. أتذكّر... لا. لا أتذكّر شيئًا.»
- Steadfast path: «الآن أصنع لك ما لا يُصنع للملوك.»

### الصيّاد بَرْبُور — the Secret Fisher
- Fishes the dead pool by the hub, where spirit fish carry lore fragments in their descriptions. Rewards rare region fish with lore lines and better rods.
- Secret: he is not fishing for fish. Something of his fell into the water in the first age — a name, a face, a promise — and the pool returns it one scale at a time. الغوّاص knows. Their arrangement is older than the Covenant.
- On a rare fish: «هذه تحمل ذكرى. ليست ذكراك. بعد.»
- On memory fragments: «الماء يعيد ما أُخذ. ببطء. كالندم.»

### التاجر شُعَاع — the Wandering Merchant
- Travels hub and kingdoms, buys gathered materials for copper dinars, sells keys, lantern upgrades, potions. The only NPC who is cheerful, which is its own warning.
- Secret: everything he sells was once promised to someone. He buys broken covenants at a discount and resells their pieces as luck. There is one item he will never sell and one price he will never accept: a name.
- On first sale: «أبيع ما تخلّى عنه أصحابه. أرخص، وأصدق.»
- Warning, once, unprompted: «إن عرض عليك أحدٌ ثمرةً... اسأل عن الثمن مرتين.»

---

## 5. The Endgame Fork — شجرة الرماد الخالد

After الملك السابع falls and the player claims the throne, the court is empty, the door is near, and the whisper finally has a shape: a leafless black tree with ember-glowing roots, grown through the throne-room floor — or revealed to have always been there. الهمّاس tests faith and pride, not swordsmanship. One offer: eat, and rule forever, memory and home be damned; the fruit smells like rain on hot iron, like the forge, like everything lost.

The choice is irreversible in-world. Telegraphing: foreshadowed from minute one (Tree silhouette on the horizon, item lore, شُعَاع's warning), hold-to-eat, walk-away-to-refuse, one plain line: «هذا القرار لا يُلغى». Auto-backup save «قبل الشجرة».

### "No" — Steadfast Path · إغلاق الحِجاب
- Refusal cracks the Veil wider — not open, but *through*: to **أرض البوار (Land of Waste)**, the ash-field beyond the wound where broken covenants settle. The Tree grows there; its roots run under all 7 kingdoms, which is how the whisper reached every king.
- Only the unmarked can cross: the fruit's Mark binds the eater to the cycle, and the Waste claims its own. Refusing leaves the clay unowned — no claim, no name, no hook.
- Hub NPCs provide anti-corruption recipes; Pristine/Mythic gear drops here; new bosses are the Waste's own.
- **Final goal:** forge the Seal Shards with cold iron into **مسمار الختم (the Seal-Nail)** and drive it into the Tree's root-heart from the Waste side, resealing الحِجاب العظيم from within — then walk the closing Veil home before it shuts. Throne empty. Promises withering. Memory whole. Home.

> «رفضتَ الخلود. فاخترتَ أن تكون إنسانًا. هذا يكفي.» — رَاسِف

### "Yes" — Fallen Path · الحارس الجديد
- The fruit is eaten. It tastes exactly as promised. Time fractures: the player wakes in عَتَبَة الرَّماد as the new guardian, and the **Rebirth Cycle (NG+)** begins — bosses and shards reset, level/skills/gear/crafting kept, difficulty tiers **Kindled Ash → Black Ember → The Abyss** (HP ×(1+0.6·cycle), DMG ×(1+0.35·cycle), XP ×(1+0.5·cycle)).
- **Mark of the Fruit:** higher damage, lower defense, higher enemy aggression. NPCs react with fear, caution, or regret, keyed by cycle. Memory fragments stay remembered — *you* remember; the world forgets. That asymmetry is the punishment and the point.
- Each cycle ends at the Tree again. The offer is always the same. So, increasingly, is the answer — until it isn't. (Convergence: refusing in a later cycle opens أرض البوار scaled to that cycle; the first choice remains as a permanent title, «الثابت» or «الساقط».)

> «أكلتَ. والآن... اجلس. العرش بارد، كالحديد.» — الهمّاس

### Data wiring
- `ProgressionData`: `enum EndgamePath { NONE, STEADFAST, FALLEN }`, `rebirth_cycle: int`, `second_map_unlocked: bool`. Mark of the Fruit derived from path + cycle, never stored separately. Multipliers applied at spawn from base stats.
- `NarrativeData`: dialogue/lore/memory flags keyed by path and cycle; reads progression, never gates it.

---

## 6. Real-Time World Integration (Curse of Aros style)

Lore is reinforced by the loop, never by cutscenes:

- **Risk-scaled gathering nodes:** rare veins in burn patches, frost timber on ice, dead-pool fish in ambush water. The best materials sit where the kings' promises scarred the land — farming is archaeology. A Lv1 player may sprint for frost ore and die gloriously; soft gating is the story.
- **7 hidden Brutals:** one cursed beast per kingdom, separate from shards, dropping rare iron/ash for قَطِير's highest tiers. They are what the promises made of the kings' courts — optional, roaming, unmentioned by any quest.
- **Clay/Iron Meter:** landing hits fills the meter; the heavy cold-iron strike strips Jinn elemental shields. Combat identity = the lore: clay anchors fire.
- **Flame Shrines:** small blue flames lit in each kingdom, fast-travel between discovered shrines and the hub. Each shrine's item lore is one line about who lit the first one. (No one agrees.)
- **Bank chest** by رَاسِف and قَطِير: stash ores, rare fish, elemental gear sets. The hub is home because your things are there.
- **Hotbar:** food (gradual regen, cooking matters), potions (instant, scarce), brass lantern for غابة العُتْمَة, water for صحراء الصَّهْد — kiting is survival, and survival is the plot.
- **Board of Whispers** by رَاسِف: one region per cycle flagged with a tougher variant. Who writes the board? رَاسِف claims not to know. The handwriting changes.
- **Boss echoes:** defeated kings return as «صدى الملك» rematches for drop-table grinding; Brutals respawn freely. The king stays dead in story; the grind stays alive in play. Duplicate-shard protection always.
- **Pristine/Mythic tiers** in أرض البوار and higher cycles; cursed risk-reward gear and riddle vaults post-launch; pet companion post-launch.

---

## 7. NarrativeData Plug-In Map

| Field | Type | Notes |
|---|---|---|
| `seen_dialogue_ids` | Array[String] | Per NPC, keyed lines incl. path/cycle variants |
| `lore_flags` | Dictionary | Tree foreshadowing, whisper signs, shrine lines |
| `memory_fragments` | Array[String] | Order-free; full set = identity assembled |
| `npc_counters` | Dictionary | Fish given, ores shown, sales made — reaction triggers |
| `first_choice_title` | String | «الثابت» / «الساقط», permanent prestige |
| `boss_lines_seen` | Array[String] | Entry/death lines per king |

Rule, repeated because it is the game: **nothing in progression reads this table to decide what the player may do.** It only decides what the world *says* about what the player did.

*— Mehdi, for Lucas. القصة تتبع اللاعب.*

> **Language lock (Lucas, 2026-12-28):** all in-game Arabic is **فصحى (MSA)** — UI, dialogue, item lore, region/boss names. No Darija.
