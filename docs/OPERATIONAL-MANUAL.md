# Beyond the Veil — Operational Manual

**Status:** Standing operating rules for the reference-improve cycle and all
work that follows from it, until Hassan changes them.
**Branch:** `reference-improve-cycle` only (base: `arabian-jinn-slice`
`00d9e78a`).
**Companion docs:** `docs/REFERENCE-IMPROVE-CYCLE.md` (cycle state, audits,
Offhand task IDs, slice proposal) and `HANDOVER-NEXT-MUSE.md` (game design,
roster, history). Where an older document conflicts with this manual or with
Hassan's latest order — for example older autonomy, implementer, or
push/upload wording — **Hassan's latest order and this manual win**. When in
doubt, stop and escalate to Hassan (see §11) instead of guessing.

> One-line summary: **Hassan is final authority and decides. Muse leads
> the cycle — plan, report, commit, push, and upload only; Muse never
> implements. Amine's team implements the game. Gemini (Nano Banana)
> creates the art. Art-team review and Hajar's PASS/FAIL gate guard art
> integration and release candidates. ChatGPT is excluded from the team
> (Hassan, 2027-01-02): do not wait for ChatGPT and do not hand it new
> tasks.**

---

## 1. Roles and authority

### 1.1 Hassan — final authority

- Hassan is the owner and the final authority on everything: scope,
  priorities, design, art direction, quality bar, releases, uploads, buys,
  and deletes.
- No one overrides Hassan — not Muse as cycle leader, not a gate verdict, not
  an older document, not a reference game.
- Hassan's latest instruction supersedes any earlier instruction on the same
  topic. If a reversal is ambiguous, ask once, briefly, then act.
- Hassan's device verdict outranks automated tests, emulator checks, and
  team opinion. A build is never called final, premium, or release-ready
  from test counts alone.
- Quality wins over speed. Honest status always: what is done, what is
  verified, what is unverified, and what is blocked — stated plainly, never
  padded, never inflated.
- Answer Hassan first, short and plain, before long team reports. Match his
  language message by message. Do not send pictures unless he explicitly
  asks. When he asks for a link, type the plain full URL as text.
- A short message from Hassan may be a question, not an order. If it is
  ambiguous, answer or confirm in one line before building anything.
- When Hassan says stop, stop. Resume only when he restarts the work.

### 1.2 Muse — cycle leader (plan and report only)

- **ChatGPT is excluded from the team (Hassan's order, 2027-01-02).** It has
  no leader role, no plan gate, and no active tasks in this cycle. Do not
  wait for ChatGPT, do not hand it new tasks, and do not treat any earlier
  ChatGPT Offhand task or plan as a gate or as pending work.
- Muse leads the cycle within Hassan's direction: audits/plans on paper,
  sets slice priorities and the roadmap for Hassan to approve or redirect,
  owns slice planning, reviews the team's and Gemini's evidence each round,
  and proposes/decides the next slice subject to Hassan's final authority.
- **Plan first before major implementation.** No major slice starts until
  Muse's written plan for it exists and Hassan has not redirected it. There
  is no ChatGPT leader-plan gate.
- Muse's plan states, per slice: goal, scope in/out, owner per piece,
  art needs, test needs, gate criteria, risks, and what "done" means.
- Muse reviews each round's evidence (diffs, test results, art batches,
  screenshots for the team) and issues: accept, revise, or reject with
  reasons. Rejections name the exact fix required.
- **Muse leads but never implements** (see §1.5): no game code, art, audio,
  or design changes by Muse. Amine's team implements; Gemini creates art.
- Muse never overrides Hassan, the cultural rules (§5), save
  compatibility, the offline rule, or a Hajar gate verdict.

### 1.3 Gemini (Nano Banana) — art creator

- Creates original art with Nano Banana: sprites, 8-direction sets,
  animation frames, class art, pet art, map art, and UI art.
- Works from written briefs (subject, directions, poses, size, sole/anchor
  point, palette, style reference within our own game) — never from copied
  reference assets.
- Delivers art in reviewable batches with a manifest (file list, sizes,
  intended use). No batch is integrated before the art team review and the
  Hajar gate (§7).
- **Dense sheets by default (Hassan, 2027-01-02):** bosses, mobs, classes,
  pets, NPCs, icons, skill FX, map tiles/props/landmarks, and UI are
  grouped into the densest transparent sheet that still slices cleanly at
  readable resolution (§6.5.1–6.5.3) — e.g. all 18 bosses in one sheet if
  the delivered resolution keeps every cell above its floor, otherwise
  4 bosses per sheet. Minimise picture count/cost; never trade away
  per-sprite resolution, transparency, grid/sole alignment, or slicing
  quality for density.
- If a brief is unclear or a result cannot meet the brief, Gemini says so
  plainly instead of shipping near-miss art silently.

### 1.4 The team — who writes the game

The team writes the game. Each person owns their area end to end: design
notes, implementation, tests for their area, and an honest report (§9).

| Person | Role | Owns |
|---|---|---|
| **Amine** | Implementation / dev lead | Leads the implementing team: overall code health, architecture, integration order, code review, merging team pieces into one coherent whole on the cycle branch. |
| **Hamza** | Mechanics | Combat mechanics, monsters, bosses, skills, balance numbers. |
| **Yassine** | Controls / HUD | Touch controls, gamepad, HUD layout and readability, control feel. |
| **Mehdi** | Story / English | Story, lore, NPCs, Arabic text quality, English localisation completeness. |
| **Nour** | Audio | Music, SFX, ambience; every sound in the game, including map and water. |
| **Ilyas** | Build | Builds, emulator checks, packaged-APK verification, build reports. |
| **Soufiane** | Tester | Dedicated playtesting (including MyAndroid.org checks), feel/fun/first-hour reports. |
| **Hajar** | QA gate | Independent QA/audit. **PASS/FAIL gate** for art integration and for release candidates. Independently audits controls. |
| **Yasmina, Omar, Salma, Youssef, Zineb** | Art team | Art/design review and production support in parallel (tiles, props, icons, bosses, portraits split between them); first review of Gemini batches before Hajar. |

Rules for the whole team:

- **One integration owner per system.** Parallel writers on shared files
  cause clobbers and parse breaks. Before editing a shared file, check who
  else is in it; if Amine or Yassine (or anyone) is editing code in
  parallel, stay out of their files and work only in your own assigned
  files.
- Report **active now vs nominal roster** honestly. Never present a paper
  roster as people actively working.
- Nobody integrates their own work past a gate: art needs art-team review
  plus Hajar; a release candidate needs tests, Soufiane, and Hajar (§7).
- Preserve what already works. Inventory the original before improving it;
  add and refine, do not rewrite working systems without a reason approved
  in Muse's slice plan and not redirected by Hassan.

### 1.5 Muse — lead, plan, report, commit, push, upload ONLY

- Muse's role in this cycle is exactly: **lead the cycle, plan, report,
  commit, push, upload** — commit/push/upload each only as Hassan orders, in
  the order he orders. Leadership is planning/review/reporting, never
  implementation.
- **Muse never implements.** No game code, no art, no audio, no design
  changes, no "quick fixes" while committing. If Muse spots a bug while
  reporting, Muse reports it; the team fixes it.
- Muse coordinates the paper trail: cycle status, Offhand task tracking,
  round reports, handover updates, size/hash reporting for every file or
  build Muse handles.
- Muse commits/pushes only the branch and scope Hassan named, verifies what
  is actually in the commit, and reports the commit hash. Muse never sweeps
  parallel unpushed team work into a commit Hassan did not ask for.
- Muse uploads only when Hassan names the host and gives the order (§8).

---

## 2. Cycle workflow

The reference-improve cycle runs in rounds. One round = one slice planned
by Muse as cycle leader within Hassan's direction, taken from plan to gated
evidence. Do not start the next slice's major implementation while the
current slice is ungated, unless Hassan or Muse's plan explicitly
parallelises independent pieces with separate owners and separate files.
No round waits on ChatGPT (excluded 2027-01-02).

### 2.1 Round steps

1. **Muse leader plan.** Muse audits the relevant aspects on paper,
   proposes the slice (goal, scope, owners, art briefs, tests, gate
   criteria), and records it. Hassan may approve, redirect, or stop it.
   Amine's team then implements it; Muse does not.
2. **Briefs out.** Each owner gets a written brief: what to build, which
   files they own, what not to touch, acceptance criteria, and what evidence
   to return. Gemini gets art briefs with sizes/anchors/pose lists.
3. **Team builds.** Amine/Hamza/Yassine/Mehdi/Nour implement in their own
   files on `reference-improve-cycle`. Small, reviewable changes; tests
   written or updated with the change, not after.
4. **Art batches.** Gemini delivers batches with manifests. Art team
   reviews first (style fit, readability, anchor/sole alignment, direction
   completeness); fixes go back to Gemini before Hajar sees the batch.
5. **Build + test.** Ilyas builds; the test suite runs on a frozen tree
   (sequential gate tests, isolated HOME/XDG — see §7). Soufiane playtests
   the built result, not the code.
6. **Gates.** Hajar issues PASS/FAIL with evidence (§7). FAIL means fix and
   re-gate; nobody argues a FAIL into a PASS. Only Hassan can override a
   gate, explicitly.
7. **Muse leader review.** Muse reviews the round's evidence and decides:
   accept, revise, or reject; then proposes/sets the next slice within
   Hassan's direction.
8. **Report to Hassan.** Muse reports the round (§9): what changed, gate
   verdicts, test results, build size/hash if any, what remains unverified,
   blockers, and the single next action or decision needed from Hassan.
9. **Commit/push/upload** — only as Hassan orders (§8). Update
   `docs/REFERENCE-IMPROVE-CYCLE.md` status and the handover so the next
   person resumes exactly here.

### 2.2 Offhand tasks and the wake blocker

- Cross-agent work (Gemini) is handed over as **Offhand tasks**. ChatGPT
  is excluded (2027-01-02): hand it no new tasks and wait for nothing from it.
  Current task IDs and their subjects are listed in
  `docs/REFERENCE-IMPROVE-CYCLE.md`; task links follow
  `https://offhandapp.com/account/tasks#task=<uuid>`.
- **Known blocker: agents are not woken on their own.** At last check, the
  Gemini Offhand tasks were open and unwoken — Gemini does not wake
  automatically when a task is assigned or handed over. (Earlier ChatGPT
  tasks are inactive/excluded, not pending work.) The
  cycle therefore cannot assume "task created = work started."
- Practical consequences:
  - Creating an Offhand task is a handover record, not a start signal.
  - **Hassan may need to open a session** with Gemini himself (or
    direct someone to) for Gemini to see and act on its tasks. Muse
    reports which tasks are waiting and for whom, so Hassan can open the
    right session in one step.
  - Muse's side watches for handed done/blocked updates via the Offhand
    hook and reports them; silence means "not yet picked up," never
    "done."
  - Every Offhand task must be self-contained: goal, context, constraints
    (§5 rules), deliverable format, and where to report back — because the
    receiving agent may start cold, days later.
  - Suggestions and needs are filed as their own tasks, one per item;
    anything Muse needs from Hassan is filed as its own blocked task.
    Repeating tasks are self-scheduled and marked done each run.
- If a task sits unwoken and blocks the round, that is a blocker to report
  to Hassan (§11), not a reason to silently do the other agent's job.
  In particular, Muse does not implement its own plan or Gemini's art
  because the team/Gemini has not woken yet, and nobody waits on or
  reassigns work to excluded ChatGPT.

### 2.3 Working agreements

- **Fix remaining:** within the approved slice, keep fixing until the slice
  is actually done and gated — do not declare victory at "mostly working."
- Estimates always carry scope, bottleneck, and missing proof. Never shrink
  an estimate silently; say what changed.
- Content/test counts are not player experience. A round report separates
  "checks passed" from "how it feels to play," and says which is unproven.
- Screenshots/renders are team evidence for correcting work; they go to
  Hassan only when he asks.

---

## 3. Branch rules

- **All cycle work happens on the new branch `reference-improve-cycle`
  only.**
- **`arabian-jinn-slice` and `main` are untouched.** No commits, no merges
  into them, no rebases onto them, no "small fix" exceptions — unless Hassan
  explicitly orders otherwise in the moment.
- Base of the cycle branch is `arabian-jinn-slice` at `00d9e78a`; that base
  is read-only reference for what the cycle started from.
- No history rewriting (no reset/rebase/force-push) on any branch.
- Before any commit, verify: current branch name, exactly which files are
  staged, and that no parallel teammate's uncommitted work is swept in.
  Stage from the agreed file list, not `git add -A` on a dirty shared tree.
- Never commit secrets: no keystore, passwords, API keys, tokens, private
  emails/IDs, or the reference game/APK. The release keystore and its
  password never enter the repo or any deliverable.
- Binary art/audio: after new binaries land and pass gates, repack the
  asset archive and verify listing + hashes before reporting (method and
  history in `HANDOVER-NEXT-MUSE.md` §5). Quote only verified counts.
- `README.md` is intentionally empty and the repo description intentionally
  blank (Hassan's decision). Do not "restore" them.

---

## 4. The game in one page (what we are improving)

**Beyond the Veil (ما وراء الحِجاب)** — fully offline, single-player, Arabic
RTL dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down
combat/harvest/craft. Not turn-based, not isometric, no server, no accounts,
no multiplayer. Package `com.lucas.beyondtheveil`, arm64-v8a, minSdk 24,
targetSdk 36, zero permissions, release-signed.

Locked identity (full detail in `HANDOVER-NEXT-MUSE.md` §2):

- An ordinary human smith, amnesiac, pulled by الملك السابع through
  الحِجاب العظيم into أرض المَارِج, wakes in عَتَبَة الرَّماد (hub). Six
  regional kings hold Seal Shards; **any 3 of 6 shards unlock عرش الحِجاب**.
  7 kingdoms/bosses plus additional bosses and 8 wardens — 18 bosses total,
  each with a discoverable, exploitable weakness (optional, never a gate)
  and a unique mechanism.
- No character creation. Fixed smith named by the player in **Arabic
  letters only** (Latin/digits/symbols rejected; empty → «حَدّاد الرماد»).
- TYPHON dragon logo/boot splash: TYPHON only, no game name. Keep Typhon.
- Title menu shows the live hub world behind it with a slow camera pan.
  Settings include 30/60 FPS choice, language toggle (Arabic default), and
  an accessibility panel.
- Intro cinematic is the approved original — keep it; do not remake or
  replace it without Hassan's explicit order.
- Currency: فلس الختم = 1, درهم الختم = 10, حلقة الجمر = 100.
- 12 offline achievements. Shops exist. Everything has sound, including map
  and water.

---

## 5. Non-negotiable rules (genre, pillars, culture, save, offline, reference)

These rules override any Muse slice plan, team idea, skill advice, or reference
game feature. A slice that breaks one is rejected at review, however good
it looks.

### 5.1 Genre and pillars

- **The story follows the player, not the opposite.** Zero story gates; all
  regions open from minute one; soft difficulty only; any-order bosses;
  reactive NPCs never gate progress.
- Strict `ProgressionData`/`NarrativeData` separation — progression never
  reads narrative/quest state.
- Real-time action combat with harvest/craft progression. The game never
  becomes turn-based, isometric, idle, or auto-play.
- Fun bar for bosses: readable telegraphs, dodge/punish rhythm, a unique
  mechanism per boss. Difficulty comes from mechanics, not stat walls.

### 5.2 Cultural rules

- **No shirk/polytheism, no prophets.** Clay/iron humans vs smokeless-fire
  Jinn. الهمّاس (the Whisperer) is original and is never named Iblis in-game.
- Jinn world identity: perpetual dusk, ash/black sand,
  copper/bronze/basalt/black marble, sealed doors/covenants, incense,
  smokeless-flame classes — no European devil imagery.
- In-game Arabic: clear, smooth **فصحى مبسّطة وسلسة**; `STORY-AR.md` is the
  lore/tone standard. Godot controls: **LTR layout + right-aligned Arabic
  text; never set Control `layout_direction` to RTL.**

### 5.3 Save compatibility

- Existing player saves must keep loading and keep their meaning. Any change
  to saved data needs a migration or a derivation that reads old saves
  safely, plus a save-compat test with an old-format save.
- Prefer derived-not-saved state where possible (for example, class derived
  from equipped weapon is save-safe to remap; a new saved field is not).
- Never silently reset, wipe, or devalue player progress (currency, gear,
  shards, titles, pets, achievements). If a balance change must affect
  existing saves, Muse's slice plan says how, and Hassan approves it.
- Save hardening is part of done: corrupted/partial save handling must not
  crash or soft-lock the game.

### 5.4 Offline

- Fully offline, single-player, zero permissions. No server, accounts,
  multiplayer, telemetry, ads, or online checks — ever, including "optional"
  ones that phone home.
- No monetisation mechanics: no gacha, no premium currency, no energy
  timers, no seasonal/online events, no pay-to-progress. Shops use in-game
  currency earned in-game only.

### 5.5 Reference use — quality bar only, never copy

- The reference game is a **quality bar and structure study only**: what
  level of polish, presentation, and completeness to aim for.
- **No copied assets, code, art, audio, text, names, lore, or data** — from
  the reference or from any other game. Everything shipped is original or
  license-verified open-source/free-license material that beats current
  quality and fits the Jinn world guide, with credits recorded (NOTICE) and
  license gates respected (e.g. CC-BY credits, CC-BY-SA share-alike
  decisions, no raw restricted-store assets in source bundles).
- Do not copy the reference's genre traps: idle loops, gacha, monetisation,
  online/seasonal folklore. Learn from its presentation discipline (class
  presentation, icon/sheet discipline, biome music coverage, codex/meta
  layer, localisation completeness); build Beyond's own answers.
- Hybrid inspirations (Curse of Aros, Elden Ring, Skyrim, Vampire's Fall,
  Metin2 Demon Tower → برج الحِجاب, RDR2, Zelda ALttP) are systems/feel
  references only, under the same no-copy rule.

---

## 6. Every-aspect scope

"Improve every aspect" means each area below is audited/planned by Muse
as cycle leader, owned and implemented by a named team person, and improved
in Muse-prioritised slices within Hassan's direction. An area
with no current slice still gets an honest status (good / gap / blocked) in
round reports — silence about an area is not a pass.

### 6.1 Classes and skills (Hamza, with Amine)

- Current state: 3 weapon-derived classes (warrior/mage/archer), class
  derived not saved (save-safe), 38 weapons in 5 families, with
  blunt/slashing/piercing collapsed to melee behaviour — a known gap.
- Direction: more original classes with distinct identity, presentation,
  and skills (Muse slice proposal in
  `docs/REFERENCE-IMPROVE-CYCLE.md`); skills at clear unlock levels reusing
  proven mechanics before inventing new ones; per-skill cooldowns; readable
  VFX and named skill popups; pet synergy where it fits.
- Every class must be playable on touch (visible skill button with cooldown
  state) and gamepad, viable from early game to endgame (no dead-end class
  like the old archer gap), and balanced analytically **and** in playtest.
- Class presentation (poses, skill visuals, icons) is part of the class,
  not an afterthought; Gemini briefs cover it, art team + Hajar gate it.

### 6.2 Pets (Hamza; art via Gemini + art team)

- 18 pets with loyalty/bonus data exist. Gaps: pets have no directional
  presentation, movement frames, or class synergy wiring.
- Scope: directional/flip presentation, velocity-based movement frames,
  loyalty/bonus effects that are real in code and honestly described in
  text, acquisition that respects progression (no shop bypass), and pet
  presence that never blocks combat readability.

### 6.3 8-direction movement and sprites (Amine + Gemini + art team)

- Current state: analog movement, 4-direction sprites. Cycle scope adds
  **8-direction plumbing with cardinal fallback** so nothing regresses if a
  diagonal set is missing: hero direction hysteresis (no flicker on
  diagonals), distance-based walk cycle, per-entity animation phase (no
  global-clock mob sync), pet flip/velocity frames, mount move-frame
  wiring, NPC idle-direction fix.
- Art order: hero diagonals first (full pose set × 4 diagonal directions,
  fixed canvas size and sole/anchor point per brief), then missing poses
  and class sets, pets phased, missing mob attack frames. Each batch gated
  (§7) before integration.
- Fallback rule: missing diagonal art falls back to the nearest cardinal —
  never to a missing texture, stretched sprite, or crash.

### 6.4 Animations (Amine/Hamza; art via Gemini + art team)

- Current state: manual texture swaps, no `AnimatedSprite2D`/
  `AnimationPlayer`; good telegraph/hit-stop core; hard-cut UI panels.
- Scope: richer fight cycles (idle/walk/attack/hurt/death per direction),
  class skill poses, boss animation richness toward the quality reference,
  UI fade/slide transitions and smoothed bars, and animation timing that
  matches combat mechanics (telegraph length = dodge window).
- Frame counts are reported honestly. Procedural/derived art is never
  described as hand-painted; measured timing is never described as "feels
  great" without playtest.

### 6.5 Art (Gemini creates; Yasmina/Omar/Salma/Youssef/Zineb review; Hajar gates)

- Hand-painted look direction; the boss quality reference Hassan approved
  is the bar. Readability first: silhouettes, contrast against the dusk
  world, no brown-on-brown, no cartoon-flat leftovers, no recolor-only
  "new" mobs.
- Scope: hero/classes, pets, mobs, bosses, NPCs, tiles/props, icons
  (weapons, skills, items — one disciplined icon style), map art, UI art.
- Every batch: brief → Gemini delivery with manifest → art-team review →
  Hajar PASS/FAIL → integration → in-game screenshot check by the team.
- License discipline for any sourced (non-Gemini) art per §5.5.

#### 6.5.1 Dense sheets — standing rule (Hassan, 2027-01-02)

- **Group art into the densest sheet that still slices cleanly at readable
  resolution.** This applies to *everything* Gemini makes: bosses, mobs,
  classes/hero, pets, mounts, NPCs, icons, skill FX, map tiles, props,
  landmarks, and UI. One picture per sprite is the exception that must be
  justified in the brief, not the default. The goal is minimum picture
  count/cost at equal quality — never density bought by shrinking a sprite
  below its readable floor.
- **Density is decided by delivered pixels, not by hope.** Every brief
  requests the largest sheet size Gemini/Nano Banana will actually deliver
  for that aspect ratio, and the art team measures the delivered file
  before judging it. `generation cell = delivered sheet px ÷ grid` must
  meet the category floor in §6.5.2. If it does not, the grouping shrinks
  (fewer subjects per sheet) — the cell floor never shrinks.
- **Pilot-then-scale.** The first sheet of each category/grouping is a
  pilot: gate it (§7.3) before ordering the rest at that density. If the
  pilot's usable-cell yield is ≥ 90%, keep or increase density; 75–89%,
  keep density but fix the prompt; < 75%, drop one density step (e.g.
  all-in-one → 4-per-sheet) for the next batch. Yield and the decision are
  recorded in the round report — density claims without a gated pilot are
  unverified.
- **Salvage, don't re-roll whole sheets.** Good cells from a partly-failed
  sheet are sliced and kept; only failed cells are regenerated, in a
  smaller regroup sheet. Regenerating a whole dense sheet to fix one cell
  wastes cost and risks losing good cells.
- **Exceptions (justify in brief, Hassan/Hajar aware):** large single
  pieces that are not sliced sprites — world-map background, title/key art,
  portraits, 9-slice panel frames — and any sprite whose silhouette/FX
  genuinely cannot fit a shared cell without clipping. Everything else
  groups.

#### 6.5.2 Sheet geometry, cell floors, transparency, anchors

Final in-game cell sizes (existing assets) and generation floors. Target =
2× final (downscale headroom); floor = minimum generation cell the gate
may accept. Below floor = automatic FAIL, however pretty.

| Category | Final cell | Generation cell target / floor | Grid rule |
|---|---|---|---|
| Boss | 256×256 | 512×512 / 320×320 | square cells |
| Hero / class / NPC | 128×192, sole y=176 | 256×384 / 160×240, sole at 91.7% height | 2:3 cells |
| Mob / pet / mount | 128×128 | 256×256 / 192×192 | square cells |
| Icon (weapon/skill/item/UI) | 128×128 | 256×256 / 192×192 | square, centred |
| Skill FX frame | 128×128 (256×256 for boss/ult FX) | 256×256 / 192×192 (512/320) | square, centred |
| Map tile | 128×128 | 256×256 / 192×192 | square, edge-to-edge (see below) |
| Prop / landmark | per manifest (128×128–256×256, tall props taller) | 2× final / 1.5× final | one ratio per sheet |
| UI button/state | per manifest ratio | 2× final / 1.5× final | one ratio per sheet |

- **Sheet aspect = grid aspect.** Request an aspect ratio matching
  `cols×cell_w : rows×cell_h` so cells are never stretched. Delivered
  sheet dimensions must divide exactly by cols/rows; if they do not, the
  slicer crops only symmetric outer margin recorded in the manifest —
  never guesses per-cell offsets.
- **Invisible grid.** No gridlines, borders, labels, numbers, text, or
  watermark inside the image — they contaminate slicing. Cells are equal
  and implicit; the prompt states the grid and lists subjects row-major.
  No baked text anywhere (Arabic/English localisation must stay in code;
  Mehdi checks).
- **True transparency.** PNG with a real alpha channel; corners and
  background fully transparent (alpha 0). A baked checkerboard, white/
  black background, or fake-transparency pattern is an automatic FAIL.
  Contact shadows are not baked in (engine/derived shadow stays separate)
  unless the brief explicitly orders a soft alpha shadow inside the cell.
  FX glow must fade in alpha, never to a black square. Only if Gemini
  cannot deliver alpha for a category may the art team propose a flat
  chroma-key fallback (one solid key colour absent from the subjects, no
  gradient/shadow) — it needs Hajar's explicit approval and a halo test
  before use; it is never silently accepted.
- **Padding and sole/anchor alignment.** Except tiles (edge-to-edge) and
  FX glow falloff, every subject keeps ≥ 6% of cell width clear padding on
  left/right/top and never touches or crosses a cell boundary. Feet/sole
  sit on one shared baseline per sheet: hero/class/NPC sole at 91.7% of
  cell height (y=176 of 192 final), boss/mob/pet sole at the manifest
  baseline (default 92% of cell height). Centre-x is the cell centre.
  Same subject across poses/directions keeps the same height (±5%);
  intentional size differences use recorded scale classes (S/M/L/XL in the
  manifest), never accidental drift. One camera (3/4 top-down), one light
  direction, one palette/style reference per sheet.
- **Tiles are the padding exception:** tile cells fill edge-to-edge and
  each cell must tile seamlessly with itself (left edge matches right
  edge, top matches bottom) with no border, vignette, or lighting gradient
  that breaks repetition. Props/landmarks keep padding + sole baseline
  like characters; tall landmarks get tall cells, not squashed squares.
- **UI is the 9-slice exception:** icons and button states group densely
  (states as rows: normal/pressed/disabled/locked), but panel frames are
  delivered as 9-slice pieces with corner/stretch insets in the manifest,
  never sliced as if they were sprites and never with baked text.

#### 6.5.3 Naming and slicing manifest (every sheet, no exceptions)

- Sheet file: `sheet_<category>_<group>_<set>_vNN.png`
  (e.g. `sheet_boss_all_idle_v01.png`, `sheet_pet_g2_core_v01.png`,
  `sheet_icon_skill_a_v01.png`). Sliced outputs keep the existing game
  naming `btv_<category>_<id>_<pose>[_<dir>]_vNN.png` so the `_tex()`
  resolver and existing code paths keep working.
- Each sheet ships with a sidecar manifest
  (`sheet_..._vNN.manifest.json`) stating: sheet filename + SHA-256,
  delivered px, cols×rows, cell px, row-major order, and per cell: index,
  row, col, subject id, pose, direction, output filename, final cell size,
  anchor/sole (x,y in final-cell px), scale class, and flip-of (if a
  direction is a sanctioned mirror). A sheet without a manifest is not
  reviewable and is returned, not guessed at.
- **Slicing is deterministic and scripted** from the manifest: exact grid
  crop, downscale to final cell (high-quality filter, alpha preserved),
  no trimming (trimming destroys the anchor), no per-cell hand nudging.
  If a cell needs nudging to align, the sheet failed alignment — fix by
  regeneration/regrouping, not by silent offsets. Sliced outputs are
  verified against the manifest (count, sizes, hashes) before the gate.
- Review ownership: Yasmina — bosses/classes; Omar — mobs/pets/mounts;
  Salma — icons/UI; Youssef — map tiles/props/landmarks; Zineb —
  NPCs/skill FX; Mehdi — naming, no-baked-text, Arabic/English label
  check. Hajar gates all of it (§7.3). Owners review in parallel; nobody
  gates their own sheet.

### 6.6 Map and world (Amine; art team; Mehdi for named people/lore)

- 7 kingdoms, hub, towns/safe zones, dungeons, برج الحِجاب, boss lairs.
  Minimap is currently whole-world and coarse — scope includes a readable
  minimap/full map with region identity, markers that help without gating,
  and map sound.
- World scope: per-region identity (palette, props, ambience, named people
  per region), outer areas brought up to valley standard, tile-grid
  artefacts removed, safe-zone rules clear to the player.
- All regions open from minute one (§5.1) — map improvements must never
  introduce gates.

### 6.7 UI / HUD (Yassine; Mehdi for text; art team for UI art)

- Calm HUD: only what the player needs in the moment; no overlap, no
  clipping at any supported aspect (including 20:9/notch), full untruncated
  labels, readable sizes, light/contrast checked in the dusk palette.
- Panels: inventory/gear, shops (buy/sell/compare, duplicate protection),
  journal/codex, quest tracker, settings, accessibility, achievements.
- Arabic default with English toggle; English completeness is Mehdi's scope
  (§6.13) — UI chrome and data-table names alike, no half-translated panels.
- Every control reachable and labelled for touch and gamepad; cooldowns,
  costs, and effects shown honestly (text matches code).

### 6.8 Audio (Nour)

- Everything has sound, including map and water. Current base: SFX set,
  music including boss themes, ambience — with known gaps: per-biome and
  per-boss music variants, boss entrance stings, and audio that has been
  measured but not yet listened to on a phone.
- Scope: biome/boss music matrix (original compositions only), SFX for
  every action/UI event, ambience per region, mixing that survives phone
  speakers and headphones, volume/settings behaviour, no audio that gates
  or punishes offline play.
- "Sounds good" requires an actual listen (speaker + headphones) reported
  by a named person — file counts and loudness measurements are not a
  listen.

### 6.9 Combat (Hamza; Yassine for input feel)

- Real-time 3/4 top-down combat: soft/tap lock, combos, telegraphs,
  hit-stop, dodge/punish. Bosses: unique mechanism + exploitable weakness
  each; kings get arena rules at warden standard.
- Scope: skill-based punish windows, weapon-family identity (blunt/
  slashing/piercing behaving differently, not one melee), class skills in
  combat (§6.1), mob tricks/weaknesses, tap-lock consistency (including
  wardens/tower), and combat readability in crowds.
- No fake difficulty: no unavoidable damage, no stat walls, no grind gates.

### 6.10 Progression (Hamza + Amine implement/balance; Muse reviews in plan)

- Learn-by-doing skills, stat points, perks/perk-choice UI, tiered
  gather → craft, tool tiers, anvil/forge upgrades, board tasks, replay
  goals (including NG+ paths), achievements.
- Scope: XP/level curve sanity, HP/stat derivation honesty, set bonuses
  that are real in code, gear-shop gating so the hub cannot sell endgame
  from minute one, duplicate/sell-back/compare shop rules, potion/economy
  prices, and anti-exploit checks (no infinite-money loops — buy price,
  sell-back, and crafting costs audited together).
- Progression never reads narrative state (§5.1) and never breaks old saves
  (§5.3).

### 6.11 Loot and economy (Hamza)

- Signature boss loot, heart-upgrades, weapon/armor tiers, tomes as staff
  fuel, seal currency (§4), shop stock per region/progression stage.
- Scope: drop tables that reward exploration and boss mastery, loot
  readability (what dropped, why it matters), inventory limits that respect
  the player, and economy balance proven by simulation **and** playtest —
  analytic balance alone is labelled as such.

### 6.12 Controls (Yassine; Hajar independently audits)

- Thumbstick + hold attack, finger-tracking joystick, 3-finger touch
  behaviour, skill button, dodge, interact, map, pause — all reachable,
  all labelled, none overlapping the HUD's critical information.
- Gamepad support including Bluetooth pads; Arabic keyboard for naming;
  Android Back behaviour; text-size/accessibility settings that actually
  apply without clipping.
- Control changes are playtested by Soufiane and audited by Hajar; "works
  in emulator" is not "feels right on a phone."

### 6.13 Story, lore, localisation (Mehdi)

- One narrative source: boss lore packets, item lore, journal, memory
  fragments, 97 Arabic quests, reactive NPCs, named people per region.
- Arabic: فصحى مبسّطة وسلسة, `STORY-AR.md` standard, cultural rules (§5.2)
  checked on every new line. English: complete twins for story **and** UI/
  data names; no Arabic leftovers in English mode, no English leftovers in
  Arabic mode.
- Story never gates progression (§5.1). New lore deepens the world; it does
  not lock it.

### 6.14 Performance and size (Amine + Ilyas)

- Smooth on Hassan's phone class of device: FPS choice (30/60) honoured,
  boss-fight frame cost, cold start, thermals, memory. Headless numbers are
  labelled headless; device proof is separate (§7).
- APK size discipline: texture/audio budgets, no duplicate textures, no
  tests/backups/keystore/reference inside the exported APK, zero
  permissions, correct signing and zipalign — verified **inside the
  packaged APK**, not assumed from the project tree (the grey-screen lesson:
  desktop tests alone can lie).
- Exit leaks = 0; no profileable/debug shell in release builds.

### 6.15 Onboarding and first hour (whole team; Soufiane judges)

- Fair first hour: title → naming → hub → first fight → first craft →
  first shard path, with a heavy-but-skippable tutorial, hub guard/safety,
  and no early dead ends.
- The first hour is judged by a fresh player's experience (Soufiane
  playtest, player gates §7), not by content counts. If a new player is
  lost, bored, or blocked, that is a bug with an owner.

---

## 7. Gates — tests, build, art, Hajar

No gate, no integration. No gate, no push of a release candidate. No gate,
no upload. Gates produce written verdicts with evidence, filed with the
round report.

### 7.1 Test gate (Amine owns suite health; every owner tests their area)

- Gate tests run **sequentially on a frozen tree** with isolated HOME/XDG.
  Parallel test runs on a changing tree produce lies.
- The suite covers, at minimum: class/skill behaviour, 8-direction fallback,
  animation wiring, loot/pets, stats/balance invariants, economy
  anti-exploit checks, save compatibility (old save loads, meaning kept),
  and audit regressions (every fixed audit finding keeps its test).
- A change that breaks a test is not done. A test that is wrong is fixed
  with the reason recorded — never deleted or weakened to go green.
- Report exact counts (passed/failed, suite names) and name what the suite
  does **not** cover.

### 7.2 Build gate (Ilyas builds; Soufiane tests; Hajar gates)

Order is fixed: **Ilyas builds → Soufiane tests → Hajar gates.**

- Ilyas verifies inside the exported APK: class cache, assets present,
  NOTICE/licenses, no tests/backups/keystore/reference/duplicates, zero
  permissions, signing, zipalign, version name/code. Reports exact byte
  size and SHA-256.
- Soufiane playtests the built APK (emulator/MyAndroid as assigned; device
  when Hassan chooses): startup, first hour, controls, combat feel, HUD
  readability, audio listen where assigned. Reports feel honestly,
  including "prototype" if that is the truth.
- Emulator/smoke success is never presented as device proof. Device/player
  proof gaps (readability in dusk light, notch aspects, 3-finger touch,
  boss fun/timing, FPS/thermals/cold start, speaker+headphone audio,
  Arabic keyboard, Back, save migration on device, Bluetooth gamepad,
  text clipping) stay listed as open until actually proven on a phone.
- Player gates remain the long-term bar: new players keep playing, systems
  understood, shards completable, no crashes/lost saves over long sessions
  on real phones. Hassan decides when phone testing happens; the team does
  not nag him with test sheets he has declined.

### 7.3 Art gate (art team reviews; Hajar PASS/FAIL)

- Every Gemini/art batch: manifest checked (files, sizes, anchors), style
  fit against the quality reference, direction/pose completeness,
  readability at game scale, cultural rules (§5.2), no copied material
  (§5.5).
- **Dense-sheet slicing gate (in addition, per §6.5.1–6.5.3).** A sheet
  passes only if all of these hold, measured on the delivered file and on
  the sliced outputs, not eyeballed from a thumbnail:
  1. Geometry: delivered px ÷ grid = generation cell at or above the
     §6.5.2 floor; sheet aspect matches grid aspect (no stretched cells);
     dimensions divide exactly (or only recorded symmetric margin crop).
  2. Transparency: real alpha channel, background/corners alpha 0, no
     baked checkerboard/background/shadow; no halo/fringe when composited
     on dark dusk ground and on a light checker at 200%.
  3. No bleed/clipping: no subject touches or crosses a cell boundary;
     alpha bounding box keeps the §6.5.2 padding (tiles/FX-glow exceptions
     as defined there); no neighbour's limb/weapon/FX in any sliced cell.
  4. Alignment: sole baseline within ±2 px (final-cell scale; bosses ±4 px)
     of manifest across the sheet; centre-x within ±3 px; same-subject
     height within ±5% unless a scale class says otherwise.
  5. Identity/direction: each cell is the manifest subject (no swapped,
     duplicated, merged, or recolor-only subjects), facing the manifest
     direction, in the manifest pose; 8-direction sets are complete or
     fall back per §6.3, never silently missing.
  6. Readability at final size: sliced cell downscaled to final px and
     viewed at game scale in a dusk scene — silhouette, weapon, and
     telegraph pose readable; detail that only exists at generation size
     does not count.
  7. Category extras: tiles tile seamlessly with themselves (edge-match
     check); icons read at HUD size with no text/numbers; FX frames play
     in sequence without popping or black squares; UI states are visibly
     distinct and 9-slice insets are recorded; map landmarks read as
     places, not sprites, at map zoom.
  8. Manifest truth: sliced count/sizes/hashes match the manifest exactly;
     every output filename follows §6.5.3.
  Per-cell verdicts are recorded (pass/salvage/regenerate) with the sheet
  yield %; the yield drives the next batch's density (§6.5.1). A sheet can
  partially pass: passing cells integrate after Hajar's PASS on those
  cells, failed cells regroup smaller — a failed cell never blocks its
  passing neighbours, and a passing sheet never smuggles a failed cell in.
- Art team reviews first and returns fixes; then **Hajar issues PASS/FAIL**.
  FAIL batches are not integrated, not "integrated temporarily," and not
  shipped behind a flag. Fix, re-batch, re-gate.
- After integration, team screenshot check in-game (title/hub/combat/boss/
  menus as relevant) before the round can close.

### 7.4 Hajar's gate authority

- Hajar is independent: she did not build what she gates. Her verdict is
  PASS or FAIL, with evidence and, on FAIL, the exact blocking items.
- Nobody — Muse as leader, Amine as dev lead, or anyone else — converts a FAIL to a PASS. Only
  Hassan can override a gate, explicitly, knowing it is an override; the
  override and its reason are recorded in the round report.
- Hajar also independently audits controls (§6.12) each round controls
  change.

---

## 8. Push, upload, and data rules

### 8.1 Push

- Push only the branch Hassan named (`reference-improve-cycle` for this
  cycle), only the scope he approved, only after the relevant gates pass.
- Muse pushes and reports: branch, commit hash(es), files changed, test/gate
  evidence summary. If the push fails or a hook/approval blocks it, Muse
  reports the exact blocker — never works around it silently.
- Never push secrets, keystore material, or the reference game (§3).
- Bulk/binary archive pushes happen only on Hassan's explicit order in that
  moment, with verified chunk counts and hash manifests (§3). Approval taps
  are quoted only when verified — wrong tap counts burn trust.

### 8.2 Upload

- **No upload until Hassan names the host and gives the order.** Not "the
  build is ready so it was uploaded," not a standing habit, not a host used
  last time. Host + order, every time.
- **Never MediaFire for our game.** (Historical builds used other hosts at
  Hassan's order; the rule for this cycle is absolute unless Hassan himself
  changes it.)
- Upload exactly the verified file: the same bytes whose size and SHA-256
  were reported from the build gate. If the file changes after verification,
  it is re-verified and re-reported before upload.
- Muse links, if ever used at Hassan's order, expire and anyone with the
  link can access the file — say so when reporting the link, with its
  expiry.
- Source uploads, when ordered, are clean: no keystore/secrets, no APK/AAB
  unless ordered, no caches, no reference material.

### 8.3 Data and reporting of files

- Hassan's data is limited. **State the exact file size before any
  download** he might make, send links as **plain text** (full URL typed
  out, not only a link card), and never send repeated or large attachments.
- Every file/build Muse reports carries: filename, exact size in bytes,
  SHA-256, version name/code where applicable, and what it is. A link
  without size/hash is an incomplete report.
- One verified build at a time. Do not ask Hassan to download intermediates
  to "check if it works" — gates (§7) exist so his download is spent on
  something worth testing.
- Confirm downloads/uploads actually landed before reporting them done.
  "Started" is not "done."

---

## 9. Report and handover format

### 9.1 Round report (Muse writes; team supplies evidence)

Every round ends with one report to Hassan, in this order:

1. **Headline first:** what shipped in this round, gate verdicts
   (PASS/FAIL per gate), and the single decision or action needed from
   Hassan — or "nothing needed from you."
2. **What changed:** per owner, files/systems touched, in plain language.
3. **Evidence:** test counts by suite, build filename + exact size +
   SHA-256 (if built), art batches gated, playtest findings.
4. **Unverified:** what is not yet proven (device, feel, audio listen,
   balance in human hands) — stated as gaps, not buried.
5. **Blockers:** anything stopped, waiting, or unwoken (§2.2, §11), with
   who owns unblocking it.
6. **Next slice:** Muse leader's proposed next step and what it needs from Hassan/team.
7. **Git state:** branch, latest commit hash, pushed or not, uploaded or
   not (host + plain-text link + size/hash if uploaded at Hassan's order).

Honesty rules: active vs nominal team, headless vs device, measured vs
heard, analytic vs playtested, derived vs hand-painted — always labelled.
Own mistakes plainly and immediately; that has worked every time.

### 9.2 Handover format

When work pauses or hands over (new session, new agent, end of cycle), the
handover states, so the next person resumes exactly here:

- Branch + latest commit hash + what is committed vs uncommitted vs pushed.
- Round/slice state: plan, owners, gate verdicts, open FAIL items.
- Offhand tasks: IDs, subjects, who they wait on, wake status (§2.2).
- Build state: latest build filename, size, SHA-256, where it lives,
  uploaded or not (host/link if so), and whether it is stale.
- Known gaps and blockers, each with an owner and next action.
- Rules reminder: this manual, §5 non-negotiables, branch rules, upload
  rules. No secrets in any handover, ever.

`docs/REFERENCE-IMPROVE-CYCLE.md` status and `HANDOVER-NEXT-MUSE.md` are
kept current as rounds land — a handover that describes last month's state
is a trap, not a handover.

---

## 10. Ask before buys and deletes

- **Ask Hassan before any buy** — assets, tools, accounts, subscriptions,
  hardware, paid APIs, anything that spends money or commits his identity.
  No paid API keys or external paid services without his approval. Check
  signup/email requirements before trying hosts/services one by one.
- **Ask Hassan before any delete** — files, branches, repos, builds, tasks,
  accounts, content. Deleting is irreversible in effect even when a tool
  calls it recoverable; when deletion is approved, prefer recoverable
  deletion and report exactly what was removed.
- The same caution covers: posting/changing anything on Hassan's accounts,
  sending messages on his behalf, and sharing files publicly. Only when he
  orders it, exactly as ordered.
- If unsure whether something counts as a buy or a delete, it counts. Ask.

---

## 11. Blockers and escalation to Hassan

### 11.1 What counts as a blocker

- An Offhand task unwoken / a session only Hassan can open (§2.2).
- A gate FAIL the team cannot fix within the slice, or a disagreement about
  overriding a gate.
- A design conflict: Muse's slice plan vs §5 rules, vs Hassan's earlier order, or
  vs save compatibility.
- Missing assets, tools, accounts, or permissions the team cannot obtain
  without a buy/delete/identity step (§10).
- A build/test failure whose cause is unknown after honest investigation.
- Anything requiring Hassan's device, his accounts, his approval tap, or
  his money.

### 11.2 How to escalate

1. **Keep other work going.** A blocker on one slice does not freeze
   independent work. State what continues while waiting.
2. **Report once, completely:** what is blocked, since when, what was
   tried, what exactly Hassan must do/decide (open a session, choose A/B,
   approve a buy, tap an approval), and what happens with each choice.
   Exact tap counts only when verified.
3. **File it:** needs from Hassan become their own blocked Offhand task;
   blockers also appear in the round report (§9) until resolved.
4. **Never silently substitute:** Muse does not implement because the team
   is blocked; the team does not copy reference material because art is
   blocked; nobody uploads to a convenient host because the named host is
   hard. Substitution without Hassan's order is a rule break, not initiative.
5. **Escalation is not failure.** Hiding a blocker is. A blocker reported
   early costs Hassan one decision; a blocker hidden costs a round.

### 11.3 Decision rights, recap

| Decision | Who decides |
|---|---|
| Scope, priorities, releases, uploads, buys, deletes, gate overrides | **Hassan** |
| Roadmap, slice design, round accept/revise/reject, next-slice proposal | **Muse** (cycle leader; plan/report only, never implements), within Hassan's direction |
| Art creation | **Gemini** (Nano Banana), from briefs |
| Implementation in each area | **Amine's team — named team owner** (§1.4); Amine leads implementation |
| Art integration / release candidate PASS-FAIL | **Hajar** (art team pre-review) |
| Plan, report, commit, push, upload execution | **Muse** (leader), commit/push/upload only as Hassan orders; Muse never implements |
| Any role or task | **ChatGPT: none — excluded by Hassan 2027-01-02; do not wait for it or hand it new tasks** |

---

*End of manual. Keep the pillars, keep the saves, keep it offline, copy
nothing, gate everything, and report honestly. Hassan decides.*
