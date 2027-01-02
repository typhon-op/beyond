# Beyond Reference-Improve Cycle

Branch: `reference-improve-cycle` (base `arabian-jinn-slice` 00d9e78a, read-only; never touch it or main)
Hassan final authority. Keep Beyond genre/pillars/cultural rules/save compat/offline. Reference = quality bar only, NO copied assets/code/art/audio/text. No APK upload until Hassan names host/order. Ask before buys/deletes.

## Roles (Hassan confirmed 2027-01-02)
- ChatGPT = project leader: audit every aspect, priorities/roadmap, design, review Muse+Gemini each round, decide next slice. Leader task 5335A15D, plan first before major implementation.
- Gemini = art creator with Nano Banana: sprites, 8-dir, animation frames, class/pet/map/UI art.
- Muse = implementer/coordinator on this branch only.
- Art team + Hajar gate PASS/FAIL before any art integration; tests gate before push.

## Offhand tasks (all open, unwoken at last check — neither agent wakes on its own)
Gemini: D83D4059 audit+sprites, 0A172D1D classes, 5A68CC0B animations, 0E83AF84 every aspect, 268BAB7A structure, F469A301 role.
ChatGPT: 5F30CA12 design, D0CEBA1F classes, 44E4BE7F animations, CCA8BE82 every aspect, 5335A15D LEADER plan, 76ACAE32 roles+slice proposal.
Links: https://offhandapp.com/account/tasks#task=<uuid> (ids above; full uuids in Muse report).

## Muse audit findings
Reference: Capacitor/WebView monetised idle game, ~14 class archetypes with full FX sheets, 52 skin sets, biome music matrix (34 tracks, no SFX), codex/expeditions/patrons/evo meta, 9 locales. Beyond comparable scale, stronger action/SFX/bosses/Arabic identity; gaps: music variants per biome/boss, per-class presentation, meta/codex layer, localisation completeness, icon/sheet discipline. Do NOT copy idle/gacha/monetisation/online/seasonal folklore.

Beyond systems: 3 weapon-derived classes (warrior/mage/archer), class derived not saved (save-safe to remap), 38 weapons in 5 families collapsed to melee for blunt/slashing/piercing, 18 pets with loyalty/bonus data, movement analog but sprites 4-dir, minimap whole-world coarse.
Animation: no AnimatedSprite2D/AnimationPlayer, manual texture swaps; hero 16 poses x4 dirs, pets 0-dir, mounts move frames unwired, class skill/mage/archer presentation gaps, global-clock mob sync, hard-cut UI panels, good telegraph/hit-stop core.

## Muse slice proposal (awaiting leader approval)
1. +3 original classes = 6: duelist (slashing/agility/bleed), seal_scribe (piercing/fortune/mark), anvil_warden (blunt+heavy armor/vitality/tank); skills 5/15/30 reusing mechanics, pet synergy (-1s class-skill cooldown), per-skill cooldowns, VFX ring, named popup, triple_shot hits 3.
2. 8-dir plumbing with cardinal fallback (zero regression), hero hysteresis, distance-based walk, per-entity phase, pet flip/velocity frames, mount move wiring, NPC idle direction fix, class presentation poses, UI fade/slide + smoothed bars.
3. Gemini art: hero diagonals 16 poses x4 = 64 PNGs 128x192 sole y176, then missing poses/class sets, pets phased, 27 missing mob attack frames. Art/Hajar gate per batch.
Tests: audit_classes8, audit_anim8, update 4dir/a03/archer/loot-pets/stats/balance, save-compat.

## Status
Setup/audit done. Major implementation paused until ChatGPT leader plan arrives (Hassan order). Cycle stays open via Offhand hook (wakes Muse on handed done/blocked).
