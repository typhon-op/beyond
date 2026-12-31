extends SceneTree
func _init() -> void: _run.call_deferred()
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var dir := OS.get_environment("BTV_SHOT_DIR")
	if dir == "": dir = ProjectSettings.globalize_path("res://").path_join("../shots-v23")
	DirAccess.make_dir_recursive_absolute(dir)
	print("[shot] ", name, " err=", img.save_png(dir.path_join(name + ".png")), " size=", img.get_size())
func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	main.game_started = true
	main._hide_title()
	main.dialogue_box.visible = false
	main.progression.add_item("armor_void", 1); main.progression.equip_gear("armor_void")
	main.progression.add_item("crown_void", 1); main.progression.equip_gear("crown_void")
	main.progression.add_item("key_lair_forest", 1)
	main.progression.player_pos = main._lair_door_pos("nassaj") + Vector2(0, 120)
	main.hero.position = main.progression.player_pos - Vector2(32, 96)
	main.camera.position = main.progression.player_pos
	main._fr_chunk_manager(true)
	for _i in range(20): await process_frame
	main.dialogue_box.visible = false
	await _shot("lair_door")
	main._lair_try_door("nassaj")
	for _i in range(30): await process_frame
	main.dialogue_box.visible = false
	await _shot("lair_interior")
	main._lair_exit()
	main._hero_screen()
	for _i in range(20): await process_frame
	await _shot("hero_screen")
	quit(0)
