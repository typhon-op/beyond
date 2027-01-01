extends SceneTree
# R06: forced close / low storage / update migration. Run with isolated HOME.
var failures := 0
func check(cond: bool, name: String) -> void:
	if cond: print("PASS: ", name)
	else: failures += 1; printerr("FAIL: ", name)
func _init() -> void: _run.call_deferred()
func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE); f.store_string(text); f.close()
func _rm(path: String) -> void:
	if FileAccess.file_exists(path): DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
func _clean(main) -> void:
	for p in [main.SAVE_PATH, main.SAVE_BACKUP_PATH, main.SAVE_BACKUP_PATH + "2"]:
		for suf in ["", ".tmp", ".old"]: _rm(p + suf)
	_rm("user://save_future_v99.json")
func _boot():
	var main = load("res://main.tscn").instantiate(); root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	main.game_started = true; main.title_panel.visible = false
	return main
func _run() -> void:
	var main = await _boot()
	_clean(main)
	main.progression.inventory["seal_fals"] = 777
	check(main.save_game(), "R06 baseline save")
	# Forced close mid-write: partial .tmp beside valid main -> main loads.
	_write(main.SAVE_PATH + ".tmp", "{\"version\":11,\"progr")
	check(int(main._read_save(main.SAVE_PATH).progression.inventory.seal_fals) == 777, "R06 partial tmp ignored, main intact")
	# Forced close between renames: main gone, .old valid -> load recovers.
	DirAccess.rename_absolute(ProjectSettings.globalize_path(main.SAVE_PATH), ProjectSettings.globalize_path(main.SAVE_PATH + ".old"))
	_rm(main.SAVE_BACKUP_PATH); _rm(main.SAVE_BACKUP_PATH + "2")
	main.progression.inventory["seal_fals"] = 1
	check(main.load_game() and main.progression.seal_total() == 777, "R06 .old recovered after forced close")
	check(main._vrisk_has_any_save(), "R06 has_any_save sees .old")
	# Truncated/corrupt main -> backup fallback.
	check(main.save_game(), "R06 re-save seeds backup")
	_write(main.SAVE_PATH, "{\"version\":11,\"progression\":{},\"narrative\":{},\"checksum\":\"bad\"}")
	main.progression.inventory["seal_fals"] = 2
	check(main.load_game() and main.progression.seal_total() == 777, "R06 corrupt main falls back to backup")
	# Low storage: tmp path blocked (directory) -> write fails, valid main untouched.
	_clean(main); main.progression.inventory["seal_fals"] = 555; main.save_game()
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(main.SAVE_PATH + ".tmp"))
	main.progression.inventory["seal_fals"] = 999
	check(not main.save_game(), "R06 blocked write reports failure")
	check(int(main._read_save(main.SAVE_PATH).progression.inventory.seal_fals) == 555, "R06 low-storage failure keeps previous save")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(main.SAVE_PATH + ".tmp"))
	# Update migration: v1 minimal + unknown fields load with defaults.
	_clean(main)
	_write(main.SAVE_PATH, JSON.stringify({"version": 1, "progression": {"inventory": {"seal_fals": 42}, "future_field_xyz": 9}, "narrative": {}}))
	check(main.load_game() and main.progression.seal_total() == 42, "R06 v1 save migrates, unknown field ignored")
	check(main.save_game() and main._vrisk_save_version(main.SAVE_PATH) == main.SAVE_VERSION, "R06 migrated save rewritten at current version")
	# Future version: never overwritten silently, archived copy preserved.
	_clean(main)
	var future := JSON.stringify({"version": 99, "progression": {"inventory": {"seal_fals": 31337}}, "narrative": {}})
	_write(main.SAVE_PATH, future)
	check(not main.save_game(main.SAVE_PATH, true), "R06 future save not overwritten")
	check(FileAccess.get_file_as_string(main.SAVE_PATH) == future, "R06 future save bytes preserved")
	check(FileAccess.file_exists("user://save_future_v99.json"), "R06 future save archived")
	# Settings atomic: roundtrip, no tmp left.
	main.settings["music_vol"] = 0.37; main._save_settings()
	check(not FileAccess.file_exists(main.SETTINGS_PATH + ".tmp"), "R06 settings atomic, no tmp left")
	check(absf(float(JSON.parse_string(FileAccess.get_file_as_string(main.SETTINGS_PATH)).music_vol) - 0.37) < 0.001, "R06 settings roundtrip")
	_clean(main)
	print("DONE failures=", failures)
	quit(1 if failures > 0 else 0)
