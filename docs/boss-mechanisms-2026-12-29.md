# Unique Boss Mechanisms — 2026-12-29

Lucas order: every boss unique like Curse of Aros Umbral/Nydrax/Mummy, research ≥100 top-down games, adopt most fun/hybrid original.

## Research
127 catalog entries across 4 files (overlaps between lists; >100 distinct titles):
- boss-research-a.md — 32 games. CoA Mummy found (key-awakened tomb boss, curse mitigation prep, treasure keys, roaming spirit, anti-safe-spot). Nydrax/Umbral not found in public search — not invented.
- boss-research-b.md — 31 games + 12-pattern synthesis.
- boss-research-c.md — 32 entries/34 titles + taxonomy + mobile fairness.
- boss-research-d.md — 32 games + per-king Jinn hybrids.
Sources: URLs in each file. No names/art/patterns copied; mechanisms paraphrased, hybrids original.

## Implemented (_bm_ module, game/scripts/main.gd)
Telegraph zones (0.6–1.55s) -> dodge (i-frames respected) -> punish stagger window every 3rd pattern. Arabic hint popup first encounter naming mechanism + weakness. Existing weaknesses/phases/adds unchanged.

| Boss | Unique mechanism |
|---|---|
| حارس الجسر | رنين السلاسل: alternating tolling lanes, one safe row |
| نسّاج الظلّ | انكماش الظلّ: shadow ring closing around hero, flee to brazier light |
| الغوّاص | حلقات المدّ: expanding tide rings, rotating gap |
| المارِد | سراب الحرارة: alternating heat lanes, shade/well safe |
| البنّاء | سندانات ساقطة: checkerboard falling anvils |
| كاتب العهد | سطور العقد: rotating ink cross lines |
| الملك السابع | مرسوم العرش: radial decree ring with gap + targeted blast |
| قلب الجذر | ممرات الجذور: root lanes crawling sequentially |
| الملك المتكبّر (tower 6) | شظايا المرآة: sequential mirror-shard bursts |
| قابض الرماد (tower 9) | دوّامة الرماد: vacuum pull + ember rain |
| حارس السديم | سقوط النجوم: sequential constellation starfall |
| أمير الملح | أشواك القشرة: alternating salt-spike grid |
| سيّدة القصب | موجة القصب: sweeping flood lanes with gap |
| حدّاد القمم | مطارق المسبك: intersecting hammer lines on hero row/column |
| كاتب الآبار | صدى الآبار: blasts where hero stood (keep moving) |
| حارس الشرفة | ريح الشرفة: wind push + falling shards |
| قاضي المدّ | حكم المدّ: contracting judgement rings |
| جذر البوار | قبضة الجذور: grasp at hero + predicted position |

Backup: backups/boss-mechanisms-20261229/
Tests: smoke run 1: all bm checks PASS except anvil zone-count (fixed, 7 zones) — failures=1 bm-only. Later full smoke runs under parallel-agent load timed out / unrelated failures (pause/hotbar/cast, Nil visible) from concurrent TYPHON/intro edits; main.gd --check-only parse PASS. Screenshot attempt timed out under parallel load/Xvfb; no picture sent.
Honest: patterns are overlay mechanics on existing boss AI; device boss-fun playtest still pending.
