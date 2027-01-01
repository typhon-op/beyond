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
	# hero screen carries stats/seals (moved off combat HUD)
	main._hero_screen()
	check(main.service_body.text.contains("الأختام"), "H03 hero screen shows seals")
	check(main.service_body.text.contains("قتال"), "H03 hero screen shows skill stats")
	main._vs_close_service()
	# enter combat: only health/meter/potions/boss/buttons remain
	main.fx_in_combat = true
	main._h03_tick()
	check(not main.pol2_status_vbox.visible, "H03 stats/seals card hidden in combat")
	check(not main.idea_bonus_label.visible and not main.hubfix_bonus_pill.visible, "H03 bonus pill hidden in combat")
	check(not main.ui_drawer_toggle.visible, "H03 drawer toggle hidden in combat")
	check(not main.minimap_bg.visible, "H03 minimap hidden in combat")
	check(main.hud_hp_text.visible and main.hud_meter_text.visible, "H03 health+meter stay")
	check(main.hotbar_buttons.size() > 0 and (main.hotbar_buttons[0] as Button).visible, "H03 potion stays")
	check((main.touch_buttons["attack"] as Button).visible, "H03 buttons stay")
	# leave combat: card returns
	main.fx_in_combat = false
	main._h03_tick()
	check(not main.pol2_status_vbox.visible, "H03/L1 stats/seals stay on hero screen after combat")
	print("AUDIT_H03 failures=", failures); quit(1 if failures else 0)
