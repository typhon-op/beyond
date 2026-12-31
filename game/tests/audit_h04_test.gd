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
	check(main.h04_hero_ring != null and main.h04_hero_ring.visible, "H04 hero ground ring visible")
	check(main.h04_hero_ring.default_color.a >= 0.8 and main.h04_hero_ring.width >= 3.0, "H04 hero ring bright/thick enough")
	# enemy near hero gets a ring
	var m = main.monsters[0]
	m["pos"] = main.progression.player_pos + Vector2(180, 0); m["alive"] = true
	main._h04_tick_rings()
	var mid = (m["poly"] as Node).get_instance_id()
	check(main.h04_rings.has(mid) and (main.h04_rings[mid] as Line2D).visible, "H04 enemy ground ring visible")
	# deepest dusk tint capped, telegraph rim bright
	main.progression.day_time = 22.0
	main._fr_update_daynight(0.0)
	check(main.fr_day_overlay.color.a <= 0.345, "H04 night tint capped at deepest dusk")
	main._cf_telegraph_decal(999001, main.progression.player_pos + Vector2(120, 0), 60.0, Color(0.85, 0.16, 0.10, 0.42))
	var decal = main.cf_telegraphs[999001]
	check(decal.get_child_count() >= 1 and (decal.get_child(0) as Line2D).default_color.a >= 0.9, "H04 telegraph bright rim")
	check(main.fr_clock_label.get_theme_constant("outline_size") >= 6, "H04 HUD text outline")
	check(main.hud_hp_text.get_theme_font_size("font_size") >= 18, "H04 HUD text size readable")
	print("AUDIT_H04 failures=", failures); quit(1 if failures else 0)
