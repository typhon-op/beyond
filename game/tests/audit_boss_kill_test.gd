extends SceneTree
## P0-4 gate: a competent scripted bot kills حارس الجسر (Bridge Keeper)
## from the exact fresh-profile starter loadout in <= 3 tries.
## Starter loadout = cold hammer, 2 potions, 100 HP, melee 1, no armor,
## no upgrades, meter 0. Nothing is granted or topped up by this test;
## death respawn / boss reset are the game's own rules. The bot is staged
## at the arena entrance for each try (travel time is not fight time).
## It plays the weakness: anchors -> stagger punish, heavy on shield/anchor,
## dodges mechanism lanes/telegraphs/projectiles, potions at <=48 HP.
## Prints BOSS_KILL metrics per try; exit 1 if not killed within 3 tries.

const DT := 1.0 / 60.0
const MAX_TRIES := 3
const MAX_TRY_SECONDS := 180.0

var main
var failures := 0
var tick_count := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("BOSS_KILL PASS: ", name)
	else:
		failures += 1
		printerr("BOSS_KILL FAIL: ", name)

func tick(n: int = 1) -> void:
	for i in range(n):
		if main.memory_card.visible:
			main.memory_card.visible = false
			main.memory_label.visible = false
		if main.service_open:
			main._vs_close_service()
		main._physics_process(DT)
		tick_count += 1
		if tick_count % 6 == 0:
			main._process(DT * 6.0)

func release_all() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "attack", "interact"]:
		Input.action_release(a)
	main.stick_active = false
	main.stick_vector = Vector2.ZERO
	main.touch_attack = false
	main.touch_interact = false

func press(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	main._unhandled_input(e)

func zone_contains(z: Dictionary, p: Vector2, margin: float) -> bool:
	var rect: Rect2 = z.get("rect", Rect2())
	if rect.size != Vector2.ZERO:
		return rect.grow(margin).has_point(p)
	var d: Vector2 = p - (z["pos"] as Vector2)
	return Vector2(d.x, d.y / 0.72).length() <= float(z["radius"]) + margin

## Imminent-damage score at a point. 0 = safe; higher = leave now.
func hazard(p: Vector2) -> float:
	var score := 0.0
	for z in main.bm_zones:
		var t := float(z["timer"])
		if t > 0.0 and zone_contains(z, p, 14.0):
			score += 700.0 / (t + 0.18)
	var b: Dictionary = main.boss
	if main.boss_active and b.get("alive", false):
		var state := String(b["state"])
		var bt := float(b["timer"])
		var bd: float = p.distance_to(b["pos"])
		if bd < 58.0 and float(b["stagger"]) <= 0.0:
			score += 160.0
		if state == "tele_sweep" and bd <= 112.0:
			score += 650.0 / (bt + 0.18)
		elif state == "tele_slam" and p.distance_to(b.get("slam_pos", b["pos"])) <= 68.0:
			score += 650.0 / (bt + 0.18)
		elif state in ["tele_charge", "charge"]:
			var dir: Vector2 = b.get("charge_dir", Vector2.ZERO)
			var rel: Vector2 = p - (b["pos"] as Vector2)
			if dir != Vector2.ZERO and absf(rel.y) < 46.0 and rel.x * dir.x > -30.0:
				score += 520.0 / (maxf(bt, 0.0) + 0.25)
	for m in main.monsters:
		if not m["alive"] or not bool(m.get("boss_add", false)):
			continue
		var md: float = p.distance_to(m["pos"])
		if md < 46.0:
			score += 150.0
		if String(m["state"]) == "telegraph" and md < 78.0:
			score += 420.0
	for pr in main.projectiles:
		if not pr.has("vel") or not pr.has("dmg"):
			continue
		for ahead in [0.18, 0.42, 0.68]:
			var pp: Vector2 = (pr["pos"] as Vector2) + (pr["vel"] as Vector2) * ahead
			if p.distance_to(pp) < 34.0:
				score += 260.0
	return score

func nearest_anchor() -> Dictionary:
	var best: Dictionary = {}
	var best_d := 1e18
	for a in main.boss["anchors"]:
		if a["alive"]:
			var d: float = main.progression.player_pos.distance_to(a["pos"])
			if d < best_d:
				best_d = d
				best = a
	return best

func nearest_add(max_dist: float) -> Dictionary:
	var best: Dictionary = {}
	var best_d := max_dist
	for m in main.monsters:
		if m["alive"] and bool(m.get("boss_add", false)):
			var d: float = main.progression.player_pos.distance_to(m["pos"])
			if d < best_d:
				best_d = d
				best = m
	return best

## Pick where a competent player would stand: in range of the target,
## out of every telegraph, with a short walk to get there.
func best_stand_point(target: Vector2) -> Vector2:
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
		var p: Vector2 = c
		p.x = clampf(p.x, 1948.0, 2350.0)
		p.y = clampf(p.y, 372.0, 528.0)
		var td: float = p.distance_to(target)
		var score := hazard(p)
		score += maxf(0.0, td - 58.0) * 2.2 # want attack range
		score += hero.distance_to(p) * 0.22 # short walk
		if td <= 66.0:
			score -= 60.0 # in-range bonus
		if score < best_score:
			best_score = score
			best = p
	return best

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
	check(main.vrisk_boot_ready, "staged boot loading completes")
	main.rng.seed = 20261230
	main.force_hit = false
	main.start_new_game()
	main.set_physics_process(false)
	main.set_process(false)
	release_all()

	# Exact fresh-profile starter loadout; assert nothing was granted.
	var p = main.progression
	check(p.equipped_weapon == "wpn_cold_hammer" and p.count("wpn_cold_hammer") == 1, "starter weapon is the cold hammer")
	check(p.count("wpn_cold_sword") == 0, "no granted sword")
	check(p.count("item_potion") == 2, "starter potions = 2")
	check(p.hero_hp == 100 and p.max_hp() == 100, "starter HP = 100")
	check(p.skill_level("melee") == 1 and p.defence() == 5, "starter melee 1 / defence 5")
	check(p.upgrades.is_empty() and main.meter == 0.0, "no upgrades / meter starts empty")
	print("BOSS_KILL NOTE: loadout weapon=%s hero_dmg=%d potions=%d hp=%d boss_hp=%d anchors=%d" % [
		p.equipped_weapon, main.hero_damage(), p.count("item_potion"), p.hero_hp,
		int(main.boss["hp"]), main._vs_anchors_alive()])

	var potions_start: int = p.count("item_potion")
	var total_seconds := 0.0
	var deaths := 0
	var killed := false
	var kill_try := 0

	for attempt in range(1, MAX_TRIES + 1):
		if not main.boss.get("alive", false):
			killed = true
			break
		# Stage at the arena entrance and walk onto the deck (trigger).
		release_all()
		p.player_pos = Vector2(2045, 450)
		tick(5)
		var try_t := 0.0
		var swings := 0
		var was_timer := false
		var dodges := 0
		var heavies := 0
		var damage_taken := 0
		var hits_taken := 0
		var potions_before: int = p.count("item_potion")
		var hp_before: int = p.hero_hp
		var died := false
		print("BOSS_KILL NOTE: try %d start active=%s boss_hp=%d shield=%d hero_hp=%d potions=%d" % [
			attempt, str(main.boss_active), int(main.boss["hp"]), int(main.boss["shield"]),
			p.hero_hp, p.count("item_potion")])
		while main.boss.get("alive", false) and main.boss_active and try_t < MAX_TRY_SECONDS:
			var hero: Vector2 = p.player_pos
			# Potion discipline: drink at <=48, never topped up by the test.
			if p.hero_hp <= 48 and p.count("item_potion") > 0:
				if main.use_potion():
					hp_before = p.hero_hp
			# Target: punish stagger, break anchors while shielded, else boss.
			var anchor := nearest_anchor()
			var target: Vector2 = main.boss["pos"]
			var target_is_anchor := false
			if float(main.boss["stagger"]) <= 0.15 and int(main.boss["shield"]) > 0 and not anchor.is_empty():
				target = anchor["pos"]
				target_is_anchor = true
			# Heavy: instant anchor break, or shield strip + stagger on boss.
			if main.meter >= 100.0 and main.heavy_windup < 0.0:
				var anchor_d: float = hero.distance_to(anchor["pos"]) if not anchor.is_empty() else 1e18
				var boss_d: float = hero.distance_to(main.boss["pos"])
				if int(main.boss["shield"]) > 0 and anchor_d <= 90.0:
					press("heavy")
					heavies += 1
				elif boss_d <= 104.0 and (int(main.boss["shield"]) > 0 or float(main.boss["stagger"]) > 0.15):
					press("heavy")
					heavies += 1
			var stand := best_stand_point(target)
			var here_hazard := hazard(hero)
			var target_d: float = hero.distance_to(target)
			var add := nearest_add(54.0)
			# Dodge out of imminent telegraphs toward the safe stand point.
			if here_hazard > 650.0 and main.dodge_cooldown <= 0.0 and main.dodge_timer <= 0.0:
				var escape: Vector2 = stand - hero
				if escape.length() < 12.0:
					escape = hero - (main.boss["pos"] as Vector2)
				main.hero_facing = escape.normalized()
				main.stick_active = true
				main.stick_vector = main.hero_facing
				press("dodge")
				dodges += 1
				release_all()
				main.stick_active = true
				main.stick_vector = main.hero_facing
			elif target_d <= 66.0 and here_hazard < 420.0:
				# In range and safe enough: swing. Cleave also catches adds.
				release_all()
				var aim: Vector2 = target
				if not add.is_empty() and target_is_anchor and hero.distance_to(add["pos"]) < 44.0:
					aim = add["pos"]
				main.hero_facing = (aim - hero).normalized()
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
			try_t += DT
			if main.attack_timer > 0.0 and not was_timer:
				swings += 1
			was_timer = main.attack_timer > 0.0
			if p.hero_hp < hp_before:
				damage_taken += hp_before - p.hero_hp
				hits_taken += 1
			elif p.hero_hp > hp_before + 20 and main.boss.get("alive", false):
				# Respawn heal after death (game rule); boss has reset.
				died = true
				deaths += 1
				hp_before = p.hero_hp
				break
			hp_before = p.hero_hp
		release_all()
		total_seconds += try_t
		var boss_dead: bool = not main.boss.get("alive", false)
		print("BOSS_KILL NOTE: try %d end killed=%s died=%s seconds=%.1f boss_hp=%d phase=%d anchors_alive=%d hero_hp=%d potions_used=%d damage_taken=%d hits_taken=%d swings=%d dodges=%d heavies=%d" % [
			attempt, str(boss_dead), str(died), try_t, int(main.boss.get("hp", 0)),
			int(main.boss.get("phase", 0)), main._vs_anchors_alive(), p.hero_hp,
			potions_before - p.count("item_potion"), damage_taken, hits_taken,
			swings, dodges, heavies])
		if boss_dead:
			killed = true
			kill_try = attempt
			break

	var potions_used: int = potions_start - p.count("item_potion")
	print("BOSS_KILL NOTE: total tries=%d deaths=%d fight_seconds=%.1f potions_used=%d hero_hp_left=%d shards=%s defeated=%s" % [
		kill_try if killed else MAX_TRIES, deaths, total_seconds, potions_used,
		p.hero_hp, str(p.seal_shards), str(p.defeated_bosses)])
	check(killed and kill_try <= MAX_TRIES, "competent bot kills Bridge Keeper from starter loadout within 3 tries")
	check(potions_used <= 2, "kill used no more than the 2 starter potions")
	print("BOSS_KILL DONE failures=", failures)
	quit(1 if failures > 0 else 0)
