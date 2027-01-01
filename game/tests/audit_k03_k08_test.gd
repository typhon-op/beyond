extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main = load("res://main.tscn").instantiate(); root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 60: await process_frame
	# K03 minimum warning + true footprint
	var m = main.monsters[0]; m["alive"] = true; m["cooldown"] = 0.0
	main._p23_try_telegraph(m, 0.2)
	check(float(m["timer"]) >= 0.5, "K03 warning floored at 0.5s")
	check(main._k03_hit_radius("wahsh_altin") == 110.0 and main._k03_hit_radius("crawler") == 52.0, "K03 footprint radii match hit ranges")
	# K04 every monster has a role with an answer; region groups mix >=3 roles
	var roles := {}
	for tid in main.MONSTER_TYPES:
		var r: String = main._k04_role({"type": tid})
		roles[r] = true
		check(main.K04_ROLE_ANSWER.has(r), "K04 answer for " + tid)
	check(roles.size() >= 6, "K04 role variety")
	var groups := [["crawler", "dancer", "blower"], ["ayn_alzill", "nasij_saghir", "difdaa_alatma", "haris_alsitar"], ["sand_crawler", "heat_blower", "bone_camel", "foundry_guard"], ["shahid_alhibr", "kalb_alahd", "thuban_albarq", "haris_alarchive"]]
	for g in groups:
		var seen := {}
		for tid in g: seen[main._k04_role({"type": tid})] = true
		check(seen.size() >= 3, "K04 region mixes 3+ roles")
	# K06 blunt chips shield
	main.progression.equipped_weapon = "wpn_cold_hammer"
	m["shield"] = 100; m["hp"] = 9999; m["alive"] = true; main.force_hit = true; main.cf_combo_step = 3
	main._strike_monster(m, 1.0, false)
	check(int(m["shield"]) < 100, "K06 blunt chips shield")
	# K08 feedback + off switches
	main.settings["screen_shake"] = true; main.fr_shake_timer = 0.0
	main._k08_feedback("kill")
	check(main.fr_shake_timer > 0.0, "K08 shake on kill")
	main.settings["screen_shake"] = false; main.fr_shake_timer = 0.0
	main._k08_feedback("kill")
	check(main.fr_shake_timer == 0.0, "K08 shake off switch honoured")
	main.settings["screen_shake"] = true
	print("AUDIT_K03_K08 failures=", failures); quit(1 if failures else 0)
