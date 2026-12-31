extends SceneTree
## Minimap polish verify: hub minimap + fullscreen world map (Xvfb windowed).
func _init() -> void:
	_run.call_deferred()
func _wait(n: int) -> void:
	for i in range(n): await process_frame
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var dir := ProjectSettings.globalize_path("res://").path_join("../shots-cycle/map")
	DirAccess.make_dir_recursive_absolute(dir)
	print("[shot] ", name, " err=", img.save_png(dir.path_join(name + ".png")))
func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await _wait(30)
	main.start_new_game()
	main.hero_facing = Vector2(0.7, -0.7).normalized()
	await _wait(40)
	await _shot("01-hub-minimap")
	main._map_open_full()
	await _wait(20)
	await _shot("02-fullscreen-map")
	print("[shot] DONE")
	quit(0)
