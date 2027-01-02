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
	# Archer progression: 5 bows, strictly rising dmg, all ranged+ammo, top near melee max 64
	var bows := ["wpn_darkwood_bow", "wpn_reed_bow", "wpn_sandglass_bow", "wpn_frost_bow", "wpn_void_bow"]
	var prev := 0
	for id in bows:
		var w: Dictionary = main.WEAPONS.get(id, {})
		check(not w.is_empty() and bool(w.get("ranged", false)) and String(w.get("ammo", "")) == "ammo_arrow", "archer bow ranged+ammo " + id)
		check(int(w.get("dmg", 0)) > prev, "archer bow dmg rises " + id)
		prev = int(w.get("dmg", 0))
	check(prev >= 58, "archer top bow near melee max (%d)" % prev)
	# Craft routes grant + equip each tier bow (mats only, no prior crafts blocking)
	main.progression.inventory["mat_reed"] = 5; main.progression.inventory["mat_salted_copper"] = 2
	main.progression.inventory["armor_marsh_boots"] = 1; main.progression.inventory["armor_salted_copper"] = 1
	check(main._ra_craft_marsh() and main.progression.count("wpn_reed_bow") == 1 and main.progression.equipped_weapon == "wpn_reed_bow", "archer reed bow crafted+equipped")
	main.progression.inventory["mat_palm_wood"] = 4; main.progression.inventory["mat_sandglass"] = 3
	main.progression.inventory["item_water_flask_big"] = 1; main.progression.inventory["armor_shade_cloth"] = 1; main.progression.inventory["wpn_sandglass_sword"] = 1
	check(main._rb_craft_desert() and main.progression.count("wpn_sandglass_bow") == 1, "archer sandglass bow crafted")
	main.progression.inventory["mat_frost_wood"] = 4; main.progression.inventory["mat_ice_crystal"] = 2
	main.progression.inventory["wpn_frost_hammer"] = 1; main.progression.inventory["armor_frost_fur"] = 1
	main.progression.inventory["boots_spikes"] = 1; main.progression.inventory["armor_frost_iron"] = 1
	check(main._rb_craft_heights() and main.progression.count("wpn_frost_bow") == 1, "archer frost bow crafted")
	main.progression.inventory["mat_void_wood"] = 4; main.progression.inventory["mat_void_thread"] = 2
	main.progression.inventory["wpn_void_blade"] = 1
	check(main._rc_craft("throne") and main.progression.count("wpn_void_bow") == 1, "archer void bow crafted")
	check(main.hero_class() == "archer", "archer class follows bow")
	# Arrow crafting: ash wood + cold iron -> 10 arrows
	main.progression.inventory["lantern_brass_up"] = 1; main.progression.inventory["armor_shadow_cloak"] = 1
	main.progression.inventory["mat_poison_herb"] = 0; main.progression.inventory["mat_ash_wood"] = 1; main.progression.inventory["mat_cold_iron_ore"] = 1
	var arrows0: int = main.progression.count("ammo_arrow")
	check(main._ra_craft_forest() and main.progression.count("ammo_arrow") == arrows0 + 10, "archer arrows craftable +10")
	# Old save: new bow ids default 0, owned void bow persists
	var pd = load("res://scripts/progression_data.gd").new()
	pd.from_dict({"inventory": {"wpn_void_bow": 1}, "equipped_weapon": "wpn_void_bow"})
	check(pd.count("wpn_void_bow") == 1 and pd.count("wpn_reed_bow") == 0, "archer bows save/load defaults")
	# Class-skill touch button exists, wired, cooldown disables it
	check(main.touch_buttons.has("class_skill"), "class button exists")
	var cb := main.touch_buttons["class_skill"] as Button
	check(cb != null and cb.size.x >= 48.0 and cb.size.y >= 48.0, "class button touch size")
	main.progression.skill_xp["melee"] = 100000
	main.class_skill_cd = 0.0
	cb.pressed.emit()
	check(main.class_skill_cd > 0.0, "class button triggers try_class_skill")
	for i in 10: await process_frame
	check(cb.disabled, "class button disabled on cooldown")
	main.class_skill_cd = 0.0
	for i in 10: await process_frame
	check(not cb.disabled, "class button re-enabled after cooldown")
	print("AUDIT_ARCHER_CLASSBTN failures=", failures); quit(1 if failures else 0)
