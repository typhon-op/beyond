extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main = load("res://main.tscn").instantiate(); root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 30: await process_frame
	# N04: 7 regions, full 3-step flow each (choice A even, B odd)
	check(main.N04_STORIES.size() == 7, "N04 seven regions")
	for idx in range(main.N04_STORIES.size()):
		var st: Dictionary = main.N04_STORIES[idx]
		var id := String(st["id"])
		check(main._n04_step(id) == 0, "N04 %s starts step0" % id)
		if id != "valley":
			main.progression.player_pos = st["pos"]
			check(main._n04_nearest(main.progression.player_pos) == id, "N04 %s prompt nearest" % id)
			check(main._v02_interact() == "n04:" + id, "N04 %s opens" % id)
			main._vs_close_service()
		main._n04_actions(id)[0][1].call() # step1 hear
		check(main._n04_step(id) == 1, "N04 %s step1" % id)
		var acts: Array = main._n04_actions(id)
		check(acts.size() == 2, "N04 %s choice" % id)
		acts[idx % 2][1].call() # step2 choice
		check(main._n04_step(id) == 2, "N04 %s step2" % id)
		check(main._n04_choice(id) == ("a" if idx % 2 == 0 else "b"), "N04 %s choice saved" % id)
		check(main.n04_result_spawned.get(id, false), "N04 %s visible result" % id)
		check(main._n04_actions(id).is_empty(), "N04 %s callback waits" % id)
		main.progression.player_pos = (st["pos"] as Vector2) + Vector2(600, 0)
		main._n02_tick(0.1)
		check(main.narrative.lore_flags.get("n04_%s_left" % id, false), "N04 %s left area" % id)
		main._n04_actions(id)[0][1].call() # step3 callback
		check(main._n04_step(id) == 3, "N04 %s step3 done" % id)
		check(main._n04_actions(id).is_empty(), "N04 %s no repeat reward" % id)
	check("wahaj" in main.narrative.memory["helped"], "N04 helped recorded")
	# throne erase (choice B) removes a helped deed for real
	var helped_before: int = main.narrative.memory["helped"].size()
	main.narrative.lore_flags["n04_throne_step"] = 1
	main._n04_choose("throne", "b")
	check(main.narrative.lore_flags.has("n04_throne_erased"), "N04 throne erased deed")
	check(main.narrative.memory["helped"].size() == helped_before - 1, "N04 erased from helped")
	# result refresh after simulated load
	main._n04_refresh_results()
	check(main.n04_result_sprites["marsh"].visible, "N04 result visible after refresh")
	# legacy migration
	main.narrative.lore_flags.erase("n04_forest_step")
	main.narrative.lore_flags["n04_thread_done"] = true
	check(main._n04_step("forest") == 3, "N04 legacy forest migrates")
	# N05 journal chronicle
	main.progression.defeated_bosses.append("boss_almarid")
	main.progression.defeated_bosses.append("boss_bridge_keeper")
	main.narrative.memory["boss_kill_class"]["boss_almarid"] = "archer"
	main.narrative.memory["deaths"] = 4
	main.narrative.memory["deaths_by_boss"]["boss_almarid"] = 3
	main.progression.lw_mercy = 25
	var lines: Array = main._n05_story_lines()
	var text := "\n".join(lines)
	check(text.contains("المارِد") and text.contains("حارس الجسر"), "N05 boss names")
	check(text.find("المارِد") < text.find("حارس الجسر"), "N05 boss order preserved")
	check(text.contains("رامٍ"), "N05 kill class")
	check(not text.contains("boss_"), "N05 no raw ids")
	check(text.contains("ما تغيّر"), "N05 what changed section")
	main._qst_open_journal("story")
	check(main.journal_panel.visible, "N05 story tab opens")
	var jtext := ""
	var accept_btns := 0
	for n in main.journal_list.get_children():
		if n is Label: jtext += (n as Label).text + "\n"
		if n is HBoxContainer:
			for b in n.get_children():
				if b is Button and (b as Button).text in ["اقبل", "تتبّع"]: accept_btns += 1
	check(jtext.contains("ما حدث"), "N05 journal shows chronicle")
	check(accept_btns == 0, "N05 no accept/track forcing")
	main._close_journal()
	# untrack toggle
	var qid := ""
	for q in main._qst_all():
		if main._qst_state(String(q["id"])) == "available":
			qid = String(q["id"]); break
	if qid != "":
		main._qst_accept(qid) # may auto-track on accept (player chose it)
		if main._qst_tracked_id() != qid:
			main._qst_track(qid)
		check(main._qst_tracked_id() == qid, "N05 track set")
		main._qst_track(qid)
		check(main._qst_tracked_id() == "", "N05 untrack toggle")
	# N06 ending pages from snapshot
	var snap: Dictionary = main._n06_snapshot()
	var pages: Array = main._n06_ending_pages("fallen", snap)
	check(pages.size() == 4, "N06 fallen 4 pages")
	var ptext := "\n".join(pages)
	check(ptext.contains("المارِد"), "N06 snapshot first boss")
	check(ptext.contains("الساقط"), "N06 fallen title page")
	check(main._n06_ending_pages("resealed", snap).size() == 4, "N06 resealed pages")
	check(main._n06_ending_pages("steadfast", snap).size() == 4, "N06 steadfast pages")
	for pg in pages:
		check(String(pg).length() <= 420, "N06 page fits panel")
	# integration: eat clears bosses but scene snapshot keeps them
	main.progression.first_choice_title = ""
	var cyc: int = main.progression.rebirth_cycle
	check(main._rc_tree_choice(true) == "fallen", "N06 tree eat returns fallen")
	check(main.progression.rebirth_cycle == cyc + 1, "N06 cycle+1")
	check(main.progression.defeated_bosses.is_empty(), "N06 bosses cleared NG+")
	check(main.service_open, "N06 ending scene open")
	check(main.first_choice_title if false else main.progression.first_choice_title == "الساقط", "N06 first title")
	main._vs_close_service()
	print("AUDIT_N04_N06 failures=", failures); quit(1 if failures else 0)
