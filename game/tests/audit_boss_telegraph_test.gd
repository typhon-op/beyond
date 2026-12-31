extends SceneTree
## Bridge keeper wind-ups: warning matches the hit area and clears afterwards.
var failures := 0

func _check(ok: bool, what: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + what)
	if not ok: failures += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	await process_frame
	main.set_process(false)
	main.set_physics_process(false)
	main._vs_boss_start()
	for spec in [["tele_sweep", "circle", 100.0], ["tele_slam", "circle", 56.0], ["tele_charge", "lane", 0.0]]:
		main.boss["state"] = spec[0]
		main.boss["timer"] = 0.4
		main.boss["tele_dur"] = 0.8
		main.boss["slam_pos"] = main.boss["pos"] + Vector2(80, 0)
		main.boss["charge_dir"] = Vector2.LEFT
		main._vs_tele_sync()
		_check(main.vs_tele.visible and main.vs_tele.kind == spec[1], "%s shows %s" % [spec[0], spec[1]])
		_check(absf(main.vs_tele.progress - 0.5) < 0.01, "%s fill at half" % spec[0])
		if spec[1] == "circle":
			_check(main.vs_tele.radius == spec[2], "%s radius" % spec[0])
	main.boss["state"] = "recover"
	main._vs_tele_sync()
	_check(not main.vs_tele.visible, "warning clears after the hit")
	print("AUDIT_BOSS_TELEGRAPH failures=%d" % failures)
	quit(1 if failures else 0)
