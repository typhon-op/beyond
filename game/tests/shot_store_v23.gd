extends SceneTree
var out_dir := ""
func _init() -> void: _run.call_deferred()
func _wait(n: int) -> void:
	for i in range(n): await process_frame
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := out_dir.path_join(name + ".png")
	print("[shot] ", name, " err=", img.save_png(path), " size=", img.get_size())
func _tp(main, pos: Vector2) -> void:
	main.progression.player_pos = pos
	main.hero.position = pos - Vector2(32, 96)
	main.camera.position = pos
	main.camera.reset_smoothing()
	main._fr_chunk_manager(true)
func _run() -> void:
	out_dir = OS.get_environment("BTV_SHOT_DIR")
	if out_dir == "": out_dir = ProjectSettings.globalize_path("res://").path_join("../shots-store-v23")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	for _i in range(600):
		if not main.tf_playing: break
		await process_frame
	await _wait(12); await _shot("01_title")
	main.start_new_game()
	await _wait(10); await _shot("02_hub")
	_tp(main, Vector2(1180, 470)); await _wait(12)
	main.progression.hero_hp = main.progression.max_hp()
	await _shot("03_combat")
	main.progression.hero_hp = main.progression.max_hp()
	_tp(main, Vector2(2080, 470)); await _wait(12)
	main._vs_boss_start(); await _wait(6); await _shot("04_first_boss")
	_tp(main, Vector2(400, 680)); await _wait(10)
	main._vs_open_inventory(); await _wait(8); await _shot("05_inventory")
	main._vs_close_service(); main._vs_open_skills(); await _wait(8); await _shot("06_skills")
	main._vs_close_service()
	main.progression.lair_discovered.append("nassaj")
	main._map_open_full(); await _wait(8); await _shot("07_world_map")
	main._map_close_full()
	_tp(main, main.FR_TOWNS["lantern_town"]["pos"]); await _wait(14); await _shot("08_town")
	# dungeon interior via existing enter if available
	var did := String(main.FR_DUNGEONS.keys()[0])
	main._fr_dungeon_enter(did); await _wait(14); await _shot("09_dungeon")
	# new-feature team shots
	main._p22_exit()
	main.progression.stat_points = 5
	main._refresh_stat_badge(); main._refresh_npc_quest_marks()
	_tp(main, Vector2(500, 500)); await _wait(10); await _shot("10_hud_badge_npc_mark")
	main._hero_screen(); await _wait(8); await _shot("11_hero_confirm")
	main._vs_close_service()
	main.boss_splash_seen.clear(); main._boss_splash("bridge", false); await _wait(4); await _shot("12_boss_splash")
	print("[shot] DONE")
	quit(0)
