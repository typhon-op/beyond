extends SceneTree
## P3-2 store-kit extra captures: town, full map, dungeon.
## Run windowed under Xvfb like shot_cycle.gd; BTV_SHOT_DIR sets output.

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
	print("[store-shot] ", name, " -> ", path, " err=", err, " size=", img.get_size())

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
		out_dir = ProjectSettings.globalize_path("res://").path_join("../shots-p3-2-store")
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
	main.start_new_game()
	await _wait(10)
	# Town: lantern town centre (بلدة الفوانيس)
	_teleport(main, Vector2(6200, -3600))
	await _wait(16)
	await _shot("08-town")
	# Full world map
	main._map_open_full()
	await _wait(10)
	await _shot("07-map")
	main._map_close_full()
	await _wait(6)
	# Dungeon: mirror cave interior, wave 1
	main.progression.hero_hp = main.progression.max_hp()
	_teleport(main, Vector2(7600, -4800))
	await _wait(12)
	main._fr_dungeon_enter("mirror_cave")
	await _wait(16)
	await _shot("09-dungeon")
	print("[store-shot] DONE")
	quit(0)
