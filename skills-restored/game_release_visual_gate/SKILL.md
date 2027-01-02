---
name: game_release_visual_gate
description: Verify build visually, as a new player, and on target device before calling ready; honest counts/estimates.
---

# Game Release Visual Gate — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Muse + Hajar (gate), Ilyas (build), Soufiane (MyAndroid tester)
- **Handover source:** HANDOVER §4: learned skill — reread before release work.

## Use when
Before any build is called ready/done/released, and before asking Hassan to spend data on a download.
## Gate checklist
- Fresh-install first launch verified on the exact packaged candidate (hash recorded), not just source.
- Play as a new player: title menu (live hub behind), naming, first minutes, HUD/controls reachable by thumb, Arabic text complete and right-aligned, nothing cut off/stretched/placeholder.
- Screenshot every UI screen (menu, HUD, inventory, dialogue, settings, pause, death/game-over); compare against intended design side by side.
- Ilyas builds → Soufiane tests on MyAndroid.org → Hajar PASS/FAIL with evidence; emulator limits stated honestly (emulator ≠ real phone).
- Honest tap counts, estimates, agent counts (active vs nominal); state file size before any download link; never claim installed/tested/shipped before it actually is.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
