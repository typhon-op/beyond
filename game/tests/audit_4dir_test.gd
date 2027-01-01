extends SceneTree
## 4-orientation wiring (Lucas): every monster/boss/NPC faces up/down/left/
## right by movement direction. Directional idle/move art; attack etc flip.
## Run: godot --headless --path game -s res://tests/audit_4dir_test.gd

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
	check(main.vrisk_boot_ready, "4dir boot ready")
	main.start_new_game()
	main.memory_card.visible = false
	main.dialogue_box.visible = false

	# Directional art coverage: 30 monsters + 18 bosses (idle/move_1/move_2),
	# 48 NPCs (idle), each in all four orientations.
	var counts := {"mon": 0, "boss": 0, "npc": 0}
	var dir := DirAccess.open("res://assets/sprites")
	for f in dir.get_files():
		for kind in counts:
			if f.begins_with("btv_%s_" % kind) and f.ends_with("_up_v04.png"):
				counts[kind] += 1
	check(counts["mon"] == 90, "4dir monster up art 90 (%d)" % counts["mon"])
	check(counts["boss"] == 54, "4dir boss up art 54 (%d)" % counts["boss"])
	check(counts["npc"] == 48, "4dir npc up art 48 (%d)" % counts["npc"])
	for d in ["up", "down", "left", "right"]:
		check(main._orient_from_delta(Vector2(0, -10) if d == "up" else Vector2(0, 10) if d == "down" else Vector2(-10, 0) if d == "left" else Vector2(10, 0), "down") == d, "4dir delta -> " + d)
	check(main._orient_from_delta(Vector2.ZERO, "left") == "left", "4dir idle keeps facing")

	# Monster: movement in each direction swaps to that orientation's art.
	main._add_monster("frost_wolf", Vector2(32000, 32000))
	var m: Dictionary = main.monsters[main.monsters.size() - 1]
	var spr := m["poly"] as Sprite2D
	for step in [[Vector2(40, 0), "right"], [Vector2(-40, 0), "left"], [Vector2(0, -40), "up"], [Vector2(0, 40), "down"]]:
		m["pos"] = (m["pos"] as Vector2) + (step[0] as Vector2)
		main._sync_monster(m)
		check(spr.texture.resource_path.contains("_%s_v04" % step[1]), "4dir monster faces " + String(step[1]) + " " + spr.texture.resource_path)
		check(not spr.flip_h, "4dir monster directional art not flipped " + String(step[1]))
	# Non-directional frame (telegraph) flips only for left.
	m["state"] = "telegraph"
	m["pos"] = (m["pos"] as Vector2) + Vector2(-40, 0)
	main._sync_monster(m)
	check(spr.flip_h, "4dir monster telegraph flips left")
	m["state"] = "idle"

	# Boss (generic apply path used by bridge/RA/RB/RC): idle/move swap,
	# attack flips left.
	var bspr := Sprite2D.new()
	main.add_child(bspr)
	var b := {"pos": Vector2(1000, 1000), "prev_pos": Vector2(1000, 1000), "orient": "down"}
	bspr.texture = main._tex("res://assets/sprites/btv_boss_haris_aljisr_move_1_v04.png")
	b["pos"] = Vector2(1000, 960)
	main._apply_orientation(bspr, b)
	check(bspr.texture.resource_path.contains("_move_1_up_v04"), "4dir boss move up " + bspr.texture.resource_path)
	bspr.texture = main._tex("res://assets/sprites/btv_boss_haris_aljisr_idle_v04.png")
	b["pos"] = Vector2(960, 960)
	main._apply_orientation(bspr, b)
	check(bspr.texture.resource_path.contains("_idle_left_v04") and not bspr.flip_h, "4dir boss idle left")
	bspr.texture = main._tex("res://assets/sprites/btv_boss_haris_aljisr_attack_v04.png")
	b["pos"] = Vector2(920, 960)
	main._apply_orientation(bspr, b)
	check(bspr.flip_h, "4dir boss attack flips left")
	bspr.queue_free()

	# Warden sync faces travel.
	main._fr_reset_wardens()
	var wkey: String = main.FR_WARDENS.keys()[0]
	var wb: Dictionary = main.fr_wardens[wkey]
	var wspr := wb["spr"] as Sprite2D
	main.fr_warden_active = wkey
	main.progression.player_pos = (wb["pos"] as Vector2) + Vector2(0, -300)
	wb["pos"] = (wb["pos"] as Vector2) + Vector2(0, -80)
	main._p17_sync_warden(wkey)
	check(wspr.texture.resource_path.contains("_up_v04"), "4dir warden faces up " + wspr.texture.resource_path)
	main.fr_warden_active = ""
	main._fr_reset_wardens()

	# NPC orientation helper + a patrolling guard.
	var nspr := Sprite2D.new()
	main.add_child(nspr)
	nspr.texture = main._tex("res://assets/sprites/btv_npc_shuaa_idle_v04.png")
	for step in [[Vector2(0, -10), "up"], [Vector2(10, 0), "right"], [Vector2(0, 10), "down"], [Vector2(-10, 0), "left"]]:
		main._npc_orient(nspr, step[0])
		check(nspr.texture.resource_path.contains("_idle_%s_v04" % step[1]), "4dir npc faces " + String(step[1]))
	nspr.queue_free()
	main._p21_tick()
	check(not main.p21_guards.is_empty(), "4dir town guards exist (%d)" % main.p21_guards.size())
	if not main.p21_guards.is_empty():
		var gspr := main.p21_guards[0]["spr"] as Sprite2D
		var gp := gspr.texture.resource_path if gspr.texture else ""
		check("_idle_up_v04" in gp or "_idle_down_v04" in gp or "_idle_left_v04" in gp or "_idle_right_v04" in gp, "4dir guard directional texture " + gp)

	print("AUDIT_4DIR failures=", failures)
	quit(1 if failures > 0 else 0)
