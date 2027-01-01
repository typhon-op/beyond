extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _rendered(main, c: Control) -> Rect2:
	var r := c.get_global_rect()
	return Rect2(main.p07_hud_offset + r.position * main.p07_hud_scale, r.size * main.p07_hud_scale)
func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 60: await process_frame
	# Near Bridge Keeper lair door (2250,810): banner shows.
	main.progression.player_pos = Vector2(2250, 900)
	main._f3_lair_banner_tick()
	check(main.f3_lair_banner != null and main.f3_lair_banner.visible, "f3 banner visible near lair door")
	check(main.f3_lair_banner.text.contains("حارس الجسر"), "f3 banner names lair: " + main.f3_lair_banner.text)
	var cases := [
		[Vector2i(1280, 720), "1280x720"],
		[Vector2i(1600, 900), "1600x900"],
		[Vector2i(2400, 1080), "2400x1080"],
	]
	for entry in cases:
		root.size = entry[0]
		await process_frame; await process_frame
		main._p07_apply_safe_layout(true)
		main._f3_lair_banner_tick()
		var vp: Rect2 = root.get_visible_rect()
		var rr := _rendered(main, main.f3_lair_banner_bg)
		check(main.f3_lair_banner_bg.is_visible_in_tree(), "f3 visible " + entry[1])
		check(vp.encloses(rr), "f3 banner inside viewport %s rr=%s vp=%s" % [entry[1], rr, vp])
		check(main.p07_safe_rect.encloses(rr), "f3 banner inside safe %s" % entry[1])
		check(rr.position.y >= 96.0 * main.p07_hud_scale + main.p07_hud_offset.y, "f3 banner under top HUD " + entry[1])
	# Far from any door: hidden.
	main.progression.player_pos = Vector2(400, 680)
	main._f3_lair_banner_tick()
	check(not main.f3_lair_banner.visible, "f3 banner hidden far from lair")
	# Map pin labels clamped inside map inner rect.
	main.progression.lair_discovered = main.BOSS_LAIR.keys()
	main._refresh_map_lair_pins()
	var inside := true
	for p in main.map_lair_pins:
		if p is Label:
			var lr := Rect2(p.position, p.size)
			if not main.MAP_FULL_INNER.encloses(lr): inside = false
	check(inside, "f3 map lair labels clamped inside map")
	print("AUDIT_F3 failures=", failures)
	quit(1 if failures else 0)
