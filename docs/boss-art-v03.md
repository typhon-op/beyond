# Boss Art v03 — Idle Preview for Lucas Verdict

Higher tier than v02 (Lucas: "can be better"). Idle frames first only;
attack/hurt/telegraph/death to follow in same style if approved.

## Assets
- Generator: `tools/generate_boss_v03.py` (deterministic, Pillow+numpy, original)
- 10 idle sprites, **256×256** RGBA (v02 was 128×128):
  `game/assets/sprites/btv_boss_<slug>_idle_v03.png`
- Preview: `game/assets/sprites/btv_preview_boss_v03_contact_sheet.png`
  (5×2, Arabic + transliteration labels; preview prefix excluded from export)

## What changed vs v02
- Supersampled 4× rendering, downscaled — antialiased painterly edges
  instead of flat vector shapes
- Diagonal gradient shading on every form (top-left light per style sheet),
  rim light on up-left edges, clipped texture speckle (stone, bark, metal,
  cloth), cloth-fold shading, faceted gems with sparkle
- Menacing slit glowing eyes under brow shadow (v02: cartoon dot eyes)
- Asymmetric silhouettes/poses: Haris knuckles-down + resting hammer +
  snapped horn, Nassaj 8 jointed legs + translucent veil layers, Ghawwas
  riveted helm + glass reflection + barnacles, Marid broken sun halo +
  spiral tornado, Banna crane frame + furnace grate + gear pauldron,
  Katib layered script scroll-wings + floating pages, Malik throne
  integrated into silhouette + floating shards, Mutakabbir layered
  peacock fan + mirror shield, Qabid feather-row ash wings + great scythe,
  Qalb gnarled branches + ember fruit + bark face
- Palette-locked: base colors from cycle1-style.md (+ v02 region accents);
  all shading is derived tints/shades of those bases

## Integration (after Lucas verdict, Amine)
- v01/v02 untouched; swap idle refs to `_v03`
- Scale: v02 at 1.5–2.0 (128px). For same on-screen size v03 = **0.75–1.0**;
  anchor feet ≈ y 240/256, center x = 128
- Godot import pass needed for new PNGs; note filtering: v03 is
  antialiased, so linear filtering suits it better than nearest
- Remaining frames (attack/hurt/telegraph/death/move) to be generated in
  v03 style on approval; do not mix v02 frames with v03 idle in-game

## Honest caveat
Still procedural/stylized, not hand-painted or AI-painted. Richer shading,
detail and silhouettes than v02, same art family. A further tier would be
AI-generated painted sprites with cleanup (higher cost/time, consistency
risk across frames).
