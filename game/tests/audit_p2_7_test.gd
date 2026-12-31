extends SceneTree
## P2-7: replay goals — collection log, boss log, tower modifiers,
## NG+ new attack patterns, 3 offline daily goals (device date).
## Run: godot --headless --path game -s res://tests/audit_p2_7_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "p2-7 main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p2-7 boot ready")
	main.start_new_game()
	main.memory_card.visible = false
	main.dialogue_box.visible = false

	check(main.has_method("_p27_open_goals"), "p2-7 goals menu exists")
	check(main.has_method("_p27_daily_refresh"), "p2-7 daily refresh exists")
	check(main.has_method("_p27_open_goals_count"), "p2-7 open-goals counter exists")
	if failures > 0:
		print("AUDIT_P2_7 failures=", failures)
		quit(1)
		return

	# --- Daily goals: 3, device-date driven, deterministic per date ---
	var today: String = main._p27_today()
	main._p27_daily_refresh(today)
	check(main.progression.daily_goals.size() == 3, "p2-7 three daily goals")
	check(main.progression.daily_date == today, "p2-7 daily date stored")
	var ids_a: Array = []
	for g in main.progression.daily_goals:
		ids_a.append(String(g["id"]))
	main.progression.daily_goals = []
	main.progression.daily_date = ""
	main._p27_daily_refresh(today)
	var ids_b: Array = []
	for g in main.progression.daily_goals:
		ids_b.append(String(g["id"]))
	check(ids_a == ids_b, "p2-7 daily goals deterministic for same date")
	main._p27_daily_refresh("2099-01-01")
	check(main.progression.daily_goals.size() == 3, "p2-7 daily goals reroll next date")
	# Progress + claim pays out once.
	main._p27_daily_refresh(today)
	var g0: Dictionary = main.progression.daily_goals[0]
	var dinars_before: int = main.progression.count("seal_fals")
	main._p27_daily_progress(String(g0["kind"]), String(g0["target"]), int(g0["need"]))
	check(int(main.progression.daily_goals[0]["have"]) >= int(g0["need"]), "p2-7 daily progress recorded")
	check(main._p27_daily_claim(0), "p2-7 daily claim succeeds when complete")
	check(main.progression.count("seal_fals") > dinars_before, "p2-7 daily claim pays seals")
	check(not main._p27_daily_claim(0), "p2-7 daily claim cannot double-pay")

	# --- Collection log: mobs, fish, pets, boss drops ---
	main._p27_note("mob", "crawler")
	main._p27_note("fish", "fish_ash")
	main._p27_note("pet", "pet_ash_pup")
	main._p27_note("bossdrop", "helm_bridge_keeper")
	var col: Dictionary = main._p27_collection_counts()
	check(int(col.get("mob", 0)) >= 1, "p2-7 collection counts mobs")
	check(int(col.get("fish", 0)) >= 1, "p2-7 collection counts fish")
	check(int(col.get("pet", 0)) >= 1, "p2-7 collection counts pets")
	check(int(col.get("bossdrop", 0)) >= 1, "p2-7 collection counts boss drops")
	check(int(col.get("mob_total", 0)) == main.MONSTER_TYPES.size(), "p2-7 collection mob total = MONSTER_TYPES")
	check(int(col.get("pet_total", 0)) == main.P2_PETS.size(), "p2-7 collection pet total = P2_PETS")
	check(int(col.get("fish_total", 0)) >= 5, "p2-7 collection fish total covers fish items")

	# --- Boss log: kills, fastest time, drops seen ---
	main._p27_boss_killed("bridge", 42.0, ["helm_bridge_keeper"])
	main._p27_boss_killed("bridge", 65.0, ["mat_ember_iron"])
	var blog: Dictionary = main.progression.boss_log.get("bridge", {})
	check(int(blog.get("kills", 0)) == 2, "p2-7 boss log counts kills")
	check(absf(float(blog.get("best_sec", 0.0)) - 42.0) < 0.01, "p2-7 boss log keeps fastest time")
	check("helm_bridge_keeper" in blog.get("drops", []), "p2-7 boss log records drops seen")
	check("mat_ember_iron" in blog.get("drops", []), "p2-7 boss log accumulates drops")

	# --- Tower modifiers ---
	check(main.P27_TOWER_MODS.size() >= 3, "p2-7 at least 3 tower modifiers")
	main._p27_tower_set_mod("ember_rain")
	check(main.p27_tower_mod == "ember_rain", "p2-7 tower modifier selected")
	var hp_before: float = 100.0
	var scaled: float = main._p27_tower_hp_scale()
	check(scaled > 1.0, "p2-7 ember_rain modifier raises tower hp scale")
	main._p27_tower_cleared()
	check("ember_rain" in main.progression.tower_mods_done, "p2-7 tower modifier clear recorded")
	check(main.p27_tower_mod == "", "p2-7 tower modifier resets after clear")

	# --- NG+ new attack patterns (not only bigger numbers) ---
	main.progression.rebirth_cycle = 0
	main.bm_step = 0
	main._bm_clear()
	main._bm_spawn("bridge", Vector2(2000, 2000))
	var zones_ng0: int = main.bm_zones.size()
	main._bm_clear()
	main.progression.rebirth_cycle = 1
	main.bm_step = 0
	main._bm_spawn("bridge", Vector2(2000, 2000))
	var zones_ng1: int = main.bm_zones.size()
	main._bm_clear()
	check(zones_ng1 > zones_ng0, "p2-7 NG+ boss pattern adds zones (%d -> %d)" % [zones_ng0, zones_ng1])
	main.progression.rebirth_cycle = 0

	# --- Second session after final boss: >= 4 open goals ---
	if not ("boss_almalik_alsabi" in main.progression.defeated_bosses):
		main.progression.defeated_bosses.append("boss_almalik_alsabi")
	main.progression.resealed = true
	main._p27_daily_refresh("2027-01-01")
	var open_goals: int = main._p27_open_goals_count()
	check(open_goals >= 4, "p2-7 >=4 open goals after final boss (got %d)" % open_goals)

	# --- Menu opens from pause path (service panel) ---
	main._p27_open_goals()
	check(main.service_open, "p2-7 goals menu opens")
	check(main.service_body.text.contains("أهداف"), "p2-7 goals menu shows Arabic goals text")
	main._vs_close_service()

	# --- Save / reload roundtrip ---
	var saved: Dictionary = main.progression.to_dict()
	var fresh = ProgressionData.new()
	fresh.from_dict(saved)
	check(fresh.daily_goals.size() == 3, "p2-7 daily goals survive save/load")
	check(int(fresh.boss_log.get("bridge", {}).get("kills", 0)) == 2, "p2-7 boss log survives save/load")
	check("ember_rain" in fresh.tower_mods_done, "p2-7 tower mods survive save/load")
	check(int(fresh.col_seen.get("mob:crawler", 0)) >= 1, "p2-7 collection survives save/load")
	# Corrupt data sanitized, old save (no keys) migrates empty.
	var old = ProgressionData.new()
	old.from_dict({"hero_name": "حَدّاد الرماد"})
	check(old.daily_goals.is_empty() and old.boss_log.is_empty(), "p2-7 old save migrates with empty replay state")

	print("AUDIT_P2_7 failures=", failures)
	quit(1 if failures > 0 else 0)
