extends SceneTree
## P0-3: joystick owns exactly one touch index.
## Run: godot --headless --path game -s res://tests/audit_touch_test.gd

var failures := 0
var main_node = null

func _vp(design_pos: Vector2) -> Vector2:
	# P0-7: real touch events arrive in viewport coords; test positions are
	# authored in HUD design coords, so convert like a real finger would.
	if main_node != null and main_node.has_method("_p07_to_viewport"):
		return main_node._p07_to_viewport(design_pos)
	return design_pos

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _touch(index: int, pressed: bool, pos: Vector2) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.pressed = pressed
	e.position = _vp(pos)
	return e

func _drag(index: int, pos: Vector2) -> InputEventScreenDrag:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = _vp(pos)
	return e

func _mouse(pressed: bool, pos: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = _vp(pos)
	return e

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "main scene loads")
	var main = scene.instantiate()
	main_node = main
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "boot completes")
	main.start_new_game()
	main.settings["floating_stick"] = false
	main.memory_card.visible = false
	main.dialogue_box.visible = false
	main.service_open = false
	var base: Vector2 = main.stick_base

	# Finger 0 presses and moves the stick.
	main._unhandled_input(_touch(0, true, base))
	check(main.stick_active, "finger 0 press activates stick")
	check(main.get("stick_touch_index") == 0, "stick tracks finger 0 index")
	main._unhandled_input(_drag(0, base + Vector2(56, 0)))
	check(main.stick_vector.is_equal_approx(Vector2.RIGHT), "finger 0 drag moves stick right")

	# Finger 1 taps attack; its drag/release must not steal or stop the stick.
	var attack_btn: Button = main.touch_buttons["attack"]
	main._unhandled_input(_touch(1, true, attack_btn.position + attack_btn.size * 0.5))
	attack_btn.button_down.emit()
	check(main.touch_attack, "finger 1 attack button down")
	check(main.stick_active and main.stick_vector.is_equal_approx(Vector2.RIGHT), "finger 1 press keeps stick")
	main._unhandled_input(_drag(1, base + Vector2(-56, 0)))
	check(main.stick_vector.is_equal_approx(Vector2.RIGHT), "finger 1 drag ignored by stick")
	main._unhandled_input(_touch(1, false, attack_btn.position + attack_btn.size * 0.5))
	attack_btn.button_up.emit()
	check(not main.touch_attack, "finger 1 attack button up")
	check(main.stick_active and main.get("stick_touch_index") == 0, "finger 1 release does not stop stick")
	check(main.stick_vector.is_equal_approx(Vector2.RIGHT), "finger 1 release keeps stick vector")

	# Finger 2 taps dodge while finger 0 still holds the stick.
	var dodge_btn: Button = main.touch_buttons["dodge"]
	main.dodge_cooldown = 0.0
	main.dodge_timer = 0.0
	main._unhandled_input(_touch(2, true, dodge_btn.position + dodge_btn.size * 0.5))
	dodge_btn.pressed.emit()
	check(main.dodge_timer > 0.0, "finger 2 dodge fires")
	check(main.stick_active and main.stick_vector.is_equal_approx(Vector2.RIGHT), "finger 2 press keeps stick")
	main._unhandled_input(_drag(2, base + Vector2(0, 56)))
	main._unhandled_input(_touch(2, false, dodge_btn.position + dodge_btn.size * 0.5))
	check(main.stick_active and main.stick_vector.is_equal_approx(Vector2.RIGHT), "finger 2 drag/release ignored by stick")

	# Another finger pressing inside the stick area cannot take ownership.
	main._unhandled_input(_touch(1, true, base + Vector2(-40, 0)))
	main._unhandled_input(_drag(1, base + Vector2(-56, 0)))
	main._unhandled_input(_touch(1, false, base + Vector2(-56, 0)))
	check(main.stick_active and main.get("stick_touch_index") == 0, "second finger inside stick cannot steal it")
	check(main.stick_vector.is_equal_approx(Vector2.RIGHT), "second finger inside stick cannot move it")

	# Emulated mouse events cannot clear a touch-owned stick.
	main._unhandled_input(_mouse(true, base + Vector2(-40, 0)))
	main._unhandled_input(_mouse(false, base + Vector2(-40, 0)))
	check(main.stick_active and main.get("stick_touch_index") == 0, "mouse events do not clear touch-owned stick")

	# Owner drag still works; owner release clears.
	main._unhandled_input(_drag(0, base + Vector2(0, -56)))
	check(main.stick_vector.is_equal_approx(Vector2.UP), "finger 0 drag still moves stick up")
	main._unhandled_input(_touch(0, false, base + Vector2(0, -56)))
	check(not main.stick_active and main.stick_vector == Vector2.ZERO, "owner release clears stick")
	check(main.get("stick_touch_index") == -1, "owner release clears touch index")

	# Pause clears ownership.
	main._unhandled_input(_touch(3, true, base))
	main._unhandled_input(_drag(3, base + Vector2(56, 0)))
	main.toggle_pause(true)
	check(not main.stick_active and main.stick_vector == Vector2.ZERO and main.get("stick_touch_index") == -1, "pause clears stick")
	main.toggle_pause(false)

	# Hiding HUD clears ownership.
	main._unhandled_input(_touch(4, true, base))
	main._unhandled_input(_drag(4, base + Vector2(56, 0)))
	main._set_hud_visible(false)
	check(not main.stick_active and main.stick_vector == Vector2.ZERO and main.get("stick_touch_index") == -1, "HUD hide clears stick")
	main._set_hud_visible(true)

	# Focus loss clears ownership.
	main._unhandled_input(_touch(5, true, base))
	main._unhandled_input(_drag(5, base + Vector2(56, 0)))
	main._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not main.stick_active and main.stick_vector == Vector2.ZERO and main.get("stick_touch_index") == -1, "focus loss clears stick")

	# Owner release while a modal service layer is open still clears.
	main._unhandled_input(_touch(6, true, base))
	main._unhandled_input(_drag(6, base + Vector2(56, 0)))
	main.service_open = true
	main._unhandled_input(_touch(6, false, base + Vector2(56, 0)))
	main.service_open = false
	check(not main.stick_active and main.stick_vector == Vector2.ZERO and main.get("stick_touch_index") == -1, "owner release clears stick under modal layer")

	# Desktop mouse stick still works when no touch owns it.
	main._unhandled_input(_mouse(true, base))
	check(main.stick_active, "mouse press activates stick when free")
	var motion := InputEventMouseMotion.new()
	motion.position = _vp(base + Vector2(56, 0))
	main._unhandled_input(motion)
	check(main.stick_vector.is_equal_approx(Vector2.RIGHT), "mouse motion moves free stick")
	main._unhandled_input(_mouse(false, base + Vector2(56, 0)))
	check(not main.stick_active and main.stick_vector == Vector2.ZERO, "mouse release clears mouse stick")

	print("AUDIT_TOUCH failures=", failures)
	quit(1 if failures > 0 else 0)
