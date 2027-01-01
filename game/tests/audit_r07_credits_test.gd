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
	for i in 30: await process_frame
	# Entries exist: title + pause buttons built by tick.
	check(main.r07_done, "R07 setup done")
	check(main.r07_title_btn != null and main.r07_title_btn.text.contains("الاعتمادات"), "R07 title entry")
	check(main.r07_pause_btn != null, "R07 pause entry")
	# Credits text carries every license source.
	var txt: String = main._r07_credits_text()
	check(txt.contains("TYPHON") and txt.contains("Lucas"), "R07 credits TYPHON/Lucas")
	check(txt.contains("Godot Engine 4.8") and txt.contains("MIT"), "R07 Godot MIT notice")
	check(txt.contains("vinish.dev") and txt.contains("CC BY 4.0"), "R07 vinish CC BY")
	check(txt.contains("Delapouite") and txt.contains("game-icons.net"), "R07 game-icons credit")
	check(txt.contains("chabull"), "R07 chabull credit")
	check(txt.contains("Kenney") and txt.contains("CC0"), "R07 Kenney CC0")
	check(txt.contains("SIL Open Font License"), "R07 OFL full text")
	check(txt.contains("Permission is hereby granted"), "R07 Godot license full text")
	check(txt.length() > 4000, "R07 text substantial (%d chars)" % txt.length())
	# Open/close screen.
	main._r07_open_credits()
	check(main.r07_open and main.r07_panel.visible and main.r07_scroll.visible, "R07 screen opens")
	check(main.r07_body.text == txt, "R07 body shows credits text")
	main._handle_back()
	check(not main.r07_open and not main.r07_panel.visible, "R07 Back closes credits first")
	main._r07_open_credits()
	main._r07_close_credits()
	check(not main.r07_open, "R07 close button path")
	print("R07 CREDITS TEST DONE failures=", failures)
	quit(1 if failures > 0 else 0)
