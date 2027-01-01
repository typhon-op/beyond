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
	var prog = main.progression
	prog.map_revealed.clear(); prog.map_pins.clear()
	prog.mx_secret_loot.clear(); prog.mx2_secret_loot.clear()
	main._w03_reveal_around(prog.player_pos)
	check(prog.map_revealed.size() > 0 and prog.map_revealed.size() < 200, "W03 fresh map mostly fogged, hub revealed")
	check(main._w03_revealed_at(prog.player_pos), "W03 player cell revealed")
	check(not main._w03_revealed_at(Vector2(9000, 4500)), "W03 far cell fogged")
	var before: int = prog.map_revealed.size()
	main._w03_reveal_around(Vector2(9000, 4500))
	check(prog.map_revealed.size() > before and main._w03_revealed_at(Vector2(9000, 4500)), "W03 walking reveals")
	# secrets: only after claim
	check(main._w03_secret_marks().is_empty(), "W03 no secret marks before claim")
	prog.mx_secret_loot.append("mx_secret_hub_bank")
	prog.mx2_secret_loot.append("mx2_secret_salt_pan")
	check(main._w03_secret_marks().size() == 2, "W03 claimed secrets marked")
	# pins place/remove/max
	main._w03_place_pin(Vector2(1000, 1000))
	check(prog.map_pins.size() == 1, "W03 pin placed")
	main._w03_place_pin(Vector2(1010, 1010))
	check(prog.map_pins.is_empty(), "W03 tap pin removes")
	for k in range(7):
		main._w03_place_pin(Vector2(-7000 + k * 1500, -4000))
	check(prog.map_pins.size() == 5, "W03 pins max 5 FIFO")
	# save/load roundtrip
	var d: Dictionary = prog.to_dict()
	var prog2 := ProgressionData.new()
	prog2.from_dict(d)
	check(prog2.map_revealed.size() == prog.map_revealed.size(), "W03 revealed save/load")
	check(prog2.map_pins.size() == 5, "W03 pins save/load")
	# old save seeding: no map keys + visited/lit -> seed flag
	var old: Dictionary = prog.to_dict()
	old.erase("map_revealed"); old.erase("map_pins")
	old["visited_regions"] = ["hub", "valley"]
	old["lit_shrines"] = ["hub", "valley"]
	var prog3 := ProgressionData.new()
	prog3.from_dict(old)
	check(prog3.w03_needs_seed, "W03 old save needs seed")
	# refresh: fog nodes, POI gating, quest through fog
	prog.map_revealed.clear()
	main._w03_refresh_map()
	check(main.map_fog_cells.size() == 36 * 24, "W03 fog cells built")
	var fogged := 0
	for f in main.map_fog_cells:
		if (f as ColorRect).visible: fogged += 1
	check(fogged > 700, "W03 most cells fogged on refresh")
	check(main.map_full_quest.visible, "W03 quest visible through fog")
	var lit_visible := false
	var town_hidden := false
	for poi in main.map_poi_nodes:
		if poi["kind"] == "shrine" and poi["id"] == "hub" and (poi["node"] as CanvasItem).visible:
			lit_visible = true
		if poi["kind"] == "town" and not (poi["node"] as CanvasItem).visible:
			town_hidden = true
	check(lit_visible, "W03 lit shrine visible through fog")
	check(town_hidden, "W03 undiscovered town hidden")
	check(main.map_dyn_nodes.size() == 2 + 5, "W03 secret+pin marks rendered")
	print("AUDIT_W03 failures=", failures); quit(1 if failures else 0)
