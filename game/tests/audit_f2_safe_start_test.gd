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
	var spots := {"start": Vector2(400, 680)}
	for id in main._mx_all_shrines():
		spots[id] = main._mx_all_shrines()[id]["pos"] + Vector2(60, 30)
	for id in spots:
		main.progression.player_pos = spots[id]
		main.progression.hero_hp = main.progression.max_hp()
		main.hero_dead = false
		var hp0: int = main.progression.hero_hp
		# 30 simulated seconds: every monster AI tick at 1s steps
		for s in 30:
			for m in main.monsters:
				if m["alive"] and m["pos"].distance_to(spots[id]) < 1100.0:
					main._update_monster(m, 1.0)
		check(main.progression.hero_hp == hp0, "F2 idle 30s no health loss at " + String(id))
	# poison carry-over cleared on fresh start
	main.ra_hero_poison = 5.0
	main.start_new_game()
	check(main.ra_hero_poison == 0.0, "F2 poison cleared on new game")
	print("AUDIT_F2 failures=", failures); quit(1 if failures else 0)
