# HANDOVER — Next Muse, resume exactly here

Written 2027-01-02 at Lucas's order: "Push also a handover to next muse with every
agent we have and his installed skills links and what they learned and everything
so next muse can resume exactly with same resources."

No secrets in this file. Never add keystore passwords, API keys, tokens, or
private emails/IDs to it or to the repo.

---

## 1. Who / how to work with Lucas

- Owner/founder: **Lucas** (address him "boss" / رئيسي). Company: **TYPHON**.
  Muse is **Head CEO** of his agent game studio. He likes the studio fiction,
  kept light and respectful, never replacing honest status.
- He directs with short orders, rapid questions (progress %, agent counts, ETA,
  "do we have X?"). Answer **Lucas first**, short and plain, before team reports.
  Match his language message by message (mostly simple English; Arabic for
  story/lore; French when he switches for the attestation app). Don't correct
  his spelling. When he asks for a link, type the plain full URL as text.
- **Full autonomy** (2026-12-29, reaffirmed 2026-12-30): anything needing his
  approval, Muse decides — do not ask him to approve routine work, including
  approval cards. Direct the team, report results/blockers. Honest limit:
  some system approval/login cards can only be tapped by Lucas himself; state
  that once, plainly, as a system tap only he can make, keep other work going,
  and give exact tap counts only when verified (wrong tap counts burned trust
  on 2026-12-31; a bulk archive push = one tap per chunk commit).
- Standing order: **"Fix remaining, always fix remaining until everything is done."**
- **Quality wins over speed.** Final APK ≥99% final-release, premium/AAA bar.
  Never call a build final/premium from smoke-test counts. Lucas's device
  verdict outranks automated tests. Last device verdict: v2.1.9 "looks like a
  prototype" (2026-12-29). No build since has his verdict.
- When he asks "honest?" / "rate it", give a real judgment first, then execute
  his decision. Own mistakes plainly; that has worked every time.
- When he says Stop / "Stop answer first": stop everything, answer, resume
  only when he restarts it.
- Report agent counts honestly: **active now vs nominal roster on paper**.
  He challenged that gap repeatedly. Default to visible **teams with subs**,
  not one integrator (2027-01-01: "Make them teams like before", "Give them
  their subs").
- Estimates: always with scope, bottleneck, missing proof. Never shrink an
  estimate silently; say what changed.
- Pictures: **do not send Lucas pictures unless he explicitly asks.**
  Reference pictures go to the team only. Caps when he does ask: screenshots
  ≤256KB each, logo <100KB, boss-art ≤300KB, review videos as he specifies
  (intro review <500KB, original left uncompressed).
- Uploads: **only when Lucas asks, to the host he names. Never MediaFire**
  (for game uploads). Muse links expire, anyone with link can access.
  Sole standing exception: at 95% usage, upload current APK + sources +
  handover/all files to muse.ai (usage watcher every 10 min; restart after
  the 2026-12-29 stop was never confirmed — check before relying on it).
  For a new host, check signup/email requirement first instead of trying
  hosts one by one (SwissTransfer/WeTransfer/Smash all required sender email).
- WasmDroid = his free no-signup browser emulator for APK startup/grey-screen
  checks. No WasmDroid cards to Lucas; keep screenshots ready only if he asks.
  He skipped the v2.2.0 retest ("Skip wasmdroid", 2026-12-30).
- Phone test: he ordered it skipped for the v2.6 and improvement plans in
  favour of automated smoke tests (2027-01-01/02). That is **not** a device
  verdict and does not prove feel/FPS/thermals/fun. Don't keep presenting a
  phone gate/test sheet as his next step unless he asks; gates G1–G4 (below)
  remain open evidence gaps.
- Short messages can be questions, not orders. If ambiguous, answer/confirm in
  one line before building. When improving something he already has, inventory
  and preserve the original first, then add (attestation-app lesson).

## 2. The game — locked design

**Beyond the Veil (ما وراء الحِجاب)** — fully offline, single-player, Arabic RTL
dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down combat/harvest/
craft like Curse of Aros. NOT turn-based, NOT isometric, no server/accounts/
multiplayer. Package `com.lucas.beyondtheveil`, arm64-v8a, minSdk 24,
targetSdk 36, **zero permissions**, release-signed.

- Pillar (Lucas's words): **the story follows the player, not the opposite.**
  Zero story gates; all regions open from minute one; soft difficulty only;
  any-order bosses; **any 3 of 6 Seal Shards unlock عرش الحِجاب**; reactive
  NPCs never gate progress. Strict `ProgressionData`/`NarrativeData`
  separation — progression never reads narrative/quest state.
- In-game Arabic: clear smooth **فصحى مبسّطة وسلسة**; `STORY-AR.md` is the
  lore/tone standard. Godot controls: **LTR layout + right-aligned Arabic
  text; never set Control `layout_direction` to RTL.**
- Cultural rules strict: **no shirk/polytheism, no prophets.** Clay/iron
  humans vs smokeless-fire Jinn. الهمّاس (the Whisperer) is original, never
  named Iblis in-game.
- Plot: ordinary human smith, amnesiac, pulled by الملك السابع through
  الحِجاب العظيم into أرض المَارِج (Jinn cannot forge cold matter), wakes in
  عَتَبَة الرَّماد (hub). Six regional kings hold Seal Shards; seventh piece
  became the throne. Every king's promise from الهمّاس was kept — and was the
  trap. Endgame: شجرة الرماد الخالد (Tree of Eternal Ash); Refusal/Steadfast
  → أرض البوار, forge مسمار الختم, reseal, go home; Acceptance/Fallen → eat
  fruit (3s hold), Mark of the Fruit, Rebirth NG+; converge by refusing in a
  later cycle. Permanent first title: الثابت or الساقط.
- 7 kingdoms/bosses: وادي الجَمْر/حارس الجسر · غابة العُتْمَة/نسّاج الظلّ ·
  سَبْخَة النُّحاس/الغوّاص · صحراء الصَّهْد/المارِد · مرتفعات الحديد/البنّاء ·
  أطلال المدينة الغارقة/كاتب العهد · عرش الحِجاب/الملك السابع.
  Plus قلب الجذر, الملك المتكبّر, قابض الرماد, and 8 wardens: حارس السديم,
  أمير الملح, سيّدة القصب, حدّاد القمم, كاتب الآبار, حارس الشرفة, قاضي المدّ,
  جذر البوار. 18 bosses total, each with a discoverable/exploitable weakness
  (optional, never a gate) and a unique mechanism. Fun bar: "like the Nydrax
  fight in Curse of Aros."
- No character creation. Fixed smith named by player in **Arabic letters
  only** (Latin/digits/symbols rejected; empty → «حَدّاد الرماد»; rename in
  settings; HUD/NPC dialogue use the name).
- TYPHON dragon logo/boot splash: TYPHON only, no game name; fire animation
  first in-game, skippable. Lucas overrode a plan that removed it: "Keep Typhon."
- Title menu shows live hub world behind it, slow camera pan. Settings:
  **30/60 FPS choice**, language toggle (Arabic default), accessibility panel.
- Intro: cinematic Seal Shards short film, kings move and speak, no mention
  of player's role, approved Arabic voice raw/unshifted, 1280×720 24fps 41s
  `game/assets/video/intro.ogv`. **Keep original** (2027-01-02: "Skip making
  intro video keep original" — two Blood-language remakes rejected, previews
  only in `~/workspace/blood-intro*`, never integrated).
- Currency (Jinn guide, 2026-12-30): فلس الختم=1, درهم الختم=10, حلقة الجمر=100.
- **4 orientations** (up/down/left/right) for every boss/NPC/mob/monster —
  locked 2027-01-01 after Lucas: "Why if they move up?" 8 directions was
  discussed 2027-01-02 (he asked, Muse agreed smoother diagonals) but **not
  ordered** — don't start it without his order.
- **Everything has sound**, including map and water (2027-01-01).
- Achievements: 12, offline. Shops exist (see audit fixes §8).
- Hybrid references (systems/feel only — never copy art/names/lore/code):
  Curse of Aros (thumbstick+hold attack, tiered gather→craft, tomes as staff
  fuel, board tasks), Elden Ring (any-order bosses, shrines, item lore,
  telegraph/dodge/punish), Skyrim (learn-by-doing, perks, radiant board,
  respec), Vampire's Fall (weapon families, anvil upgrades, Brutals; VF2
  painted world-art direction), Metin2 Demon Tower → برج الحِجاب (9 floors,
  guaranteed enchant once/run), RDR2 living world, Zelda ALttP (boss lairs),
  Diablo II intro structure only (remake cancelled).
- Jinn world guide: Lucas sent Gemini share
  https://share.gemini.google/aAG1TaApSFa6 («دليل تصميم عالم الجن المستقل»,
  13 sections) and ordered the world changed to match + expand, currency
  changed, art/sprites to fit. Reference: `JINN-WORLD-GUIDE-REF.md`,
  expansion `JINN-WORLD-EXPANSION.md`, data `game/data/jinn_world.json`.
  Perpetual dusk, ash/black-sand, copper/bronze/basalt/black-marble, sealed
  doors/covenants, incense, smokeless-flame classes (no European devil imagery).
- Art sourcing method (Lucas, 2026-12-30, supersedes original-art-only):
  ideas team (20) + reserve agents (20+) search maximum different
  open-source/free-license sources, each a different path, license-verified,
  only the best that fits the game, beats current art, fits Jinn guide.
  Shortlists: `assets-open-source/BEST-SHORTLIST.md`,
  `assets-open-source-wave2/SHORTLIST.md` + `LICENSES.md` in both. License
  gates: CC-BY needs credits (in NOTICE); some LPC = CC-BY-SA (share-alike
  decision needed); CraftPix/Sova never raw in source bundles (CraftPix no
  AI use); Unity/Fab Restricted/Companion/UE-Only rejected.
- Art direction now: hand-painted look (2027-01-01 redesign, 2,602 images
  repainted over existing geometry — code-painted, not literal human
  painting; say so honestly). Boss look Lucas loved ("Damm insane I love")
  is the quality reference: `QUALITY-REFERENCE-BOSSES.jpg`. 5 cartoon-flat
  species redesigned with new silhouettes. Sprite counts (2027-01-02):
  46 sheets, 3,437 sprite PNGs; hero 64 fight frames; first boss حارس الجسر
  21 v04 frames; bosses ~9 base frames each + directional. Lucas compared
  against a ~200-frame reference sheet and was disappointed ("Dammit") —
  frame-count/animation richness is a known quality gap; generating
  ~200-frame sheets per boss + slicing + wiring was the discussed route.

## 3. Team roster — every agent, role, subs

Muse = Head CEO. Lucas = owner/founder. Nominal roster reached **3,792**
(2026-12-29 doublings) + sub-CEOs; Lucas approved lean core ~96–192 active,
rest reserve; later "use reserves / maximum needed / 100×" — Muse reported
nominal on-paper scale-up, maximum *useful* active team in practice (literal
mass parallelism clobbers shared files and burns budget). Always report
active vs nominal separately. Flow: sub-CEOs → team bosses → pipeline queues
→ single integration owner per system → batch reviews → candidate build →
local tests/playtest/screenshot cycle → Hajar gate → release. Parallel
writers on shared files caused clobbers/parse breaks repeatedly: **gate tests
run sequentially on a frozen tree with isolated HOME/XDG**; stage pushes from
fresh branch copies so parallel unpushed work isn't swept in.

### Core named agents (Moroccan first names only, Lucas's request)
- **Yasmina, Omar, Salma, Youssef, Zineb** — art/design team, same role,
  divide in parallel (tiles/props/icons/bosses/portraits split in redesign).
- **Amine** — Godot dev lead.
- **Hajar** — QA/audit, PASS/FAIL release gate; independently audits controls.
- **Nour** — sound lead, **+ 3 subs** (Lucas, 2027-01-01).
- **Ilyas** — build/emulator tester (Ilyas builds → Soufiane tests → Hajar gates).
- **Mehdi** — story/lore/NPCs (intro story with art team; Muse approves).
- **Hamza** — mechanics/monsters/bosses/skills.
- **Soufiane** — dedicated MyAndroid.org tester.
- **Yassine** — controls/HUD lead (took over 2026-12-29 after Lucas judged
  previous control lead poor).

### Sub-CEOs (under Muse)
Art/Premium · Engineering/Map · Design/Systems · Story/Events/Ideas ·
QA/Stability/Release. Every team has a boss/lead; teams get subs.

### Standing teams
- **Ideas team 20** (boss-fight research 100+ games, art hunts, brainstorms).
- **Reserve search agents 20+** (art sourcing, each a different source/path).
- Events team 20 · stability team 20 · touchscreen-controls team 30
  (created in the 2026-12-29 expansions).
- Deployment precedent: 9 teams in parallel for the v2.6 plan (F/L tasks),
  3 teams + subs for audit fixes. Spawn teams with subs by default.

Charter `OFFICE.md`, playbook `PLAYBOOK.md`, plan `task_plan.md`,
`findings.md`, `progress.md` (all in `~/workspace/graphic-design-office/`).

## 4. Installed skills — paths, upstream links, who uses them

All custom skills live in `~/workspace/custom-skills/<name>/SKILL.md`.
**Adaptation rule learned the hard way:** upstream repos were installed
**text/index only** — no scripts, hooks, installers, npx/pip, MCP servers,
models, or API flows copied or run — after execution-risk blocks that Lucas
explicitly overrode ("install anyway") for GodotPrompter and Sprite Forge.
Offline/single-player/Arabic-RTL/mobile pillars override any skill advice.
No paid API keys/external CLIs/spending without Lucas's approval.

### For Muse + all agents
- `wyatt_cheng_game_design` — built from Wyatt Cheng / candlesan reels
  (Lucas sent ~25 direct reel links; reels not directly enumerable, so
  synthesis from cross-posted summaries + his links; never copy captions/
  transcripts verbatim). Lessons: responsive animation, loot, emotion-first
  boss design, armor formula, playtesting, MDA, Magic Find, randomness/pity,
  teamwork, difficulty/audience, Bonus Act. Zip:
  `~/workspace/custom-skills/wyatt_cheng_game_design.zip` (muse.ai link
  expired 2026-12-31; Lucas said no permanent link needed).
- `godotprompter` — https://github.com/jame581/godotprompter v1.19.0, MIT,
  60 sub-skills + 9 specialist role prompts, text-only, no SessionStart hook.
  Load index + only the relevant sub-skill; skip multiplayer/server/web/XR.
  For devs/QA/UI-HUD/audio/animation-VFX/RTL/mobile-build/optimization.
- `agent-sprite-forge` (umbrella) — upstream
  https://github.com/0x0funky/agent-sprite-forge v1.1.3, MIT, text/index
  only, over 5 sub-skills: `generate2dsprite`, `video2dsprite`,
  `generate2dmap`, `generate2dmedia`, `codeart2d`. Python deps
  numpy/Pillow/scipy already satisfied. For designers/all agents.
- `planning_with_files` — Muse CEO planning (task_plan/findings/progress);
  upstream hooks/scripts only after review + Lucas approval.
- `arabic_writing` — Mehdi/story; in-game text فصحى only.
- `game_release_visual_gate` — learned skill: verify build visually, as a new
  player, and on target device before calling ready; honest tap counts,
  estimates, agent counts. Reread before release work.
- Token optimizer/coach/dashboard, `fleet_auditor`, `resume_checkpoint`,
  `file_hosting_guest_transfer`, `improve_existing_app` also present in
  custom-skills (check folder; PolyForm Noncommercial note on token
  optimizer — no hooks/config edits without Lucas approval).

### Role skills (2026-12-28, Lucas approved)
- Amine: `godot_master` · Nour: `godot_audio_systems` ·
  Hamza: `godot_ability_system`, `godot_rpg_stats` ·
  Mehdi: `godot_dialogue_system`, `godot_quest_system`, `arabic_writing` ·
  Ilyas: `godot_export_builds`, `godot_platform_mobile` ·
  Hajar: `godot_testing_patterns`, `godot_debugging_profiling` ·
  Designers: Agent Sprite Forge set.

### Art team (Yasmina/Omar/Salma/Youssef/Zineb), installed 2027-01-01 text-only
- `generative-painting` — https://github.com/debuu0007/generative-painting-skills
  (MIT). Geometry vs material, layered glazes, brush marks, ink contour,
  rim light, silhouette-first, Jinn dusk palette.
- `hand-painted-animation` — https://github.com/HiAPIAI/hiapi-hand-painted-animation-skill
  (MIT; upstream installer could recursively delete a destination — never run
  it; optional HiAPI key for lyrics/song only, never used).

### Nour + 3 subs, installed 2027-01-01 text-only
- `sfx-skill` — https://github.com/owoevan-dev/sfx-skill (MIT). Layered
  attack/body/weight/tail, variants, loops, loudness, provenance records.
- `music-skill` — https://github.com/owoevan-dev/music-skill (MIT +
  GPL-3.0-or-later components upstream; only adapted text installed).
  Original scores as editable notes, motif per boss/region, loop points, stems.
- `agent-audio` — https://github.com/AIEGOBOT/agent-audio (MIT source;
  upstream Stable Audio model separately licensed/heavy, NOT installed).
  Reuse first, plan missing cues, integrate, measure, phone-listen verdict.
- **NOT installed** (don't claim all six): `beatra-ai/ai-sound-effects-generator-skill`
  (needs Beatra account/credits + ElevenLabs cloud), `SummerEngine/summer`
  (full engine/MCP/CLI ~660MB, sign-in/cloud credits), `OpenDCAI/GameFactory-3A`
  (framework + models/pipelines, third-party licenses). Install only if Lucas
  explicitly approves those costs/risks.

### Other tools
- **Blood language 0.0.30** installed 2027-01-02 at Lucas's request:
  binary `~/.blood/bin/blood`, toolchain `~/.blood/toolchains/v0.0.30/`,
  skill `~/.blood/toolchains/v0.0.30/share/skill/SKILL.md` (read before
  coding Blood). Upstream https://github.com/anomalyco/blood,
  installer https://blood-lang.org/install.sh (read before running; needed
  `TMPDIR=~/workspace/tmp-blood` because /tmp small).
- ChatGPT/Gemini/Nano Banana: **no connector** (checked 2027-01-02).
  Lucas has paid subscriptions; subscription ≠ API (API = separate
  pay-per-use key, e.g. Google AI Studio https://aistudio.google.com →
  Get API key). Never ask him to paste a key in chat — secure vault flow
  only. Browser use possible if he logs in himself. Image model here is
  Muse's own, not Nano Banana.

## 5. Repo / branch / accounts

- GitHub connected as **typhon-op** (https://github.com/typhon-op).
  Lucas: "You are allowed to push anything without asking me in github"
  (2026-12-31) — still never push keystore/passwords/secrets/reference APK.
- Public repo **https://github.com/typhon-op/beyond** = full backup
  (everything incl. art; no need to build APK from GitHub — Lucas superseded
  the Actions-build idea; workflow copy sits in `docs/github-actions-build-apk.yml`,
  Muse GitHub App has no `workflows` permission).
- **Work only on branch `arabian-jinn-slice`, never main** ("Dont work in
  main"). Main is old v2.5-era content. Record: `WORKING-BRANCH.md`.
- **README.md empty is intentional** (Lucas, 2027-01-01; empty blob pushed
  392c8bc0, kept since). Plans that say "restore README / ASK if empty" —
  skip; he already decided. Repo description empty too.
- Private repo https://github.com/typhon-op/beyon-the-veil (spelling as
  created) kept, not deleted. Don't delete unless Lucas orders.
- Binary art/audio/fonts/intro live in `assets-archive/` as base64 chunks
  (connector rejects >~5MB requests; 1 chunk per commit = 1 approval tap
  each). Latest repack 2027-01-02: **3,615 files, 45 chunks**, head
  `c845fae5`, verified 48 files in `assets-archive/` (45 chunks + 3 sha256
  manifests), README still empty, main untouched. Scripts:
  `scripts/pack-assets.sh`, `scripts/reassemble-assets.sh` (in staging
  `~/workspace/beyond-the-veil-repo/`). After any new binary art/audio,
  repack + push chunks + manifests, verify listing + hashes, quote verified
  tap count only. Store screenshots excluded from archive.
- Push cadence follows Lucas's latest explicit order (he corrected to
  "after final game, not every step", then ordered individual pushes, then
  "Stop push", then "Pushed them"). Don't start a bulk archive push without
  his explicit order in that moment.
- Accounts (as of 2026-12-31): Facebook **Lhöucîne Typhon**, Instagram
  **@lhoucine802**, GitHub **typhon-op**, Dropbox read/write. Only post/
  change anything when Lucas orders. Instagram CLI limits: no block/like/
  top-level comments/delete/pin; DMs need separate connector.
- Dropbox: Curse of Aros reference APK private as **`ars.apk`** in root, **no
  public link** — Lucas ordered one then said "Stop" (2026-12-31). Keep
  private unless he re-orders in the moment. Dropbox connector can't create
  anyone-links; web login would be needed.
- WhatsApp: private 1:1 only; Muse cannot join his WhatsApp AI community.
- Phone: POCO F8 Pro (Android), device context 2026-12-28.

## 6. Builds / links (historical — check dates before quoting)

- **Latest uploaded: v2.8.0** (2027-01-02, at Lucas's order, boss-perf fix
  rebuilt inside, tests 79/79): APK https://gofile.io/d/nLsRwCAD
  (125,465,296 B, code 280, zero permissions, release-signed v2+v3,
  SHA256 `d067b12937b3f5cafe741c753064009b830eddc71f041d88528f9174870e212c`),
  source split 2 parts https://gofile.io/d/0R2bIBCD (concatenate part-00 +
  part-01 → zip; full zip 160,994,688 B/7,595 files, SHA256
  `fd52e49d0ff770ca97f92e7b52590293ae56f0d110e794ea4a5db1ac9ec04bec`, clean:
  no keystore/secrets/APK/AAB/cache/reference). **Stale already**: audit
  fixes (§8) pushed after upload; rebuild needed before testing them
  (v2.8.1 upload not yet decided by Lucas).
- v2.5.0 Jinn-world Gofile: https://gofile.io/d/mpyvFaJd (APK 71,404,654 B
  SHA256 `d480407bfd6db0b14f2c87d2fa40cac1f6ae4e26bee7c53a6507c7e07bc5cd37`).
- v2.3.0 Gofile: https://gofile.io/d/Jj5HuHwi · v2.2.0 Gofile:
  https://gofile.io/d/SkdprJgs (muse.ai copies expired 2027-01-01).
- v2.1.9 Gofile: APK renamed `dhhdhjd.apk` https://gofile.io/d/zytfD0Lt,
  source https://gofile.io/d/gLj4YG7V. Lucas verdict: prototype.
- Local only, never uploaded: v2.4.0, v2.6.0 (APK 72,198,976 B SHA256
  `151ac610…`), v2.7.0 (APK 113,577,486 B + AAB 113,169,366 B).
  AABs are bundletool-built, not Gradle-preset (Gradle blocked by sandbox
  SSL/network) — replace before store submission. No v2.8 AAB yet.
- Curse of Aros reference (Lucas's gofile): https://gofile.io/d/iw6iKtgF —
  reference APK v1.60.2 `com.bitgate.curseofaros.offline` ~30MB at
  `reference/curse-of-aros-reference.apk`. **Study structure/metadata only;
  never copy art/code/text/data; exclude from source uploads and repo.**
  Study: `reference/coa-apk-study.md` (libGDX+Kotlin, data-driven).
- Plans Lucas supplied: `~/workspace/user/files/beyond-agent-tasks.md`
  (master), `beyond-v2.6-plan.md`, `beyond-improvement-plan.md`. Earlier:
  `MASTER-FIX-PLAN.md` (https://envs.sh/5nPjbeZU.md),
  `PLAN-BOSS-LAIR-v2.3.md` (https://envs.sh/HuZBQIHJ.md),
  `PLAN-FIX-REMAINING-20261230.md` (https://envs.sh/GElGOf9D.md).
  Read originals before reusing wording.

## 7. What was built (state, compressed)

Local tree `~/workspace/graphic-design-office/` (not a git repo locally;
`game/` Godot project, `game/scripts/systems/` modules — former `main.gd`
17,346 → 319 lines). Key data: `game/data/narrative_data.json` +
`quests.json` (root copies byte-identical — keep synced), `jinn_world.json`.
Tests `game/tests/*_test.gd` (smoke 716 checks; full suite ~79 runs).
Screenshot cycle mandatory: render title/hub/combat/boss/menus, inspect vs
premium bar, fix, re-render, verify before gate. Team evidence only.

Done across P0–P3, boss-lair, Jinn-world, master, v2.6, improvement plans:
fair first hour (font fix, hub guard, joystick finger-tracking, Bridge Keeper
bot-killable, heavy tutorial), real inventory/gear slots, one narrative
source (18 boss lore packets, item lore, journal, memory fragments), 12+
events playable, calm HUD, combat feel (soft/tap lock, combo, telegraphs,
hit-stop), balance (XP curve fixed 28×, HP from highest combat skill),
distinct wardens/tower bosses, 7 towns + safe zones + 28 named NPCs,
8 dungeons, mob tricks/weaknesses, board/quest tracker, 97 Arabic quests,
tool tiers, replay goals, store kit (local renders), intro/audio measured,
perf passes, boss lairs/keys/interiors/signature loot/18 pets/heart-upgrades,
hero stat points, Jinn world + seal currency, HUD overlap/size/light fixes,
safe start, gathering rebalance, hand-painted redesign + cartoon fix +
4 orientations, audio redesign (102 SFX, 18 music incl. 8 boss themes,
9 ambience, map/water sounds, 90s+ music with rests, A4 layering, A5 phase
layer), English story twins 1,780/1,780 (Arabic default), accessibility/
gamepad/12 achievements, save hardening, credits/licenses, exit leaks = 0,
profileable shell removed, gear shop, forge +6..+10, boss-perf fix
(headless boss avg 20.2→4.33ms). English UI pass 2027-01-02 (`fe13952f`):
central `_ui()`/`UI_EN` ~110 chrome strings wired into display funnels —
**most data-table names/shop bodies/panels still Arabic in English mode**
(~2,192 uncovered literals counted; next passes: accessor-bypass fixes,
`*_en` twins for data tables).

**Lessons burned in:** grey-screen incident (duplicate `class_name` in
`game/backups/` hijacked class cache; small APK excluded backups → empty
cache → blank screen on Lucas's phone). Fix: `game/backups/.gdignore`,
regenerated caches. **Always verify inside the exported APK** (class cache,
assets, NOTICE, no tests/backups/keystore/reference/duplicates), zipalign,
signing, zero permissions — desktop tests alone lied. Content/test counts ≠
first-hour player experience (admitted to Lucas 2026-12-30). Derived/
procedural art ≠ hand-painted; measured audio ≠ heard; smoke ≠ premium.

## 8. Audit 2027-01-02 + fixes (latest work)

Lucas: shops? balanced? → "Make the team audit… Audit only" → "Start fixing
them". 3-sub audit ranked: (1) infinite-money shop exploit, (2) no
device/player proof G1–G4, (3) fake set bonuses, (4) gear shop bypasses
progression, (5) archer dead-end, (6) no touch class button, (7) English
incomplete. Medium: shared boss AI under telegraphs, analytic balance,
HUD clutter, brown-on-brown readability, recolor mobs, tile grid, audio
never listened, per-region not per-boss themes, 125MB size, release hygiene.

Fixed + pushed arabian-jinn-slice only (all after v2.8.0 upload):
- Shop exploit `eeb089c6` — tome bundles 3× buy price (balcony 450 vs 180
  sell-back), `tome_void` buy 0→150, test failures=0.
- Set bonuses real `cfd834c7` — 15 sets cumulative 2pc+4pc stat effects
  wired into damage/taken/speed/dodge-CD/magic/HP/XP, text matches code,
  131 PASS. Flavour promises replaced with honest stats (bespoke mechanics
  would be bigger task).
- Archer + class button `26ad9afd` — 5 craftable bow tiers dmg 17/26/38/50/62,
  arrow crafting, 104×104 «مهارة» touch button with cooldown, tests pass.
  Bow icons share shadow-bow art; balance analytic.
- English UI + HUD declutter `fe13952f` (see §7 gaps).
- Binary archive repack `c845fae5` (3,615 files, 45 chunks, verified).

Still open from audit: **gear-shop gating** (hub sells endgame from start;
needs region/boss/level gating, duplicate block, sell-back/compare),
boss kings' unique arena rules like wardens' G4, skill-based punish windows,
human balance data, potion price 10 vs 25, HUD/minimap/inventory clutter,
art readability, per-boss themes 18 + entrance stings, size trim (125MB,
textures ~61MB, audio ~24.7MB, duplicate textures), docs/hash refresh,
v2.8 AAB, phone store screenshots/trailer, Gradle AAB, perk-choice UI,
outer-band/throne/waste valley-standard, named people per region,
tap-lock for wardens/tower.

Player gates (from master plan, all open): G1 slice 5 new players/4 keep
playing · G2 systems · G3 content 10 players/half finish 3 shards ·
G4 release no crashes/lost saves 10h on 2 phones. Device proof pending:
readability/dusk, 20:9/notch, 3-finger touch, boss fun/timing, FPS/thermals/
cold start, audio listen (speaker+headphones), Arabic keyboard, Back,
save migration on device, Bluetooth gamepad, text-size clipping.

## 9. Toolchain / files

- Godot 4.8 `~/workspace/tools/godot-4.8/Godot_v4.8-stable_linux.x86_64`;
  templates `~/.local/share/godot/export_templates/4.8.stable/`;
  JDK17 `~/workspace/tools/jdk-17`; Android SDK `~/workspace/tools/android-sdk/`
  (packages fetched as direct zips from dl.google.com — sdkmanager can't
  traverse VM proxy; future SDK updates need that route).
- Release keystore outside repo/source at `~/workspace/tools/release-keystore/`
  — **password in no deliverable, ever.** Debug keystore `~/.android/debug.keystore`.
- Game root `~/workspace/graphic-design-office/`: `SPEC.md`, `LORE-BIBLE.md`,
  `STORY-AR.md`, `HYBRID-SYSTEMS.md`, `REFERENCE.md`, `HANDOVER.md`,
  `BEYOND-THE-VEIL-FULL-REPORT.md`, `QUALITY-REFERENCE-BOSSES.jpg`,
  `docs/` (gameplay-log, bosses, regions, armor, balance, art/audio reports),
  gate reports `p0/p1/p2-exit-gate-*.md`, `v26/v27` reports,
  `docs/stage67-v28-2027-01-02.md`, `release/` store kit, `builds/`.
- Memory: `~/MEMORY.md`, `~/memory/topics/beyond-the-veil.md` (open when
  working on game), `~/memory/topics/dar-bouazza-attestation.md`,
  daily `~/memory/2026-12-28.md` … `2027-01-02.md`.
- Tracked items: final release `goal_e08b06734968`, attestation `goal_4e96b7728bbe`.
- Hat-removed sprite sheet Lucas asked for 2027-01-02:
  `~/workspace/graphic-design-office/sprite-no-hat/` (AI edit, not
  pixel-identical; preview 231KB sent). First-boss sheet sent:
  `~/workspace/first-boss.jpg`.

## 10. Side project — Dar Bouazza attestation app

Commune Dar Bouazza "Attestation de Numérotation" local XAMPP/PHP/Dompdf app,
PDFs printed + hand-signed (not a digital signer). Lucas's original was a
304MB whole-htdocs archive (54 app copies). Delivered **v5**:
`~/workspace/local-pdf-app/attestation-v5.zip` (4.6MB), source
`~/workspace/local-pdf-app/v2/`, README there. Features: original UI + exact
original PDF format as defaults, **21 original cases** (7 × 1-2/3/4 personnes,
incl. société) in compact dropdown, create/duplicate/edit cases,
personnalisation (Président/Présidente, annexes, lotissements, logo/stamp,
reset-to-defaults), aperçu = real embedded PDF, full Arabic translation
incl. PDF (RTL, Noto Sans Arabic), registry/history/QR/stats. Install:
unzip in `C:\xampp\htdocs\`, Apache on, `http://localhost/attestation/attestation.php`.
Awaiting Lucas install test. Backup destination (private GitHub vs Dropbox
vs local) undecided since 2026-12-31 — don't push it without his choice.
Follow his language per message for this topic (he said French only, then
directed in French/Arabic).

## 11. Other open threads

- GameSir **X5s Bluetooth** (not X5 Lite) Morocco search done 2026-12-31:
  one Avito.ma Casablanca listing 550 DH
  https://www.avito.ma/fr/al_madina_aljadida/gaming/GameSir_X5S_Bluetooth_58648068.htm
  — no purchase made. Exact variant matters to Lucas; lead with it or say
  plainly not found.
- Mafia II Android port (unofficial, needs own GOG copy):
  https://github.com/VinTeRuS/mafia2-re — release watch offered, not accepted;
  don't set one unless he accepts.
- Assassin's Creed Revelations Android repo found 404/offline 2026-12-31.
- Wyatt Cheng person page `~/memory/people/wyatt-cheng.md`; WhatsApp AI
  community page `~/memory/groups/whatsapp-ai-community.md`.

## 12. Next steps (in order, unless Lucas redirects)

1. Gear-shop gating + remaining audit fixes (§8), teams with subs, tests,
   push arabian-jinn-slice only.
2. Rebuild v2.8.1 (or next version) with audit fixes inside, verify inside
   APK, upload **only if Lucas orders**, host he names.
3. English UI next passes; HUD/minimap/inventory declutter; size trim;
   archive repack after binary changes (verified tap count).
4. Device/player proof when Lucas chooses (he skipped phone test; don't nag
   with test sheets). Audio phone listen. Store screenshots/trailer from
   real phone; Gradle AAB.
5. Keep task_plan/progress/findings/HANDOVER/memory updated as work lands.
6. Original/licensed content only. Reference study never copies.

— End. Resume from here, boss's CEO chair is yours. Keep Typhon. 🐉
