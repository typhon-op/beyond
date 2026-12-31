extends SceneTree
## P0-5 fresh-start bot: title -> gather -> craft first sword -> heavy
## tutorial shown BEFORE the first shielded mob -> kill that blower,
## no deaths, inside the first 5 simulated minutes. No parked mobs,
## no HP top-up, no granted loadout.
## Run: godot --headless --path game -s res://tests/p0_5_fresh_bot_test.gd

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

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p0-5 boot completes")
	main.rng.seed = 12345
	main.force_hit = false
	main.start_new_game()
	main.set_physics_process(false)
	main.set_process(false)

	# Valley content: starter types only, first blower deep in the valley
	# (east of the rich node, i.e. after the first-sword craft route).
	var valley := Rect2(800, 0, 1600, 900)
	var valley_bad: Array = []
	var blower = null
	for m in main.monsters:
		if valley.has_point(m["spawn"]) and not (String(m["type"]) in ["crawler", "dancer", "blower"]):
			valley_bad.append("%s@%s" % [m["type"], m["spawn"]])
		if blower == null and String(m["type"]) == "blower":
			blower = m
	check(valley_bad.is_empty(), "p0-5 starter valley only crawler/dancer/blower %s" % str(valley_bad))
	check(blower != null and (blower["spawn"] as Vector2).x >= 1500.0,
		"p0-5 first blower placed after first-sword route (spawn=%s)" % str(blower["spawn"] if blower else null))
	check(main.get("heavy_tutorial_shown") == false, "p0-5 heavy tutorial not shown at spawn")

	# Gather 3 ore + 1 wood from the starter nodes, walking everywhere.
	var iron_nodes: Array = []
	var tree = null
	for nd in main.nodes:
		if String(nd["type"]) == "node_cold_iron" and nd["pos"].x < 1100.0:
			iron_nodes.append(nd)
		if tree == null and String(nd["type"]) == "node_ash_tree" and nd["pos"].x < 800.0:
			tree = nd
	# Sensible fresh route: hub tree first, nearest iron, back through the
	# safe hub between valley trips instead of blind-walking past mobs.
	gather(tree)
	if main.progression.count("mat_ash_wood") < 1:
		for nd in main.nodes:
			if String(nd["type"]) == "node_ash_tree" and not nd["depleted"] and nd["pos"].x < 1100.0:
				gather(nd)
				if main.progression.count("mat_ash_wood") >= 1:
					break
	check(main.progression.count("mat_ash_wood") >= 1, "p0-5 gathered ash wood")
	# Valley-edge nodes first (880,640 then 1020,420); hub node is fallback.
	iron_nodes.sort_custom(func(a, b) -> bool: return a["pos"].x > b["pos"].x if a["pos"].x >= 800.0 and b["pos"].x >= 800.0 else a["pos"].x >= 800.0)
	for nd in iron_nodes:
		if main.progression.count("mat_cold_iron_ore") >= 3:
			break
		gather(nd)
		walk_to(Vector2(700, 640), 16.0, 30.0) # retreat to safe hub edge
	check(main.progression.count("mat_cold_iron_ore") >= 3,
		"p0-5 gathered >=3 cold iron ore (have %d)" % main.progression.count("mat_cold_iron_ore"))

	# Craft the first sword at the hub anvil.
	walk_to(main.anvil_pos + Vector2(45, 0), 10.0, 30.0)
	press("craft")
	tick(2)
	check(main.progression.count("wpn_cold_sword") == 1 and main.progression.equipped_weapon == "wpn_cold_sword",
		"p0-5 crafted + equipped first sword")

	# Tutorial must already be taught, before any shielded mob is met.
	check(main.get("heavy_tutorial_shown") == true, "p0-5 heavy tutorial shown after first sword craft")
	var card = main.get("heavy_tutorial_card")
	var card_text := ""
	if card != null and is_instance_valid(card):
		for c in card.get_children():
			if c is Label:
				card_text += c.text
	check(card_text.contains("ضربة الحديد") and card_text.contains("درع"),
		"p0-5 tutorial card teaches heavy breaks shields")
	check(int(blower["shield"]) == 30 and main.progression.player_pos.distance_to(blower["pos"]) > 300.0,
		"p0-5 tutorial preceded first shield encounter")

	# Walk to the blower and kill it with the taught loop:
	# normal hits fill the meter, heavy strips the shield, then finish it.
	walk_to((blower["spawn"] as Vector2) + Vector2(-260, 0), 14.0, 60.0)
	var fight_t0 := sim_t
	var heavy_used := false
	while blower["alive"] and sim_t - fight_t0 < 90.0:
		var dist: float = main.progression.player_pos.distance_to(blower["pos"])
		if String(blower["state"]) == "telegraph" and dist < 70.0 and main.dodge_cooldown <= 0.0:
			main.hero_facing = (main.progression.player_pos - blower["pos"]).normalized()
			press("dodge")
		if main.meter >= 100.0 and int(blower["shield"]) > 0 and dist < 70.0:
			release_all()
			main.hero_facing = (blower["pos"] - main.progression.player_pos).normalized()
			press("heavy")
			heavy_used = true
			tick(30) # windup + release
		elif dist > 40.0:
			main.stick_active = true
			main.stick_vector = (blower["pos"] - main.progression.player_pos).normalized()
			Input.action_release("attack")
			tick(1)
		else:
			release_all()
			main.hero_facing = (blower["pos"] - main.progression.player_pos).normalized()
			Input.action_press("attack")
			tick(1)
		if main.progression.hero_hp < 30 and main.progression.count("item_potion") > 0:
			main.use_potion()
	release_all()
	print("P0-5 NOTE blower alive=%s shield=%d heavy_used=%s hero_hp=%d deaths=%d sim_t=%.1f" % [
		str(blower["alive"]), int(blower["shield"]), str(heavy_used),
		main.progression.hero_hp, deaths, sim_t])
	check(heavy_used and int(blower["shield"]) == 0, "p0-5 bot used heavy to strip shield")
	check(not blower["alive"], "p0-5 bot killed first blower")
	check(deaths == 0, "p0-5 bot never died")
	check(sim_t <= 300.0, "p0-5 done inside first 5 minutes (%.1fs)" % sim_t)

	print("P0_5_FRESH_BOT failures=", failures)
	quit(1 if failures > 0 else 0)
