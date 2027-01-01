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
	# Arabic default / invalid normalizes to Arabic
	main.settings["language"] = "xx"; main._apply_language()
	check(main._lang() == "ar" and main.continue_btn.text == "متابعة", "R02 Arabic default")
	check(main.setting_controls.has("language"), "R02 language toggle in settings")
	# Toggle to English: core title/settings/help strings switch, choice saved
	main.setting_controls["language"].pressed.emit()
	check(main._lang() == "en" and main.continue_btn.text == "Continue", "R02 English title")
	check(main.setting_controls["fps_label"].text == "Frame Rate" and main.setting_controls["btn_حفظ"].text == "Save", "R02 English settings")
	check(main.p14_title_help_btn.text == "Help" and main.p14_help_body.text.begins_with("Touch:"), "R02 English help")
	var saved = JSON.parse_string(FileAccess.open(main.SETTINGS_PATH, FileAccess.READ).get_as_text())
	check(String(saved.get("language", "")) == "en", "R02 English saved")
	# Toggle back to Arabic
	main.setting_controls["language"].pressed.emit()
	check(main._lang() == "ar" and main.continue_btn.text == "متابعة" and main.p14_help_body.text.begins_with("باللمس"), "R02 back to Arabic")
	print("R02 LANGUAGE DONE failures=", failures)
	quit(1 if failures else 0)
