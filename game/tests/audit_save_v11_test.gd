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
	check(main.SAVE_VERSION == 11, "save version 11")
	var p := ProgressionData.new()
	p.add_item("wpn_heartroot_maul", 1); p.add_item("heart_qabid", 2)
	p.add_item("key_lair_forest", 1)
	p.pets_owned = p.PET_IDS.duplicate(); p.active_pet = "pet_cinder_imp"
	p.lair_opened = ["nassaj"]; p.lair_discovered = ["nassaj", "ghawwas"]
	p.visited_regions = ["valley", "waste"]; p.crafted_once = ["food_stuffed_date"]
	p.pet_pity = {"nassaj": 7}
	var q := ProgressionData.new(); q.from_dict(p.to_dict())
	check(q.count("wpn_heartroot_maul") == 1 and q.count("heart_qabid") == 2 and q.count("key_lair_forest") == 1, "v11 new items round trip")
	check(q.pets_owned.size() == 18 and q.active_pet == "pet_cinder_imp", "v11 all 18 pets round trip")
	check(q.lair_opened == ["nassaj"] and q.visited_regions.has("waste") and q.crafted_once.has("food_stuffed_date"), "v11 lair/quest fields round trip")
	check(int(q.pet_pity.get("nassaj", 0)) == 7, "v11 pet pity round trip")
	var old := ProgressionData.new()
	old.from_dict({"inventory": {"wpn_cold_hammer": 1, "armor_void": 1}, "pets_owned": ["pet_ash_pup", "pet_bogus"]})
	check(old.count("armor_void") == 1 and old.pets_owned == ["pet_ash_pup"], "v11 v10 save loads, unknown pet dropped")

	var mig := ProgressionData.new()
	mig.from_dict({"inventory": {"heart_ashgrasper": 3, "heart_qabid": 1}, "bank": {"heart_ashgrasper": 2}})
	check(mig.count("heart_qabid") == 4 and int(mig.bank.get("heart_qabid", 0)) == 2, "B1 heart_ashgrasper migrates/merges to heart_qabid")
	print("DONE failures=", failures)
	quit(1 if failures > 0 else 0)
