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
	main.progression.add_item("key_lair_marsh", 1)
	main._lair_try_door("ghawwas")
	check(not main.lair_session.is_empty() and int(main.lair_session["wave"]) == 1, "interior wave 1 themed mobs")
	for m in main.lair_session["monsters"]:
		check(String(m["type"]) in main.BOSS_LAIR["ghawwas"]["mobs"], "interior mob from lair table")
	check(main._lair_interact("lair_mural") == "lair_mural", "interior mural lore")
	main._vs_close_service()
	for m in main.lair_session["monsters"]: m["alive"] = false
	main._lair_tick(0.016)
	check(int(main.lair_session["wave"]) == 2, "interior wave 2")
	for m in main.lair_session["monsters"]: m["alive"] = false
	main._lair_tick(0.016)
	check(bool(main.lair_session["small_key"]), "interior small key after wave 2")
	check(not (main.lair_session["gatekeeper"] as Dictionary).is_empty(), "interior gatekeeper spawned")
	check(main._lair_interact("lair_side") == "lair_side_loot", "interior side room heart+tablet")
	main._vs_close_service()
	(main.lair_session["gatekeeper"] as Dictionary)["alive"] = false
	main._lair_tick(0.016)
	check(bool(main.lair_session["gate_cleared"]), "interior gate cleared")
	check(main._lair_interact("lair_tool") == "lair_tool" and main.lair_tool_ready == "ghawwas", "interior weakness tool")
	main._lair_exit()
	check(main.lair_session.is_empty(), "interior exit cleanup")
	main.progression.defeated_bosses.append("boss_alghawwas")
	main._lair_try_door("ghawwas")
	check(bool(main.lair_session["quiet"]) and int(main.lair_session["wave"]) == 0, "interior quiet echo")
	main._lair_exit()

	print("DONE failures=", failures)
	quit(1 if failures > 0 else 0)
