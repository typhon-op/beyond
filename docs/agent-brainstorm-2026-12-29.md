# Agent Brainstorm — visuals/sound/gameplay/UI/controls (2026-12-29)
120 ideas: 24 per division (lean-core representatives + reserve pool), scored vs pillars (story follows player, zero gates, premium/99%, offline, Arabic RTL) + Wyatt Cheng lenses.
Top per division: Visuals region grade/dynamic lights/hit-stop/fog/slash trails; Sound shard-built theme/adaptive music/boss weakness cues/landmarks/perfect dodge; Gameplay input buffer+hit-stop, weakness tell, pity+reward choice, emotion-first bosses, rotating bonus; UI dynamic HUD fade/cooldown sweep/collapsible minimap/swipe hotbar/RTL flow; Controls floating stick, input buffering, front-loaded i-frames, hold attack, instant feedback.
## Implemented locally (_idea_ module in main.gd)
- Visuals: per-region color grade overlay, seal-shard ember motes orbiting hero (grow per shard), footstep dust pool, crit/kill hit-stop.
- Sound: combo pitch-ladder milestone cue, perfect-dodge ring cue, pity coin cue.
- Gameplay: combo counter+meter, Ashen Luck pity (25 kills -> +25 dinars floater), rotating regional bonus (deterministic hourly offline cycle, advantage never gate), perfect dodge slow-mo+meter.
- UI: low-HP vignette pulse (<25%), 6 seal-shard pips (gold held, glow at 3+), combo label, dodge cooldown dim + ready flash, bonus-region label.
- Controls: dodge input buffering 180ms, dodge toward joystick direction, front-loaded i-frames already + perfect-dodge reward.
Deferred (need art/assets/device): dynamic point lights, fog layers, adaptive music stems, shard-built theme, swipe hotbar, floating-stick default change.
## Verification
Smoke failures=0 incl. 7 new _idea_ checks. Screenshot cycle shots-idea/ 7 shots; hub inspected: bonus label + pips repositioned after overlap found, re-verified. Pre-existing: status weapon-line slight overlap, red bar fragment right edge.
## Hajar gate note
PASS local candidate increment; FAIL true final release (unchanged): no device proof, balance/perf unplaytested on phone, premium art gaps. No upload/browser per Lucas boundary.
