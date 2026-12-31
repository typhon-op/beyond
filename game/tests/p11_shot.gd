extends SceneTree
## P1-1 inventory screenshots only (fast path, no boss).
## xvfb-run godot --path game --resolution 1600x900 -s res://tests/p11_shot.gd

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var dir := ProjectSettings.globalize_path("res://").path_join("../shots-p1-1-inventory")
	DirAccess.make_dir_recursive_absolute(dir)
	print("[shot] ", name, " err=", img.save_png(dir.path_join(name + ".png")))

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	main.start_new_game()
	for id in main._inv_all_ids():
		main.progression.inventory[id] = maxi(1, main.progression.count(id))
	main.progression.inventory["item_potion"] = 7
	main.progression.inventory["mat_salt"] = 42
	main.progression.equip_gear("armor_frost_iron")
	main.progression.equip_gear("helm_builder")
	main.progression.equip_gear("boots_spikes")
	main.progression.equip_gear("lantern_brass_up")
	main.progression.seal_shards = ["shard_bridge", "shard_darkness"]
	for _i in range(10):
		await process_frame
	main._vs_open_inventory()
	main._inv_select("armor_void")
	for _i in range(10):
		await process_frame
	await _shot("05-inventory-all")
	main.inv_filter = "gear"
	main._inv_refresh()
	main._inv_select("armor_void")
	for _i in range(10):
		await process_frame
	await _shot("06-inventory-gear")
	main.inv_filter = "weapons"
	main._inv_refresh()
	main._inv_select("wpn_void_blade")
	for _i in range(10):
		await process_frame
	await _shot("07-inventory-weapons")
	quit(0)
