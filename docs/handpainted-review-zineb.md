# Hand-painted review — Zineb (UI / launcher / preview slice + consistency gate)

Date: 2027-01-01 · Designer/reviewer: Zineb · Status: slice done, **not integrated**
(no smoke run, no push — integrator's step). Team-only; do not send sheets to
Lucas unless he asks (then ≤256KB each).

Honest label: this is **hand-painted-looking, code-painted** material work
(PIL), not literal human hand painting. Geometry is preserved; only the
material layer changed.

## My slice — what was done

Inventory: **55 files** — `game/assets/ui/*.png` (35) +
`game/assets/sprites/btv_launcher_*.png` (4) + `btv_preview_*.png` (16).
`btv_media_*.png` and `btv_sheet_*.png`: **0 files exist** in the tree.

| Treatment | Count | Files | What was applied |
|---|---|---|---|
| Full painted | 32 | `portrait_*_v04.png` (hero/NPC framed+alpha, 9 story bosses, 8 wardens) | Gouache planes (median flatten + 16-level posterize blend, fine detail kept for eyes), 2 pooling warm/cool glazes, split-tone (violet-brown shadows / ember highlights), 2 passes of form-following brush strokes coloured from the source, broken warm ink contour, ember rim on lit edges, light vignette, 2px-correlated ash grain, sparse ember/ash speckle |
| Painted UI frame | 1 | `minimap_parchment_sc2.png` | Glazes + light strokes + strengthened ink linework (charcoal/woodcut family); strokes kept light so map reading survives |
| Identity locked, subtle only | 6 | `typhon_logo_anim.png`, `btv_boot_splash_1600x900.png`, `btv_launcher_{bg,fg,icon,mono}_*.png` | **Lucas: "Keep Typhon" — no redesign, no text change, no game name added.** Masked low-frequency glaze + fine grain on the lit subject only; flat black fields pixel-clean; mono silhouette untouched |
| Preview, legibility-safe | 16 | `btv_preview_*_sheet*.png` | Masked glaze only, no grain — labels/checker stay crisp. These are review sheets, not runtime art (see integrator notes) |

Tool: `tools/handpainted_zineb_ui.py` (`backup|apply|verify|contact-before|contact-after`),
deterministic seed per path, always repaints **from the backup**, so re-runs
never stack paint on paint. Backup: `backups/pre-handpainted-20270101/zineb/`
(55 files, original relative paths). Contact sheets (team-only):
`shots-handpainted/zineb-before.jpg`, `shots-handpainted/zineb-after.jpg`.

### Iteration log (what I caught and fixed before batching)
1. Prototype (hero/boss/Rasif/minimap/TYPHON) v1: too dark, grain+speckle read
   as TV static, vignette crushed corners → grain/speckle cut ~60%, value
   lifted, strokes lengthened/strengthened, contour softened. v2 + 2× zoom:
   dry-brush marks visible on cloth/ground, face intact → batched.
2. **File-size blow-up**: first batch was **+216% bytes** (previews 6.4×) —
   per-pixel grain destroys PNG compression. Fixes, in order: 2px-correlated
   ash-tooth grain; subtle glaze/grain masked to lit/detail areas (flat
   backgrounds untouched); final RGB round-to-4 gouache step (64 levels/ch,
   alpha untouched); preview sheets glaze-only. Palette quantization was
   tested and **rejected** — it shifts alpha (max diff 25–49), breaking the
   alpha-exact rule.

### Verification (my slice)
- `verify`: **55/55 same dimensions, alpha channel byte-identical** vs backup
  (asserted in `apply` too). RGB stays RGB, RGBA stays RGBA; only
  `btv_boot_splash` changed mode P→RGB (same 1600×900, no alpha to preserve,
  avoids palette banding of the glaze) — integrator: confirm Godot reimport OK.
- Size: 5,626,971 → 5,427,701 bytes (**−3.5%** overall). Per class:
  portraits 0.98×, identity 1.03×, previews 0.80×, parchment 3.33×
  (+106KB, the one growth — strokes over flat speckle; acceptable, watch it).
- Visual: before/after sheets inspected; portraits read warmer/ember-lit and
  painterly at sheet size, faces/weapons/warden gold frames intact, TYPHON
  logo/boot/launcher identity unchanged, mono icon silhouette unchanged,
  preview labels still legible.

### Honest limits of my slice
- Source portraits were already detailed/dark; the pass unifies material and
  palette, it does not redraw anatomy, poses or costumes. Alpha (unframed)
  portraits are slightly softer than framed ones — check at real dialogue size.
- No in-engine screenshot, no phone check, no smoke test in my slice —
  integrator must do the frozen-tree gate. Nothing here is "final" until
  Lucas's device verdict.
- Preview sheets now show **pre-redesign** sprites under a glaze; they are
  stale the moment other slices land. Regenerate them from the new sprites
  or exclude from export — do not ship them as evidence of the new look.

## Consistency criteria for the integrator (all five slices)

Apply as a pass/fail gate on the merged contact sheets + in-engine shots.
Any single FAIL sends that asset set back to its designer, not to a global
filter fix.

### A. Geometry & technical (hard fails)
1. Same path, same dimensions, **alpha byte-identical** to the pre-handpainted
   backup (or a documented, intentional alpha fix). No `.import`/UID breakage.
2. Silhouette/anchor/frame registration unchanged; animation boil never moves
   feet, anchors or telegraph shapes. Tiles: no new seams/checker at edges.
3. Byte budget: slice total ≤ ~1.15× original; any single file >2× must be
   justified in the designer's report (grain is the usual culprit — correlated
   ~2px grain, masked off flat fields, RGB round-to-4; never palette-quantize
   RGBA, it corrupts alpha).
4. Deterministic tool + backup present per designer; repaint-from-backup only.

### B. Material & mark scale (the "one hand" test)
5. One mark scale across hero/NPC/mobs/bosses/props/ground/icons/portraits:
   brush width and grain cell size must match at **display size**, not source
   size (a 512px boss and a 96px mob should show similar tooth on phone).
6. Layered glazes with irregular pooling edges — no flat fills, no perfect
   vector curves, and **Gaussian blur alone is a FAIL** ("filter over flat").
7. Ink contour: thick-thin, slightly wobbling, warm/cool near-black from the
   palette (never pure #000 everywhere), broken where light hits hardest.
8. Pointillist dabs only as punctuation (embers, ash motes, flame, magic) —
   roughly one surface in four. Whole-surface speckle = TV static = FAIL.

### C. Palette & value (Jinn identity)
9. Perpetual dusk family: ash/black sand/basalt, copper/bronze/black marble,
   smokeless-flame accents. Shadows lean violet-brown, highlights ember —
   the split-tone my portraits use; other slices should match it so portraits
   and world sit in one light.
10. Brightest value reserved for ember/flame; darkest for ink/occlusion.
    Hero/enemies separable from dusk ground by value + rim (+ ground ring /
    contact occlusion — nothing floats).
11. No conventional-medieval reinterpretation, no European horned-devil
    imagery, no shirk/prophets. Flame creatures: glaze layers + dabs + ink
    contour + inner/outer flame value steps — no flat cartoon flame beside a
    painted world.
12. UI frames/tablets/seal script: charcoal/woodcut greys + one ember accent
    (minimap parchment is the reference). Arabic text/seal script must stay
    legible — paint never eats letterforms; RTL layout untouched.

### D. Identity locks
13. TYPHON logo/boot/title/launcher: identity locked (Lucas: "Keep Typhon").
    Subtle glaze/grain only, no redesign, no game name added, mono icon
    silhouette exact. Any other designer touching these = FAIL.

### E. Readability at real size (player test)
14. Judge at phone size and in-engine against the actual ground, beside
    hero/bosses — not zoomed in an editor. Silhouette must read at 96px.
15. Combat telegraphs/weakness cues at least as readable as before; boss
    identity/weakness still discoverable. Portraits: face/eyes intact at
    dialogue size, framed and alpha variants consistent with each other.
16. Contact sheet before/after per designer, team-only; integrator builds one
    merged sheet (all slices) + title/HUD/dialogue/combat screenshots and
    checks B–E across slice boundaries — mismatched grain or palette between
    neighbours is the most likely defect.

### F. Integration order
17. Freeze tree → merged contact sheet → criteria A–E → smoke/audit →
    emulator/device screenshots → report counts, sizes, tests, honest limits.
    Preview/contact-sheet PNGs regenerated last, from final sprites.
18. Never call the result final/premium before Lucas's device verdict;
    requested screenshots to Lucas ≤256KB, pictures only if he asks.
