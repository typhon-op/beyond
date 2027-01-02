extends SceneTree
## Boss perf regression (2027-01-02): _f2_in_safe_zone rebuilt the
## 41-entry shrine dict per loop iteration (~0.88ms/call, twice per
## active monster per frame) -> boss physics avg 18ms. Cached now.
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
	# semantics unchanged: start + every shrine safe, far point not
	check(main._f2_in_safe_zone(Vector2(400, 680)), "perf start safe")
	var all: Dictionary = main._mx_all_shrines()
	for id in all:
		check(main._f2_in_safe_zone(all[id]["pos"]), "perf shrine safe " + String(id))
	check(not main._f2_in_safe_zone(Vector2(2129, 450)), "perf boss deck not safe")
	check(main.f2_shrine_positions.size() == all.size() + 1, "perf shrine cache built once")
	# timing budget: old body ~1760ms for 2000 calls, cached ~few ms
	var t0 := Time.get_ticks_msec()
	for i in 2000:
		main._f2_in_safe_zone(Vector2(2129, 450))
	var ms := Time.get_ticks_msec() - t0
	print("PERF f2 2000 calls ms=", ms)
	check(ms < 200, "perf f2 2000 calls under 200ms")
	# collision push-out semantics unchanged (flame r34)
	main.progression.player_pos = main.flame_pos + Vector2(10, 0)
	main._resolve_collision()
	check(main.progression.player_pos.distance_to(main.flame_pos) >= 33.9, "perf collision push-out")
	print("AUDIT_BOSS_PERF failures=", failures); quit(1 if failures else 0)
