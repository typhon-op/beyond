# Gameplay baseline (master plan Phase 0)
Branch: arabian-jinn-slice only. Godot 4.8.
- P02 date test fixed: audit_p2_7 failures=0 (was 3).
- Smoke before H02: failures=1 (mo slim status card). Overlap test added, initially 2 fails.
- H02: slim card 542x134 alpha .75, hp/meter/inv separated, seal pips under portrait. Overlap failures=0.
- K01/K02: attack/heavy buffer 0.15s, slowmo deepest/latest, clear pause/death. audit_buffer failures=0.
- Screenshot tool tools/screenshot.gd; hub shot inspected team-only (/tmp/hub.png): name/goal banners stack under card, resource row spills below card — H03 next.
- Exit leaks: ~12.5k CanvasItem RIDs, 110 resources at exit in headless tests (P05 open, likely test teardown not freeing main).
- Phone needed: readability, feel, FPS, audio.
