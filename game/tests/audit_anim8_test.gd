extends SceneTree
## anim8 (Yassine): 8-dir plumbing with cardinal fallback, hero hysteresis,
## distance-based walk, per-entity phase, pet/mount velocity frames+flip,
## NPC idle direction, UI fade/slide + smoothed bars.
## No diagonal art is painted yet: every diagonal lookup must return the
## exact cardinal path the 4-dir code chose (zero regression).
## Run: godot --headless --path game -s res://tests/audit_anim8_test.gd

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
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "anim8 boot ready")
	main.start_new_game()
	main.memory_card.visible = false
	main.dialogue_box.visible = false

	# --- 8-dir sectors ---
	var sectors := [[Vector2(10, 0), "right"], [Vector2(10, 10), "down_right"],
		[Vector2(0, 10), "down"], [Vector2(-10, 10), "down_left"],
		[Vector2(-10, 0), "left"], [Vector2(-10, -10), "up_left"],
		[Vector2(0, -10), "up"], [Vector2(10, -10), "up_right"]]
	for s in sectors:
		check(main._dir8_from_delta(s[0], "down") == s[1], "anim8 sector " + String(s[1]))
	check(main._dir8_from_delta(Vector2.ZERO, "up_left") == "up_left", "anim8 idle keeps dir8")
	check(main._dir8_from_delta(Vector2.ZERO, "bogus") == "down", "anim8 idle bogus prev -> down")
	# Hysteresis: just past the right/down_right edge (22.5deg) keeps right;
	# clearly past it (40deg) switches.
	check(main._dir8_from_delta(Vector2.from_angle(deg_to_rad(28.0)) * 10.0, "right") == "right", "anim8 hysteresis holds sector near edge")
	check(main._dir8_from_delta(Vector2.from_angle(deg_to_rad(40.0)) * 10.0, "right") == "down_right", "anim8 hysteresis releases past edge")
	check(main._cardinal_of_dir8("down_right") == "down" and main._cardinal_of_dir8("up_left") == "up", "anim8 diagonal cardinal = vertical (old exact-diagonal choice)")

	# --- cardinal fallback: no diagonal art -> identical paths ---
	var hero_template := "res://assets/sprites/btv_char_hero_walk_1_%s_v05.png"
	check(main._dir8_tex_path(hero_template, "down_right", "down") == hero_template % "down", "anim8 hero diagonal falls back to cardinal")
	check(ResourceLoader.exists(main._dir8_tex_path(hero_template, "up_left", "up")), "anim8 hero fallback path exists")
	var mon_base := "btv_mon_frost_wolf"
	for frame in ["idle", "move_1", "move_2"]:
		check(main._dir_frame_path8(mon_base, frame, "down_left", "down") == main._dir_frame_path(mon_base, frame, "down"), "anim8 mob diagonal fallback = cardinal " + frame)
	check(main._dir_frame_path8(mon_base, "idle", "left", "left").contains("_idle_left_v04"), "anim8 cardinal directional art unchanged")

	# --- hero hysteresis: near-diagonal aim holds previous axis ---
	main.hero_facing = Vector2(1.0, 0.92).normalized() # just below diagonal
	main.hero.set_meta("hero_orient", "right")
	main.hero.set_meta("hero_orient8", "right")
	check(String(main._hero_facing()[0]) == "right", "anim8 hero cardinal hysteresis holds right")
	main.hero_facing = Vector2(0.6, 1.0).normalized() # clearly vertical-dominant
	check(String(main._hero_facing()[0]) == "down", "anim8 hero cardinal switches when clear")
	main.hero_facing = Vector2(1, 1).normalized()
	var hf: Array = main._hero_facing()
	check(String(hf[1]) == "down_right", "anim8 hero dir8 diagonal tracked")
	check(String(hf[0]) in ["down", "right"], "anim8 hero diagonal cardinal is a neighbour")

	# --- distance-based hero walk ---
	main.hero.set_meta("hero_walk_dist", 0.0)
	check(main._hero_advance_walk(0.0) == 0, "anim8 hero walk holds frame at rest")
	check(main._hero_advance_walk(19.0) == 1, "anim8 hero walk advances per stride")
	check(main._hero_advance_walk(38.0) == 3, "anim8 hero walk distance accumulates")
	check(main._hero_advance_walk(19.0) == 0, "anim8 hero walk cycle wraps")

	# --- per-entity phase + distance walk frames ---
	var e1 := {"pos": Vector2(100, 100), "type": "frost_wolf"}
	var e2 := {"pos": Vector2(900, 300), "type": "frost_wolf"}
	var p1: float = main._entity_phase(e1)
	check(p1 >= 0.0 and p1 < 1.0 and main._entity_phase(e1) == p1, "anim8 entity phase stable in [0,1)")
	check(main._entity_phase(e2) != p1, "anim8 entity phase differs per entity")
	var walker := {"pos": Vector2.ZERO, "prev_pos": Vector2.ZERO, "orient": "down", "anim_phase": 0.0}
	main._track_orientation(walker)
	check(main._walk_frame2(walker) == "move_2", "anim8 walk frame at zero distance")
	walker["pos"] = Vector2(26, 0)
	main._track_orientation(walker)
	check(String(walker["orient8"]) == "right" and main._walk_frame2(walker) == "move_1", "anim8 walk frame advances with travel")
	walker["pos"] = Vector2(26 + 5000, 0) # teleport
	var dist_before := float(walker["anim_dist"])
	main._track_orientation(walker)
	check(float(walker["anim_dist"]) == dist_before, "anim8 teleport does not spin walk cycle")

	# --- monster sync uses orient8 + fallback art ---
	main._add_monster("frost_wolf", Vector2(32000, 32000))
	var m: Dictionary = main.monsters[main.monsters.size() - 1]
	m["pos"] = (m["pos"] as Vector2) + Vector2(40, 40) # diagonal travel
	main._sync_monster(m)
	check(String(m.get("orient8", "")) == "down_right", "anim8 monster orient8 diagonal")
	var mspr := m["poly"] as Sprite2D
	check(mspr.texture != null and ("_down_v04" in mspr.texture.resource_path or "_right_v04" in mspr.texture.resource_path), "anim8 monster diagonal shows cardinal art " + (mspr.texture.resource_path if mspr.texture else "null"))
	check(not mspr.flip_h, "anim8 monster directional art not flipped")

	# --- boss _apply_orientation re-swaps already-directional art ---
	var bspr := Sprite2D.new()
	main.add_child(bspr)
	var b := {"pos": Vector2(1000, 1000), "prev_pos": Vector2(1000, 1000), "orient": "down"}
	bspr.texture = main._tex("res://assets/sprites/btv_boss_haris_aljisr_move_1_down_v04.png")
	b["pos"] = Vector2(1000, 960) # travel up from a down-facing frame
	main._apply_orientation(bspr, b)
	check(bspr.texture.resource_path.contains("_move_1_up_v04"), "anim8 boss directional frame re-swaps " + bspr.texture.resource_path)
	bspr.queue_free()

	# --- NPC idle direction fix: spawned facing left, zero delta keeps left ---
	var nspr := Sprite2D.new()
	main.add_child(nspr)
	nspr.texture = main._tex("res://assets/sprites/btv_npc_shuaa_idle_left_v04.png")
	main._npc_orient(nspr, Vector2.ZERO)
	check(nspr.texture.resource_path.contains("_idle_left_v04"), "anim8 npc idle keeps spawned facing " + nspr.texture.resource_path)
	main._npc_orient(nspr, Vector2(10, 10)) # diagonal travel
	check(String(nspr.get_meta("npc_orient8", "")) == "down_right", "anim8 npc orient8 diagonal")
	check("_idle_down_v04" in nspr.texture.resource_path or "_idle_right_v04" in nspr.texture.resource_path, "anim8 npc diagonal cardinal fallback")
	nspr.queue_free()

	# --- pet velocity frames + flip (not stick) ---
	main.progression.active_pet = "pet_ash_pup"
	main.p2_pet_bite_cd = 0.0
	main._p2_refresh_companions()
	check(main.p2_pet_spr.visible, "anim8 pet visible")
	main.p2_pet_spr.set_meta("pet_vel", Vector2(-120, 0))
	main.p2_pet_spr.set_meta("pet_dist", 0.0)
	main._sf_tick()
	check(main.p2_pet_spr.flip_h, "anim8 pet flips moving left")
	check("_move_" in main.p2_pet_spr.texture.resource_path, "anim8 pet move frame from velocity " + main.p2_pet_spr.texture.resource_path)
	main.p2_pet_spr.set_meta("pet_vel", Vector2(120, 0))
	main.p2_pet_spr.set_meta("pet_dist", 22.0)
	main._sf_tick()
	check(not main.p2_pet_spr.flip_h and "_move_1" in main.p2_pet_spr.texture.resource_path, "anim8 pet unflips + distance frame right")
	main.p2_pet_spr.set_meta("pet_vel", Vector2.ZERO)
	main._sf_tick()
	check("_idle" in main.p2_pet_spr.texture.resource_path, "anim8 pet idles when its velocity stops")
	# pet physics tracks its own velocity toward the hero
	main.progression.player_pos = Vector2(2000, 2000)
	main.p2_pet_spr.position = Vector2(2000, 2000) - Vector2(32, 64)
	main._p2_physics(0.1)
	check((main.p2_pet_spr.get_meta("pet_vel", Vector2.ZERO) as Vector2).length() > 24.0, "anim8 pet physics records catch-up velocity")

	# --- mount move wiring ---
	main.progression.active_mount = "mount_ash_horse"
	if not ("mount_ash_horse" in main.progression.mounts_owned):
		main.progression.mounts_owned.append("mount_ash_horse")
	main.p2_mounted = true
	main._p2_refresh_companions()
	check(main.p2_mount_spr.visible, "anim8 mount visible")
	main.p2_mount_spr.set_meta("mount_vel", Vector2(-200, 40))
	main.p2_mount_spr.set_meta("mount_dist", 0.0)
	main._sf_tick()
	check(main.p2_mount_spr.flip_h and "_move_" in main.p2_mount_spr.texture.resource_path, "anim8 mount move frame + flip left " + main.p2_mount_spr.texture.resource_path)
	main.p2_mount_spr.set_meta("mount_vel", Vector2.ZERO)
	main._sf_tick()
	check("_idle" in main.p2_mount_spr.texture.resource_path, "anim8 mount idles at rest")
	main.p2_mounted = false
	main._p2_refresh_companions()

	# --- smoothed bars: target set, width eases, text instant ---
	main.progression.hero_hp = main.progression.max_hp()
	main._update_hud()
	main._sf_tick()
	var full_w: float = main.hud_hp_bar.size.x
	main.progression.hero_hp = maxi(1, main.progression.max_hp() / 2)
	main._update_hud()
	check(main.hud_hp_bar.size.x > full_w * 0.6, "anim8 hp bar does not jump on damage")
	check(main.hud_hp_text.text.begins_with(str(main.progression.hero_hp)), "anim8 hp text instant")
	for _i in range(120):
		main._ui_bar_tick(main.hud_hp_bar, 1.0 / 60.0)
	check(absf(main.hud_hp_bar.size.x - 362.0 * 0.5) < 2.0, "anim8 hp bar settles at target %.1f" % main.hud_hp_bar.size.x)

	# --- UI fade/slide: dialogue opens animated, ends at home/full alpha ---
	main.dialogue_box.visible = false
	main._fx_show_line("anim8 test line", "npc_blip_soft")
	check(main.dialogue_box.visible and main.dialogue_box.modulate.a < 1.0, "anim8 dialogue fades in")
	for _i in range(60):
		await process_frame
	check(main.dialogue_box.modulate.a > 0.99, "anim8 dialogue fade completes")
	var home: Vector2 = main.dialogue_box.get_meta("ui_home_pos", main.dialogue_box.position)
	check(main.dialogue_box.position.distance_to(home) < 1.0, "anim8 dialogue slide lands home")

	print("AUDIT_ANIM8 failures=", failures)
	quit(1 if failures > 0 else 0)
