extends SceneTree
## Screenshot inspect-fix cycle harness (Lucas: team must SEE the game).
## Run windowed under Xvfb (NOT --headless, dummy renderer captures black):
##   xvfb-run -a -s "-screen 0 1600x900x24" godot --path game --resolution 1600x900 -s res://tests/shot_cycle.gd
## Output dir from env BTV_SHOT_DIR (default ../shots-cycle relative to project).

var out_dir := ""

func _init() -> void:
	_run.call_deferred()

func _wait(n: int) -> void:
	for i in range(n):
		await process_frame

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := out_dir.path_join(name + ".png")
	var err := img.save_png(path)
	print("[shot] ", name, " -> ", path, " err=", err, " size=", img.get_size())

func _teleport(main, pos: Vector2) -> void:
	main.progression.player_pos = pos
	main.hero.position = pos - Vector2(32, 96)
	main.camera.position = pos
	main.camera.reset_smoothing()
	if main.has_method("_fr_chunk_manager"):
		main._fr_chunk_manager(true)

func _run() -> void:
	out_dir = OS.get_environment("BTV_SHOT_DIR")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://").path_join("../shots-cycle")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	for _tf_i in range(600):
		if not main.tf_playing: break
		await process_frame
	await _wait(12)
	await _shot("01-title")
	main.start_new_game()
	await _wait(10)
	await _shot("02-hub")
	# combat: valley monsters + a world drop showing the item
	_teleport(main, Vector2(1180, 470))
	await _wait(12)
	main.progression.hero_hp = main.progression.max_hp()
	if main.has_method("_td_spawn_drop"):
		main._td_spawn_drop("wpn_storm_sword", 1, Vector2(1330, 560))
		main._td_spawn_drop("gem_ember", 3, Vector2(1040, 570))
	await _wait(6)
	await _shot("03-combat")
	# boss: bridge keeper arena (healed, capture before it kills the hero)
	main.progression.hero_hp = main.progression.max_hp()
	_teleport(main, Vector2(2080, 470))
	await _wait(12)
	if main.has_method("_vs_boss_start"):
		main._vs_boss_start()
	await _wait(10)
	await _shot("04-boss")
	# menus: inventory, skills, pause/settings
	_teleport(main, Vector2(400, 680))
	await _wait(10)
	main._vs_open_inventory()
	await _wait(8)
	await _shot("05-inventory")
	main._vs_close_service()
	main._vs_open_skills()
	await _wait(8)
	await _shot("06-skills")
	main._vs_close_service()
	main.toggle_pause(true)
	await _wait(8)
	await _shot("07-pause-settings")
	print("[shot] DONE")
	quit(0)
