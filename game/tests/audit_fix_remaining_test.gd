extends SceneTree
var failures := 0
func check(cond: bool, name: String) -> void:
	if cond: print("PASS: ", name)
	else: failures += 1; printerr("FAIL: ", name)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	main.game_started = true
	main.title_panel.visible = false
	# signature heart upgrade
	main.progression.add_item("wpn_crossing_hammer", 1)
	main.progression.equipped_weapon = "wpn_crossing_hammer"
	main.progression.add_item("heart_bridge", 2)
	main.progression.add_item("seal_fals", 500)
	check(main._upgrade_signature(), "sig heart upgrade +0->+1")
	check(int(main.progression.upgrades.get("wpn_crossing_hammer", 0)) == 1, "sig tier stored")
	check(main.progression.count("heart_bridge") == 1, "sig heart consumed")
	check(main._sig_forge_label().contains("+1"), "sig forge label")
	main.progression.upgrades["wpn_crossing_hammer"] = 5
	check(not main._upgrade_signature(), "sig max +5 refused")
	# Z6
	check(main._z6_multiplier("canyon", true) == 3.0, "z6 crossing hammer canyon heavy")
	check(main._z6_multiplier("canyon", false) == 1.0, "z6 needs heavy")
	main.progression.add_item("wpn_diver_spear", 1)
	main.progression.equipped_weapon = "wpn_diver_spear"
	check(main._z6_multiplier("balcony") == 3.0, "z6 bellringer balcony")
	main.progression.add_item("wpn_anvil_hammer", 1)
	main.progression.equipped_weapon = "wpn_anvil_hammer"
	check(main._z6_rod_charge(), "z6 anvil rod charge")
	main.progression.add_item("wpn_tide_hammer", 1)
	main.progression.equipped_weapon = "wpn_tide_hammer"
	var objs: Array = main.fr_weak_objects.get("waste_deep", [])
	if not objs.is_empty():
		main.progression.player_pos = objs[0]["pos"] + Vector2(300, 0)
		check(main._z6_light_brazier_from_range(), "z6 tide brazier from range")
		check(bool(objs[0]["lit"]), "z6 brazier lit")
	else:
		check(false, "z6 waste_deep objects exist")
	# boss splash: first shows, echo skips, repeat skips
	check(main._boss_splash("bridge", false), "splash first shows")
	check(main.boss_splash_panel.visible and main.boss_splash_label.text.contains("حارس الجسر"), "splash text")
	check(not main._boss_splash("bridge", false), "splash once per session")
	check(not main._boss_splash("nassaj", true), "splash echo skips")
	main._fix_remaining_tick(2.3)
	check(not main.boss_splash_panel.visible, "splash hides after timer")
	# NPC ! mark: rasif has available quest at fresh state
	check(main._npc_quest_available("rasif"), "npc quest available rasif")
	main._refresh_npc_quest_marks()
	check(main.npc_quest_marks.has("rasif") and (main.npc_quest_marks["rasif"] as Label).visible, "npc ! mark visible")
	# full-map lair pins discovered only
	main.progression.lair_discovered.clear(); main.progression.lair_opened.clear()
	check(main._map_lair_pin_keys().is_empty(), "map pins none before discovery")
	main.progression.lair_discovered.append("nassaj")
	check(main._map_lair_pin_keys() == ["nassaj"], "map pin discovered only")
	main._refresh_map_lair_pins()
	check(main.map_lair_pins.size() == 2, "map pin nodes built")
	# hero confirm step + badge
	main.progression.stat_points = 3
	main.hero_pending_stats = {"strength": 2}
	var before: int = main.progression.stat_value("strength")
	main._hero_screen()
	check(main.progression.stat_value("strength") == before, "hero pending not applied before confirm")
	main._vs_close_service()
	# simulate confirm path logic used by button
	for kk in main.hero_pending_stats:
		for _i in range(int(main.hero_pending_stats[kk])):
			main.progression.spend_stat(String(kk))
	main.hero_pending_stats.clear()
	check(main.progression.stat_value("strength") == before + 2, "hero confirm applies")
	main.progression.stat_points = 2
	main._refresh_stat_badge()
	check(main.stat_badge.visible and main.stat_badge.text.contains("2"), "hud stat badge")
	# pet bonuses un-proxied helpers
	main.progression.active_pet = "pet_well_toad"
	main.pet_flask_ready = true
	check(not main._pet_flask_consume(), "pet flask free first use")
	check(main._pet_flask_consume(), "pet flask second use consumes")
	main.progression.active_pet = "pet_lantern_moth"
	check(main._pet_bonus("lantern") > 0.0, "pet lantern bonus")
	main.progression.active_pet = "pet_salt_gecko"
	check(main._pet_bonus("thirst") > 0.0, "pet thirst bonus")
	main.progression.active_pet = "pet_reed_heron"
	check(main._pet_bonus("fishing") > 0.0, "pet fishing bonus")
	print("DONE failures=", failures)
	quit(1 if failures > 0 else 0)
