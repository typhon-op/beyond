---
name: godot_master
description: Godot hub skill for the dev lead: integrate assets/systems, offline saves, playable builds.
---

# Godot Master — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Amine (Godot dev lead) + developer subs
- **Handover source:** HANDOVER §4 role skills (2026-12-28): Amine = godot_master. PLAYBOOK: Game Dev Agentic Skills, Godot hub; read only task-relevant references; skip multiplayer/server.

## Use when
Integrating designer/Nour/Mehdi/Hamza output into Godot 4.8; gameplay systems (movement, combat, harvest/craft, quests, inventory, progression); save/load; builds.
## Rules
- GDScript first; offline first — local saves survive crashes/updates (write temp, then replace, keep backup); zero connection needed; zero permissions.
- Strict `ProgressionData`/`NarrativeData` separation; progression never reads narrative/quest state.
- Integrate, don't silently work around bad assets — send specific fix requests back through Muse.
- Every build note: what changed, what to test, known-broken, export target. Organised scenes/scripts, no giant mystery scripts.
- Performance for mid-range phones: texture sizes, draw calls, load times; 30/60 FPS setting honoured.
- Read only task-relevant references (token discipline); skip multiplayer/server/web/XR.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
