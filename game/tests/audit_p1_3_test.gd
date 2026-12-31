extends SceneTree
## P1-3: events into play. First button starts an encounter/objective, never pays out.
## Rewards scale by region index; void/storm-tier items blocked in starter regions;
## remaining menu event is a rumor with a cut reward.
## Run: godot --headless --path game -s res://tests/audit_p1_3_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _init() -> void:
	_run.call_deferred()

func _complete_objective(main) -> void:
	# Drive the active objective to completion the way play would: kill, travel, wait in zone.
	for _step in range(40):
		if main.fr_event.is_empty():
			return
		var obj: Dictionary = main.fr_event.get("objective", {})
		if obj.is_empty():
			return
		match String(obj.get("kind", "")):
			"kill", "cache":
				var alive := false
				for m in main.fr_event.get("monsters", []):
					if m["alive"]:
						alive = true
						main._kill_monster(m)
				if not alive and String(obj.get("kind", "")) == "cache":
					main.progression.player_pos = obj["target"]
			"travel", "escort", "follow", "hazard":
				main.progression.player_pos = obj["target"]
				if obj.has("companion_pos"):
					obj["companion_pos"] = obj["target"]
			"zone":
				main.progression.player_pos = obj["target"]
				main._p13_event_tick(float(obj.get("duration", 10.0)) + 1.0)
		main._p13_event_tick(0.1)

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "p1-3 main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p1-3 boot ready")
	main.start_new_game()
	main.fr_event = {}
	main.progression.hero_hp = 9999

	# Reward table / scaling / tier gates (pure helpers).
	check(main._p13_scaled_seals(100, 0) < main._p13_scaled_seals(100, 3), "p1-3 reward scales region 0<3")
	check(main._p13_scaled_seals(100, 3) < main._p13_scaled_seals(100, 7), "p1-3 reward scales region 3<7")
	var starter_max := 0
	for evid in main.P13_REWARD_TABLE:
		starter_max = maxi(starter_max, main._p13_scaled_seals(int(main.P13_REWARD_TABLE[evid][0]), 0))
	# Starter mob income: crawler 1-3, dancer 3-6, blower 8-14 seals; ~30 kills/10min
	# at a generous mixed average is ~150 seals. No starter event may beat that.
	check(starter_max <= 150, "p1-3 starter event pays <=10min mob income (max %d)" % starter_max)
	check(main._p13_reward_item("gem_storm", 0) != "gem_storm", "p1-3 storm gem blocked in starter region")
	check(main._p13_reward_item("tome_void", 0) != "tome_void", "p1-3 void tome blocked in starter region")
	check(main._p13_reward_item("mat_void_thread", 1) != "mat_void_thread", "p1-3 void thread blocked in region 1")
	check(main._p13_reward_item("gem_storm", 6) == "gem_storm", "p1-3 storm gem allowed in late region")
	check(String(main.FR_EVENT_DEFS["secret_seller"]["name_ar"]).contains("إشاعة"), "p1-3 remaining menu event renamed rumor")
	check(int(main.P13_REWARD_TABLE["secret_seller"][0]) <= 40, "p1-3 rumor reward cut")

	# Every event: first button spawns monster / timed objective / zone, pays nothing.
	var kinds := {}
	for evid in main.FR_EVENT_DEFS:
		main.fr_event = {}
		main._vs_close_service()
		main.progression.ev_cooldowns.erase(evid)
		main.progression.player_pos = Vector2(1200, 500)
		check(main._fr_spawn_event(evid), "p1-3 event spawns " + evid)
		main.fr_event["region"] = "valley"
		main.fr_event["pos"] = main.progression.player_pos + Vector2(120, 0)
		main.progression.player_pos = main.fr_event["pos"]
		main._fr_open_event()
		check(main.service_open and main.service_buttons.size() >= 2, "p1-3 event choices " + evid)
		var dinars_before: int = main.progression.count("seal_fals")
		var flag_before: bool = bool(main.progression.ev_flags.get(String(main.P13_REWARD_TABLE[evid][3]), false))
		(main.service_buttons[0] as Button).pressed.emit()
		var obj: Dictionary = main.fr_event.get("objective", {}) if not main.fr_event.is_empty() else {}
		var kind := String(obj.get("kind", ""))
		kinds[kind] = true
		check(not main.fr_event.is_empty() and kind in ["kill", "travel", "zone", "escort", "follow", "hazard", "cache"],
			"p1-3 first button starts objective " + evid + " (" + kind + ")")
		check(kind == "kill" or kind == "cache" or float(obj.get("time_left", 0.0)) > 0.0 or kind == "zone",
			"p1-3 objective is monster/timer/zone " + evid)
		check(main.progression.count("seal_fals") <= dinars_before,
			"p1-3 no seals on first click " + evid)
		check(bool(main.progression.ev_flags.get(String(main.P13_REWARD_TABLE[evid][3]), false)) == flag_before,
			"p1-3 no completion flag on first click " + evid)
		# Reward only after the objective is actually played out.
		_complete_objective(main)
		check(main.fr_event.is_empty(), "p1-3 objective completes " + evid)
		check(main.progression.count("seal_fals") > dinars_before or evid == "secret_seller",
			"p1-3 reward after objective " + evid)
	check(kinds.size() >= 7, "p1-3 at least 7 encounter kinds (%d)" % kinds.size())

	print("AUDIT_P1_3 failures=", failures)
	quit(1 if failures > 0 else 0)
