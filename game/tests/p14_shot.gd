extends SceneTree
## P1-4 screenshots: calm hub rest, drawer open, help from title, help from pause.
## Run windowed under Xvfb, BTV_SHOT_DIR sets output dir.

var out_dir := ""

func _wait(n: int) -> void:
	for i in range(n):
		await process_frame

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := out_dir.path_join(name + ".png")
	var err := img.save_png(path)
	print("[p14-shot] ", name, " -> ", path, " err=", err, " size=", img.get_size())

func _run() -> void:
	out_dir = OS.get_environment("BTV_SHOT_DIR")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://").path_join("../shots-p1-4")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	for _tf_i in range(600):
		if not main.tf_playing:
			break
		await process_frame
	await _wait(12)
	main._p14_open_help()
	await _wait(6)
	await _shot("01-title-help")
	main._p14_close_help()
	main.start_new_game()
	await _wait(14)
	await _shot("02-hub-rest")
	main.ui_drawer_open = true
	main._p14_tick()
	await _wait(6)
	await _shot("03-hub-drawer")
	main.ui_drawer_open = false
	main.toggle_pause(true)
	await _wait(6)
	main._p14_open_help()
	await _wait(6)
	await _shot("04-pause-help")
	quit(0)

func _init() -> void:
	_run.call_deferred()
