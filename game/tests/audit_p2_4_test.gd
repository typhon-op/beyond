extends SceneTree
## P2-4: regional board tasks, quest tracker HUD, minimap quest marker.
## Run: godot --headless --path game -s res://tests/audit_p2_4_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _kinds(board: Array) -> Dictionary:
	var out := {}
	for task in board:
		out[String(task.get("kind", ""))] = true
	return out

func _find_kind(board: Array, kind: String) -> int:
	for i in range(board.size()):
		if String(board[i].get("kind", "")) == kind:
			return i
	return -1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "p2-4 main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p2-4 boot ready")
	main.start_new_game()
	main.fr_event = {}
	await process_frame

	check(main.has_method("_p24_region_defs"), "p2-4 regional board definitions exist")
	check(main.has_method("_p24_refresh_tracker"), "p2-4 tracker refresh exists")
	check(main.has_method("_p24_tracker_text"), "p2-4 tracker text exists")
	check(main.has_method("_p24_tracker_pos"), "p2-4 tracker position exists")
	if not main.has_method("_p24_region_defs"):
		print("AUDIT_P2_4 failures=", failures)
		quit(1)
		return

	var defs: Dictionary = main._p24_region_defs()
	var expected_regions := ["hub", "valley", "forest", "marsh", "desert", "heights", "ruins", "throne", "waste", "nebula", "salt", "reed", "anvil", "canyon", "balcony", "drowned"]
	check(defs.size() == expected_regions.size(), "p2-4 board covers all 16 regions (%d)" % defs.size())
	for region_id in expected_regions:
		var def: Dictionary = defs.get(region_id, {})
		check(not def.is_empty(), "p2-4 region def " + region_id)
		for field in ["band", "anchor", "mobs", "gather", "craft", "dungeon", "boss_id", "boss_name_ar", "boss_pos"]:
			check(def.has(field), "p2-4 %s has %s" % [region_id, field])
		check(main.MONSTER_TYPES.has(String(def.get("elite", ""))), "p2-4 %s elite mob valid" % region_id)
		check(main.FR_DUNGEONS.has(String(def.get("dungeon", ""))), "p2-4 %s dungeon valid" % region_id)

	# Plan gate: 20 generated boards at each level band, >=3 kinds, band-matched.
	var level_regions := {1: "valley", 30: "desert", 50: "ruins"}
	for level in level_regions:
		var band_ok := true
		var kinds_ok := true
		var targets_ok := true
		for _board_i in range(20):
			main._vs_board_generate("", int(level))
			if _kinds(main.progression.board).size() < 3:
				kinds_ok = false
			for task in main.progression.board:
				if String(task.get("region", "")) != String(level_regions[level]):
					band_ok = false
				if int(task.get("band", -1)) != int(defs[level_regions[level]]["band"]):
					band_ok = false
				var kind := String(task.get("kind", ""))
				var target := String(task.get("target", ""))
				if kind in ["hunt", "elite"] and not main.MONSTER_TYPES.has(target):
					targets_ok = false
				if kind in ["gather", "craft", "bind"] and not (main.ITEM_AR.has(target) or main.WEAPONS.has(target)):
					targets_ok = false
				if kind == "dungeon" and not main.FR_DUNGEONS.has(target):
					targets_ok = false
				if kind == "boss_echo" and target == "":
					targets_ok = false
		check(band_ok, "p2-4 20 boards at level %d match %s band" % [level, level_regions[level]])
		check(kinds_ok, "p2-4 20 boards at level %d have >=3 kinds" % level)
		check(targets_ok, "p2-4 20 boards at level %d have valid targets" % level)

	# Every region can be generated explicitly (town boards), all six kinds.
	for region_id in expected_regions:
		main._vs_board_generate(region_id, 60)
		var kinds := _kinds(main.progression.board)
		check(main.progression.board.size() == 6, "p2-4 %s board has 6 tasks" % region_id)
		for kind in ["hunt", "gather", "craft", "elite", "dungeon", "boss_echo"]:
			check(kinds.has(kind), "p2-4 %s board has %s" % [region_id, kind])
		check(main.progression.board.all(func(t): return String(t.get("region", "")) == region_id), "p2-4 %s tasks carry region" % region_id)

	# Tracker: offered -> accept -> progress -> done/claim -> next goal.
	main._vs_board_generate("valley", 1)
	main._p24_refresh_tracker()
	check(String(main._p24_tracker_text()).contains("لوح الهمس"), "p2-4 tracker points to board before accept")
	check(main._p24_tracker_pos() == main.board_pos, "p2-4 tracker marker at board before accept")
	check(main._map_quest_pos() == main.board_pos, "p2-4 minimap marker at board before accept")

	var hunt_idx := _find_kind(main.progression.board, "hunt")
	main._vs_board_action(hunt_idx)
	main._p24_refresh_tracker()
	var hunt_task: Dictionary = main.progression.board[hunt_idx]
	check(String(main._p24_tracker_text()).contains("0/%d" % int(hunt_task["need"])), "p2-4 tracker updates on accept")
	check(main._p24_tracker_pos() != main.board_pos, "p2-4 tracker marker moves to hunt target area")
	check(main._map_quest_pos() == main._p24_tracker_pos(), "p2-4 minimap marker follows tracker target")
	var hunt_target := String(hunt_task["target"])
	var hunt_need := int(hunt_task["need"])
	for _i in range(hunt_need):
		var fake := {"type": hunt_target, "elite": false}
		# Exercise the same progress hook used by _kill_monster.
		main._p24_board_progress("hunt", hunt_target, 1)
	main._p24_refresh_tracker()
	check(main._vs_task_done(main.progression.board[hunt_idx]), "p2-4 hunt progress completes task")
	check(String(main._p24_tracker_text()).contains("استلم"), "p2-4 tracker tells player to claim")
	check(main._p24_tracker_pos() == main.board_pos, "p2-4 tracker marker returns to board for claim")
	var board_size_before_claim: int = main.progression.board.size()
	main._vs_board_action(hunt_idx)
	main._p24_refresh_tracker()
	check(main.progression.board.size() == board_size_before_claim - 1, "p2-4 claim removes hunt task")
	check(not String(main._p24_tracker_text()).contains("استلم"), "p2-4 tracker updates after claim")

	# Craft progress is measured from the count at accept time.
	var craft_idx := _find_kind(main.progression.board, "craft")
	var craft_target := String(main.progression.board[craft_idx]["target"])
	main.progression.inventory[craft_target] = 7
	main._vs_board_action(craft_idx)
	main._p24_refresh_tracker()
	check(int(main.progression.board[craft_idx].get("have", -1)) == 0, "p2-4 craft baseline ignores pre-owned items")
	main.progression.add_item(craft_target, 1)
	main._p24_refresh_tracker()
	check(int(main.progression.board[craft_idx].get("have", 0)) >= 1, "p2-4 craft progress updates tracker")
	check(String(main._p24_tracker_text()).contains("1/1"), "p2-4 tracker shows craft progress")

	# Dungeon + boss-echo progress hooks.
	var dungeon_idx := _find_kind(main.progression.board, "dungeon")
	var dungeon_target := String(main.progression.board[dungeon_idx]["target"])
	main._vs_board_action(dungeon_idx)
	main._p24_on_dungeon_clear(dungeon_target)
	check(main._vs_task_done(main.progression.board[dungeon_idx]), "p2-4 dungeon clear advances board task")

	var boss_idx := _find_kind(main.progression.board, "boss_echo")
	var boss_target := String(main.progression.board[boss_idx]["target"])
	main._vs_board_action(boss_idx)
	main._p24_on_boss_defeated(boss_target)
	check(main._vs_task_done(main.progression.board[boss_idx]), "p2-4 boss/echo defeat advances board task")

	# Elite accept spawns the regional elite (starter board keeps P0-6 dancer).
	var elite_idx := _find_kind(main.progression.board, "elite")
	var elite_target := String(main.progression.board[elite_idx]["target"])
	var monsters_before: int = main.monsters.size()
	main._vs_board_action(elite_idx)
	check(main.monsters.size() == monsters_before + 1, "p2-4 elite accept spawns elite")
	var spawned: Dictionary = main.monsters[main.monsters.size() - 1]
	check(String(spawned.get("type", "")) == elite_target and bool(spawned.get("elite", false)), "p2-4 spawned elite matches regional target")

	# HUD nodes exist, visible in game, Arabic next-goal line.
	main._p24_refresh_tracker()
	await process_frame
	var tracker_label = main.get("p24_tracker_label")
	var tracker_panel = main.get("p24_tracker_panel")
	check(tracker_label != null and tracker_panel != null, "p2-4 tracker HUD nodes exist")
	if tracker_label != null:
		check((tracker_label as Label).visible, "p2-4 tracker label visible in game")
		check((tracker_label as Label).text == String(main._p24_tracker_text()), "p2-4 tracker label matches next goal")
		check((tracker_label as Label).layout_direction == Control.LAYOUT_DIRECTION_LTR, "p2-4 tracker uses LTR layout")
		check((tracker_label as Label).horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT, "p2-4 tracker Arabic right-aligned")

	# Old-save task shape (no region/pos/band) must not break tracker/marker.
	main.progression.board = [{"kind": "hunt", "target": "crawler", "need": 2, "have": 1, "reward_seals": 40, "reward_xp": 10, "state": "accepted"}]
	main._p24_refresh_tracker()
	check(String(main._p24_tracker_text()).contains("1/2"), "p2-4 old-save task tracker text works")
	check(main._p24_tracker_pos() == main.board_pos, "p2-4 old-save task marker falls back to board")

	print("AUDIT_P2_4 failures=", failures)
	quit(1 if failures > 0 else 0)
