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
	# 3 named people, sprites+labels built
	check(main.V03_PEOPLE.size() == 3, "V03 three valley people")
	check(main.v03_sprites.size() == 3, "V03 sprites built")
	var names := {}
	for p in main.V03_PEOPLE:
		names[String(p["name_ar"])] = true
		check(String(p["before"][0]) != String(p["after"][0]), "V03 %s lines change after boss" % p["id"])
		# daily places: work/social/home all distinct, inside valley, outside boss arena
		var pts: Array = [p["work"], p["social"], p["home"]]
		check(pts[0] != pts[1] and pts[1] != pts[2] and pts[0] != pts[2], "V03 %s 3 distinct daily places" % p["id"])
		for pt in pts:
			check(pt.x > 800.0 and pt.x < 1970.0 and not Rect2(1970, 180, 560, 540).has_point(pt), "V03 %s place in valley, outside arena" % p["id"])
	check(names.size() == 3, "V03 distinct names")
	# schedule follows day_time phases and moves sprites
	for spec in [[10.0, "work"], [17.6, "social"], [22.0, "home"], [3.0, "home"]]:
		main.progression.day_time = spec[0]
		check(main._v03_phase() == spec[1], "V03 phase %s at %.1f" % [spec[1], spec[0]])
		main._v03_update_schedules()
		for p in main.V03_PEOPLE:
			var want: Vector2 = p[spec[1]]
			check(main._v03_pos(String(p["id"])) == want, "V03 %s at %s place" % [p["id"], spec[1]])
			var spr_pos: Vector2 = (main.v03_sprites[String(p["id"])]["spr"] as Sprite2D).position
			check(spr_pos == want - Vector2(32, 96), "V03 %s sprite moved to %s" % [p["id"], spec[1]])
	# prompt + interact before boss
	main.progression.day_time = 10.0
	main._v03_update_schedules()
	main.progression.player_pos = main._v03_pos("wahaj")
	check("وَهَج" in main._v02_prompt(), "V03 prompt names wahaj")
	var before_line: String = main._v03_line("wahaj")
	check(main._v02_interact() == "v03:wahaj", "V03 interact opens wahaj")
	check(main.service_open and "وَهَج" in main.service_title.text, "V03 service panel wahaj")
	check(before_line.replace("{hero}", main.progression.hero_name) in main.service_body.text, "V03 before-boss line shown")
	main._vs_close_service()
	# lines change after Bridge Keeper falls, for all three
	main.progression.defeated_bosses.append("boss_bridge_keeper")
	for p in main.V03_PEOPLE:
		var id := String(p["id"])
		check(main._v03_line(id) in p["after"], "V03 %s after-boss line" % id)
		main.progression.player_pos = main._v03_pos(id)
		check(main._v02_interact() == "v03:" + id, "V03 interact %s after boss" % id)
		check(String(p["after"][0]).replace("{hero}", main.progression.hero_name) in main.service_body.text or String(p["after"][1]) in main.service_body.text, "V03 %s after line in panel" % id)
		main._vs_close_service()
	# far away: no prompt shadow
	main.progression.player_pos = Vector2(400, 450)
	check(main._v03_nearest(main.progression.player_pos) == "", "V03 no one near hub spawn")
	print("AUDIT_V03 failures=", failures); quit(1 if failures else 0)
