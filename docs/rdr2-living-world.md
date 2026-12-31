# RDR2 Living World — Research & Adaptation for Beyond the Veil (ما وراء الحِجاب)

**Events/Ideas team research, 2026-12-29. Order: how Red Dead Redemption 2 made the world feel alive, adapted original to our offline 2D Arabic ARPG. No copying names/art/lore/dialogue — systems and principles only.**

Constraints honored throughout: story follows player, zero story gates, fully offline, Arabic فصحى مبسّطة RTL, no shirk/prophets, ProgressionData/NarrativeData separation (choices/rumors = narrative, loot/XP = progression), mobile performance (chunk culling, AI sleep), no FOMO/daily locks.

---

## 1. How RDR2 actually does it (research summary)

1. **NPC daily schedules:** townsfolk/shopkeepers/workers move home→work→social→bed on a clock; saloons fill evenings, empty by midnight; even road strangers have destinations if followed. The world persists whether observed or not.
2. **Recognition & memory:** NPCs remember greet/insult/robbery days later, flee/alert/duel; saved strangers reappear in town and pay you back; shopkeepers scold you with bandages after a robbery.
3. **Honor system:** one visible morality axis feeds dialogue, discounts, outfits, endings; helping strangers raises it, harming innocents lowers it.
4. **Witness/bounty chain:** crimes need a witness who must reach law; you can intercept/intimidate; bounty scales, hunters ambush days later.
5. **Random encounters:** grey-dot stranger set-pieces (snakebite, trap, escort, ambush, duel, camp stranger) — ignorable, honor-reactive, some pay back later. World doesn't wait: events trigger without player involvement.
6. **Ecosystem:** ~200 species, predators hunt prey, scavengers circle carcasses, corpses rot and attract predators, animals behave by time/weather/habitat, endangered species can be wiped out.
7. **Contextual reactivity:** NPCs comment on clothing, dirt/blood, carried carcass/body, drawn weapon, weather; greet/antagonize anyone; camp members comment on chores/clothes/dog.
8. **Camp as home:** gang members eat/sleep/work/sing, request items, react to your contributions; ledger upgrades unlock fast travel; chores are optional but noticed.
9. **World changes over time:** NPCs fell trees, build shops/homesteads; newspapers report your actions; hair/beard/weight/dirt persist on the hero; horse bonding (feed/brush/pat) raises bravery/whistle range/moves; meat rots, guns tarnish without cleaning.
10. **Diegetic discovery:** distant smoke, gunshots, circling vultures guide instead of icons; limited fast travel forces traversal and serendipity.

Sources: DualShockers RDR2 systems/details/NPC reactions, SegmentNext random encounters guide, LootMapped payback encounters, Luviah details dossier (see parent report links).

**Key lesson for us:** aliveness ≠ simulation depth. It's (a) routines you can *see*, (b) memory of *you*, (c) consequences that *return later*, (d) nature acting *without you*. All four are cheap in 2D with tables + timers.

---

## 2. Ranked adaptations (Effort/Impact)

Effort: S = data/lines only, M = one modular `_lw_` system, L = cross-system. Impact 1–5.

| # | Idea (Arabic name) | RDR2 principle | Our adaptation | Effort | Impact |
|---|---|---|---|---|---|
| 1 | **جداول أهل العتبة** Hub schedules | Daily routines | Hub NPCs (رَاسِف، قَطِير، بَرْبُور، شُعَاع + market folk) walk waypoint loops by in-game phase (dawn/work/evening/night): قَطِير forge→market→shrine, بَرْبُور leaves hub dawn returns dusk with catch, شُعَاع stall opens/closes (stock rotates, never hard-locks: night = +20% price via lantern boy). Services stay available (zero-gate): schedule changes *where/who*, never *whether*. | M | 5 |
| 2 | **ذاكرة الوجوه** Face memory | Recognition/memory | Per-NPC narrative flags: greeted/helped/robbed/ignored counts; greeting lines escalate (stranger→known→friend→wary), prices ±5–10%, saved event NPCs reappear at hub/market days later paying item/discount (payback loop). | S–M | 5 |
| 3 | **سمعة الحداد** Smith's Reputation (not Honor clone) | Honor | Two-axis reputation: **الرحمة** (mercy: help/heal/spare) vs **الهيبة** (dread: rob/threaten/listen to الهمّاس). No good/evil meter UI bar — shown via titles, greetings, prices, event variants. Both axes unlock lateral rewards (mercy: gifts/secrets; dread: fear discounts/cursed stock). Never gates story. | M | 5 |
| 4 | **همس يمشي قبلك** Rumors walk ahead | Newspapers/witness | Deeds write rumor entries that mutate per region (already in ideas-backlog #3): arrive in a kingdom and NPCs greet you by a distorted version of your last boss/event deed; board prices/requests shift. Witness variant: rob caravan → survivor reaches hub → شُعَاع prices up until you pay restitution or wait. | M | 5 |
| 5 | **دورة الوحوش** Monster ecology | Ecosystem | Monsters interact without player: predators hunt prey mobs, scavengers circle ash-piles/corpses, herds migrate between sub-areas by phase, region apex sleeps at den by day. Kills leave scent: predator ambush chance near fresh kills; carcass loot decays in quality over minutes (fresh→stale), never punishes hard. | M | 4 |
| 6 | **مجلس الرماد** Ash Council (camp) | Camp life | Hub hearth circle evenings: NPCs gather, eat, argue, retell your deeds (مجلس الحكاية), request small items (fetch quests with memory), pet/mount present. Contribute food/materials → hub visibly improves (lanterns, stalls, banners — cosmetic + stock). Optional, noticed, commented. | M | 4 |
| 7 | **طقس حيّ** Living weather | Weather reactivity | Region weather states (ash wind, rain, heat haze, frost, lightning already) affect NPCs (shelter, hoods), monsters (spawn mix), fishing (rain = better), gathering (wet wood worse, storm ore charged), travel speed. Forecast via رَاسِف/sky tint, never blocks. | M | 4 |
| 8 | **تعليقات السياق** Context barks | Contextual dialogue | NPC bark table keyed by state: hero HP low, carrying shard, void lantern, mount/pet type, outfit, region hazard gear missing, weapon element, time phase, weather, reputation axis. One line, Arabic, cooldown per NPC. Cheapest aliveness per line written. | S | 4 |
| 9 | **غرباء الطريق** Road strangers+ | Random encounters | Extend random-events.md director: payback strangers (heal now → reward later in town), duel challenger who remembers unpaid wager, lost traveler who becomes hub resident, campfire stranger who shares lore/rumor. Grey «!» marker, ignorable, no honor loss for ignoring (offline-friendly divergence from RDR2). | S–M | 4 |
| 10 | **أثرك في العالم** Your footprint | World changes | Persistent visible traces: footprints/ash trail fade, felled trees stay stumps then regrow, mined veins scar, your lit shrines gain offerings, hub map cloth patches (ناديا), boss arenas keep scorch/ice marks, named weapon epithets recognized. Save = small flag/coordinate lists, chunk-culled. | M | 4 |
| 11 | **رابطة المطية** Mount/pet bond+ | Horse bonding | Feed/brush/rest at stable raises bond: whistle range, stamina, bravery (won't flee ambush), cosmetic moves. Pet bond: tricks, warning radius. Neglect = neutral, never death/punishment spiral. | S | 3 |
| 12 | **صيانة العدة** Gear upkeep (soft) | Gun cleaning/rot | Weapons dull after heavy use (-5% until whetstone at قَطِير/shrine, cheap), food freshness tiers, lantern oil. Friction kept tiny and optional-feeling; CEO/Hajar may cut if annoying in playtest. | S | 2 |
| 13 | **دخان بعيد** Distant signs | Diegetic discovery | Smoke columns, bell tolls, bird flocks, light shafts mark events/sub-areas before minimap dot; audio cues directional. Reduces icon-chasing, fits exploration. | S | 3 |
| 14 | **سوق يتنفس** Breathing market | Economy life | شُعَاع stock/prices drift by region events (caravan arrived = cheap, migration = meat cheap, storm = tomes up), displayed as Arabic market gossip line. Bounded ±25%, no arbitrage loops (board ≥1.5× sell rule kept). | S–M | 3 |
| 15 | **أهل يبنون** Builders | World sculpting | Over playtime, hub/outer shrines gain props (stall, fence, lantern row) tied to board tasks done in that region — world visibly prospers because of you. Pure cosmetic + stock. | M | 3 |

---

## 3. Implementation sketch (modular `_lw_`)

- **Clock:** reuse phase system (dawn/day/dusk/night) or add lightweight world clock advancing in real time, paused in menus; schedules = waypoint tables per NPC per phase, lerp-walk, AI sleep off-chunk (existing culling).
- **Memory:** NarrativeData `npc_memory{id:{greet,help,harm,last_phase}}`, `rumors[]`, `reputation{mercy,dread}` — narrative only; prices/discounts read via progression-safe service layer (progression never reads narrative: discounts applied at shop UI layer, documented exception or mirror counters in ProgressionData at write time).
- **Ecology:** monster table gains `prey_of/predator/scavenger` tags; director ticks every 5s in active chunks only: predator targets prey, scavenger circles corpse points, herd anchor drifts.
- **Barks:** `barks.json` Arabic lines keyed by condition tags; NPC picks highest-priority unseen, cooldown 60s.
- **Save:** v9 fields with defaults + migration + corrupt sanitize (pattern from v7/v8).
- **Tests:** schedule phase positions, memory escalation, payback spawn, reputation price bounds, ecology predator-kill without player, bark priority/cooldown, weather modifiers, save migration. Soufiane screenshots hub at 4 phases; Hajar perf gate (active-chunk only).

## 4. Sequencing recommendation

- **v1.2 quick wins:** #8 barks, #2 face memory, #9 payback strangers, #13 distant signs, #11 bond+.
- **v1.2 core:** #1 hub schedules, #3 reputation, #4 rumors.
- **v1.3:** #5 ecology, #6 Ash Council, #7 weather, #10 footprint, #14/#15 market/builders.
- **Cut/optional:** #12 upkeep only if playtest loves friction.

## 5. Anti-patterns (do not import)

No wanted/bounty punishment spiral (witness = rumor/restitution only), no honor loss for ignoring events, no shop hard-closing, no permadeath pets/mounts, no weight/dirt stat punishment, no limited fast travel removal (shrines stay), no daily/FOMO timers.
