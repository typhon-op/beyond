extends SceneTree
## P2-2 screenshots: cave / ruin / foundry interiors, mini-boss + chest.
## Run windowed under Xvfb, BTV_SHOT_DIR sets output dir.

var out_dir := ""

func _wait(n: int) -> void:
	for i in range(n):
		await process_frame

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := out_dir.path_join(name + ".png")
	var err := img.save_png(path)
	print("[p22-shot] ", name, " -> ", path, " err=", err, " size=", img.get_size())

func _run() -> void:
	out_dir = OS.get_environment("BTV_SHOT_DIR")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://").path_join("../shots-p2-2")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	for _tf_i in range(600):
		if not main.tf_playing:
			break
		await process_frame
	main.start_new_game()
	main.heavy_tutorial_shown = true
	main.shield_hint_shown = true
	await _wait(10)
	var shots := [["mirror_cave", "01-cave-wave1"], ["tide_archive", "02-ruin-wave1"], ["foundry_heart", "03-foundry-wave1"]]
	for pair in shots:
		main.progression.player_pos = main.FR_DUNGEONS[pair[0]]["pos"]
		main.interact()
		# Stand mid-room so walls/traps/wave are in frame.
		var arena: Rect2 = main.FR_DUNGEONS[pair[0]]["arena"]
		main.progression.player_pos = arena.position + Vector2(arena.size.x * 0.30, arena.size.y * 0.5)
		main.hero.position = main.progression.player_pos - Vector2(32, 96)
		main.camera.position = main.progression.player_pos
		await _wait(14)
		if main.memory_card: main.memory_card.visible = false
		await _shot(pair[1])
		main._p22_emergency_escape()
		await _wait(6)
	# Mini-boss + unlocked chest/gate.
	main.progression.player_pos = main.FR_DUNGEONS["root_cave"]["pos"]
	main.interact()
	for _w in range(3):
		for m in main.fr_dungeon_monsters.duplicate():
			if m["alive"]:
				main._kill_monster(m)
		main._fr_physics(0.016)
	var lay: Dictionary = main._p22_layout("root_cave")
	main.progression.player_pos = (lay["miniboss_pos"] as Vector2) + Vector2(-260, 60)
	main.hero.position = main.progression.player_pos - Vector2(32, 96)
	main.camera.position = main.progression.player_pos
	await _wait(14)
	if main.memory_card: main.memory_card.visible = false
	if main.heavy_tutorial_card: main.heavy_tutorial_card.visible = false
	await _shot("04-miniboss")
	main._kill_monster(main.fr_dungeon_miniboss)
	main._fr_physics(0.016)
	main.progression.player_pos = (lay["chest_pos"] as Vector2) + Vector2(-160, 40)
	main.hero.position = main.progression.player_pos - Vector2(32, 96)
	main.camera.position = main.progression.player_pos
	await _wait(14)
	await _shot("05-chest-unlocked")
	quit(0)

func _init() -> void:
	_run.call_deferred()
