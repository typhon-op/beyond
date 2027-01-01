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
	# every region explore/fight/boss loop exists on disk
	for r in ["hub", "valley", "forest", "marsh", "desert", "heights", "ruins", "throne", "waste"]:
		check(ResourceLoader.exists("res://assets/audio/mus_%s_loop.ogg" % r), "V06 music loop " + r)
		check(ResourceLoader.exists("res://assets/audio/amb_%s_loop.ogg" % r), "V06 ambience loop " + r)
	check(ResourceLoader.exists("res://assets/audio/mus_boss_loop.ogg"), "V06 boss music loop")
	# sfx ids the game actually calls must resolve (heavy was silent)
	check(main.sfx_streams.has("heavy_strike"), "V06 heavy_strike stream loaded")
	check(main.sfx_streams.has("heavy"), "V06 heavy alias resolves (was silent)")
	check(main.sfx_streams.has("footstep"), "V06 footstep stream exists")
	if main.sfx_streams.has("footstep"):
		var fs = main.sfx_streams["footstep"]
		check(fs != null and fs.get_length() > 0.03 and fs.get_length() < 0.6, "V06 footstep short")
	# footstep timer fires while moving, silent while still
	main.hero_moving = true; main.v06_step_timer = 0.0
	var before: int = main.v06_step_count
	main._v06_footstep_tick(0.016)
	check(main.v06_step_count == before + 1, "V06 step fires while moving")
	main.hero_moving = false; main.v06_step_timer = 0.0
	main._v06_footstep_tick(0.016)
	check(main.v06_step_count == before + 1, "V06 no step while still")
	print("AUDIT_V06 failures=", failures); quit(1 if failures else 0)
