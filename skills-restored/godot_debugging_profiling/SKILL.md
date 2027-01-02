---
name: godot_debugging_profiling
description: Debugging/profiling: logs, FPS/memory/draw calls, root-cause before retest.
---

# Godot Debugging & Profiling — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Hajar + QA subs; Amine for fixes
- **Handover source:** HANDOVER §4 role skills: Hajar = godot_debugging_profiling + godot_testing_patterns.

## Use when
Crashes, parse breaks, performance drops, broken scenes/resources, save corruption.
## Rules
- Reproduce first, with logs; identify root cause before assigning fixes — if a cycle fails twice for the same reason, stop and report options (PLAYBOOK §3).
- Profile on target-class hardware/emulator honestly: FPS (30/60 modes), frame spikes, texture memory, draw calls, load times, battery.
- Check the packaged build, not only source: missing resources, wrong assets, placeholder art.
- Evidence in every report; retest the exact fixed candidate (hash) before PASS.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
