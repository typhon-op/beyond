---
name: agent-sprite-forge
description: Umbrella over 5 sprite sub-skills for designers/all agents; text/index only.
---

# Agent Sprite Forge (umbrella) — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Yasmina, Omar, Salma, Youssef, Zineb (art team) + all agents as needed
- **Handover source:** HANDOVER §4: upstream https://github.com/0x0funky/agent-sprite-forge v1.1.3, MIT, text/index only; Python deps numpy/Pillow/scipy were already satisfied. PLAYBOOK: in Muse, image/video generation uses Muse's media tools, not upstream API-key/CLI routes.

## Sub-skills (each restored separately in this folder)
`generate2dsprite` · `video2dsprite` · `generate2dmap` · `generate2dmedia` · `codeart2d`.
## Shared rules
- One shared style spec per batch (palette, proportions, lighting, size); consistency across the five designers beats individual flair (OFFICE/PLAYBOOK §4).
- Readable at real in-game size; 4 orientations (up/down/left/right) for every boss/NPC/mob/monster — locked 2027-01-01; 8 directions not ordered, do not start.
- Transparent PNG, consistent frame size/anchor, clear naming, `_v2` versions instead of silent overwrites.
- Original work only; hybrid references are systems/feel only — never copy art/names/lore/code. License-verified sources only for sourced art (see handover art-sourcing gates).
- Hand-painted look is the current direction (code-painted over existing geometry — say so honestly); boss quality reference is the approved boss look.
## Output
Engine-ready files + a note: what was made, file list, sizes/frames, anything unsure. Hajar audits style/format/readability.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
