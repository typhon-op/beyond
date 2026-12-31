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
	for i in 60: await process_frame
	main.attack_timer = 0.5; main.try_attack()
	check(main.attack_buffer > 0.0 and main.attack_buffer <= 0.15, "K01 attack buffered")
	main.meter = 0.0; main.try_heavy()
	check(main.heavy_buffer > 0.0, "K01 heavy buffered")
	main.paused = true; main._idea_tick()
	check(main.attack_buffer == 0.0 and main.heavy_buffer == 0.0, "K01 buffers cleared on pause")
	main.paused = false
	main._slowmo(0.35, 220); main._slowmo(0.08, 55)
	check(Engine.time_scale <= 0.08, "K02 deepest scale wins")
	main.hero_dead = true; main._idea_tick()
	check(Engine.time_scale == 1.0, "K02 time restored on death")
	main.heat_marks=2; main._release_heavy(); check(main.heat_marks==0, "K05 quench spends marks")
	print("AUDIT_BUFFER failures=", failures); quit(1 if failures else 0)
