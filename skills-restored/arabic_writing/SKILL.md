---
name: arabic_writing
description: In-game Arabic in clear smooth فصحى مبسّطة وسلسة; lore/tone standard STORY-AR.md.
---

# Arabic Writing — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Mehdi (story/lore/NPCs) + writer subs; Muse approves intro story
- **Handover source:** HANDOVER §4: Mehdi/story; in-game text فصحى only. PLAYBOOK: ahmeddabak/claude-arabic-writing, MIT, installed 2026-12-28 after security warning; MSA/فصحى only for in-game text.

## Use when
Dialogue, quest text, item/boss lore, UI strings, intro narration.
## Rules
- فصحى مبسّطة وسلسة — clear, smooth, readable on a phone; `docs/STORY-AR.md` is the lore/tone standard.
- Cultural rules strict: no shirk/polytheism, no prophets; الهمّاس original, never named Iblis in-game; clay/iron humans vs smokeless-fire Jinn.
- Reactive NPCs never gate progress; text must never imply a required order (story follows the player).
- Player name: Arabic letters only (Latin/digits/symbols rejected; empty → «حَدّاد الرماد»); HUD/dialogue use the chosen name.
- Deliver text as data Amine can drop in, not hard-coded strings; check right-aligned rendering in screenshots (LTR layout, never RTL layout_direction).
- Hajar/Mehdi cross-check: contradictions, references to things not in game, broken quest chains.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
