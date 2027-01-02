---
name: hand-painted-animation
description: Painted animation frames/cycles keeping the hand-painted look consistent frame to frame.
---

# Hand-Painted Animation — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Art team Yasmina/Omar/Salma/Youssef/Zineb
- **Handover source:** HANDOVER §4 art team (2027-01-01 text-only): https://github.com/HiAPIAI/hiapi-hand-painted-animation-skill (MIT; upstream installer could recursively delete a destination — never run it; optional HiAPI key for lyrics/song only, never used).

## Use when
Fight/walk/idle cycles and boss animation in the painted style.
## Method
- Key poses first (anticipation/strike/recovery), then in-betweens; keep palette, contour and rim light stable across frames — no flicker/shimmer.
- Frame-count honesty: state frames delivered per cycle; richness gap vs ~200-frame reference is known — plan sheet generation + slicing + wiring explicitly if ordered.
- Consistent frame size/anchor, transparent PNG sheets, timing note for Amine; telegraphs readable at phone size.
- Never run the upstream installer; no HiAPI key/API use.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
