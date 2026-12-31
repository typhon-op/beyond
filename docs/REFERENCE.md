# Reference Study: Curse of Aros (studied 2026-12-28)

Lucas's instruction: get the most from Curse of Aros as reference, using its wiki and the GitHub skills calculator. Our game stays **fully offline** and **original**: we take systems, structure, and feel — never its art, names, lore text, or exact content. Rename everything, redraw everything, rewrite everything.

Sources: curseofaros.wiki (Skills, Equipment, Updates, overview), github.com/oxinix/CoA skills calculator (data tables read as text; source: wiki), store listings/reviews.

## What the reference game is
- 2D pixel MMORPG, mobile + PC, top-down, compact persistent world, short or long sessions.
- Core loop: **fight, harvest, craft, trade, repeat** — grind-heavy progression, rare drops, boss hunts.
- Simple controls: virtual thumbstick + hold attack button; tap-to-target for magic.

## Systems worth taking (adapted offline)
1. **Independent skill levels** — everything trains separately:
   - Combat: Melee, Magic, Ranged (combat level = sum). Classes are equipment-driven, switchable, not locked.
   - Gathering: Mining, Woodcutting, Fishing (Farming planned).
   - Artisan: Smithing, Crafting/Carving, Cooking, Alchemy, Spellbinding/Tailoring.
   - Gathering feeds artisan feeds combat gear: mine→smith weapons/armor, chop→carve, fish→cook food that heals.
2. **XP curve**: one shared table for all skills, cap 120, steep exponential (~+15%/level; level 50 ≈ 276k XP, level 100 ≈ 1.13B). Offline adaptation: keep the shape, soften the top so a single player can finish without MMO grind. Hamza owns our curve.
3. **Tiered unlocks every 5–10 levels**: new ore/fish/log tiers with rising XP per action (10 XP at level 1 → tens of thousands at 95+). Tools gate tiers (better pickaxe/axe/rod = faster + higher tiers).
4. **Stats**: Accuracy, Strength, Defense, HP; equipment adds flat bonuses per tier (weapon tiers at levels 1/10/20/.../95, prices scaling hard). Skilling gear and capes exist too.
5. **Magic as ammunition**: tomes (Fire/Nature/Curse/Ice) consumed per cast; matching staff+tome gives accuracy/damage buff and chance to not consume. Spellbinding crafts tomes — artisan skill feeds combat.
6. **Monsters & bosses**: weak bats → shadow dragon; bosses with mechanics, pets/cosmetic drops, duplicate-protection on boss loot rolls, event bosses, XP-loss on death (softened over time).
7. **Tasks**: bulletin board with 5 tasks at a time, take all, kill/gather objectives for bonuses — our offline quest engine seed (Mehdi).
8. **Economy/inventory**: 36-slot inventory, bank, merchant buys almost anything, gold + premium shards for cosmetics, pets (vanity, rare drops/eggs).
9. **World**: multiple regions/biomes (desert Shadowdune etc.), dungeons, town square hub, teleporters, hidden digging spots (spades → mounds), rare resource spawns, live events.

## What we deliberately change (offline + our edge)
- No PvP, clans, chat, trading, highscores, premium currency pressure, or other players. Replace social hooks with **story, NPCs, and quests** — the reference's most common player complaint is lack of story/quests, which is exactly Mehdi's job. That's our differentiator.
- Grind tuned for one player: faster early levels, meaningful rare drops without weeks-per-level.
- Bosses designed for solo: telegraphed patterns (Hamza), not group DPS checks.
- Add what players ask for there: world map/minimap, tool slots, unique drops per monster, secret areas/bosses.
- All names, places, monsters, items, art, music, and lore are ours.

## Per-agent takeaways
- **Hamza**: skill list/structure, XP curve shape, tier tables, stat model, tome-ammo magic, boss loot duplicate-protection. Calculator data = balance reference, not copy-paste numbers.
- **Mehdi**: task board → quest system; fill the story/NPC gap; region/biome structure with our own lore.
- **Designers**: pixel top-down readability, tiered gear silhouettes, biome palettes, pet/cosmetic appeal — original art only.
- **Amine**: thumbstick + hold-attack controls, tap targeting, 36-slot inventory, bank, offline save.
- **Nour**: biome ambience + boss themes; short-session-friendly loops.
- **Ilyas/Hajar**: mobile UI simplicity is the bar; audit grind pacing and save integrity.

## Open item
Lucas shared a gofile link (2026-12-28) that could not be opened from here. Ask Lucas what's inside or to upload it directly before using it.
- Gofile link contents (Lucas, 2026-12-29): Curse of Aros APK Lucas tried to make offline, given as reference. Study systems/feel only; do not copy assets/code/names.
