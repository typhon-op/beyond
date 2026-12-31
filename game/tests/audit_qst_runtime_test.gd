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
	main.progression.seal_shards = ["shard_bridge"]
	check(main._qst_sync_objective({"type": "kill", "target": "boss:any", "need": 2}, 0) == 0, "Q1 one shard not enough")
	main.progression.defeated_bosses = ["boss_bridge_keeper", "warden_nebula"]
	check(main._qst_sync_objective({"type": "kill", "target": "boss:any", "need": 2}, 0) == 0, "Q1 warden does not count")
	main.progression.seal_shards = ["a", "b", "c"]
	check(main._qst_sync_objective({"type": "kill", "target": "boss:any", "need": 2}, 0) == 2, "Q1 three shards complete")
	main.progression.mx2_dungeon_clears = {"mirror_cave": 1}
	check(main._qst_sync_objective({"type": "enter", "target": "mirror_cave", "need": 1}, 0) == 1, "Q2 cleared dungeon counts")
	main.progression.tower_best_floor = 3
	check(main._qst_sync_objective({"type": "enter", "target": "tower", "need": 1}, 0) == 1, "Q2 tower climb counts")
	main.progression.visited_regions = ["waste"]
	check(main._qst_sync_objective({"type": "enter", "target": "waste", "need": 1}, 0) == 1, "Q3 visited waste counts")
	main.progression.crafted_once = ["food_stuffed_date"]
	check(main._qst_sync_objective({"type": "craft", "target": "food_stuffed_date", "need": 1}, 0) == 1, "Q4 crafted-then-used counts")
	main.progression.skill_xp["magic"] = ProgressionData.xp_total_for_level(10)
	var before := int(main.progression.skill_xp["magic"])
	main._gain_combat_xp(100)
	check(int(main.progression.skill_xp["magic"]) > before, "Q5 combat xp to magic hero")
	check(FileAccess.get_file_as_string("res://data/quests.json") == FileAccess.get_file_as_string("res://../quests.json"), "Q quests copies identical")

	print("DONE failures=", failures)
	quit(1 if failures > 0 else 0)
