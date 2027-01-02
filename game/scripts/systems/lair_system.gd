extends "res://scripts/systems/hud_dialogue.gd"

## Beyond the Veil — v2.3 boss lairs, hero stats, signature loot, pets.
## Chain: ... hud_dialogue -> lair_system -> economy_inventory -> ...

# ---------- v2.3 boss lairs / hero stats / signature loot / pets ----------
func _lair_lore(key: String) -> Dictionary:
	for e in narrative_json.get("boss_lore", []):
		if e is Dictionary and String(e.get("boss_id", "")) == key:
			return e
	return {}

func _lair_boss_name(key: String) -> String:
	# Localized boss display name from narrative boss_lines when mapped.
	var entry := _boss_entry(key) # lair key == boss_lines boss_id
	var boss_name := _locf(entry, "name_ar") if not entry.is_empty() else ""
	return boss_name if boss_name != "" else String(BOSS_LAIR[key]["name_ar"])


func _lair_door_pos(key: String) -> Vector2:
	var arena: Rect2 = BOSS_LAIR[key]["arena"]
	return Vector2(arena.position.x + arena.size.x * 0.5, arena.position.y + arena.size.y + 90.0)

func _lair_is_open(key: String) -> bool:
	return String(BOSS_LAIR[key]["key"]) == "" or key in progression.lair_opened

func _lair_boss_defeated(key: String) -> bool:
	var bid: String = {"bridge":"boss_bridge_keeper","proud":"boss_proud","qabid":"boss_qabid"}.get(key,"")
	if bid == "":
		for d in [RA_BOSS_DEFS,RB_BOSS_DEFS,RC_BOSS_DEFS,FR_WARDENS]:
			if d.has(key): bid = String(d[key]["id"])
	return bid in progression.defeated_bosses or int((progression.boss_log.get(key,{}) as Dictionary).get("kills",0)) > 0

func _lair_build_doors() -> void:
	for key in BOSS_LAIR:
		if key in ["proud", "qabid"]:
			continue # tower floors keep their rooms/gates
		var pos := _lair_door_pos(key)
		var spr := _sprite("res://assets/sprites/btv_prop_lair_door_%s_v04.png" % String(BOSS_LAIR[key]["family"]), pos - Vector2(64, 120), 2.0)
		if not ResourceLoader.exists("res://assets/sprites/btv_prop_lair_door_%s_v04.png" % String(BOSS_LAIR[key]["family"])):
			spr.texture = _tex("res://assets/sprites/btv_prop_bridge_gate_v01.png")
		spr.z_index = _depth_z(pos.y)
		spr.modulate = Color(1.15, 1.05, 0.85) if _lair_is_open(key) else Color(0.75, 0.72, 0.8)
		lair_door_sprites[key] = spr
		var def: Dictionary = BOSS_LAIR[key]
		# F3: lair name is a clamped HUD banner (see _f3_lair_banner_tick), not a world label cut at screen edge.

func _lair_door_text(key: String) -> String:
	var def: Dictionary = BOSS_LAIR[key]
	var lore := _lair_lore(key)
	var lines: Array = []
	lines.append("%s — %s" % [_lair_boss_name(key), _locf(lore, "title_ar")])
	lines.append(_locf(lore, "inscription_ar"))
	lines.append(_tr("مستوى الزعيم %d · %s · مستواك %d", "Boss level %d · %s · Your level %d") % [int(def["level"]), _rank_text(int(def["rank"])), progression.hero_level()])
	if progression.hero_level() <= int(def["level"]) - 8:
		lines.append(_tr("خطر: مستوى الزعيم %d — مستواك %d", "Danger: boss level %d — your level %d") % [int(def["level"]), progression.hero_level()])
	lines.append(_tr("نقطة الضعف: %s", "Weakness: %s") % _locf(def, "weak_ar"))
	lines.append(_locf(lore, "weakness_reason_ar"))
	if String(def["key"]) != "" and not (key in progression.lair_opened):
		lines.append("يحتاج: %s (عندك %d). مصدره: أقوياء المنطقة، صندوق زنزانتها، أو تاجر عند الباب بـ٨٠٠ فلس." % [_item_name(String(def["key"])), progression.count(String(def["key"]))])
	elif key in progression.lair_opened:
		lines.append("الباب مفتوح منذ زيارتك الأولى. الدخول مجاني.")
	return "\n".join(lines)

func _lair_try_door(key: String) -> String:
	if not (key in progression.lair_discovered):
		progression.lair_discovered.append(key)
	var def: Dictionary = BOSS_LAIR[key]
	if String(def["key"]) != "" and not (key in progression.lair_opened):
		if progression.count(String(def["key"])) > 0:
			progression.add_item(String(def["key"]), -1)
			progression.lair_opened.append(key)
			_popup("فتحتَ وكر %s!" % String(def["name_ar"]))
			play_sfx("shard_pickup")
			if lair_door_sprites.has(key):
				(lair_door_sprites[key] as Sprite2D).modulate = Color(1.15, 1.05, 0.85)
			_lair_enter(key)
			return "lair_open_" + key
		var acts: Array = []
		if progression.count("seal_fals") >= 800:
			acts.append(["اشترِ %s بـ٨٠٠ فلس من تاجر الباب" % _item_name(String(def["key"])), func() -> void:
				progression.add_item("seal_fals", -800)
				progression.add_item(String(def["key"]), 1)
				_vs_close_service()
				_lair_try_door(key)])
		acts.append(["رجوع", func() -> void: _vs_close_service()])
		_vs_open_service("باب وكر %s" % String(def["name_ar"]), _lair_door_text(key), acts)
		return "lair_locked_" + key
	_lair_enter(key)
	return "lair_enter_" + key

func _lair_layout(key: String) -> Dictionary:
	# Interior rooms live far from the overworld (like dungeons); the door is at
	# the real arena, a portal in the gate room leads into the real arena.
	var idx := BOSS_LAIR.keys().find(key)
	var o := Vector2(14000.0 + float(idx) * 1400.0, 14000.0)
	var gate := Rect2(o.x, o.y - 360, 560, 360)
	var ante := Rect2(o.x, o.y, 560, 360)
	var side := Rect2(o.x + 560, o.y, 220, 360)
	return {"arena": BOSS_LAIR[key]["arena"], "gate": gate, "ante": ante, "side": side,
		"total": Rect2(o.x, o.y - 360, 780, 720),
		"entry": Vector2(ante.position.x + 280, ante.position.y + 300),
		"mural": Vector2(ante.position.x + 280, ante.position.y + 70),
		"tool": Vector2(gate.position.x + 280, gate.position.y + 300),
		"portal": Vector2(gate.position.x + 280, gate.position.y + 60),
		"side_chest": Vector2(side.position.x + 110, side.position.y + 180)}

func _lair_cleanup() -> void:
	if lair_session.is_empty():
		return
	for m in lair_session.get("monsters", []):
		if m is Dictionary and m.get("alive", false):
			m["alive"] = false
			if m.get("poly") and is_instance_valid(m["poly"]): (m["poly"] as Node).queue_free()
			if m.get("bar") and is_instance_valid(m["bar"]): (m["bar"] as Node).queue_free()
			if m.get("bar_bg") and is_instance_valid(m["bar_bg"]): (m["bar_bg"] as Node).queue_free()
	var node = lair_session.get("node")
	if node and is_instance_valid(node):
		(node as Node).queue_free()
	lair_session = {}
	lair_tool_ready = ""

func _lair_enter(key: String) -> void:
	play_sfx("door_open")
	_lair_cleanup()
	_p22_cleanup()
	var def: Dictionary = BOSS_LAIR[key]
	var lay := _lair_layout(key)
	var quiet: bool = _lair_boss_defeated(key)
	var node := Node2D.new()
	node.name = "Lair_" + key
	add_child(node)
	var fam_colors := {"foundry": Color(0.16, 0.10, 0.07, 0.97), "cave_forest": Color(0.08, 0.12, 0.09, 0.97), "cave_marsh": Color(0.07, 0.13, 0.12, 0.97), "ruin_desert": Color(0.17, 0.13, 0.08, 0.97), "ruin": Color(0.12, 0.11, 0.10, 0.97), "ruin_void": Color(0.10, 0.08, 0.16, 0.97), "cave_ash": Color(0.13, 0.11, 0.10, 0.97), "cave_east": Color(0.08, 0.10, 0.16, 0.97), "ruin_white": Color(0.20, 0.19, 0.16, 0.97), "ruin_drowned": Color(0.07, 0.12, 0.14, 0.97), "tower": Color(0.12, 0.10, 0.14, 0.97)}
	var floor_c: Color = fam_colors.get(String(def["family"]), Color(0.12, 0.11, 0.10, 0.97))
	for room in ["gate", "ante", "side"]:
		_rect(lay[room].position, lay[room].size, floor_c, node).z_index = -40
	# floor tiles (family variant art, derived)
	var tile := "res://assets/sprites/btv_tile_lair_%s_v04.png" % String(def["family"])
	if not ResourceLoader.exists(tile):
		var fam_map := {"foundry": "foundry", "ruin_void": "void", "tower": "void", "cave_east": "void"}
		tile = "res://assets/sprites/btv_tile_lair_floor_%s_v04.png" % String(fam_map.get(String(def["family"]), "cave" if String(def["family"]).begins_with("cave") else "ruin"))
	if ResourceLoader.exists(tile):
		for room in ["gate", "ante"]:
			var r: Rect2 = lay[room]
			for tx in range(int(r.position.x), int(r.position.x + r.size.x), 128):
				for ty in range(int(r.position.y), int(r.position.y + r.size.y), 128):
					var ft := _sprite(tile, Vector2(tx, ty), 2.0, -38)
					ft.modulate = Color(0.7, 0.68, 0.72)
					ft.reparent(node)
	# walls: perimeter + partitions with gaps (gate gap blocked until gatekeeper falls)
	var total: Rect2 = lay["total"]
	var arena: Rect2 = lay["arena"]
	var o: Vector2 = lay["ante"].position
	var walls: Array = [
		Rect2(total.position.x, total.position.y, 780, 30),
		Rect2(total.position.x, total.position.y + total.size.y - 30, 780, 30),
		Rect2(total.position.x, total.position.y, 30, total.size.y),
		Rect2(total.position.x + 750, total.position.y, 30, total.size.y),
		Rect2(o.x, o.y - 15, 220, 30),
		Rect2(o.x + 340, o.y - 15, 220, 30),
		Rect2(o.x + 545, o.y - 360, 30, 490),
		Rect2(o.x + 545, o.y + 250, 30, 110),
	]
	for w in walls:
		_rect(w.position, w.size, Color("#2E2620"), node).z_index = _depth_z(w.position.y + w.size.y)
		_rect(w.position, Vector2(w.size.x, 7), Color("#C47F42"), node).z_index = _depth_z(w.position.y + w.size.y) + 1
	# mural + signature prop + labels
	var mframe := _sprite("res://assets/sprites/btv_prop_lair_mural_frame_v04.png", lay["mural"] - Vector2(82, 62), 0.64)
	mframe.z_index = _depth_z(lay["mural"].y) - 1
	mframe.modulate = Color(0.75, 0.68, 0.55, 0.8)
	mframe.reparent(node)
	var mural := _sprite("res://assets/sprites/btv_prop_lair_mural_v04.png", lay["mural"] - Vector2(96, 72), 1.5)
	mural.z_index = _depth_z(lay["mural"].y)
	mural.modulate = Color(1.3, 1.15, 0.8) if quiet else Color.WHITE
	mural.reparent(node)
	var prop := _sprite("res://assets/sprites/btv_prop_lair_%s_v04.png" % key, Vector2(lay["gate"].position.x + 90, lay["gate"].position.y + 90) - Vector2(48, 72), 1.5)
	if not ResourceLoader.exists("res://assets/sprites/btv_prop_lair_%s_v04.png" % key):
		prop.texture = _tex("res://assets/sprites/btv_prop_brazier_v05.png")
	prop.z_index = _depth_z(lay["gate"].position.y + 90)
	prop.reparent(node)
	_label("جدارية %s" % String(def["name_ar"]), lay["mural"] + Vector2(-200, 30), 20, Color("#F2B544"), node)
	_label(_locf(def, "prop_ar"), Vector2(lay["gate"].position.x + 90, lay["gate"].position.y + 100), 18, Color("#D8D2C4"), node)
	_label("أداة الضعف" if not quiet else "تمثال حارس البوابة", lay["tool"] + Vector2(-200, -70), 20, Color("#6FC7E8"), node)
	_label("الغرفة الجانبية", lay["side_chest"] + Vector2(-200, -90), 18, Color("#F2B544"), node)
	lair_session = {"key": key, "node": node, "layout": lay, "walls": walls, "monsters": [],
		"wave": 0, "in_arena": false, "gatekeeper": {}, "gate_cleared": quiet, "small_key": quiet, "tool_taken": false, "quiet": quiet}
	progression.player_pos = lay["entry"]
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.limit_left = int(lay["total"].position.x) - 400
	camera.limit_top = int(lay["total"].position.y) - 400
	camera.limit_right = int(lay["total"].position.x + lay["total"].size.x) + 400
	camera.limit_bottom = int(lay["total"].position.y + lay["total"].size.y) + 400
	camera.position = progression.player_pos
	if quiet:
		_update_hud("وكر هادئ بعد النصر. الجدارية تتوهّج، وحارس البوابة تمثال. تقدّم إلى الصدى.")
	else:
		_lair_spawn_wave(1)
		_update_hud("وكر %s — مستوى %d. %s" % [def["name_ar"], int(def["level"]), String(_lair_lore(key).get("inscription_ar", ""))])
	_show_region("وكر %s" % String(def["name_ar"]))
	_boss_splash(key, quiet)
	call("autosave")

func _lair_spawn_wave(wave: int) -> void:
	var key := String(lair_session["key"])
	var def: Dictionary = BOSS_LAIR[key]
	var lay: Dictionary = lair_session["layout"]
	lair_session["wave"] = wave
	var mobs: Array = def["mobs"]
	for i in range(2):
		var typ := String(mobs[(wave * 2 + i) % mobs.size()])
		var p: Vector2 = lay["ante"].position + Vector2(150.0 + 260.0 * float(i), 130.0 + 60.0 * float(wave))
		_add_monster(typ, p)
		var m: Dictionary = monsters[monsters.size() - 1]
		m["lair"] = key
		lair_session["monsters"].append(m)
	_popup("وكر %s — الموجة %d من ٢" % [def["name_ar"], wave])
	_fr_refresh_spatial(); _fr_refresh_active(true)

func _lair_spawn_gatekeeper() -> void:
	var key := String(lair_session["key"])
	var def: Dictionary = BOSS_LAIR[key]
	var lay: Dictionary = lair_session["layout"]
	var typ := String(def["mobs"][def["mobs"].size() - 1])
	_add_monster(typ, lay["gate"].position + Vector2(280, 170))
	var m: Dictionary = monsters[monsters.size() - 1]
	m["lair"] = key
	m["elite"] = true
	m["gatekeeper"] = true
	m["hp"] = int(m["hp"]) * 3
	m["max_hp"] = m["hp"]
	m["shield"] = int(m["shield"]) + 40
	(m["poly"] as Sprite2D).scale *= 1.35
	lair_session["gatekeeper"] = m
	lair_session["monsters"].append(m)
	_popup("حارس بوابة %s! اهزمه لتفتح الصالة وتأخذ أداة الضعف." % String(def["name_ar"]))
	_fr_refresh_spatial(); _fr_refresh_active(true)


# F3: lair-name banner under top HUD, clamped to design canvas (1600x900);
# p07 safe-layout transform then keeps it inside every resolution.
func _f3_banner_rect() -> Rect2:
	var w := minf(680.0, P07_DESIGN_SIZE.x - 32.0)
	var x := clampf((P07_DESIGN_SIZE.x - w) * 0.5, 16.0, P07_DESIGN_SIZE.x - w - 16.0)
	return Rect2(Vector2(x, 158.0), Vector2(w, 44.0))

func _f3_lair_banner_tick() -> void:
	if not hud_layer:
		return
	var best := ""
	var best_d := 560.0
	if game_started and lair_session.is_empty() and not paused and not service_open and not map_full_open:
		for key in BOSS_LAIR:
			if key in ["proud", "qabid"]:
				continue
			var d := progression.player_pos.distance_to(_lair_door_pos(key))
			if d < best_d:
				best_d = d; best = key
	if best == "":
		if f3_lair_banner_bg: f3_lair_banner_bg.visible = false
		if f3_lair_banner: f3_lair_banner.visible = false
		f3_lair_banner_key = ""
		return
	if not f3_lair_banner_bg:
		f3_lair_banner_bg = Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.08, 0.11, 0.88)
		sb.border_color = Color("#C47F42"); sb.set_border_width_all(2); sb.set_corner_radius_all(12)
		f3_lair_banner_bg.add_theme_stylebox_override("panel", sb)
		f3_lair_banner_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud_layer.add_child(f3_lair_banner_bg)
		f3_lair_banner = _hud_label(hud_layer, Vector2.ZERO, Vector2(680, 44), 24, Color("#F2B544"))
		f3_lair_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		f3_lair_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := _f3_banner_rect()
	f3_lair_banner_bg.position = r.position; f3_lair_banner_bg.size = r.size
	f3_lair_banner.position = r.position + Vector2(10, 6); f3_lair_banner.size = r.size - Vector2(20, 8)
	if f3_lair_banner_key != best:
		f3_lair_banner_key = best
		var def: Dictionary = BOSS_LAIR[best]
		f3_lair_banner.text = _tr("وكر %s · مستوى %d · %s", "Lair of %s · Level %d · %s") % [_lair_boss_name(best), int(def["level"]), _rank_text(int(def["rank"]))]
	f3_lair_banner_bg.visible = true
	f3_lair_banner.visible = true

func _lair_tick(_delta: float) -> void:
	_fix_remaining_tick(_delta)
	_f3_lair_banner_tick()
	if not game_started:
		return
	if lair_session.is_empty():
		# Locked lair: arena walk-in does not start the fight; door is the way.
		for key in BOSS_LAIR:
			if String(BOSS_LAIR[key]["key"]) != "" and not (key in progression.lair_opened):
				var arena: Rect2 = BOSS_LAIR[key]["arena"]
				if arena.has_point(progression.player_pos):
					progression.player_pos = _lair_door_pos(key) + Vector2(0, 110)
					_update_hud(_lair_door_text(key))
					break
		return
	var lay: Dictionary = lair_session["layout"]
	if bool(lair_session.get("in_arena", false)):
		return
	var total: Rect2 = lay["total"]
	progression.player_pos = progression.player_pos.clamp(total.position + Vector2(45, 60), total.position + total.size - Vector2(45, 40))
	# partition walls push-out
	for w in lair_session["walls"]:
		var grown: Rect2 = (w as Rect2).grow(14.0)
		if grown.has_point(progression.player_pos):
			var pos := progression.player_pos
			var opts := [pos.x - grown.position.x, grown.position.x + grown.size.x - pos.x, pos.y - grown.position.y, grown.position.y + grown.size.y - pos.y]
			var mi := opts.find(opts.min())
			if mi == 0: pos.x = grown.position.x - 0.5
			elif mi == 1: pos.x = grown.position.x + grown.size.x + 0.5
			elif mi == 2: pos.y = grown.position.y - 0.5
			else: pos.y = grown.position.y + grown.size.y + 0.5
			progression.player_pos = pos
	# gate partition gap stays shut until gatekeeper falls
	if not bool(lair_session["gate_cleared"]):
		var ante_r: Rect2 = lay["ante"]
		if progression.player_pos.y < ante_r.position.y + 45.0 and progression.player_pos.x < ante_r.position.x + 560.0:
			progression.player_pos.y = ante_r.position.y + 45.0
	# side room needs small key
	if not bool(lair_session["small_key"]):
		var side: Rect2 = lay["side"]
		if progression.player_pos.x > side.position.x + 20.0:
			progression.player_pos.x = side.position.x + 20.0
	var alive := 0
	for m in lair_session["monsters"]:
		if m.get("alive", false):
			alive += 1
			var r: Rect2 = lay["total"]
			m["pos"] = (m["pos"] as Vector2).clamp(r.position + Vector2(50, 70), r.position + r.size - Vector2(50, 50))
	if alive == 0 and not bool(lair_session["quiet"]):
		if int(lair_session["wave"]) == 1:
			_lair_spawn_wave(2)
		elif int(lair_session["wave"]) == 2 and (lair_session["gatekeeper"] as Dictionary).is_empty():
			lair_session["small_key"] = true
			_popup("سقط مفتاح صغير! الغرفة الجانبية مفتوحة (اختيارية).")
			_lair_spawn_gatekeeper()
		elif not (lair_session["gatekeeper"] as Dictionary).is_empty() and not bool(lair_session["gate_cleared"]):
			lair_session["gate_cleared"] = true
			_popup("سقط حارس البوابة. خذ أداة الضعف ثم ادخل الصالة شمالًا.")
			play_sfx("shard_pickup")

func _lair_exit() -> String:
	var key := String(lair_session.get("key", ""))
	_lair_cleanup()
	camera.limit_left = int(WORLD.position.x); camera.limit_top = int(WORLD.position.y)
	camera.limit_right = int(WORLD.position.x + WORLD.size.x); camera.limit_bottom = int(WORLD.position.y + WORLD.size.y)
	if key != "":
		progression.player_pos = _lair_door_pos(key) + Vector2(0, 90)
		hero.position = progression.player_pos - Vector2(32, 96)
		camera.position = progression.player_pos
		_update_hud("خرجتَ من الوكر. الباب يبقى مفتوحًا لك.")
		call("autosave")
	return "lair_exit"

func _lair_interact(kind: String) -> String:
	var key := String(lair_session.get("key", ""))
	if key == "":
		return ""
	var def: Dictionary = BOSS_LAIR[key]
	var lore := _lair_lore(key)
	match kind:
		"lair_mural":
			if not (key in progression.boss_lore_seen):
				progression.boss_lore_seen.append(key)
			_vs_open_service(_tr("جدارية %s — %s", "Mural of %s — %s") % [_lair_boss_name(key), _locf(lore, "title_ar")],
				_locf(lore, "lore_ar") + "\n\n" + _locf(lore, "weakness_reason_ar") + "\n" + _locf(lore, "loot_reason_ar"),
				[[_tr("رجوع", "Back"), func() -> void: _vs_close_service()]])
			return "lair_mural"
		"lair_tool":
			if bool(lair_session["quiet"]):
				_update_hud("تمثال حارس البوابة صامت. الصدى لا يحتاج أداة.")
				return "lair_statue"
			if not bool(lair_session["gate_cleared"]):
				_update_hud("أداة الضعف خلف حارس البوابة.")
				return "lair_tool_locked"
			if bool(lair_session["tool_taken"]):
				_update_hud("أخذتَ أداة الضعف. استعملها في الصالة بالتفاعل.")
				return "lair_tool_taken"
			lair_session["tool_taken"] = true
			lair_tool_ready = key
			_popup(_tr("أداة الضعف جاهزة: %s", "Weakness tool ready: %s") % _locf(def, "weak_ar"))
			return "lair_tool"
		"lair_side":
			if key in progression.lair_side_looted:
				_vs_open_service("لوح الغرفة الجانبية", String(lore.get("tablet_ar", "")), [["رجوع", func() -> void: _vs_close_service()]])
				return "lair_tablet"
			progression.lair_side_looted.append(key)
			progression.add_item(String(def["heart"]), 2)
			progression.add_item("item_pet_food", 2)
			_popup("وجدتَ %s!" % _item_name(String(def["heart"])))
			_vs_open_service("لوح الغرفة الجانبية", String(lore.get("tablet_ar", "")) + "\n\nوجدتَ: " + _item_name(String(def["heart"])) + " ×٢ وطعام رفيق ×٢",
				[["رجوع", func() -> void: _vs_close_service()]])
			call("autosave")
			return "lair_side_loot"
		"lair_portal":
			if not bool(lair_session["gate_cleared"]):
				_update_hud("بوابة الصالة مغلقة حتى يسقط حارس البوابة.")
				return "lair_portal_locked"
			lair_session["in_arena"] = true
			camera.limit_left = int(WORLD.position.x); camera.limit_top = int(WORLD.position.y)
			camera.limit_right = int(WORLD.position.x + WORLD.size.x); camera.limit_bottom = int(WORLD.position.y + WORLD.size.y)
			var arena_r: Rect2 = BOSS_LAIR[key]["arena"]
			progression.player_pos = Vector2(arena_r.position.x + arena_r.size.x * 0.5, arena_r.position.y + arena_r.size.y - 60.0)
			hero.position = progression.player_pos - Vector2(32, 96)
			camera.position = progression.player_pos
			_fr_chunk_manager(true)
			_update_hud(_tr("صالة %s — مستوى %d. %s", "Hall of %s — Level %d. %s") % [_lair_boss_name(key), int(def["level"]), _locf(def, "weak_ar")])
			return "lair_portal"
		"lair_exit":
			return _lair_exit()
		"lair_use_tool":
			return _lair_use_tool()
	return ""

func _lair_active_boss_dict() -> Dictionary:
	if boss.get("alive", false): return boss
	for d in [ra_bosses, rb_bosses, rc_bosses, fr_wardens]:
		for k in d:
			if d[k].get("alive", false) and (k == ra_boss_active or k == rb_boss_active or k == rc_boss_active or k == fr_warden_active):
				return d[k]
	if vt_boss.get("alive", false): return vt_boss
	return {}

func _lair_use_tool() -> String:
	if lair_tool_ready == "":
		return ""
	var b := _lair_active_boss_dict()
	if b.is_empty():
		_update_hud("أداة الضعف تنتظر الزعيم في الصالة.")
		return "lair_tool_wait"
	b["shield"] = 0
	b["stagger"] = maxf(float(b.get("stagger", 0.0)), 2.5)
	if b.has("hp"):
		b["hp"] = maxi(1, int(b["hp"]) - int(round(float(b.get("max_hp", b["hp"])) * 0.05)))
	_floater("نقطة الضعف!", b["pos"], Color("#6FC7E8"))
	_popup("انكسرت الأداة بعد أن كشفت ضعف %s!" % String(BOSS_LAIR[lair_tool_ready]["name_ar"]))
	lair_tool_ready = ""
	play_sfx("shard_pickup")
	return "lair_tool_used"

func _lair_boss_loot(key: String, first: bool) -> void:
	if not BOSS_LAIR.has(key):
		return
	var def: Dictionary = BOSS_LAIR[key]
	if not (key in progression.boss_lore_seen):
		progression.boss_lore_seen.append(key)
	# signature + heart go straight to inventory, never ground drops
	var sig := String(def["signature"])
	var sig_name := String(WEAPONS[sig]["name_ar"]) if WEAPONS.has(sig) else String(_item_name(sig))
	if first:
		if progression.count(sig) == 0:
			progression.add_item(sig, 1)
			_popup("غنيمة فريدة: %s!" % sig_name)
		else:
			progression.add_item(String(def["heart"]), 2)
			progression.add_item("seal_fals", 300)
			_popup("غنيمة مكررة تحوّلت إلى قلبين وأختام.")
		progression.add_item(String(def["heart"]), 1)
	else:
		progression.add_item(String(def["heart"]), 1)
		_popup("قلب الزعيم: %s" % _item_name(String(def["heart"])))
		if progression.count(sig) == 0 and rng.randf() < 0.10 + float(progression.stat_value("fortune")) * 0.001:
			progression.add_item(sig, 1)
			_popup("غنيمة فريدة من الصدى: %s!" % sig_name)
	# rare boss pet with pity
	var pet := String(def["pet"])
	if not (pet in progression.pets_owned):
		var pity := int(progression.pet_pity.get(key, 0)) + 1
		progression.pet_pity[key] = pity
		var chance := (0.02 if first else 0.04) + float(progression.stat_value("fortune")) * 0.001
		if pity >= 50 or rng.randf() < chance:
			progression.pets_owned.append(pet)
			progression.pet_pity[key] = 0
			progression.pet_loyalty[pet] = 0
			if progression.active_pet == "":
				progression.active_pet = pet
			call("_p27_note", "pet", pet)
			_popup("رفيق نادر من الزعيم: %s!" % String(P2_PETS[pet]["name_ar"]))
			call("_p2_refresh_companions")
	call("autosave")

func _lair_key_for_region(region_id: String) -> String:
	for key in BOSS_LAIR:
		if String(BOSS_LAIR[key]["region"]) == region_id and String(BOSS_LAIR[key]["key"]) != "":
			return key
	return ""

func _lair_maybe_key_drop(m: Dictionary) -> void:
	# Elite kills in the boss's own region: ~12% + pity at 12. No story step.
	if not bool(m.get("elite", false)) and String(m["type"]) not in ["haris_alsitar", "wahsh_altin", "bone_camel", "iron_bear", "haris_alarchive", "haris_alfaragh", "haris_albawwar"]:
		return
	var key := _lair_key_for_region(_mx_region_at(m["pos"]))
	if key == "" or key in progression.lair_opened:
		return
	var key_id := String(BOSS_LAIR[key]["key"])
	if progression.count(key_id) > 0:
		return
	var pity := int(progression.lair_key_pity.get(key, 0)) + 1
	progression.lair_key_pity[key] = pity
	if pity >= 12 or rng.randf() < 0.12:
		progression.lair_key_pity[key] = 0
		progression.add_item(key_id, 1)
		_popup("مفتاح وكر: %s!" % _item_name(key_id))

func _pet_bonus(kind: String) -> float:
	var pet := progression.active_pet
	if pet == "" or not P2_PETS.has(pet):
		return 0.0
	if String(P2_PETS[pet].get("bonus_kind", "")) != kind:
		return 0.0
	return float(P2_PETS[pet].get("bonus_value", 0.0))

func _gain_combat_xp(amount: int) -> void:
	var skill := "magic" if progression.skill_level("magic") > progression.skill_level("melee") else "melee"
	call("_gain_xp", skill, amount)

func _hero_screen() -> void:
	progression.sync_stat_points()
	var stat_ar := {"marksmanship": "الرماية", "strength": "القوة", "vitality": "الحيوية", "agility": "الرشاقة", "spirit": "الروح", "fortune": "الحظ"}
	var stat_fx := {"marksmanship": "ضرر القوس +٠٫٥ لكل نقطة", "strength": "ضرر قتال +٠٫٥ لكل نقطة", "vitality": "صحة قصوى +٣ وضرر حارس السندان +٠٫٥ لكل نقطة", "agility": "تفادٍ +٠٫٥٪ وسرعة هجوم +٠٫٢٥٪ وضرر مبارز +٠٫٥", "spirit": "ضرر سحر +٠٫٥ وحفظ صفحات", "fortune": "فرصة غنيمة ورفيق +٠٫١٪ وضرر كاتب الختم +١"}
	var body := "الصنف: %s\nمستوى البطل %d · نقاط متاحة %d\nقوة %d · رماية %d · حيوية %d · رشاقة %d · روح %d · حظ %d\nالصحة %d/%d · ضرر السلاح %d · الدفاع %d" % [
		progression.class_name_ar(), progression.hero_level(), progression.stat_points,
		progression.stat_value("strength"), progression.stat_value("marksmanship"), progression.stat_value("vitality"), progression.stat_value("agility"),
		progression.stat_value("spirit"), progression.stat_value("fortune"),
		progression.hero_hp, progression.max_hp(), hero_damage(), progression.defence()]
	# H03: stats/seals live here, not on the combat HUD.
	body += ("\n" + progression.worn_sets_ar() if progression.worn_sets_ar() != "" else "")
	body += "\nالسلاح: %s\nقتال: %d · سحر: %d · تعدين: %d · حدادة: %d\nالأختام: %s" % [
		String(weapon()["name_ar"]), progression.skill_level("melee"), progression.skill_level("magic"),
		progression.skill_level("mining"), progression.skill_level("smithing"),
		ProgressionData.format_seals_ar(progression.seal_total())]
	body += "\nموادك: %s ×%d · %s ×%d · %s ×%d · جرعات ×%d" % [_item_name("mat_cold_iron_ore"), progression.count("mat_cold_iron_ore"), _item_name("mat_ash_wood"), progression.count("mat_ash_wood"), _item_name("mat_ember_heart"), progression.count("mat_ember_heart"), progression.count("item_potion")] # L1 materials moved off HUD card
	var pet := progression.active_pet
	if pet != "" and P2_PETS.has(pet):
		body += "\nرفيقك: %s — %s" % [String(P2_PETS[pet]["name_ar"]), String(P2_PETS[pet]["role_ar"])]
	var pending_total := 0
	for k in hero_pending_stats:
		pending_total += int(hero_pending_stats[k])
	if pending_total > 0:
		body += "\nتوزيع غير مؤكّد: %d نقطة — أكّد أو ألغِ قبل أن تُحسب." % pending_total
	var acts: Array = []
	for stat in ["strength", "marksmanship", "spirit", "vitality", "agility", "fortune"]:
		var st := String(stat)
		acts.append(["+ %s (%d%s) — %s" % [stat_ar[st], progression.stat_value(st), (" +%d" % int(hero_pending_stats.get(st, 0))) if int(hero_pending_stats.get(st, 0)) > 0 else "", stat_fx[st]], func() -> void:
			progression.sync_stat_points()
			var pend := 0
			for kk in hero_pending_stats:
				pend += int(hero_pending_stats[kk])
			if pend < progression.stat_points and progression.stat_value(st) + int(hero_pending_stats.get(st, 0)) < int(progression.STAT_CAPS[st]):
				hero_pending_stats[st] = int(hero_pending_stats.get(st, 0)) + 1
				play_sfx("ui_click")
			_hero_screen()])
	if pending_total > 0:
		acts.append(["تأكيد توزيع %d نقطة" % pending_total, func() -> void:
			for kk in hero_pending_stats:
				for _i in range(int(hero_pending_stats[kk])):
					progression.spend_stat(String(kk))
			hero_pending_stats.clear()
			play_sfx("pickup")
			call("autosave")
			_refresh_stat_badge()
			_hero_screen()])
		acts.append(["إلغاء التوزيع غير المؤكّد", func() -> void:
			hero_pending_stats.clear()
			_hero_screen()])
	acts.append(["إعادة توزيع النقاط (مجاني)", func() -> void:
		hero_pending_stats.clear()
		progression.respec_stats()
		call("autosave")
		_refresh_stat_badge()
		_hero_screen()])
	acts.append(["رجوع", func() -> void: _vs_close_service()])
	_vs_open_service("البطل — %s" % progression.hero_name, body, acts)

func _lair_journal_lines() -> Array:
	var lines: Array = [_tr("أوكار الزعماء (مرتبة بالرتبة):", "Boss lairs (by rank):")]
	var keys: Array = BOSS_LAIR.keys()
	keys.sort_custom(func(a, b): return int(BOSS_LAIR[a]["level"]) < int(BOSS_LAIR[b]["level"]))
	for key in keys:
		var def: Dictionary = BOSS_LAIR[key]
		var marks := ""
		marks += _tr("مفتوح ", "Open ") if _lair_is_open(key) and (key in progression.lair_opened or String(def["key"]) == "") else _tr("مقفل ", "Locked ")
		marks += _tr("· مهزوم ", "· Defeated ") if _lair_boss_defeated(key) else _tr("· حيّ ", "· Alive ")
		marks += _tr("· غنيمة ", "· Loot ") if progression.count(String(def["signature"])) > 0 else ""
		marks += _tr("· رفيق ", "· Companion ") if String(def["pet"]) in progression.pets_owned else ""
		marks += _tr("· صدى ", "· Echo ") if int((progression.boss_log.get(key, {}) as Dictionary).get("kills", 0)) > 1 else ""
		var lore := _lair_lore(key)
		var extra := ""
		if key in progression.boss_lore_seen:
			extra = "\n" + _locf(lore, "lore_ar")
		lines.append(_tr("%s · مستوى %d · %s — %s%s", "%s · Level %d · %s — %s%s") % [_lair_boss_name(key), int(def["level"]), _rank_text(int(def["rank"])), marks, extra])
	return lines

func _sig_extra(m: Dictionary, extra: int, is_boss: bool) -> void:
	# Extra signature damage: monsters go through _apply_damage (kill/loot),
	# bosses just lose HP here; the caller's phase/death check runs after.
	if extra <= 0:
		return
	if is_boss:
		m["hp"] = int(m["hp"]) - extra
		_floater(str(extra), m["pos"], Color("#B48CE8"))
	else:
		call("_apply_damage", m, extra)

func _sig_on_hit(m: Dictionary, dmg: int, is_boss := false) -> void:
	# Unique signature effects. Wired on monster hits AND story-boss hits
	# (D1: was monster-only, and shield-absorbed hits returned before it,
	# so shield-strip signatures could never strip a shield).
	var wid := progression.equipped_weapon
	sig_hit_count += 1
	var shielded := int(m.get("shield", 0)) > 0
	match wid:
		"wpn_crossing_hammer": # Bridge Keeper: anchor-chip breaks shields, 3rd hit roots
			m["shield"] = maxi(0, int(m.get("shield", 0)) - 12)
			if sig_hit_count % 3 == 0:
				if is_boss: m["stagger"] = maxf(float(m.get("stagger", 0.0)), 0.6)
				else: m["stun"] = maxf(float(m.get("stun", 0.0)), 0.6)
				_floater("مرساة!", m["pos"], Color("#F2B544"))
		"wpn_darkwood_bow":
			if not shielded: m["stun"] = maxf(float(m.get("stun", 0.0)), 0.4)
		"wpn_diver_spear":
			m["shield"] = maxi(0, int(m.get("shield", 0)) - 20)
		"wpn_shadow_dagger":
			if not shielded: progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + maxi(1, int(round(float(dmg) * 0.05))))
		"wpn_builder_hammer":
			m["shield"] = maxi(0, int(m.get("shield", 0)) - dmg)
		"wpn_storm_pen":
			if not shielded:
				sig_marks[str(m["pos"])] = 4.0
				_sig_extra(m, maxi(1, int(round(float(dmg) * 0.10))), is_boss)
		"wpn_salt_sword":
			if not shielded and int(m.get("poison_stacks", 0)) > 0:
				_sig_extra(m, maxi(1, int(round(float(dmg) * 0.15))), is_boss)
		"wpn_reed_spear":
			if not shielded:
				var id := str(m["pos"])
				sig_marks[id] = float(sig_marks.get(id, 0.0)) + 1.0
				if float(sig_marks[id]) >= 3.0:
					sig_marks[id] = 0.0
					m["stun"] = maxf(float(m.get("stun", 0.0)), 1.0)
		"wpn_heartroot_maul":
			if not shielded and sig_hit_count % 3 == 0:
				if is_boss: m["stagger"] = maxf(float(m.get("stagger", 0.0)), 0.8)
				else: m["stun"] = maxf(float(m.get("stun", 0.0)), 1.0)
				_floater("جذور!", m["pos"], Color("#7FB069"))
		"wpn_ruinroot_scythe":
			if int(m["hp"]) <= 0:
				progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + int(round(float(progression.max_hp()) * 0.03)))
		"wpn_mirror_kingslayer":
			if not shielded and sig_stored_damage > 0:
				var extra := sig_stored_damage
				sig_stored_damage = 0
				_sig_extra(m, extra, is_boss)
		"wpn_ashgrip_greatsword":
			if not shielded:
				m["poison_stacks"] = mini(5, int(m.get("poison_stacks", 0)) + 1)
				m["poison_timer"] = 3.0
	# Seventh King reward: crown_void is a helm, so it cannot ride the weapon
	# match. Worn crown echoes every 4th landed hit for +25% void damage
	# (on top of its defence and +10% combat XP in _gain_xp).
	if not shielded and progression.equipped_helm == "crown_void" and sig_hit_count % 4 == 0:
		_sig_extra(m, maxi(1, int(round(float(dmg) * 0.25))), is_boss)
		_floater("صدى الفراغ!", m["pos"], Color("#B48CE8"))


# ---------- fix-remaining: signature forge, Z6, splash, marks, pins, pets ----------
func _sig_boss_for_item(item_id: String) -> String:
	for key in BOSS_LAIR:
		if String(BOSS_LAIR[key]["signature"]) == item_id:
			return key
	return ""

func _sig_upgrade_cost(tier: int) -> Array:
	# [hearts, seals] to go tier -> tier+1, +0..+5 (plan 7.1)
	return [[1, 20], [1, 40], [2, 80], [2, 150], [3, 300]][clampi(tier, 0, 4)]

func _sig_upgradeable() -> Array:
	var out: Array = []
	for key in BOSS_LAIR:
		var sig := String(BOSS_LAIR[key]["signature"])
		if progression.count(sig) > 0:
			out.append(sig)
	return out

func _upgrade_signature(item_id := "") -> bool:
	var sig := item_id
	if sig == "":
		sig = progression.equipped_weapon if _sig_boss_for_item(progression.equipped_weapon) != "" else (String(_sig_upgradeable()[0]) if not _sig_upgradeable().is_empty() else "")
	var key := _sig_boss_for_item(sig)
	if key == "" or progression.count(sig) <= 0:
		_update_hud("لا غنيمة فريدة معك لترقيتها بقلب زعيمها.")
		return false
	var tier := clampi(int(progression.upgrades.get(sig, 0)), 0, 5)
	var name_ar := String(WEAPONS[sig]["name_ar"]) if WEAPONS.has(sig) else String(_item_name(sig))
	if tier >= 5:
		_update_hud("%s في أعلى ترقية +٥." % name_ar)
		return false
	var cost := _sig_upgrade_cost(tier)
	var heart := String(BOSS_LAIR[key]["heart"])
	if progression.count(heart) < int(cost[0]) or progression.count("seal_fals") < int(cost[1]):
		_update_hud("ترقية %s إلى +%d تحتاج %d × %s و%d فلسًا (عندك %d قلبًا)." % [name_ar, tier + 1, int(cost[0]), _item_name(heart), int(cost[1]), progression.count(heart)])
		return false
	progression.add_item(heart, -int(cost[0]))
	progression.add_item("seal_fals", -int(cost[1]))
	progression.upgrades[sig] = tier + 1
	play_sfx("craft")
	call("_gain_xp", "smithing", 20)
	_update_hud("رُقّيت الغنيمة الفريدة %s إلى +%d بقلب زعيمها!" % [name_ar, tier + 1])
	call("autosave")
	return true

func _sig_forge_label() -> String:
	var sigs := _sig_upgradeable()
	if sigs.is_empty():
		return "ترقية غنيمة فريدة بقلب زعيمها (لا غنيمة بعد)"
	var sig := progression.equipped_weapon if progression.equipped_weapon in sigs else String(sigs[0])
	var tier := clampi(int(progression.upgrades.get(sig, 0)), 0, 5)
	var name_ar := String(WEAPONS[sig]["name_ar"]) if WEAPONS.has(sig) else String(_item_name(sig))
	if tier >= 5:
		return "غنيمة فريدة %s +٥ (الأعلى)" % name_ar
	var cost := _sig_upgrade_cost(tier)
	return "رقِّ الغنيمة الفريدة %s +%d إلى +%d (%d قلب زعيم + %d فلسًا)" % [name_ar, tier, tier + 1, int(cost[0]), int(cost[1])]

# Z6 cross-lair shortcuts: signature speeds another boss's weakness, never replaces it.
func _z6_multiplier(target_boss: String, heavy := false) -> float:
	var wid := progression.equipped_weapon
	if target_boss == "canyon" and wid == "wpn_crossing_hammer" and heavy:
		return 3.0 # heavy breaks a well desk in 1 hit instead of ~3
	if target_boss == "balcony" and wid == "wpn_diver_spear":
		return 3.0 # ring cracks a cold seat in 1 hit
	return 1.0

func _z6_rod_charge() -> bool:
	# Anvil's Verdict: a frozen lightning rod charges on the next hit (drowned).
	if progression.equipped_weapon != "wpn_anvil_hammer":
		return false
	_popup("حكم السندان: قضيب البرق المتجمّد شُحن بضربة واحدة!")
	return true

func _z6_light_brazier_from_range() -> bool:
	# Verdict of the Tide: rod charge lights a root brazier from range (waste_deep).
	if progression.equipped_weapon != "wpn_tide_hammer":
		return false
	for o in fr_weak_objects.get("waste_deep", []):
		if not o["lit"] and progression.player_pos.distance_to(o["pos"]) <= 420.0:
			_floater("أشعل حكم المدّ موقد الجذر من بعيد!", o["pos"], Color("#6FC7E8"))
			_fr_trigger_weakness("waste_deep", o)
			return true
	return false

# D1 (v2.6 Stage 4): unique entrance per story boss — splash tint + line,
# region sting + roar, arena seal. Music themes already unique per boss.
const D1_STORY_BOSSES := ["bridge", "nassaj", "ghawwas", "marid", "banna", "katib", "seventh", "rootheart"]
const D1_ENTRANCE := {
	"bridge": {"color": "#E86A2C", "sting": "boss_intro_valley", "line_ar": "السلاسل تشدّ… والجسر لا يعبر إلا من يدفع.", "line_en": "The chains pull\u2026 and the bridge is crossed only by whoever pays."},
	"nassaj": {"color": "#8A5CE0", "sting": "boss_intro_forest", "line_ar": "خيوط الظلّ تُنسج حولك قبل أن تراه.", "line_en": "Shadow threads weave around you before you see him."},
	"ghawwas": {"color": "#2E7FA8", "sting": "boss_intro_marsh", "line_ar": "الماء يصمت… ثم يبتلع صدى خطاك.", "line_en": "The water falls silent\u2026 then swallows the echo of your steps."},
	"marid": {"color": "#E0A83C", "sting": "boss_intro_desert", "line_ar": "ريح الصهد تحمل ضحكته قبل وصوله.", "line_en": "The sahd wind carries his laugh before he arrives."},
	"banna": {"color": "#8FD0F0", "sting": "boss_intro_heights", "line_ar": "كل ضربة سندان في القمم كانت عدًّا تنازليًّا.", "line_en": "Every anvil strike in the peaks was a countdown."},
	"katib": {"color": "#A8324A", "sting": "boss_intro_ruins", "line_ar": "اسمك مكتوب في العقد… وبقي التوقيع بالدم.", "line_en": "Your name is written in the contract\u2026 only the signature in blood remains."},
	"seventh": {"color": "#6A4AE0", "sting": "boss_intro_throne", "line_ar": "سبعة مقاعد باردة، وعرش واحد ينتظر رأسك.", "line_en": "Seven cold seats, and one throne waiting for your head."},
	"rootheart": {"color": "#7FB069", "sting": "boss_intro_waste", "line_ar": "تحت قدميك قلبٌ ينبض… وقد سمع نبضك.", "line_en": "Beneath your feet a heart beats\u2026 and it has heard your pulse."},
}

func _d1_seal_rect(key: String) -> Rect2:
	# Bridge seals the deck, not the wider lair arena (anchors sit on it).
	if key == "bridge":
		return Rect2(1920, 320, 560, 260)
	return BOSS_LAIR[key]["arena"]

func _d1_seal_clamp(key: String, pos: Vector2) -> Vector2:
	var r := _d1_seal_rect(key)
	return pos.clamp(r.position + Vector2(36, 44), r.position + r.size - Vector2(36, 30))

func _d1_active_story_boss() -> String:
	if boss_active and boss.get("alive", false): return "bridge"
	if ra_boss_active != "" and ra_bosses.get(ra_boss_active, {}).get("alive", false): return ra_boss_active
	if rb_boss_active != "" and rb_bosses.get(rb_boss_active, {}).get("alive", false): return rb_boss_active
	if rc_boss_active != "" and rc_bosses.get(rc_boss_active, {}).get("alive", false): return rc_boss_active
	return ""

func _d1_arena_seal_tick() -> void:
	# Arena seal: while a story boss lives and is active, the hero cannot
	# leave its arena (no retreat-reset / kiting from outside); glowing
	# edge in the boss colour shows the seal. Death releases it.
	var key := _d1_active_story_boss() if game_started and not hero_dead else ""
	if key != d1_seal_key:
		for n in d1_seal_nodes:
			if is_instance_valid(n): (n as Node).queue_free()
		d1_seal_nodes.clear()
		d1_seal_key = key
		if key != "":
			var r := _d1_seal_rect(key)
			var col := Color(String(D1_ENTRANCE[key]["color"]))
			col.a = 0.55
			for edge in [Rect2(r.position, Vector2(r.size.x, 6)), Rect2(r.position + Vector2(0, r.size.y - 6), Vector2(r.size.x, 6)), Rect2(r.position, Vector2(6, r.size.y)), Rect2(r.position + Vector2(r.size.x - 6, 0), Vector2(6, r.size.y))]:
				var poly := Polygon2D.new()
				poly.polygon = PackedVector2Array([edge.position, edge.position + Vector2(edge.size.x, 0), edge.position + edge.size, edge.position + Vector2(0, edge.size.y)])
				poly.color = col
				poly.z_index = 3900
				add_child(poly)
				d1_seal_nodes.append(poly)
	if key != "":
		progression.player_pos = _d1_seal_clamp(key, progression.player_pos)

func _boss_splash(key: String, echo := false, entrance := false) -> bool:
	# Splash at lair door (once per session) and again, forced, at fight
	# start (entrance=true: + roar). Echo skips. Unique tint/line per boss.
	if echo or not BOSS_LAIR.has(key):
		return false
	if not entrance and bool(boss_splash_seen.get(key, false)):
		return false
	boss_splash_seen[key] = true
	var def: Dictionary = BOSS_LAIR[key]
	var lore := _lair_lore(key)
	var ent: Dictionary = D1_ENTRANCE.get(key, {})
	if boss_splash_panel == null or not is_instance_valid(boss_splash_panel):
		boss_splash_panel = Panel.new()
		boss_splash_panel.position = Vector2(350, 270)
		boss_splash_panel.size = Vector2(900, 290)
		boss_splash_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if hud_layer:
			hud_layer.add_child(boss_splash_panel)
		boss_splash_label = Label.new()
		boss_splash_label.position = Vector2(30, 18)
		boss_splash_label.size = Vector2(840, 260)
		boss_splash_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		boss_splash_label.layout_direction = Control.LAYOUT_DIRECTION_LTR
		boss_splash_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		boss_splash_label.add_theme_font_size_override("font_size", 30)
		boss_splash_label.add_theme_color_override("font_color", Color("#F2D8A0"))
		boss_splash_panel.add_child(boss_splash_label)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.02, 0.05, 0.88)
	sb.border_color = Color(String(ent.get("color", "#F2B544")))
	sb.set_border_width_all(3); sb.set_corner_radius_all(18)
	boss_splash_panel.add_theme_stylebox_override("panel", sb)
	boss_splash_label.text = _tr("%s — %s\n%s\nمستوى %d · %s\nنقطة الضعف: %s", "%s — %s\n%s\nLevel %d · %s\nWeakness: %s") % [_lair_boss_name(key), _locf(lore, "title_ar"), _locf(ent, "line_ar"), int(def["level"]), _rank_text(int(def["rank"])), _locf(def, "weak_ar")]
	boss_splash_panel.visible = true
	if hud_layer:
		hud_layer.move_child(boss_splash_panel, -1)
	boss_splash_timer = 2.2
	if entrance:
		play_sfx("boss_roar")
	return true

func _npc_quest_available(npc_id: String) -> bool:
	for q in call("_qst_all"):
		if String(q.get("npc", "")) == npc_id and String(call("_qst_state", String(q["id"]))) == "available":
			return true
	return false

func _npc_mark_pos(npc_id: String) -> Vector2:
	match npc_id:
		"rasif": return npc_pos
		"qatir": return qatir_pos
		"barbour": return barbour_pos
		"shuaa": return shuaa_pos
		"salama": return rb_npc_desert
		"hajar": return rb_npc_heights
	if ":" in npc_id:
		var parts := npc_id.split(":")
		if FR_TOWNS.has(parts[0]):
			return _fr_npc_pos(parts[0], int(parts[1]))
	return Vector2.INF

func _refresh_npc_quest_marks() -> void:
	# "!" over an NPC with an available (unaccepted) quest; hidden otherwise.
	var ids: Array = []
	for q in call("_qst_all"):
		var nid := String(q.get("npc", ""))
		if nid != "" and not (nid in ids):
			ids.append(nid)
	for nid in ids:
		var show: bool = game_started and _npc_quest_available(nid)
		var pos := _npc_mark_pos(nid)
		if pos == Vector2.INF:
			show = false
		if show:
			if not npc_quest_marks.has(nid) or not is_instance_valid(npc_quest_marks[nid]):
				var l := _label("!", pos + Vector2(-200, -205), 44, Color("#FFD94D"))
				l.z_index = 3950
				npc_quest_marks[nid] = l
			var lab: Label = npc_quest_marks[nid]
			lab.visible = true
			lab.position = pos + Vector2(-200, -205)
		elif npc_quest_marks.has(nid) and is_instance_valid(npc_quest_marks[nid]):
			(npc_quest_marks[nid] as Label).visible = false

func _map_lair_pin_keys() -> Array:
	# Full-map lair pins: discovered only (opened or door found), never before.
	var out: Array = []
	for key in BOSS_LAIR:
		if key in ["proud", "qabid"]:
			continue
		if key in progression.lair_discovered or key in progression.lair_opened:
			out.append(key)
	return out

func _refresh_map_lair_pins() -> void:
	if not map_full:
		return
	for p in map_lair_pins:
		if is_instance_valid(p):
			(p as Node).queue_free()
	map_lair_pins.clear()
	for key in _map_lair_pin_keys():
		var dot := Polygon2D.new()
		dot.polygon = PackedVector2Array([Vector2(0, -10), Vector2(10, 0), Vector2(0, 10), Vector2(-10, 0)])
		dot.color = Color("#E86A2C") if not _lair_boss_defeated(key) else Color("#7FB069")
		dot.position = MAP_FULL_INNER.position + ((_lair_door_pos(key) - WORLD.position) / WORLD.size) * MAP_FULL_INNER.size
		map_full.add_child(dot)
		map_lair_pins.append(dot)
		var lab := Label.new()
		lab.text = "وكر %s · %d" % [BOSS_LAIR[key]["name_ar"], int(BOSS_LAIR[key]["level"])]
		lab.size = Vector2(240, 26)
		lab.position = Vector2(clampf(dot.position.x - 120.0, MAP_FULL_INNER.position.x, MAP_FULL_INNER.position.x + MAP_FULL_INNER.size.x - 240.0), clampf(dot.position.y - 34.0, MAP_FULL_INNER.position.y, MAP_FULL_INNER.position.y + MAP_FULL_INNER.size.y - 26.0))
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lab.layout_direction = Control.LAYOUT_DIRECTION_LTR
		lab.add_theme_font_size_override("font_size", 17)
		lab.add_theme_color_override("font_color", Color("#FFC98A"))
		lab.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		lab.add_theme_constant_override("outline_size", 5)
		map_full.add_child(lab)
		map_lair_pins.append(lab)

func _refresh_stat_badge() -> void:
	progression.sync_stat_points()
	if stat_badge == null or not is_instance_valid(stat_badge):
		if not hud_layer:
			return
		stat_badge = _hud_label(hud_layer, Vector2(16, 356), Vector2(300, 40), 24, Color("#FFD94D"))
		stat_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		stat_badge.layout_direction = Control.LAYOUT_DIRECTION_LTR
		stat_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var n := progression.stat_points
	stat_badge.text = "+ نقاط خصائص: %d" % n if n > 0 else ""
	stat_badge.visible = game_started and n > 0 and not paused and not service_open and not map_full_open

func _pet_flask_consume() -> bool:
	# Well toad: +1 flask use — first drink after a well/shrine refill is free.
	if _pet_bonus("flask") > 0.0 and pet_flask_ready:
		pet_flask_ready = false
		_popup("علجوم البئر: جرعة ماء إضافية دون استهلاك القارورة!")
		return false # do not consume the item
	return true

func _fix_remaining_tick(delta: float) -> void:
	_d1_arena_seal_tick()
	if boss_splash_timer > 0.0:
		boss_splash_timer -= delta
		if boss_splash_timer <= 0.0 and boss_splash_panel and is_instance_valid(boss_splash_panel):
			boss_splash_panel.visible = false
	fix_tick_acc += delta
	if fix_tick_acc < 0.5:
		return
	fix_tick_acc = 0.0
	_refresh_stat_badge()
	_refresh_npc_quest_marks()
	if lantern_light and lantern_on:
		lantern_light.texture_scale = 4.0 * (1.0 + _pet_bonus("lantern")) # lantern moth radius

const HERO_GEAR_SHADER := preload("res://scripts/hero_gear.gdshader")
const HERO_LOOK_COLORS := {
	"ash_smith": Color("#C4542C"), "marsh": Color("#3F9A6A"), "desert": Color("#E0A83C"),
	"frost": Color("#8FD0F0"), "archive": Color("#A8324A"), "void": Color("#8A5CE0"),
}


func _hero_look_color(gid: String) -> Variant:
	if gid == "":
		return null
	return HERO_LOOK_COLORS.get(String(ProgressionData.GEAR_DEF.get(gid, {}).get("look", "")))


func _apply_hero_gear_colors() -> void:
	var armor: Variant = _hero_look_color(progression.equipped_armor)
	var helm: Variant = _hero_look_color(progression.equipped_helm)
	if armor == null and helm == null:
		hero.material = null
		return
	var mat := hero.material as ShaderMaterial
	if mat == null:
		mat = ShaderMaterial.new()
		mat.shader = HERO_GEAR_SHADER
		hero.material = mat
	mat.set_shader_parameter("armor_on", 0.0 if armor == null else 1.0)
	mat.set_shader_parameter("accent_on", 0.0 if helm == null else 1.0)
	if armor != null:
		mat.set_shader_parameter("armor_color", armor)
	if helm != null:
		mat.set_shader_parameter("accent_color", helm)


func _apply_hero_look() -> void:
	# Dyed clothes for worn gear + held weapon with upgrade/gem glow (P6).
	if hero == null:
		return
	if hero_weapon_spr == null or not is_instance_valid(hero_weapon_spr):
		hero_weapon_spr = Sprite2D.new(); hero_weapon_spr.centered = true; add_child(hero_weapon_spr)
	_apply_hero_gear_colors()
	var wid := progression.equipped_weapon
	var held := "res://assets/sprites/btv_held_%s_v04.png" % wid.replace("wpn_", "")
	if not ResourceLoader.exists(held) and wid.ends_with("_bow"):
		# New bow tiers share the darkwood held pose, tinted per tier below,
		# until dedicated held art lands in the asset archive.
		held = "res://assets/sprites/btv_held_darkwood_bow_v04.png"
	if not ResourceLoader.exists(held):
		held = _weapon_icon_path(wid)
	hero_weapon_spr.texture = _tex(held)
	# The hero frames already draw a hammer in his hand, so a second hammer
	# pasted on top would double it. Other weapons still use the held sprite.
	var drawn_in_frames := wid.ends_with("_hammer") or wid.ends_with("_maul")
	hero_weapon_spr.visible = hero.visible and game_started and not drawn_in_frames
	hero_weapon_spr.position = progression.player_pos + hero_facing * 34.0 + Vector2(0, -34)
	hero_weapon_spr.rotation = hero_facing.angle() + PI * 0.25
	hero_weapon_spr.scale = Vector2(0.55, 0.55)
	hero_weapon_spr.z_index = hero.z_index + 2
	var wtier := clampi(int(progression.upgrades.get(wid, 0)), 0, 5)
	var gem := String(progression.sockets.get(wid, ""))
	var glow := Color.WHITE
	if gem == "" and wid.ends_with("_bow"):
		glow = {"wpn_reed_bow": Color(0.85, 1.15, 0.8), "wpn_sandglass_bow": Color(1.25, 1.05, 0.7), "wpn_frost_bow": Color(0.8, 1.1, 1.4), "wpn_void_bow": Color(1.05, 0.85, 1.45)}.get(wid, Color.WHITE)
	if gem != "":
		glow = {"gem_ember": Color(1.4, 0.9, 0.6), "gem_shadow": Color(0.9, 0.8, 1.4), "gem_copper": Color(1.2, 1.0, 0.7), "gem_mirage": Color(1.3, 1.1, 0.7), "gem_frost": Color(0.8, 1.1, 1.4), "gem_storm": Color(1.3, 1.25, 0.8), "gem_void": Color(1.0, 0.85, 1.4)}.get(gem, Color.WHITE)
	if wtier >= 5:
		glow = glow * Color(1.35, 1.2, 1.0)
	elif wtier >= 3:
		glow = glow * Color(1.15, 1.1, 1.0)
	hero_weapon_spr.modulate = glow
