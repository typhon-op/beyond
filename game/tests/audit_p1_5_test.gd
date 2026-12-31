extends SceneTree
## P1-5 combat feel: soft lock + tap target, real 3-hit combo (damage/reach/
## status + finisher), one active skill per weapon family on the heavy button,
## ground telegraph decals for melee wind-ups/AoE, distinct elemental
## projectile textures, hit-stop on crit and kill.
## Run: godot --headless --path game -s res://tests/audit_p1_5_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _init() -> void:
	_run.call_deferred()

func _tank(main, idx: int, pos: Vector2):
	var m = main.monsters[idx]
	m["alive"] = true
	m["hp"] = 100000
	m["max_hp"] = 100000
	m["shield"] = 0
	m["pos"] = pos
	m["spawn"] = pos
	m["state"] = "idle"
	m["stun"] = 0.0
	m["stagger"] = 0.0
	m["buildup"] = {"blunt": 0.0, "slashing": 0.0, "piercing": 0.0}
	return m

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "p1-5 main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p1-5 boot ready")
	main.start_new_game()
	main.force_hit = true
	main.rng.seed = 12345
	main.progression.hero_hp = 9999
	for m in main.monsters:
		m["alive"] = false
	check(main.has_method("_cf_acquire_lock"), "p1-5 soft-lock helper exists")
	if not main.has_method("_cf_acquire_lock"):
		print("AUDIT_P1_5 failures=", failures + 1)
		quit(1)
		return

	# --- soft lock: nearest enemy in cone, facing snaps, switch on death ---
	main.progression.player_pos = Vector2(1000, 450)
	main.hero_facing = Vector2.RIGHT
	var near_m = _tank(main, 0, Vector2(1060, 470))
	var far_m = _tank(main, 1, Vector2(1140, 450))
	var behind_m = _tank(main, 2, Vector2(940, 450))
	main._cf_clear_lock()
	var locked = main._cf_acquire_lock(220.0, 75.0)
	check(locked == near_m, "p1-5 soft lock picks nearest in cone")
	check(main.hero_facing.angle_to((near_m["pos"] - main.progression.player_pos).normalized()) < 0.01, "p1-5 soft lock snaps facing")
	near_m["alive"] = false
	main._cf_refresh_lock()
	check(main.cf_lock_ref == far_m, "p1-5 lock switches when target dies")
	check(main.cf_lock_ref != behind_m, "p1-5 lock ignores enemy behind")
	# tap-to-target: tapped enemy wins even outside the cone
	check(main._cf_tap_target(behind_m["pos"]), "p1-5 tap target selects tapped enemy")
	check(main.cf_lock_ref == behind_m, "p1-5 tap lock stored")
	check(main.hero_facing.x < -0.9, "p1-5 tap lock faces tapped enemy")
	# staff lock: cast aims at tapped/locked enemy
	main.progression.add_item("wpn_staff_ember", 1)
	main.progression.equipped_weapon = "wpn_staff_ember"
	main.progression.add_item("tome_ember", 5)
	main.progression.equipped_tome = "tome_ember"
	main.progression.player_pos = Vector2(1000, 450)
	_tank(main, 2, Vector2(900, 450))
	main._cf_tap_target(Vector2(900, 450))
	main.attack_timer = 0.0
	var proj_before: int = main.projectiles.size()
	check(main.try_attack(), "p1-5 staff cast fires")
	check(main.projectiles.size() == proj_before + 1, "p1-5 staff projectile spawned")
	var proj = main.projectiles[main.projectiles.size() - 1]
	check((proj["vel"] as Vector2).x < 0.0, "p1-5 staff projectile aims at locked enemy")
	check(String(proj.get("element", "")) == "ember", "p1-5 staff projectile element ember")

	# --- elemental projectile textures: distinct + exist ---
	var paths := {}
	for elem in ["ember", "frost", "lightning", "poison", "shadow", "void", "ash", "heat"]:
		var p: String = main._cf_element_texture(elem)
		paths[p] = elem
		check(ResourceLoader.exists(p), "p1-5 projectile texture exists " + elem)
	check(paths.size() >= 4, "p1-5 at least four distinct elemental projectile textures")
	check((proj["poly"] as Sprite2D).texture.resource_path == main._cf_element_texture("ember"), "p1-5 cast uses elemental texture")

	# --- real 3-hit combo: damage / reach / status differ, finisher ---
	var p1: Dictionary = main._cf_combo_profile(1)
	var p2: Dictionary = main._cf_combo_profile(2)
	var p3: Dictionary = main._cf_combo_profile(3)
	check(float(p1["dmg_mult"]) < float(p2["dmg_mult"]) and float(p2["dmg_mult"]) < float(p3["dmg_mult"]), "p1-5 combo damage rises 1<2<3")
	check(float(p1["reach_bonus"]) < float(p2["reach_bonus"]) and float(p2["reach_bonus"]) < float(p3["reach_bonus"]), "p1-5 combo reach rises 1<2<3")
	check(float(p1["buildup_mult"]) < float(p3["buildup_mult"]), "p1-5 combo status buildup rises")
	check(bool(p3.get("finisher", false)), "p1-5 hit 3 is finisher")
	main.progression.add_item("wpn_cold_sword", 1)
	main.progression.equipped_weapon = "wpn_cold_sword"
	main.progression.player_pos = Vector2(1000, 450)
	main.hero_facing = Vector2.RIGHT
	main._cf_clear_lock()
	var dummy = _tank(main, 0, Vector2(1040, 450))
	main.cf_combo_step = 0
	main.cf_combo_window = 0.0
	var dmg_seen: Array = []
	for step in range(3):
		var hp0: int = dummy["hp"]
		main.attack_timer = 0.0
		check(main.try_attack(), "p1-5 combo swing %d hits" % (step + 1))
		dmg_seen.append(hp0 - int(dummy["hp"]))
		check(main.cf_combo_step == step + 1, "p1-5 combo step %d tracked" % (step + 1))
	check(dmg_seen[2] > dmg_seen[0], "p1-5 finisher damage > hit 1 (%s)" % str(dmg_seen))
	check(float(dummy["stagger"]) > 0.0, "p1-5 finisher staggers")
	check(float(dummy["buildup"]["slashing"]) > 0.0, "p1-5 combo applies family status buildup")
	# reach: hit 3 reaches farther than hit 1
	var edge = _tank(main, 1, Vector2(1000 + 44 + 18 + 12, 450))
	dummy["alive"] = false
	main.cf_combo_step = 0
	main.cf_combo_window = 0.0
	main.attack_timer = 0.0
	var edge_hp: int = edge["hp"]
	main.try_attack()
	check(int(edge["hp"]) == edge_hp, "p1-5 hit 1 cannot reach edge target")
	main.cf_combo_step = 2
	main.cf_combo_window = 1.0
	main.attack_timer = 0.0
	main.try_attack()
	check(int(edge["hp"]) < edge_hp, "p1-5 finisher reach hits edge target")

	# --- family active skills on heavy button ---
	var families := {
		"blunt": "wpn_cold_hammer",
		"slashing": "wpn_cold_sword",
		"piercing": "wpn_ash_spear",
		"magic": "wpn_staff_ember",
	}
	for fam in families:
		main.progression.add_item(families[fam], 1)
		main.progression.equipped_weapon = families[fam]
		if fam == "magic":
			main.progression.add_item("tome_ember", 5)
			main.progression.equipped_tome = "tome_ember"
		main.progression.player_pos = Vector2(1000, 450)
		main.hero_facing = Vector2.RIGHT
		main._cf_clear_lock()
		var victim = _tank(main, 0, Vector2(1050, 450))
		if fam == "piercing":
			victim = _tank(main, 0, Vector2(1130, 450)) # line thrust range
		var hp0: int = victim["hp"]
		var pos0: Vector2 = main.progression.player_pos
		main.meter = 100.0
		main.heavy_windup = -1.0
		check(main.try_heavy(), "p1-5 %s skill fires on heavy button" % fam)
		main._release_heavy()
		check(main.cf_last_skill == fam, "p1-5 %s skill identified" % fam)
		check(int(victim["hp"]) < hp0, "p1-5 %s skill damages target" % fam)
		if fam == "slashing":
			check(main.progression.player_pos.x > pos0.x + 20.0, "p1-5 slashing skill lunges")
			check(float(victim["buildup"]["slashing"]) > 0.0, "p1-5 slashing skill applies bleed buildup")
		if fam == "blunt":
			check(float(victim["buildup"]["blunt"]) > 0.0 or float(victim["stun"]) > 0.0, "p1-5 blunt shockwave stun buildup")
		if fam == "piercing":
			check(float(victim["buildup"]["piercing"]) > 0.0 or int(victim["poison_stacks"]) > 0, "p1-5 piercing thrust poison buildup")

	# --- ground telegraph decal for melee wind-up ---
	main.progression.player_pos = Vector2(1000, 450)
	var tele_m = _tank(main, 0, Vector2(1040, 450))
	tele_m["state"] = "telegraph"
	tele_m["timer"] = 0.5
	main._cf_tick(0.016)
	check(main._cf_has_telegraph(tele_m), "p1-5 melee wind-up ground telegraph appears")
	if main._cf_has_telegraph(tele_m):
		var decal = main.cf_telegraphs[(tele_m["poly"] as Node).get_instance_id()]
		check(is_instance_valid(decal) and (decal as Polygon2D).visible, "p1-5 telegraph decal visible")
		check((decal as Polygon2D).position.distance_to(tele_m["pos"]) < 8.0, "p1-5 telegraph decal at monster feet")
	tele_m["state"] = "chase"
	main._cf_tick(0.016)
	check(not main._cf_has_telegraph(tele_m), "p1-5 telegraph clears after wind-up")

	# --- hit-stop on crit and kill ---
	Engine.time_scale = 1.0
	main.idea_slow_until = 0
	main._cf_hitstop(true, false)
	check(Engine.time_scale < 1.0 and main.idea_slow_until > Time.get_ticks_msec(), "p1-5 crit hit-stop")
	Engine.time_scale = 1.0
	main.idea_slow_until = 0
	main._cf_hitstop(false, true)
	check(Engine.time_scale < 1.0 and main.idea_slow_until > Time.get_ticks_msec(), "p1-5 kill hit-stop")
	Engine.time_scale = 1.0
	main.idea_slow_until = 0

	print("AUDIT_P1_5 failures=", failures)
	quit(1 if failures > 0 else 0)
