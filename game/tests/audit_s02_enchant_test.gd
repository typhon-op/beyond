extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var pd = load("res://scripts/progression_data.gd").new()
	var rng := RandomNumberGenerator.new(); rng.seed = 42
	var counts := {"common":0,"rare":0,"legendary":0}
	for i in 2000:
		var e: Dictionary = pd.roll_enchant(rng)
		counts[e["rarity"]] += 1
		if not (e["stat"] in pd.ENCHANT_STATS): check(false, "S02 stat valid")
	print("S02 rarity counts ", counts)
	check(counts["common"] > 1300 and counts["common"] < 1700, "S02 common ~75%")
	check(counts["rare"] > 250 and counts["rare"] < 550, "S02 rare ~20%")
	check(counts["legendary"] > 40 and counts["legendary"] < 180, "S02 legendary ~5%")
	# old vs new choice: keep old until apply
	pd.apply_enchant(pd.equipped_weapon, {"stat":"damage","rarity":"common","value":2})
	check(pd.enchant_bonus("damage") == 2, "S02 damage bonus worn")
	var old_text: String = pd.enchant_text_ar(pd.enchantments[pd.equipped_weapon])
	check("ضرر" in old_text, "S02 old text ar")
	pd.apply_enchant(pd.equipped_weapon, {"stat":"health","rarity":"legendary","value":40})
	check(pd.enchant_bonus("damage") == 0 and pd.enchant_bonus("health") == 40, "S02 replace choice")
	check(pd.max_hp() >= 140, "S02 health in max_hp")
	pd.add_item("armor_bridge_ash",1)
	pd.apply_enchant("armor_bridge_ash", {"stat":"defence","rarity":"rare","value":4})
	check(pd.enchant_bonus("defence") == 4, "S02 defence bonus")
	# save/load + old save
	var pd2 = load("res://scripts/progression_data.gd").new()
	pd2.from_dict(pd.to_dict())
	check(pd2.enchant_bonus("health") == 40, "S02 save/load")
	var pd3 = load("res://scripts/progression_data.gd").new()
	pd3.from_dict({})
	check(pd3.enchantments.is_empty(), "S02 old save empty")
	print("S02 DONE failures=", failures)
	quit(1 if failures > 0 else 0)
