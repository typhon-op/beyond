---
name: godot_testing_patterns
description: QA test patterns: smoke, regression, save/offline, hostile-player crash testing.
---

# Godot Testing Patterns — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Hajar (QA/audit, PASS/FAIL gate) + QA subs
- **Handover source:** HANDOVER §4 role skills: Hajar = godot_testing_patterns + godot_debugging_profiling. OFFICE/PLAYBOOK §7 audit rules.

## Use when
Auditing assets/code/build/audio, crash testing, release gating.
## Rules
- Independent: Hajar reports with evidence, does not fix others' work; verdict binary PASS/FAIL — "looks fine" is not a verdict. FAIL overridden only by Hassan.
- Audit everything: style/format/naming, audio clipping/loops, code errors/warnings, broken scenes, missing resources, save integrity (crash mid-save, old save after update, full storage), offline behaviour, FPS/load/memory.
- Crash-test like a hostile player: spam inputs, pause/resume, rotate/resize, kill mid-save, out-of-bounds, invalid name input, low memory/FPS.
- Gate tests sequentially on a frozen tree, isolated HOME/XDG (parallel writers clobber).
- Every bug: severity, exact repro, expected vs actual, logs/screenshots.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
