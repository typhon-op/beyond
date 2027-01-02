---
name: godot_ability_system
description: Abilities/skills: cooldowns, combos, skill trees/prerequisites, upgrade paths.
---

# Godot Ability System — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Hamza (mechanics/monsters/bosses/skills) + balance subs
- **Handover source:** HANDOVER §4 role skills: Hamza = godot_ability_system + godot_rpg_stats. PLAYBOOK: Hamza owns skills/skill trees (2026-12-28).

## Use when
Player abilities/spells (active+passive), skill trees/branches, unlocks, skill points, respec, synergies/builds.
## Rules
- No dead skills, no single mandatory build; early skills feel good on mobile (few buttons, clear effects).
- Respec possible offline without punishment that kills experimentation.
- Deliver skill sheets + tree maps as data for Amine (cooldowns/costs/scaling/prerequisites); designers make icons/VFX, Nour cast/impact sounds, Mehdi names/descriptions in lore voice.
- Abilities never become story gates: no required ability to reach a region/boss (story follows the player).
- Hajar audits broken combos, infinite loops, boss-trivialising skills.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
