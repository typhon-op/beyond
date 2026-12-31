extends SceneTree
## V04 Bridge Keeper: 3 phases, 4+ attacks incl delayed, opening after
## big attack, quench finish, retry <10s. Fight length: competent bot
## ~60s (audit_boss_kill); new player 2-4x slower = 2-4 min target.
var failures := 0
func _check(ok: bool, what: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + what)
	if not ok: failures += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	await process_frame
	main.set_process(false); main.set_physics_process(false)
	main._vs_boss_start()
	main.progression.player_pos = main.boss["pos"] + Vector2(-200, 0)
	# 3 phases by HP thresholds
	for spec in [[0.9, 1], [0.5, 2], [0.2, 3]]:
		main.boss["hp"] = int(main.boss["max_hp"] * spec[0]); main.boss["shield"] = 0
		main._vs_damage_boss(1, true)
		_check(int(main.boss["phase"]) == spec[1], "phase %d at %.0f%% HP" % [spec[1], spec[0] * 100])
	# attacks exist: sweep/slam (p1), toll/charge/delayed slam (p2), rain (p3)
	var src := FileAccess.get_file_as_string("res://scripts/systems/services_ui.gd")
	for atk in ["tele_sweep", "tele_slam", "tele_toll", "tele_charge", "slam_delayed", '"rain"']:
		_check(atk in src, "attack present: " + atk)
	# delayed slam: phase2 slam -> held second slam, then 1.6s opening
	main.boss["phase"] = 2; main.boss["slam_delayed"] = false
	main.boss["state"] = "tele_slam"; main.boss["timer"] = 0.0
	main.boss["slam_pos"] = main.boss["pos"] + Vector2(300, 0)
	main._vs_boss_update(0.01)
	_check(String(main.boss["state"]) == "tele_slam" and float(main.boss["timer"]) >= 1.0, "delayed second slam held >=1s")
	main.boss["timer"] = 0.0
	main._vs_boss_update(0.01)
	_check(String(main.boss["state"]) == "recover" and float(main.boss["timer"]) >= 1.5, "opening >=1.5s after big attack")
	# quench finish: heat marks + heavy breaks boss shield, staggers
	main.boss["phase"] = 3; main.boss["shield"] = 60; main.boss["stagger"] = 0.0
	main.progression.player_pos = main.boss["pos"] + Vector2(-100, 0)
	main.heat_marks = 3
	main._release_heavy()
	_check(main.heat_marks == 0 and int(main.boss["shield"]) == 0 and float(main.boss["stagger"]) >= 2.0, "quench breaks shield + stagger")
	# retry <10s: death respawns at valley shrine, 270px from trigger;
	# hero run speed >=150px/s => <2s run + instant respawn
	main.progression.lit_shrines = ["valley"]
	main.progression.player_pos = main.boss["pos"]
	main._die()
	var d: float = main.progression.player_pos.distance_to(Vector2(2030, 450))
	_check(d < 400.0 and main.progression.hero_hp == main.progression.max_hp(), "retry respawn near arena d=%.0f full HP" % d)
	print("AUDIT_V04_BRIDGE failures=%d" % failures)
	quit(1 if failures else 0)
