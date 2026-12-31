extends SceneTree
## V01 fresh bot: first ten minutes taught by doing (move/attack/dodge/
## perfect dodge/iron strike/upgrade), skippable chip, then reaches
## Bridge Keeper. No granted loadout.
## Run: godot --headless --path game -s res://tests/v01_fresh_bot_test.gd

const DT := 1.0 / 60.0
var main
var sim_t := 0.0
var failures := 0
var tick_count := 0
var deaths := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func tick(n: int = 1) -> void:
	for i in range(n):
		if main.memory_card.visible:
			main.memory_card.visible = false
			main.memory_label.visible = false
		if main.service_open:
			main._vs_close_service()
		var before: Vector2 = main.progression.player_pos
		main._physics_process(DT)
		if main.progression.player_pos.distance_to(before) > 300.0:
			deaths += 1 # respawn teleport = died (knockback/lunge jumps are <100px)
			print("P0-5 NOTE teleport %s -> %s hp=%d sim_t=%.1f" % [
				str(before), str(main.progression.player_pos),
				main.progression.hero_hp, sim_t])
		tick_count += 1
		if tick_count % 6 == 0:
			main._process(DT * 6.0)
		if main.progression.hero_hp < 35 and main.progression.count("item_potion") > 0:
			main.use_potion() # competent player drinks before dying
		sim_t += DT

func release_all() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "attack", "interact"]:
		Input.action_release(a)
	main.stick_active = false
	main.stick_vector = Vector2.ZERO
	main.touch_attack = false
	main.touch_interact = false

func walk_to(target: Vector2, tol: float = 12.0, max_s: float = 40.0) -> void:
	var t0 := sim_t
	var stuck_t := sim_t
	var stuck_pos: Vector2 = main.progression.player_pos
	var sidestep_until := -1.0
	var sidestep_dir := Vector2.ZERO
	while main.progression.player_pos.distance_to(target) > tol and sim_t - t0 < max_s:
		main.stick_active = true
		if sim_t < sidestep_until:
			main.stick_vector = sidestep_dir
		else:
			main.stick_vector = (target - main.progression.player_pos).normalized()
			if sim_t - stuck_t > 2.0:
				if main.progression.player_pos.distance_to(stuck_pos) < 8.0:
					# Blocked by a prop/house: sidestep like a player would.
					sidestep_dir = main.stick_vector.orthogonal()
					sidestep_until = sim_t + 1.0
				stuck_t = sim_t
				stuck_pos = main.progression.player_pos
		tick(1)
	release_all()

func press(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	main._unhandled_input(e)

func gather(nd) -> void:
	# Try each side: hub props/houses can block one approach line.
	for off in [Vector2(40, 0), Vector2(-40, 0), Vector2(0, 40), Vector2(0, -40)]:
		if nd["depleted"]:
			break
		walk_to(nd["pos"] + off, 10.0, 30.0)
		var t0 := sim_t
		Input.action_press("interact")
		while not nd["depleted"] and sim_t - t0 < 8.0:
			if main.progression.player_pos.distance_to(nd["pos"]) > 70.0:
				break
			tick(1)
		release_all()
	print("P0-5 NOTE gather %s@%s depleted=%s player=%s hp=%d" % [
		String(nd["type"]), str(nd["pos"]), str(nd["depleted"]),
		str(main.progression.player_pos), main.progression.hero_hp])


func _init() -> void:
	_run.call_deferred()

func nearest_monster():
	var best = null
	for m in main.monsters:
		if m["alive"] and (best == null or main.progression.player_pos.distance_to(m["pos"]) < main.progression.player_pos.distance_to(best["pos"])):
			best = m
	return best

func fight_until(cond: Callable, max_s: float) -> void:
	var t0 := sim_t
	while not cond.call() and sim_t - t0 < max_s:
		var m = nearest_monster()
		if m == null: break
		var dist: float = main.progression.player_pos.distance_to(m["pos"])
		if dist > 42.0:
			main.stick_active = true
			main.stick_vector = (m["pos"] - main.progression.player_pos).normalized()
			Input.action_release("attack"); tick(1)
		else:
			release_all()
			main.hero_facing = (m["pos"] - main.progression.player_pos).normalized()
			Input.action_press("attack"); tick(1)
	release_all()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	check(main.vrisk_boot_ready, "v01 boot")
	main.rng.seed = 777
	main.force_hit = false
	main.start_new_game()
	main.set_physics_process(false); main.set_process(false)
	check(main.v01_step == 0, "v01 starts at move step")
	check(main.v01_chip != null and main.v01_chip.visible, "v01 chip visible")
	check(main.v01_label.text.length() < 60, "v01 no text wall (%s)" % main.v01_label.text)

	# 1 move by doing
	walk_to(main.progression.player_pos + Vector2(220, 0), 14.0, 20.0)
	check(main.v01_step >= 1, "v01 move taught (step=%d)" % main.v01_step)

	# 2 attack by doing: head into valley where starter mobs live
	walk_to(Vector2(1050, 640), 20.0, 40.0)
	fight_until(func() -> bool: return main.v01_step >= 2, 90.0)
	check(main.v01_step >= 2, "v01 attack taught (step=%d)" % main.v01_step)

	# 3 dodge, 4 perfect dodge through real damage path
	release_all(); press("dodge"); tick(30)
	check(main.v01_step >= 3, "v01 dodge taught (step=%d)" % main.v01_step)
	var t0 := sim_t
	while main.v01_step < 4 and sim_t - t0 < 30.0:
		if main.dodge_cooldown <= 0.0:
			press("dodge"); tick(2)
			main.damage_hero(5, 99) # strike lands inside dodge window
		tick(10)
	check(main.v01_step >= 4, "v01 perfect dodge taught (step=%d)" % main.v01_step)

	# 5 iron strike: fill meter by fighting, then heavy
	fight_until(func() -> bool: return main.meter >= 100.0, 180.0)
	check(main.meter >= 100.0, "v01 meter filled by fighting (%.0f)" % main.meter)
	release_all(); press("heavy"); tick(40)
	check(main.v01_step >= 5, "v01 iron strike taught (step=%d)" % main.v01_step)

	# 6 upgrade at anvil: gather ore + earn fals from kills if short
	var guard := 0
	while (main.progression.count("mat_cold_iron_ore") < 2 or main.progression.count("seal_fals") < 20) and guard < 8:
		guard += 1
		if main.progression.count("mat_cold_iron_ore") < 2:
			for nd in main.nodes:
				if String(nd["type"]) == "node_cold_iron" and not nd["depleted"] and nd["pos"].x < 1300.0:
					gather(nd); break
		else:
			var kills0 := 0
			for k in main.progression.kills: kills0 += int(main.progression.kills[k])
			fight_until(func() -> bool:
				var kk := 0
				for k2 in main.progression.kills: kk += int(main.progression.kills[k2])
				return kk > kills0, 90.0)
	print("V01 NOTE ore=%d fals=%d hp=%d sim_t=%.1f" % [main.progression.count("mat_cold_iron_ore"), main.progression.count("seal_fals"), main.progression.hero_hp, sim_t])
	walk_to(main.anvil_pos + Vector2(45, 0), 12.0, 40.0)
	var up: bool = main._vs_upgrade_weapon(0.0)
	check(up and main.v01_step >= 6, "v01 upgrade taught, tutorial done (step=%d)" % main.v01_step)
	check(not main.v01_chip.visible, "v01 chip hidden when done")

	# Reach the boss (Bridge Keeper lair approach)
	walk_to(Vector2(2100, 450), 30.0, 120.0)
	var boss_dist: float = main.progression.player_pos.distance_to(Vector2(2250, 450))
	print("V01 NOTE boss_dist=%.0f deaths=%d sim_t=%.1f" % [boss_dist, deaths, sim_t])
	check(boss_dist < 320.0, "v01 fresh bot reaches boss area")
	check(sim_t <= 600.0, "v01 inside first ten minutes (%.1fs)" % sim_t)
	print("V01_FRESH_BOT failures=", failures)
	quit(1 if failures > 0 else 0)
