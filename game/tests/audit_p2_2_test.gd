extends SceneTree
## P2-2: 8 rebuilt dungeons — interiors/walls/traps/waves/mini-boss/chest/
## locked exit/emergency escape. Run:
## godot --headless --path game -s res://tests/audit_p2_2_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _alive_count(main) -> int:
	var n := 0
	for m in main.fr_dungeon_monsters:
		if m["alive"]:
			n += 1
	return n

func _kill_wave(main) -> void:
	for m in main.fr_dungeon_monsters.duplicate():
		if m["alive"]:
			main._kill_monster(m)
	main._fr_physics(0.016)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "p2-2 main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p2-2 boot ready")
	main.start_new_game()
	main.fr_event = {}
	main.fr_warden_active = ""
	main.progression.add_item("seal_fals", 5000)

	check(main.FR_DUNGEONS.size() == 8, "p2-2 eight dungeons")
	var families := {}
	var signatures := {}
	for did in main.FR_DUNGEONS:
		var lay: Dictionary = main._p22_layout(did)
		families[String(lay.get("family", ""))] = true
		signatures[String(lay.get("signature", ""))] = true
		check((lay.get("walls", []) as Array).size() >= 4, "p2-2 %s interior walls" % did)
		check((lay.get("traps", []) as Array).size() >= 1, "p2-2 %s traps" % did)
		check((lay.get("waves", []) as Array).size() >= 2, "p2-2 %s at least two waves" % did)
		var mb: Dictionary = lay.get("miniboss", {})
		check(String(mb.get("id", "")) != "" and String(mb.get("type", "")) in main.MONSTER_TYPES and String(mb.get("name_ar", "")) != "", "p2-2 %s mini-boss id/type/name" % did)
		check(not (main.FR_DUNGEONS[did]["reward"] as Dictionary).is_empty(), "p2-2 %s chest loot table non-empty" % did)
	check(families.size() >= 3, "p2-2 at least three layout families (%d)" % families.size())
	check(signatures.size() == 8, "p2-2 no two dungeons share a layout signature")

	# Walk every dungeon end to end.
	for did in main.FR_DUNGEONS:
		main.fr_event = {}
		main.fr_warden_active = ""
		main._vs_close_service()
		main.progression.hero_hp = main.progression.max_hp()
		main.progression.player_pos = main.FR_DUNGEONS[did]["pos"]
		check(main.interact() == "fr_dungeon_" + did and main.fr_dungeon_active == did, "p2-2 %s enter" % did)
		var lay: Dictionary = main._p22_layout(did)
		check(main.fr_dungeon_wave == 1 and _alive_count(main) == (lay["waves"][0] as Array).size(), "p2-2 %s only wave 1 spawned" % did)
		check(not main.fr_dungeon_exit_unlocked, "p2-2 %s exit starts locked" % did)
		# Locked gate refuses normal exit.
		main.progression.player_pos = lay["gate_pos"]
		var locked_result: String = main.interact()
		check(locked_result == "fr_dungeon_locked" and main.fr_dungeon_active == did, "p2-2 %s locked exit refuses" % did)
		main._vs_close_service()
		# Chest refuses before mini-boss dies.
		main.progression.player_pos = lay["chest_pos"]
		check(main.interact() == "fr_dungeon_chest_locked", "p2-2 %s chest locked before mini-boss" % did)
		# Wall collision pushes the hero out of a wall rect.
		var wall: Rect2 = lay["walls"][0]
		main.progression.player_pos = wall.get_center()
		main._p22_resolve_walls()
		check(not wall.grow(-2.0).has_point(main.progression.player_pos), "p2-2 %s wall collision" % did)
		# Waves advance one at a time, then the mini-boss.
		var waves_total: int = (lay["waves"] as Array).size()
		for w in range(waves_total):
			_kill_wave(main)
		check(not main.fr_dungeon_miniboss.is_empty() and bool(main.fr_dungeon_miniboss.get("alive", false)) and bool(main.fr_dungeon_miniboss.get("miniboss", false)), "p2-2 %s mini-boss spawned after waves" % did)
		check(not main.fr_dungeon_exit_unlocked, "p2-2 %s exit still locked during mini-boss" % did)
		var reward_item := String((main.FR_DUNGEONS[did]["reward"] as Dictionary).keys()[0])
		var before: int = main.progression.count(reward_item)
		var clears_before: int = int(main.progression.mx2_dungeon_clears.get(did, 0))
		main._kill_monster(main.fr_dungeon_miniboss)
		main._fr_physics(0.016)
		check(main.fr_dungeon_exit_unlocked, "p2-2 %s exit unlocks after mini-boss dies" % did)
		# Chest grants loot exactly once and records the clear.
		main.progression.player_pos = lay["chest_pos"]
		check(main.interact() == "fr_dungeon_chest", "p2-2 %s chest opens" % did)
		check(main.progression.count(reward_item) > before, "p2-2 %s chest grants loot" % did)
		check(int(main.progression.mx2_dungeon_clears.get(did, 0)) == clears_before + 1, "p2-2 %s clear recorded on chest" % did)
		var after_claim: int = main.progression.count(reward_item)
		check(main.interact() == "fr_dungeon_chest_open" and main.progression.count(reward_item) == after_claim, "p2-2 %s chest cannot double-claim" % did)
		# Unlocked gate exits normally.
		main.progression.player_pos = lay["gate_pos"]
		check(main.interact() == "fr_dungeon_exit" and main.fr_dungeon_active == "", "p2-2 %s unlocked exit works" % did)
		check(main.fr_dungeon_monsters.is_empty(), "p2-2 %s monsters cleaned on exit" % did)

	# Trap actually damages the hero standing in it.
	main.progression.player_pos = main.FR_DUNGEONS["mirror_cave"]["pos"]
	main.interact()
	var trap: Dictionary = main.fr_dungeon_traps[0]
	main.progression.hero_hp = main.progression.max_hp()
	main.progression.player_pos = (trap["rect"] as Rect2).get_center()
	var hp_before: int = main.progression.hero_hp
	main.force_hit = true
	for i in range(200):
		main._p22_tick(0.1)
		if main.progression.hero_hp < hp_before:
			break
	main.force_hit = false
	check(main.progression.hero_hp < hp_before, "p2-2 trap damages hero")

	# Emergency escape from a locked dungeon always works, free.
	check(main.fr_dungeon_active == "mirror_cave" and not main.fr_dungeon_exit_unlocked, "p2-2 emergency setup locked inside")
	check(main._p22_emergency_escape() and main.fr_dungeon_active == "", "p2-2 emergency escape leaves locked dungeon")
	check(main.fr_dungeon_monsters.is_empty(), "p2-2 emergency escape cleans monsters")

	# Death inside a dungeon never soft-locks.
	main.progression.player_pos = main.FR_DUNGEONS["salt_mine"]["pos"]
	main.interact()
	check(main.fr_dungeon_active == "salt_mine", "p2-2 death setup inside dungeon")
	main._die()
	check(main.fr_dungeon_active == "" and main.fr_dungeon_monsters.is_empty(), "p2-2 death exits dungeon cleanly")

	print("AUDIT_P2_2 failures=", failures)
	quit(1 if failures > 0 else 0)
