extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate(); root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	main.game_started = true; main.title_panel.visible = false
	# --- seal currency denominations ---
	check(ProgressionData.SEAL_VALUES["seal_fals"] == 1 and ProgressionData.SEAL_VALUES["seal_dirham"] == 10 and ProgressionData.SEAL_VALUES["ember_ring"] == 100, "seal values 1/10/100")
	check(ProgressionData.format_seals_ar(0) != "" and "فلس" in ProgressionData.format_seals_ar(7), "format fals")
	check("درهم" in ProgressionData.format_seals_ar(25) and "حلقة" in ProgressionData.format_seals_ar(250), "format dirham+ring")
	var p = ProgressionData.new()
	p.add_item("ember_ring", 1); p.add_item("seal_dirham", 2); p.add_item("seal_fals", 3)
	check(p.seal_total() == 123 and p.count("ember_ring") == 1 and p.count("seal_dirham") == 2, "wallet denominations derived")
	p.add_item("seal_fals", -23)
	check(p.seal_total() == 100 and p.count("seal_dirham") == 0, "spend breaks denominations")
	# --- save migration old dinars -> seals 1:1 ---
	var old = ProgressionData.new()
	old.from_dict({"inventory": {"copper_dinars": 777}, "bank": {"copper_dinars": 50}, "ash_pile_dinars": 33,
		"board": [{"reward_dinars": 90, "kind": "hunt"}]})
	check(old.seal_total() == 777, "old dinars migrate 1:1 to fals (%d)" % old.seal_total())
	check(old.ash_pile_seals == 33, "ash pile dinars migrate")
	check(int(old.board[0].get("reward_seals", 0)) == 90 and not old.board[0].has("reward_dinars"), "board reward migrate")
	var folded = ProgressionData.new()
	folded.from_dict({"inventory": {"seal_fals": 5, "seal_dirham": 3, "ember_ring": 1}})
	check(folded.seal_total() == 135, "saved denominations fold into wallet")
	# --- perpetual dusk ---
	main.progression.day_time = 12.0
	check("غسق" in main._fr_phase_ar(), "noon is dusk phase")
	main._fr_update_daynight(0.0)
	# L3 lightened the dusk curve on purpose: grey-dawn/noon floor is
	# 0.10 (was 0.16, deepest dusk 0.21 was 0.34) so enemies/telegraphs
	# stay readable. Assert the new design band, not the stale >=0.12:
	# still never daylight (alpha never lifts to 0, phase stays dusk).
	check(main.fr_day_overlay.color.a >= 0.09 and main.fr_day_overlay.color.a <= 0.105, "noon overlay never clear, L3 grey dawn 0.10 (a=%.2f)" % main.fr_day_overlay.color.a)
	main.progression.day_time = 17.6
	check(ProgressionData.new().day_time == 17.6, "fresh hero wakes at grey dawn/dusk 17.6")
	# --- jinn world data ---
	main._jinn_load_data()
	for k in ["meta", "currency", "classes", "regions", "npc_barks", "journal", "item_descriptions", "scenes"]:
		check(main.jinn_data.has(k), "jinn_world.json has " + k)
	check((main.jinn_data.get("npc_barks", []) as Array).size() >= 24, ">=24 NPC barks")
	check((main.jinn_data.get("regions", []) as Array).size() >= 7, "region material table")
	check(main._jinn_bark() != "", "bark rotates non-empty")
	# --- world dressing built, ambient only ---
	check(main.jinn_done and main.jinn_props >= 100, "jinn props built (%d)" % main.jinn_props)
	check(main.jinn_fauna.size() >= 20, "ambient fauna present (%d)" % main.jinn_fauna.size())
	var kinds := {}
	for f in main.jinn_fauna: kinds[String(f["kind"])] = true
	check(kinds.has("ash_bird") and kinds.has("copper_beetle") and kinds.has("mist_wolf"), "ash birds + copper beetles + mist wolves")
	check(main.jinn_flame_auras >= 20, "flame class auras (%d)" % main.jinn_flame_auras)
	check(main.jinn_ashfall.size() >= 20, "falling ash HUD layer (%d)" % main.jinn_ashfall.size())
	# --- items/icons/names ---
	for id in ["seal_fals", "seal_dirham", "ember_ring", "mat_incense", "food_incense_cake", "covenant_tablet"]:
		check(main.ITEM_AR.has(id), "ITEM_AR " + id)
		check(ResourceLoader.exists(main._polish_item_icon(id)), "icon exists " + id)
	check(main.ITEM_AR["seal_fals"] == "فلس الختم" and main.ITEM_AR["ember_ring"] == "حلقة الجمر", "currency Arabic names")
	# --- no live dinar ids in runtime data (migration lore excepted) ---
	var nd := FileAccess.get_file_as_string("res://data/narrative_data.json")
	var qd := FileAccess.get_file_as_string("res://data/quests.json")
	check(not ("copper_dinars" in nd) and not ("copper_dinars" in qd), "no copper_dinars in narrative/quests")
	print("DONE failures=", failures)
	quit(1 if failures > 0 else 0)
