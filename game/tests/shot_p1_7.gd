extends SceneTree
## P1-7 screenshot evidence. Run windowed under Xvfb, not --headless:
## xvfb-run -a -s "-screen 0 1600x900x24" godot --path game --resolution 1600x900 -s res://tests/shot_p1_7.gd

var out_dir := ""

func _init() -> void:
	_run.call_deferred()

func _wait(n: int) -> void:
	for i in range(n):
		await process_frame

func _hide_overlays(main) -> void:
	main._vs_close_service()
	main.service_open = false
	for b in main.service_buttons:
		if is_instance_valid(b): b.visible = false
	if main.service_panel: main.service_panel.visible = false
	if main.service_title: main.service_title.visible = false
	if main.service_body: main.service_body.visible = false
	if main.heavy_tutorial_card: main.heavy_tutorial_card.visible = false
	main.memory_card.visible = false
	main.dialogue_box.visible = false

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := out_dir.path_join(name + ".png")
	var err := img.save_png(path)
	print("[p1-7 shot] ", name, " -> ", path, " err=", err, " size=", img.get_size())

func _teleport(main, pos: Vector2) -> void:
	main.progression.player_pos = pos
	main.hero.position = pos - Vector2(32, 96)
	main.camera.position = pos
	main.camera.reset_smoothing()
	main._fr_chunk_manager(true)

func _run() -> void:
	out_dir = OS.get_environment("BTV_SHOT_DIR")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://").path_join("../shots-p1-7")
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
	_hide_overlays(main)
	await _wait(10)

	# Four wardens in their arenas, signature telegraphs visible.
	var shots := [
		["02-warden-nebula-signature", "nebula"],
		["03-warden-salt-signature", "salt"],
		["04-warden-anvil-signature", "anvil"],
		["05-warden-drowned-signature", "drowned"],
	]
	for entry in shots:
		var key := String(entry[1])
		main._fr_reset_wardens()
		var b: Dictionary = main.fr_wardens[key]
		_teleport(main, b["pos"] + Vector2(-260, 90))
		main.progression.hero_hp = main.progression.max_hp()
		main.fr_warden_active = key
		main.boss_bar_bg.visible = true
		main.boss_bar.visible = true
		main.boss_name_label.visible = true
		main.boss_name_label.text = String(main.FR_WARDENS[key]["name_ar"])
		main._bm_clear()
		main._p17_warden_signature(key, 1)
		_hide_overlays(main)
		await _wait(4)
		_hide_overlays(main)
		main.set_process(false)
		main.camera.position = b["pos"] + Vector2(-70, 30)
		main.boss_name_label.text = String(main.FR_WARDENS[key]["name_ar"])
		await _shot(String(entry[0]))
		main.set_process(true)
		main._bm_clear()

	# The three formerly-aliased mobs, left-facing and right-facing rows.
	main._fr_reset_wardens()
	main.fr_warden_active = ""
	main.boss_bar.visible = false
	main.boss_bar_bg.visible = false
	main.boss_name_label.visible = false
	for m0 in main.monsters:
		if is_instance_valid(m0.get("spr")): (m0["spr"] as Sprite2D).visible = false
	var base := Vector2(1180, 470)
	_teleport(main, base + Vector2(-260, 120))
	var types := ["haris_alarchive", "qadi_ghariq", "haris_albawwar"]
	for i in range(types.size()):
		for row in range(2):
			var pos := base + Vector2(i * 210, row * 170 - 80)
			main._add_monster(types[i], pos)
			var m: Dictionary = main.monsters[main.monsters.size() - 1]
			m["state"] = "chase"
			main._sync_monster(m)
			m["pos"] = pos + Vector2(-42 if row == 0 else 42, 0)
			main._sync_monster(m)
	_hide_overlays(main)
	await _wait(4)
	_hide_overlays(main)
	main.set_process(false)
	main.camera.position = base + Vector2(210, 0)
	await _shot("06-mobs-facing-left-right")
	print("[p1-7 shot] DONE")
	quit(0)
