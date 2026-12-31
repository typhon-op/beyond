#!/usr/bin/env bash
# P0 stability runner: sequential suites, one PASS/FAIL line each.
set -u
cd "$(dirname "$0")/.." || exit 2
GODOT="${GODOT:-$HOME/workspace/tools/godot-4.8/Godot_v4.8-stable_linux.x86_64}"
cp -f game/data/quests.json quests.json 2>/dev/null || true
cp -f game/data/narrative_data.json narrative_data.json 2>/dev/null || true
fail=0
suites="${@:-smoke_test world_invariant_test audit_font_test audit_touch_test audit_layout_test audit_inventory_test audit_narrative_test audit_p2_6_test balance_sim_test audit_boss_kill_test p0_5_fresh_bot_test audit_qst_runtime_test audit_stats_test audit_save_v11_test audit_lair_test audit_loot_pets_test audit_lair_interior_test audit_art_v23_test audit_fix_remaining_test audit_v24_test audit_jinn_world_test}"
for t in $suites; do
  [ -f "game/tests/$t.gd" ] || { echo "SKIP $t (missing)"; continue; }
  log="$(mktemp)"; timeout 600 "$GODOT" --headless --path game -s "res://tests/$t.gd" >"$log" 2>&1; rc=$?
  passes=$(grep -c '^PASS' "$log" || true); fails=$(grep -c '^FAIL' "$log" || true)
  if [ "$rc" -eq 0 ] && [ "$fails" -eq 0 ]; then echo "PASS $t ($passes checks)"; else echo "FAIL $t rc=$rc passes=$passes fails=$fails"; tail -n 30 "$log"; fail=1; fi
  rm -f "$log"
done
exit $fail
