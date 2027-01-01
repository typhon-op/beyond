extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var pd = load("res://scripts/progression_data.gd").new()
	check(pd.SET_DEFS.size() == 15, "S04 15 sets")
	# every set has 4 slots available
	for set_id in pd.SET_DEFS:
		var slots := {}
		for id in pd.GEAR_DEF:
			if pd.gear_set(id) == set_id: slots[pd.gear_slot(id)] = true
		check(slots.size() == 4, "S04 set %s 4 slots" % set_id)
	var d0: int = pd.defence()
	pd.add_item("armor_bridge_ash", 1); pd.add_item("helm_bridge_keeper", 1)
	check(pd.set_count("valley") == 2 and pd.set_active("valley", 2), "S04 2pc active")
	check(pd.set_defence_bonus() == 3, "S04 2pc +3 defence")
	pd.add_item("boots_bridge_ash", 1); pd.add_item("trinket_anchor_chip", 1)
	check(pd.set_count("valley") == 4 and pd.set_defence_bonus() == 6, "S04 4pc +6 defence")
	check(pd.defence() == d0 + 6 + 4 + 3 + 2 + 6, "S04 defence includes set bonus")
	check("4/4" in pd.worn_sets_ar(), "S04 UI text worn set")
	# mixed / alternate piece
	pd.add_item("armor_marid", 1); pd.equip_gear("armor_marid")
	check(pd.set_count("valley") == 3 and not pd.set_active("valley", 4), "S04 mixed breaks 4pc")
	pd.add_item("armor_shade_cloth", 1); pd.equip_gear("armor_shade_cloth")
	check(pd.set_count("desert") == 1, "S04 alternate counts")
	# old save: equipped ids only, derived sets
	var d: Dictionary = pd.to_dict()
	var pd2 = load("res://scripts/progression_data.gd").new()
	pd2.from_dict(d)
	check(pd2.set_count("desert") == 1, "S04 old-save derived")
	print("S04 DONE failures=", failures)
	quit(1 if failures > 0 else 0)
