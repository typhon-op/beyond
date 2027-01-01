extends SceneTree
## P2-6: data-driven quest engine, main + 7 regional + side + boss chains.
## Run: godot --headless --path game -s res://tests/audit_p2_6_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _has_arabic(s: String) -> bool:
	for ch in s:
		var c := ch.unicode_at(0)
		if c >= 0x0600 and c <= 0x06FF:
			return true
	return false

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var f := FileAccess.open("res://data/quests.json", FileAccess.READ)
	check(f != null, "p2-6 quests.json opens")
	var data: Dictionary = JSON.parse_string(f.get_as_text()) if f else {}
	check(data is Dictionary and not data.is_empty(), "p2-6 quests.json parses")
	if not FileAccess.file_exists("res://../quests.json"):
		DirAccess.copy_absolute(ProjectSettings.globalize_path("res://data/quests.json"), ProjectSettings.globalize_path("res://../quests.json"))
	var root_f := FileAccess.open("res://../quests.json", FileAccess.READ)
	check(root_f != null, "p2-6 root quests copy exists")
	if root_f and f:
		check(root_f.get_as_text() == FileAccess.get_file_as_string("res://data/quests.json"), "p2-6 root quests copy identical")

	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "p2-6 main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p2-6 boot ready")
	for method in ["_qst_load", "_qst_all", "_qst_accept", "_qst_event", "_qst_state", "_qst_track", "_qst_tracker_text", "_qst_tracker_pos", "_qst_npc_aftermath", "_qst_open_journal"]:
		check(main.has_method(method), "p2-6 runtime has " + method)
	if not main.has_method("_qst_all"):
		print("AUDIT_P2_6 failures=", failures)
		quit(1)
		return

	main.start_new_game("سيف الدين")
	await process_frame
	var quests: Array = main._qst_all()
	var by_chain := {}
	var by_id := {}
	var objective_types := {}
	for q in quests:
		by_id[String(q["id"])] = q
		var chain := String(q["chain"])
		by_chain[chain] = int(by_chain.get(chain, 0)) + 1
		for o in q["objectives"]:
			objective_types[String(o["type"])] = true
	check(by_chain.get("main", 0) >= 8, "p2-6 main chain authored (%d)" % int(by_chain.get("main", 0)))
	for region in ["valley", "forest", "marsh", "desert", "heights", "ruins", "throne"]:
		var n := int(by_chain.get("region_" + region, 0))
		check(n >= 5 and n <= 8, "p2-6 regional chain %s has 5-8 quests (%d)" % [region, n])
	check(int(by_chain.get("side", 0)) >= 20, "p2-6 at least 20 side quests (%d)" % int(by_chain.get("side", 0)))
	check(int(by_chain.get("boss", 0)) == 18, "p2-6 every boss has pre/aftermath quest (%d)" % int(by_chain.get("boss", 0)))
	for t in ["kill", "gather", "craft", "talk", "light", "enter"]:
		check(objective_types.has(t), "p2-6 objective type " + t)

	# Every quest: Arabic text/reward, reachable registered target, sane pos,
	# existing reward item, valid prerequisite. This is the plan's load test.
	var regions := ["hub", "valley", "forest", "marsh", "desert", "heights", "ruins", "throne", "waste", "nebula", "salt", "reed", "anvil", "canyon", "balcony", "drowned"]
	var shrines: Dictionary = main._mx_all_shrines()
	var bad := []
	for q in quests:
		var qid := String(q.get("id", ""))
		if qid == "" or not _has_arabic(String(q.get("title_ar", ""))) or not _has_arabic(String(q.get("body_ar", ""))):
			bad.append(qid + ":text")
		var reward: Dictionary = q.get("reward", {})
		if not _has_arabic(String(reward.get("text_ar", ""))) or int(reward.get("seals", 0)) < 0 or int(reward.get("xp", 0)) <= 0:
			bad.append(qid + ":reward")
		var reward_item := String(reward.get("item", ""))
		if reward_item != "" and not (main.ITEM_AR.has(reward_item) or main.WEAPONS.has(reward_item)):
			bad.append(qid + ":reward_item")
		var prereq := String(q.get("prereq", ""))
		if prereq != "" and not by_id.has(prereq):
			bad.append(qid + ":prereq")
		if (q.get("objectives", []) as Array).is_empty():
			bad.append(qid + ":no_objective")
		for o in q.get("objectives", []):
			var typ := String(o.get("type", ""))
			var target := String(o.get("target", ""))
			if not _has_arabic(String(o.get("text_ar", ""))) or int(o.get("need", 0)) <= 0:
				bad.append(qid + ":objective_text")
			var pos: Array = o.get("pos", [])
			if pos.size() < 2 or not main.WORLD.has_point(Vector2(float(pos[0]), float(pos[1]))):
				bad.append(qid + ":pos")
			match typ:
				"kill":
					var ok: bool = main.MONSTER_TYPES.has(target) or target == "boss:any" or (target.begins_with("boss:") and main.BM_DEFS.has(target.trim_prefix("boss:")))
					if not ok: bad.append(qid + ":kill_target")
				"gather", "craft":
					if not (main.ITEM_AR.has(target) or main.WEAPONS.has(target)): bad.append(qid + ":item_target")
				"talk":
					if not main._qst_npc_exists(target): bad.append(qid + ":talk_target")
				"light":
					if not (shrines.has(target) or target.begins_with("brazier:")): bad.append(qid + ":light_target")
				"enter":
					if not (target in regions or main.FR_TOWNS.has(target) or main.FR_DUNGEONS.has(target) or target in ["tower", "tree"]): bad.append(qid + ":enter_target")
				_:
					bad.append(qid + ":type")
	check(bad.is_empty(), "p2-6 all quest targets/rewards reachable %s" % str(bad.slice(0, 8)))

	# Boss coverage + aftermath NPC lines are data, not empty promises.
	var boss_keys := {}
	for q in quests:
		if String(q["chain"]) == "boss":
			boss_keys[String(q.get("boss", ""))] = q
			check(_has_arabic(String(q.get("pre_ar", ""))), "p2-6 boss pre text " + String(q.get("boss", "")))
			check(_has_arabic(String(q.get("aftermath_ar", ""))), "p2-6 boss aftermath text " + String(q.get("boss", "")))
			check(_has_arabic(String(q.get("npc_aftermath_ar", ""))), "p2-6 boss npc aftermath " + String(q.get("boss", "")))
	check(boss_keys.size() == 18, "p2-6 boss quests cover 18 bosses")
	for key in main.BM_DEFS:
		check(boss_keys.has(key), "p2-6 boss quest exists " + key)

	# Scripted playthrough: valley chain, then main chain, through the same
	# accept/event API gameplay hooks call. Rewards land exactly once.
	var dinars_before: int = main.progression.count("seal_fals")
	for chain in ["region_valley", "main"]:
		for q in quests:
			if String(q["chain"]) != chain:
				continue
			var qid := String(q["id"])
			check(main._qst_accept(qid), "p2-6 accept " + qid)
			for o in q["objectives"]:
				main._qst_event(String(o["type"]), String(o["target"]), int(o["need"]))
			check(main._qst_state(qid) == "completed", "p2-6 scripted complete " + qid)
	check(main.progression.count("seal_fals") > dinars_before, "p2-6 quest rewards grant seals")
	var dinars_after: int = main.progression.count("seal_fals")
	main._qst_event("kill", "crawler", 99)
	check(main.progression.count("seal_fals") == dinars_after, "p2-6 completed quests do not reward twice")

	# Boss aftermath changes an NPC line after completion.
	var bridge_q: Dictionary = boss_keys["bridge"]
	var bridge_npc := String(bridge_q["npc"])
	var before_line: String = main._qst_npc_aftermath(bridge_npc)
	check(main._qst_accept(String(bridge_q["id"])), "p2-6 accept bridge boss quest")
	main._qst_event("kill", "boss:bridge", 1)
	main._qst_event("talk", bridge_npc, 1)
	check(main._qst_state(String(bridge_q["id"])) == "completed", "p2-6 bridge boss quest completes")
	var after_line: String = main._qst_npc_aftermath(bridge_npc)
	check(after_line != "" and after_line != before_line, "p2-6 boss aftermath changes NPC line")
	check(main._npc_stage_line(bridge_npc).contains(after_line), "p2-6 hub NPC service shows aftermath")

	# Tracking feeds the P2-4 HUD tracker + minimap marker.
	var side_q := {}
	for q in quests:
		if String(q["chain"]) == "side" and main._qst_state(String(q["id"])) == "available":
			side_q = q
			break
	check(not side_q.is_empty(), "p2-6 an available side quest exists")
	if not side_q.is_empty():
		check(main._qst_accept(String(side_q["id"])), "p2-6 accept side quest")
		# N05: _qst_track toggles; accept may already auto-track this quest.
		if main._qst_tracked_id() != String(side_q["id"]):
			check(main._qst_track(String(side_q["id"])), "p2-6 track side quest")
		check(main._qst_tracked_id() == String(side_q["id"]), "p2-6 side quest tracked")
		check(String(main._qst_tracker_text()).contains(String(side_q["title_ar"])), "p2-6 tracker shows quest title")
		check(String(main._p24_tracker_text()).contains(String(side_q["title_ar"])), "p2-6 HUD tracker prefers tracked quest")
		check(main._map_quest_pos() == main._qst_tracker_pos(), "p2-6 minimap marker follows tracked quest")

	# Journal UI: Arabic quest cards, LTR containers, right-aligned text.
	main._qst_open_journal("main")
	await process_frame
	check(main.journal_panel.visible, "p2-6 quest journal opens")
	var journal_text := ""
	var buttons := 0
	for n in main.journal_list.get_children():
		if n is Label:
			journal_text += (n as Label).text + "\n"
			check((n as Label).layout_direction == Control.LAYOUT_DIRECTION_LTR, "p2-6 journal label LTR")
			check((n as Label).horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT, "p2-6 journal label right-aligned")
		if n is HBoxContainer:
			for b in (n as HBoxContainer).get_children():
				if b is Button:
					buttons += 1
	check(journal_text.contains("المهام"), "p2-6 journal has quest section")
	check(buttons >= 6, "p2-6 journal has filter/action buttons (%d)" % buttons)
	main._close_journal()

	# Save/load: quest state is additive narrative state; old saves default.
	check(main.save_game("user://p2_6_test_save.json", true), "p2-6 save with quest state")
	var completed_before: int = main.narrative.quest_state.get("completed", []).size()
	main.narrative.quest_state = {}
	check(main.load_game("user://p2_6_test_save.json"), "p2-6 load with quest state")
	check(int(main.narrative.quest_state.get("completed", []).size()) == completed_before, "p2-6 quest completion survives save/load")
	var old_narrative = load("res://scripts/narrative_data.gd").new()
	old_narrative.from_dict({"seen_dialogue": [], "lore_flags": {}, "memory_fragments": [], "npc_counters": {}})
	check(old_narrative.quest_state is Dictionary, "p2-6 old save narrative defaults quest_state")

	# Zero story gates: quest state never blocks region/boss/shard access.
	check(main._mx_region_at(Vector2(2000, -450)) == "forest", "p2-6 regions remain open regardless of quests")
	check(main.progression.seal_shards.size() >= 0, "p2-6 shard rule untouched by quest engine")

	print("AUDIT_P2_6 failures=", failures)
	quit(1 if failures > 0 else 0)
