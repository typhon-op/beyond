extends SceneTree
## P0-2 world invariants: hub guard must not drag foreign-region monsters
## into the starter valley or overwrite their spawn (x=980 column bug).
## Run: godot --headless --path game -s res://tests/world_invariant_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _type_band(type_id: String) -> int:
	if type_id in ["crawler", "dancer", "blower"]:
		return 0
	if type_id in ["ayn_alzill", "nasij_saghir", "difdaa_alatma", "haris_alsitar",
			"ghatis_saghir", "saratan_alnuhas", "sayyad_alqasab", "wahsh_altin"]:
		return 1
	if type_id in ["sand_crawler", "shade_thief", "heat_blower", "bone_camel",
			"frost_wolf", "foundry_guard", "ice_sculptor", "iron_bear"]:
		return 2
	return 3

func _region_band(region_id: String) -> int:
	match region_id:
		"hub", "valley":
			return 0
		"forest", "marsh", "nebula", "reed":
			return 1
		"desert", "heights", "salt", "canyon", "anvil":
			return 2
		_:
			return 3

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "world invariant: main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "world invariant: boot completes")
	# Let the guard tick a few frames exactly as in play.
	for _i in range(5):
		main._hubfix_tick()

	var hub_spawn := Vector2(400, 680)
	var near_hub: Array = []
	var valley_bad: Array = []
	var band_bad: Array = []
	var x980_spawns := 0
	var x980_pos := 0
	for m in main.monsters:
		var sp: Vector2 = m["spawn"]
		var mp: Vector2 = m["pos"]
		if sp.distance_to(hub_spawn) <= 600.0:
			near_hub.append("%s@%s" % [m["type"], sp])
		if sp.distance_to(Vector2(1180, 470)) <= 600.0 and not (m["type"] in ["crawler", "dancer", "blower"]):
			valley_bad.append("%s@%s" % [m["type"], sp])
		if sp.distance_to(hub_spawn) <= 2000.0:
			var local_band := _region_band(main._mx_region_at(sp))
			if _type_band(String(m["type"])) > local_band + 1:
				band_bad.append("%s band%d in %s@%s" % [m["type"], _type_band(String(m["type"])), main._mx_region_at(sp), sp])
		if is_equal_approx(sp.x, 980.0):
			x980_spawns += 1
		if is_equal_approx(mp.x, 980.0):
			x980_pos += 1
	check(near_hub.size() <= 1, "world invariant: hub spawn within 600px has <=1 mob %s" % str(near_hub))
	check(valley_bad.is_empty(), "world invariant: starter valley (1180,470) within 600px only crawler/dancer/blower %s" % str(valley_bad))
	check(band_bad.is_empty(), "world invariant: no monster >1 band above local band within 2000px of hub %s" % str(band_bad))
	check(x980_spawns <= 1 and x980_pos <= 1, "world invariant: no duplicate x=980 column (spawns=%d pos=%d)" % [x980_spawns, x980_pos])

	# Guard unit behaviour: foreign spawn inside hub is left to leash code.
	var foreign: Dictionary = main.monsters[0]
	foreign["alive"] = true
	foreign["spawn"] = Vector2(-500, 250)
	foreign["pos"] = Vector2(400, 680)
	main._hubfix_tick()
	check(foreign["pos"] == Vector2(400, 680) and foreign["spawn"] == Vector2(-500, 250),
		"hub guard: foreign-region monster not moved, spawn untouched")
	# Hub-spawned monster is clamped to the hub edge, spawn untouched.
	foreign["spawn"] = Vector2(400, 680)
	foreign["pos"] = Vector2(400, 680)
	main._hubfix_tick()
	check((foreign["pos"] as Vector2).x >= main.HUB_X and foreign["spawn"] == Vector2(400, 680),
		"hub guard: hub-spawn monster clamped to hub edge, spawn untouched")

	print("WORLD INVARIANT FAILURES=", failures)
	quit(1 if failures > 0 else 0)
