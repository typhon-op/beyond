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
	check(bool(main.WEAPONS["wpn_darkwood_bow"].get("ranged", false)) and float(main.WEAPONS["wpn_darkwood_bow"]["range"]) >= 300.0, "K07 bow ranged")
	main.progression.add_item("wpn_darkwood_bow", 1)
	main.progression.equipped_weapon = "wpn_darkwood_bow"
	main.progression.inventory["ammo_arrow"] = 0
	main.attack_timer = 0.0
	check(not main.try_attack() and main.projectiles.is_empty(), "K07 no ammo no shot")
	# locked target at range
	var m = null
	for x in main.monsters:
		if x["alive"]: m = x; break
	check(m != null, "K07 target exists")
	m["pos"] = main.progression.player_pos + Vector2(260, 0)
	main.hero_facing = Vector2.RIGHT
	main._cf_set_lock({"kind": "monster", "ref": m})
	main.progression.inventory["ammo_arrow"] = 3
	main.attack_timer = 0.0
	var hp0 := int(m["hp"])
	check(main.try_attack(), "K07 shot fired")
	check(main.progression.count("ammo_arrow") == 2, "K07 ammo consumed")
	check(main.projectiles.size() == 1 and bool(main.projectiles[0].get("bow", false)), "K07 arrow projectile")
	check((main.projectiles[0]["vel"] as Vector2).x > 500.0, "K07 aimed at locked target")
	main.force_hit = true
	for i in 90:
		await process_frame
		if int(m["hp"]) < hp0: break
	check(int(m["hp"]) < hp0, "K07 arrow hits from range")
	# old save: bow kept, starter arrows granted, ammo persists
	var pd = load("res://scripts/progression_data.gd").new()
	pd.from_dict({"inventory": {"wpn_darkwood_bow": 1}, "equipped_weapon": "wpn_darkwood_bow"})
	check(pd.count("wpn_darkwood_bow") == 1 and pd.equipped_weapon == "wpn_darkwood_bow", "K07 old save keeps bow")
	check(pd.count("ammo_arrow") == 20, "K07 old save starter arrows")
	var pd2 = load("res://scripts/progression_data.gd").new()
	pd2.from_dict(pd.to_dict())
	check(pd2.count("ammo_arrow") == 20, "K07 ammo saves/loads")
	print("AUDIT_BOW failures=", failures); quit(1 if failures else 0)
