extends SceneTree
func _init(): _run.call_deferred()
func _run():
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for i in 30: await process_frame
	main.start_new_game()
	main.progression.player_pos = Vector2(400, 470)
	main.hero.position = Vector2(400, 470) - Vector2(32, 96)
	main.camera.position = Vector2(400, 470)
	main.camera.reset_smoothing()
	for i in 40: await process_frame
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://").path_join("../shots-cycle/vf2/02b-hub-north.png"))
	print("[shot] vf2 north done")
	quit()
