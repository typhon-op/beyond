extends SceneTree
## P2-1 screenshot evidence: all seven rebuilt towns.
## xvfb-run -a -s "-screen 0 1600x900x24" godot --path game --resolution 1600x900 -s res://tests/shot_p2_1.gd

var out_dir := ""

func _init() -> void:
	_run.call_deferred()

func _wait(n: int) -> void:
	for _i in range(n):
		await process_frame

func _hide_overlays(main) -> void:
	main._vs_close_service()
	main.service_open = false
	for b in main.service_buttons:
		if is_instance_valid(b):
			b.visible = false
	if main.service_panel: main.service_panel.visible = false
	if main.service_title: main.service_title.visible = false
	if main.service_body: main.service_body.visible = false
	if main.heavy_tutorial_card: main.heavy_tutorial_card.visible = false
	main.memory_card.visible = false
	main.dialogue_box.visible = false
	if main.journal_panel: main.journal_panel.visible = false

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := out_dir.path_join(name + ".png")
	var err := img.save_png(path)
	print("[p2-1 shot] ", name, " -> ", path, " err=", err, " size=", img.get_size())

func _run() -> void:
	out_dir = OS.get_environment("BTV_SHOT_DIR")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://").path_join("../shots-p2-1")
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
	main.start_new_game()
	main.memory_card.visible = false
	main.dialogue_box.visible = false
	main.heavy_tutorial_shown = true
	main.shield_hint_shown = true
	main.progression.day_time = 12.0
	main._p21_ensure()
	var towns := ["lantern_town", "salt_market", "reed_port", "mine_village", "well_town", "balcony_outpost", "tide_town"]
	for i in range(towns.size()):
		var tid: String = towns[i]
		var c: Vector2 = main.FR_TOWNS[tid]["pos"]
		main.progression.player_pos = c + Vector2(0, 120)
		main.hero.position = main.progression.player_pos - Vector2(32, 96)
		main.camera.position = c + Vector2(0, 20)
		main.camera.reset_smoothing()
		main._fr_chunk_manager(true)
		main._fr_update_schedules()
		main._p21_tick()
		_hide_overlays(main)
		await _wait(8)
		_hide_overlays(main)
		main.set_process(false)
		main.camera.position = c + Vector2(0, 20)
		await _shot("%02d-%s" % [i + 1, tid])
		main.set_process(true)
	print("[p2-1 shot] DONE")
	quit(0)
