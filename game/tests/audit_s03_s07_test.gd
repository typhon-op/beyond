extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var pd = load("res://scripts/progression_data.gd").new()
	# S03 weights
	check(pd.armor_weight("armor_frost_iron") == "heavy", "S03 iron heavy")
	check(pd.armor_weight("armor_shadow_cloak") == "cloth", "S03 cloak cloth")
	check(pd.armor_weight("armor_bridge_ash") == "leather", "S03 bridge leather")
	pd.add_item("armor_frost_iron", 1)
	var heavy_dodge: float = pd.dodge_cooldown_mult()
	var heavy_magic: float = pd.magic_damage_mult()
	pd.add_item("armor_shadow_cloak", 1); pd.equip_gear("armor_shadow_cloak")
	check(heavy_dodge > 1.0 and pd.dodge_cooldown_mult() < 1.0, "S03 heavy slower dodge, cloth faster")
	check(pd.magic_damage_mult() > heavy_magic and pd.magic_damage_mult() > 1.0, "S03 cloth stronger magic")
	check(pd.equip_gear("armor_frost_iron"), "S03 no class lockout heavy")
	# S05 classes follow weapon, skills 5/15/30, perk choice of 2
	check(pd.class_for_weapon("blunt", false, "leather") == "melee", "S05 blunt melee (non-heavy; pd wears heavy above)")
	check(pd.class_for_weapon("magic", false) == "mage", "S05 staff mage")
	check(pd.class_for_weapon("piercing", true) == "archer", "S05 bow archer")
	check(pd.class_for_weapon("piercing", false) == "seal_scribe", "S05 spear seal_scribe (slice A)")
	check(pd.class_for_weapon("slashing", false) == "duelist", "S05 slashing duelist (slice A)")
	check(pd.class_for_weapon("blunt", false, "heavy") == "anvil_warden", "S05 blunt+heavy anvil_warden (slice A)")
	for cls in ["melee", "mage", "archer", "duelist", "seal_scribe", "anvil_warden"]:
		check(pd.class_skills(cls, 4).is_empty(), "S05 %s none before 5" % cls)
		check(pd.class_skills(cls, 5).size() == 1, "S05 %s skill at 5" % cls)
		check(pd.class_skills(cls, 15).size() == 2, "S05 %s skill at 15" % cls)
		check(pd.class_skills(cls, 30).size() == 3, "S05 %s skill at 30" % cls)
		for lvl in [5, 15, 30]:
			check(pd.class_perk_choices(cls, lvl).size() == 2, "S05 %s perk choice 2 at %d" % [cls, lvl])
	# S05/S06 kill-time parity within 15% of table at levels (dps model)
	for lvl in [1, 15, 30, 45, 60]:
		var times := {}
		for cls in ["melee", "mage", "archer"]:
			times[cls] = pd.class_kill_time(cls, lvl, 1000.0)
		var base: float = times["melee"]
		check(absf(times["mage"] / base - 1.0 / 1.10) < 0.15, "S05 mage kill time lvl %d" % lvl)
		check(absf(times["archer"] / base - 1.0) < 0.15, "S05 archer kill time lvl %d" % lvl)
		print("S06 lvl=%d melee=%.2fs mage=%.2fs archer=%.2fs" % [lvl, times["melee"], times["mage"], times["archer"]])
	# main-instance checks: compare colour, class skill use, sell junk, loot line, board repeatable
	var main = load("res://main.tscn").instantiate(); root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 30: await process_frame
	main.progression.add_item("armor_frost_iron", 1)
	main.progression.add_item("armor_shadow_cloak", 1)
	main.progression.equip_gear("armor_shadow_cloak")
	var cmp: String = main._inv_compare_text("armor_frost_iron")
	check("(+)" in cmp and "ثقيل" in cmp, "S03 compare shows gain + weight: " + cmp)
	check(main._inv_compare_color("armor_frost_iron") == Color("#7FB069"), "S03 compare green")
	main.progression.equip_gear("armor_frost_iron")
	check(main._inv_compare_color("armor_shadow_cloak") == Color("#C0392B"), "S03 compare red")
	# S05 skill activation: melee whirlwind at melee 5 hits nearby monster
	main.progression.skill_xp["melee"] = main.progression.xp_total_for_level(5)
	var m = null
	for x in main.monsters:
		if x["alive"]: m = x; break
	m["pos"] = main.progression.player_pos + Vector2(60, 0)
	var hp0 := int(m["hp"])
	check(main.try_class_skill(), "S05 whirlwind fires")
	check(int(m["hp"]) < hp0, "S05 whirlwind damages")
	check(not main.try_class_skill(), "S05 skill cooldown")
	# S07 sell junk keeps equipped/quest/hotbar, sells materials stacked
	main.progression.inventory["mat_cold_iron_ore"] = 10
	main.progression.inventory["tome_ember"] = 5
	main.progression.equipped_tome = "tome_ember"
	main.progression.board = [{"kind": "gather", "target": "mat_ash_wood", "need": 3, "have": 0, "state": "accepted"}]
	main.progression.inventory["mat_ash_wood"] = 7
	var fals0: int = main.progression.count("seal_fals")
	var got: int = main._vs_sell_junk()
	check(got > 0 and main.progression.count("seal_fals") == fals0 + got, "S07 sell junk pays")
	check(main.progression.count("mat_cold_iron_ore") == 0, "S07 junk sold stacked")
	check(main.progression.count("tome_ember") == 5, "S07 equipped tome kept")
	check(main.progression.count("mat_ash_wood") == 7, "S07 quest item kept")
	check(main.progression.count("armor_frost_iron") == 1, "S07 equipped gear kept")
	# S07 loot one line
	var line: String = main._loot_line({"mat_cold_iron_ore": 3, "mat_ash_wood": 2})
	check("\n" not in line and "×3" in line and "×2" in line, "S07 loot one line: " + line)
	# S07 board repeatable hunt+boss present after regen
	main._p24_board_generate("valley", 3)
	var kinds: Array = []
	for t in main.progression.board: kinds.append(String(t["kind"]))
	check("hunt" in kinds and "boss_echo" in kinds, "S07 repeatable hunt+boss tasks")
	# S06 balance print lines
	var lines: Array = main._s06_balance_lines()
	for l in lines: print(l)
	check(lines.size() >= 6, "S06 balance lines printed")
	print("AUDIT_S03_S07 failures=", failures)
	quit(1 if failures > 0 else 0)
