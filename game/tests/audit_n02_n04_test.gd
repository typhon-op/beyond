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
	check(main.N02_LINES.size() >= 18, "N02 18 whisper lines")
	check(main._n02_pending() == "", "N02 silent fresh")
	main.progression.seal_shards.append("shard_bridge")
	main.progression.defeated_bosses.append("boss_bridge_keeper")
	check(main._n02_pending() == "whisper_first_bridge", "N02 first bridge line")
	check(main._n02_say("whisper_first_bridge"), "N02 say once")
	check(not main._n02_say("whisper_first_bridge"), "N02 no repeat")
	check(main._n03_reaction_line() != "", "N03 reaction after boss")
	# N04 valley teach
	main.progression.day_time = 10.0; main._v03_update_schedules()
	main.progression.player_pos = main._v03_pos("wahaj")
	check(main._v02_interact() == "v03:wahaj", "N04 wahaj opens")
	var acts: Array = main._n04_wahaj_actions()
	check(acts.size() == 1, "N04 step1 hear story")
	acts[0][1].call()
	check(main._n04_step("valley") == 1, "N04 step1 done")
	acts = main._n04_wahaj_actions()
	check(acts.size() == 2, "N04 teach/refuse choice")
	acts[0][1].call()
	check(main.narrative.lore_flags.get("n04_wahaj_taught", false), "N04 taught flag")
	check(main._n04_step("valley") == 2, "N04 step2 choice done")
	main.narrative.lore_flags["n04_valley_left"] = true
	main._n04_actions("valley")[0][1].call()
	check(main._n04_step("valley") == 3, "N04 step3 callback done")
	check("wahaj" in main.narrative.memory["helped"], "N04 helped recorded")
	check("وَهَج" in main._n03_reaction_line(), "N03 reacts to teaching")
	# N04 forest return
	main.progression.player_pos = main.N04_WEAVER_POS
	check("نَسّاجة" in main._v02_prompt(), "N04 weaver prompt")
	check(main._v02_interact() == "n04:forest", "N04 weaver opens")
	check(main.service_open, "N04 weaver panel")
	# choice via direct flag path: simulate return action by reopening fresh state
	main._vs_close_service()
	check(main._n04_weaver_open() == "n04:forest", "N04 weaver reopen")
	print("AUDIT_N02_N04 failures=", failures); quit(1 if failures else 0)
