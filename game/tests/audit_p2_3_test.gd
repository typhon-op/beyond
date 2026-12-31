extends SceneTree
## P2-3: mobs fewer/better — trick field, weakness data, attacker cap.
## Run: godot --headless --path game -s res://tests/audit_p2_3_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p2-3 boot ready")
	main.start_new_game()
	main.memory_card.visible = false
	main.dialogue_box.visible = false
	main.progression.player_pos = Vector2(3000, 3000)
	main.progression.hero_hp = 100000

	# --- data: every type has trick + weakness, sprites unique ---
	var tricks := {}
	var files := {}
	for type_id in main.MONSTER_TYPES:
		var t: Dictionary = main.MONSTER_TYPES[type_id]
		check(String(t.get("trick", "")) != "", "p2-3 trick field " + type_id)
		tricks[String(t.get("trick", ""))] = true
		var weak: Dictionary = t.get("weak", {})
		check(not weak.is_empty() and String(weak.get("hint_ar", "")) != "", "p2-3 weakness data " + type_id)
		var f: String = {"crawler": "jamra_zahifa", "dancer": "raqis_aldukhan", "blower": "nafikh_aljamr"}.get(type_id, type_id)
		check(not files.has(f), "p2-3 unique sprite " + type_id)
		files[f] = true
	check(tricks.size() >= 6, "p2-3 at least 6 distinct tricks (%d)" % tricks.size())
	for needed in ["charger", "kiter", "summoner", "ambusher", "shielded", "splitter"]:
		check(tricks.has(needed), "p2-3 trick family present " + needed)

	# --- weakness data drives the old hardcoded bonuses ---
	check(main.has_method("_p23_weakness"), "p2-3 weakness resolver exists")
	if main.has_method("_p23_weakness"):
		var cases := [
			["saratan_alnuhas", "blunt", "def", 4.0],
			["difdaa_alatma", "piercing", "raw_mult", 1.4],
			["frost_wolf", "blunt", "raw_mult", 1.3],
		]
		for c in cases:
			main._add_monster(c[0], main.progression.player_pos + Vector2(60, 0))
			var m: Dictionary = main.monsters[main.monsters.size() - 1]
			var w: Dictionary = main._p23_weakness(m, c[1])
			check(absf(float(w.get(c[2], -1.0)) - float(c[3])) < 0.01, "p2-3 weakness %s %s" % [c[0], c[2]])
			m["alive"] = false
			(m["poly"] as Sprite2D).visible = false

	# --- every trick triggers observably once ---
	check(main.has_method("_p23_trigger_trick"), "p2-3 trick trigger exists")
	if main.has_method("_p23_trigger_trick"):
		for type_id in main.MONSTER_TYPES:
			main.progression.hero_hp = 100000
			main._add_monster(type_id, main.progression.player_pos + Vector2(50, 0))
			var m: Dictionary = main.monsters[main.monsters.size() - 1]
			m["hp"] = int(m["max_hp"]) / 3 # splitter threshold
			var before_proj: int = main.projectiles.size()
			var before_mons: int = main.monsters.size()
			var fired: bool = main._p23_trigger_trick(m)
			var observable: bool = fired and (String(m["state"]) in ["telegraph", "dash", "strafe", "recover", "chase"] \
				or main.projectiles.size() > before_proj or main.monsters.size() > before_mons \
				or int(m.get("shield", 0)) > 0 or bool(m.get("split", false)) or bool(m.get("trick_fired", false)))
			check(observable, "p2-3 trick triggers " + type_id + " (" + String(main.MONSTER_TYPES[type_id].get("trick", "?")) + ")")
			m["alive"] = false
			(m["poly"] as Sprite2D).visible = false
			for p in main.projectiles:
				if is_instance_valid(p.get("poly")):
					(p["poly"] as Sprite2D).queue_free()
			main.projectiles.clear()

	# --- 60s 8-mob brawl: <=3 melee attacks start in any 0.5s window ---
	var brawlers: Array = []
	for i in range(8):
		var ang := TAU * float(i) / 8.0
		main._add_monster("crawler", main.progression.player_pos + Vector2(cos(ang), sin(ang)) * 44.0)
		var m: Dictionary = main.monsters[main.monsters.size() - 1]
		m["spawn"] = m["pos"]
		brawlers.append(m)
	var starts: Array = []
	var prev_state := {}
	var sim_t := 0.0
	while sim_t < 60.0:
		main.progression.hero_hp = 100000
		for m in brawlers:
			if not m["alive"]:
				m["alive"] = true
				m["hp"] = int(m["max_hp"])
				m["pos"] = m["spawn"]
				m["state"] = "chase"
				m["cooldown"] = 0.0
			var before := String(m["state"])
			main._update_monster(m, 0.05)
			if String(m["state"]) == "telegraph" and before != "telegraph":
				starts.append(sim_t)
		sim_t += 0.05
	check(starts.size() >= 8, "p2-3 brawl attacks happen (%d starts)" % starts.size())
	var worst := 0
	for s in starts:
		var n := 0
		for s2 in starts:
			if float(s2) >= float(s) and float(s2) < float(s) + 0.5:
				n += 1
		worst = maxi(worst, n)
	check(worst <= 3, "p2-3 brawl cap <=3 melee starts/0.5s (worst %d)" % worst)

	print("AUDIT_P2_3 failures=%d" % failures)
	quit(1 if failures > 0 else 0)
