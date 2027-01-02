---
name: godot_platform_mobile
description: Mobile platform fit: touch, safe areas, performance, offline behaviour.
---

# Godot Platform Mobile — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Ilyas; Yassine controls/HUD; Hajar ergonomics audit
- **Handover source:** HANDOVER §4 role skills: Ilyas = godot_platform_mobile + godot_export_builds.

## Use when
Phone fit: screen sizes/aspect, notches/safe areas, touch controls, pause/resume, performance feel, airplane-mode.
## Rules
- Thumb-reachable controls, multi-touch move+attack, touch targets ≥48px, readable Arabic text at phone size, nothing cut off.
- 30/60 FPS choice in settings; smooth on mid-range phones; watch texture memory/draw calls/battery.
- Fully offline: airplane-mode behaviour identical; saves intact after background/kill.
- Emulator evidence with honest limits — an emulator is not a real phone; device proof labelled as such.
- Report UI differences with screenshots vs intended design; Ilyas reports, owners fix, Ilyas rebuilds/retests.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
