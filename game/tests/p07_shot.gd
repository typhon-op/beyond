extends SceneTree
## P0-7 rendered evidence: title + hub at the current window resolution.
## xvfb-run -a -s "-screen 0 1024x768x24" godot --path game --resolution 1024x768 -s res://tests/p07_shot.gd

func _init() -> void:
	_run.call_deferred()

func _shot(out_dir: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := out_dir.path_join(name + ".png")
	print("[p07-shot] ", name, " -> ", path, " err=", img.save_png(path), " size=", img.get_size())

func _run() -> void:
	var out_dir := OS.get_environment("BTV_SHOT_DIR")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://").path_join("../shots-p0-7/4x3")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	for _i in range(600):
		if not main.tf_playing:
			break
		await process_frame
	for _i in range(12):
		await process_frame
	await _shot(out_dir, "01-title")
	main.start_new_game()
	for _i in range(12):
		await process_frame
	await _shot(out_dir, "02-hub")
	print("[p07-shot] DONE viewport=", root.get_visible_rect(), " safe=", main.p07_safe_rect,
		" scale=", main.p07_hud_scale, " offset=", main.p07_hud_offset)
	quit(0)
