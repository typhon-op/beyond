extends SceneTree
## W02 regions valley standard + W04 events one-at-a-time / rare beast.
var failures := 0
func _check(ok: bool, what: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + what)
	if not ok: failures += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	await process_frame
	main.set_process(false); main.set_physics_process(false)
	_check(main.W02_REGIONS.size() == 5, "5 W02 regions")
	for r in main.W02_REGIONS:
		var id := String(r["id"])
		var lm := false
		for pr in main.prop_sprites:
			if bool(pr.get("landmark", false)) and (pr["pos"] as Vector2).distance_to(r["landmark"]) < 120.0: lm = true
		_check(lm, id + " landmark")
		var elite := {}
		for m in main.monsters:
			if bool(m.get("elite", false)) and (m["pos"] as Vector2).distance_to(r["elite_pos"]) < 10.0: elite = m
		_check(not elite.is_empty(), id + " elite")
		_check(r["lore"].size() == 3, id + " 3 lore")
		for i in range(3):
			main.progression.player_pos = r["lore"][i][0]
			_check(main._v02_interact() == "w02_lore_%s_%d" % [id, i], id + " lore %d" % i)
		main.progression.player_pos = r["cave"]
		var before: int = main.progression.count(String(r["loot"]))
		_check(main._v02_interact() == "w02_cave_" + id and main.progression.count(String(r["loot"])) == before + 2, id + " cave loot")
		_check(main._v02_interact() == "", id + " cave once")
		main.progression.player_pos = r["near"]
		_check(main._v02_interact() == "" and "مغلق" in main._v02_prompt(), id + " shortcut locked near")
		main.progression.player_pos = r["far"]
		_check(main._v02_interact() == "w02_shortcut_opened_" + id, id + " shortcut opened far")
		_check(main._v02_interact() == "w02_shortcut_near_" + id, id + " shortcut far->near")
	# mechanics
	main.progression.player_pos = Vector2(1000, -450)
	_check(main._v02_interact() == "w02_forest_light" and main.lantern_on, "forest light")
	main.progression.player_pos = Vector2(900, 1350)
	_check(main._v02_interact() == "w02_marsh_boat" and main.progression.player_pos.x > 1500.0, "marsh boat east")
	main.rb_thirst = 80.0; main.progression.hero_hp = 50
	main.progression.player_pos = Vector2(-620, 980)
	_check(main._v02_interact() == "w02_desert_well" and main.rb_thirst == 0.0 and main.progression.hero_hp == 75, "desert well")
	main.progression.player_pos = Vector2(1650, -1350)
	_check(main._v02_interact() == "w02_heights_wind" and main.progression.player_pos.y < -1700.0, "heights wind up")
	main.progression.player_pos = Vector2(-1800, 320)
	_check(main._v02_interact() == "w02_ruins_puzzle", "ruins puzzle 1")
	main._v02_interact()
	var ink: int = main.progression.count("mat_tide_ink")
	_check(main._v02_interact() == "w02_ruins_puzzle" and main.progression.count("mat_tide_ink") == ink + 2, "ruins puzzle solved")
	# W04: rare beast exists, ambush/traveller exist, never more than one
	_check(main.FR_EVENT_DEFS.has("rare_beast") and main.FR_EVENT_DEFS.has("whisper_ambush") and main.FR_EVENT_DEFS.has("wounded_traveler"), "W04 event types")
	_check(main.P13_REWARD_TABLE.has("rare_beast"), "rare beast reward row")
	main.fr_event = {}
	_check(main._fr_spawn_event("rare_beast"), "rare beast spawns")
	_check(not main._fr_spawn_event("whisper_ambush"), "one event at a time")
	_check(String(main.fr_event.get("id", "")) == "rare_beast", "active event unchanged")
	main._fr_end_event(false)
	_check(main.fr_event.is_empty(), "event ends clean")
	print("AUDIT_W02_W04 failures=%d" % failures)
	quit(1 if failures else 0)
