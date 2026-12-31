extends SceneTree
## P1-2 rendered evidence: journal (from pause) + inventory lore note.

func _init() -> void:
	_run.call_deferred()

func _shot(out_dir: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := out_dir.path_join(name + ".png")
	print("[p12-shot] ", name, " -> ", path, " err=", img.save_png(path), " size=", img.get_size())

func _run() -> void:
	var out_dir := OS.get_environment("BTV_SHOT_DIR")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://").path_join("../shots-p1-2")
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
	for trigger in ["first_ore", "first_craft", "first_fish", "first_shard"]:
		main._narrative_trigger(trigger)
	main.memory_card.visible = false
	main.memory_label.visible = false
	main.toggle_pause(true)
	for _i in range(6):
		await process_frame
	await _shot(out_dir, "01-pause-journal-button")
	main._open_journal()
	for _i in range(6):
		await process_frame
	await _shot(out_dir, "02-journal")
	main._close_journal()
	main.toggle_pause(false)
	main.progression.inventory[main.progression.equipped_weapon] = 1
	main._vs_open_inventory()
	for _i in range(6):
		await process_frame
	await _shot(out_dir, "03-inventory-lore")
	print("[p12-shot] DONE")
	quit(0)
