extends SceneTree
## P1-6 balance simulator: XP curve vs balance-sim.md table, mage HP/accuracy,
## save migration re-levelling. Run:
## godot --headless --path game -s res://tests/balance_sim_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _hero(melee_xp: int, magic_xp: int) -> ProgressionData:
	var p := ProgressionData.new()
	p.skill_xp["melee"] = melee_xp
	p.skill_xp["magic"] = magic_xp
	return p

func _init() -> void:
	# --- XP curve = balance-sim.md base table, no hidden multiplier ---
	check(ProgressionData.xp_to_next(1) == 40 and ProgressionData.xp_to_next(2) == 80, "xp_to_next early unchanged")
	check(ProgressionData.xp_total_for_level(20) == 17290, "xp total Lv20 = 17290 (got %d)" % ProgressionData.xp_total_for_level(20))
	check(ProgressionData.xp_total_for_level(30) == 53940, "xp total Lv30 = 53940 (got %d)" % ProgressionData.xp_total_for_level(30))
	check(ProgressionData.xp_total_for_level(60) == 395890, "xp total Lv60 = 395890 (got %d)" % ProgressionData.xp_total_for_level(60))
	check(ProgressionData.xp_to_next(59) == 18890, "xp_to_next(59) = 18890, no x1.12 (got %d)" % ProgressionData.xp_to_next(59))

	# --- Time-to-level simulator (region-appropriate XP/kill tiers) ---
	# Representative XP/kill incl. _rc_xp_mult, from MONSTER_TYPES bands:
	# valley ~25, forest ~120, marsh/desert ~300-600, heights ~1000, ruins/throne ~1400, waste ~1800.
	var tiers := [[1, 25.0], [10, 120.0], [20, 300.0], [30, 600.0], [40, 1000.0], [50, 1400.0], [59, 1800.0]]
	var total_kills := 0.0
	var worst_kpl := 0.0
	for lvl in range(1, 60):
		var xpk := 1800.0
		for i in range(tiers.size() - 1):
			if lvl >= int(tiers[i][0]) and lvl <= int(tiers[i + 1][0]):
				var f := float(lvl - int(tiers[i][0])) / float(int(tiers[i + 1][0]) - int(tiers[i][0]))
				xpk = lerpf(float(tiers[i][1]), float(tiers[i + 1][1]), f)
				break
		var kpl := float(ProgressionData.xp_to_next(lvl)) / xpk
		total_kills += kpl
		worst_kpl = maxf(worst_kpl, kpl)
	print("SIM kills_to_60=%.0f worst_kills_per_level=%.1f" % [total_kills, worst_kpl])
	check(worst_kpl <= 15.0, "kills/level at region level <= 15 (got %.1f)" % worst_kpl)
	# Session pace: 2.5 min/kill all-in (travel, loot, craft, quests, deaths).
	# Pure grind is far faster; the 18-28h gate is total-play pacing.
	var hours := total_kills * 2.5 / 60.0
	print("SIM session_hours_to_60=%.1f (2.5 min/kill all-in)" % hours)
	check(hours >= 18.0 and hours <= 28.0, "Lv60 in 18-28h session pace (got %.1f)" % hours)
	# F4 gathering grind: best node per gathering skill = 15-25 nodes/level
	# at Lv59, read from the real NODE_TYPES data (was ~105 at 180xp/node).
	var state_data: GDScript = load("res://scripts/systems/state_data.gd")
	var best_node_xp := {}
	for type_id in state_data.NODE_TYPES:
		var nd: Dictionary = state_data.NODE_TYPES[type_id]
		var sk := String(nd["skill"])
		best_node_xp[sk] = maxi(int(best_node_xp.get(sk, 0)), int(nd["xp"]))
	for sk in ["mining", "woodcutting", "carving"]:
		var npl := float(ProgressionData.xp_to_next(59)) / float(best_node_xp.get(sk, 1))
		print("SIM gathering_nodes_per_level_Lv59 %s=%.1f at %dxp/node" % [sk, npl, int(best_node_xp.get(sk, 0))])
		check(npl >= 15.0 and npl <= 25.0, "F4 %s nodes/level Lv59 in 15-25 (got %.1f)" % [sk, npl])

	# --- HP: highest combat skill, no double-dip ---
	var cap := ProgressionData.xp_total_for_level(60)
	check(_hero(0, 0).max_hp() == 100, "fresh hero HP 100")
	check(_hero(cap, 0).max_hp() == 395, "melee-only 60 HP 395 (got %d)" % _hero(cap, 0).max_hp())
	check(_hero(0, cap).max_hp() >= 250, "magic-only 60 HP >= 250 (got %d)" % _hero(0, cap).max_hp())
	check(_hero(0, cap).max_hp() == 395, "magic-only 60 HP 395 parity")
	check(_hero(cap, cap).max_hp() == 395, "hybrid 60/60 HP 395, no double-dip")

	# --- Accuracy: per-skill, melee default unchanged ---
	check(_hero(0, 0).accuracy() == 10, "fresh accuracy 10")
	check(_hero(cap, 0).accuracy() == 69, "melee 60 accuracy 69")
	check(_hero(0, cap).accuracy("magic") == 69, "magic 60 accuracy(magic) 69 (got %d)" % _hero(0, cap).accuracy("magic"))
	check(_hero(0, cap).accuracy() == 10, "magic levels do not buff melee accuracy")
	check(_hero(cap, 0).accuracy("magic") == 10, "melee levels do not buff magic accuracy")

	# --- Save migration: raw skill_xp re-levels up, never down, no break ---
	# Old curve cumulative: Lv25=~37085? use exact old totals from audit: Lv30 old = 85972.
	var migrated := ProgressionData.new()
	migrated.from_dict({"skill_xp": {"melee": 85972, "magic": 0}, "hero_hp": 245})
	check(migrated.skill_level("melee") == 35, "old Lv30 save (85972 xp) migrates to Lv35 (got %d)" % migrated.skill_level("melee"))
	var capped := ProgressionData.new()
	capped.from_dict({"skill_xp": {"melee": 478690, "magic": 0}, "hero_hp": 300})
	check(capped.skill_level("melee") == 60, "old Lv40 save migrates to cap 60 (got %d)" % capped.skill_level("melee"))
	# Mage who was at full old HP (100, melee 1) loads at full new HP, not 100/395.
	var mage := ProgressionData.new()
	mage.from_dict({"skill_xp": {"melee": 0, "magic": cap}, "hero_hp": 100})
	check(mage.hero_hp == mage.max_hp() and mage.max_hp() == 395, "full-HP mage migrates to full new HP (got %d/%d)" % [mage.hero_hp, mage.max_hp()])
	# Hurt hero stays hurt (no free heal beyond old-full rule).
	var hurt := ProgressionData.new()
	hurt.from_dict({"skill_xp": {"melee": 0, "magic": cap}, "hero_hp": 40})
	check(hurt.hero_hp == 40, "hurt mage keeps 40 HP on migration (got %d)" % hurt.hero_hp)

	print("BALANCE_SIM failures=", failures)
	quit(1 if failures > 0 else 0)
