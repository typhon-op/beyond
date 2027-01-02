---
name: sfx-skill
description: Layered SFX: attack/body/weight/tail, variants, loops, loudness, provenance.
---

# SFX Skill — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Nour + 3 subs
- **Handover source:** HANDOVER §4 audio (2027-01-01 text-only): https://github.com/owoevan-dev/sfx-skill (MIT).

## Use when
Combat, harvest/craft, UI, footsteps, ambience one-shots and loops.
## Method (handover terms)
- Layer each cue: attack / body / weight / tail; variants for repeated sounds so loops don't annoy; seamless loops where needed.
- Loudness-normalised, trimmed, no clipping; WAV short SFX, OGG loops; clear names (`sfx/combat/sword_hit_01.wav`).
- Everything has sound, including map and water.
- Provenance record per sound: original/licensed source noted; no ripped game audio.
- Hajar audits clipping, jumps, broken loops, missing cues, mobile file size.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
