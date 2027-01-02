---
name: godot_audio_systems
description: Audio buses, positional audio, music crossfade, SFX pooling; OGG loops + WAV SFX.
---

# Godot Audio Systems — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Nour (sound lead) + 3 subs
- **Handover source:** HANDOVER §4 role skills: Nour = godot_audio_systems. PLAYBOOK: Game Dev Agentic Skills; AudioBus layout, 2D positional audio, music crossfade, SFX pooling.

## Use when
Wiring sound into Godot: buses (Music/SFX/UI), volumes, positional/ambient layers, combat/UI cues, loop points.
## Rules
- Everything has sound, including map and water (2027-01-01).
- Music/ambience OGG seamless loops with loop points marked; short SFX WAV, trimmed, normalised; 2–4 variations for repeated sounds.
- Deliver bus/volume suggestions for Amine; fade ambience by area/time; calm exploration vs combat intensity per track.
- Original or properly licensed audio only, sources noted; mobile-friendly file sizes.
- Hajar audits clipping, volume jumps, broken loops, missing sounds, file size.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
