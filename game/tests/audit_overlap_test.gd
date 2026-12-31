extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 120: await process_frame
	# Key HUD boxes that must not intersect (backing/panels excluded as containers)
	var boxes := {}
	for pair in [["hp", main.hud_hp_text], ["meter", main.hud_meter_text], ["inv", main.hud_inv], ["status", main.hud_status], ["region", main.hud_region], ["boss_name", main.boss_name_label], ["boss_bar", main.boss_bar_bg]]:
		if pair[1] and pair[1].visible: boxes[pair[0]] = Rect2(pair[1].global_position, pair[1].size)
	var names := boxes.keys()
	for i in names.size():
		for j in range(i + 1, names.size()):
			var a: Rect2 = boxes[names[i]]; var b: Rect2 = boxes[names[j]]
			check(not a.intersects(b), "overlap %s vs %s" % [names[i], names[j]])
	check(main.ctl_hud_backing.size.y <= 134.0, "overlap slim status card height")
	print("AUDIT_OVERLAP failures=", failures)
	quit(1 if failures else 0)
