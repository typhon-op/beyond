---
name: godotprompter
description: Index-first Godot guidance: load only the relevant sub-skill topic; skip multiplayer/server/web/XR.
---

# GodotPrompter — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Devs (Amine + subs), QA (Hajar), UI/HUD (Yassine), audio (Nour), animation/VFX, RTL, mobile build (Ilyas), optimization
- **Handover source:** HANDOVER §4: https://github.com/jame581/godotprompter v1.19.0, MIT, 60 sub-skills + 9 specialist role prompts, text-only, no SessionStart hook.

## Use when
Any Godot 4.8 implementation question: scenes, GDScript, UI/HUD, audio, animation/VFX, localisation/RTL, mobile export, optimisation, architecture.
## Method (restored)
- Load the index concept first, then **only** the one relevant sub-topic (token discipline, OFFICE GodotPrompter expansion 2026-12-29).
- Explicitly skip multiplayer/server/web/XR material — this game has none.
- Prefer GDScript; C# only with an approved reason (PLAYBOOK §5).
- Arabic UI: LTR layout + right-aligned text; never RTL `layout_direction`.
- Verify in the actual project (open, run, screenshot) rather than trusting generic advice; hand evidence to Hajar.
## Not restored
The 60 upstream sub-skill texts and 9 role prompts themselves — only this index-level equivalent. Re-installing upstream text needs Hassan's approval.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
