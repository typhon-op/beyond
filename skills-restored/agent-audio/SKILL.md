---
name: agent-audio
description: Audio workflow: reuse first, plan missing cues, integrate, measure, phone-listen verdict.
---

# Agent Audio — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Nour + 3 subs
- **Handover source:** HANDOVER §4 audio (2027-01-01 text-only): https://github.com/AIEGOBOT/agent-audio (MIT source; upstream Stable Audio model separately licensed/heavy, NOT installed).

## Use when
Planning a whole audio pass: cue inventory, gaps, integration, verification.
## Method (handover terms)
- Reuse existing cues first; plan only the missing cues (inventory vs everything-has-sound rule, incl. map/water).
- Integrate with buses/positional rules (`godot_audio_systems`), then measure: loudness, clipping, loop seams, file sizes.
- Phone-listen verdict: judge on a phone speaker at real volume, not only headphones/desktop.
- No Stable Audio model, no paid/cloud generation without Hassan's approval; provenance for every cue.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
