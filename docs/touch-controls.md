# Touch Controls — Customizable Layout (Beyond the Veil ما وراء الحِجاب)

**Owner:** Touch Controls team (30 agents, Lucas order 2026-12-29) · **Lead integration:** Amine · **Gate:** Soufiane (MyAndroid screenshots) → Hajar PASS/FAIL
**Status:** Design, implementable. No `main.gd` edits in this doc.
**Baseline verified in code:** viewport 1600×900, `stretch/mode="canvas_items"`; fixed thumbstick bottom-left (`stick_base`, 128px base / 64px knob); fixed buttons bottom-right — هجوم/تفاعل 144×104, تفادي/ضربة الحديد 144×96, جرعة/تبديل السلاح 144×84; إيقاف/حفظ top-left 110×64; 4-slot hotbar bottom-center (slot 3 = tome, tap cycles / long-press ≥500ms opens picker); settings persisted to `user://settings.json` (audio/mute/vibration only today); mount toggle is keyboard `R` + menu only (known gap), pets/cosmetics via stable/inventory menus.
**Pillar check:** layout is player preference, never progression. No layout choice gates content, stats, or story. Arabic فصحى مبسّطة, RTL lesson applied throughout: **LTR layout containers + right-aligned Arabic text** for manually positioned controls (shaping unaffected); never mirror coordinates by flipping the CanvasLayer.

---

## 1. Goals / non-goals

**Goals**
1. Player drags **every** touch control (joystick + all buttons + hotbar) anywhere on screen.
2. Per-control **resize** (scale) and **opacity**, plus global sliders.
3. **Presets:** default, one-hand left, one-hand right, tablet — one tap, then fine-tune.
4. **Reset** to default (with confirm), **save layout** automatically + named custom slot.
5. **Safe zones:** notch/camera cutout, gesture bars, rounded corners, HUD text zones — controls can never be lost off-screen or under system UI.
6. First-class buttons for **mount / pet / tome** (today mount has no touch button).
7. Edit mode fully in Arabic, usable one-handed, testable in MyAndroid emulator.

**Non-goals:** remapping keyboard/gamepad (separate backlog), changing button *functions*, free-form HUD text dragging (health/minimap stay anchored; only controls move — see §9 optional), cloud sync (offline game).

---

## 2. Control inventory (stable IDs)

Every customizable element gets a stable string ID. IDs are save-format contract — never rename, only add.

| ID | Arabic label | Type | Default size (1600×900) | Behaviour |
|---|---|---|---|---|
| `joystick` | عصا التحكّم | drag area + knob | base 128, knob 64 | analog move; floating-origin option §5 |
| `attack` | هجوم | hold button | 144×104 | hold = attack/cast |
| `interact` | تفاعل | hold button | 144×104 | hold = gather/talk |
| `dodge` | تفادي | tap | 144×96 | dodge roll |
| `heavy` | ضربة الحديد / نوفا | tap | 144×96 | heavy / elemental nova with staff |
| `potion` | جرعة | tap | 144×84 | use potion (count badge) |
| `swap` | تبديل السلاح | tap | 144×84 | swap weapon |
| `tome` | الكتاب | tap / long-press | 96×96 | tap cycle tome, long-press picker, count + match dot |
| `mount` | المطيّة | tap (toggle) | 96×96 | mount/dismount; disabled in tower (greyed, still movable) |
| `pet` | الرفيق | tap / long-press | 96×96 | tap call/dismiss pet, long-press feed/status |
| `hotbar` | الشريط السريع | group of 4 slots | 4×72 + gaps | moves/scales as one group; slots keep order |
| `pause` | إيقاف | tap | 110×64 | pause/settings |
| `save` | حفظ | tap | 110×64 | quick save |
| `inventory` | الحقيبة | tap | 96×72 | open inventory |
| `skills` | المهارات | tap | 96×72 | skills/perks panel |
| `minimap_toggle` | الخريطة | tap | 72×72 | minimap 1×→2×→hidden (existing toggle) |

Rules:
- `tome` is promoted out of hotbar slot 3 into its own button **and** hotbar keeps a mirrored tome slot (same action) — staff players get a big dedicated button, melee players can shrink/hide it (§4 visibility).
- New buttons (`mount`, `pet`, `tome`, `inventory`, `skills`, `minimap_toggle`) must exist in default layout from first ship of this system; hiding is player choice, absence is not.
- Badges (potion count, tome count/match dot, mount stamina ring, pet loyalty heart) are children of their button and scale/fade with it.

---

## 3. Data model & persistence

Layout lives in **settings**, not progression save: `user://settings.json`, new key `touch_layout`. Rationale: layout survives new game / Rebirth / save-slot deletion; `ProgressionData`/`NarrativeData` separation untouched. Settings file already loads with per-key defaults (`_load_settings`), so old files migrate by absence.

```json
"touch_layout": {
  "version": 1,
  "preset": "default",
  "global_scale": 1.0,
  "global_opacity": 0.92,
  "joystick_mode": "fixed",
  "controls": {
    "attack":   {"x": 0.875, "y": 0.791, "scale": 1.0, "opacity": 1.0, "visible": true},
    "joystick": {"x": 0.112, "y": 0.800, "scale": 1.0, "opacity": 1.0, "visible": true}
  },
  "custom_slot": null
}
```

- **Coordinates are normalized centre-points** (`x`,`y` ∈ 0..1 of viewport), not pixels. 1600×900 design space maps cleanly to any phone/tablet aspect under `canvas_items` stretch; centre anchoring makes resize grow symmetrically and presets aspect-proof.
- `scale` per control 0.6–1.8 (joystick 0.7–1.6); effective size = default size × `global_scale` × `scale`, clamped so touch target ≥ 44dp equivalent (≈72px at design res) and ≤ 320px.
- `opacity` per control 0.15–1.0; effective alpha = `global_opacity` × `opacity`, floor 0.12 so a control is never truly invisible in edit mode (edit mode forces ≥0.55, §6).
- `visible`: player may hide optional controls (`save`, `inventory`, `skills`, `minimap_toggle`, `pet`, `mount`, `tome`). Core combat set (`joystick`, `attack`, `interact`, `dodge`, `heavy`, `pause`) cannot be hidden — edit UI disables the toggle with hint «هذا الزرّ أساسيّ».
- `custom_slot`: full snapshot of `controls`+globals saved by «حفظ التخطيط» (§6); preset buttons never overwrite it.
- **Sanitization on load** (same discipline as save v8 corrupt-id handling): unknown IDs dropped, missing IDs filled from active preset, NaN/out-of-range clamped, wrong types → preset default. Corrupt `touch_layout` must never block boot — worst case = default layout.
- Writes: debounced (300ms after last edit change) via existing `_save_settings()`; also flush on edit-mode exit and on pause. Atomicity: write tmp + rename (stability-report recommendation; settings currently non-atomic — fix in same pass).

---

## 4. Presets

Preset = full `controls` table + globals. Applying a preset replaces positions/scales/opacity/visibility, keeps `custom_slot`. Coordinates below are normalized centres; implementer encodes exactly, then Soufiane screenshots verify.

### 4.1 `default` — الافتراضيّ (two thumbs, matches shipped layout)
Joystick bottom-left (0.11, 0.80); attack (0.915, 0.84), interact (0.815, 0.84), dodge (0.915, 0.695), heavy (0.815, 0.695), potion (0.815, 0.575), swap (0.915, 0.575); tome (0.715, 0.84), mount (0.715, 0.695), pet (0.715, 0.575); hotbar bottom-centre (0.50, 0.93); pause (0.045, 0.055), save (0.045, 0.145); inventory (0.955, 0.055), skills (0.955, 0.145), minimap_toggle (0.955, 0.235). Global scale 1.0, opacity 0.92, joystick fixed.

### 4.2 `one_hand_right` — يد واحدة (يمين)
Everything in right-thumb arc; joystick becomes floating-origin (§5) anchored right half. Joystick (0.78, 0.78) scale 1.15; attack (0.93, 0.62) scale 1.1, dodge (0.93, 0.46), interact (0.80, 0.50), heavy (0.80, 0.65), potion (0.68, 0.60) scale 0.9, swap hidden→visible small (0.68, 0.74) scale 0.85, tome (0.93, 0.30) scale 0.9, mount (0.80, 0.34) scale 0.85, pet hidden by default; hotbar vertical right edge (0.965, 0.78) — **hotbar group supports `orientation: "h"|"v"`** in preset data; pause (0.93, 0.08), save hidden; inventory (0.80, 0.08), skills (0.68, 0.08), minimap_toggle (0.56, 0.08).

### 4.3 `one_hand_left` — يد واحدة (يسار)
Exact mirror of 4.2 (`x → 1−x`), hotbar vertical left edge. Mirror is a data transform at preset-build time, **not** runtime RTL flipping — Arabic labels stay correctly shaped.

### 4.4 `tablet` — لوحيّ
Wider spread, smaller relative buttons, hotbar bottom-centre raised: global scale 0.85, joystick (0.09, 0.82), combat cluster right (attack 0.94/0.85 …), tome/mount/pet column x=0.78, pause/save top-left, inventory/skills/minimap top-right, opacity 0.85. Auto-suggested (not forced) when aspect ≥ 4:3 or diagonal class large — suggestion toast once: «جرّب تخطيط اللوحيّ؟» with [تطبيق] [لا، شكرًا].

### 4.5 `custom` — تخطيطي
Restores `custom_slot`; disabled (greyed, «لا يوجد تخطيط محفوظ») until first «حفظ التخطيط».

Any manual drag/resize/opacity change sets `preset: "custom_dirty"` internally (displayed as «معدّل») without touching `custom_slot` until explicit save.

---

## 5. Joystick modes

- `fixed` (default): base stays at layout position; knob follows thumb within radius; release recentres.
- `floating`: touch-down anywhere in joystick half (left half default/one-hand-left, right half one-hand-right; in custom, half = side of joystick centre) spawns base at touch point (clamped to safe zone), drag = vector, release fades base back to layout anchor at 35% opacity ghost. Buttons take priority: a touch starting on any button never spawns joystick.
- Dead zone 12% radius, max radius = base radius × scale; sprint at >92% deflection (existing speed behaviour unchanged).
- Multi-touch: joystick touch index tracked separately from button touches; attack-hold + joystick-drag + dodge-tap simultaneously must work (3+ touch points). Buttons use `button_down/up` as today; ensure `mouse_filter` and touch emulation settings don't double-fire (test on device, §10).

---

## 6. Edit mode UI (Arabic)

**Entry:** الإعدادات → «تخطيط أزرار اللمس» (from title settings and pause settings both). Entering edit mode: game pauses (world frozen, autosave first), dim overlay 45%, all controls shown at ≥0.55 opacity with gold dashed outline + name label, safe-zone border drawn (§7), HUD text zones hatched «منطقة نصّ».

**Interactions**
- **Drag** any control: follows finger (centre offset preserved, no jump), 8px grid snap toggle «محاذاة» (default on), edge/centre guide lines when aligned with another control or screen centre, live clamp to safe zone. Overlap allowed (player's choice) but overlapping pair outlines turn amber as warning.
- **Select** (tap without drag): control highlighted; bottom edit bar shows its Arabic name + sliders: «الحجم» 60–180%, «الشفافية» 15–100%, toggle «إظهار» (if hideable), button «إعادة هذا الزرّ» (reset single control to preset).
- **Pinch** on selected control = resize (optional phase 2; slider is the guaranteed path).
- **Top bar (RTL order, right→left):** «تعديل التخطيط» title · preset chips: الافتراضيّ | يد يمين | يد يسار | لوحيّ | تخطيطي · «حفظ التخطيط» · «إعادة الكلّ» · «تمّ» (exit). Chips scroll horizontally on narrow screens.
- **Global sliders** (in edit bar when nothing selected): «حجم الكلّ», «شفافية الكلّ», joystick mode toggle «عصا ثابتة / عائمة», snap toggle.
- **Reset all** → confirm dialog: «إعادة التخطيط إلى الافتراضيّ؟» [إعادة] [إلغاء]. Reset single control = no confirm.
- **Save layout** → writes `custom_slot`, toast «حُفظ التخطيط». Exiting with unsaved changes: layout still auto-persists as current (player never loses work); only the named slot needs explicit save. «تمّ» returns to settings; «تجربة» button exits edit mode into live gameplay for 10s test then reopens edit (phase 2 if time).
- All edit UI text Arabic MSA simplified, numbers Western or Arabic-Indic consistent with existing HUD (٪ with isolate wrapping like inventory bidi fix), font sizes ≥20px design res, touch targets ≥72px.

**Accessibility:** edit mode fully operable with one finger; no long-press required anywhere in edit UI; colour-blind safe (gold outline + label, not colour alone); vibration tick on snap/align if vibration setting on.

---

## 7. Safe zones & RTL

- **Safe rect** = viewport inset by: `DisplayServer.get_display_safe_area()` where available (notch/cutout), plus minimum margins — sides 24px, top 20px, bottom 36px (gesture bar) at design res. Control **centres** clamp so the whole scaled control stays inside safe rect; if a control is larger than safe rect allows (huge scale + small screen), clamp centre to safe-rect centre on that axis.
- **HUD reserve zones** (soft, warning only): top-right health/weapon text block, top-centre region title, bottom-centre dialogue/prompt. Dragging a control into a reserve zone shows amber outline + hint «قد يغطّي نصًّا مهمًّا» but is allowed — player sovereignty, informed.
- **RTL:** Arabic labels right-aligned inside buttons; edit bar and preset chips laid out right-to-left visually via explicit LTR containers with reversed child order (project RTL lesson). Coordinates/presets are physical (left/right thumb), never logical — switching language (future) must not move controls. One-hand presets are named by physical hand (يمين/يسار), independent of text direction.
- Rotation/aspect change: normalized coords re-project; controls re-clamp to new safe rect; layout itself unchanged. Portrait phones: game is landscape; if forced portrait letterbox (MyAndroid tablet frame), controls stay inside game rect.

---

## 8. Implementation plan (modular `_tc_` section)

Follows project pattern: append-only modular section in `main.gd`, existing systems untouched except hooks.

1. **Registry:** `_tc_register(id, control, default_size, hideable)` called for every control in §2 at HUD build; replaces hard-coded positions in `_build_hud`/`_vs_build_hud` (positions become preset data). Joystick base+knob registered as one unit; `stick_base` derived from layout.
2. **Apply:** `_tc_apply_layout()` — for each ID: centre → pixel pos (`centre × viewport − size/2`), size = default × scales, `modulate.a`, `visible`. Called on boot, preset change, edit change, viewport resize (`get_tree().root.size_changed`).
3. **Presets as const tables** `_tc_preset(name) -> Dictionary`; one-hand-left generated by mirror transform; tablet/default explicit.
4. **Edit mode:** `_tc_enter_edit()`, `_tc_exit_edit()`, overlay CanvasLayer above HUD (below pause panel), drag handling via `gui_input` on per-control edit handles (transparent `Control` overlays so gameplay buttons never fire while editing), selection state, sliders wired to selected/global.
5. **New buttons:** `mount` → `_p2_toggle_mount()` (existing), `pet` → call/dismiss + long-press feed, `tome` → `_st_cycle_tome()` / long-press `_st_open_tome_picker()` (existing hotbar logic reused, not duplicated). Disabled states: mount in tower, pet none owned («لا رفيق بعد» toast), tome with melee weapon still cycles (pre-load) but badge dimmed.
6. **Persistence:** `_tc_load()` sanitizes `settings.touch_layout`; `_tc_save()` debounced into `_save_settings()`; atomic settings write.
7. **Settings entry:** add «تخطيط أزرار اللمس» button to pause/settings panel (both title-settings pure mode and in-game pause); layout applies immediately on exit, no restart.
8. **Smoke tests** (extend suite, target +14 checks): default preset equals shipped positions; drag-equivalent set/clamp; scale/opacity clamps; hide core rejected; preset apply/mirror symmetry; custom slot save/restore; corrupt layout sanitization (unknown ID, NaN, string coords); safe-zone clamp with fake inset; normalized→pixel at 1600×900 and 1280×720; joystick floating spawn half; mount/pet/tome buttons wired; settings round-trip; old settings file without key boots default.
9. **Assets:** dashed outline + guide lines drawn procedurally (no new sprites required); optional designer pass: edit-mode frame, preset chip icons (hand left/right, tablet) palette-locked.

**Phasing:** Phase 1 = registry + presets + drag/scale/opacity + reset/save + safe zones + mount/pet/tome buttons. Phase 2 = pinch resize, «تجربة» test mode, floating joystick polish, HUD-text dragging if Lucas orders.

---

## 9. Risks / open decisions (CEO defaults chosen)

- **Overlap vs usability:** allowed with amber warning (default). Hard collision prevention rejected — frustrates one-hand clustering.
- **Hotbar orientation** vertical in one-hand presets: implement `orientation` in group data (default chosen; fallback = horizontal if implementation slips, preset still usable).
- **Opacity floor:** 0.15 per control / 0.12 effective; edit mode forces visibility. A player can still make buttons near-invisible in gameplay — their choice, reset path always in settings.
- **MyAndroid letterbox** makes text tiny (Soufiane note): edit-mode screenshots must use enlarged crops; judge layout at design res, not emulator frame.
- **Performance:** layout apply is event-driven only; no per-frame cost except existing joystick/button handling. Edit overlay freed on exit. Stability team sign-off: no new per-frame loops.
- **Save compat:** settings-only change; progression save v8 untouched; downgrade to 1.0.1 ignores unknown settings key safely.

---

## 10. Verification gates

1. Smoke tests green incl. new `_tc_` checks; import + runtime clean.
2. **Soufiane MyAndroid:** screenshots — default layout gameplay, edit mode (Arabic labels, safe border), one-hand right applied, dragged/resized/faded attack button, reset confirm, mount/pet/tome buttons visible; attack-hold + joystick multi-touch note.
3. **Hajar gate:** corrupt-settings fuzz, core-button hide attempt, off-screen drag attempt, preset round-trip, layout persists across kill/relaunch, no placeholder text, RTL shaping in edit UI.
4. Lucas playtest: one-hand comfort verdict on real phone (emulator cannot prove thumb reach).

---

*Touch Controls team (30) — design complete, ready for Amine integration in v1.2 alongside living-world/events, or earlier as standalone QoL if CEO orders.*
