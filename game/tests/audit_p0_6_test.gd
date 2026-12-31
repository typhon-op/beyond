extends SceneTree
## P0-6: board elite progress, town NPC vs shrine, dungeon vs secret, hub flame menu.
## Run: godot --headless --path game -s res://tests/audit_p0_6_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _button_with(main, needle: String) -> Button:
	for b in main.service_buttons:
		if is_instance_valid(b) and (b as Button).text.contains(needle):
			return b as Button
	return null

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "p0-6 main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p0-6 boot ready")
	main.start_new_game()
	main.fr_event = {}
	main.fr_warden_active = ""
	main.fr_dungeon_active = ""

	# (a) Board elite: accept, kill the spawned elite dancer, claim.
	main._vs_board_generate()
	var elite_idx := -1
	for i in range(main.progression.board.size()):
		if String(main.progression.board[i].get("kind", "")) == "elite":
			elite_idx = i
	check(elite_idx >= 0, "p0-6 board has elite task")
	var board_before: int = main.progression.board.size()
	var dinars_before: int = main.progression.count("seal_fals")
	var ember_before: int = main.progression.count("mat_ember_iron")
	main._vs_board_action(elite_idx)
	check(String(main.progression.board[elite_idx].get("state", "")) == "accepted", "p0-6 elite task accepted")
	var elite = main.monsters[main.monsters.size() - 1]
	check(String(elite.get("type", "")) == "dancer" and bool(elite.get("elite", false)), "p0-6 elite dancer spawned")
	main._kill_monster(elite)
	check(int(main.progression.board[elite_idx].get("have", 0)) >= 1, "p0-6 elite kill advances board task")
	check(main._vs_task_done(main.progression.board[elite_idx]), "p0-6 elite task done after kill")
	main._vs_board_action(elite_idx)
	check(main.progression.board.size() == board_before - 1, "p0-6 elite task claims and leaves board")
	check(main.progression.count("seal_fals") >= dinars_before + 100, "p0-6 elite claim pays seals")
	check(main.progression.count("mat_ember_iron") >= ember_before + 1, "p0-6 elite claim pays ember iron")

	# (b) Every town NPC at its own position opens its service, not a shrine.
	main.progression.day_time = 12.0
	main._fr_update_schedules()
	var npc_total := 0
	var npc_ok := 0
	for tid in main.FR_TOWNS:
		var town: Dictionary = main.FR_TOWNS[tid]
		for i in range(town["npcs"].size()):
			npc_total += 1
			main.fr_event = {}
			main.fr_warden_active = ""
			main.fr_dungeon_active = ""
			main._vs_close_service()
			main.progression.player_pos = main._fr_npc_pos(tid, i)
			var prompt: String = main._fr_prompt()
			var result: String = main.interact()
			if prompt.contains("تحدّث") and result == "fr_town_" + tid and main.service_open and main.service_title.text.contains(String(town["npcs"][i][0])):
				npc_ok += 1
			else:
				printerr("FAIL: p0-6 town NPC ", tid, ":", i, " prompt=", prompt, " result=", result, " title=", main.service_title.text)
	check(npc_total == 28, "p0-6 town NPC count is 28 (P2-1 balcony completed)")
	check(npc_ok == npc_total, "p0-6 all 28 town NPCs open service not shrine (%d/%d)" % [npc_ok, npc_total])
	main._vs_close_service()

	# (c) Every dungeon door enters the dungeon first, even with nearby unclaimed secret.
	var dungeon_ok := 0
	for did in main.FR_DUNGEONS:
		main.fr_event = {}
		main.fr_warden_active = ""
		main.fr_dungeon_active = ""
		main.progression.mx2_secret_loot.clear()
		main._vs_close_service()
		main.progression.player_pos = main.FR_DUNGEONS[did]["pos"]
		var prompt: String = main._fr_prompt()
		var result: String = main.interact()
		if prompt.contains("ادخل") and result == "fr_dungeon_" + did and main.fr_dungeon_active == did:
			dungeon_ok += 1
		else:
			printerr("FAIL: p0-6 dungeon ", did, " prompt=", prompt, " result=", result, " active=", main.fr_dungeon_active)
		# P2-2: normal exit is locked until the mini-boss dies; the free
		# emergency escape is the way out of a fresh run.
		if not main._p22_emergency_escape() or main.fr_dungeon_active != "":
			printerr("FAIL: p0-6 dungeon emergency exit ", did, " active=", main.fr_dungeon_active)
			failures += 1
	check(main.FR_DUNGEONS.size() == 8, "p0-6 dungeon count is 8")
	check(dungeon_ok == main.FR_DUNGEONS.size(), "p0-6 all 8 dungeon doors open dungeon not secret (%d/8)" % dungeon_ok)

	# (d) Hub flame with raw fish + full HP opens a 3-option menu; nothing auto-cooks.
	main.fr_event = {}
	main.fr_warden_active = ""
	main.fr_dungeon_active = ""
	main._vs_close_service()
	main.progression.hero_hp = main.progression.max_hp()
	main.progression.inventory["fish_ash"] = 1
	main.progression.inventory["fish_smoke"] = 0
	main.progression.inventory["food_ash_fish"] = 0
	main.progression.inventory["seal_fals"] = 50
	main.progression.player_pos = main.flame_pos + Vector2(50, 0)
	var flame_result: String = main.interact()
	check(flame_result == "flame_menu", "p0-6 flame interact opens menu (got %s)" % flame_result)
	check(main.service_open, "p0-6 flame menu service open")
	check(main.service_buttons.size() == 7, "p0-6 flame menu has 6 options (v2.5 +incense buy/cake) + close (%d buttons)" % main.service_buttons.size())
	check(_button_with(main, "استرح") != null, "p0-6 flame menu has rest option")
	check(_button_with(main, "اطبخ") != null, "p0-6 flame menu has cook option")
	check(_button_with(main, "جرعة") != null, "p0-6 flame menu has potion option")
	check(main.progression.count("fish_ash") == 1 and main.progression.count("food_ash_fish") == 0, "p0-6 flame does not auto-cook")
	check(main.progression.count("seal_fals") == 50, "p0-6 flame does not auto-buy potion")

	# Cook option actually cooks and closes.
	var cook_btn := _button_with(main, "اطبخ")
	if cook_btn != null:
		cook_btn.pressed.emit()
		await process_frame
	check(main.progression.count("fish_ash") == 0 and main.progression.count("food_ash_fish") == 1, "p0-6 flame cook option cooks fish")
	check(not main.service_open, "p0-6 flame cook option closes menu")

	# Rest option heals without cooking.
	main.progression.hero_hp = 50
	main.progression.inventory["fish_ash"] = 1
	main.progression.player_pos = main.flame_pos + Vector2(50, 0)
	check(main.interact() == "flame_menu", "p0-6 flame menu reopens for rest")
	var rest_btn := _button_with(main, "استرح")
	if rest_btn != null:
		rest_btn.pressed.emit()
		await process_frame
	check(main.progression.hero_hp == main.progression.max_hp(), "p0-6 flame rest option heals full")
	check(main.progression.count("fish_ash") == 1, "p0-6 flame rest does not cook")

	# Potion option buys a potion without cooking.
	var potions_before: int = main.progression.count("item_potion")
	main.progression.player_pos = main.flame_pos + Vector2(50, 0)
	check(main.interact() == "flame_menu", "p0-6 flame menu reopens for potion")
	var potion_btn := _button_with(main, "جرعة")
	if potion_btn != null:
		potion_btn.pressed.emit()
		await process_frame
	check(main.progression.count("item_potion") == potions_before + 1 and main.progression.count("seal_fals") == 40, "p0-6 flame potion option buys for 10 seals")
	check(main.progression.count("fish_ash") == 1, "p0-6 flame potion does not cook")

	print("AUDIT_P0_6 failures=", failures)
	quit(1 if failures > 0 else 0)
