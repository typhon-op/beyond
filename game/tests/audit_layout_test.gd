extends SceneTree
## P0-7: expand stretch + real safe-area HUD layout at 16:9, 20:9 and 4:3.
## Run: godot --headless --path game -s res://tests/audit_layout_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)


func _all_game_src() -> String:
	# P3-5: game code split across main.gd + scripts/systems/*.gd
	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var dir := DirAccess.open("res://scripts/systems")
	if dir != null:
		for f in dir.get_files():
			if f.ends_with(".gd"):
				src += "\n" + FileAccess.get_file_as_string("res://scripts/systems/" + f)
	return src

func _init() -> void:
	_run.call_deferred()

func _rect_inside(inner: Rect2, outer: Rect2, eps := 1.5) -> bool:
	return inner.position.x >= outer.position.x - eps \
		and inner.position.y >= outer.position.y - eps \
		and inner.end.x <= outer.end.x + eps \
		and inner.end.y <= outer.end.y + eps

func _rendered_rect(main, c: Control) -> Rect2:
	# Control.get_global_rect() is in HUD design coordinates; the rendered
	# rect applies the CanvasLayer safe-area transform on top of it.
	var r := c.get_global_rect()
	return Rect2(main.p07_hud_offset + r.position * main.p07_hud_scale, r.size * main.p07_hud_scale)

func _check_hud_inside(main, safe: Rect2, label: String) -> void:
	var offenders: Array[String] = []
	for child in main.hud_layer.get_children():
		if not (child is Control):
			continue
		var c := child as Control
		if c.has_meta("p07_fullscreen") and bool(c.get_meta("p07_fullscreen")):
			continue
		# Full-screen dims/overlays and edge vignette bands are allowed to
		# cover the viewport; every interactive/readable HUD control must
		# stay inside the safe rect.
		if c.size.x >= 1590.0 or c.size.y >= 890.0:
			continue
		var r := _rendered_rect(main, c)
		if r.size.x <= 0.0 or r.size.y <= 0.0:
			continue
		if not _rect_inside(r, safe):
			offenders.append("%s %s" % [c.name if c.name != "" else c.get_class(), r])
	check(offenders.is_empty(), "%s: HUD controls inside safe rect %s; offenders=%s" % [label, safe, ", ".join(offenders.slice(0, 8))])

func _run() -> void:
	check(String(ProjectSettings.get_setting("display/window/stretch/aspect", "")) == "expand", "window stretch aspect is expand")
	check(String(ProjectSettings.get_setting("display/window/handheld/orientation", "")) == "landscape", "handheld orientation is landscape (portrait letterbox by design)")
	var src := _all_game_src()
	for hint in ["(R)", "(C)", "(E)", "(I)", "(T)", "(M)", "(Q)", "(L)", "(K)", "(J)"]:
		check(not src.contains(hint), "no keyboard-only hint " + hint + " in Arabic mobile text")

	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "boot completes")
	check(main.has_method("_p07_apply_safe_layout"), "safe-area layout function exists")
	check(main.has_method("_p07_apply_layout_for"), "safe-area layout test hook exists")
	check(main.has_method("_p07_to_design"), "viewport-to-design input conversion exists")
	if not main.has_method("_p07_apply_safe_layout"):
		print("AUDIT_LAYOUT failures=", failures)
		quit(1)
		return
	main.start_new_game()
	await process_frame

	var cases := [
		[Vector2i(1600, 900), Vector2(1600, 900), "16:9"],
		[Vector2i(2400, 1080), Vector2(2000, 900), "20:9"],
		[Vector2i(1024, 768), Vector2(1600, 1200), "4:3"],
		[Vector2i(1080, 2400), Vector2(1600, 3555), "portrait letterbox"],
	]
	for entry in cases:
		root.size = entry[0]
		await process_frame
		await process_frame
		main._p07_apply_safe_layout(true)
		var vp: Rect2 = root.get_visible_rect()
		check(vp.size.is_equal_approx(entry[1]), "%s viewport expands to %s (got %s, no letterbox)" % [entry[2], entry[1], vp.size])
		check(_rect_inside(main.p07_safe_rect, vp), "%s safe rect inside viewport" % entry[2])
		_check_hud_inside(main, main.p07_safe_rect, entry[2])

	check(absf(main.p07_hud_scale - 1.0) < 0.01 and main.p07_hud_offset.y > 1200.0, "portrait letterbox HUD centred vertically, not clipped to top")

	# Synthetic notch: 120 logical px unsafe on the left of a 20:9 viewport.
	var vp20 := Rect2(Vector2.ZERO, Vector2(2000, 900))
	var notch_safe := Rect2(Vector2(120, 0), Vector2(1760, 900))
	main._p07_apply_layout_for(vp20, notch_safe)
	check(main.p07_safe_rect.is_equal_approx(notch_safe), "notch safe rect stored")
	_check_hud_inside(main, notch_safe, "20:9 notch")
	var design_origin: Vector2 = main._p07_to_design(main.p07_hud_offset)
	check(design_origin.is_equal_approx(Vector2.ZERO), "HUD offset maps back to design origin")
	var stick_screen: Vector2 = main.p07_hud_offset + main.stick_base * main.p07_hud_scale
	check(main._p07_to_design(stick_screen).is_equal_approx(main.stick_base), "stick screen position maps to design stick base")
	if main.lt_dim:
		check(_rect_inside(vp20, _rendered_rect(main, main.lt_dim)), "live-title dim covers expanded viewport")
	if main.intro_bg:
		check(_rect_inside(vp20, _rendered_rect(main, main.intro_bg)), "intro background covers expanded viewport")
	if main.tf_bg:
		check(_rect_inside(vp20, _rendered_rect(main, main.tf_bg)), "TYPHON background covers expanded viewport")

	# Joystick input uses viewport coordinates, not raw design coordinates.
	main.settings["floating_stick"] = false
	main.memory_card.visible = false
	main.dialogue_box.visible = false
	main.service_open = false
	var press := InputEventScreenTouch.new()
	press.index = 7
	press.pressed = true
	press.position = stick_screen
	main._unhandled_input(press)
	check(main.stick_active, "stick activates at transformed 20:9 notch position")
	var drag := InputEventScreenDrag.new()
	drag.index = 7
	drag.position = stick_screen + Vector2(56, 0) * main.p07_hud_scale
	main._unhandled_input(drag)
	check(main.stick_vector.is_equal_approx(Vector2.RIGHT), "stick drag vector correct after safe-area transform")
	var release := InputEventScreenTouch.new()
	release.index = 7
	release.pressed = false
	release.position = drag.position
	main._unhandled_input(release)
	check(not main.stick_active, "stick release clears after safe-area transform")

	# GUI picking must follow the CanvasLayer transform: tap the rendered
	# attack button centre in viewport coordinates.
	root.size = Vector2i(2400, 1080)
	await process_frame
	await process_frame
	main._p07_apply_layout_for(vp20, notch_safe)
	var attack_btn: Button = main.touch_buttons["attack"]
	# push_input takes physical screen coordinates; convert logical -> physical.
	var attack_centre := _rendered_rect(main, attack_btn).get_center() * Vector2(root.size) / vp20.size
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	tap.position = attack_centre
	root.push_input(tap)
	await process_frame
	check(main.touch_attack, "attack button tap registers at rendered 20:9 notch position")
	var untap := InputEventMouseButton.new()
	untap.button_index = MOUSE_BUTTON_LEFT
	untap.pressed = false
	untap.position = attack_centre
	root.push_input(untap)
	await process_frame
	check(not main.touch_attack, "attack button release registers at rendered 20:9 notch position")

	root.size = Vector2i(1600, 900)
	await process_frame
	main._p07_apply_safe_layout(true)
	print("AUDIT_LAYOUT failures=", failures)
	quit(1 if failures > 0 else 0)
