extends SceneTree
## N01: NarrativeData.memory (deaths/deaths_by_boss/boss_kill_class/helped/
## whisper_heard) — defaults, old-save, JSON roundtrip, hooks, separation.
## No whisper lines (storage only). Run:
## godot --headless --path game -s res://tests/audit_n01_memory_test.gd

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
	# Fresh defaults.
	var n := NarrativeData.new()
	check(int(n.memory["deaths"]) == 0 and (n.memory["deaths_by_boss"] as Dictionary).is_empty()
		and (n.memory["boss_kill_class"] as Dictionary).is_empty()
		and (n.memory["helped"] as Array).is_empty()
		and (n.memory["whisper_heard"] as Array).is_empty(), "n01 fresh memory defaults empty")

	# Recorders: deaths (+boss), first-kill class kept, helped dedup/empty.
	n.record_death()
	n.record_death("boss_bridge_keeper")
	n.record_death("boss_bridge_keeper")
	check(int(n.memory["deaths"]) == 3, "n01 deaths counted (%d)" % int(n.memory["deaths"]))
	check(int(n.memory["deaths_by_boss"].get("boss_bridge_keeper", 0)) == 2, "n01 deaths_by_boss counted")
	n.record_boss_kill("boss_bridge_keeper", "melee")
	n.record_boss_kill("boss_bridge_keeper", "mage") # echo re-kill must not rewrite
	n.record_boss_kill("", "mage")
	check(String(n.memory["boss_kill_class"].get("boss_bridge_keeper", "")) == "melee"
		and (n.memory["boss_kill_class"] as Dictionary).size() == 1, "n01 boss_kill_class first kill only")
	n.record_helped("traveler_healed")
	n.record_helped("traveler_healed")
	n.record_helped("")
	n.record_helped("rasif")
	check(n.memory["helped"] == ["traveler_healed", "rasif"], "n01 helped dedup + empty ignored")

	# Save/load roundtrip through real JSON (numbers come back as float).
	n.memory["whisper_heard"] = ["whisper_example_id"] # storage only, no lines
	var parsed: Dictionary = JSON.parse_string(JSON.stringify(n.to_dict()))
	var m := NarrativeData.new()
	m.from_dict(parsed)
	check(int(m.memory["deaths"]) == 3
		and int(m.memory["deaths_by_boss"].get("boss_bridge_keeper", 0)) == 2
		and String(m.memory["boss_kill_class"].get("boss_bridge_keeper", "")) == "melee"
		and m.memory["helped"] == ["traveler_healed", "rasif"]
		and m.memory["whisper_heard"] == ["whisper_example_id"], "n01 JSON save/load roundtrip")

	# Old save: no memory key at all -> defaults, other fields intact.
	var old := NarrativeData.new()
	old.from_dict({"seen_dialogue": ["x"], "lore_flags": {"a": true}})
	check(int(old.memory["deaths"]) == 0 and (old.memory["helped"] as Array).is_empty()
		and old.seen_dialogue == ["x"], "n01 old save defaults")

	# Corrupt/partial memory sanitized, never crashes.
	var bad := NarrativeData.new()
	bad.from_dict({"memory": {"deaths": -5, "deaths_by_boss": {"b": 2.0, "c": "x", "": 3},
		"boss_kill_class": {"b": "archer", "c": 7}, "helped": ["a", "a", "", 3],
		"whisper_heard": "nope"}})
	check(int(bad.memory["deaths"]) == 0
		and bad.memory["deaths_by_boss"] == {"b": 2}
		and bad.memory["boss_kill_class"] == {"b": "archer"}
		and bad.memory["helped"] == ["a"]
		and (bad.memory["whisper_heard"] as Array).is_empty(), "n01 corrupt memory sanitized")

	# Separation: progression never reads narrative/memory.
	var prog_src := FileAccess.get_file_as_string("res://scripts/progression_data.gd")
	check(not prog_src.contains("narrative.") and not prog_src.contains(".memory[")
		and not prog_src.contains("record_death") and not prog_src.contains("record_helped")
		and not prog_src.contains("record_boss_kill"), "n01 progression never reads memory")

	# Hooks wired at existing points (source check across split files).
	var src := ""
	var dir := DirAccess.open("res://scripts/systems")
	for f in dir.get_files():
		if f.ends_with(".gd"):
			src += FileAccess.get_file_as_string("res://scripts/systems/" + f) + "\n"
	check(src.contains("narrative.record_death(_n01_active_boss_id())"), "n01 _die hook wired")
	check(src.count("narrative.record_boss_kill(") == 7, "n01 boss kill hooks x7 (%d)" % src.count("narrative.record_boss_kill("))
	check(src.contains("narrative.record_helped(flag)") and src.contains("narrative.record_helped(String(def.get(\"npc\""),
		"n01 helped hooks (event + quest) wired")

	# Runtime: _die increments, active-boss resolution, boss kill + helped.
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "n01 boot ready")
	main.start_new_game()
	check(int(main.narrative.memory["deaths"]) == 0, "n01 new game deaths 0")
	check(main._n01_active_boss_id() == "", "n01 no boss active at start")
	main.boss_active = true
	main.boss["alive"] = true
	check(main._n01_active_boss_id() == "boss_bridge_keeper", "n01 active bridge boss resolved")
	main._die()
	check(int(main.narrative.memory["deaths"]) == 1
		and int(main.narrative.memory["deaths_by_boss"].get("boss_bridge_keeper", 0)) == 1,
		"n01 _die increments deaths + deaths_by_boss")
	main._die()
	check(int(main.narrative.memory["deaths"]) == 2, "n01 second death counted (no boss)")
	# Boss kill class via real bridge die path (equipped weapon -> hero_class).
	main.boss_active = true
	main.boss["alive"] = true
	var expected_class: String = main.hero_class()
	check(expected_class in ["melee", "mage", "archer", "duelist", "seal_scribe", "anvil_warden"], "n01 hero_class valid (%s)" % expected_class)
	main._vs_boss_die()
	check(String(main.narrative.memory["boss_kill_class"].get("boss_bridge_keeper", "")) == expected_class,
		"n01 bridge kill records class")
	# Helped via real event reward path.
	main._fr_event_reward(0, "", 0, "traveler_healed")
	check("traveler_healed" in main.narrative.memory["helped"], "n01 traveler_healed records helped")
	# Full save dict carries memory.
	var save_mem: Dictionary = main.narrative.to_dict().get("memory", {})
	check(int(save_mem.get("deaths", -1)) == 2, "n01 memory present in narrative save dict")

	print("AUDIT_N01_MEMORY failures=", failures)
	quit(1 if failures > 0 else 0)
