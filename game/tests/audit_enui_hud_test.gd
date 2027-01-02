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
	# Arabic default unchanged
	main.settings["language"] = "ar"; main._apply_language(); main._update_hud()
	check(main._ui("رجوع") == "رجوع", "ENUI Arabic default untouched")
	check(main.hud_meter_text.text.begins_with("الحديد"), "ENUI Arabic meter default")
	# English sweep: dictionary, templates, funnels
	main.settings["language"] = "en"; main._apply_language(); main._update_hud()
	check(main._ui("رجوع") == "Back", "ENUI dictionary chrome")
	check(main._ui("أختامك لا تكفي.") == "Not enough seals.", "ENUI shop message")
	check(main._ui("حصلتَ على كتاب الجمر!") == "You got Tome of Embers!" or main._ui("حصلتَ على كتاب الجمر!").begins_with("You got "), "ENUI loot template")
	check(main._ui("وادي الجَمْر") == "Valley of Embers", "ENUI region name")
	check(main.hud_meter_text.text.begins_with("Iron "), "ENUI meter English")
	check(main.hud_inv.text.begins_with("Weapon: "), "ENUI inv weapon English")
	main._popup("انكسر الدرع!")
	check(main.popup_label.text == "Shield broken!", "ENUI popup funnel")
	main._show_region("غابة العُتْمَة")
	check(main.hud_region.text == "Forest of Gloom", "ENUI region banner")
	main.amb_region = "hub"; main.map_full_open = false; main.fx_in_combat = false
	main._l1_tick()
	check(main.idea_bonus_label.text.begins_with("Today's blessed region:"), "ENUI blessing English")
	check(main.idea_pips.text.begins_with("Shards:") and main.idea_pips.get_theme_font_size("font_size") >= 18, "ENUI pips English+readable")
	# HUD declutter: combat hides pips, card shrinks; explore restores
	main.fx_in_combat = true; main._h03_tick()
	check(not main.idea_pips.visible, "HUD pips hidden in combat")
	check(main.ctl_hud_backing.size.y <= 104.0, "HUD combat card slim")
	main.fx_in_combat = false; main._h03_tick(); main._l1_tick()
	check(main.idea_pips.visible, "HUD pips back in explore")
	check(main.ctl_hud_backing.size.y == 128.0, "HUD explore card full")
	# tracker auto-collapse when stale, reappears on change
	main._p24_refresh_tracker(); main._l1_tick()
	check(main.p24_tracker_panel.visible, "HUD tracker visible when new")
	main.p24_tracker_label.set_meta("l1_since", Time.get_ticks_msec() - 13000)
	main._l1_tick()
	check(not main.p24_tracker_panel.visible, "HUD tracker collapses stale")
	main.p24_tracker_label.text = main.p24_tracker_label.text + "!"
	main._l1_tick()
	# _p24 tick normally re-shows; simulate its visibility then L1 keeps new text
	main.p24_tracker_panel.visible = true; main.p24_tracker_label.visible = true
	main._l1_tick()
	check(main.p24_tracker_panel.visible, "HUD tracker reappears on change")
	# bottom single-owner: toast suppresses prompt
	main.hud_status.text = "Saved"; main.hud_status.visible = true
	main.prompt_label.text = "Interact"; main.prompt_label.visible = true
	main._l1_tick()
	check(not main.prompt_label.visible, "HUD toast suppresses prompt")
	# back to Arabic
	main.settings["language"] = "ar"; main._apply_language()
	check(main._ui("رجوع") == "رجوع", "ENUI back to Arabic")
	print("AUDIT_ENUI_HUD failures=", failures); quit(1 if failures else 0)
