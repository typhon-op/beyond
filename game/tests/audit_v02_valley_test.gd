extends SceneTree
## V02 valley: landmark, 2 side paths, shortcut opened from far side,
## hidden cave, elite, 3 lore objects; every point reachable, no traps.
var failures := 0
func _check(ok: bool, what: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + what)
	if not ok: failures += 1
func _init() -> void: _run.call_deferred()
func _walk(main, target: Vector2) -> bool:
	for i in 4000:
		var d: Vector2 = target - main.progression.player_pos
		if d.length() < 30.0: return true
		main.progression.player_pos += d.normalized() * 8.0
		main._resolve_collision()
	return main.progression.player_pos.distance_to(target) < 60.0
func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	await process_frame
	main.set_process(false); main.set_physics_process(false)
	# landmark present and culling-exempt
	var lm := false
	for pr in main.prop_sprites:
		if bool(pr.get("landmark", false)) and (pr["pos"] as Vector2).distance_to(main.V02_LANDMARK) < 120.0: lm = true
	_check(lm, "tall landmark at valley north")
	# elite guarding cave
	var elite := {}
	for m in main.monsters:
		if bool(m.get("elite", false)) and (m["pos"] as Vector2).distance_to(main.V02_ELITE) < 10.0: elite = m
	_check(not elite.is_empty() and int(elite["max_hp"]) >= 100, "elite at cave mouth hp=%s" % elite.get("max_hp", 0))
	# reachability: hub -> north path lore -> cave -> landmark view -> south lore -> shortcut east
	main.progression.player_pos = Vector2(400, 450)
	for target in [Vector2(1050, 180), Vector2(1720, 180), main.V02_CAVE, Vector2(1400, 720), main.V02_SHORTCUT_EAST, Vector2(2250, 450)]:
		_check(_walk(main, target), "reachable %s" % target)
	# lore objects x3
	for lore in main.V02_LORE:
		main.progression.player_pos = lore["pos"]
		_check(main._v02_interact() == String(lore["id"]), "lore read " + String(lore["id"]))
	# cave loot once
	main.progression.player_pos = main.V02_CAVE
	var before: int = main.progression.count("mat_ember_iron")
	_check(main._v02_interact() == "v02_cave" and main.progression.count("mat_ember_iron") == before + 2, "hidden cave loot")
	_check(main._v02_interact() == "", "cave loot only once")
	# shortcut: locked from west, opened from far (east) side, then both ways
	main.narrative.lore_flags.erase("v02_shortcut_open")
	main.progression.player_pos = main.V02_SHORTCUT_WEST
	_check(main._v02_interact() == "" and "مغلق" in main._v02_prompt(), "shortcut locked from west")
	main.progression.player_pos = main.V02_SHORTCUT_EAST
	_check(main._v02_interact() == "v02_shortcut_opened", "shortcut opened from far side")
	_check(main._v02_interact() == "v02_shortcut_west" and main.progression.player_pos.x < 1200.0, "shortcut east->west")
	main.progression.player_pos = main.V02_SHORTCUT_WEST
	_check(main._v02_interact() == "v02_shortcut_east" and main.progression.player_pos.x > 1800.0, "shortcut west->east")
	print("AUDIT_V02_VALLEY failures=%d" % failures)
	quit(1 if failures else 0)
