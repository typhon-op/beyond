extends SceneTree
## Painted fight-cycle capture: xvfb-run godot --path game --resolution 1600x900 -s res://tests/pf_shot.gd
var out_dir := ""

func _init() -> void:
	_run.call_deferred()

func _wait(n: int) -> void:
	for i in range(n):
		await process_frame

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	print("[pf-shot] ", name)

func _run() -> void:
	out_dir = ProjectSettings.globalize_path("res://").path_join("../shots-painted-fight")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await _wait(30)
	main.start_new_game()
	await _wait(40)
	main.hero_facing = Vector2.DOWN
	await _wait(6)
	await _shot("01-idle-down")
	main.hero_facing = Vector2.RIGHT
	main.fa_combo = 0; main.fa_combo_window = 0.0
	main._fa_start_attack()
	main.fa_t = 0.12
	await _wait(3)
	await _shot("02-atk1-strike-right")
	main._fa_start_attack()
	main.fa_t = 0.12
	await _wait(3)
	await _shot("03-atk2-backhand-right")
	main.hero_facing = Vector2.LEFT
	main.hero_moving = true; main.hero_anim = 0.13
	await _wait(6)
	await _shot("04-walk-left")
	main.hero_facing = Vector2.DOWN
	main._fa_start_heavy_windup()
	main.fa_t = 0.30
	await _wait(3)
	await _shot("05-heavy-windup-down")
	quit()
