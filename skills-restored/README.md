# Beyond the Veil — Restored Agents & Skills

Created 2027-01-02 after Hassan ordered **"Same agents with same skills"**.

> **What this is:** restored-*equivalent*, text-only skill documents + the named-agent
> roster, derived **only** from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and
> `docs/PLAYBOOK.md` in this repo. The originals lived in
> `~/workspace/custom-skills/<name>/SKILL.md` on the previous machine and are **not**
> present here — only `100x_engineer` and `native_game_porting` exist in
> `~/workspace/custom-skills/` today, and neither is a Beyond the Veil game skill.
> Nothing here is copied upstream text. **No upstream scripts, hooks, installers,
> CLIs, MCP servers, models or API flows are included or authorised.** Upstream links
> are recorded for provenance / a future re-install decision only; fetching or running
> them needs Hassan's explicit approval and a fresh security review (the handover's
> own adaptation rule, learned after execution-risk blocks).
>
> **Not committed/pushed yet** — awaiting Hassan's order.

## Pillars override (every skill, always)

Fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time
2D 3/4 top-down, mobile, zero permissions. **The story follows the player, not the
opposite**: zero story gates, all regions open from minute one, any-order bosses,
any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData`
separation. In-game Arabic = فصحى مبسّطة وسلسة; LTR layout + right-aligned Arabic
text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets;
الهمّاس is original, never named Iblis in-game. Offline/single-player/Arabic/mobile
pillars override any skill advice. No paid API keys/external CLIs/spending without
Hassan's approval.

## Roster — same agents

Muse = Head CEO. Hassan = owner/founder (handover says Lucas; same owner role).
Moroccan first names only. Nominal roster once reached 3,792 on paper
(2026-12-29 doublings) + sub-CEOs; approved lean core ~96–192 active, rest reserve.
**Always report active vs nominal separately** — literal mass parallelism clobbers
shared files and burns budget. Flow: sub-CEOs → team bosses → pipeline queues →
single integration owner per system → batch reviews → candidate build → local
tests/playtest/screenshot cycle → Hajar gate → release. Gate tests run sequentially
on a frozen tree with isolated HOME/XDG; stage pushes from fresh branch copies.

### Core named agents

| Agent | Role | Skills (restored here) |
|---|---|---|
| **Yasmina** | Art/design — same role as Omar/Salma/Youssef/Zineb, divide batches in parallel (tiles/props/icons/bosses/portraits split in redesign) | agent-sprite-forge + 5 subs, generative-painting, hand-painted-animation |
| **Omar** | Art/design — same role, parallel packages | agent-sprite-forge + 5 subs, generative-painting, hand-painted-animation |
| **Salma** | Art/design — same role, parallel packages | agent-sprite-forge + 5 subs, generative-painting, hand-painted-animation |
| **Youssef** | Art/design — same role, parallel packages | agent-sprite-forge + 5 subs, generative-painting, hand-painted-animation |
| **Zineb** | Art/design — same role, parallel packages | agent-sprite-forge + 5 subs, generative-painting, hand-painted-animation |
| **Amine** | Godot dev lead — integrates assets/systems, offline saves, playable builds | godot_master, godotprompter |
| **Hajar** | QA/audit — independent PASS/FAIL release gate; independently audits controls/ergonomics | godot_testing_patterns, godot_debugging_profiling, game_release_visual_gate |
| **Nour** | Sound lead **+ 3 subs** — SFX, music, ambience, everything has sound | godot_audio_systems, sfx-skill, music-skill, agent-audio |
| **Ilyas** | Build/emulator tester — builds APK (Ilyas builds → Soufiane tests → Hajar gates) | godot_export_builds, godot_platform_mobile |
| **Mehdi** | Story/lore/NPCs — intro story with art team, Muse approves | arabic_writing, godot_dialogue_system, godot_quest_system |
| **Hamza** | Mechanics/monsters/bosses/skills — balance tables as data | godot_ability_system, godot_rpg_stats, wyatt_cheng_game_design |
| **Soufiane** | Dedicated MyAndroid.org tester — screenshots every UI screen, bug reports with evidence | game_release_visual_gate (tester side) |
| **Yassine** | Controls/HUD lead (took over 2026-12-29 after previous control lead judged poor) | godotprompter (UI/HUD), generate2dmedia |

All agents also: `wyatt_cheng_game_design`, `godotprompter` (index + only the
relevant sub-topic), `agent-sprite-forge` set as needed, `planning_with_files`
(CEO/sub-CEOs), `game_release_visual_gate` before any release claim.

### Sub-CEOs (under Muse, Head CEO)

Art/Premium · Engineering/Map · Design/Systems · Story/Events/Ideas ·
QA/Stability/Release. Every team has a boss/lead; teams get subs. Sub-CEOs get
Head-CEO skills: planning_with_files, quality gates, autonomy/reporting rules.

### Standing teams

- **Ideas team 20** — boss-fight research (100+ games), art hunts, brainstorms.
- **Reserve search agents 20+** — art sourcing, each a different source/path,
  license-verified.
- **Events team 20** · **stability team 20** · **touchscreen-controls team 30**
  (2026-12-29 expansions).
- Sprint/double expansions in OFFICE.md added named subs by role (designers,
  developers under Amine, QA under Hajar, audio under Nour, writers under Mehdi,
  balance under Hamza) with **same skills by role** — spawn teams with subs by
  default, lean core active, rest reserve. Deployment precedent: 9 teams in
  parallel for the v2.6 plan, 3 teams + subs for audit fixes.

## Skills restored here (26 SKILL.md)

For Muse + all agents: `wyatt_cheng_game_design`, `godotprompter`,
`agent-sprite-forge` + 5 subs (`generate2dsprite`, `video2dsprite`,
`generate2dmap`, `generate2dmedia`, `codeart2d`), `planning_with_files`,
`arabic_writing`, `game_release_visual_gate`.
Role skills: `godot_master` (Amine), `godot_audio_systems` (Nour),
`godot_ability_system` + `godot_rpg_stats` (Hamza), `godot_dialogue_system` +
`godot_quest_system` (Mehdi), `godot_export_builds` + `godot_platform_mobile`
(Ilyas), `godot_testing_patterns` + `godot_debugging_profiling` (Hajar).
Art team (2027-01-01): `generative-painting`, `hand-painted-animation`.
Nour + 3 subs (2027-01-01): `sfx-skill`, `music-skill`, `agent-audio`.

Each `SKILL.md` is concise, carries the restored-equivalent banner, owners,
handover source/upstream link, method/checklist, and the pillars override.

## NOT installed — do not claim these (handover §4)

- `beatra-ai/ai-sound-effects-generator-skill` — needs Beatra account/credits +
  ElevenLabs cloud.
- `SummerEngine/summer` — full engine/MCP/CLI ~660MB, sign-in/cloud credits.
- `OpenDCAI/GameFactory-3A` — framework + models/pipelines, third-party licenses.

Install only if Hassan explicitly approves those costs/risks. (So of the six audio
candidates considered, only sfx-skill, music-skill and agent-audio were installed.)

## Unrestorable from the handover alone

- The **original skill texts**: godotprompter's 60 sub-skills + 9 role prompts,
  sprite-forge internals, and every other upstream body — only the handover's
  one-line descriptions survive, so these files are equivalents, not originals.
- `wyatt_cheng_game_design` source reels/captions (never copied verbatim; zip link
  expired 2026-12-31) — only the lesson list in §4.
- Other custom-skills named in §4 but **not** in this restore order and also
  missing here: token optimizer/coach/dashboard, `fleet_auditor`,
  `resume_checkpoint`, `file_hosting_guest_transfer`, `improve_existing_app`
  (PolyForm Noncommercial note on token optimizer; no hooks/config edits without
  approval). Restore on Hassan's word.
- Blood language 0.0.30 toolchain/skill (`~/.blood/...`) — a tool, not a game
  skill; not present in this VM, not restored here.
- `~/workspace/graphic-design-office/` plan files (task_plan/findings/progress
  originals) — repo copies of OFFICE/PLAYBOOK exist in `docs/`, the office folder
  does not.
