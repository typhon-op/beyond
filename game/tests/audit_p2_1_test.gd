extends SceneTree
## P2-1: rebuilt towns — buildings, safe zones, guards, unique services,
## distinct NPC art, physical well/forge/board/shrine.
## Run: godot --headless --path game -s res://tests/audit_p2_1_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "p2-1 main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p2-1 boot ready")
	main.start_new_game()
	main.memory_card.visible = false
	main.dialogue_box.visible = false
	main._p21_ensure()
	main._p21_tick()

	check(main.FR_TOWNS.size() == 7, "p2-1 seven towns")
	check(main.P21_TOWNS.size() == 7, "p2-1 seven town rebuild definitions")
	check(main.p21_buildings == 21, "p2-1 21 new town buildings (%d)" % main.p21_buildings)
	check(main.fxc_houses == 17, "p2-1 existing hub/town houses intact (%d)" % main.fxc_houses)
	check(main.p21_service_props == 21, "p2-1 21 physical well/forge/board props (%d)" % main.p21_service_props)
	check(main.p21_guards.size() == 14, "p2-1 two guards per town (%d)" % main.p21_guards.size())
	check(main.p21_safe_relocated > 0, "p2-1 hostile town spawns relocated (%d)" % main.p21_safe_relocated)

	var service_ids := {}
	var layout_ids := {}
	var prop_sets := {}
	var npc_paths := {}
	var npc_hashes := {}
	var guard_paths := {}
	var guard_hashes := {}
	var building_paths := {}
	var building_hashes := {}
	for tid in main.FR_TOWNS:
		var town: Dictionary = main.FR_TOWNS[tid]
		var def: Dictionary = main.P21_TOWNS[tid]
		service_ids[String(def["service_id"])] = true
		layout_ids[String(def["layout_id"])] = true
		prop_sets[String(def["prop_set"]) + ":" + ",".join(def["props"])] = true
		check(town["npcs"].size() >= 4 and town["npcs"].size() <= 5, "p2-1 %s has 4-5 named NPCs (%d)" % [tid, town["npcs"].size()])
		check(def["buildings"].size() == 3, "p2-1 %s has 3 new buildings + 2 houses = 5" % tid)
		for service in ["well", "forge", "board", "shrine"]:
			check(def["services"].has(service), "p2-1 %s defines %s" % [tid, service])
		for i in range(town["npcs"].size()):
			var p := "res://assets/sprites/btv_npc_town_%s_%d_idle_v04.png" % [tid, i]
			npc_paths[p] = true
			check(ResourceLoader.exists(p), "p2-1 NPC art exists " + p)
			if ResourceLoader.exists(p):
				npc_hashes[FileAccess.get_md5(p)] = true
			var entry: Dictionary = main.fr_town_npc_sprites.get(tid + ":" + str(i), {})
			check(not entry.is_empty() and is_instance_valid(entry.get("spr")), "p2-1 NPC sprite spawned %s:%d" % [tid, i])
			if not entry.is_empty() and is_instance_valid(entry.get("spr")):
				check((entry["spr"] as Sprite2D).texture.resource_path.contains("btv_npc_town_%s_%d" % [tid, i]), "p2-1 NPC uses own art %s:%d" % [tid, i])
		for i in range(2):
			var p := "res://assets/sprites/btv_npc_town_%s_guard_%d_idle_v04.png" % [tid, i]
			guard_paths[p] = true
			check(ResourceLoader.exists(p), "p2-1 guard art exists " + p)
			if ResourceLoader.exists(p):
				guard_hashes[FileAccess.get_md5(p)] = true
		for kind in main.P21_BUILDING_KINDS:
			var p := "res://assets/sprites/btv_prop_town_%s_%s_v05.png" % [tid, kind]
			building_paths[p] = true
			check(ResourceLoader.exists(p), "p2-1 building art exists " + p)
			if ResourceLoader.exists(p):
				building_hashes[FileAccess.get_md5(p)] = true
			var base: Vector2 = town["pos"] + def["buildings"][main.P21_BUILDING_KINDS.find(kind)]
			check(main._fxc_blocked(base + Vector2(0, -20), 0.0), "p2-1 %s %s footprint blocks" % [tid, kind])
		check(not main._fxc_blocked(town["pos"], 0.0), "p2-1 %s centre clear" % tid)
		for hour in [12.0, 17.5, 22.0]:
			main.progression.day_time = hour
			for i in range(town["npcs"].size()):
				check(not main._fxc_blocked(main._fr_npc_pos(tid, i), 0.0), "p2-1 %s NPC %d schedule clear %.1f" % [tid, i, hour])
	check(service_ids.size() == 7, "p2-1 seven unique service ids")
	check(layout_ids.size() == 7, "p2-1 seven unique layouts")
	check(prop_sets.size() == 7, "p2-1 seven unique prop sets")
	check(npc_paths.size() == 28 and npc_hashes.size() == 28, "p2-1 28 distinct NPC sprites (%d/%d)" % [npc_paths.size(), npc_hashes.size()])
	check(guard_paths.size() == 14 and guard_hashes.size() == 14, "p2-1 14 distinct guard sprites")
	check(building_paths.size() == 21 and building_hashes.size() == 21, "p2-1 21 distinct building sprites")

	# Safe zones: no hostile spawn remains inside any town radius.
	var unsafe := 0
	for m in main.monsters:
		if main._p21_in_safe_zone(m["spawn"]):
			unsafe += 1
	check(unsafe == 0, "p2-1 no hostile spawns inside town safe zones (%d)" % unsafe)
	# A hostile dragged inside cannot aggro; it leashes back out.
	var town0: Vector2 = main.FR_TOWNS["lantern_town"]["pos"]
	main._add_monster("ayn_alzill", town0 + Vector2(120, 0))
	var intruder: Dictionary = main.monsters[main.monsters.size() - 1]
	intruder["spawn"] = town0 + Vector2(900, 0)
	intruder["state"] = "chase"
	main.progression.player_pos = town0
	main.progression.hero_hp = main.progression.max_hp()
	var hp_before: int = main.progression.hero_hp
	main._update_monster(intruder, 0.25)
	check(String(intruder["state"]) == "idle", "p2-1 intruder de-aggros in safe zone")
	check(main.progression.hero_hp == hp_before, "p2-1 no safe-zone damage")

	# Physical services + guards are reachable through nearest-interact.
	main.progression.day_time = 12.0
	for tid in main.FR_TOWNS:
		for service in ["well", "forge", "board"]:
			main._vs_close_service()
			main.progression.player_pos = main._p21_service_pos(tid, service) + Vector2(0, 55)
			var prompt: String = main._fr_prompt()
			var result: String = main._fr_interact()
			check(prompt.contains(main.P21_SERVICE_AR[service]), "p2-1 %s %s prompt (%s)" % [tid, service, prompt])
			check(result == "p21_%s_%s" % [service, tid], "p2-1 %s %s interact (%s)" % [tid, service, result])
			check(main.service_open, "p2-1 %s %s opens service" % [tid, service])
		main._vs_close_service()
		var g: Dictionary = main.p21_guards[0]
		for cand in main.p21_guards:
			if String(cand["tid"]) == tid:
				g = cand
				break
		main.progression.player_pos = g["pos"]
		check(main._fr_interact() == "p21_guard_" + tid, "p2-1 %s guard interact" % tid)
		check(main.service_open and main.service_title.text.contains("حارس"), "p2-1 %s guard dialogue opens" % tid)
	# Existing town shrines remain the fourth physical service.
	for sid in ["mx2_nebula_town", "mx2_salt_town", "mx2_reed_town", "mx2_anvil_town", "mx2_canyon_town", "mx2_balcony_outpost", "mx2_drowned_town"]:
		check(main.FR_SHRINES.has(sid), "p2-1 town shrine exists " + sid)

	# Unique services perform real actions.
	main._vs_close_service()
	main.progression.add_item("seal_fals", 500)
	main.progression.add_item("fish_copper", 1)
	main.progression.add_item("mat_frost_iron", 1)
	main.progression.add_item("mat_drowned_wood", 2)
	main.progression.hero_hp = 10
	for tid in main.FR_TOWNS:
		main._vs_close_service()
		if main.journal_panel:
			main.journal_panel.visible = false
		var result: String = main._p21_unique_service(tid, 0)
		check(result == String(main.P21_TOWNS[tid]["service_id"]), "p2-1 unique service runs %s" % tid)
		check(main.p21_last_unique_service == result, "p2-1 unique service recorded %s" % tid)
	check(main.progression.count("food_salt_cure") >= 1, "p2-1 reed cooking trainer cooked fish")
	check(main.progression.count("mat_cold_iron_bar") >= 1, "p2-1 mine smithing trainer made bar")
	check(main.progression.hero_hp == main.progression.max_hp(), "p2-1 well guide restored hero")
	check(main._p21_rotating_stock().size() == 3, "p2-1 caravan stock has 3 daily entries")

	print("AUDIT_P2_1 failures=", failures)
	quit(1 if failures > 0 else 0)
