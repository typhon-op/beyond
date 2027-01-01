extends SceneTree
## P1-7: minimum art identity.
## Run: godot --headless --path game -s res://tests/audit_p1_7_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)


func _all_game_src() -> String:
	# P3-5: game code split across main.gd + scripts/systems/*.gd
	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var dir := DirAccess.open("res://scripts/systems")
	if dir != null:
		for f in dir.get_files():
			if f.ends_with(".gd"):
				src += "\n" + FileAccess.get_file_as_string("res://scripts/systems/" + f)
	return src

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "p1-7 main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p1-7 boot ready")
	main.start_new_game()
	main.memory_card.visible = false
	main.dialogue_box.visible = false

	# Canonical identity for all 18 named bosses. Warden entries must come
	# from FR_WARDENS itself; tower entries are checked in the spawn calls.
	var boss_files := {
		"bridge": "btv_boss_haris_aljisr",
		"nassaj": "btv_boss_nassaj_alzill",
		"ghawwas": "btv_boss_alghawwas",
		"marid": "btv_boss_almarid",
		"banna": "btv_boss_albanna",
		"katib": "btv_boss_katib_alahd",
		"seventh": "btv_boss_almalik_alsabi",
		"rootheart": "btv_boss_qalb_aljidhr",
		"proud": "btv_boss_almutakabbir",
		"qabid": "btv_boss_qabid_alramad",
	}
	for key in main.FR_WARDENS:
		boss_files[key] = String(main.FR_WARDENS[key]["file"])
	check(main.BM_DEFS.size() == 18, "p1-7 18 named bosses")
	check(boss_files.size() == 18, "p1-7 boss identity map has 18 entries")
	var unique_files := {}
	var unique_idle_hashes := {}
	var frames := ["idle", "move_1", "move_2", "telegraph", "attack", "hurt", "death_1", "death_2", "death_3"]
	for key in main.BM_DEFS:
		var file := String(boss_files.get(key, ""))
		unique_files[file] = true
		var idle_path := "res://assets/sprites/%s_idle_v04.png" % file
		check(ResourceLoader.exists(idle_path), "p1-7 boss idle exists " + key + " " + file)
		if ResourceLoader.exists(idle_path):
			unique_idle_hashes[FileAccess.get_md5(idle_path)] = true
		for frame in frames:
			var p := "res://assets/sprites/%s_%s_v04.png" % [file, frame]
			check(ResourceLoader.exists(p), "p1-7 boss frame exists " + key + " " + frame)
	check(unique_files.size() == 18, "p1-7 18 bosses map to 18 distinct sprite files (%d)" % unique_files.size())
	check(unique_idle_hashes.size() == 18, "p1-7 18 boss idle images are byte-distinct (%d)" % unique_idle_hashes.size())

	var src := _all_game_src()
	check(src.contains("_p2_vt_boss(\"الملك المتكبّر\", \"btv_boss_almutakabbir_idle_v01\""), "p1-7 tower proud spawns own sprite")
	check(src.contains("_p2_vt_boss(\"قابض الرماد\", \"btv_boss_qabid_alramad_idle_v01\""), "p1-7 tower qabid spawns own sprite")

	# Portraits: one distinct existing portrait per named boss.
	var portrait_paths := {}
	var portrait_hashes := {}
	for key in main.BM_DEFS:
		var p: String = main._boss_portrait_path(String(main.BM_DEFS[key]["name"]))
		portrait_paths[p] = true
		check(p != "" and ResourceLoader.exists(p), "p1-7 portrait exists " + key + " " + p)
		if p != "" and ResourceLoader.exists(p):
			portrait_hashes[FileAccess.get_md5(p)] = true
	check(portrait_paths.size() == 18, "p1-7 18 distinct boss portrait paths (%d)" % portrait_paths.size())
	check(portrait_hashes.size() == 18, "p1-7 18 boss portraits are byte-distinct (%d)" % portrait_hashes.size())

	# Every mob type resolves to its own sprite set. Starter aliases are
	# one-to-one Arabic file names; the three former sharing aliases must be gone.
	var before: int = main.monsters.size()
	var mob_files := {}
	var mob_hashes := {}
	var spawned: Array = []
	for type_id in main.MONSTER_TYPES:
		main._add_monster(type_id, Vector2(30000, 30000) + Vector2(spawned.size() * 160, 0))
		var m: Dictionary = main.monsters[main.monsters.size() - 1]
		spawned.append(m)
		mob_files[String(m["file"])] = true
		var idle_path := "res://assets/sprites/btv_mon_%s_idle_v04.png" % String(m["file"])
		check(ResourceLoader.exists(idle_path), "p1-7 mob idle exists " + type_id + " " + String(m["file"]))
		if ResourceLoader.exists(idle_path):
			mob_hashes[FileAccess.get_md5(idle_path)] = true
		for frame in ["idle", "move_1", "move_2", "telegraph", "hurt", "death"]:
			var p := "res://assets/sprites/btv_mon_%s_%s_v04.png" % [String(m["file"]), frame]
			check(ResourceLoader.exists(p), "p1-7 mob frame exists " + type_id + " " + frame)
	check(main.MONSTER_TYPES.size() == 30, "p1-7 30 mob types")
	check(mob_files.size() == 30, "p1-7 no two mob types share a sprite path (%d/30)" % mob_files.size())
	check(mob_hashes.size() == 30, "p1-7 30 mob idle images are byte-distinct (%d)" % mob_hashes.size())
	check(main.monsters.size() == before + 30, "p1-7 spawned one of every mob type")

	# Facing: horizontal movement flips the renderer; vertical/idle keeps it.
	var fm: Dictionary = spawned[0]
	var fspr := fm["poly"] as Sprite2D
	fm["pos"] = Vector2(31000, 31000)
	main._sync_monster(fm)
	fm["pos"] = Vector2(31040, 31000)
	main._sync_monster(fm)
	check(not fspr.flip_h and fspr.texture.resource_path.contains("_right_v04"), "p1-7 mob moving right faces right")
	var right_x := fspr.position.x
	fm["pos"] = Vector2(31000, 31000)
	main._sync_monster(fm)
	check(not fspr.flip_h and fspr.texture.resource_path.contains("_left_v04"), "p1-7 mob moving left faces left (directional art, no flip)")
	check(absf((fspr.position.x + fspr.texture.get_width() * fspr.scale.x * 0.5) - 31000.0) < 0.01, "p1-7 flipped mob stays feet-centred")
	fm["pos"] = Vector2(31000, 31040)
	main._sync_monster(fm)
	check(fspr.texture.resource_path.contains("_down_v04"), "p1-7 vertical move faces down")
	check(right_x > 31000.0, "p1-7 right-facing anchor sanity")

	# Warden frame wiring + signature attack once per phase.
	check(main.has_method("_p17_sync_warden"), "p1-7 warden frame sync exists")
	check(main.has_method("_p17_warden_signature"), "p1-7 warden signature exists")
	if main.has_method("_p17_sync_warden") and main.has_method("_p17_warden_signature"):
		for key in main.FR_WARDENS:
			main._fr_reset_wardens()
			var b: Dictionary = main.fr_wardens[key]
			var spr := b["spr"] as Sprite2D
			main.fr_warden_active = key
			main.progression.player_pos = b["pos"] + Vector2(220, 0)
			b["state"] = "telegraph"
			main._p17_sync_warden(key)
			check(spr.texture.resource_path.contains("warden_" + key + "_telegraph"), "p1-7 warden telegraph frame " + key)
			b["state"] = "signature"
			main._p17_sync_warden(key)
			check(spr.texture.resource_path.contains("warden_" + key + "_attack"), "p1-7 warden attack frame " + key)
			b["state"] = "idle"
			b["flash"] = 0.1
			main._p17_sync_warden(key)
			check(spr.texture.resource_path.contains("warden_" + key + "_hurt"), "p1-7 warden hurt frame " + key)
			b["flash"] = 0.0
			b["pos"] = b["pos"] + Vector2(-80, 0)
			main._p17_sync_warden(key)
			check(spr.texture.resource_path.contains("_left_v04"), "p1-7 warden moving left faces left " + key)
			b["pos"] = b["pos"] + Vector2(160, 0)
			main._p17_sync_warden(key)
			check(not spr.flip_h and spr.texture.resource_path.contains("_right_v04"), "p1-7 warden moving right faces right " + key)

			# Signature is phase-gated: repeat calls in one phase do not refire.
			main._bm_clear()
			var zones_before: int = main.bm_zones.size()
			var projectiles_before: int = main.projectiles.size()
			check(main._p17_warden_signature(key, 1), "p1-7 signature fires phase 1 " + key)
			check(not main._p17_warden_signature(key, 1), "p1-7 signature does not refire phase 1 " + key)
			check(main._p17_warden_signature(key, 2), "p1-7 signature fires phase 2 " + key)
			check(main._p17_warden_signature(key, 3), "p1-7 signature fires phase 3 " + key)
			check(not main._p17_warden_signature(key, 3), "p1-7 signature does not refire phase 3 " + key)
			check(int(b.get("sig_count", 0)) == 3, "p1-7 signature count is 3 " + key)
			check(main.bm_zones.size() > zones_before or main.projectiles.size() > projectiles_before, "p1-7 signature creates telegraph/projectiles " + key)
			main._bm_clear()
		main.fr_warden_active = ""
		main._fr_reset_wardens()

	print("AUDIT_P1_7 failures=", failures)
	quit(1 if failures > 0 else 0)
