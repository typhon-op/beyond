extends SceneTree
## P1-4: calm HUD (<=8 visible controls at rest), drawer contents,
## bonus pill under minimap, help page from title + pause.
## Run: godot --headless --path game -s res://tests/audit_p1_4_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _rect(c) -> Rect2:
	if c == null or not is_instance_valid(c):
		return Rect2()
	return (c as Control).get_global_rect()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "boot completes")
	await process_frame
	await process_frame

	# --- help from title ---
	var title_help = main.get("p14_title_help_btn")
	check(title_help != null and (title_help as Button).visible, "help button visible on title")
	if title_help != null:
		(title_help as Button).pressed.emit()
		await process_frame
	check(main.get("p14_help_open") == true, "help opens from title")
	var help_body = main.get("p14_help_body")
	var body_text := String((help_body as Label).text) if help_body != null else ""
	check(body_text.contains("باللمس") and body_text.contains("عصا التحكم"), "help lists touch actions")
	check(body_text.contains("بلوحة المفاتيح") and body_text.contains("WASD") and body_text.contains("Esc"), "help lists keyboard actions")
	main._handle_back()
	await process_frame
	check(not main.get("p14_help_open") == true and main.title_panel.visible, "Back closes help, stays on title")

	# --- calm HUD at rest ---
	main.start_new_game()
	await process_frame
	await process_frame
	if main.has_method("_p14_tick"):
		main._p14_tick()
	var rest: Array = []
	if main.ctl_stick_base_rect.visible:
		rest.append("stick")
	for id in ["attack", "dodge", "heavy", "interact", "pause", "save", "swap", "mount", "pet", "tome"]:
		if (main.touch_buttons[id] as Button).visible:
			rest.append(id)
	for i in range(main.hotbar_buttons.size()):
		if (main.hotbar_buttons[i] as Button).visible:
			rest.append("hotbar%d" % i)
	if main.inv_btn_ref.visible:
		rest.append("inventory")
	if main.skills_btn_ref.visible:
		rest.append("skills")
	if main.ui_drawer_toggle.visible:
		rest.append("drawer")
	if main.map_tap_btn != null and main.map_tap_btn.visible and main.map_tap_btn.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		rest.append("minimap_tap")
	print("rest controls: ", rest)
	check(rest.size() <= 8, "at most 8 visible controls at rest (%d)" % rest.size())
	for needed in ["stick", "attack", "dodge", "heavy", "interact", "hotbar0", "drawer"]:
		check(needed in rest, "rest layout keeps " + needed)
	for hidden in ["save", "swap", "mount", "pet", "inventory", "skills", "hotbar1", "hotbar2", "hotbar3"]:
		check(not (hidden in rest), "rest layout hides " + hidden + " in drawer")
	check(not main.ui_drawer_open, "drawer closed by default")

	# --- bonus pill under minimap, no top-HUD overlaps ---
	check(main.idea_bonus_label != null and main.hubfix_bonus_pill != null, "bonus label + pill exist")
	if main.idea_bonus_label != null and main.hubfix_bonus_pill != null:
		var pill := _rect(main.hubfix_bonus_pill)
		var mini := _rect(main.minimap_bg)
		check(pill.position.y >= mini.end.y, "bonus pill under minimap (pill %s minimap %s)" % [pill, mini])
		check(absf(pill.position.x - mini.position.x) <= 2.0, "bonus pill aligned under minimap")
		check(_rect(main.idea_bonus_label).position.y >= mini.end.y, "bonus label under minimap, not top-center banner")
	main._show_region("عَتَبَة الرَّماد")
	var named := {
		"clock": _rect(main.ui_clock_pill),
		"minimap": _rect(main.minimap_bg),
		"status": _rect(main.ctl_hud_backing),
		"region": _rect(main.hud_region_bg),
		"bonus": _rect(main.hubfix_bonus_pill),
	}
	var keys := named.keys()
	for i in range(keys.size()):
		for j in range(i + 1, keys.size()):
			var a: Rect2 = named[keys[i]]
			var b: Rect2 = named[keys[j]]
			check(not a.intersects(b), "no overlap %s / %s" % [keys[i], keys[j]])

	# --- drawer contents ---
	main.ui_drawer_toggle.pressed.emit()
	await process_frame
	if main.has_method("_p14_tick"):
		main._p14_tick()
	check(main.ui_drawer_open and main.ui_drawer_panel.visible, "drawer opens")
	var panel := _rect(main.ui_drawer_panel)
	var drawer_items := {
		"mount": main.touch_buttons["mount"],
		"pet": main.touch_buttons["pet"],
		"save": main.touch_buttons["save"],
		"swap": main.touch_buttons["swap"],
		"inventory": main.inv_btn_ref,
		"skills": main.skills_btn_ref,
		"food": main.hotbar_buttons[1],
		"tome": main.hotbar_buttons[2],
		"lantern": main.hotbar_buttons[3],
		"minimap": main.get("p14_drawer_map_btn"),
	}
	for item_name in drawer_items:
		var c = drawer_items[item_name]
		check(c != null and (c as Control).visible, "drawer shows " + item_name)
		if c != null:
			check(panel.encloses(_rect(c)), "drawer item inside panel: " + item_name)
	var map_btn = main.get("p14_drawer_map_btn")
	if map_btn != null:
		(map_btn as Button).pressed.emit()
		await process_frame
		check(main.map_full_open, "drawer minimap button opens full map")
		main._map_close_full()
	check(not main.ui_drawer_open, "drawer map button closes drawer")
	main.ui_drawer_toggle.pressed.emit()
	await process_frame
	main.ui_drawer_toggle.pressed.emit()
	await process_frame
	if main.has_method("_p14_tick"):
		main._p14_tick()
	check(not main.ui_drawer_open and not main.inv_btn_ref.visible, "drawer closes back to calm HUD")

	# --- help from pause ---
	main.toggle_pause(true)
	await process_frame
	var pause_help = main.get("p14_pause_help_btn")
	check(pause_help != null and (pause_help as Button).visible, "help button visible in pause")
	if pause_help != null:
		(pause_help as Button).pressed.emit()
		await process_frame
	check(main.get("p14_help_open") == true and main.paused, "help opens from pause, game stays paused")
	main._handle_back()
	await process_frame
	check(not main.get("p14_help_open") == true and main.paused and main.pause_panel.visible, "Back closes help, stays in pause")
	main.toggle_pause(false)

	print("AUDIT_P1_4 failures=", failures)
	quit(1 if failures > 0 else 0)

func _init() -> void:
	_run.call_deferred()
