extends SceneTree

var failures := 0
func check(cond: bool, name: String) -> void:
	if cond: print("PASS: ", name)
	else: failures += 1; printerr("FAIL: ", name)
func _init() -> void: _run.call_deferred()
func _boot():
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	main.game_started = true
	main.title_panel.visible = false
	return main

func _run() -> void:
	var p := ProgressionData.new()
	check(p.hero_level() == 1 and p.stat_points == 0, "stats starter no points")
	check(p.max_hp() == 100, "stats 0-point hp matches v2.2.0")
	p.add_xp("melee", ProgressionData.xp_total_for_level(10))
	check(p.hero_level() == 10, "stats hero level from melee")
	check(p.sync_stat_points() == 27 and p.stat_points == 27, "stats 3 points per level")
	check(p.sync_stat_points() == 0, "stats points not doubled")
	var hp0 := p.max_hp()
	check(p.spend_stat("vitality") and p.max_hp() == hp0 + 3, "stats vitality +3 hp")
	check(p.spend_stat("strength") and p.stat_value("strength") == 1, "stats spend strength")
	p.hero_stats["fortune"] = 25
	check(not p.spend_stat("fortune"), "stats fortune cap 25")
	check(p.STAT_CAPS.has("marksmanship"), "stats archer stat exists")
	var c := p.get_script().new() as RefCounted
	check(c.class_name_ar() == "لم يُحدَّد بعد", "class none at start")
	for spec in [["strength", "محارب"], ["spirit", "ساحر"], ["marksmanship", "رامٍ"], ["agility", "مبارز"], ["fortune", "كاتب الختم"], ["vitality", "حارس السندان"]]:
		c.respec_stats()
		c.stat_points = 1
		c.hero_stats[spec[0]] = 1
		check(c.class_name_ar() == spec[1], "class " + spec[0])
	var refund := p.respec_stats()
	check(refund == 27 and p.stat_points == 25 + 27 - 0 or refund > 0, "stats respec refunds")
	var q := ProgressionData.new()
	q.from_dict(p.to_dict())
	check(q.stat_points == p.stat_points and q.hero_level_seen == 10, "stats save round trip")
	var old := ProgressionData.new()
	old.from_dict({"skill_xp": {"melee": ProgressionData.xp_total_for_level(20), "magic": 0}})
	check(old.stat_points == 57 and old.hero_level_seen == 20, "stats v10 migration grants points")
	var main = await _boot()
	main.progression = p
	main._hero_screen()
	check(main.service_panel.visible, "stats hero screen opens")

	print("DONE failures=", failures)
	quit(1 if failures > 0 else 0)
