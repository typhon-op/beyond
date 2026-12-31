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
	check(main._upgrade_odds(0)==1.0 and main._upgrade_odds(3)==0.7 and main._upgrade_odds(6)==0.4 and main._upgrade_odds(9)==0.2, "S01 odds table")
	var w = main.progression.equipped_weapon
	main.progression.add_item("mat_cold_iron_ore",99); main.progression.add_item("mat_ember_iron",99); main.progression.add_item("seal_fals",99999)
	main.progression.upgrades[w]=5
	check(not main._vs_upgrade_weapon(0.99), "S01 failure at +6")
	check(int(main.progression.upgrades[w])==5 and int(main.progression.upgrade_fails[w])==1, "S01 level kept pity++")
	main.progression.upgrade_fails[w]=5
	check(main._vs_upgrade_weapon(0.99), "S01 pity guarantees")
	check(int(main.progression.upgrades[w])==6, "S01 pity level up")
	var d = main.progression.to_dict()
	check(d.has("upgrade_fails"), "S01 fails saved")
	print("AUDIT_UPGRADE failures=",failures); quit(1 if failures else 0)
