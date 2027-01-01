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
	for i in 30: await process_frame
	# quench breaks RA boss shield (nassaj/ghawwas), not only Bridge Keeper
	for key in ["nassaj", "ghawwas"]:
		var b: Dictionary = main.ra_bosses[key]
		b["alive"] = true; b["shield"] = 80; b["stagger"] = 0.0
		main.ra_boss_active = key
		main.progression.player_pos = b["pos"] + Vector2(100, 0)
		main.heat_marks = 2
		main._release_heavy()
		check(int(b["shield"]) == 0 and float(b["stagger"]) >= 1.8, "B02 quench breaks shield " + key)
		b["alive"] = false
	main.ra_boss_active = ""
	# nassaj delayed thread snare exists as a state with >=1s warning
	check(main.has_method("_b02_nassaj_snare"), "B02 nassaj delayed snare attack exists")
	# ghawwas dive target is locked at telegraph start (dodgeable, not homing)
	var g: Dictionary = main.ra_bosses["ghawwas"]
	g["alive"] = true; g["state"] = "tele_dive"; g["timer"] = 0.01; g["stagger"] = 0.0
	g["dive_target"] = main.progression.player_pos + Vector2(300, 0)
	var hero_before: Vector2 = main.progression.player_pos
	main.ra_boss_active = "ghawwas"
	main._ra_boss_update("ghawwas", 0.05)
	check((g["pos"] as Vector2).distance_to(hero_before) > 150.0, "B02 ghawwas dive lands at locked target, hero can dodge")
	# marid mirage + seventh decree delayed states resolve with punish opening
	var mb: Dictionary = main.rb_bosses["marid"]
	mb["alive"] = true; mb["state"] = "tele_mirage"; mb["timer"] = 0.01; mb["stagger"] = 0.0
	mb["mirage_pos"] = main.progression.player_pos + Vector2(400, 0)
	main._rb_boss_update("marid", 0.05)
	check(String(mb["state"]) == "recover" and float(mb["timer"]) >= 1.2, "B02 marid mirage delayed + opening")
	var sb: Dictionary = main.rc_bosses["seventh"]
	sb["alive"] = true; sb["state"] = "tele_decree"; sb["timer"] = 0.01; sb["stagger"] = 0.0
	sb["decree_pos"] = main.progression.player_pos + Vector2(400, 0)
	main._rc_boss_update("seventh", 0.05)
	check(String(sb["state"]) == "recover" and float(sb["timer"]) >= 1.3, "B02 seventh decree delayed + opening")
	print("AUDIT_B02 failures=", failures); quit(1 if failures else 0)
