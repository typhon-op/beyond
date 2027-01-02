extends SceneTree
## Reference-improve slice A: 6 derived classes, pet synergy, per-skill
## cooldowns, triple_shot hitting 3. Class is derived from weapon family
## (+ worn armor weight for blunt), never saved.
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var pd = load("res://scripts/progression_data.gd").new()
	var classes := ["melee", "mage", "archer", "duelist", "seal_scribe", "anvil_warden"]
	check(pd.CLASS_DEFS.size() == 6, "classes8 six classes")
	# Derivation matrix (save-safe: weapon family + armor weight only)
	check(pd.class_for_weapon("magic", false) == "mage", "classes8 staff mage")
	check(pd.class_for_weapon("piercing", true) == "archer", "classes8 bow archer")
	check(pd.class_for_weapon("slashing", false) == "duelist", "classes8 slashing duelist")
	check(pd.class_for_weapon("piercing", false) == "seal_scribe", "classes8 spear seal_scribe")
	check(pd.class_for_weapon("blunt", false, "heavy") == "anvil_warden", "classes8 blunt+heavy anvil_warden")
	check(pd.class_for_weapon("blunt", false, "leather") == "melee", "classes8 blunt+leather warrior")
	check(pd.class_for_weapon("blunt", false, "cloth") == "melee", "classes8 blunt+cloth warrior")
	check(pd.class_for_weapon("blunt", false) == "melee", "classes8 blunt no armor warrior")
	# Worn armor drives it when weight not passed (hero_class path)
	pd.add_item("armor_frost_iron", 1) # heavy, auto-equips into empty slot
	check(pd.worn_weight() == "heavy" and pd.class_for_weapon("blunt", false) == "anvil_warden", "classes8 worn heavy derives anvil_warden")
	pd.unequip_gear("armor")
	check(pd.class_for_weapon("blunt", false) == "melee", "classes8 unequip heavy back to warrior")
	# Skills 5/15/30, perk choice of 2, class stat, per-skill cooldowns
	var stats := {"melee": "strength", "mage": "spirit", "archer": "marksmanship", "duelist": "agility", "seal_scribe": "fortune", "anvil_warden": "vitality"}
	for cls in classes:
		check(String(pd.CLASS_DEFS[cls]["stat"]) == stats[cls], "classes8 %s stat %s" % [cls, stats[cls]])
		check(pd.class_skills(cls, 4).is_empty(), "classes8 %s none before 5" % cls)
		check(pd.class_skills(cls, 5).size() == 1, "classes8 %s skill at 5" % cls)
		check(pd.class_skills(cls, 15).size() == 2, "classes8 %s skill at 15" % cls)
		check(pd.class_skills(cls, 30).size() == 3, "classes8 %s skill at 30" % cls)
		for lvl in [5, 15, 30]:
			check(pd.class_perk_choices(cls, lvl).size() == 2, "classes8 %s perk choice 2 at %d" % [cls, lvl])
		for skill in pd.class_skills(cls, 30):
			check(float(pd.CLASS_SKILL_CD.get(skill, 0.0)) > 0.0, "classes8 cd defined %s" % skill)
			check(pd.class_skill_name_ar(cls, skill) != "", "classes8 skill named %s" % skill)
	check(pd.CLASS_SKILL_CD["whirlwind"] != pd.CLASS_SKILL_CD["veil_dance"], "classes8 cooldowns are per-skill")
	# Pet synergy: -1s with an active pet, floor 2s, none without
	pd.active_pet = ""
	check(pd.class_skill_cooldown("crescent_cut") == 6.0, "classes8 cd no pet")
	pd.active_pet = "pet_ash_pup"
	check(pd.class_skill_cooldown("crescent_cut") == 5.0, "classes8 pet synergy -1s")
	check(pd.class_skill_cooldown("warden_guard") == 13.0, "classes8 pet synergy long cd")
	pd.active_pet = ""
	# Save safety: no class field saved; old-save dict loads and remaps
	check(not pd.to_dict().has("hero_class") and not pd.to_dict().has("class"), "classes8 class not saved")
	var old = load("res://scripts/progression_data.gd").new()
	old.from_dict({"inventory": {"wpn_cold_sword": 1, "armor_frost_iron": 1}, "equipped_weapon": "wpn_cold_sword", "equipped_armor": "armor_frost_iron"})
	check(old.class_for_weapon("slashing", false) == "duelist", "classes8 old save sword remaps duelist")
	# Main-instance behaviour
	var main = load("res://main.tscn").instantiate(); root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 30: await process_frame
	var alive: Array = main.monsters.filter(func(m): return m["alive"])
	check(alive.size() >= 3, "classes8 monsters available")
	for m in alive:
		m["hp"] = 100000; m["shield"] = 0; m["pos"] = main.progression.player_pos + Vector2(5000, 5000)
	# Duelist: sword + melee 5 -> crescent_cut hits nearby, cd 6 (5 with pet)
	main.progression.inventory["wpn_cold_sword"] = 1
	main.progression.equipped_weapon = "wpn_cold_sword"
	main.progression.skill_xp["melee"] = main.progression.xp_total_for_level(5)
	check(main.hero_class() == "duelist", "classes8 hero duelist with sword")
	alive[0]["pos"] = main.progression.player_pos + Vector2(60, 0)
	var hp0 := int(alive[0]["hp"])
	main.class_skill_cd = 0.0
	check(main.try_class_skill() and int(alive[0]["hp"]) < hp0, "classes8 crescent_cut damages")
	check(main.class_skill_cd == 6.0, "classes8 crescent cd 6 no pet (got %s)" % main.class_skill_cd)
	main.progression.pets_owned.append("pet_ash_pup")
	main.progression.active_pet = "pet_ash_pup"
	main.class_skill_cd = 0.0
	check(main.try_class_skill() and main.class_skill_cd == 5.0, "classes8 pet synergy in game cd 5")
	main.progression.active_pet = ""
	# Agility scales duelist damage
	var dmg0: int = main.hero_damage()
	main.progression.hero_stats["agility"] = 20
	check(main.hero_damage() > dmg0, "classes8 agility scales duelist damage")
	main.progression.hero_stats["agility"] = 0
	# Seal scribe: spear + melee 5 -> seal_mark poisons nearest
	main.progression.inventory["wpn_ash_spear"] = 1
	main.progression.equipped_weapon = "wpn_ash_spear"
	check(main.hero_class() == "seal_scribe", "classes8 hero seal_scribe with spear")
	alive[0]["pos"] = main.progression.player_pos + Vector2(80, 0)
	alive[0]["poison_stacks"] = 0
	main.class_skill_cd = 0.0
	check(main.try_class_skill() and int(alive[0]["poison_stacks"]) >= 1, "classes8 seal_mark applies poison mark")
	check(main.class_skill_cd == 7.0, "classes8 seal_mark cd 7")
	# Fortune scales seal_scribe damage (double rate, cap 25)
	dmg0 = main.hero_damage()
	main.progression.hero_stats["fortune"] = 10
	check(main.hero_damage() >= dmg0 + 9, "classes8 fortune scales scribe damage")
	main.progression.hero_stats["fortune"] = 0
	# Anvil warden: hammer + heavy armor; melee 15 -> warden_guard heals
	main.progression.equipped_weapon = "wpn_cold_hammer"
	check(main.hero_class() == "melee", "classes8 hammer no heavy armor warrior")
	main.progression.inventory["armor_frost_iron"] = 1
	main.progression.equip_gear("armor_frost_iron")
	check(main.hero_class() == "anvil_warden", "classes8 hammer+heavy anvil_warden")
	main.progression.skill_xp["melee"] = main.progression.xp_total_for_level(15)
	main.progression.hero_hp = maxi(1, main.progression.max_hp() - 50)
	var hp_before: int = main.progression.hero_hp
	main.class_skill_cd = 0.0
	check(main.try_class_skill() and main.progression.hero_hp > hp_before, "classes8 warden_guard heals")
	check(main.class_skill_cd == 14.0, "classes8 warden_guard cd 14")
	# Archer triple_shot hits 3 distinct targets
	main.progression.inventory["wpn_darkwood_bow"] = 1
	main.progression.inventory["ammo_arrow"] = 50
	main.progression.equipped_weapon = "wpn_darkwood_bow"
	main.progression.skill_xp["melee"] = main.progression.xp_total_for_level(5)
	check(main.hero_class() == "archer", "classes8 hero archer with bow")
	var targets := [alive[0], alive[1], alive[2]]
	var hps: Array = []
	for i in 3:
		targets[i]["pos"] = main.progression.player_pos + Vector2(100 + i * 40, 0)
		hps.append(int(targets[i]["hp"]))
	main.class_skill_cd = 0.0
	check(main.try_class_skill(), "classes8 triple_shot fires")
	for i in 3:
		check(int(targets[i]["hp"]) < int(hps[i]), "classes8 triple_shot hits target %d" % (i + 1))
	check(main.class_skill_cd == 8.0, "classes8 triple_shot cd 8")
	print("AUDIT_CLASSES8 failures=", failures)
	quit(1 if failures > 0 else 0)
