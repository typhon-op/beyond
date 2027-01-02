---
name: godot_rpg_stats
description: Attributes, levelling, modifiers, damage/armor formulas, balance tables.
---

# Godot RPG Stats — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Hamza + balance subs
- **Handover source:** HANDOVER §4 role skills: Hamza = godot_rpg_stats + godot_ability_system.

## Use when
Stats, levelling, loot rates, monster/boss numbers, currency/economy, balance simulation.
## Rules
- Deliver balance tables as data: HP/damage/speed/cooldowns, scaling per level/area, XP/loot rates; difficulty from patterns, not inflated HP.
- Soft difficulty only; any region/boss attemptable from minute one — numbers must not hard-gate by order.
- Currency: فلس الختم=1, درهم الختم=10, حلقة الجمر=100.
- Learn-by-doing/perks/respec references are feel only (Skyrim hybrid note) — never copy names/lore/code.
- Simulate before shipping numbers; Hajar audits exploits, one-shot unfairness, grind walls, soft-locks.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
