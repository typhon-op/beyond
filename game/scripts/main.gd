extends "res://scripts/systems/save_title_flow.gd"
## Beyond the Veil (ما وراء الحِجاب) — main lifecycle only.
## P3-5 module split: systems live in scripts/systems/ as one
## inheritance chain (state_data -> core_util -> world_regions ->
## mobs_bosses -> combat_player -> hud_dialogue ->
## economy_inventory -> towns_dungeons_tower -> services_ui ->
## quests_replay -> save_title_flow -> main). Shared state is in
## state_data.gd. Controls: WASD/arrows, hold Space/J attack,
## Shift/K dodge, L heavy, E interact, C craft, Q swap, Esc pause,
## F5 save, F9 load. Touch: thumbstick + buttons.


func _exit_tree() -> void:
	# R2 exit-leak fix: chunk-culled ground tiles keep an off-tree
	# "template" Sprite2D per registered tile (12k+) so post-registration
	# mutations (path tint, pool scale) survive until first spawn. Those
	# orphans are not freed by SceneTree teardown and leaked CanvasItem
	# RIDs + their textures at exit. Free them here; specs keep
	# path/pos/scale/z/modulate/rotation, so a re-added main respawns
	# tiles from data (chunk managers already handle template == null).
	for key in mx_tiles_by_chunk:
		for spec in mx_tiles_by_chunk[key]:
			for node_key in ["template", "spr"]:
				var node = spec.get(node_key)
				if node != null and is_instance_valid(node) and not (node as Node).is_inside_tree():
					(node as Node).free()
				spec[node_key] = null


func _ready() -> void:
	get_tree().set_auto_accept_quit(false) # WM close -> pause/confirm, never instant exit
	get_tree().quit_on_go_back = false # Android Back is separate: without this it quits despite the notification handler
	get_viewport().size_changed.connect(func() -> void: _p07_apply_safe_layout(true)) # P0-7 expand + safe area
	_p07_apply_safe_layout(true)
	rng.randomize()
	_vrisk_boot_begin()
	await get_tree().process_frame # loading screen paints before heavy work
	_vrisk_boot_stage("الإعدادات والصوت", 0.15)
	_load_settings()
	_r03_bind_gamepad() # R03
	_setup_audio()
	_apply_settings()
	await get_tree().process_frame
	_vrisk_boot_stage("القصة والعالم", 0.35)
	_load_narrative_json()
	_qst_load() # P2-6 quest data
	_build_world()
	_jinn_build_world() # v2.5 Jinn world dressing/fauna/flame classes
	await get_tree().process_frame
	_vrisk_boot_stage("الواجهة واللمس", 0.72)
	_build_hud()
	_jinn_build_hud(hud_layer)
	hud_status.text = "" # _fx_: awakening is New-Game one-shot, never seeded at boot
	_show_region("عَتَبَة الرَّماد")
	_set_ambience("hub", true)
	_show_title()
	_vrisk_boot_stage("اللمسات الأخيرة", 0.9)
	_sync_boss_portrait() # build lazy title/name/intro/logo modules under loading screen
	await get_tree().process_frame
	_vrisk_boot_finish()
	print("[BeyondTheVeil] cycle1 ready")


# ---------- main loop / input ----------
func _physics_process(delta: float) -> void:
	if not vrisk_boot_ready:
		return
	if paused or not game_started or title_panel.visible:
		return
	if service_open:
		return
	_p05_tick(delta) # P0-5 heavy tutorial approach trigger + card expiry
	_v01_tick(delta) # V01 first ten minutes, by doing
	_vs_physics(delta)
	_ra_physics(delta)
	_rb_physics(delta)
	_rc_physics(delta)
	_mx_physics(delta)
	_st_physics(delta)
	_p2_physics(delta)
	_fr_physics(delta)
	_bm_physics(delta) # unique boss mechanisms
	_td_physics(delta) # world drops: bob/beam/magnet pickup
	autosave_timer += delta
	if autosave_timer >= AUTOSAVE_INTERVAL:
		autosave_timer = 0.0
		autosave()
	if dialogue_timer > 0.0:
		dialogue_timer -= delta
		if dialogue_timer <= 0.0:
			dialogue_box.visible = false
			dialogue_label.visible = false
			dialogue_portrait.visible = false
	attack_timer = maxf(0.0, attack_timer - delta)
	dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
	class_skill_cd = maxf(0.0, class_skill_cd - delta) # S05
	st_swap_cd = maxf(0.0, st_swap_cd - delta)
	st_cast_root = maxf(0.0, st_cast_root - delta)
	meter_idle += delta
	if meter_idle > 6.0 and meter > 0.0:
		meter = maxf(0.0, meter - 5.0 * delta)
		_update_hud()
	if heavy_windup >= 0.0:
		heavy_windup -= delta
		if heavy_windup < 0.0:
			_release_heavy()
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if stick_active and stick_vector.length() > 0.15:
		dir = stick_vector
	var hero_prev_pos := progression.player_pos # anim8: distance-based walk
	if dodge_timer > 0.0:
		dodge_timer -= delta
		progression.player_pos += dodge_dir * DODGE_SPEED * delta
	elif dir.length() > 0.0:
		hero_facing = dir.normalized()
		var cast_mult := (0.70 if _st_perk(30, "b") else 0.45) if st_cast_root > 0.0 else 1.0
		progression.player_pos += _rb_move_velocity(dir.normalized() * HERO_SPEED * _ra_speed_mult() * _rb_speed_mult() * _rc_speed_mult() * cast_mult * _p2_speed_mult(), delta) * delta
	progression.player_pos.x = clampf(progression.player_pos.x, WORLD.position.x + 20.0, WORLD.position.x + WORLD.size.x - 20.0)
	if progression.player_pos.x < -2400.0 and absf(progression.player_pos.y) <= 2700.0 and not _rc_waste_allowed(progression.player_pos):
		progression.player_pos.x = -2400.0
		if rc_tree_msg_cd <= 0.0:
			rc_tree_msg_cd = 4.0
			_update_hud("أرض البوار لا تملك إلا من رفض الثمرة. الثابت وحده يدخل.")
	progression.player_pos.y = clampf(progression.player_pos.y, WORLD.position.y + 40.0, WORLD.position.y + WORLD.size.y - 20.0)
	_p2_clamp_arena()
	_p22_clamp_player() # P2-2 interior clamp + wall collision
	_lair_tick(delta) # v2.3 lair session clamp/waves/gate
	_resolve_collision()
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos
	_apply_depth()
	_update_prompt()
	hero_moving = dir.length() > 0.0 and dodge_timer <= 0.0
	hero_anim += delta
	attack_flash = maxf(0.0, attack_flash - delta)
	# anim8: hysteresis facing (cardinal + 8-dir); diagonal hero art, when
	# painted, is picked up by _dir8_tex_path, else exact cardinal fallback.
	var facing := _hero_facing()
	var facing_name := String(facing[0])
	var facing8 := String(facing[1])
	hurt_flash = maxf(0.0, hurt_flash - delta)
	var hero_tex := ""
	if hurt_flash > 0.0:
		hero_tex = _dir8_tex_path("res://assets/sprites/btv_char_hero_hurt_%s_v05.png", facing8, facing_name)
	elif attack_flash > 0.0:
		hero_tex = _dir8_tex_path("res://assets/sprites/btv_char_hero_atk1_strike_%s_v05.png", facing8, facing_name)
	elif hero_moving:
		var seq := [1, 2, 3, 4] # painted stride/passing/opposite/passing
		# Walk frame by ground travelled (post-collision), not wall clock:
		# pushing a wall holds the stride, mount speed strides faster.
		var walked := progression.player_pos.distance_to(hero_prev_pos)
		if walked > 240.0:
			walked = 0.0 # teleport/clamp jump never spins the cycle
		var walk_template := "res://assets/sprites/btv_char_hero_walk_%d_" % seq[_hero_advance_walk(walked)] + "%s_v05.png"
		hero_tex = _dir8_tex_path(walk_template, facing8, facing_name)
	elif int(hero_anim * 1.6) % 2 == 1:
		hero_tex = _dir8_tex_path("res://assets/sprites/btv_char_hero_idle_2_%s_v05.png", facing8, facing_name)
	else:
		hero_tex = _dir8_tex_path("res://assets/sprites/btv_char_hero_idle_%s_v05.png", facing8, facing_name)
	if hero_tex != fr_hero_tex_key:
		fr_hero_tex_key = hero_tex
		hero.texture = _tex(hero_tex)
	_apply_hero_look() # v2.3 armor/helm layers + held weapon glow
	# region title fade
	var now_region := _mx_region_at(progression.player_pos)
	if now_region != region:
		region = now_region
		if not (region in progression.visited_regions): progression.visited_regions.append(region)
		_narrative_trigger("region_" + region)
		_qst_event("enter", region, 1) # P2-6 quest enter
		_set_ambience(region)
		autosave()
		_show_region(_mx_region_name(region))
	if region_title_timer > 0.0:
		region_title_timer -= delta
		hud_region.modulate.a = clampf(region_title_timer / 0.45, 0.0, 1.0)
		hud_region_bg.modulate.a = hud_region.modulate.a
		if region_title_timer <= 0.0:
			hud_region.visible = false
			hud_region_bg.visible = false
	if popup_timer > 0.0:
		popup_timer -= delta
		popup_label.modulate.a = clampf(popup_timer / 0.35, 0.0, 1.0)
	# ember patches: 4 dmg/s
	patch_tick += delta
	if patch_tick >= 0.5:
		patch_tick = 0.0
		for patch in patches:
			if patch.has_point(progression.player_pos) and dodge_timer <= 0.0:
				progression.hero_hp -= 2
				_floater("-2 جمر", progression.player_pos, Color("#E86A2C"))
				_update_hud()
				if progression.hero_hp <= 0:
					_die()
	# hold attack / hold interact (harvest strikes on strike_time cadence)
	if Input.is_action_pressed("attack") or touch_attack:
		try_attack()
	if Input.is_action_pressed("interact") or touch_interact:
		harvest_timer -= delta
		if harvest_timer <= 0.0:
			var n := nearest_node()
			if not n.is_empty() and progression.player_pos.distance_to(npc_pos) > 72.0:
				strike_node(n)
				harvest_timer = _p25_gather_time(n)
	else:
		harvest_timer = 0.0
	for m in fr_active_monsters:
		_update_monster(m, delta) # active-set only; node respawn ticks 1Hz in _fr_physics
	var dead_proj: Array = []
	for p in projectiles:
		if bool(p.get("friendly", false)):
			continue
		p["pos"] += p["vel"] * delta
		p["life"] = float(p["life"]) - delta
		(p["poly"] as Sprite2D).position = p["pos"] - Vector2(16, 16)
		(p["poly"] as Sprite2D).rotation += delta * 6.0
		if progression.player_pos.distance_to(p["pos"]) < 24.0:
			if damage_hero(int(p["dmg"]), int(p["acc"])) and bool(p.get("poison", false)):
				ra_hero_poison = 5.0
			dead_proj.append(p)
		elif float(p["life"]) <= 0.0 or not WORLD.has_point(p["pos"]):
			dead_proj.append(p)
	for p in dead_proj:
		_release_proj_sprite(p["poly"])
		projectiles.erase(p)
	var dead_f: Array = []
	for f in floaters:
		f["timer"] = float(f["timer"]) - delta
		(f["label"] as Label).position.y -= 34.0 * delta
		(f["label"] as Label).modulate.a = clampf(float(f["timer"]) / 0.5, 0.0, 1.0)
		if float(f["timer"]) <= 0.0:
			dead_f.append(f)
	for f in dead_f:
		_release_floater(f["label"])
		floaters.erase(f)


func _r03_bind_gamepad() -> void:
	# R03: runtime InputMap so keyboard/touch unchanged; pad verbs share actions.
	var btns := {"attack": JOY_BUTTON_RIGHT_SHOULDER, "dodge": JOY_BUTTON_B, "interact": JOY_BUTTON_A,
		"heavy": JOY_BUTTON_Y, "swap_weapon": JOY_BUTTON_LEFT_SHOULDER, "craft": JOY_BUTTON_X,
		"pause_game": JOY_BUTTON_START, "move_left": JOY_BUTTON_DPAD_LEFT, "move_right": JOY_BUTTON_DPAD_RIGHT,
		"move_up": JOY_BUTTON_DPAD_UP, "move_down": JOY_BUTTON_DPAD_DOWN}
	for action in btns:
		var ev := InputEventJoypadButton.new(); ev.button_index = btns[action]; ev.device = -1
		if not InputMap.action_has_event(action, ev): InputMap.action_add_event(action, ev)
	var axes := {"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
		"move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0]}
	for action in axes:
		var ev2 := InputEventJoypadMotion.new(); ev2.axis = axes[action][0]; ev2.axis_value = axes[action][1]; ev2.device = -1
		InputMap.action_add_event(action, ev2)
	for action in ["pad_potion", "pad_inventory", "pad_map", "pad_class_skill", "pad_mount"]:
		if not InputMap.has_action(action): InputMap.add_action(action)
	var extra := {"pad_potion": JOY_BUTTON_RIGHT_STICK, "pad_inventory": JOY_BUTTON_BACK,
		"pad_map": JOY_BUTTON_LEFT_STICK, "pad_class_skill": JOY_BUTTON_GUIDE, "pad_mount": JOY_BUTTON_MISC1}
	# Guide/Misc may be absent on some pads; class skill also on LT via motion check in _input.
	for action in extra:
		var ev3 := InputEventJoypadButton.new(); ev3.button_index = extra[action]; ev3.device = -1
		InputMap.action_add_event(action, ev3)
	# Space is attack, never menu confirm.
	for ev4 in InputMap.action_get_events("ui_accept"):
		if ev4 is InputEventKey and (ev4 as InputEventKey).keycode == KEY_SPACE:
			InputMap.action_erase_event("ui_accept", ev4)


func _input(event: InputEvent) -> void:
	# R03 B: menus back, gameplay dodge (dodge action fallthrough).
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed and (event as InputEventJoypadButton).button_index == JOY_BUTTON_B:
		if paused or service_open or title_panel.visible or not game_started:
			get_viewport().set_input_as_handled(); _handle_back("key"); return
	if event.is_action_pressed("pad_inventory") and game_started and not paused:
		_vs_open_inventory(); return
	if event.is_action_pressed("pad_map") and game_started and not paused:
		_vs_toggle_minimap(); return
	if event.is_action_pressed("pad_potion") and game_started and not paused and not service_open:
		_vs_use_hotbar(0); return
	if event is InputEventJoypadMotion and (event as InputEventJoypadMotion).axis == JOY_AXIS_TRIGGER_LEFT and (event as InputEventJoypadMotion).axis_value > 0.6 and game_started and not paused and not service_open:
		try_class_skill(); return
	# Back/Escape must win over focused sliders, checkboxes, buttons and the
	# Arabic LineEdit, so handle it before GUI input instead of _unhandled_input.
	# KEY_BACKSPACE is a different key and still edits the hero name.
	var is_back_key := event is InputEventKey and (event as InputEventKey).pressed \
		and not (event as InputEventKey).echo \
		and ((event as InputEventKey).keycode == KEY_BACK or (event as InputEventKey).physical_keycode == KEY_BACK)
	if is_back_key or event.is_action_pressed("pause_game") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_handle_back("key")


func _unhandled_input(event: InputEvent) -> void:
	# P0-3: owner release is honoured even if a modal layer opened mid-hold,
	# otherwise the stick would stay stuck after the layer closes.
	if event is InputEventScreenTouch and not (event as InputEventScreenTouch).pressed and stick_touch_index == (event as InputEventScreenTouch).index:
		_clear_stick()
		return
	if event is InputEventMouseButton and not (event as InputEventMouseButton).pressed and stick_touch_index == -2:
		_clear_stick()
		return
	if paused or not game_started or title_panel.visible:
		return
	if _fx_dialogue_tap(event): return # _fx_ hook: tap dismisses/advances dialogue
	if event is InputEventKey and event.pressed and not event.echo:
		match (event as InputEventKey).keycode:
			KEY_I: _vs_open_inventory(); return
			KEY_T: _vs_open_skills(); return
			KEY_M: _vs_toggle_minimap(); return
			KEY_R: _p2_toggle_mount(); return
			KEY_1: _vs_use_hotbar(0); return
			KEY_2: _vs_use_hotbar(1); return
			KEY_3:
				if (event as InputEventKey).shift_pressed: _st_open_tome_picker()
				else: _vs_use_hotbar(2)
				return
			KEY_4: _vs_use_hotbar(3); return
			KEY_ESCAPE:
				if service_open: _vs_close_service(); return
	if service_open:
		return
	if (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		var cf_design := _p07_to_design((event as InputEventWithModifiers).position) if event is InputEventMouseButton else _p07_to_design((event as InputEventScreenTouch).position)
		if cf_design.distance_to(stick_base) >= 130.0:
			var cf_zoom := camera.zoom.x if camera and camera.zoom.x > 0.0 else 1.5
			_cf_tap_target(progression.player_pos + (cf_design - Vector2(800, 450)) / cf_zoom)
	if event.is_action_pressed("interact"):
		interact()
	elif event.is_action_pressed("craft"):
		if progression.player_pos.distance_to(anvil_pos) <= INTERACT_RANGE:
			craft_sword()
		else:
			_update_hud("اذهب إلى السندان في عَتَبَة الرَّماد للصنع.")
	elif event.is_action_pressed("dodge"):
		try_dodge()
	elif event.is_action_pressed("heavy"):
		try_heavy()
	elif event.is_action_pressed("swap_weapon"):
		swap_weapon()
	elif event.is_action_pressed("save_game"):
		save_game()
	elif event.is_action_pressed("load_game"):
		load_game()
	# P0-3: the stick has one owner. Other fingers (attack/dodge/etc.) and
	# emulated mouse events must never move, steal, or release it.
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var mb_pos := _p07_to_design(mb.position) # P0-7: viewport -> HUD design coords
		if mb.pressed and stick_touch_index == -1 and (mb_pos.distance_to(stick_base) < 100.0 or (bool(settings.get("floating_stick", false)) and mb_pos.x < 700.0 and mb_pos.y > 420.0)):
			if bool(settings.get("floating_stick", false)) and mb_pos.distance_to(stick_base) >= 100.0:
				stick_base = mb_pos
			stick_active = true
			stick_touch_index = -2
		elif not mb.pressed and stick_touch_index == -2:
			_clear_stick()
	if event is InputEventMouseMotion and stick_active and stick_touch_index == -2:
		var offset: Vector2 = (_p07_to_design((event as InputEventMouseMotion).position) - stick_base).limit_length(56.0)
		stick_knob_poly.position = stick_base + offset - stick_knob_poly.size * 0.5
		stick_vector = offset / 56.0
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		var st_pos := _p07_to_design(st.position) # P0-7: viewport -> HUD design coords
		if st.pressed:
			if stick_touch_index == -1 and (st_pos.distance_to(stick_base) < 130.0 or (bool(settings.get("floating_stick", false)) and st_pos.x < 700.0 and st_pos.y > 420.0)):
				if bool(settings.get("floating_stick", false)) and st_pos.distance_to(stick_base) >= 130.0:
					stick_base = st_pos
				stick_active = true
				stick_touch_index = st.index
		elif stick_touch_index == st.index:
			_clear_stick()
	if event is InputEventScreenDrag and stick_active and stick_touch_index == (event as InputEventScreenDrag).index:
		var offset2: Vector2 = (_p07_to_design((event as InputEventScreenDrag).position) - stick_base).limit_length(56.0)
		stick_knob_poly.position = stick_base + offset2 - stick_knob_poly.size * 0.5
		stick_vector = offset2 / 56.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_clear_stick()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		_clear_stick()
		autosave()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_handle_back("notification") # Android Back: pause/close/confirm — never instant exit


func _process(delta: float) -> void:
	_jinn_tick(delta) # v2.5 fauna/smoke/ashfall (also on title dusk)
	_p07_apply_safe_layout() # P0-7: cheap cached check; expands late full-screen overlays too
	if not vrisk_boot_ready:
		return
	_sync_boss_portrait()
	_n02_tick(delta) # N02 Whisperer, rare, gates nothing
	_vrisk_tick()
	if memory_timer > 0.0:
		memory_timer -= delta
		if memory_timer <= 0.0 and memory_card:
			memory_card.visible = false
			memory_label.visible = false
	if hold_btn and is_instance_valid(hold_btn) and hold_btn.is_pressed():
		hold_time += delta
		hold_btn.text = "%s (%.1f/%.0f)" % [hold_label, minf(hold_time, hold_needed), hold_needed]
		if hold_time >= hold_needed:
			var cb := hold_cb
			hold_btn = null
			cb.call()
