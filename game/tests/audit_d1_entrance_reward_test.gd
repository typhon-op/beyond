extends SceneTree
## D1 (v2.6 Stage 4): every story boss (Bridge Keeper + 7 kings) has a
## unique entrance (splash tint/line, sting, roar, arena seal) and a
## signature reward with a real gameplay effect, wired on boss hits too.
## Run: godot --headless --path game -s res://tests/audit_d1_entrance_reward_test.gd

var main
var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func dummy(hp: int = 10000, shield: int = 0) -> Dictionary:
	return {"pos": Vector2(2000, 450), "hp": hp, "max_hp": hp, "shield": shield,
		"stagger": 0.0, "stun": 0.0, "alive": true, "flash": 0.0, "poison_stacks": 0}

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "boot completes")
	main.start_new_game()
	main.set_physics_process(false)
	main.set_process(false)
	var p = main.progression

	# --- entrance data: unique colour/line/sting per story boss ---
	check(main.D1_STORY_BOSSES.size() == 8, "8 story bosses (bridge + 7 kings)")
	var colors := {}
	var lines := {}
	var stings := {}
	for key in main.D1_STORY_BOSSES:
		var ent: Dictionary = main.D1_ENTRANCE.get(key, {})
		check(not ent.is_empty(), "D1 entrance data for %s" % key)
		colors[String(ent.get("color", ""))] = true
		lines[String(ent.get("line_ar", ""))] = true
		stings[String(ent.get("sting", ""))] = true
		check(main.sfx_streams.has(String(ent.get("sting", ""))) and main.sfx_streams[String(ent["sting"])] != null,
			"D1 sting stream exists for %s (%s)" % [key, String(ent.get("sting", ""))])
		check(ResourceLoader.exists("res://assets/audio/mus_boss_%s_loop.ogg" % String(main.BOSS_LAIR[key]["region"])),
			"D1 unique boss music file for %s" % key)
	check(colors.size() == 8 and lines.size() == 8 and stings.size() == 8,
		"D1 entrance colour/line/sting all unique (8/8/8)")
	check(main.sfx_streams.has("boss_roar") and main.sfx_streams["boss_roar"] != null, "D1 roar stream exists")

	# --- splash: door splash once, entrance splash forced again with line ---
	main.boss_splash_seen.clear()
	check(main._boss_splash("nassaj", false), "door splash shows")
	check(not main._boss_splash("nassaj", false), "door splash once per session")
	check(main._boss_splash("nassaj", false, true), "entrance splash forced at fight start")
	check(String(main.D1_ENTRANCE["nassaj"]["line_ar"]) in main.boss_splash_label.text,
		"entrance splash carries unique line")
	check(main.boss_splash_timer >= 2.0, "entrance splash readable >=2s")
	check(not main._boss_splash("nassaj", true, true), "echo entrance skips splash")

	# --- arena seal: clamp inside, edges drawn, death releases ---
	for key in main.D1_STORY_BOSSES:
		var r: Rect2 = main._d1_seal_rect(key)
		var clamped: Vector2 = main._d1_seal_clamp(key, r.position - Vector2(500, 500))
		check(r.has_point(clamped), "D1 seal clamps hero inside %s arena" % key)
	main._vs_boss_start()
	check(main.boss_active, "bridge fight starts")
	p.player_pos = Vector2(1000, 450) # try to retreat out of the seal
	main._d1_arena_seal_tick()
	check(main.d1_seal_key == "bridge" and main.d1_seal_nodes.size() == 4,
		"D1 seal active with 4 edges during bridge fight")
	check(main._d1_seal_rect("bridge").has_point(p.player_pos), "D1 seal pulls retreating hero back in")
	main.hero_dead = true
	main._d1_arena_seal_tick()
	check(main.d1_seal_key == "" and main.d1_seal_nodes.is_empty(), "D1 seal releases on death")
	main.hero_dead = false
	main.boss_active = false
	main.boss["active"] = false

	# --- signature rewards: gameplay effect for every story boss ---
	# bridge: crossing hammer strips shield, 3rd hit staggers boss
	p.add_item("wpn_crossing_hammer", 1)
	p.equipped_weapon = "wpn_crossing_hammer"
	p.equipped_helm = ""
	main.sig_hit_count = 0
	var b := dummy(10000, 100)
	main._sig_on_hit(b, 20, true)
	check(int(b["shield"]) == 88, "crossing hammer strips boss shield (100->88)")
	main._sig_on_hit(b, 20, true)
	main._sig_on_hit(b, 20, true)
	check(float(b["stagger"]) >= 0.6, "crossing hammer 3rd hit staggers boss")
	# nassaj: darkwood bow stuns
	p.add_item("wpn_darkwood_bow", 1)
	p.equipped_weapon = "wpn_darkwood_bow"
	var m := dummy()
	main._sig_on_hit(m, 20)
	check(float(m["stun"]) >= 0.4, "darkwood bow stuns on hit")
	# ghawwas: diver spear strips 20 shield even while shielded
	p.add_item("wpn_diver_spear", 1)
	p.equipped_weapon = "wpn_diver_spear"
	b = dummy(10000, 100)
	main._sig_on_hit(b, 20, true)
	check(int(b["shield"]) == 80, "diver spear strips boss shield (100->80)")
	# marid: shadow dagger lifesteal (not through shield)
	p.add_item("wpn_shadow_dagger", 1)
	p.equipped_weapon = "wpn_shadow_dagger"
	p.hero_hp = 50
	main._sig_on_hit(dummy(), 100)
	check(p.hero_hp == 55, "shadow dagger lifesteals 5%")
	p.hero_hp = 50
	main._sig_on_hit(dummy(10000, 50), 100, true)
	check(p.hero_hp == 50, "shadow dagger no lifesteal through shield")
	# banna: builder hammer strips shield equal to hit
	p.add_item("wpn_builder_hammer", 1)
	p.equipped_weapon = "wpn_builder_hammer"
	b = dummy(10000, 100)
	main._sig_on_hit(b, 30, true)
	check(int(b["shield"]) == 70, "builder hammer strips boss shield by hit (100->70)")
	# katib: storm pen +10% echo damage on boss
	p.add_item("wpn_storm_pen", 1)
	p.equipped_weapon = "wpn_storm_pen"
	b = dummy(10000, 0)
	main._sig_on_hit(b, 100, true)
	check(int(b["hp"]) == 9990, "storm pen echoes +10% on boss")
	# seventh: crown_void helm echoes every 4th hit +25%
	p.add_item("crown_void", 1)
	p.equipped_helm = "crown_void"
	p.equipped_weapon = "wpn_cold_hammer"
	main.sig_hit_count = 3
	b = dummy(10000, 0)
	main._sig_on_hit(b, 100, true)
	check(int(b["hp"]) == 9975, "crown of the void echoes 4th hit +25%")
	check(p.gear_defence("crown_void") == 12, "crown of the void defence 12")
	p.equipped_helm = ""
	# rootheart: maul 3rd hit staggers boss
	p.add_item("wpn_heartroot_maul", 1)
	p.equipped_weapon = "wpn_heartroot_maul"
	main.sig_hit_count = 2
	b = dummy(10000, 0)
	main._sig_on_hit(b, 50, true)
	check(float(b["stagger"]) >= 0.8, "heartroot maul 3rd hit staggers boss")

	# --- wired through real boss damage path (shield + landed) ---
	main._ra_boss_reset("nassaj") if main.has_method("_ra_boss_reset") else null
	main.ra_boss_active = "nassaj"
	var nb: Dictionary = main.ra_bosses["nassaj"]
	nb["alive"] = true
	nb["shield"] = 100
	nb["hp"] = 1600
	p.equipped_weapon = "wpn_diver_spear"
	main._ra_damage_boss(20, false)
	check(int(nb["shield"]) == 80, "boss damage path: diver spear strips shield through _ra_damage_boss")
	nb["shield"] = 0
	p.equipped_weapon = "wpn_storm_pen"
	var hp_before := int(nb["hp"])
	main._ra_damage_boss(100, false)
	check(int(nb["hp"]) < hp_before - 50, "boss damage path: storm pen landed hit + echo")
	main.ra_boss_active = ""

	# --- D2 archer scaling fix: marksmanship feeds bow damage ---
	p.add_item("wpn_darkwood_bow", 1)
	p.equipped_weapon = "wpn_darkwood_bow"
	p.hero_stats["marksmanship"] = 0
	p.hero_stats["strength"] = 0
	var bow0: int = main.hero_damage()
	p.hero_stats["marksmanship"] = 40
	check(main.hero_damage() == bow0 + 20, "marksmanship +40 adds +20 bow damage")

	print("D1_ENTRANCE_REWARD failures=", failures)
	quit(1 if failures > 0 else 0)
