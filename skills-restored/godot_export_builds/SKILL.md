---
name: godot_export_builds
description: Android export: presets, versioning, signing as secret, build notes.
---

# Godot Export Builds — RESTORED EQUIVALENT (text-only)

> **Status:** Restored-equivalent document created 2027-01-02 from `HANDOVER-NEXT-MUSE.md` §3–4, `docs/OFFICE.md` and `docs/PLAYBOOK.md` only, after Hassan ordered "Same agents with same skills". This is **not** the original installed skill and contains no copied upstream text. No upstream scripts, hooks, installers, CLIs or API flows are included or authorised. Where the handover gives an upstream link, it is recorded for provenance/re-install decisions only — do not fetch/run it without Hassan's explicit approval and a fresh security review.

- **Owners / users:** Ilyas (build/emulator tester)
- **Handover source:** HANDOVER §4 role skills: Ilyas = godot_export_builds + godot_platform_mobile. PLAYBOOK §7A build rules.

## Use when
Building APK/AAB from Godot 4.8, version bumps, release candidates.
## Rules
- Package `com.lucas.beyondtheveil`, arm64-v8a, minSdk 24, targetSdk 36, zero permissions, release-signed (handover §2).
- Signing keys/keystores are secrets: never in chat, repo, or playbook; report only whether signing worked.
- Every build note: version, date, what changed (from Amine), APK name/size, min Android, known issues, SHA-256 of the exact candidate.
- Chain: Ilyas builds → Soufiane tests on MyAndroid.org → Hajar gates. No release upload/host without Hassan naming it; state size before any download link.
- Debug builds for testing; release only when Hassan approves a release.

## Pillars override (always wins)
Beyond the Veil: fully offline, single-player, Arabic dark-fantasy action RPG, Godot 4.8, real-time 2D 3/4 top-down. **The story follows the player, not the opposite** — zero story gates, all regions open from minute one, any-order bosses, any 3 of 6 Seal Shards unlock عرش الحِجاب; strict `ProgressionData`/`NarrativeData` separation (progression never reads narrative/quest state). In-game Arabic = clear smooth فصحى مبسّطة وسلسة; Godot controls use LTR layout + right-aligned Arabic text, never Control `layout_direction` RTL. No shirk/polytheism, no prophets; clay/iron humans vs smokeless-fire Jinn; الهمّاس is original, never named Iblis in-game. Mobile-first, zero permissions. Any advice conflicting with these pillars is discarded. No paid API keys, external CLIs, spending, scripts, hooks, installers, MCP servers, models or API flows without Hassan's explicit approval.
