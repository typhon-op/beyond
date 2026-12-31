# Beyond the Veil v2.3.0 — Second Audit (what needs to be added or fixed)

Date: 2026-12-30
Build audited: v2.3.0 / versionCode 230, APK 65,644,244 bytes, SHA256 `07707b2f63c63235218f32290f3c5ff64d5fb5789887feeb68e29edd483c0ec4`.
Source: `beyond-the-veil-source-v2.3.0.zip` (80,109,311 bytes), extracted to `/tmp/scratchpad/v230`. No file in the workspace or the source was changed.
Companion docs: `audit/AUDIT.md` (first audit, v2.1.9), `audit/BOSS-LAIR-RPG-PLAN-v2.2.0.md`, `audit/FIX-MISSING-v2.3.0.md`.

## 1. Verdict

**Code-complete for the boss-lair plan, but not release-ready.** All 29 test suites pass on headless Godot 4.8, perf is within budget, fonts render, and the hub guard holds. The blockers are now outside the code: no device proof, derived art, a bundletool AAB, local-only screenshots and unreviewed audio. A few small code cleanups remain.

## 2. Evidence and method

| Check | Result | How |
|---|---|---|
| Godot 4.8 project import | Passed, 0 script errors | `--headless --import` on `v230/game` |
| `smoke_test.gd` | 716 PASS, 0 FAIL | headless run |
| `world_invariant_test.gd` | 8 PASS, 0 FAIL | headless run |
| `audit_font_test.gd` | 9,687 strings, 136,579 chars, 0 missing | headless run |
| `audit_touch_test.gd` | 0 FAIL | headless run |
| `audit_layout_test.gd` | 0 FAIL | headless run |
| `audit_inventory_test.gd` | 0 FAIL | headless run |
| `audit_narrative_test.gd` | 0 FAIL | headless run |
| `audit_art_v23_test.gd` | 0 FAIL | headless run |
| `audit_lair_test.gd` | 0 FAIL | headless run |
| `audit_loot_pets_test.gd` | 0 FAIL | headless run |
| `audit_lair_interior_test.gd` | 0 FAIL | headless run |
| `audit_fix_remaining_test.gd` | 0 FAIL (29 checks) | headless run |
| `audit_qst_runtime_test.gd` | 0 FAIL (9 checks) | headless run |
| `perf_profile.gd` | boot 1.66 s internal (3.17 s wall); hub p95 4.57 ms; 30-mob p95 7.82 ms; boss p95 5.62 ms | headless run |
| APK / AAB / source | Sizes and SHA256 from the fix-remaining report | report reading |
| Real Android device | **Not done** | no device available |
| Audio | **Not listened to** | no audio review |

Resource-leak warnings at exit (110–117 RID allocations, 116 resources in use) are present in every run. They are shutdown-time only and do not fail any test, but they are unresolved.

## 3. What already works (verified)

- Core loop and 29 test suites green on the v2.3.0 source.
- Arabic font: `gui/theme/custom_font` is set to `btv_theme_font.tres`; `audit_font` reports 0 missing glyphs across 9,687 strings.
- Hub guard: `world_invariant_test` confirms no foreign-region monster is dragged into the starter valley (8 PASS).
- Joystick: tracked by touch index in the v2.3.0 source (touch test 0 FAIL).
- Story data is wired at runtime: `boss_lines` (18), `item_descriptions` (199), `tree_choice_ui`, 10 memory fragments, 18 `boss_lore` packets.
- Save v11 with v10 migration; `save_v11` test 6 PASS.
- License files ship with the source (`game/LICENSE.txt`, `game/NOTICE.txt`, `game/licenses/`).
- Version is consistent: `export_presets.cfg` 230/2.3.0.
- Main code is refactored: `main.gd` is 332 lines across 24 system modules (vs 13,792 lines in v2.1.9).
- Perf: all three budgets (hub, 30-mob, boss) sit well under 12 ms p95.

## 4. What still needs to be added or fixed

These are the gaps. They are grouped by priority. Each item states what to do, not just what is wrong.

### P0 — Release blockers (must close before any upload)

| # | Gap | What to do | Owner |
|---|---|---|---|
| A1 | No device proof | Run the 13-step playtest from `audit/BOSS-LAIR-RPG-PLAN-v2.2.0.md` §14.7 on a real phone. Record touch/3-finger, Back, FPS 30/60, thermals, Arabic keyboard, intro/voice, TYPHON animation, save load and a full playthrough. Save the result as `audit/DEVICE-PROOF-v2.3.0.md`. | Lucas / Muse |
| A2 | Derived art, not painted | Replace the 471 derived files (`tools/make_lair_art.py` output) with painted art. Keep names `btv_*_v04.png` so `_tex()` auto-upgrade works. Start with 13 pets (6 frames each) and 2 armor sets. | Artist |
| A3 | AAB is bundletool, not Gradle | Rebuild the AAB with Godot's Gradle export using the release keystore (password via env only). Run `bundletool validate` and jarsigner verify. Replace before Play submission. | Developer |
| A4 | Store screenshots are local renders | Recapture all store shots on a device. Remove the old placeholder kit. | Lucas / Muse |
| A5 | Audio never reviewed | Listen to region ambience, door, pet, boss splash and forge sounds. Write `audit/AUDIO-REVIEW-v2.3.0.md`. Audio stays optional; no gate depends on it. | Audio reviewer |

### P1 — Small code cleanups (developer, with tests)

| # | Gap | What to do | Test |
|---|---|---|---|
| B1 | Heart id mismatch | `heart_ashgrasper` vs boss id `qabid`. Rename for consistency and add a `from_dict` migration so old saves load. | `audit_save_v11_test` |
| B2 | Signature/pet effects only partly verified | Boss-hit paths use the existing weakness systems; some pet bonuses were un-proxied in the fix-remaining pass. Verify each in a real fight and wire any that are still proxied. | `audit_loot_pets_test` + manual |
| B3 | Side-room reward value | The side room gives 1 heart material + 1 tablet. Check it feels worth the trip in a human playtest. If too small, add one more heart material or a small cosmetic. Never gate the boss on it (rule 8, S11). | `audit_lair_interior_test` |
| B4 | Resource leaks at exit | 110–117 RID allocations leak on shutdown. Explain or fix; pool projectiles/floaters if needed. | perf + smoke |
| B5 | Unexplained perf spikes | `max_ms` reaches 52.28 ms (hub), 49.95 ms (30-mob) and 17.82 ms (boss) while p95 is fine. Find the spike source (allocation, GC, single heavy frame) and remove it. | `perf_profile` |
| B6 | Quest hint and pin polish | NPC "!" mark and full-map lair pins shipped, but readability on a phone (M-P1 item 13) must be checked on device. | device sheet |

### P2 — Art and presentation (artist + developer)

| # | Gap | What to do |
|---|---|---|
| C1 | Pet frames | 13 new pets have 4 frames; target 6 (idle, move 1, move 2, attack 1, attack 2, hurt). 5 starter pets need 1 attack frame each. |
| C2 | Armor layers | Paint 2 sets first (Ash Smith, Void), then 4 more. Drop the colorized-region method. Keep 12 core frames per facing. |
| C3 | Held weapons | Paint one sprite per family (7 + 4 signature shapes + 18 skins = 29) plus upgrade glow masks (3 tiers) and gem tints (7 colors). |
| C4 | Lair art | Paint 4 new floor tiles and 4 new prop sets (2 props each) for the 4 new families; paint 18 murals or 1 mural frame with text overlay. |
| C5 | UI icons | 5 stat icons, 5 rank badges, lair key slot, pet card silhouette, 2 new buttons. |
| C6 | APK size budget | Painted art must keep the APK ≤ 86 MB (currently 65.6 MB leaves ~20.4 MB). Compress PNGs or lazy-load lair art on entry if needed. |

### P3 — Performance and stability (developer)

| # | Gap | What to do |
|---|---|---|
| D1 | Phone profiling | Profile a clean release build on a low-end and a mid-range Android device: cold start, frame time in hub and boss fights, memory peak, 20-minute thermal drift. Set concrete budgets. |
| D2 | Exit leaks | Resolve the 110+ RID leaks at shutdown or document them as harness-only. |
| D3 | Spike removal | Remove the single-frame spikes found in B5. |

### P4 — Content depth (designer + developer, optional)

These are not blockers. They improve quality after the release blockers close.

| # | Gap | What to do |
|---|---|---|
| E1 | Side-room reward value | Re-check in a human playtest (B3). |
| E2 | Event variety | 11 of 12 random events are still menu payouts in this build's lineage; verify the v2.3.0 event set and convert menu-only events to short playable beats or relabel them as rumors. |
| E3 | Mob archetypes | 27 of 30 mob types still share one generic chase/telegraph loop. Add distinct behavior and silhouettes for at least 8 archetypes. |
| E4 | Warden art | 8 wardens still reuse king/Rootheart sprites. Give each a unique silhouette. |
| E5 | Town variety | 7 towns still share one 6-stall ring template. Give each town a unique layout, props, NPC art and 1–2 local services. |
| E6 | Intro video | `intro.ogv` is 640×360; re-render at 720p/1080p with correct subtitles. |

Note: several of these (E2–E5) were raised in the first audit and may already be partly addressed in v2.3.0. Verify against the current source before doing work.

## 5. Scorecard (v2.3.0)

| Area | State | Short reason |
|---|---|---|
| Visuals | **Needs work** | Font and layout pass; art is derived, not painted; tile/prop reuse remains |
| Controls | **Pass (headless)** | Joystick tracks touch index; real thumb feel untested on device |
| Story | **Improved** | boss_lines, item_descriptions, tree_choice_ui and 10 memory fragments are now wired at runtime |
| Gameplay | **Needs work** | Boss lair plan shipped; first-boss fairness and event variety still need human proof |
| Mechanics | **Broad** | 5 hero stats, 18 signature items, 18 pets, lair interiors, cross-lair shortcuts |
| Mobs and bosses | **Mixed** | 30 mob types, 18 boss mechanisms; many share art and AI |
| Audio | **Unverified** | 19 OGG + 59 WAV (13 MB); not listened to |
| Technical / release | **Not ready** | Bundletool AAB, local screenshots, no device proof, exit leaks |

## 6. What I could not verify

- APK behavior on a real Android phone: frame rate, thermals, speaker mix, keyboard, notch/safe-area, thumb ergonomics.
- APK signing, install and launch on Android (I ran the source project, not the APK binary).
- Audio and music quality by ear.
- A human playthrough of all regions, endings, tower floors and 18 boss fights.
- Whether every visual asset is acceptable at phone scale (reviewed at 1600×900 desktop viewport only).
- Whether E2–E5 are already partly fixed in v2.3.0 (code reading only, no human playtest).

## 7. Next move

1. Lucas or Muse runs A1 on a phone and saves `audit/DEVICE-PROOF-v2.3.0.md`.
2. Artist starts A2/C1–C5 with pets, then 2 armor sets.
3. Developer runs A3, B1–B5 and D1–D3.
4. Audio reviewer runs A5.
5. Re-run the full test suite and the device sheet before any store submission. Do not weaken a test to pass a gate.