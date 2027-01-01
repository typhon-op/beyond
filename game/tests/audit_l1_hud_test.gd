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
	for i in 90: await process_frame
	# L1: key HUD text >=24 design px (~11-12sp on 2400x1080 6-inch phone)
	check(main.hud_hp_text.get_theme_font_size("font_size") >= 24, "L1 HP text readable")
	check(main.hud_meter_text.get_theme_font_size("font_size") >= 18, "L1 meter text readable")
	check(main.hud_status.get_theme_font_size("font_size") >= 24, "L1 status text readable")
	check(main.prompt_label.get_theme_font_size("font_size") >= 24, "L1 prompt text readable")
	check(main.boss_name_label.get_theme_font_size("font_size") >= 24, "L1 boss name readable")
	# declutter: stats/materials/name off card, on hero screen
	check(not main.pol2_status_vbox.visible, "L1 stats/materials card hidden")
	check(not main.name_hud_label.visible, "L1 name pill hidden")
	main._hero_screen()
	check(main.service_body.text.contains("موادك"), "L1 hero screen shows materials")
	check(main.service_body.text.contains("الأختام"), "L1 hero screen shows seals")
	main._vs_close_service()
	# goal banner: 24px, full alpha on change, fades after 5s
	main._p24_refresh_tracker()
	main._l1_tick()
	check(main.p24_tracker_label.get_theme_font_size("font_size") >= 24, "L1 goal banner readable")
	check(main.p24_tracker_label.modulate.a > 0.9, "L1 goal banner full alpha when new")
	main.p24_tracker_label.set_meta("l1_since", Time.get_ticks_msec() - 6000)
	main._l1_tick()
	check(main.p24_tracker_label.modulate.a < 0.6, "L1 goal banner fades after 5s")
	# combat still health/meter/potions/buttons
	main.fx_in_combat = true
	main._h03_tick()
	check(main.hud_hp_text.visible and main.hud_meter_text.visible, "L1 health+meter in combat")
	check((main.hotbar_buttons[0] as Button).visible, "L1 potion in combat")
	check(not main.pol2_status_vbox.visible, "L1 stats stay off combat HUD")
	print("AUDIT_L1 failures=", failures); quit(1 if failures else 0)
