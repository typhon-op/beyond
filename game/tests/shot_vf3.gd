extends SceneTree
## VF3 verify: hub paths/shrine + forest fog. Xvfb windowed.
var out_dir := ""
func _init() -> void: _run.call_deferred()
func _wait(n: int) -> void:
	for i in range(n): await process_frame
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	print("[vf3shot] ", name, " err=", img.save_png(out_dir.path_join(name + ".png")))
func _run() -> void:
	out_dir = OS.get_environment("BTV_SHOT_DIR")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await _wait(30)
	main.start_new_game()
	await _wait(40)
	main.progression.player_pos = Vector2(400, 560)
	main.hero.position = Vector2(400, 560) - Vector2(32, 96)
	main.camera.position = Vector2(400, 560)
	main.camera.reset_smoothing()
	await _wait(25)
	await _shot("hub-vf3")
	# forest fog: teleport deep forest, let fog alpha ramp
	main.progression.player_pos = Vector2(3400, -900)
	main.hero.position = Vector2(3400, -900) - Vector2(32, 96)
	main.camera.position = Vector2(3400, -900)
	main.camera.reset_smoothing()
	if main.has_method("_fr_chunk_manager"): main._fr_chunk_manager(true)
	await _wait(160)
	await _shot("forest-fog")
	print("[vf3shot] DONE fog_alpha=", main.vf3_fog_alpha)
	quit(0)
