# Beyond Reference-Improve Cycle

Branch: `reference-improve-cycle` (base `arabian-jinn-slice` 00d9e78a, read-only; never touch it or main)
Hassan final authority. Keep Beyond genre/pillars/cultural rules/save compat/offline. Reference = quality bar only, NO copied assets/code/art/audio/text. No APK upload until Hassan names host/order. Ask before buys/deletes.
Standing rules: `docs/OPERATIONAL-MANUAL.md`.

## Roles (Hassan confirmed/corrected 2027-01-02)
- Hassan = final authority on scope, priorities, design, art direction, releases, uploads, buys, deletes, and gate overrides.
- Muse = cycle LEADER: plan first before major implementation, priorities/roadmap/slice design within Hassan's direction, review team+Gemini evidence each round, decide/propose next slice, and report/commit/push/upload only as Hassan orders. **Muse does not implement** — no game code, art, audio, or design changes by Muse.
- Amine = implementation/dev lead; Amine's team implements the game (Hamza mechanics, Yassine controls/HUD, Mehdi story/English, Nour audio, Ilyas build, Soufiane tester).
- Gemini = art creator with Nano Banana: sprites, 8-dir, animation frames, class/pet/map/UI art, from written briefs, in manifest batches.
- Art team (Yasmina, Omar, Salma, Youssef, Zineb) reviews Gemini batches first; Hajar = independent QA PASS/FAIL gate before any art integration and for release candidates. Tests/build gates before push/upload.
- **ChatGPT is excluded from the team (Hassan, 2027-01-02).** No leader role, no plan gate, no active tasks. Do not wait for ChatGPT and do not hand it new tasks.

## Offhand tasks
Gemini (active, unwoken at last check — Gemini does not wake on its own; Hassan may need to open a session): D83D4059 audit+sprites, 0A172D1D classes, 5A68CC0B animations, 0E83AF84 every aspect, 268BAB7A structure, F469A301 role.
ChatGPT (INACTIVE/excluded 2027-01-02 — historical record only, not pending, not a gate; do not wait or hand new tasks): 5F30CA12, D0CEBA1F, 44E4BE7F, CCA8BE82, 5335A15D (former leader-plan task, superseded by Muse leadership), 76ACAE32.
Links: https://offhandapp.com/account/tasks#task=<uuid> (ids above; full uuids in Muse report).

## Muse audit findings
Reference: Capacitor/WebView monetised idle game, ~14 class archetypes with full FX sheets, 52 skin sets, biome music matrix (34 tracks, no SFX), codex/expeditions/patrons/evo meta, 9 locales. Beyond comparable scale, stronger action/SFX/bosses/Arabic identity; gaps: music variants per biome/boss, per-class presentation, meta/codex layer, localisation completeness, icon/sheet discipline. Do NOT copy idle/gacha/monetisation/online/seasonal folklore.

Beyond systems: 3 weapon-derived classes (warrior/mage/archer), class derived not saved (save-safe to remap), 38 weapons in 5 families collapsed to melee for blunt/slashing/piercing, 18 pets with loyalty/bonus data, movement analog but sprites 4-dir, minimap whole-world coarse.
Animation: no AnimatedSprite2D/AnimationPlayer, manual texture swaps; hero 16 poses x4 dirs, pets 0-dir, mounts move frames unwired, class skill/mage/archer presentation gaps, global-clock mob sync, hard-cut UI panels, good telegraph/hit-stop core.

## Muse leader slice proposal (Muse plan; Hassan may approve/redirect/stop; Amine's team implements)
1. +3 original classes = 6: duelist (slashing/agility/bleed), seal_scribe (piercing/fortune/mark), anvil_warden (blunt+heavy armor/vitality/tank); skills 5/15/30 reusing mechanics, pet synergy (-1s class-skill cooldown), per-skill cooldowns, VFX ring, named popup, triple_shot hits 3.
2. 8-dir plumbing with cardinal fallback (zero regression), hero hysteresis, distance-based walk, per-entity phase, pet flip/velocity frames, mount move wiring, NPC idle direction fix, class presentation poses, UI fade/slide + smoothed bars.
3. Gemini art: hero diagonals 16 poses x4 = 64 PNGs 128x192 sole y176, then missing poses/class sets, pets phased, 27 missing mob attack frames. Art/Hajar gate per batch. **Delivered as dense sheets, not one picture per sprite** (Hassan art-sheet optimisation, 2027-01-02 — see plan below; sliced output count unchanged, generation picture count minimised).
Tests: audit_classes8, audit_anim8, update 4dir/a03/archer/loot-pets/stats/balance, save-compat.

## Gemini / Nano Banana dense-sheet art plan (Hassan, 2027-01-02)

Standing rules: `docs/OPERATIONAL-MANUAL.md` §6.5.1–6.5.3 + §7.3 slicing gate. Summary: **everything groups** — bosses, mobs, classes/hero, pets, mounts, NPCs, icons, skill FX, map tiles/props/landmarks, UI — into the densest transparent sheet that still slices cleanly at readable resolution. Minimise picture count/cost; never shrink a cell below its floor, never accept fake transparency, gridlines, labels, or baked text. Density is judged on **delivered** sheet px (request the largest size Nano Banana will actually deliver at that aspect; measure the file). Pilot one sheet per category, gate yield, then scale density up/down (≥90% yield keep/increase, 75–89% fix prompt, <75% drop one density step). Salvage passing cells; regenerate only failed cells in a smaller regroup sheet.

Cell floors (generation px; target = 2× final): boss 512/320 (final 256×256) · hero/class/NPC 256×384 / 160×240, sole 91.7% (final 128×192, sole y176) · mob/pet/mount/icon/FX/tile 256/192 (final 128×128) · boss/ult FX 512/320 · prop/landmark/UI 2×/1.5× final. Sheet aspect must match grid aspect; padding ≥6% cell width, shared sole baseline, one camera/light/palette per sheet (tiles edge-to-edge + seamless; FX glow fades in alpha; UI panels are 9-slice, not sprites).

### Bosses — 18: all-in-one vs 4-per-sheet decision rule

- **Pilot first: all 18 in one sheet**, idle (arena-facing/down), grid **6 cols × 3 rows**, square cells. Target sheet **3072×1536 (cell 512)**; acceptable floor **1920×960 (cell 320)** — e.g. a delivered 2048×1024 gives cell ≈341, above floor, gate decides on readability/identity. Below 1920×960 the all-in-one is **rejected on geometry alone** (a 1024-wide sheet would give ≈170 px cells, under the 256 final size).
- **Decision rule:** all-in-one ships only if delivered cell ≥320 **and** the §7.3 slicing gate passes (identity per cell, sole alignment, no bleed, readable at 256 final). If geometry or yield fails → **4-per-sheet compromise**: grid **2×2**, 5 sheets (4+4+4+4+2; last sheet filled as 2 bosses × 2 poses so no cell is wasted), target **1024×1024 (cell 512)**, floor 640×640 (cell 320) — safe at any realistic delivery size. No intermediate re-rolls of the all-in-one more than once; one pilot, then decide.
- **Animation sets (either way):** rows = boss, cols = pose. Core A (idle, move_1, move_2, attack) and Core B (telegraph, hurt, death_1, death_2): **4 bosses × 4 poses, grid 4×4**, target **2048×2048 (cell 512)**, floor 1280×1280 (cell 320) → **5 sheets per set**. Direction set (idle+move × up/left/right, down already covered): 4 bosses × 6, grid 6×4, target 3072×2048 (cell 512), floor 1920×1280 (cell 320) → 5 sheets, phased after core. The gated all-in-one idle sheet doubles as the style/identity reference for every later boss sheet.

### Everything else — grouping table

Convention: rows = subjects, cols = poses/directions/frames, transposed only where that keeps sheet aspect near 1:1–2:1 (manifest records the true layout). Counts are generation pictures; sliced outputs keep existing `btv_..._vNN.png` names/counts.

| Category | Grouping | Grid | Target sheet (cell) | Pictures |
|---|---|---|---|---|
| Classes/hero (6 classes) | 1 class core: 8 dirs × 4 poses (idle, walk_1, walk_2, attack) | 8×4 | 2048×1536 (256×384) | 6 |
| Classes skill poses | 1 class: 8 dirs × 2 (skill cast, hurt/death) | 8×2 | 2048×768 (256×384) | 6 |
| Hero diagonals only (if no class redo) | 4 diag dirs × pose groups of 4 | 4×4 | 1024×1536 (256×384) | 4 (16 poses) |
| Pets (18) | 6 pets × 5 poses (idle, move_1, move_2, attack, hurt) | 5×6 | 1280×1536 (256) | 3 |
| Mounts | all mounts × 4 poses | 4×N | 1024×(256·N) | 1 |
| Mobs (30 types) identity | all 30 idle in one sheet | 6×5 | 1536×1280 (256) | 1 pilot |
| Mobs animation | 6 mobs × 5 poses (idle, move_1, move_2, attack, hurt) | 5×6 | 1280×1536 (256) | 5 |
| NPCs | 4 NPCs × 4 dirs idle (talk/hurt as extra cols) | 4×4 | 1024×1536 (256×384) | per 4 NPCs |
| Icons | per category (weapons / skills / items / UI-status), 64 per sheet | 8×8 | 2048×2048 (256) | ~4–6 total |
| Skill FX | 4 skills × 4 frames (element/class grouped) | 4×4 | 1024×1024 (256) | ~6 |
| Boss/ult FX | 2 FX × 4 frames | 4×2 | 2048×1024 (512) | as needed |
| Map tiles | per biome: 16 variants/transitions, seamless | 4×4 | 1024×1024 (256) | 8 (7 kingdoms + hub) |
| Props | per region/biome, 16 props (tall props: tall-cell sheet) | 4×4 | 1024×1024 (256) | ~8 |
| Landmarks | large region landmarks, readable at map zoom | 3×3 or 4×2 | 1536×1536 (512) / 2048×1024 | 2–3 |
| UI | button states (normal/pressed/disabled/locked × types) + ornaments; panels 9-slice exception | 4×4 | per manifest ratio | ~2 |

Rough core total ≈ 60–70 generation pictures for the full pass (bosses ≤16 incl. directions, classes 12, pets/mounts 4, mobs 6, icons/FX/UI ~12, map ~18, NPCs by count) instead of one picture per sprite — an estimate to be corrected by pilot yields, not a promise. Exceptions needing brief justification: world-map background, title/key art, portraits, 9-slice panel frames.

### Prompt template (every Gemini sheet brief)

> Create ONE sprite sheet image, exactly [COLS] columns × [ROWS] rows of equal invisible cells, aspect ratio [W:H], largest size available, **transparent background (real alpha, no checkerboard, no background colour, no shadow)**. No gridlines, borders, labels, numbers, text, or watermark. One subject per cell, centred, same 3/4 top-down camera, same light direction, same scale and palette/style as the attached reference sheet. Feet/sole on the same baseline at [91.7%/92%] of cell height; keep at least 6% of cell width as empty padding around each subject; nothing may touch or cross a cell edge. Cells in row-major order: (1) [subject, pose, direction, distinguishing features], (2) …, (N) …. Original designs only, Jinn-world identity (perpetual dusk, ash/black sand, copper/bronze/basalt, smokeless flame), no copied reference material, no European devil imagery, no prophets/religious figures.

Per-category prompt additions: bosses — each cell a *different named boss* with its silhouette/material listed, telegraph pose must read as a warning; classes — same character identity/outfit in all 8 directions, direction order fixed (down, down-left, left, up-left, up, up-right, right, down-right); pets/mobs — same creature across its pose row; icons — single centred object, bold silhouette readable tiny, no text/numbers, consistent frame treatment (or none, per brief); FX — frame sequence left→right, glow fades to transparent, no black background; tiles — each cell fills its square edge-to-edge and tiles seamlessly with itself, no border/vignette; props/landmarks — sole baseline, no ground patch baked in; UI — identical button shape across state rows, only state treatment changes, no text.

### Naming, manifest, slicing, gate

- Sheet: `sheet_<category>_<group>_<set>_vNN.png` + sidecar `sheet_..._vNN.manifest.json` (sheet SHA-256, delivered px, cols×rows, cell px, row-major cells with id/pose/dir/output `btv_<category>_<id>_<pose>[_<dir>]_vNN.png`, final size, anchor/sole px, scale class, flip-of). No manifest = not reviewable.
- Slicing scripted/deterministic from the manifest: exact grid crop → downscale to final cell, alpha preserved, no trimming, no hand nudging (misalignment = sheet failure, not an offset). Verify sliced count/sizes/hashes vs manifest before gate.
- Gate (manual §7.3): geometry ≥ floor, true alpha/no halo, no bleed/clipping, sole ±2 px final (boss ±4), centre ±3 px, height ±5%, identity/direction/pose per cell, readability at final game scale in dusk scene, tiles seamless, icons legible at HUD size, FX sequence clean, manifest truth. Per-cell pass/salvage/regenerate + yield % recorded; art-team owners (Yasmina bosses/classes, Omar mobs/pets/mounts, Salma icons/UI, Youssef map/tiles/props/landmarks, Zineb NPCs/FX, Mehdi naming/no-baked-text) review first, **Hajar PASS/FAIL** before integration, in-game screenshot check after.

## Status
Setup/audit done. ChatGPT excluded 2027-01-02 — no longer paused waiting for a ChatGPT leader plan and no ChatGPT gate/tasks are active. Muse is cycle leader (plan/report/commit/push/upload only, never implements); Amine's team implements, Gemini creates Nano Banana art, art-team + Hajar gates apply, Hassan is final authority. Major implementation follows Muse's written slice plan within Hassan's direction. Cycle stays open via Offhand hook (wakes Muse on handed done/blocked, e.g. Gemini). Art-sheet optimisation added 2027-01-02 (Hassan): dense grouped sheets for bosses/mobs/classes/pets/NPCs/icons/FX/map/UI per plan above + manual §6.5.1–6.5.3/§7.3; docs only, no art ordered or generated yet — first step when art starts is the all-18-bosses pilot sheet, gated before any density is assumed.
