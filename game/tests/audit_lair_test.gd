extends SceneTree

var failures := 0
func check(cond: bool, name: String) -> void:
	if cond: print("PASS: ", name)
	else: failures += 1; printerr("FAIL: ", name)
func _init() -> void: _run.call_deferred()
func _boot():
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	main.game_started = true
	main.title_panel.visible = false
	return main

func _run() -> void:
	var main = await _boot()
	check(main.BOSS_LAIR.size() == 18, "lair 18 bosses")
	var levels: Array = []
	for k in main.BOSS_LAIR: levels.append(int(main.BOSS_LAIR[k]["level"]))
	check(levels.min() == 3 and levels.max() == 60, "lair level ladder 3..60")
	for k in main.BOSS_LAIR:
		var d: Dictionary = main.BOSS_LAIR[k]
		check(String(d["signature"]) != "" and String(d["heart"]) != "" and String(d["pet"]) != "", "lair signature/heart/pet " + k)
		check(not main._lair_lore(k).is_empty(), "lair lore packet " + k)
	main.progression.player_pos = main.BOSS_LAIR["nassaj"]["arena"].get_center()
	main._lair_tick(0.016)
	check(not main.BOSS_LAIR["nassaj"]["arena"].has_point(main.progression.player_pos), "lair locked arena walk-in blocked")
	check(main._lair_try_door("nassaj") == "lair_locked_nassaj", "lair locked without key")
	main._vs_close_service()
	main.progression.add_item("key_lair_forest", 1)
	check(main._lair_try_door("nassaj") == "lair_open_nassaj", "lair key opens")
	check(main.progression.count("key_lair_forest") == 0 and "nassaj" in main.progression.lair_opened, "lair key spent once, opened recorded")
	main._lair_exit()
	check(main._lair_try_door("nassaj") == "lair_enter_nassaj", "lair re-entry free")
	main._lair_exit()
	check(main._lair_door_text("ghawwas").contains("خطر"), "lair red warning 8+ below")
	check(main._lair_journal_lines().size() == 19, "lair journal rank list")

	print("DONE failures=", failures)
	quit(1 if failures > 0 else 0)
