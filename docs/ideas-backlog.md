# Beyond the Veil — Ideas Backlog

**Ideas team: 10 agents** (gameplay, bosses, NPC/story, events, QoL, endgame, cosmetics, economy/crafting, exploration, wild-card). 50 ideas, ranked by **Value = Fun + Impact − Effort** (each 1–5; Effort 5 = hardest). All ideas obey the locked rules:

- **Pillar: the story follows the player** — zero story gates, any order, reactive not directive.
- **Fully offline**, single-player, no timers/FOMO/decay, no paywall/loot boxes.
- **Arabic فصحى مبسّطة**, RTL-first.
- **Cultural rules:** no shirk, no prophets, no worship/summoning of Jinn, no sacred text as loot/power; clay/iron humans vs smokeless-fire Jinn; الهمّاس tempts, never grants divine power.
- **Separation:** event/progression state in `ProgressionData`, dialogue/memory/rumor text in `NarrativeData`; progression never reads narrative.
- Rewards are lateral (side-grades, cosmetics, lore, shortcuts, hub growth) — never Seal Shards or mandatory power.

---

## Top 10 recommendations (build first)

### 1. عُروق تَتَنَفَّس — Breathing Veins (Events) · Fun 5 · Effort 2 · Impact 4
Harvesting a node sometimes awakens it: fight the Vein Guardian, quench it peacefully for rich yield, or listen to الهمّاس for cursed ore purified at the forge. Node stays as left; other nodes unaffected.
**Sketch:** 8% awaken chance on harvest (pity timer), reuse node sprite + pulse shader + existing monster AI with new skin; three interact verbs; cursed ore item + forge purification recipe; flags in ProgressionData, whisper lines in NarrativeData. Cheapest event, touches the core loop constantly.

### 2. مجلس الحكاية — The Hearth Retelling (Wild-card/NPC) · Fun 5 · Effort 3 · Impact 5
On returning to عَتَبَة الرَّماد, an NPC recounts your recent deeds as a folk tale; you respond humbly/boast/correct/stay silent, changing the tale, codex page, and sometimes earning a title («الحدّاد الذي عاد بلا سيف»).
**Sketch:** deed tags already tracked (kills, deaths, regions, weapon, sparing) → Arabic sentence templates with 3 narrator voices; choice writes NarrativeData only; title cosmetic. The pillar, literally.

### 3. همسٌ يمشي قبلك — The Whisper Walks Ahead of You (Wild-card) · Fun 5 · Effort 3 · Impact 5
Rumors about you travel between regions and mutate («الحدّاد يكلّم الوحوش»). They change greetings, prices, requests, children's games; confirm/deny/laugh/cultivate. No visible reputation meter.
**Sketch:** rumor tokens {deed, exaggeration, tone, region}; propagate on travel/rest; NPC greeting tables keyed by token; price modifier ±10% cap. Curiosity engine: *what are they saying about me over there?*

### 4. أين توقّفت؟ — "Where Was I?" Resume Card (QoL) · Fun 4 · Effort 2 · Impact 5
Returning after hours/days: calm Arabic recap — region, last activity, optional suggestion (never a forced marker), low-resource warnings; buttons متابعة / الخريطة / الحقيبة. Auto-pause+save on background/call/low battery.
**Sketch:** persist last_activity tag + timestamp in save; card on launch if gap >1h; suggestion from nearest undiscovered shrine/board task. Mobile-offline essential.

### 5. ناديا، خيّاطة الخرائط — Nadia the Map-Stitcher (NPC) · Fun 5 · Effort 3 · Impact 5
Hub cloth map gains a patch per region **in the order you first visited**; deep exploration = embroidered patch, rushing = plain; she comments on gaps.
**Sketch:** visit-order array + exploration % per region in save; hub prop swaps patch textures; dialogue lines per order pattern. Every player's hub literally looks different.

### 6. الحديد يتذكّر — The Iron Remembers (Wild-card/Crafting) · Fun 5 · Effort 2 · Impact 5
Named forged items earn epithets from meaningful deeds (spared enemy, king killed without healing, never sold), visible notches/inscriptions; NPCs recognize them; retire to forge wall or melt into an heirloom carrying one epithet.
**Sketch:** per-item deed counters + epithet table; name entry (Arabic keyboard) at forge; overlay decals; display wall slots in hub. Attachment without power creep.

### 7. صيّاد الأجراس الأعمى — The Blind Bell-Hunter (Boss) · Fun 5 · Effort 3 · Impact 4
Eyeless Jinn hunts by sound: sprinting/metal strikes draw lunges; phase 2 false echoes, phase 3 silent (watch ash/shadow). **Weakness:** throw scrap iron / strike hanging bells to lure it into walls, exposing the bell-core. Beatable without it.
**Sketch:** noise-radius system (move speed, attack type), lure item from scrap, arena bells as interactables, NPC hint line. Nydrax-grade movement boss, cheap AI.

### 8. صَقْل الطِّين والحديد — Clay-Iron Tempering (Gameplay) · Fun 5 · Effort 3 · Impact 5
Forge weapons with clay↔iron ratio: clay = stagger/spirit-resist, iron = speed/anti-Jinn burn but brittle vs Kings. Re-temper at any anvil; two presets swap mid-combat.
**Sketch:** temper value 0–100 per weapon in save; stat modifiers table; anvil UI slider; preset swap on weapon-switch button long-press. Build identity from gathering, minute one.

### 9. مَصائد الوَهَن — Weakness Snares (Gameplay/Bosses) · Fun 4 · Effort 3 · Impact 5
Track each King's weakness via environmental tells (footprints, scorch, shattered objects) in any order; craft a snare/bait forcing an exposed-weakness phase. Every King beatable without one.
**Sketch:** 3 tells per region (props + lore line), snare recipe per king, arena trigger zone; reuses existing weakness/stagger systems. Preparation as detective story.

### 10. وضع اليد الواحدة — One-Hand Mirror Mode (QoL) · Fun 4 · Effort 2 · Impact 5
Toggle mirrors HUD for left/right thumb independent of RTL text; larger targets in thumb arc; confirm actions anchor to chosen side.
**Sketch:** layout anchor flip for joystick/buttons (LTR-positioning lesson applies), settings toggle persisted; Soufiane screenshot both modes. Separates reading direction from motor comfort.

---

## Full ranked backlog (50)

| # | Idea | Category | Fun | Effort | Impact | Value |
|---|---|---|---:|---:|---:|---:|
| 1 | عروق تتنفس — Breathing Veins | Events | 5 | 2 | 4 | 7 |
| 2 | مجلس الحكاية — Hearth Retelling | Wild-card | 5 | 3 | 5 | 7 |
| 3 | همس يمشي قبلك — Whisper Walks Ahead | Wild-card | 5 | 3 | 5 | 7 |
| 4 | أين توقفت؟ — Resume Card | QoL | 4 | 2 | 5 | 7 |
| 5 | ناديا خياطة الخرائط — Map-Stitcher | NPC | 5 | 3 | 5 | 7 |
| 6 | الحديد يتذكر — Iron Remembers | Wild-card | 5 | 2 | 5 | 8* |
| 7 | صياد الأجراس الأعمى — Blind Bell-Hunter | Boss | 5 | 3 | 4 | 6 |
| 8 | صقل الطين والحديد — Clay-Iron Tempering | Gameplay | 5 | 3 | 5 | 7 |
| 9 | مصائد الوهن — Weakness Snares | Gameplay | 4 | 3 | 5 | 6 |
| 10 | وضع اليد الواحدة — One-Hand Mirror | QoL | 4 | 2 | 5 | 7 |
| 11 | غنائم واضحة — Shape-Coded Loot Vacuum | QoL | 4 | 2 | 4 | 6 |
| 12 | قتال بالضغط المستمر — Hold-to-Fight Assist | QoL | 5 | 3 | 5 | 7 |
| 13 | التشكيل عند الطلب — Tashkeel Reader + TTS | QoL | 3 | 3 | 5 | 5 |
| 14 | سلمى جامعة الرماد — Ash Collector jars | NPC | 4 | 2 | 4 | 6 |
| 15 | سالم العازف — Hub music layers per region | NPC | 4 | 3 | 5 | 6 |
| 16 | لينا طفلة الفانوس — reenacts your boss fights | NPC | 4 | 3 | 4 | 5 |
| 17 | أبو فهد كاتب الوعود — Promise Scribe ledger | NPC | 5 | 4 | 5 | 6 |
| 18 | ظل الحداد — The Smith's Shadow duel | Events | 5 | 4 | 5 | 6 |
| 19 | قافلة الرماد التائهة — Lost Ash Caravan grows hub | Events | 4 | 3 | 5 | 6 |
| 20 | مجلس البئر المنسية — Court of Forgotten Well | Events | 4 | 3 | 5 | 6 |
| 21 | غرسة الرماد — Ash Sapling per region | Events | 4 | 3 | 5 | 6 |
| 22 | حدادة المرايا — Mirror-Smith boss | Boss | 5 | 5 | 5 | 5 |
| 23 | ماحي الأسماء — Eraser of Names boss | Boss | 5 | 4 | 5 | 6 |
| 24 | أمير الطين المتصدع — Cracked Clay Prince | Boss | 4 | 3 | 4 | 5 |
| 25 | نساجة الخيوط الحديدية — Ironthread Weaver | Boss | 4 | 4 | 4 | 4 |
| 26 | نسج شظايا المهارة — Shard-Skill Weaving | Gameplay | 5 | 4 | 5 | 6 |
| 27 | عقود الرماد — Ash Contracts from your history | Gameplay | 4 | 4 | 4 | 4 |
| 28 | رنين الحجاب — Veil Resonance risk dial | Gameplay | 4 | 3 | 4 | 5 |
| 29 | القضمة أو المطرقة — playable Tree temptation | Endgame | 5 | 3 | 5 | 7 |
| 30 | ولادة الرماد — Echo Smith Rebirth | Endgame | 5 | 5 | 5 | 5 |
| 31 | أصداء الملوك — Echo Kings copy your build | Endgame | 4 | 3 | 4 | 5 |
| 32 | وجهان لأرض البوار — Two Faces of the Waste | Endgame | 4 | 3 | 5 | 6 |
| 33 | برج الحجاب remix rules — Veil Rules per run | Endgame | 5 | 3 | 4 | 6 |
| 34 | ثعلب الجمر الصغير — Ember Fox pet | Cosmetics | 5 | 3 | 4 | 6 |
| 35 | عباءة نساج الحجاب — region-shifting cloak | Cosmetics | 4 | 2 | 4 | 6 |
| 36 | مطرقة الحداد الأول — hammer skin + emote | Cosmetics | 4 | 1 | 3 | 6 |
| 37 | حصان عتبة الرماد — Ashen Steed mount | Cosmetics | 5 | 5 | 5 | 5 |
| 38 | صقر الحديد الصدئ — Rust-Iron Falcon pet | Cosmetics | 4 | 3 | 3 | 4 |
| 39 | وقود حي — Living Fuel (tome variants) | Economy | 5 | 3 | 5 | 7 |
| 40 | كيمياء متقلبة — Volatile Alchemy over-brew | Economy | 5 | 3 | 5 | 7 |
| 41 | سحر الهمس — Whisper Enchanting + Debt | Economy | 5 | 5 | 5 | 5 |
| 42 | بصمات المواد — Regional material side-grades | Economy | 4 | 3 | 5 | 6 |
| 43 | ذاكرة الحداد — Crafting unlocks memory fragments | Economy | 4 | 2 | 4 | 6 |
| 44 | منائر الرماد — Ash Beacons sketch landmarks | Exploration | 4 | 2 | 5 | 7 |
| 45 | الطرق المنسية — Forgotten Roads ring | Exploration | 5 | 3 | 5 | 7 |
| 46 | مقامات الحدادين الأوائل — First Smith shrines | Exploration | 5 | 3 | 4 | 6 |
| 47 | الطبقات الثلاث — Surface/Heights/Depths | Exploration | 5 | 5 | 5 | 5 |
| 48 | الظواهر الكاشفة — Revealing Phenomena | Exploration | 5 | 3 | 4 | 6 |
| 49 | الضيف العائد — Returning Guest vignette | Wild-card | 4 | 2 | 5 | 7 |
| 50 | عهود الضيافة — Hospitality vows per expedition | Wild-card | 5 | 2 | 4 | 7 |

\*Iron Remembers scores highest raw value; ranked #6 because Retelling/Rumors/Resume deliver pillar+retention sooner per integration risk. CEO may reorder.

## Notes / overlaps with current roadmap
- Veil Tower, staff/tome-fuel, enchantment risk, pets/mounts/cosmetics, map expansion already in v1.1 — ideas above extend them (Veil Rules, Living Fuel, Whisper Debt, Ember Fox, Ash Beacons) rather than duplicate.
- Whisper Enchanting must keep الهمّاس as tempter only: debt/events, never worship or power granted as blessing; cleansing via destroying item/contracts.
- Hospitality vows are personal conduct codes, explicitly not religious oaths.
- All NPC/event ideas: optional, walk-away-safe, no fail states, no NPC death/escort.
- Suggested sequencing: v1.2 = Top 10 items 1–6 + 10 (cheap, high identity); v1.3 = Bell-Hunter + Tempering + Snares + Forgotten Roads; later = Mirror-Smith, Echo Smith, Three Layers, Whisper Enchanting.
