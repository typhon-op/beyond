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
	# D1 every gear piece in shop pages / buyable
	check(ProgressionData.GEAR_DEF.size() >= 60, "gear defs present")
	main.progression.add_item("seal_fals", 999999)
	var before: int = main.progression.count("armor_tide_archive")
	main._vs_open_gear_shop(6)
	check(main._vs_buy("armor_tide_archive", 100 + 26 * 40), "far gear buyable")
	check(main.progression.count("armor_tide_archive") == before + 1, "far gear granted")
	# D2 +10 > +5 damage, ember fox forge bonus wired (odds path)
	var w = main.progression.equipped_weapon
	main.progression.upgrades[w] = 5
	var d5: int = main.hero_damage()
	main.progression.upgrades[w] = 10
	check(main.hero_damage() > d5, "+10 damage beats +5")
	main.progression.active_pet = "pet_ember_fox"
	check(absf(main._pet_bonus("forge") - 0.05) < 0.001, "ember fox forge bonus")
	# R2 save roundtrip
	main.autosave()
	var hp: int = main.progression.hero_hp
	check(main.load_game(), "save reloads")
	check(main.progression.hero_hp == hp, "save hp preserved")
	print("AUDIT_STAGE67 failures=", failures); quit(1 if failures else 0)
