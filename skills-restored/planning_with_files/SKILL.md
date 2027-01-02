---
name: planning_with_files
description: CEO planning with task_plan/findings/progress files; hooks/scripts only after review + approval.
---

# Planning With Files — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Muse (Head CEO) + sub-CEOs
- **Handover source:** HANDOVER §4: Muse CEO planning (task_plan/findings/progress); upstream hooks/scripts only after review + Lucas/Hassan approval. Charter OFFICE.md, playbook PLAYBOOK.md, plan files were in `~/workspace/graphic-design-office/` (not in this repo).

## Use when
Any multi-step cycle: plan, investigation, audit fixes, release.
## Method
- Keep three living files: `task_plan.md` (goal, split, definition of done, gates), `findings.md` (evidence, decisions), `progress.md` (done/blocked/next).
- Flow: sub-CEOs → team bosses → pipeline queues → single integration owner per system → batch reviews → candidate build → local tests/playtest/screenshots → Hajar gate → release.
- Parallel writers on shared files clobber: gate tests run sequentially on a frozen tree with isolated HOME/XDG; stage pushes from fresh branch copies.
- Report active vs nominal agent counts separately; never claim mass parallelism that did not happen.
- Checkpoint decisions in files so the next agent resumes exactly; concise evidence-based reports.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
