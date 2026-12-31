extends "res://scripts/systems/quests_replay.gd"

## Beyond the Veil v2.5 — Jinn world (Lucas guide, 2026-12-30).
## Perpetual dusk is in world_regions (_fr_update_daynight/_fr_phase_ar);
## seal currency is in progression_data. This module dresses the world to
## match the guide: ash/black-sand ground, copper/bronze/black-marble/
## basalt architecture, sealed doors + covenant tablets, incense stalls
## and burners (incense is Jinn food), ash birds / copper beetles / mist
## wolves as ambient material-fauna, market/forge/home sensory light
## pools + smoke, and Jinn flame classes read by colour/density.
## No demons/angels/prophets/shirk imagery. Zero gates: all dressing is
## passable/ambient and never blocks a region, boss, key or service.

const JINN_FLAME_BY_REGION := {
	"hub": Color(1.0, 0.62, 0.30), "valley": Color(1.0, 0.48, 0.20),
	"forest": Color(0.45, 0.85, 0.55), "marsh": Color(0.35, 0.80, 0.70),
	"desert": Color(1.0, 0.72, 0.35), "heights": Color(0.65, 0.78, 1.0),
	"ruins": Color(0.40, 0.70, 0.95), "throne": Color(0.72, 0.52, 1.0),
	"waste": Color(0.85, 0.85, 0.88), "nebula": Color(0.50, 0.95, 0.75),
	"salt": Color(1.0, 0.88, 0.60), "reed": Color(0.45, 0.90, 0.65),
	"anvil": Color(0.80, 0.85, 1.0), "canyon": Color(1.0, 0.78, 0.45),
	"balcony": Color(0.68, 0.55, 1.0), "drowned": Color(0.38, 0.72, 0.95),
}

func _jinn_load_data() -> void:
	if not jinn_data.is_empty():
		return
	var f := FileAccess.open("res://data/jinn_world.json", FileAccess.READ)
	if f:
		var parsed = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			jinn_data = parsed

func _jinn_tex(candidates: Array) -> String:
	for c in candidates:
		if ResourceLoader.exists(String(c)):
			return String(c)
	return ""

func _jinn_prop(candidates: Array, base: Vector2, sc: float, alpha := 1.0, tint := Color.WHITE) -> Sprite2D:
	var path := _jinn_tex(candidates)
	if path == "":
		return null
	var sp := Sprite2D.new()
	sp.texture = _tex(path)
	sp.centered = true
	sp.position = base
	sp.scale = Vector2(sc, sc)
	sp.z_index = _depth_z(base.y)
	sp.modulate = Color(tint.r, tint.g, tint.b, alpha)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(sp)
	jinn_props += 1
	return sp

func _jinn_ground(candidates: Array, pos: Vector2, sc: float, alpha: float) -> void:
	var path := _jinn_tex(candidates)
	if path == "":
		return
	var sp := Sprite2D.new()
	sp.texture = _tex(path)
	sp.centered = false
	sp.position = pos
	sp.scale = Vector2(sc, sc)
	sp.z_index = -84
	sp.modulate = Color(1, 1, 1, alpha)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_ui_ground_add(sp)
	jinn_props += 1

func _jinn_pool(pos: Vector2, sc: float, tint: Color, kind := "home") -> void:
	var path := _jinn_tex(["res://assets/sprites/btv_jinn_lightpool_%s.png" % kind,
		"res://assets/sprites/btv_fx_light_pool_v05.png"])
	if path == "":
		return
	var lp := Sprite2D.new()
	lp.texture = _tex(path)
	lp.position = pos
	lp.scale = Vector2(sc * 0.62, sc * 0.45)
	lp.z_index = -83
	lp.modulate = Color(tint.r, tint.g, tint.b, 0.42)
	lp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_ui_ground_add(lp)
	vf2_light_pools.append(lp) # gentle flicker via _vf2_tick
	jinn_props += 1

func _jinn_smoke(pos: Vector2, sc: float) -> void:
	var path := _jinn_tex(["res://assets/sprites/btv_jinn_incense_smoke_1.png",
		"res://assets/sprites/btv_fx_fog_puff_v05.png"])
	if path == "":
		return
	var sp := Sprite2D.new()
	sp.texture = _tex(path)
	sp.position = pos
	sp.scale = Vector2(sc, sc)
	sp.z_index = _depth_z(pos.y) + 40
	sp.modulate = Color(0.92, 0.88, 0.82, 0.42)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(sp)
	jinn_smoke.append({"spr": sp, "base": pos, "phase": randf() * TAU})
	jinn_props += 1

func _jinn_flame_aura(parent: Node2D, region_id: String, sc: float, density := 0.30) -> void:
	# Jinn class read: flame colour by region, density (alpha/size) by rank.
	# Attached behind the being; smokeless flame, never a demon silhouette.
	var hue := "ember"
	if region_id in ["forest", "marsh", "nebula", "reed"]: hue = "green"
	elif region_id in ["heights", "ruins", "anvil", "drowned"]: hue = "blue"
	elif region_id in ["throne", "balcony"]: hue = "violet"
	var dense := "dense" if density >= 0.28 else "sparse"
	var path := _jinn_tex(["res://assets/sprites/btv_jinn_aura_%s_%s.png" % [hue, dense],
		"res://assets/sprites/btv_fx_light_pool_v05.png"])
	if path == "" or parent == null:
		return
	var aura := Sprite2D.new()
	aura.texture = _tex(path)
	aura.position = Vector2(32, 56)
	aura.scale = Vector2(sc * 0.55, sc * 0.68)
	aura.z_index = -1
	var c: Color = JINN_FLAME_BY_REGION.get(region_id, Color(1.0, 0.62, 0.30))
	aura.modulate = Color(c.r, c.g, c.b, density)
	aura.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	parent.add_child(aura)
	jinn_flame_auras += 1

func _jinn_fauna(kind: String, home: Vector2, radius: float, speed: float) -> void:
	var frames: Array = []
	for i in range(1, 5):
		var p := "res://assets/sprites/btv_jinn_%s_%d.png" % [kind, i]
		if ResourceLoader.exists(p):
			frames.append(p)
	if frames.is_empty():
		var single := _jinn_tex(["res://assets/sprites/btv_jinn_%s.png" % kind])
		if single == "":
			return
		frames.append(single)
	var sp := Sprite2D.new()
	sp.texture = _tex(String(frames[0]))
	sp.position = home
	sp.scale = Vector2(0.55, 0.55) if kind != "mist_wolf" else Vector2(0.8, 0.8)
	sp.z_index = _depth_z(home.y) + (60 if kind == "ash_bird" else 5)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if kind == "mist_wolf":
		sp.modulate = Color(0.85, 0.90, 1.0, 0.78)
	add_child(sp)
	jinn_fauna.append({"kind": kind, "spr": sp, "frames": frames, "home": home,
		"radius": radius, "speed": speed, "phase": randf() * TAU})

func _jinn_dress_set(c: Vector2, region_id: String, with_stall: bool) -> void:
	# One sensory set: incense stall/burner, covenant tablet, basalt column,
	# black-marble shrine slab, warm light pool, incense smoke.
	if with_stall:
		_jinn_prop(["res://assets/sprites/btv_jinn_incense_stall.png"], c + Vector2(150, 96), 0.62)
	_jinn_prop(["res://assets/sprites/btv_jinn_incense_burner.png"], c + Vector2(-128, 84), 0.55)
	_jinn_prop(["res://assets/sprites/btv_jinn_covenant_tablet.png"], c + Vector2(-168, -36), 0.55)
	_jinn_prop(["res://assets/sprites/btv_jinn_basalt_column.png"], c + Vector2(196, -72), 0.66)
	_jinn_prop(["res://assets/sprites/btv_jinn_black_marble_shrine.png"], c + Vector2(-196, -96), 0.60)
	_jinn_pool(c + Vector2(40, 70), 2.4, JINN_FLAME_BY_REGION.get(region_id, Color(1, 0.62, 0.3)))
	_jinn_smoke(c + Vector2(-128, 30), 0.8)
	if with_stall:
		_jinn_smoke(c + Vector2(150, 34), 0.7)

func _jinn_build_world() -> void:
	if jinn_done:
		return
	jinn_done = true
	_jinn_load_data()
	# --- ash / black-sand ground wash over hub + valley approach ---
	var grounds := ["res://assets/sprites/btv_jinn_ground_blacksand_c.png",
		"res://assets/sprites/btv_jinn_ground_ash_a.png",
		"res://assets/sprites/btv_jinn_ground_basalt_d.png",
		"res://assets/sprites/btv_jinn_ground_ash_b.png"]
	for gx in range(0, 8):
		for gy in range(0, 4):
			_jinn_ground([grounds[(gx + gy) % grounds.size()]],
				Vector2(gx * 320 - 80, gy * 320 - 60), 1.25, 0.34)
	# --- hub sensory scenes: market (Shuaa), forge (Qatir/anvil), home row ---
	_jinn_dress_set(shuaa_pos + Vector2(-40, -30), "hub", true)
	_jinn_dress_set(qatir_pos + Vector2(30, -20), "hub", false)
	_jinn_prop(["res://assets/sprites/btv_jinn_dome_house.png"], Vector2(250, 210), 0.72)
	_jinn_prop(["res://assets/sprites/btv_jinn_dome_house.png"], Vector2(560, 200), 0.72, 1.0, Color(0.82, 0.72, 0.62))
	_jinn_prop(["res://assets/sprites/btv_jinn_basalt_wall.png"], Vector2(405, 150), 0.8)
	_jinn_pool(Vector2(405, 250), 3.0, Color(1.0, 0.66, 0.34), "home") # home light
	_jinn_pool(flame_pos, 2.8, Color(0.45, 0.75, 1.0), "forge") # blue flame pool
	_jinn_smoke(flame_pos + Vector2(0, -70), 1.0)
	# --- every town: incense, covenant, materials, fauna ---
	for tid in FR_TOWNS:
		var c: Vector2 = FR_TOWNS[tid]["pos"]
		var reg := String(FR_TOWNS[tid]["region"])
		_jinn_dress_set(c, reg, true)
		_jinn_prop(["res://assets/sprites/btv_jinn_dome_house.png"], c + Vector2(-330, -190), 0.66)
		_jinn_fauna("ash_bird", c + Vector2(-240, -260), 190.0, 0.55)
		_jinn_fauna("ash_bird", c + Vector2(260, -220), 160.0, 0.70)
		_jinn_fauna("copper_beetle", c + Vector2(120, 210), 90.0, 0.35)
	# --- hub/valley fauna + wild mist wolves at the dark edges ---
	_jinn_fauna("ash_bird", Vector2(420, 240), 240.0, 0.6)
	_jinn_fauna("ash_bird", Vector2(1150, 420), 260.0, 0.5)
	_jinn_fauna("copper_beetle", qatir_pos + Vector2(90, 90), 80.0, 0.3)
	_jinn_fauna("copper_beetle", Vector2(1500, 620), 110.0, 0.32)
	_jinn_fauna("mist_wolf", Vector2(2850, -650), 300.0, 0.42) # forest edge
	_jinn_fauna("mist_wolf", Vector2(-1500, 2350), 320.0, 0.40) # desert/ruins edge
	_jinn_fauna("mist_wolf", Vector2(-3200, 300), 300.0, 0.44) # waste edge
	# --- sealed doors: seal disc + covenant tablet at every lair door ---
	for key in BOSS_LAIR:
		var pos := _lair_door_pos(key)
		var reg := String(BOSS_LAIR[key].get("region", "hub"))
		_jinn_prop(["res://assets/sprites/btv_jinn_seal_disc.png"], pos + Vector2(0, -86), 0.5,
			0.95, JINN_FLAME_BY_REGION.get(reg, Color.WHITE))
		_jinn_prop(["res://assets/sprites/btv_jinn_covenant_tablet.png"], pos + Vector2(104, 26), 0.5)
		_jinn_prop(["res://assets/sprites/btv_jinn_sealed_door.png"], pos + Vector2(-118, -40), 0.62)
		_jinn_pool(pos + Vector2(0, 40), 1.8, JINN_FLAME_BY_REGION.get(reg, Color(1, 0.62, 0.3)))
	# --- Jinn flame classes on hub + town NPCs ---
	for spec in [[npc_pos, "hub"], [qatir_pos, "hub"], [barbour_pos, "hub"], [shuaa_pos, "hub"]]:
		var holder := Node2D.new()
		holder.position = spec[0] - Vector2(32, 96)
		holder.z_index = _depth_z((spec[0] as Vector2).y) - 1
		add_child(holder)
		_jinn_flame_aura(holder, String(spec[1]), 1.5, 0.26)
	for key in fr_town_npc_sprites:
		var spr = fr_town_npc_sprites[key].get("spr")
		if spr is Sprite2D:
			var tid := String(key).split(":")[0]
			var reg := String(FR_TOWNS.get(tid, {}).get("region", "hub"))
			_jinn_flame_aura(spr, reg, 1.35, 0.24)

func _jinn_build_hud(layer: CanvasLayer) -> void:
	# Falling ash over the dusk (screen space, cheap, never blocks input).
	if not jinn_ashfall.is_empty():
		return
	var path := _jinn_tex(["res://assets/sprites/btv_jinn_ashfall_overlay.png",
		"res://assets/sprites/btv_fx_fog_puff_v05.png"])
	if path == "":
		return
	for i in range(34):
		var sp := Sprite2D.new()
		sp.texture = _tex(path)
		sp.position = Vector2(randf() * 1600.0, randf() * 900.0)
		var sc := randf_range(0.10, 0.30)
		sp.scale = Vector2(sc, sc)
		sp.modulate = Color(0.92, 0.88, 0.80, randf_range(0.16, 0.42))
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		layer.add_child(sp)
		jinn_ashfall.append({"spr": sp, "speed": randf_range(14.0, 38.0),
			"drift": randf_range(-9.0, 9.0), "phase": randf() * TAU})

func _jinn_tick(delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for f in jinn_fauna:
		var sp := f["spr"] as Sprite2D
		if not is_instance_valid(sp):
			continue
		var ph := float(f["phase"]) + t * float(f["speed"])
		var home: Vector2 = f["home"]
		var r := float(f["radius"])
		var kind := String(f["kind"])
		if kind == "ash_bird":
			sp.position = home + Vector2(cos(ph) * r, sin(ph * 1.7) * r * 0.28 - 30.0)
			sp.flip_h = sin(ph) > 0.0
		elif kind == "mist_wolf":
			sp.position = home + Vector2(cos(ph) * r, sin(ph) * r * 0.36)
			sp.flip_h = sin(ph) > 0.0
			sp.modulate.a = 0.62 + 0.20 * sin(t * 1.3 + float(f["phase"]))
		else: # copper beetle: slow material-creature crawl, pauses by sine gate
			var crawl := sin(ph * 0.6)
			sp.position = home + Vector2(crawl * r, sin(ph * 1.9) * 16.0)
			sp.flip_h = cos(ph * 0.6) < 0.0
		sp.z_index = _depth_z(sp.position.y) + (60 if kind == "ash_bird" else 5)
		var frames: Array = f["frames"]
		if frames.size() > 1:
			var idx := int(t * (7.0 if kind == "ash_bird" else 4.0) + float(f["phase"])) % frames.size()
			var p := String(frames[idx])
			if sp.texture == null or sp.texture.resource_path != p:
				sp.texture = _tex(p)
	for s in jinn_smoke:
		var sp2 := s["spr"] as Sprite2D
		if is_instance_valid(sp2):
			var base: Vector2 = s["base"]
			sp2.position = base + Vector2(sin(t * 0.7 + float(s["phase"])) * 9.0,
				-14.0 + sin(t * 0.45 + float(s["phase"])) * 10.0)
			sp2.modulate.a = 0.34 + 0.12 * sin(t * 0.9 + float(s["phase"]))
	for a in jinn_ashfall:
		var sp3 := a["spr"] as Sprite2D
		if not is_instance_valid(sp3):
			continue
		sp3.position.y += float(a["speed"]) * delta
		sp3.position.x += (float(a["drift"]) + sin(t + float(a["phase"])) * 6.0) * delta
		if sp3.position.y > 930.0:
			sp3.position = Vector2(randf() * 1600.0, -30.0)
		if sp3.position.x < -40.0:
			sp3.position.x = 1640.0
		elif sp3.position.x > 1640.0:
			sp3.position.x = -40.0

func _seal_text(amount: int) -> String:
	return ProgressionData.format_seals_ar(amount)

func _seal_wallet_text() -> String:
	return ProgressionData.format_seals_ar(progression.seal_total())
