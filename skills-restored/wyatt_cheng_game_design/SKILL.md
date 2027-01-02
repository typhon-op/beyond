---
name: wyatt_cheng_game_design
description: Game-design lessons synthesised from Wyatt Cheng / candlesan reels, applied to Beyond the Veil.
---

# Wyatt Cheng Game Design — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Muse + all agents (design decisions, Hamza mechanics/bosses, Mehdi story)
- **Handover source:** HANDOVER §4: built from ~25 direct reel links Hassan/Lucas sent; reels not directly enumerable, synthesis from cross-posted summaries + his links; never copy captions/transcripts verbatim. Original zip was `~/workspace/custom-skills/wyatt_cheng_game_design.zip` (link expired 2026-12-31; no permanent link needed).

## Use when
Designing/reviewing combat feel, loot, bosses, difficulty, rewards, or playtest plans.
## Handover lessons to apply
- Responsive animation first: input must feel immediate; telegraph → dodge → punish.
- Loot and randomness with pity: variance is exciting, long dry streaks are not; guarantee progress (cf. برج الحِجاب guaranteed enchant once/run).
- Emotion-first boss design: each of the 18 bosses has a discoverable/exploitable weakness (optional, never a gate) and a unique mechanism; fun bar = "like the Nydrax fight in Curse of Aros".
- Armor formula / damage readability: numbers the player can reason about, difficulty from patterns not inflated HP.
- Magic Find / reward tuning, Bonus Act style optional high-reward content — optional, never gating.
- MDA thinking: state intended aesthetics, then dynamics, then mechanics; check the mechanic actually produces the feeling.
- Playtesting and teamwork: watch a new player, fix what they actually do; difficulty/audience fit for mobile thumbstick + hold attack.
## Output
A short design note: player emotion intended, mechanic, numbers, failure/pity case, how Hajar will verify it in playtest.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
