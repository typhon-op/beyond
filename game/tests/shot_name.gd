extends SceneTree
## Name-entry screenshot: xvfb-run godot --path game --resolution 1600x900 -s res://tests/shot_name.gd
var out_dir := ""
func _wait(n: int) -> void:
	for i in range(n):
		await process_frame
func _shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	print("[shot] ", nm, " err=", img.save_png(out_dir.path_join(nm + ".png")))
func _run() -> void:
	out_dir = ProjectSettings.globalize_path("res://").path_join("../shots-hero-name")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await _wait(30)
	main._name_open(false)
	main.name_edit.text = "ليث الرماد"
	main._name_refresh()
	await _wait(15)
	await _shot("01-name-entry")
	main.name_edit.text = "Hero7"
	main._name_refresh()
	await _wait(10)
	await _shot("02-name-rejected")
	main.name_edit.text = "ليث الرماد"
	main._name_confirm()
	await _wait(40)
	await _shot("03-hub-name-hud")
	print("[shot] DONE")
	quit(0)
func _init() -> void:
	_run.call_deferred()
