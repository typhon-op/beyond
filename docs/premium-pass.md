# Premium Pass — Beyond the Veil (ما وراء الحِجاب)

Lucas order (2026-12-29): **everything in the game must look premium**, bar ×1000.
Matching reference: `art-v04/` (bosses/hero/NPC/mobs/pets/mounts/weapons) +
`release/feature_graphic_v04.webp`. Palette locked: ash charcoal `#1B1E24/#2A2E36`,
bone `#D8D2C4`, copper `#8C5A2B/#C47F42`, cold blue `#6FC7E8/#2E6E9E`,
ember `#E86A2C/#F2B544`, blood rust `#7A2E22`. Cold blue = safety/rest,
ember = danger/heat. Arabic RTL فصحى مبسّطة, LTR containers + right-aligned
Arabic text (shaping lesson). Original art only; reference systems/feel, never
copied art/names/lore.

## Previews (concept tier, Lucas verdict before integration)

- Title + loading: `premium-pass/title-loading-premium.webp`
- HUD + menus: `premium-pass/hud-menus-premium.webp`
- Tiles / props / icons: `premium-pass/tiles-props-icons-premium.webp`
- VFX: `premium-pass/vfx-premium.webp`

![Title loading premium](sandbox://workspace/graphic-design-office/premium-pass/title-loading-premium.webp)
![HUD menus premium](sandbox://workspace/graphic-design-office/premium-pass/hud-menus-premium.webp)
![Tiles props icons premium](sandbox://workspace/graphic-design-office/premium-pass/tiles-props-icons-premium.webp)
![VFX premium](sandbox://workspace/graphic-design-office/premium-pass/vfx-premium.webp)

## Audit — current state vs premium bar

Evidence: `game/scripts/main.gd` (7,496 lines, monolith), 1,380 sprite files,
78 audio files, `cycle1-style.md`, Soufiane MyAndroid passes, Hajar audits.

| Area | Current | Premium gap |
|---|---|---|
| Title | Panel + 3 buttons over world, Noto Sans Arabic | No key art, no calligraphy logo, no atmosphere/particles, no version/credits polish |
| Loading | None (instant panels, region title fade) | No loading screen, lore tips, region art, progress feedback |
| HUD | ColorRect HP/meter bars, text labels, rectangular minimap, text touch buttons | Flat bars, no filigree/icons, minimap unreadable at times, buttons text-only |
| Menus/panels | One `StyleBoxFlat` (dark + copper border, radius 12) reused everywhere | Same flat panel for pause/settings/inventory/skills/shop/bank/board/dialogue; no hierarchy, icons, rarity frames, portraits |
| Typography | Single font NotoSansArabic-Regular, size overrides | No display/calligraphy font for title/boss/region, no numerals style, no outline/shadow system |
| Tiles | 80 tile sprites, 32px procedural, flat variants | Repetition visible, weak transitions/seams, no painted detail, decals sparse |
| Props | 100 prop sprites, basic shapes | Landmarks/shrines/stalls/forge lack detail, scale, glow, animation |
| Icons | 140 icon sprites, 32px basic | Items/skills/status not jewel-like, rarity not readable, hotbar slots flat |
| VFX | 44 vfx + 2 fx sprites, telegraphs/projectiles/nova basic | No particle systems, glow/bloom, trails, hit-stop, screen shake polish, elemental identity weak |
| Characters | v01 basic, v02 better, v03 bosses, v04 concept sheets | v04 not sliced/animated/integrated; frame consistency unproven |
| Audio presentation | 78 files: region music/ambience loops, boss stings, synthesized SFX | No dynamic layers, UI sound family, boss phase music, mixing/mastering, spatial feel; presentation (title sting, shard fanfare) thin |
| Feedback/juice | Damage numbers/floaters, meter, ash-pile | No hit flash consistency, knockback feel, loot beams, rarity fanfare, level-up/shard ceremonies |
| Accessibility/QoL | Audio sliders, mute, vibration | No graphics settings, touch layout editor, text scale, colorblind/status icons, one-hand mode (designed, not shipped) |

Verdict: systems/content are broad; **presentation is the bottleneck**.
Premium pass is art/UI/VFX/audio-presentation, not new mechanics.

## Premium design system (one language everywhere)

1. **Materials:** charcoal glass panels (85–94% alpha), hammered copper trim,
   bone text, cold-blue glow for safe/interactive, ember glow for danger/rare.
2. **Frames:** 9-slice copper filigree frame (corner rivets, thin inner gold
   line), rarity frames common/rare/epic/mythic (grey/blue/violet/ember-gold),
   boss frame with region sigil.
3. **Typography:** display Arabic calligraphy for title/region/boss names;
   Noto Sans Arabic for body; tabular numerals; text outline + soft shadow;
   minimum sizes enforced (HUD ≥18px at 1600×900, body ≥20px).
4. **Icons:** 128px painted icons downscaled, single focal shape, rim light
   top-left, dark outline, rarity glow; status icons shape+color (colorblind-safe).
5. **Motion:** 120–200ms panel ease, button press scale 0.96 + copper flash,
   bar drain ghost (white→red), loot pop, region title letter-spacing fade;
   no slow black fades (Soufiane bug lesson).
6. **Light:** fake glow sprites + additive blending; shrine/lantern/boss cores
   glow; darkness overlay with light cutouts; vignette subtle.
7. **Sound identity:** UI family (open/close/hover/confirm/error in copper/
   stone/wood), title sting, shard fanfare, boss phase stinger, rarity loot
   chime; music stems crossfade explore→combat→boss.

## Upgrades by area

### Title / loading / first impression
- Full-screen key art (feature v04 composition, animated embers/fog/veil crack
  shimmer), gold calligraphy logo, pillar tagline, copper menu buttons with
  icons, version + offline badge, credits.
- Loading: region painting per destination, Arabic lore/weakness tip (never
  gate), gold progress bar with blue-flame head, autosave icon animation.
- New-game intro cards: smith → veil → hub, skippable, Arabic narration text.
- Death screen: ash dissolve, «سقطتَ… والرماد يتذكّر», respawn shrine choice.
- Ending/Rebirth ceremonies: Tree choice cinematic panels, title award card.

### HUD
- Ornate HP/meter/stamina bars with end-caps, ghost drain, low-HP pulse +
  heartbeat audio, meter-full glow + sound.
- Circular minimap, gold ring, region tint, shrine/boss/event markers, expand
  to full map panel with region names/secrets %.
- Hotbar jewel slots with cooldown sweep, tome count/match dot, rarity frame.
- Touch buttons: icon + Arabic label, translucent copper rings, pressed glow,
  customizable layout (touch-controls.md), mount/pet/tome first-class.
- Boss bar: region sigil, name calligraphy, phase pips, shield segment,
  weakness-exposed flash «مكشوف!».
- Buff/debuff row with timers; quest tracker card; dinar/shard counters with icons.

### Menus (inventory/skills/character/shop/bank/board/settings/dialogue)
- Shared premium theme resource (replace ad-hoc StyleBoxFlat in main.gd):
  panel/button/slider/checkbox/tab/scrollbar styles, focus/hover/pressed/disabled.
- Inventory grid with rarity frames, compare tooltip, sort/filter, item art large.
- Skills: icon tree nodes, perk choice cards, progress rings.
- Character: hero portrait (v04), equipment paper-doll slots, stats with icons.
- Shop/bank/board: NPC portrait header, price dinar icon, board parchment cards.
- Dialogue: NPC portrait, name plate, typewriter + blip, choice buttons.
- Settings: graphics (quality/particles/shadows/FPS/resolution/shake/numbers),
  audio, controls layout editor, accessibility (text scale, one-hand, colorblind).

### Tiles / props / world
- Painted 128px tile sets per region (4–6 variants + transitions + decals:
  cracks, ash drifts, ember veins, webs, salt, snow, ink, void rifts).
- Autotile/blend edges hub↔regions; worn paths to shrines/bosses; landmarks
  visible on sightlines; foreground occluders (canopy, arches) with fade.
- Props premium: shrine (animated blue flame + glow), forge/anvil sparks,
  stalls with goods, bridge, chest (open animation), nodes with sparkle/ready state.
- Day/night + weather presentation: phase tint, lamps, rain/sand/ash particles,
  fog layers; region color grading.

### Icons / items / weapons
- Repaint all 140 icons at 128px; weapons/staves/tomes match weapons-v04;
  gems/socket icons; pet/mount/cosmetic icons; map markers; status/element icons.
- Loot presentation: ground glow beam by rarity, name plate, pickup fanfare.

### VFX / combat feel
- Particle systems: hit sparks, elemental procs (burn/blind/poison/exhaust/
  freeze/shock/void), nova ring, dash trail, level-up, shard pickup, shrine rest.
- Telegraphs: ground decals with fill timer, boss AoE patterns, weakness cues.
- Hit-stop 40–80ms on heavy/boss stagger, screen shake scaled, knockback,
  hurt vignette, dodge afterimage, cast charge glow per element.
- Boss intro: name card + sting + arena seal visual; phase transition burst;
  defeat slow-mo ash dissolve + shard ceremony.

### Audio presentation
- Dynamic music: explore/combat/boss stems, 1.5s crossfades, boss phase layers,
  tower/Tree/endgame themes; title theme.
- UI SFX family, footsteps by surface, ambient emitters (forge, market, water),
  spatial panning, ducking under dialogue/boss sting.
- Mastering pass: loudness normalize, loop seams, wav→ogg, bus limits;
  settings sliders actually mapped (master/music/SFX/ambience).

## Implementation phases (each gated Soufiane screenshots + Hajar PASS/FAIL)

- **Phase 0 — Design system:** theme resource, fonts, frame/icon specs, palette
  tokens in code; preview approval by Lucas. No gameplay change.
- **Phase 1 — First impression:** title key art/logo, loading, death/ending cards,
  region/boss name cards. Highest perceived-quality per effort.
- **Phase 2 — HUD/menus:** premium HUD, minimap, hotbar, touch icons, all panels
  on theme, dialogue portraits, settings graphics/accessibility.
- **Phase 3 — World art:** tiles/transitions/decals, props/landmarks, day/night
  + weather presentation, chunk-culling budgets respected (stability-report.md).
- **Phase 4 — Characters/icons/VFX:** slice/animate v04 (idle/move/attack/hurt/
  death, consistency cleanup), repaint icons, particle VFX + combat feel.
- **Phase 5 — Audio presentation:** dynamic stems, UI family, mastering, spatial.
- **Phase 6 — Polish gate:** performance soak (10-min), corrupt-save/settings fuzz,
  RTL/clipping screenshots every screen, boss-feel playtest, release build.

Risks: v04 slicing/animation consistency, APK size (texture atlases, WebP/ASTC,
exclude previews), performance on low-end (quality presets, particle caps),
monolith main.gd (extract UI theme/HUD modules), Arabic text in generated art
(verify shaping; prefer live text over baked text).

## Top upgrades (CEO ranking)

1. Title key art + calligraphy logo + loading lore screens
2. Premium HUD (ornate bars, circular minimap, jewel hotbar, icon touch buttons)
3. Shared menu theme + portraits/rarity frames everywhere
4. Painted region tiles/transitions + landmark props + day/night/weather
5. v04 characters sliced/animated + repainted 128px icons
6. Particle VFX + telegraph decals + hit-stop/shake/loot beams
7. Boss intro/phase/defeat ceremonies + shard fanfare
8. Dynamic music stems + UI sound family + mastering
9. Graphics/accessibility/touch-layout settings
10. Death/ending/Rebirth presentation cards
