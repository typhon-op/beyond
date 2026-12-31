extends SceneTree
## P2-6 quest journal screenshot (local evidence only).
## xvfb-run -a -s "-screen 0 1600x900x24" godot --path game --resolution 1600x900 -s res://tests/shot_p2_6.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var out_dir := ProjectSettings.globalize_path("res://").path_join("../shots-p2-6")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	main.start_new_game("سيف الدين")
	main._qst_accept("main_01_awakening")
	main._qst_event("talk", "rasif", 1)
	main._qst_accept("main_02_cold_iron")
	main._qst_track("main_02_cold_iron")
	for _i in range(12):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_dir.path_join("01-quest-tracker.png"))
	main._qst_open_journal("main")
	for _i in range(12):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_dir.path_join("02-quest-journal.png"))
	print("[shot] P2-6 DONE")
	quit(0)
