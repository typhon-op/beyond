extends SceneTree
# L3 light: dusk tint lightened, hero/enemy/boss rings readable in every region.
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
	# tint curve: deepest dusk and grey dawn lightened vs H04 cap 0.34/0.16
	main.lantern_on = false
	main.progression.day_time = 22.0; main._fr_update_daynight(0.0)
	check(main.fr_day_overlay.color.a <= 0.215, "L3 deepest dusk alpha <= 0.21 (was 0.34)")
	main.progression.day_time = 12.0; main._fr_update_daynight(0.0)
	check(main.fr_day_overlay.color.a <= 0.105, "L3 grey dawn alpha <= 0.10 (was 0.16)")
	main.progression.day_time = 17.6; main._fr_update_daynight(0.0)
	check(main.fr_day_overlay.color.a <= 0.19, "L3 start-of-game alpha lightened (was 0.292)")
	# rings: width/alpha/dark under-ring
	main._h04_tick_rings()
	check(main.h04_hero_ring != null and main.h04_hero_ring.width >= 5.0 and main.h04_hero_ring.default_color.a >= 0.9, "L3 hero ring thick/bright")
	check(main.h04_hero_ring.get_child_count() >= 2, "V3 hero ring contact shadow + dark under-ring")
	# enemy ring visible at deepest dusk in every region (16)
	var regions := {
		"hub": Vector2(400, 680), "valley": Vector2(1600, 300),
		"forest": Vector2(3000, -1000), "marsh": Vector2(1600, 2400),
		"desert": Vector2(-600, 2400), "heights": Vector2(1200, -2400),
		"ruins": Vector2(-1800, 2400), "throne": Vector2(-1800, -2400),
		"waste": Vector2(-3000, 0), "nebula": Vector2(6000, -3000),
		"salt": Vector2(6000, 0), "reed": Vector2(6000, 3000),
		"balcony": Vector2(-6000, -3600), "drowned": Vector2(-6000, 3600),
		"anvil": Vector2(0, -3600), "canyon": Vector2(0, 3600),
	}
	var m = main.monsters[0]
	for reg in regions:
		var pos: Vector2 = regions[reg]
		check(main._mx_region_at(pos) == reg, "L3 coord is region " + reg)
		main.progression.player_pos = pos
		main.progression.day_time = 22.0; main._fr_update_daynight(0.0)
		m["pos"] = pos + Vector2(200, 0); m["alive"] = true
		main.fr_active_monsters = [m]
		main._h04_tick_rings()
		var mid = (m["poly"] as Node).get_instance_id()
		var ring = main.h04_rings.get(mid)
		check(ring != null and ring.visible and ring.default_color.a >= 0.9 and ring.width >= 5.0, "L3 enemy ring visible at dusk in " + reg)
	# boss ring (Bridge Keeper dict) + warden-style dict
	main.progression.player_pos = Vector2(1600, 300)
	if main.boss.is_empty():
		main.boss = {"pos": Vector2(1800, 300), "alive": true}
	else:
		main.boss["pos"] = Vector2(1800, 300); main.boss["alive"] = true
	main.fr_wardens["l3_probe"] = {"pos": Vector2(1400, 300), "alive": true}
	main._h04_tick_rings()
	check(main.h04_rings.has("boss:bridge") and main.h04_rings["boss:bridge"].visible, "L3 boss ground ring visible")
	check(main.h04_rings.has("boss:l3_probe") and main.h04_rings["boss:l3_probe"].visible, "L3 warden ground ring visible")
	main.fr_wardens.erase("l3_probe")
	print("AUDIT_L3_LIGHT failures=", failures); quit(1 if failures else 0)
