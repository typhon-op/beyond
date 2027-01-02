extends SceneTree
# G4 (improvement plan Stage 4): each of the 8 wardens has ONE persistent
# arena rule that changes what the player does, beyond shared AI/BM zones/
# signature. This test drives every rule deterministically headless.
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _setup(main, key: String) -> Dictionary:
	var b: Dictionary = main.fr_wardens[key]
	b["alive"] = true; b["phase"] = 1; b["stagger"] = 0.0
	b["g4_seen"] = true; b["g4_t"] = 0.1; b["g4_meter"] = 0.0
	b["g4_trail"] = []; b["g4_patches"] = []
	main.fr_warden_active = key
	main.dodge_timer = 0.0; main.ra_hero_slow = 0.0
	main.progression.hero_hp = 999
	main.progression.player_pos = (main.FR_WARDENS[key]["arena"] as Rect2).get_center()
	return b
func _run() -> void:
	var main = load("res://main.tscn").instantiate(); root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 30: await process_frame
	# 8 rules, all distinct, Arabic + English hints
	check(main.G4_WARDEN_RULES.size() == 8, "G4 eight warden rules")
	var mechs := {}
	for key in main.FR_WARDENS:
		check(main.G4_WARDEN_RULES.has(key), "G4 rule exists " + key)
		mechs[String(main.G4_WARDEN_RULES[key]["mech_ar"])] = true
		check(String(main.G4_WARDEN_RULES[key]["hint_ar"]) != "" and String(main.G4_WARDEN_RULES[key]["hint_en"]) != "", "G4 hint ar+en " + key)
	check(mechs.size() == 8, "G4 mechanics are unique")
	# nebula: darkness slows outside the moving starlight disc
	var b := _setup(main, "nebula")
	b["g4_t"] = 5.0 # past entry grace
	main.progression.player_pos = (main.FR_WARDENS["nebula"]["arena"] as Rect2).position + Vector2(20, 20)
	main._g4_warden_tick("nebula", 0.01)
	check(String(b["g4_state"]) == "dark_slow" and main.ra_hero_slow > 0.0, "G4 nebula darkness slows outside disc")
	main.ra_hero_slow = 0.0
	main.progression.player_pos = b["g4_safe_pos"]
	main._g4_warden_tick("nebula", 0.01)
	check(String(b["g4_state"]) == "safe", "G4 nebula disc is safe ground")
	# salt: crust builds, dodge cracks it
	b = _setup(main, "salt")
	b["g4_meter"] = 3.9
	main._g4_warden_tick("salt", 0.2)
	check(String(b["g4_state"]) == "crust" and main.ra_hero_slow > 0.0, "G4 salt crust slows")
	main.dodge_timer = 0.2
	main._g4_warden_tick("salt", 0.01)
	check(float(b["g4_meter"]) == 0.0, "G4 salt dodge cracks crust")
	# reed: flooded column slows, dry column safe
	b = _setup(main, "reed")
	main._g4_warden_tick("reed", 0.01)
	var arena: Rect2 = main.FR_WARDENS["reed"]["arena"]
	var col_w := arena.size.x / 5.0
	main.progression.player_pos = Vector2(arena.position.x + (float((int(b["g4_safe_col"]) + 2) % 5) + 0.5) * col_w, arena.get_center().y)
	main._g4_warden_tick("reed", 0.01)
	check(String(b["g4_state"]) == "flooded", "G4 reed flooded column slows")
	main.progression.player_pos.x = arena.position.x + (int(b["g4_safe_col"]) + 0.5) * col_w
	main._g4_warden_tick("reed", 0.01)
	check(String(b["g4_state"]) == "safe", "G4 reed dry column safe")
	# anvil: heat burns at full, cools outside
	b = _setup(main, "anvil")
	main.progression.player_pos = b["pos"] + Vector2(60, 0)
	b["g4_meter"] = 9.9
	var hp_before: int = main.progression.hero_hp
	main.force_hit = true
	main._g4_warden_tick("anvil", 0.2)
	main.force_hit = false
	check(String(b["g4_state"]) == "burn" and main.progression.hero_hp < hp_before, "G4 anvil forge heat burns")
	b["g4_meter"] = 1.0
	main.progression.player_pos = b["pos"] + Vector2(400, 0)
	main._g4_warden_tick("anvil", 0.5)
	check(float(b["g4_meter"]) < 1.0, "G4 anvil heat cools outside")
	# canyon: crossing your old ink trail slows
	b = _setup(main, "canyon")
	b["g4_trail"] = [{"pos": main.progression.player_pos, "age": 3.0}]
	main._g4_warden_tick("canyon", 0.01)
	check(String(b["g4_state"]) == "ink_slow", "G4 canyon old ink trail slows")
	# balcony: north pull unless sheltered by a cold seat
	b = _setup(main, "balcony")
	b["g4_t"] = 5.0 # past entry grace
	arena = main.FR_WARDENS["balcony"]["arena"]
	main.progression.player_pos = arena.position + Vector2(40, arena.size.y - 40)
	var y_before: float = main.progression.player_pos.y
	main._g4_warden_tick("balcony", 0.5)
	check(String(b["g4_state"]) == "pulled" and main.progression.player_pos.y < y_before, "G4 balcony pulls north")
	main.progression.player_pos = main.fr_weak_objects["balcony"][0]["pos"]
	y_before = main.progression.player_pos.y
	main._g4_warden_tick("balcony", 0.5)
	check(String(b["g4_state"]) == "sheltered" and main.progression.player_pos.y == y_before, "G4 balcony cold seat shelters")
	# drowned: below the tide line slows, above safe
	b = _setup(main, "drowned")
	main._g4_warden_tick("drowned", 0.01)
	main.progression.player_pos.y = float(b["g4_tide_y"]) + 60.0
	main._g4_warden_tick("drowned", 0.01)
	check(String(b["g4_state"]) == "tide_slow", "G4 drowned tide slows below line")
	main.progression.player_pos.y = float(b["g4_tide_y"]) - 60.0
	main._g4_warden_tick("drowned", 0.01)
	check(String(b["g4_state"]) == "safe", "G4 drowned above tide safe")
	# waste_deep: root patches slow and accumulate, then wither together
	b = _setup(main, "waste_deep")
	b["g4_patches"] = [{"pos": main.progression.player_pos, "age": 1.0}]
	main._g4_warden_tick("waste_deep", 0.01)
	check(String(b["g4_state"]) == "root_slow", "G4 waste root patch slows")
	var patches: Array = []
	for i in 5: patches.append({"pos": main.progression.player_pos + Vector2(200, 0), "age": 1.0})
	b["g4_patches"] = patches; b["g4_meter"] = 4.9
	main._g4_warden_tick("waste_deep", 0.2)
	check((b["g4_patches"] as Array).is_empty(), "G4 waste roots wither at cap")
	# punish window pauses the rule; clear removes visuals
	b["stagger"] = 1.0
	main._g4_warden_tick("waste_deep", 0.01)
	check(String(b["g4_state"]) == "punish_window", "G4 rule pauses in punish window")
	main._g4_clear("waste_deep")
	check((b["g4_polys"] as Array).is_empty(), "G4 clear removes rule visuals")
	main.fr_warden_active = ""
	print("AUDIT_G4 failures=", failures); quit(1 if failures else 0)
