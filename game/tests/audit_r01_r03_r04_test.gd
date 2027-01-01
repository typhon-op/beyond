extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main = load("res://main.tscn").instantiate(); root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 60: await process_frame
	# R01 difficulty + text
	main.settings["difficulty"] = "story"
	main.progression.hero_hp = 100; main.force_hit = true; main.dodge_timer = 0
	var hp0: int = main.progression.hero_hp
	main.damage_hero(20, 999)
	var story_dmg: int = hp0 - main.progression.hero_hp
	main.settings["difficulty"] = "normal"; main.progression.hero_hp = 100
	main.damage_hero(20, 999)
	check(story_dmg < 100 - main.progression.hero_hp, "R01 story difficulty halves damage")
	main.force_hit = false
	main.settings["text_scale"] = 1.3; main._apply_settings()
	check(main.hud_status.get_theme_font_size("font_size") >= 24, "R01 text scale 1.3")
	main.settings["text_scale"] = 1.0; main._apply_settings()
	# decal persists
	main._cf_telegraph_decal(770001, main.progression.player_pos, 80.0, Color(1,0,0,0.5))
	main._cf_tick(0.016); main._cf_tick(0.016)
	check(main.cf_telegraphs.has(770001), "R01 signature decal persists")
	# R03 bindings
	var has_joy := false
	for e in InputMap.action_get_events("attack"):
		if e is InputEventJoypadButton: has_joy = true
	check(has_joy, "R03 attack joypad bound")
	check(InputMap.has_action("pad_inventory"), "R03 pad inventory action")
	var space_confirm := false
	for e in InputMap.action_get_events("ui_accept"):
		if e is InputEventKey and (e as InputEventKey).keycode == KEY_SPACE: space_confirm = true
	check(not space_confirm, "R03 space not ui_accept")
	# R04
	main.progression.kills = {"crawler": 100}
	var fresh: Array = main._r04_check(true)
	check(fresh.size() >= 2 and "ach_kills_100" in main.progression.achievements_unlocked, "R04 kills unlock")
	check(main._r04_check(true).is_empty(), "R04 no double unlock")
	var d: Dictionary = main.progression.to_dict()
	var p2 = ProgressionData.new(); p2.from_dict(d)
	check("ach_kills_100" in p2.achievements_unlocked, "R04 save roundtrip")
	main._r04_open_achievements()
	check(main.journal_panel.visible and main.journal_list.get_child_count() >= 12, "R04 achievements screen")
	print("AUDIT_R01_R03_R04 failures=", failures); quit(1 if failures else 0)
