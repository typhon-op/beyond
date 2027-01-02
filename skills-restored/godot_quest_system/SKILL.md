---
name: godot_quest_system
description: Quests/board tasks that never gate: progression independent of narrative state.
---

# Godot Quest System — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Mehdi + writer subs; Hamza for rewards balance
- **Handover source:** HANDOVER §4 role skills: Mehdi = godot_quest_system + godot_dialogue_system + arabic_writing.

## Use when
Quests, board tasks, radiant-style tasks, quest rewards/triggers.
## Rules
- Zero story gates: quests are optional content; progression never reads narrative/quest state (`ProgressionData`/`NarrativeData` separation).
- Any-order completion; any 3 of 6 Seal Shards unlock عرش الحِجاب regardless of quest state.
- Quest text فصحى, delivered as data with triggers Amine can wire; rewards balanced with Hamza (no mandatory grind).
- No broken chains: every quest completable whenever taken, no required item the player cannot yet have.
- Hajar audits chains, soft-locks, and gating-by-accident.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
