---
name: generate2dsprite
description: Sub-skill of Agent Sprite Forge: single sprites / sprite sheets.
---

# Generate 2D Sprite — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Art team (Yasmina/Omar/Salma/Youssef/Zineb), all agents
- **Handover source:** HANDOVER §4: sub-skill of agent-sprite-forge (https://github.com/0x0funky/agent-sprite-forge v1.1.3, MIT), text/index only.

## Use when
Characters, monsters, bosses, NPCs, props, icons — single sprites and animation sheets.
## Method
- Brief first: subject, size/frame, orientations (4), animations (idle/walk/fight minimum as briefed), palette/style spec, silhouette.
- Silhouette-first, readable at real size; consistent anchor (feet bottom-centre) and frame size, one row per animation, no padding drift.
- Animation richness is a known gap (bosses ~9 base frames vs ~200-frame reference): state frame counts honestly, never claim richness not delivered.
- Export transparent PNG sheets, Godot-ready naming; cross-check with another designer before delivery.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
