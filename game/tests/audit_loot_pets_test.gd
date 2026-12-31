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
	var main = await _boot()
	main._lair_boss_loot("bridge", true)
	check(main.progression.count("wpn_crossing_hammer") == 1, "loot first kill signature")
	check(main.progression.count("heart_bridge") >= 1, "loot first kill heart")
	var hearts: int = main.progression.count("heart_bridge")
	main._lair_boss_loot("bridge", true)
	check(main.progression.count("wpn_crossing_hammer") == 1 and main.progression.count("heart_bridge") > hearts, "loot duplicate to hearts")
	main.progression.pet_pity["nassaj"] = 49
	main._lair_boss_loot("nassaj", false)
	check("pet_shadow_owl" in main.progression.pets_owned, "loot pet pity at 50")
	check(main.P2_PETS.size() == 18, "pets 18 total")
	for pid in main.P2_PETS:
		check(main.P2_PETS[pid].has("bonus_kind") and main.P2_PETS[pid].has("attack_kind"), "pet bonus/attack " + pid)
	main.progression.active_pet = "pet_ink_wisp"
	check(main._pet_bonus("xp") == 0.05 and main._pet_bonus("seals") == 0.0, "pet one-active bonus only")
	check(not main._p2_tame_pet("pet_throne_hound"), "pet boss pet not sold in stable")

	print("DONE failures=", failures)
	quit(1 if failures > 0 else 0)
