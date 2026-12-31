extends SceneTree
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	var a := OS.get_cmdline_user_args()
	if a.size() >= 3:
		main.progression.player_pos = Vector2(float(a[0]), float(a[1]))
		if main.hero: main.hero.position = main.progression.player_pos
	for i in 90: await process_frame
	var out := a[2] if a.size() >= 3 else "/tmp/hub.png"
	root.get_texture().get_image().save_png(out)
	print("SHOT ", out)
	quit()
