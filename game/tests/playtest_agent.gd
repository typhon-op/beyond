extends SceneTree
## Automated playtest agent (headless): godot --headless --path game -s res://tests/playtest_agent.gd
## Simulated keyboard + thumbstick input, manual 60Hz physics ticks (deterministic seed).
## Sequences: movement/dodge/collision, gather, craft, combat (crawler/dancer/blower),
## boss حارس الجسر anchor weakness, save/load, new-game world-state reset probe.
## Prints PLAYTEST lines + summary; exit 1 if any hard check fails. No pictures/upload.

const DT := 1.0 / 60.0
var main
var sim_t := 0.0
var failures := 0
var tick_count := 0
var notes: Array = []

func check(cond: bool, name: String) -> void:
	if cond:
		print("PLAYTEST PASS: ", name)
	else:
		failures += 1
		printerr("PLAYTEST FAIL: ", name)

func note(s: String) -> void:
	notes.append(s)
	print("PLAYTEST NOTE: ", s)

func tick(n: int = 1) -> void:
	for i in range(n):
		if main.memory_card.visible: # agent dismisses memory card like a player tap
			main.memory_card.visible = false
			main.memory_label.visible = false
		if main.service_open:
			main._vs_close_service()
		main._physics_process(DT)
		tick_count += 1
		if tick_count % 6 == 0:
			main._process(DT * 6.0) # visual/UI sync at 10Hz: same sim, far less harness CPU
		sim_t += DT

func release_all() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "attack", "interact"]:
		Input.action_release(a)
	main.stick_active = false
	main.stick_vector = Vector2.ZERO
	main.touch_attack = false
	main.touch_interact = false

## Thumbstick navigation toward a point; returns sim seconds used.
func walk_to(target: Vector2, tol: float = 10.0, max_s: float = 30.0) -> float:
	var t0 := sim_t
	while main.progression.player_pos.distance_to(target) > tol and sim_t - t0 < max_s:
		var dir: Vector2 = (target - main.progression.player_pos).normalized()
		main.stick_active = true
		main.stick_vector = dir
		tick(1)
	release_all()
	return sim_t - t0

func press(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	main._unhandled_input(e)

# ---------- P0-4 competent boss bot helpers ----------
func boss_hazard(pt: Vector2) -> float:
	var score := 0.0
	for z in main.bm_zones:
		var t := float(z["timer"])
		if t <= 0.0:
			continue
		var rect: Rect2 = z.get("rect", Rect2())
		var inside := false
		if rect.size != Vector2.ZERO:
			inside = rect.grow(14.0).has_point(pt)
		else:
			var d: Vector2 = pt - (z["pos"] as Vector2)
			inside = Vector2(d.x, d.y / 0.72).length() <= float(z["radius"]) + 14.0
		if inside:
			score += 700.0 / (t + 0.18)
	var b: Dictionary = main.boss
	if main.boss_active and b.get("alive", false):
		var state := String(b["state"])
		var bt := float(b["timer"])
		var bd: float = pt.distance_to(b["pos"])
		if bd < 58.0 and float(b["stagger"]) <= 0.0:
			score += 160.0
		if state == "tele_sweep" and bd <= 112.0:
			score += 650.0 / (bt + 0.18)
		elif state == "tele_slam" and pt.distance_to(b.get("slam_pos", b["pos"])) <= 68.0:
			score += 650.0 / (bt + 0.18)
		elif state in ["tele_charge", "charge"]:
			var dir: Vector2 = b.get("charge_dir", Vector2.ZERO)
			var rel: Vector2 = pt - (b["pos"] as Vector2)
			if dir != Vector2.ZERO and absf(rel.y) < 46.0 and rel.x * dir.x > -30.0:
				score += 520.0 / (maxf(bt, 0.0) + 0.25)
	for m in main.monsters:
		if m["alive"] and bool(m.get("boss_add", false)):
			var md: float = pt.distance_to(m["pos"])
			if md < 46.0:
				score += 150.0
			if String(m["state"]) == "telegraph" and md < 78.0:
				score += 420.0
	for pr in main.projectiles:
		if pr.has("vel") and pr.has("dmg"):
			for ahead in [0.18, 0.42, 0.68]:
				if pt.distance_to((pr["pos"] as Vector2) + (pr["vel"] as Vector2) * ahead) < 34.0:
					score += 260.0
	return score

func boss_stand_point(target: Vector2) -> Vector2:
	var hero: Vector2 = main.progression.player_pos
	var candidates: Array = [hero]
	for i in range(12):
		var ang := TAU * float(i) / 12.0
		candidates.append(target + Vector2(cos(ang), sin(ang)) * 46.0)
		candidates.append(target + Vector2(cos(ang), sin(ang)) * 68.0)
	var gx := 1955.0
	while gx <= 2345.0:
		var gy := 378.0
		while gy <= 522.0:
			candidates.append(Vector2(gx, gy))
			gy += 36.0
		gx += 52.0
	var best := hero
	var best_score := 1e18
	for c in candidates:
		var pt: Vector2 = c
		pt.x = clampf(pt.x, 1948.0, 2350.0)
		pt.y = clampf(pt.y, 372.0, 528.0)
		var td: float = pt.distance_to(target)
		var score := boss_hazard(pt) + maxf(0.0, td - 58.0) * 2.2 + hero.distance_to(pt) * 0.22
		if td <= 66.0:
			score -= 60.0
		if score < best_score:
			best_score = score
			best = pt
	return best

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	check(main.vrisk_boot_ready, "staged boot loading completes")
	main.rng.seed = 12345
	main.force_hit = false
	main.start_new_game()
	main.set_physics_process(false) # manual deterministic ticks from here
	main.set_process(false)
	note("spawn=%s hp=%d weapon=%s hero_dmg=%d monsters=%d nodes=%d" % [str(main.progression.player_pos), main.progression.hero_hp, main.progression.equipped_weapon, main.hero_damage(), main.monsters.size(), main.nodes.size()])

	# ---------- movement: keyboard, diagonal, stick, dodge, collision ----------
	main.progression.player_pos = Vector2(1050, 850) # open valley: hub now has stall/house collision
	var p0: Vector2 = main.progression.player_pos
	Input.action_press("move_right")
	tick(120) # 2.0 sim-s at 155px/s
	release_all()
	var dx: float = main.progression.player_pos.x - p0.x
	note("keyboard right 2s dx=%.1f (expect ~310)" % dx)
	check(dx > 280.0 and dx < 340.0, "movement speed ~155px/s")
	p0 = main.progression.player_pos
	Input.action_press("move_right"); Input.action_press("move_down")
	tick(60)
	release_all()
	var diag: float = main.progression.player_pos.distance_to(p0)
	note("diagonal 1s dist=%.1f (expect ~155, not ~219)" % diag)
	check(diag > 120.0 and diag < 160.0, "diagonal normalized")
	# dodge distance + cooldown
	main.hero_facing = Vector2.RIGHT
	p0 = main.progression.player_pos
	press("dodge")
	tick(30)
	var dodge_dist: float = main.progression.player_pos.x - p0.x
	note("dodge 0.5s dx=%.1f cooldown_left=%.2f" % [dodge_dist, main.dodge_cooldown])
	check(dodge_dist > 70.0 and dodge_dist < 110.0, "dodge burst ~90px")
	check(main.dodge_cooldown > 0.0, "dodge cooldown active")
	tick(60)
	# collision: walk into blue flame, must stop at obstacle radius
	main.progression.player_pos = main.flame_pos + Vector2(120, 0)
	walk_to(main.flame_pos, 5.0, 5.0)
	var flame_d: float = main.progression.player_pos.distance_to(main.flame_pos)
	note("flame collision stop dist=%.1f" % flame_d)
	check(flame_d >= 30.0, "collision stops hero outside flame")
	# waste gate clamp (no story gate elsewhere, waste is endgame-only by design)
	main.progression.player_pos = Vector2(-2300, 0)
	Input.action_press("move_left")
	tick(120)
	release_all()
	note("waste gate x=%.1f" % main.progression.player_pos.x)
	check(main.progression.player_pos.x >= -2401.0, "waste gate clamps pre-Steadfast")
	# whiff cadence probe: hold attack in empty space, count timer sets
	main.progression.player_pos = Vector2(400, 680)
	main.hero_facing = Vector2.RIGHT
	Input.action_press("attack")
	var whiff_timer_seen := false
	for i in range(120):
		tick(1)
		if main.attack_timer > 0.0:
			whiff_timer_seen = true
	release_all()
	note("whiff hold-attack 2s in empty space: attack_timer ever set = %s" % str(whiff_timer_seen))

	# ---------- gather: 2 iron nodes + 1 ash tree via hold-interact ----------
	var ore0: int = main.progression.count("mat_cold_iron_ore")
	for ni in range(2):
		var nd = main.nodes[ni]
		for m in main.monsters: # deterministic gather: park nearby mobs, no death/respawn mid-harvest
			if m["alive"] and (m["pos"] as Vector2).distance_to(nd["pos"]) < 520.0:
				m["pos"] = m["spawn"] + Vector2(0, 900); m["state"] = "idle"
		main.progression.hero_hp = main.progression.max_hp()
		main.progression.player_pos = nd["pos"] + Vector2(90, 0) # staging, walk last stretch
		walk_to(nd["pos"] + Vector2(40, 0), 8.0, 5.0)
		main.progression.player_pos = nd["pos"] + Vector2(40, 0)
		var t0 := sim_t
		Input.action_press("interact")
		while not nd["depleted"] and sim_t - t0 < 8.0:
			if main.progression.player_pos.distance_to(nd["pos"]) > 70.0:
				main.progression.player_pos = nd["pos"] + Vector2(40, 0)
			tick(1)
		release_all()
		note("iron node %d depleted=%s in %.2fs ore=%d mining_xp=%d" % [ni, str(nd["depleted"]), sim_t - t0, main.progression.count("mat_cold_iron_ore"), int(main.progression.skill_xp["mining"])])
	check(main.progression.count("mat_cold_iron_ore") - ore0 >= 3, "gather 2 iron nodes >=3 ore (first sword)")
	var tree = null
	for nd in main.nodes:
		if String(nd["type"]) == "node_ash_tree" and not nd["depleted"] and nd["pos"].x > 700.0:
			tree = nd
			break
	for m in main.monsters:
		if m["alive"] and (m["pos"] as Vector2).distance_to(tree["pos"]) < 520.0:
			m["pos"] = m["spawn"] + Vector2(0, 900); m["state"] = "idle"
	main.progression.hero_hp = main.progression.max_hp()
	main.progression.player_pos = tree["pos"] + Vector2(0, 90)
	walk_to(tree["pos"] + Vector2(0, 40), 8.0, 5.0)
	main.progression.player_pos = tree["pos"] + Vector2(0, 40)
	var tt0 := sim_t
	Input.action_press("interact")
	while not tree["depleted"] and sim_t - tt0 < 8.0:
		if main.progression.player_pos.distance_to(tree["pos"]) > 70.0:
			main.progression.player_pos = tree["pos"] + Vector2(0, 40)
		tick(1)
	release_all()
	note("ash tree depleted=%s in %.2fs wood=%d woodcutting_xp=%d" % [str(tree["depleted"]), sim_t - tt0, main.progression.count("mat_ash_wood"), int(main.progression.skill_xp["woodcutting"])])
	check(main.progression.count("mat_ash_wood") >= 1, "gather ash wood >=1")

	# ---------- craft cold sword at anvil ----------
	main.progression.player_pos = main.anvil_pos + Vector2(110, 0)
	walk_to(main.anvil_pos + Vector2(45, 0), 8.0, 5.0)
	main.progression.player_pos = main.anvil_pos + Vector2(45, 0)
	press("craft")
	tick(2)
	note("after craft: sword=%d equipped=%s ore=%d wood=%d smithing_xp=%d hero_dmg=%d" % [main.progression.count("wpn_cold_sword"), main.progression.equipped_weapon, main.progression.count("mat_cold_iron_ore"), main.progression.count("mat_ash_wood"), int(main.progression.skill_xp["smithing"]), main.hero_damage()])
	check(main.progression.count("wpn_cold_sword") == 1 and main.progression.equipped_weapon == "wpn_cold_sword", "craft + auto-equip cold sword")
	check(main.heavy_tutorial_shown, "P0-5 heavy tutorial shown after first sword, before shield mob")

	# ---------- combat: crawler, dancer, blower (agent kite/attack/dodge) ----------
	for idx in [0, 4, 7]:
		var m = main.monsters[idx]
		# heal at flame like a player between fights
		main.progression.player_pos = main.flame_pos + Vector2(-50, 0) # west side: east side is within Rasif dialogue range
		main.interact()
		main.progression.player_pos = m["pos"] + Vector2(-110, 0) # staging
		var hp0: int = main.progression.hero_hp
		var din0: int = main.progression.count("seal_fals")
		var meter0: float = main.meter
		var t0 := sim_t
		var swings := 0
		var was_timer := false
		while m["alive"] and sim_t - t0 < 60.0:
			var dist: float = main.progression.player_pos.distance_to(m["pos"])
			if String(m["state"]) == "telegraph" and dist < 70.0 and main.dodge_cooldown <= 0.0:
				main.hero_facing = (main.progression.player_pos - m["pos"]).normalized()
				press("dodge")
			if dist > 40.0:
				main.stick_active = true
				main.stick_vector = (m["pos"] - main.progression.player_pos).normalized()
				Input.action_release("attack")
			else:
				release_all()
				main.hero_facing = (m["pos"] - main.progression.player_pos).normalized()
				Input.action_press("attack")
			tick(1)
			if main.attack_timer > 0.0 and not was_timer:
				swings += 1
			was_timer = main.attack_timer > 0.0
			if main.meter >= 100.0 and int(m["shield"]) > 0 and dist < 70.0:
				press("heavy") # agent knows shield = heavy strip
			if main.progression.hero_hp < 30 and main.progression.count("item_potion") > 0:
				main.use_potion()
		release_all()
		note("combat %s alive=%s ttk=%.2fs swings=%d hero_hp %d->%d meter %.0f->%.0f seals +%d shield=%d" % [String(m["type"]), str(m["alive"]), sim_t - t0, swings, hp0, main.progression.hero_hp, meter0, main.meter, main.progression.count("seal_fals") - din0, int(m["shield"])])
		if idx != 7:
			check(not m["alive"], "kill " + String(m["type"]))
		else:
			note("blower after fight: hp=%d/%d shield=%d (normal hits absorbed, shield never depletes)" % [int(m["hp"]), int(main.MONSTER_TYPES["blower"]["hp"]), int(m["shield"])])
			# staged heavy to verify shield-strip mechanic itself
			main.meter = 100.0
			main.progression.player_pos = m["pos"] + Vector2(-40, 0)
			main.hero_facing = Vector2.RIGHT
			press("heavy")
			tick(40)
			note("blower after heavy: hp=%d shield=%d meter=%.0f" % [int(m["hp"]), int(m["shield"]), main.meter])
			check(int(m["shield"]) == 0 and int(m["hp"]) < int(main.MONSTER_TYPES["blower"]["hp"]), "heavy strips blower shield + damages")
			check(not m["alive"], "P0-5 kill blower with taught heavy loop")

	# ---------- boss: حارس الجسر P0-4 kill gate (earned sword, no grants) ----------
	main.progression.player_pos = main.flame_pos + Vector2(-50, 0)
	main.interact() # rest/heal at flame, as a player would; potions are NOT topped up
	var deaths := 0
	var boss_t0 := sim_t
	var phases_seen := {}
	var ceremony_max_phase := 1
	var attempt := 0
	var boss_potions_start: int = main.progression.count("item_potion")
	var boss_killed := false
	note("boss loadout weapon=%s hero_dmg=%d hero_hp=%d potions=%d (earned, no grant)" % [main.progression.equipped_weapon, main.hero_damage(), main.progression.hero_hp, boss_potions_start])
	while main.boss.get("alive", false) and attempt < 3 and sim_t - boss_t0 < 540.0:
		attempt += 1
		main.progression.player_pos = Vector2(2045, 450) # staging: walk onto deck triggers boss
		tick(5)
		note("boss attempt %d active=%s hp=%d shield=%d hero_hp=%d potions=%d" % [attempt, str(main.boss_active), int(main.boss["hp"]), int(main.boss["shield"]), main.progression.hero_hp, main.progression.count("item_potion")])
		var attempt_t0 := sim_t
		var potions_before: int = main.progression.count("item_potion")
		var hp_before_tick: int = main.progression.hero_hp
		var damage_taken := 0
		var swings := 0
		var was_timer := false
		var died := false
		while main.boss.get("alive", false) and main.boss_active and sim_t - attempt_t0 < 180.0:
			phases_seen[int(main.boss["phase"])] = true
			ceremony_max_phase = maxi(ceremony_max_phase, int(main.polish_phase_seen))
			if main.progression.hero_hp <= 48 and main.progression.count("item_potion") > 0:
				if main.use_potion():
					hp_before_tick = main.progression.hero_hp
			var hero: Vector2 = main.progression.player_pos
			var best_a: Dictionary = {}
			var best_d := 1e18
			for a in main.boss["anchors"]:
				if a["alive"]:
					var d: float = hero.distance_to(a["pos"])
					if d < best_d:
						best_d = d
						best_a = a
			var target: Vector2 = main.boss["pos"]
			if float(main.boss["stagger"]) <= 0.15 and int(main.boss["shield"]) > 0 and not best_a.is_empty():
				target = best_a["pos"]
			if main.meter >= 100.0 and main.heavy_windup < 0.0:
				if int(main.boss["shield"]) > 0 and best_d <= 90.0:
					press("heavy")
				elif hero.distance_to(main.boss["pos"]) <= 104.0 and (int(main.boss["shield"]) > 0 or float(main.boss["stagger"]) > 0.15):
					press("heavy")
			var stand := boss_stand_point(target)
			var here_hazard := boss_hazard(hero)
			var target_d: float = hero.distance_to(target)
			if here_hazard > 650.0 and main.dodge_cooldown <= 0.0 and main.dodge_timer <= 0.0:
				var escape: Vector2 = stand - hero
				if escape.length() < 12.0:
					escape = hero - (main.boss["pos"] as Vector2)
				main.hero_facing = escape.normalized()
				main.stick_active = true
				main.stick_vector = main.hero_facing
				press("dodge")
				release_all()
				main.stick_active = true
				main.stick_vector = main.hero_facing
			elif target_d <= 66.0 and here_hazard < 420.0:
				release_all()
				main.hero_facing = (target - hero).normalized()
				Input.action_press("attack")
			elif hero.distance_to(stand) > 10.0:
				release_all()
				main.stick_active = true
				main.stick_vector = (stand - hero).normalized()
			else:
				release_all()
				main.hero_facing = (target - hero).normalized()
				if target_d <= 74.0:
					Input.action_press("attack")
			tick(1)
			if main.attack_timer > 0.0 and not was_timer:
				swings += 1
			was_timer = main.attack_timer > 0.0
			if main.progression.hero_hp < hp_before_tick:
				damage_taken += hp_before_tick - main.progression.hero_hp
			elif main.progression.hero_hp > hp_before_tick + 20 and main.boss.get("alive", false):
				deaths += 1
				died = true
				note("boss attempt %d: hero died, respawned at %s" % [attempt, str(main.progression.player_pos)])
				break
			hp_before_tick = main.progression.hero_hp
		release_all()
		note("boss attempt %d end: killed=%s died=%s hp=%d phase=%d anchors_alive=%d hero_hp=%d potions_used=%d damage_taken=%d swings=%d t=%.1fs" % [attempt, str(not main.boss.get("alive", false)), str(died), int(main.boss.get("hp", 0)), int(main.boss.get("phase", 0)), main._vs_anchors_alive(), main.progression.hero_hp, potions_before - main.progression.count("item_potion"), damage_taken, swings, sim_t - attempt_t0])
		if not main.boss.get("alive", false):
			boss_killed = true
			break
	note("boss total: killed=%s tries=%d deaths=%d phases=%s potions_used=%d hero_hp_left=%d shards=%s defeated=%s ceremony_max_phase=%d sim_t=%.1f" % [str(boss_killed), attempt, deaths, str(phases_seen.keys()), boss_potions_start - main.progression.count("item_potion"), main.progression.hero_hp, str(main.progression.seal_shards), str(main.progression.defeated_bosses), ceremony_max_phase, sim_t - boss_t0])
	check(boss_killed and attempt <= 3, "P0-4 competent bot kills Bridge Keeper within 3 tries")

	# ---------- cleave probe: two monsters in arc, one swing ----------
	var ca = main.monsters[1]
	var cb = main.monsters[2]
	for mm in [ca, cb]:
		mm["alive"] = true
		mm["hp"] = int(main.MONSTER_TYPES[mm["type"]]["hp"])
		mm["shield"] = 0
	ca["pos"] = Vector2(1000, 680)
	cb["pos"] = Vector2(1000, 716)
	main.progression.player_pos = Vector2(964, 698)
	main.hero_facing = Vector2.RIGHT
	main.attack_timer = 0.0
	main.force_hit = true
	var ca_hp: int = ca["hp"]
	var cb_hp: int = cb["hp"]
	main.try_attack()
	main.force_hit = false
	note("cleave one swing: %s hp %d->%d, %s hp %d->%d" % [String(ca["type"]), ca_hp, int(ca["hp"]), String(cb["type"]), cb_hp, int(cb["hp"])])
	tick(2)

	# ---------- save / load ----------
	var save_path := "user://playtest_save.json"
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path)) # deterministic: first-save backup rotation
	main.progression.player_pos = Vector2(1234, 567)
	main.progression.hero_hp = 77
	var ore_saved: int = main.progression.count("mat_cold_iron_ore")
	check(main.save_game(save_path), "save_game writes")
	main.progression.player_pos = Vector2(400, 680)
	main.progression.hero_hp = 10
	main.progression.inventory["mat_cold_iron_ore"] = 99
	check(main.load_game(save_path), "load_game reads")
	note("after load pos=%s hp=%d ore=%d (saved ore=%d) meter=%.0f" % [str(main.progression.player_pos), main.progression.hero_hp, main.progression.count("mat_cold_iron_ore"), ore_saved, main.meter])
	check(main.progression.player_pos == Vector2(1234, 567) and main.progression.hero_hp == 77 and main.progression.count("mat_cold_iron_ore") == ore_saved, "load restores pos/hp/inventory")
	# corrupt main -> backup fallback (backup holds previous save_game state)
	var bad := FileAccess.open(save_path, FileAccess.WRITE)
	bad.store_string("{corrupt")
	bad.close()
	check(main.load_game(save_path), "corrupt save falls back to backup")
	note("after corrupt-load pos=%s hp=%d" % [str(main.progression.player_pos), main.progression.hero_hp])

	# ---------- new-game world reset probe (main menu -> new game) ----------
	# stage dirty world state, then main-menu -> new game immediately (no respawn window)
	main.monsters[0]["alive"] = false
	main.monsters[0]["hp"] = 0
	main.nodes[0]["depleted"] = true
	main.boss["alive"] = false
	var crawler_dead: bool = not main.monsters[0]["alive"]
	var node_depleted: bool = bool(main.nodes[0]["depleted"])
	main._show_title()
	main.start_new_game()
	tick(5)
	note("new game after play: crawler_alive=%s (was dead=%s) iron_node_depleted=%s (was %s) boss_alive=%s boss_active=%s shards=%s hero_hp=%d" % [str(main.monsters[0]["alive"]), str(crawler_dead), str(main.nodes[0]["depleted"]), str(node_depleted), str(main.boss.get("alive", false)), str(main.boss_active), str(main.progression.seal_shards), main.progression.hero_hp])
	check(main.progression.hero_hp == main.progression.max_hp() and main.progression.seal_shards.is_empty(), "new game resets progression")

	note("simulated %.1f sim-seconds total" % sim_t)
	print("PLAYTEST DONE failures=", failures)
	quit(1 if failures > 0 else 0)
