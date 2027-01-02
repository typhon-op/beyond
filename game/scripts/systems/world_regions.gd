extends "res://scripts/systems/core_util.gd"

## Beyond the Veil — regions, chunks, tiles, world building.
## P3-5 module split: part of one inheritance chain (state_data -> ... -> save_title_flow -> main.gd).
## Shared state lives in state_data.gd; callees are always in this or an earlier file.




# A4 combat/dialogue music layering: dialogue ducks music, combat lifts it,
# explore is neutral. Offset rides on top of the user's music slider.
var a4_music_state := "explore"
var a4_music_offset_db := 0.0
# A3: exploration music rests between plays (ambience continues); boss loops.
var a3_gap_t := -1.0
var a3_gap_len := 10.0

func _a4_music_target() -> Array:
	if dialogue_box and dialogue_box.visible:
		return ["dialogue", -6.0]
	if fx_in_combat or boss_active or ra_boss_active != "" or rb_boss_active != "" or rc_boss_active != "" or fr_warden_active != "":
		return ["combat", 3.0]
	return ["explore", 0.0]

func _a4_apply_music_bus() -> void:
	var idx := AudioServer.get_bus_index("Music")
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, -8.0 + linear_to_db(maxf(0.001, float(settings.get("music", 0.8)))) + a4_music_offset_db)

func _a4_music_tick(delta: float) -> void:
	if not audio_ready:
		return
	var t := _a4_music_target()
	a4_music_state = String(t[0])
	var target := float(t[1])
	if absf(a4_music_offset_db - target) > 0.01:
		a4_music_offset_db = move_toward(a4_music_offset_db, target, maxf(delta, 0.0) * 8.0)
		_a4_apply_music_bus()
	_a3_gap_tick(delta)
	_a5_phase_layer_tick(delta)

# A5 boss phase music layer (Bridge Keeper first): a procedural anvil/chain
# loop fades in over the valley boss theme at phase 2 and intensifies
# (louder + faster) at phase 3. No binary asset; dialogue ducking still
# applies because the layer rides the Music bus.
var a5_phase_player: AudioStreamPlayer
var a5_phase_layer_phase := 0

func _a5_phase_layer_stream() -> AudioStreamWAV:
	# 3.2s seamless loop: frame-drum/anvil tolls on each 0.8s beat over a
	# chain-rattle bed; every hit decays inside its beat so the loop wraps
	# without a click. Original procedural audio, no external sample.
	var rate := 22050
	var frames := int(rate * 3.2)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var seed_v := 777001
	var lp := 0.0
	for i in frames:
		var t := float(i) / rate
		var beat := fmod(t, 0.8)
		var beat_i := int(t / 0.8)
		seed_v = (seed_v * 1103515245 + 12345) & 0x7fffffff
		var noise := float(seed_v % 2000) / 1000.0 - 1.0
		lp = lp * 0.60 + noise * 0.40
		var accent := 1.0 if beat_i % 2 == 0 else 0.62
		var toll := (sin(TAU * 147.0 * beat) * 0.40 + sin(TAU * 147.0 * 2.76 * beat) * 0.20 + sin(TAU * 147.0 * 5.40 * beat) * 0.08) * exp(-7.0 * beat) * accent
		var drum := sin(TAU * 64.0 * beat) * 0.34 * exp(-11.0 * beat) * accent
		var chain := lp * 0.10 * (0.5 + 0.5 * sin(TAU * 6.25 * t))
		var v := int(clampf(toll + drum + chain, -1.0, 1.0) * 32767.0)
		data[i * 2] = v & 0xff
		data[i * 2 + 1] = (v >> 8) & 0xff
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = frames
	return wav

func _a5_phase_layer_tick(delta: float) -> void:
	# Bridge Keeper is the `boss` dict (other story bosses use ra/rb/rc).
	var phase := 0
	if boss_active and boss.get("alive", false):
		phase = int(boss.get("phase", 1))
	var target_db := -40.0
	if phase == 2:
		target_db = -16.0
	elif phase >= 3:
		target_db = -11.0
	if a5_phase_player == null:
		if target_db <= -40.0:
			a5_phase_layer_phase = phase
			return
		a5_phase_player = AudioStreamPlayer.new()
		a5_phase_player.bus = "Music"
		a5_phase_player.volume_db = -40.0
		a5_phase_player.stream = _a5_phase_layer_stream()
		add_child(a5_phase_player)
	if phase != a5_phase_layer_phase:
		a5_phase_layer_phase = phase
		a5_phase_player.pitch_scale = 1.18 if phase >= 3 else 1.0
		if target_db > -40.0 and not a5_phase_player.playing:
			a5_phase_player.play()
	if absf(a5_phase_player.volume_db - target_db) > 0.01:
		a5_phase_player.volume_db = move_toward(a5_phase_player.volume_db, target_db, maxf(delta, 0.0) * 12.0)
	if target_db <= -40.0 and a5_phase_player.volume_db <= -39.0 and a5_phase_player.playing:
		a5_phase_player.stop()

func _a3_gap_tick(delta: float) -> void:
	if music_current < 0 or music_region == "boss" or music_region == "":
		return
	var player: AudioStreamPlayer = music_players[music_current]
	if a3_gap_t >= 0.0:
		if a4_music_state == "combat":  # fight starts: music returns now
			a3_gap_t = -1.0
			if not player.playing and player.stream:
				player.play()
			return
		a3_gap_t -= maxf(delta, 0.0)
		if a3_gap_t <= 0.0:
			a3_gap_t = -1.0
			if not player.playing and player.stream:
				player.play()
	elif not player.playing and player.stream:
		a3_gap_t = a3_gap_len  # track ended: quiet gap, ambience only

func _set_ambience(new_region: String, instant := false) -> void:
	if not audio_ready or new_region == amb_region:
		return
	amb_region = new_region
	var next_i := 1 - amb_current if amb_current >= 0 else 0
	var incoming: AudioStreamPlayer = amb_players[next_i]
	var amb_file: String = _fr_parent_region(new_region) if _fr_parent_region(new_region) in ["hub","valley","forest","marsh","desert","heights","ruins","throne","waste"] else "valley"
	var stream: AudioStream = _stream("res://assets/audio/amb_%s_loop.ogg" % amb_file)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	incoming.stream = stream
	var amb_gain: float = {"desert": -3.6, "heights": -3.6, "waste": -3.0, "valley": -1.9, "forest": 1.1, "ruins": 0.5, "hub": 0.7, "marsh": 0.2, "throne": 0.1}.get(amb_file, 0.0)
	incoming.volume_db = amb_gain if instant else -40.0
	incoming.play()
	if amb_current >= 0:
		var outgoing: AudioStreamPlayer = amb_players[amb_current]
		if instant:
			outgoing.stop()
		else:
			var tw := create_tween()
			tw.set_parallel(true)
			tw.tween_property(incoming, "volume_db", amb_gain, 1.5)
			tw.tween_property(outgoing, "volume_db", -40.0, 1.5)
			tw.chain().tween_callback(outgoing.stop)
	amb_current = next_i
	# A05: walking across a region line mid-boss must not kill boss music;
	# instant (teleport/load/respawn) still resets it.
	if instant or music_region != "boss":
		_set_music(new_region, instant)


func _set_music(new_region: String, instant := false) -> void:
	if not audio_ready or new_region == music_region:
		return
	music_region = new_region
	var next_i := 1 - music_current if music_current >= 0 else 0
	var incoming: AudioStreamPlayer = music_players[next_i]
	var mus_file: String = _fr_parent_region(new_region) if _fr_parent_region(new_region) in ["hub","valley","forest","marsh","desert","heights","ruins","throne","waste","boss"] else "valley"
	# D1 Nour: unique boss theme per arena region, fallback shared loop
	if mus_file == "boss":
		var boss_region: String = _fr_parent_region(amb_region)
		if boss_region in ["valley","forest","marsh","desert","heights","ruins","throne","waste"] and ResourceLoader.exists("res://assets/audio/mus_boss_%s_loop.ogg" % boss_region):
			mus_file = "boss_" + boss_region
	var stream: AudioStream = _stream("res://assets/audio/mus_%s_loop.ogg" % mus_file)
	if stream is AudioStreamOggVorbis:
		# A3: boss loops seamlessly; exploration plays once, then quiet gap
		(stream as AudioStreamOggVorbis).loop = mus_file.begins_with("boss")
	a3_gap_t = -1.0
	incoming.stream = stream
	# A05: one shared boss composition, pitched per fight region so each
	# boss/warden arena reads differently; explore loops always reset to 1.0.
	incoming.pitch_scale = 1.0
	var mus_gain: float = 1.5 if mus_file.begins_with("boss") else {"throne": -0.1, "desert": -0.2, "waste": -0.5, "hub": -1.1, "marsh": -1.5, "ruins": -1.7, "valley": -1.8, "forest": -1.9, "heights": -2.5}.get(mus_file, 0.0)
	incoming.volume_db = mus_gain if instant else -40.0
	incoming.play()
	if music_current >= 0:
		var outgoing: AudioStreamPlayer = music_players[music_current]
		if instant:
			outgoing.stop()
		else:
			var tw := create_tween()
			tw.set_parallel(true)
			tw.tween_property(incoming, "volume_db", mus_gain, 1.5)
			tw.tween_property(outgoing, "volume_db", -40.0, 1.5)
			tw.chain().tween_callback(outgoing.stop)
	music_current = next_i


func _sprite(path: String, pos: Vector2, scale2 := 2.0, z := 0) -> Sprite2D:
	# Premium tiles v05: 8 painted variants/biome picked by position hash,
	# per-tile tint, detail-overlay scatter + biome transition blends.
	if "_v01.png" in path and "btv_tile_" in path and z <= -60:
		var td_path := _td_tile_path(path, pos)
		if td_path != "":
			var td_sp := Sprite2D.new()
			td_sp.texture = _tex(td_path)
			td_sp.z_index = z
			td_sp.centered = false
			td_sp.scale = Vector2(scale2 * 0.25, scale2 * 0.25)
			td_sp.position = pos
			td_sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			var th := _td_hash(pos)
			var tint := 0.975 + float(th % 9) * 0.005 # visual polish: narrow tint, no checkerboard
			td_sp.modulate = Color(tint, tint * 0.995, tint * 0.99)
			_mx_register_tile(td_path, td_sp)
			if z <= -90:
				_td_tile_dressing(path, pos, th)
			return td_sp
	# Premium sprite integration: higher-res art, same footprint.
	if "_v01.png" in path and ("btv_boss_" in path or "btv_tile_" in path or "btv_vfx_" in path or "btv_fx_" in path or "btv_char_" in path or "btv_npc_" in path or "btv_mon_" in path or "btv_pet_" in path or "btv_mount_" in path or "btv_prop_" in path or "btv_icon_" in path or "btv_mx_" in path):
		var v04 := path.replace("_v01.png", "_v04.png")
		if ResourceLoader.exists(v04):
			path = v04; scale2 *= 0.5 if "nova_ring" in path else 0.25
	elif "_v02.png" in path and ("btv_char_" in path or "btv_npc_" in path or "btv_mon_" in path or "btv_pet_" in path or "btv_mount_" in path):
		var v04b := path.replace("_v02.png", "_v04.png")
		if ResourceLoader.exists(v04b):
			path = v04b; scale2 *= 0.5
	elif "_v01.png" in path and ("btv_char_" in path or "btv_npc_" in path or "btv_mon_" in path):
		var v02 := path.replace("_v01.png", "_v02.png")
		if ResourceLoader.exists(v02):
			path = v02; scale2 *= 0.5
	var sp := Sprite2D.new()
	sp.texture = _tex(path)
	sp.z_index = z
	sp.centered = false
	sp.scale = Vector2(scale2, scale2)
	sp.position = pos
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if "_v04" in path else CanvasItem.TEXTURE_FILTER_NEAREST
	if ("btv_npc_" in path or "btv_boss_" in path or "btv_mon_" in path) and "_idle_v04.png" in path:
		# 4-orientation default: actors face down until movement says otherwise.
		var down_path := path.replace("_idle_v04.png", "_idle_down_v04.png")
		if _res_exists(down_path):
			sp.texture = _tex(down_path)
		if "btv_npc_" in path:
			_npc_orient(sp, Vector2.ZERO)
	# v1.1 chunk culling: ground tiles are registered, not added; _mx_chunk_manager
	# spawns only chunks within 1400px of hero (map-expansion.md performance gate).
	if z <= -60 and ("btv_tile_" in path or "btv_mx_tile_" in path):
		_mx_register_tile(path, sp)
		return sp
	if z <= -60:
		_ui_ground_add(sp)
	else:
		add_child(sp)
	return sp


func _apply_settings() -> void:
	_fr_apply_graphics()
	if not audio_ready:
		return
	AudioServer.set_bus_mute(0, bool(settings.get("mute", false)))
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, float(settings.get("master", 0.9)))))
	for pair in [["Music", "music", -8.0], ["SFX", "sfx", -2.0], ["UI", "sfx", -6.0], ["Ambience", "ambience", -10.0]]:
		var idx := AudioServer.get_bus_index(pair[0])
		if idx >= 0:
			var extra := a4_music_offset_db if pair[0] == "Music" else 0.0 # A4 layering rides on slider
			AudioServer.set_bus_volume_db(idx, float(pair[2]) + linear_to_db(maxf(0.001, float(settings.get(pair[1], 0.8)))) + extra)


func _obstacles() -> Array:
	var obs := [[flame_pos, 34.0], [anvil_pos, 30.0], [npc_pos, 26.0], [qatir_pos, 26.0], [barbour_pos, 26.0], [shuaa_pos, 26.0], [bank_pos, 28.0], [board_pos, 24.0], [shrine_valley_pos, 30.0]]
	if boss_active and boss.get("alive", false):
		obs.append([boss["pos"], 34.0])
	for n in nodes:
		obs.append([n["pos"], 20.0 if String(n["type"]) == "node_ash_tree" else 26.0])
	for m in monsters:
		if m["alive"]:
			obs.append([m["pos"], 22.0])
	return obs


func _collide_circle(c: Vector2, r: float) -> void:
	# Same push-out math/order as the old _obstacles() loop, but squared
	# distance early-out and no per-frame array of ~700 sub-arrays built.
	var diff: Vector2 = progression.player_pos - c
	var d2 := diff.length_squared()
	if d2 >= r * r:
		return
	var d := sqrt(d2)
	if d > 0.01:
		progression.player_pos = c + diff / d * r
	else:
		progression.player_pos = c + Vector2(r, 0)


func _resolve_collision() -> void:
	_collide_circle(flame_pos, 34.0)
	_collide_circle(anvil_pos, 30.0)
	_collide_circle(npc_pos, 26.0)
	_collide_circle(qatir_pos, 26.0)
	_collide_circle(barbour_pos, 26.0)
	_collide_circle(shuaa_pos, 26.0)
	_collide_circle(bank_pos, 28.0)
	_collide_circle(board_pos, 24.0)
	_collide_circle(shrine_valley_pos, 30.0)
	if boss_active and boss.get("alive", false):
		_collide_circle(boss["pos"], 34.0)
	for n in nodes:
		_collide_circle(n["pos"], 20.0 if String(n["type"]) == "node_ash_tree" else 26.0)
	for m in monsters:
		if m["alive"]:
			_collide_circle(m["pos"], 22.0)
	progression.player_pos = _fxc_resolve(progression.player_pos, 12.0) # _fxc_ hook: houses/stalls/props


func _vs_prop(file: String, pos: Vector2, sc := 2.0) -> Sprite2D:
	var spr := _sprite("res://assets/sprites/%s.png" % file, pos - Vector2(16 * sc, 24 * sc), sc)
	if "btv_npc_" in file and "_idle" in file:
		_npc_orient(spr, Vector2.ZERO) # static NPCs face down until they move
	prop_sprites.append({"pos": pos, "spr": spr})
	return spr


func _ra_region_at(pos: Vector2) -> String:
	if pos.y < 0.0: return "forest"
	if pos.y >= 900.0: return "marsh"
	return "hub" if pos.x < HUB_X else "valley"


func _ra_region_name(r: String) -> String:
	return {"hub": "عَتَبَة الرَّماد", "valley": "وادي الجَمْر", "forest": "غابة العُتْمَة", "marsh": "سَبْخَة النُّحاس"}.get(r, r)


func _ra_in_light(pos: Vector2) -> bool:
	if lantern_on and pos.distance_to(progression.player_pos) <= (260.0 if progression.count("lantern_brass_up") > 0 else 170.0):
		return true
	for b in ra_braziers:
		if b["lit"] and pos.distance_to(b["pos"]) <= 190.0:
			return true
	if pos.distance_to(ra_shrine_forest) <= 200.0:
		return true
	return false


func _ra_speed_mult() -> float:
	var mult := progression.set_speed_mult() # set bonus speed
	if ra_hero_slow > 0.0: mult *= 0.55
	for z in ra_web_zones:
		if z.has_point(progression.player_pos): mult *= 0.6
	for z in ra_mud_zones:
		if z.has_point(progression.player_pos) and not progression.is_equipped("armor_marsh_boots"):
			mult *= 0.55
	return mult


func _ra_boss_reset_all() -> void:
	for key in RA_BOSS_DEFS:
		_ra_boss_reset(key)
	ra_boss_active = ""


func _ra_boss_reset(key: String) -> void:
	var def: Dictionary = RA_BOSS_DEFS[key]
	var old: Dictionary = ra_bosses.get(key, {})
	if is_instance_valid(old.get("spr")):
		(old["spr"] as Sprite2D).queue_free()
	var echo: bool = bool(progression.ra_echo_ready.get(key, false)) and (String(def["id"]) in progression.defeated_bosses)
	var hp := int(def["echo_hp"]) if echo else int(def["hp"])
	var spr := _sprite("res://assets/sprites/%s_idle_v01.png" % def["file"], def["pos"] - Vector2(64, 128), 2.0)
	if echo: spr.modulate = Color(0.75, 0.85, 1.0, 0.8)
	ra_bosses[key] = {"key": key, "pos": def["pos"], "hp": hp, "max_hp": hp, "shield": int(def["shield"]),
		"alive": true, "active": false, "echo": echo, "phase": 1, "state": "idle", "timer": 0.0,
		"cooldowns": {}, "stagger": 0.0, "flash": 0.0, "spr": spr, "adds": {}}
	if key == "nassaj":
		for b in ra_braziers:
			b["lit"] = false
			(b["spr"] as Sprite2D).modulate = Color(0.45, 0.45, 0.5)


func _ra_boss_cd(b: Dictionary, name: String, cd: float) -> bool:
	var cds: Dictionary = b["cooldowns"]
	if float(cds.get(name, 0.0)) > 0.0:
		return false
	cds[name] = cd * (0.8 if int(b["phase"]) == 3 else 1.0)
	return true


func _ra_boss_projectile(b: Dictionary, dir: Vector2, speed: float, dmg: int, poison := false) -> void:
	projectiles.append({"pos": b["pos"] + Vector2(0, -50), "vel": dir * speed,
		"poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", b["pos"], 1.0, 3950),
		"dmg": dmg, "acc": int(RA_BOSS_DEFS[ra_boss_active]["acc"]), "life": 3.5, "poison": poison})


func _rb_region_at(pos: Vector2) -> String:
	if pos.y < -900.0: return "heights"
	if pos.x < 0.0: return "desert"
	return _ra_region_at(pos)


func _rb_region_name(r: String) -> String:
	if r == "desert": return "صحراء الصَّهْد"
	if r == "heights" or r == "anvil": return "مرتفعات الحديد"
	return _ra_region_name(r)


func _rb_in_shade(pos: Vector2) -> bool:
	for z in rb_shade_zones:
		if z.has_point(pos): return true
	if pos.distance_to(rb_shrine_desert) <= 190.0: return true
	return false


func _rb_near_vent(pos: Vector2) -> bool:
	for v in rb_vents:
		if pos.distance_to(v) <= 170.0: return true
	return pos.distance_to(rb_shrine_heights) <= 200.0


func _rb_on_ice(pos: Vector2) -> bool:
	if _mx_region_at(pos) != "heights": return false
	for z in rb_ice_zones:
		if z.has_point(pos): return true
	return false


func _rb_speed_mult() -> float:
	var mult := 1.0
	for z in rb_quicksand:
		if z.has_point(progression.player_pos) and dodge_timer <= 0.0: mult *= 0.5
	if rb_thirst >= 100.0: mult *= 0.8
	if rb_frost >= 100.0: mult *= 0.7
	return mult


func _rb_move_velocity(desired: Vector2, delta: float) -> Vector2:
	if _rb_on_ice(progression.player_pos) and not progression.is_equipped("boots_spikes"):
		rb_slide_vel = rb_slide_vel.lerp(desired, clampf(delta * 2.2, 0.0, 1.0))
		return rb_slide_vel
	rb_slide_vel = desired
	return desired


func _rb_boss_reset_all() -> void:
	for key in RB_BOSS_DEFS:
		_rb_boss_reset(key)
	rb_boss_active = ""


func _rb_boss_reset(key: String) -> void:
	var def: Dictionary = RB_BOSS_DEFS[key]
	var old: Dictionary = rb_bosses.get(key, {})
	if is_instance_valid(old.get("spr")):
		(old["spr"] as Sprite2D).queue_free()
	var echo: bool = bool(progression.rb_echo_ready.get(key, false)) and (String(def["id"]) in progression.defeated_bosses)
	var hp := int(def["echo_hp"]) if echo else int(def["hp"])
	var spr := _sprite("res://assets/sprites/%s_idle_v01.png" % def["file"], def["pos"] - Vector2(64, 128), 2.0)
	if echo: spr.modulate = Color(0.75, 0.85, 1.0, 0.8)
	rb_bosses[key] = {"key": key, "pos": def["pos"], "hp": hp, "max_hp": hp, "shield": int(def["shield"]),
		"alive": true, "active": false, "echo": echo, "phase": 1, "state": "idle", "timer": 0.0,
		"cooldowns": {}, "stagger": 0.0, "flash": 0.0, "spr": spr, "hands_stuck": 0.0}


func _rb_boss_cd(b: Dictionary, name: String, cd: float) -> bool:
	var cds: Dictionary = b["cooldowns"]
	if float(cds.get(name, 0.0)) > 0.0:
		return false
	cds[name] = cd * (0.8 if int(b["phase"]) == 3 else 1.0)
	return true


func _rb_boss_projectile(b: Dictionary, dir: Vector2, speed: float, dmg: int) -> void:
	projectiles.append({"pos": b["pos"] + Vector2(0, -50), "vel": dir * speed,
		"poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", b["pos"], 1.0, 3950),
		"dmg": dmg, "acc": int(RB_BOSS_DEFS[rb_boss_active]["acc"]), "life": 3.5, "poison": false})


func _rc_xp_mult(type_id: String) -> float:
	if type_id in ["ayn_alzill", "nasij_saghir", "difdaa_alatma", "haris_alsitar"]: return 1.9
	if type_id in ["ghatis_saghir", "saratan_alnuhas", "sayyad_alqasab", "wahsh_altin"]: return 2.8
	if type_id in ["sand_crawler", "shade_thief", "heat_blower", "bone_camel"]: return 3.7
	if type_id in ["frost_wolf", "foundry_guard", "ice_sculptor", "iron_bear"]: return 4.6
	if type_id in ["shahid_alhibr", "kalb_alahd", "thuban_albarq", "haris_alarchive", "qadi_ghariq"]: return 5.5
	if type_id in ["zill_al_arsh", "haris_alfaragh", "hamsa_saghira"]: return 6.4
	if type_id in ["jidhr_jai", "ramad_mashi", "haris_albawwar"]: return 7.3
	return 1.0


func _rc_waste_allowed(pos: Vector2) -> bool:
	if progression.endgame_path == "STEADFAST" or progression.second_map_unlocked:
		return true
	# Tree clearing only, after Seventh King, so the choice itself is reachable;
	# forge/shrine/rootheart deeper in Waste stay Steadfast-only.
	if "boss_almalik_alsabi" in progression.defeated_bosses and progression.endgame_path == "NONE":
		return pos.distance_to(rc_tree_pos) <= 260.0
	return false

func _rc_region_at(pos: Vector2) -> String:
	if pos.x < -2400.0: return "waste"
	if pos.x < -1200.0:
		return "throne" if pos.y < -900.0 else "ruins"
	return _rb_region_at(pos)


func _rc_region_name(r: String) -> String:
	match r:
		"ruins", "drowned": return "أطلال المدينة الغارقة"
		"throne", "balcony": return "عرش الحِجاب"
		"waste": return "أرض البوار"
	return _rb_region_name(r)


func _rc_in_water(pos: Vector2) -> bool:
	for z in rc_water_zones:
		if z.has_point(pos): return true
	return false


func _rc_speed_mult() -> float:
	var mult := 1.0
	if _rc_region_at(progression.player_pos) == "ruins" and _rc_in_water(progression.player_pos) and dodge_timer <= 0.0:
		mult *= 0.75
	for z in rc_ink_pools:
		if z.has_point(progression.player_pos):
			mult *= 0.8
	if rc_fear >= 100.0:
		mult *= 0.7
	return mult


func _rc_boss_reset_all() -> void:
	for key in RC_BOSS_DEFS:
		_rc_boss_reset(key)
	rc_boss_active = ""


func _rc_boss_reset(key: String) -> void:
	var def: Dictionary = RC_BOSS_DEFS[key]
	var old: Dictionary = rc_bosses.get(key, {})
	if is_instance_valid(old.get("spr")):
		(old["spr"] as Sprite2D).queue_free()
	var echo: bool = bool(progression.rc_echo_ready.get(key, false)) and (String(def["id"]) in progression.defeated_bosses)
	var scale := 1.0 + 0.6 * progression.rebirth_cycle
	var hp := int(round((int(def["echo_hp"]) if echo else int(def["hp"])) * scale))
	var shield := int(def["shield"])
	if key == "seventh":
		shield = int(round(shield * (1.0 - 0.05 * maxi(0, progression.seal_shards.size() - 3))))
	var spr := _sprite("res://assets/sprites/%s_idle_v01.png" % def["file"], def["pos"] - Vector2(64, 128), 2.0)
	if echo: spr.modulate = Color(0.75, 0.85, 1.0, 0.8)
	rc_bosses[key] = {"key": key, "pos": def["pos"], "hp": hp, "max_hp": hp, "shield": shield,
		"alive": true, "active": false, "echo": echo, "phase": 1, "state": "idle", "timer": 0.0,
		"cooldowns": {}, "stagger": 0.0, "stagger_mult": 2.0, "flash": 0.0, "spr": spr,
		"channel_timer": 18.0, "exposed": 0.0}
	if key == "katib":
		for d in rc_desks:
			if is_instance_valid(d.get("spr")): (d["spr"] as Sprite2D).queue_free()
		rc_desks.clear()
		for dp in [Vector2(-2000, 750), Vector2(-1600, 750), Vector2(-1800, 1050)]:
			var dspr := _vs_prop("btv_prop_contract_desk_v01", dp)
			rc_desks.append({"pos": dp, "hp": 120, "alive": true, "spr": dspr})


func _rc_boss_cd(b: Dictionary, name: String, cd: float) -> bool:
	var cds: Dictionary = b["cooldowns"]
	if float(cds.get(name, 0.0)) > 0.0:
		return false
	cds[name] = cd * (0.8 if int(b["phase"]) == 3 else 1.0)
	return true


func _rc_boss_projectile(b: Dictionary, dir: Vector2, speed: float, dmg: int) -> void:
	projectiles.append({"pos": b["pos"] + Vector2(0, -50), "vel": dir * speed,
		"poly": _proj_sprite("res://assets/sprites/btv_vfx_lightning_1_v01.png" if rc_boss_active == "katib" else "res://assets/sprites/btv_vfx_void_1_v01.png", b["pos"], 1.0, 3950),
		"dmg": dmg, "acc": int(RC_BOSS_DEFS[rc_boss_active]["acc"]), "life": 3.5, "poison": false})


func _mx_chunk_key(pos: Vector2) -> Vector2i:
	return Vector2i(floori((pos.x - WORLD.position.x) / MX_CHUNK), floori((pos.y - WORLD.position.y) / MX_CHUNK))


func _mx_register_tile(path: String, sp: Sprite2D) -> void:
	var key := _mx_chunk_key(sp.position)
	if not mx_tiles_by_chunk.has(key):
		mx_tiles_by_chunk[key] = []
	mx_tiles_by_chunk[key].append({"path": path, "pos": sp.position, "scale": sp.scale,
		"z": sp.z_index, "modulate": sp.modulate, "rotation": sp.rotation, "spr": null, "template": sp})
	mx_tile_count += 1


func _mx_chunk_manager(force := false) -> void:
	# Spawn tile sprites only in chunks within radius; free far chunk sprites.
	for key in mx_tiles_by_chunk:
		var center := WORLD.position + Vector2((float(key.x) + 0.5) * MX_CHUNK, (float(key.y) + 0.5) * MX_CHUNK)
		var desired := progression.player_pos.distance_to(center) <= MX_CHUNK_RADIUS + MX_CHUNK * 0.71
		if not force and bool(mx_active_chunks.get(key, false)) == desired:
			continue
		mx_active_chunks[key] = desired
		for spec in mx_tiles_by_chunk[key]:
			if desired and spec["spr"] == null:
				var sp: Sprite2D = spec["template"]
				if not is_instance_valid(sp):
					sp = Sprite2D.new()
					sp.texture = _tex(spec["path"])
					sp.centered = false
					sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if ("_v04" in String(spec["path"]) or "_v05" in String(spec["path"])) else CanvasItem.TEXTURE_FILTER_NEAREST
				sp.position = spec["pos"]
				sp.scale = spec["scale"]
				sp.z_index = int(spec["z"])
				sp.modulate = spec["modulate"]
				sp.rotation = float(spec["rotation"])
				_ui_ground_add(sp)
				spec["spr"] = sp
				spec["template"] = null
			elif not desired and spec["spr"] == null and is_instance_valid(spec["template"]):
				var tpl: Sprite2D = spec["template"]
				spec["pos"] = tpl.position
				spec["scale"] = tpl.scale
				spec["modulate"] = tpl.modulate
				spec["rotation"] = tpl.rotation
				tpl.queue_free()
				spec["template"] = null
			elif not desired and spec["spr"] != null:
				var sp2: Sprite2D = spec["spr"]
				# capture any post-build mutation before freeing
				spec["pos"] = sp2.position
				spec["scale"] = sp2.scale
				spec["modulate"] = sp2.modulate
				spec["rotation"] = sp2.rotation
				if sp2.get_parent(): sp2.get_parent().remove_child(sp2)
				sp2.queue_free()
				spec["spr"] = null
				spec["template"] = null
	# cull static nodes/props beyond view (landmarks stay visible from afar)
	for n in nodes:
		(n["poly"] as Sprite2D).visible = progression.player_pos.distance_to(n["pos"]) <= 1500.0
	for pr in prop_sprites:
		if bool(pr.get("landmark", false)):
			continue
		if is_instance_valid(pr.get("spr")):
			(pr["spr"] as Sprite2D).visible = progression.player_pos.distance_to(pr["pos"]) <= 1700.0


func _mx_active_tile_count() -> int:
	var n := 0
	for key in mx_tiles_by_chunk:
		if bool(mx_active_chunks.get(key, false)):
			n += mx_tiles_by_chunk[key].size()
	return n


func _mx_region_at(pos: Vector2) -> String:
	# Final-push East sectors first; then outer bands; fallback existing chain.
	if pos.x >= 4800.0:
		if pos.y < -1800.0: return "nebula"
		if pos.y >= 1800.0: return "reed"
		return "salt"
	if pos.x < -4200.0:
		if pos.y < -2700.0: return "balcony"
		if pos.y >= 2700.0: return "drowned"
		return "waste"
	if pos.y < -2700.0: return "anvil"
	if pos.y >= 2700.0: return "canyon"
	if pos.x < -2400.0:
		return "waste"
	if pos.y < -1800.0:
		if pos.x < -1200.0: return "throne"
		if pos.x >= 2400.0: return "forest"
		return "heights"
	if pos.y >= 1800.0:
		if pos.x < -1200.0: return "ruins"
		if pos.x < 0.0: return "desert"
		return "marsh"
	if pos.x >= 2400.0:
		if pos.y < 0.0: return "forest"
		if pos.y >= 900.0: return "marsh"
		return "valley"
	return _rc_region_at(pos)


func _mx_region_name(r: String) -> String:
	var fr_name := _fr_region_name(r)
	return fr_name if fr_name != "" else _rc_region_name(r)


func _mx_all_shrines() -> Dictionary:
	var all := {
		"hub": {"pos": flame_pos, "region": "hub", "name_ar": "عَتَبَة الرَّماد"},
		"valley": {"pos": shrine_valley_pos, "region": "valley", "name_ar": "مقام الوادي"},
		"forest": {"pos": ra_shrine_forest, "region": "forest", "name_ar": "مقام الغابة"},
		"marsh": {"pos": ra_shrine_marsh, "region": "marsh", "name_ar": "مقام السبخة"},
		"desert": {"pos": rb_shrine_desert, "region": "desert", "name_ar": "مقام الصحراء"},
		"heights": {"pos": rb_shrine_heights, "region": "heights", "name_ar": "مقام المرتفعات"},
		"ruins": {"pos": rc_shrine_ruins, "region": "ruins", "name_ar": "مقام الأطلال"},
		"throne": {"pos": rc_shrine_throne, "region": "throne", "name_ar": "مقام العرش"},
		"waste": {"pos": rc_shrine_waste, "region": "waste", "name_ar": "مقام البوار"},
	}
	for id in MX_SHRINES:
		all[id] = MX_SHRINES[id]
	for fr_id in FR_SHRINES:
		all[fr_id] = FR_SHRINES[fr_id]
	all["tower"] = {"pos": P2_TOWER_SHRINE, "region": "heights", "name_ar": "مقام برج الحجاب"}
	return all


func _mx_shrine_name(id: String) -> String:
	var all := _mx_all_shrines()
	if all.has(id):
		return String(all[id]["name_ar"])
	return _mx_region_name(id)


func _mx_tile_file(region_id: String, x: int, y: int) -> String:
	var alt := (x / 64 + y / 64) % 2 == 0
	match region_id:
		"valley": return "btv_tile_scorched_ground_%s_v01.png" % ("a" if alt else "b")
		"forest", "nebula": return "btv_tile_forest_ground_%s_v01.png" % ("a" if alt else "b")
		"marsh": return "btv_tile_marsh_mud_a_v01.png" if alt else "btv_tile_reed_bank_v01.png"
		"reed": return "btv_tile_reed_bank_v01.png" if alt else "btv_tile_marsh_water_a_v01.png" # V5 reed identity
		"desert", "canyon": return "btv_tile_sand_%s_v01.png" % ("a" if alt else "b")
		"salt": return "btv_tile_copper_salt_ground_a_v01.png" # V5 salt identity (v05 family)
		"heights", "anvil": return "btv_tile_snow_a_v01.png" if alt else "btv_tile_ice_a_v01.png"
		"ruins": return "btv_tile_drowned_stone_%s_v01.png" % ("a" if alt else "b")
		"drowned": return "btv_tile_drowned_stone_a_v01.png" if alt else "btv_tile_drowned_water_a_v01.png" # V5 drowned identity
		"throne", "balcony": return "btv_tile_void_floor_%s_v01.png" % ("a" if alt else "b")
		"waste": return "btv_tile_waste_ash_%s_v01.png" % ("a" if alt else "b")
	return "btv_tile_ash_ground_a_v01.png"


func _mx_fill_rect(rect: Rect2) -> void:
	for x in range(int(rect.position.x), int(rect.position.x + rect.size.x), 64):
		for y in range(int(rect.position.y), int(rect.position.y + rect.size.y), 64):
			var reg := _mx_region_at(Vector2(x + 32, y + 32))
			_sprite("res://assets/sprites/" + _mx_tile_file(reg, x, y), Vector2(x, y), 2.0, -100)


func _mx_path_line(a: Vector2, b: Vector2) -> void:
	var steps := maxi(1, int(a.distance_to(b) / 64.0))
	for i in range(steps + 1):
		var pos := a.lerp(b, float(i) / float(steps))
		pos = Vector2(roundf(pos.x / 64.0) * 64.0, roundf(pos.y / 64.0) * 64.0)
		var path_sp := _sprite("res://assets/sprites/btv_mx_tile_path_v04.png", pos, 0.5, -95)
		path_sp.modulate = Color(0.96, 0.92, 0.86, 0.82) # cobble blends into ash ground


func _mx_scatter_pos(center: Vector2, i: int, spread: float) -> Vector2:
	var ox := float((i * 197 + 89) % int(spread * 2.0)) - spread
	var oy := float((i * 269 + 41) % int(spread * 2.0)) - spread
	return center + Vector2(ox, oy)


func _mx_landmark(file: String, pos: Vector2, sc := 3.0) -> Sprite2D:
	var spr := _sprite("res://assets/sprites/%s.png" % file, pos - Vector2(16 * sc, 24 * sc), sc)
	prop_sprites.append({"pos": pos, "spr": spr, "landmark": true})
	return spr


func _mx_minimap_layout() -> void:
	if not minimap_bg:
		return
	minimap_bg.size = Vector2(176, 145.0) * mx_minimap_scale
	if minimap_label:
		minimap_label.size = Vector2(176, 28) * mx_minimap_scale
	# enlarged map pushes inventory/skills below it instead of overlapping them
	var below := 182.0 + 177.0 * mx_minimap_scale + 12.0
	if inv_btn_ref: inv_btn_ref.position.y = below
	if skills_btn_ref: skills_btn_ref.position.y = below + 64.0
	for i in range(minimap_cells.size()):
		var cx := i / 12
		var cy := i % 12
		var cell := minimap_cells[i] as ColorRect
		cell.position = Vector2(20, 148) + Vector2(float(cx) * 168.0 / 18.0, float(cy) * 101.0 / 12.0) * mx_minimap_scale
		cell.size = Vector2(168.0 / 18.0 + 1.0, 101.0 / 12.0 + 1.0) * mx_minimap_scale
	if mx_minimap_scale > 1.5 and hud_layer:
		hud_layer.move_child(minimap_bg, -1)
		for cell in minimap_cells:
			hud_layer.move_child(cell, -1)
		for dot in mx_minimap_shrines:
			hud_layer.move_child(dot, -1)
		hud_layer.move_child(minimap_label, -1)
		hud_layer.move_child(minimap_boss, -1)
		hud_layer.move_child(minimap_hero_ring, -1)
		hud_layer.move_child(minimap_hero, -1)
		if minimap_tower: hud_layer.move_child(minimap_tower, -1)


func _mx_prompt() -> String:
	var pos := progression.player_pos
	for id in MX_SECRETS:
		if not (id in progression.mx_secret_loot) and pos.distance_to(MX_SECRETS[id]["pos"]) <= 80.0:
			return "شيء يلمع… تفاعل: افتح %s" % MX_SECRETS[id]["name_ar"]
	for id in MX_SHRINES:
		if pos.distance_to(MX_SHRINES[id]["pos"]) <= 80.0:
			return "تفاعل: %s — راحة وسفر" % MX_SHRINES[id]["name_ar"]
	for pos2 in mx_fishing_spots:
		if pos.distance_to(pos2) <= 90.0:
			return "تفاعل: اصطد في مصبّ النحاس"
	return ""


func _mx_sheltered(pos: Vector2) -> bool:
	for shelter in mx_shelters:
		if pos.distance_to(shelter) < 200.0:
			return true
	return false


func _fr_parent_region(r: String) -> String:
	return {"nebula": "forest", "salt": "desert", "reed": "marsh", "anvil": "heights", "canyon": "desert", "balcony": "throne", "drowned": "ruins", "waste_deep": "waste"}.get(r, r)


func _fr_region_name(r: String) -> String:
	return {"nebula": "غابة السديم", "salt": "سهول الملح والشرارة", "reed": "بحر القصب", "anvil": "جبال السندان", "canyon": "أخاديد الآبار", "balcony": "شرفة الحجاب البعيدة", "drowned": "أطلال الغرق البعيدة"}.get(r, "")


func _fr_is_night() -> bool:
	# v2.5 perpetual dusk: deep-dusk hours count as night for aggro/schedules;
	# there is no bright noon in أرض المارج any more.
	return progression.day_time < 7.0 or progression.day_time >= 18.5


func _fr_phase_ar() -> String:
	# v2.5: the Jinn world is held between day and night. The clock still
	# turns for schedules, but every phase is a shade of dusk.
	var h = progression.day_time
	if h < 5.5: return "غسق عميق"
	if h < 8.0: return "فجر رمادي"
	if h < 17.0: return "غسق"
	if h < 19.0: return "غسق الجمر"
	return "غسق عميق"


func _fr_npc_pos(tid: String, i: int) -> Vector2:
	# Living schedules: work by day, social at dusk, home at night; services never lock.
	var c: Vector2 = FR_TOWNS[tid]["pos"]
	var h = progression.day_time
	if h >= 19.0 or h < 5.5: return c + Vector2(-260 + i * 90, -120)
	if h >= 17.0: return c + Vector2(-120 + i * 80, 62 if i == 0 else 40) # _fxc_: i0 south of west stall footprint
	return c + Vector2(-180 + i * 120, 90 if i % 2 == 0 else 170)

func _fr_update_schedules() -> void:
	for key in fr_town_npc_sprites:
		var parts = String(key).split(":")
		var np = _fr_npc_pos(parts[0], int(parts[1]))
		var entry: Dictionary = fr_town_npc_sprites[key]
		# 4-orientation: face the way the schedule move travelled.
		_npc_orient(entry["spr"] as Sprite2D, np - (entry.get("pos", np) as Vector2))
		entry["pos"] = np
		(entry["spr"] as Sprite2D).position = np - Vector2(32, 96)
		(entry["label"] as Label).position = np + Vector2(-200, -145)

func _fr_rep(mercy: int, awe: int, rumor := "") -> void:
	progression.lw_mercy = clampi(progression.lw_mercy + mercy, -100, 100)
	progression.lw_awe = clampi(progression.lw_awe + awe, -100, 100)
	if rumor != "": progression.lw_rumors[rumor] = int(progression.lw_rumors.get(rumor, 0)) + 1

func _fr_rumor_ar() -> String:
	if int(progression.lw_rumors.get("robbed", 0)) > int(progression.lw_rumors.get("kind", 0)): return "الهمس يقول إنك تأخذ ما تريد... الأسعار أثقل عليك."
	if progression.lw_mercy >= 3: return "الهمس يمشي قبلك: حدّادٌ يرحم الغرباء."
	if progression.lw_awe >= 3: return "الهمس يمشي قبلك: حدّادٌ تخشاه الوحوش."
	return "الهمس لم يحسم أمرك بعد."

func _fr_price(base: int) -> int:
	var f = 1.0 - clampf(float(progression.lw_mercy) * 0.01, -0.25, 0.20)
	return maxi(1, int(round(float(base) * f)))


func _fr_reset_wardens() -> void:
	for key in FR_WARDENS:
		var def: Dictionary = FR_WARDENS[key]
		var defeated: bool = String(def["id"]) in progression.defeated_bosses
		var echo: bool = defeated and bool(progression.mx2_warden_echo_ready.get(key, false))
		var hp = int(round(float(def["hp"]) * (0.85 if echo else 1.0) * (1.0 + 0.6 * progression.rebirth_cycle)))
		if fr_wardens.has(key): # G4 visuals belong to the old fight instance
			for _g4poly in fr_wardens[key].get("g4_polys", []):
				if is_instance_valid(_g4poly): (_g4poly as Polygon2D).queue_free()
		if fr_wardens.has(key) and is_instance_valid(fr_wardens[key].get("spr")):
			(fr_wardens[key]["spr"] as Sprite2D).queue_free()
		var spr = _sprite("res://assets/sprites/%s_idle_v03.png" % def["file"], def["pos"] - Vector2(96, 192), 0.75) if ResourceLoader.exists("res://assets/sprites/%s_idle_v03.png" % def["file"]) else _sprite("res://assets/sprites/%s_idle_v01.png" % def["file"], def["pos"] - Vector2(64, 128), 3.0)
		spr.modulate = Color(0.75, 0.85, 1.0, 0.85) if echo else Color.WHITE
		spr.visible = not defeated or echo
		fr_wardens[key] = {"pos": def["pos"], "hp": hp, "max_hp": hp, "shield": int(def["shield"]),
			"alive": not defeated or echo, "echo": echo, "phase": 1, "state": "idle", "timer": 0.0,
			"cooldown": 0.0, "stagger": 0.0, "flash": 0.0, "spr": spr, "elem_status": {},
			"prev_pos": def["pos"], "face_left": false, "sig_done": {}, "sig_count": 0, "sig_timer": 1.4} # P1-7
		if not fr_weak_objects.has(key):
			fr_weak_objects[key] = []
			var offsets = [Vector2(-190, -130), Vector2(190, -130), Vector2(0, 190)]
			for off in offsets:
				var wp: Vector2 = def["pos"] + off
				var file = "btv_tile_mirage_pool_v01" if key in ["salt", "canyon"] else ("btv_prop_fishing_pool_v01" if key == "reed" else "btv_prop_blue_flame_brazier_v01")
				var wspr = _vs_prop(file, wp, 2.0)
				fr_weak_objects[key].append({"pos": wp, "lit": false, "timer": 0.0, "spr": wspr})
		else:
			for o in fr_weak_objects[key]:
				o["lit"] = false; o["timer"] = 0.0
				(o["spr"] as Sprite2D).modulate = Color.WHITE
	fr_warden_active = ""


func _fr_apply_touch_layout() -> void:
	var scale_f = clampf(float(settings.get("touch_scale", 1.0)), 0.6, 1.8)
	var opacity = clampf(float(settings.get("touch_opacity", 1.0)), 0.15, 1.0)
	var layout: Dictionary = settings.get("touch_layout", {})
	for id in touch_buttons:
		var b = touch_buttons[id] as Button
		var base: Dictionary = fr_touch_base.get(id, {"pos": b.position, "size": b.size})
		b.size = (base["size"] as Vector2) * scale_f
		b.position = base["pos"]
		if layout.has(id) and layout[id] is Array and layout[id].size() >= 2:
			b.position = Vector2(clampf(float(layout[id][0]), 0.03, 0.97) * 1600.0, clampf(float(layout[id][1]), 0.04, 0.96) * 900.0) - b.size * 0.5
		b.position = _p07_clamp_design_pos(b.position, b.size) # P0-7 real safe area, not fixed 8..1592x8..892
		b.modulate.a = opacity


func _fr_apply_graphics() -> void:
	var q = String(settings.get("quality", "high"))
	fr_chunk_radius = 900.0 if q == "low" else (1150.0 if q == "medium" else 1400.0)
	settings["fps_cap"] = _fps_cap_value()
	Engine.max_fps = int(settings["fps_cap"])
	if is_inside_tree():
		get_tree().root.content_scale_factor = clampf(float(settings.get("resolution_scale", 1.0)), 0.5, 1.5)
	if fr_hero_shadow:
		fr_hero_shadow.visible = bool(settings.get("shadows", true))
	var ts = clampf(float(settings.get("text_scale", 1.0)), 0.85, 1.3)
	if hud_layer: _r01_scale_text(hud_layer, ts) # R01 all HUD text, base captured once


func _r01_scale_text(n: Node, ts: float) -> void:
	if n is Label or n is Button or n is CheckBox:
		var c := n as Control
		if not c.has_meta("r01_base_px"):
			c.set_meta("r01_base_px", c.get_theme_font_size("font_size"))
		c.add_theme_font_size_override("font_size", int(round(float(c.get_meta("r01_base_px")) * ts)))
	for ch in n.get_children(): _r01_scale_text(ch, ts)


func _fr_refresh_spatial() -> void:
	fr_spatial_nodes.clear(); fr_spatial_props.clear()
	for n in nodes:
		var k = _mx_chunk_key(n["pos"])
		if not fr_spatial_nodes.has(k): fr_spatial_nodes[k] = []
		fr_spatial_nodes[k].append(n)
	for pr in prop_sprites:
		var k2 = _mx_chunk_key(pr["pos"])
		if not fr_spatial_props.has(k2): fr_spatial_props[k2] = []
		fr_spatial_props[k2].append(pr)


func _fr_nearby_buckets(table: Dictionary, radius_chunks: int) -> Array:
	var out: Array = []
	var c = _mx_chunk_key(progression.player_pos)
	for dx in range(-radius_chunks, radius_chunks + 1):
		for dy in range(-radius_chunks, radius_chunks + 1):
			var k = Vector2i(c.x + dx, c.y + dy)
			if table.has(k):
				out.append_array(table[k])
	return out


func _fr_refresh_active(force := false) -> void:
	fr_active_monsters.clear()
	var r2 = 1100.0 * 1100.0
	var _pp := progression.player_pos # R05
	for m in monsters:
		if _pp.distance_squared_to(m["pos"]) <= r2 or not m["alive"] or int(m.get("poison_stacks", 0)) > 0:
			fr_active_monsters.append(m)
		elif (m["poly"] as Sprite2D).visible:
			(m["poly"] as Sprite2D).visible = false
			(m["bar"] as Polygon2D).visible = false
			(m["bar_bg"] as Polygon2D).visible = false


func _fr_proc_chunk_tiles(key: Vector2i) -> void:
	if fr_proc_chunks.has(key):
		return
	var origin = WORLD.position + Vector2(float(key.x) * MX_CHUNK, float(key.y) * MX_CHUNK)
	var rect = Rect2(origin, Vector2(MX_CHUNK, MX_CHUNK))
	if not rect.intersects(WORLD) or FR_INNER.encloses(rect):
		return
	fr_proc_chunks[key] = []
	for x in range(int(origin.x), int(origin.x + MX_CHUNK), 64):
		for y in range(int(origin.y), int(origin.y + MX_CHUNK), 64):
			var pos = Vector2(x, y)
			if FR_INNER.has_point(pos + Vector2(32, 32)) or not WORLD.has_point(pos + Vector2(32, 32)):
				continue
			var reg = _fr_parent_region(_mx_region_at(pos + Vector2(32, 32)))
			var raw_path := "res://assets/sprites/" + _mx_tile_file(reg, x, y)
			var td_path := _td_tile_path(raw_path, pos)
			fr_spawn_queue.append({"key": key, "path": td_path if td_path != "" else raw_path, "pos": pos, "z": -100, "tint": _td_tint(pos)})
			_td_queue_dressing(key, raw_path, pos)


func _fr_free_proc_chunk(key: Vector2i) -> void:
	if not fr_proc_chunks.has(key):
		return
	for sp in fr_proc_chunks[key]:
		if is_instance_valid(sp):
			(sp as Sprite2D).queue_free()
	fr_proc_chunks.erase(key)
	fr_spawn_queue = fr_spawn_queue.filter(func(q): return q["key"] != key)


func _fr_chunk_manager(force := false) -> void:
	var hero_chunk = _mx_chunk_key(progression.player_pos)
	if not force and hero_chunk == fr_last_chunk:
		return
	fr_last_chunk = hero_chunk
	var radius = fr_chunk_radius + MX_CHUNK * 0.71
	var r2 = radius * radius
	var span = int(ceil(radius / MX_CHUNK)) + 1
	var desired = {}
	for dx in range(-span, span + 1):
		for dy in range(-span, span + 1):
			var key = Vector2i(hero_chunk.x + dx, hero_chunk.y + dy)
			var center = WORLD.position + Vector2((float(key.x) + 0.5) * MX_CHUNK, (float(key.y) + 0.5) * MX_CHUNK)
			if progression.player_pos.distance_squared_to(center) <= r2:
				desired[key] = true
	# Registered (inner) tiles: only nearby + currently active keys.
	var keys = {}
	for k in desired: keys[k] = true
	for k in mx_active_chunks:
		if bool(mx_active_chunks[k]): keys[k] = true
	for key in keys:
		if not mx_tiles_by_chunk.has(key):
			continue
		var want: bool = desired.has(key)
		if not force and bool(mx_active_chunks.get(key, false)) == want:
			continue
		mx_active_chunks[key] = want
		for spec in mx_tiles_by_chunk[key]:
			if want and spec["spr"] == null:
				var sp: Sprite2D = spec["template"]
				if not is_instance_valid(sp):
					sp = Sprite2D.new()
					sp.texture = _tex(spec["path"]); sp.centered = false
					sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if ("_v04" in String(spec["path"]) or "_v05" in String(spec["path"])) else CanvasItem.TEXTURE_FILTER_NEAREST
				sp.position = spec["pos"]; sp.scale = spec["scale"]; sp.z_index = int(spec["z"])
				sp.modulate = spec["modulate"]; sp.rotation = float(spec["rotation"])
				_ui_ground_add(sp); spec["spr"] = sp; spec["template"] = null
			elif not want and spec["spr"] != null:
				var sp2: Sprite2D = spec["spr"]
				spec["pos"] = sp2.position; spec["scale"] = sp2.scale
				spec["modulate"] = sp2.modulate; spec["rotation"] = sp2.rotation
				if sp2.get_parent(): sp2.get_parent().remove_child(sp2)
				sp2.queue_free(); spec["spr"] = null; spec["template"] = null
			elif not want and spec["spr"] == null and is_instance_valid(spec["template"]):
				(spec["template"] as Sprite2D).queue_free(); spec["template"] = null
	# Procedural outer ground (East + north/south bands), budgeted spawn queue.
	for key in desired:
		_fr_proc_chunk_tiles(key)
	for key in fr_proc_chunks.keys():
		if not desired.has(key):
			_fr_free_proc_chunk(key)
	# Spatial culling: hide previously visible, show nearby buckets only.
	for n in fr_visible_nodes:
		if is_instance_valid(n.get("poly")):
			(n["poly"] as Sprite2D).visible = false
	fr_visible_nodes.clear()
	for n in _fr_nearby_buckets(fr_spatial_nodes, 3):
		var vis: bool = progression.player_pos.distance_squared_to(n["pos"]) <= 1500.0 * 1500.0
		var _pv: Variant = n.get("poly")
		if _pv and is_instance_valid(_pv): (_pv as Sprite2D).visible = vis
		if vis: fr_visible_nodes.append(n)
	for pr in fr_visible_props:
		if is_instance_valid(pr.get("spr")) and not bool(pr.get("landmark", false)):
			(pr["spr"] as Sprite2D).visible = false
	fr_visible_props.clear()
	for pr in _fr_nearby_buckets(fr_spatial_props, 4):
		if bool(pr.get("landmark", false)):
			continue
		var vis2: bool = progression.player_pos.distance_squared_to(pr["pos"]) <= 1700.0 * 1700.0
		var _sv: Variant = pr.get("spr")
		if _sv and is_instance_valid(_sv): (_sv as Sprite2D).visible = vis2
		if vis2: fr_visible_props.append(pr)


func _fr_process_spawn_queue(budget := 40) -> void: # R05: was 96, chunk-cross spike spread over ~3 frames
	var n = mini(budget, fr_spawn_queue.size())
	for i in range(n):
		var q: Dictionary = fr_spawn_queue.pop_front()
		if not fr_proc_chunks.has(q["key"]):
			continue
		var sp = Sprite2D.new()
		sp.texture = _tex(q["path"]); sp.centered = false; sp.position = q["pos"]
		sp.scale = Vector2(0.5, 0.5) if ("_v04" in String(q["path"]) or "_v05" in String(q["path"])) else Vector2(2, 2); sp.z_index = int(q.get("z", -100))
		sp.modulate = q.get("tint", Color.WHITE)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if ("_v04" in String(q["path"]) or "_v05" in String(q["path"])) else CanvasItem.TEXTURE_FILTER_NEAREST
		_ui_ground_add(sp)
		fr_proc_chunks[q["key"]].append(sp)


func _fr_active_tile_count() -> int:
	var n = _mx_active_tile_count()
	for k in fr_proc_chunks:
		n += fr_proc_chunks[k].size()
	return n


func _fr_update_daynight(delta: float) -> void:
	if game_started and not paused:
		progression.day_time = fmod(progression.day_time + delta * 24.0 / 720.0, 24.0)
	var h = progression.day_time
	# v2.5 perpetual dusk: indigo/ember wash never lifts to daylight.
	# L3: curve lightened ~38% (H04 cap 0.34 was the majority state on the
	# 30s/hour clock and read dim/brown). Grey dawn 0.10, deepest dusk 0.21;
	# tint must never hide telegraphs/enemies/rings.
	var alpha = 0.16
	if h < 5.0 or h >= 20.0: alpha = 0.21
	elif h < 7.0: alpha = lerpf(0.21, 0.12, (h - 5.0) / 2.0)
	elif h < 12.0: alpha = lerpf(0.12, 0.10, (h - 7.0) / 5.0)
	elif h < 17.0: alpha = lerpf(0.10, 0.17, (h - 12.0) / 5.0)
	elif h < 20.0: alpha = lerpf(0.17, 0.21, (h - 17.0) / 3.0)
	if fr_day_overlay:
		var ember := clampf(1.0 - absf(h - 18.0) / 6.0, 0.0, 1.0)
		fr_day_overlay.color = Color(0.05 + 0.10 * ember, 0.04, 0.16 - 0.06 * ember, alpha * (0.55 if lantern_on else 1.0))
	if fr_clock_label:
		var hh = int(h); var mm := int((h - float(hh)) * 60.0)
		fr_clock_label.text = "%s %02d:%02d" % [_fr_phase_ar(), hh, mm]


func _fr_event_cooldown_left(id: String) -> int:
	var until = int(progression.ev_cooldowns.get(id, 0))
	var now = int(Time.get_unix_time_from_system())
	if until > now + int(FR_EVENT_DEFS[id]["cooldown"]):
		return int(FR_EVENT_DEFS[id]["cooldown"]) # clock rollback safe
	return maxi(0, until - now)


func _fr_spawn_event(force_id := "") -> bool:
	if not fr_event.is_empty() or not game_started:
		return false
	var ids: Array = []
	for id in FR_EVENT_DEFS:
		if force_id == "" and _fr_event_cooldown_left(id) > 0:
			continue
		ids.append(id)
	if ids.is_empty():
		return false
	var id = force_id if force_id in FR_EVENT_DEFS else String(ids[rng.randi_range(0, ids.size() - 1)])
	var ang = rng.randf() * TAU
	var pos = progression.player_pos + Vector2(cos(ang), sin(ang)) * rng.randf_range(520.0, 860.0)
	pos.x = clampf(pos.x, WORLD.position.x + 80.0, WORLD.position.x + WORLD.size.x - 80.0)
	pos.y = clampf(pos.y, WORLD.position.y + 80.0, WORLD.position.y + WORLD.size.y - 80.0)
	if pos.x < -2400.0 and not _rc_waste_allowed(pos):
		pos.x = -2300.0
	fr_event = {"id": id, "pos": pos, "timer": 240.0, "region": _mx_region_at(pos), "monsters": [], "objective": {}, "started": false}
	progression.ev_seen[id] = int(progression.ev_seen.get(id, 0)) + 1
	if fr_event_banner:
		fr_event_banner.text = "حدث قريب: %s" % FR_EVENT_DEFS[id]["name_ar"]
		fr_event_banner.visible = true
	if fr_event_marker:
		fr_event_marker.text = "حدث: %s" % FR_EVENT_DEFS[id]["name_ar"]
		fr_event_marker.visible = true
	_popup("حدث قريب: %s" % FR_EVENT_DEFS[id]["name_ar"])
	play_sfx("region_title")
	return true


func _td_hash(pos: Vector2) -> int:
	var x := int(roundf(pos.x / 64.0)); var y := int(roundf(pos.y / 64.0))
	var h := x * 374761393 + y * 668265263
	h = (h ^ (h >> 13)) * 1274126177
	return absi(h ^ (h >> 16))


func _td_tint(pos: Vector2) -> Color:
	var th := _td_hash(pos)
	var tint := 0.975 + float(th % 9) * 0.005
	return Color(tint, tint * 0.995, tint * 0.99)


func _td_biome_of(path: String) -> String:
	var f := path.get_file().replace("btv_tile_", "").replace("_v01.png", "")
	for suf in ["_a", "_b", "_c"]:
		if f.ends_with(suf):
			f = f.substr(0, f.length() - 2)
	return String(TD_BIOME_ALIAS.get(f, f))


func _td_tile_path(path: String, pos: Vector2) -> String:
	# v01 tile path -> painted v05 variant by position hash ("" = keep old art)
	if "btv_tile_detail_" in path or "btv_mx_tile_" in path:
		return ""
	var biome := _td_biome_of(path)
	var letter := "abcdefgh"[_td_hash(pos) % 8]
	var v05 := "res://assets/sprites/btv_tile_%s_%s_v05.png" % [biome, letter]
	return v05 if ResourceLoader.exists(v05) else ""


func _td_detail_pick(biome: String, th: int) -> String:
	var opts: Array = TD_DETAIL_BY_BIOME.get(biome, ["pebbles", "crack"])
	return String(opts[(th / 7) % opts.size()])


func _td_tile_dressing(path: String, pos: Vector2, th: int) -> void:
	# Detail scatter + transition blend, chunk-culled like ground tiles.
	var biome := _td_biome_of(path)
	if th % 100 < 14: # visual polish: 14% detail, less ground noise
		var jitter := Vector2(float((th / 100) % 25) - 12.0, float((th / 2500) % 25) - 12.0)
		var dp := "res://assets/sprites/btv_tile_detail_%s_v05.png" % _td_detail_pick(biome, th)
		var dsp := Sprite2D.new()
		dsp.texture = _tex(dp); dsp.centered = false
		dsp.scale = Vector2(0.5, 0.5); dsp.position = pos + jitter; dsp.z_index = -88
		dsp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		dsp.modulate.a = 0.30 + float(th % 20) * 0.01
		_mx_register_tile(dp, dsp)
		td_detail_count += 1
	# Soft transition: neighbour region biome differs -> alpha blend half-tile over
	var center := pos + Vector2(32, 32)
	var cur_biome := _td_biome_of(_mx_tile_file(_fr_parent_region(_mx_region_at(center)), int(pos.x), int(pos.y)))
	if biome != cur_biome:
		return # hand-placed tile (hub ash etc.): no region blend over it
	for dir in [Vector2.RIGHT, Vector2.DOWN]:
		var nreg := _fr_parent_region(_mx_region_at(center + dir * 64.0))
		var nfile := _mx_tile_file(nreg, int(pos.x + dir.x * 64.0), int(pos.y + dir.y * 64.0))
		var nbiome := _td_biome_of(nfile)
		if nbiome != biome and TD_DETAIL_BY_BIOME.has(nbiome):
			var npath := _td_tile_path("res://assets/sprites/" + nfile, pos + dir * 64.0)
			if npath != "":
				var tsp := Sprite2D.new()
				tsp.texture = _tex(npath); tsp.centered = false
				tsp.scale = Vector2(0.5, 0.5); tsp.position = pos + dir * 32.0; tsp.z_index = -96
				tsp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				tsp.modulate.a = 0.5 # stronger biome crossfade, softer seams
				_mx_register_tile(npath, tsp)
				td_transition_count += 1


func _td_queue_dressing(key: Vector2i, raw_path: String, pos: Vector2) -> void:
	# Procedural outer ground dressing via the budgeted spawn queue.
	var th := _td_hash(pos)
	if th % 100 >= 14:
		return
	var biome := _td_biome_of(raw_path)
	var jitter := Vector2(float((th / 100) % 25) - 12.0, float((th / 2500) % 25) - 12.0)
	fr_spawn_queue.append({"key": key,
		"path": "res://assets/sprites/btv_tile_detail_%s_v05.png" % _td_detail_pick(biome, th),
		"pos": pos + jitter, "z": -88, "tint": Color(1, 1, 1, 0.30 + float(th % 20) * 0.01)})
	td_detail_count += 1


# --- world drops ---
func _td_item_rarity(item: String) -> String:
	if item in ["crown_void", "item_seal_nail"] or item.begins_with("wpn_staff_"):
		return "legendary"
	if WEAPONS.has(item) or item.begins_with("armor_") or item.begins_with("helm_"):
		return "epic"
	if item.begins_with("gem_") or "heart" in item or item in ["item_archive_key", "item_tower_key", "mat_mud_pearl", "mat_storm_ore", "mat_void_iron", "chain_cold"]:
		return "rare"
	if item.begins_with("tome_") or item.begins_with("mat_") or item.begins_with("fish_"):
		return "uncommon"
	return "common"


func _td_item_name(item: String) -> String:
	if WEAPONS.has(item):
		return String(WEAPONS[item]["name_ar"])
	return String(_item_name(item))


func _td_collect(drop: Dictionary) -> void:
	progression.add_item(String(drop["item"]), int(drop["count"]))
	_floater("+%d %s" % [int(drop["count"]), _td_item_name(String(drop["item"]))],
		progression.player_pos, TD_RARITY[String(drop["rarity"])]["color"])
	play_sfx("pickup")
	if is_instance_valid(drop["root"]):
		(drop["root"] as Node).queue_free()
	td_drops.erase(drop)


func _td_flush_drops(min_age := 0.0) -> void:
	for drop in td_drops.duplicate():
		if float(drop["age"]) >= min_age:
			progression.add_item(String(drop["item"]), int(drop["count"]))
			if is_instance_valid(drop["root"]):
				(drop["root"] as Node).queue_free()
			td_drops.erase(drop)


func _td_clear_drops() -> void:
	for drop in td_drops:
		if is_instance_valid(drop["root"]):
			(drop["root"] as Node).queue_free()
	td_drops.clear()


func _td_physics(delta: float) -> void:
	td_time += delta
	for drop in td_drops.duplicate():
		drop["age"] = float(drop["age"]) + delta
		var root := drop["root"] as Node2D
		if not is_instance_valid(root):
			td_drops.erase(drop); continue
		var dist: float = progression.player_pos.distance_to(drop["pos"])
		if float(drop["age"]) > 0.5 and dist < 120.0:
			# magnet: accelerate toward hero, collect on contact
			var to_hero: Vector2 = (progression.player_pos + Vector2(0, -30) - drop["pos"])
			drop["vel"] = (drop["vel"] as Vector2).lerp(to_hero.normalized() * 520.0, clampf(delta * 6.0, 0.0, 1.0))
			drop["pos"] = (drop["pos"] as Vector2) + (drop["vel"] as Vector2) * delta
			if dist < 36.0:
				_td_collect(drop); continue
		else:
			drop["vel"] = Vector2.ZERO
		root.position = drop["pos"] + Vector2(0, sin(td_time * 3.0 + float(drop["base_y"])) * 3.0)
		root.z_index = _depth_z((drop["pos"] as Vector2).y) + 5
		# common drops blink out after 3 min; rare+ never despawn
		if String(drop["rarity"]) in ["common", "uncommon"] and float(drop["age"]) > 180.0:
			root.queue_free(); td_drops.erase(drop)
		elif float(drop["age"]) > 165.0 and String(drop["rarity"]) in ["common", "uncommon"]:
			root.modulate.a = 0.45 + 0.55 * absf(sin(td_time * 6.0))


func _ui_ground_add(sp: Sprite2D) -> void:
	if ui_ground_layer and is_instance_valid(ui_ground_layer):
		ui_ground_layer.add_child(sp)
	else:
		add_child(sp)


func _vf2_prop(path: String, base: Vector2, sc: float) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = _tex(path)
	if "btv_npc_" in path and "_idle" in path:
		_npc_orient(sp, Vector2.ZERO) # guards face down until patrol moves them
	sp.centered = false
	sp.scale = Vector2(sc, sc)
	var sz := sp.texture.get_size() * sc
	sp.position = base - Vector2(sz.x * 0.5, sz.y)
	sp.z_index = _depth_z(base.y)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(sp)
	var sh := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(20):
		var a := TAU * float(i) / 20.0
		pts.append(Vector2(cos(a) * sz.x * 0.42, sin(a) * 10.0))
	sh.polygon = pts
	sh.color = Color(0, 0, 0, 1)
	sh.modulate = Color(0, 0, 0, 0.35)
	sh.position = base + Vector2(0, 2)
	sh.z_index = sp.z_index - 1
	add_child(sh)
	vf2_clutter += 1
	return sp


func _vf2_tick() -> void:
	# warm pools flicker gently (cheap, few sprites)
	var t := Time.get_ticks_msec() / 1000.0
	for i in range(vf2_light_pools.size()):
		var lp := vf2_light_pools[i] as Sprite2D
		if lp:
			lp.modulate.a = 0.15 + 0.03 * sin(t * 2.1 + float(i) * 1.7)
	if vf2_done:
		return
	vf2_done = true
	# 1. muted weathered stalls everywhere (bright stripes -> ash/leather)
	var stack: Array = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
			if c is Sprite2D:
				var sp := c as Sprite2D
				if sp.texture and "btv_prop_merchant_stall_v04" in sp.texture.resource_path:
					sp.texture = _tex("res://assets/sprites/btv_prop_merchant_stall_v05.png")
					vf2_stalls_muted += 1
	# 2. mottled ground wash over hub checker (z above tiles, below entities)
	for gx in range(-1, 5): # wash fades east into scorched ground, no hard seam
		for gy in range(-1, 3):
			var w := Sprite2D.new()
			w.texture = _tex("res://assets/sprites/btv_tile_hub_wash_v05.png")
			w.centered = false
			w.position = Vector2(gx * 384, gy * 384)
			w.scale = Vector2(0.75, 0.75)
			w.z_index = -84
			w.modulate = Color(1.0, 1.0, 1.0, [0.90, 0.90, 0.90, 0.82, 0.55, 0.25][gx + 1]) # courtyard paving, east fade
			w.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			_ui_ground_add(w)
			vf2_wash += 1
	# 3. timber houses framing north edge (walk behind via depth z)
	for spec in [["a", Vector2(120, 300)], ["b", Vector2(400, 292)], ["a", Vector2(680, 300)]]:
		_vf2_prop("res://assets/sprites/btv_prop_hub_house_%s_v05.png" % spec[0], spec[1], 0.80)
		vf2_houses += 1
	# 4. clutter: barrels/crates/fences/well/lanterns (VF2 village density)
	_vf2_prop("res://assets/sprites/btv_prop_well_v05.png", Vector2(268, 196), 0.72)
	_vf2_prop("res://assets/sprites/btv_prop_barrels_v05.png", qatir_pos + Vector2(-150, 66), 0.62)
	_vf2_prop("res://assets/sprites/btv_prop_crates_v05.png", bank_pos + Vector2(86, 30), 0.62)
	_vf2_prop("res://assets/sprites/btv_prop_barrels_v05.png", shuaa_pos + Vector2(150, 44), 0.58)
	_vf2_prop("res://assets/sprites/btv_prop_crates_v05.png", Vector2(150, 700), 0.66)
	_vf2_prop("res://assets/sprites/btv_prop_barrels_v05.png", Vector2(660, 700), 0.6)
	for fx in [90.0, 218.0, 560.0, 688.0]:
		_vf2_prop("res://assets/sprites/btv_prop_fence_v05.png", Vector2(fx, 884), 0.88)
	for lp_pos in [flame_pos + Vector2(-96, 30), board_pos + Vector2(64, 36), bank_pos + Vector2(-84, 42), Vector2(400, 660)]:
		_vf2_prop("res://assets/sprites/btv_prop_lantern_post_v05.png", lp_pos, 0.5)
	# 5. warm light pools: forge/flame/market vs cool ambient wash
	for spec in [[flame_pos, 2.6], [qatir_pos + Vector2(-80, 30), 2.2], [Vector2(400, 780), 3.4], [shuaa_pos + Vector2(70, 10), 2.0], [bank_pos, 1.7]]:
		var lp := Sprite2D.new()
		lp.texture = _tex("res://assets/sprites/btv_fx_light_pool_v05.png")
		lp.position = spec[0]
		lp.scale = Vector2(spec[1], spec[1] * 0.72)
		lp.z_index = -83
		lp.modulate = Color(1, 1, 1, 0.22)
		lp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_ui_ground_add(lp)
		vf2_light_pools.append(lp)


func _vf3_pool(pos: Vector2, sc: float) -> void:
	var lp := Sprite2D.new()
	lp.texture = _tex("res://assets/sprites/btv_fx_light_pool_v05.png")
	lp.position = pos
	lp.scale = Vector2(sc, sc * 0.72)
	lp.z_index = -83
	lp.modulate = Color(1, 1, 1, 0.30)
	lp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_ui_ground_add(lp)
	vf2_light_pools.append(lp)


func _vf3_path(a: Vector2, b: Vector2, width := 0.85) -> void:
	var sp := Sprite2D.new()
	sp.texture = _tex("res://assets/sprites/btv_fx_worn_path_v05.png")
	sp.position = (a + b) * 0.5
	sp.rotation = (b - a).angle()
	sp.scale = Vector2(a.distance_to(b) / 512.0, width)
	sp.z_index = -82
	sp.modulate = Color(1.06, 1.02, 0.96, 0.80)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_ui_ground_add(sp)
	vf3_paths += 1


func _vf3_tick() -> void:
	# region fog drifts around hero; density/color by region (cheap, 6 puffs)
	if vf3_done and not vf3_fog.is_empty():
		var reg := _mx_region_at(progression.player_pos)
		var target := 0.07
		var tint := Color(0.82, 0.88, 0.95)
		match reg:
			"forest", "nebula": target = 0.14; tint = Color(0.70, 0.85, 0.78)
			"marsh", "reed", "drowned": target = 0.15; tint = Color(0.72, 0.88, 0.84)
			"ruins", "throne", "balcony": target = 0.12; tint = Color(0.78, 0.82, 0.95)
			"waste": target = 0.10; tint = Color(0.80, 0.78, 0.80)
			"desert", "canyon", "salt": target = 0.05; tint = Color(0.95, 0.85, 0.70)
			"heights", "anvil": target = 0.11; tint = Color(0.85, 0.90, 1.0)
			"hub", "valley": target = 0.05
		vf3_fog_alpha = lerpf(vf3_fog_alpha, target, 0.02)
		var t := Time.get_ticks_msec() / 1000.0
		for i in range(vf3_fog.size()):
			var f := vf3_fog[i] as Sprite2D
			if not f:
				continue
			var off: Vector2 = f.get_meta("off")
			off.x += 0.35 + float(i) * 0.05
			if off.x > 950.0:
				off.x = -950.0
			f.set_meta("off", off)
			f.position = progression.player_pos + off + Vector2(0, sin(t * 0.4 + float(i) * 2.1) * 14.0)
			f.modulate = Color(tint.r, tint.g, tint.b, vf3_fog_alpha)
		return
	if vf3_done:
		return
	vf3_done = true
	# 1. worn lighter paths: spawn->flame->forge/stalls/board/bank/east
	_vf3_path(Vector2(400, 860), flame_pos)
	_vf3_path(flame_pos, qatir_pos + Vector2(60, 40))
	_vf3_path(flame_pos, Vector2(400, 760), 0.8)
	_vf3_path(flame_pos, board_pos + Vector2(-30, 50))
	_vf3_path(flame_pos, bank_pos + Vector2(20, 60))
	_vf3_path(flame_pos, shuaa_pos + Vector2(-40, 30))
	_vf3_path(Vector2(400, 760), Vector2(400, 940), 0.7)
	_vf3_path(flame_pos, Vector2(820, 460), 0.7)
	# 2. ash shrine landmark anchoring hub north of the flame
	_vf2_prop("res://assets/sprites/btv_prop_ash_shrine_v05.png", Vector2(400, 348), 0.95)
	_vf3_pool(Vector2(400, 342), 2.0)
	# 3. braziers + warm pools at every shrine (region landmarks read at night)
	var shrines := _mx_all_shrines()
	for id in shrines:
		var p: Vector2 = shrines[id]["pos"]
		_vf2_prop("res://assets/sprites/btv_prop_brazier_v05.png", p + Vector2(-104, 44), 0.55)
		_vf2_prop("res://assets/sprites/btv_prop_brazier_v05.png", p + Vector2(104, 44), 0.55)
		_vf3_pool(p + Vector2(0, 36), 1.9)
		vf3_braziers += 2
	# 4. stone-bronze panel texture (nine-patch) on main panels
	var sb := StyleBoxTexture.new()
	sb.texture = _tex("res://assets/sprites/btv_ui_panel_stone_bronze_v05.png")
	sb.set_texture_margin_all(26)
	sb.set_content_margin_all(20)
	sb.modulate_color = Color(1, 1, 1, 0.98)
	for pn in [service_panel, pause_panel, dialogue_box, memory_card, exit_confirm_panel]:
		if pn and is_instance_valid(pn):
			pn.add_theme_stylebox_override("panel", sb)
			vf3_panels += 1
	# 5. fog puffs (world-space, above ground/entities, below HUD layer)
	for i in range(6):
		var f := Sprite2D.new()
		f.texture = _tex("res://assets/sprites/btv_fx_fog_puff_v05.png")
		f.scale = Vector2(2.6 + float(i % 3) * 0.7, 1.5 + float(i % 2) * 0.5)
		f.z_index = 3950
		f.modulate = Color(0.82, 0.88, 0.95, 0.0)
		f.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		f.set_meta("off", Vector2(-800.0 + float(i) * 320.0, -260.0 + float(i % 3) * 240.0))
		add_child(f)
		vf3_fog.append(f)


func _vfq_shadow(key: String, pos: Vector2, rx: float, z: int) -> void:
	var sh_v: Variant = vfq_shadows.get(key)
	var sh: Polygon2D = sh_v if sh_v and is_instance_valid(sh_v) else null
	if sh == null:
		sh = Polygon2D.new()
		var pts := PackedVector2Array()
		for i in range(20):
			var a := TAU * float(i) / 20.0
			pts.append(Vector2(cos(a) * rx, sin(a) * rx * 0.32))
		sh.polygon = pts
		sh.color = Color(0, 0, 0, 0.38) # P3-4: final depth directly, no per-frame recolor loop
		add_child(sh)
		vfq_shadows[key] = sh
	sh.position = pos + Vector2(0, 4)
	sh.z_index = z


func _vfq_scatter_veg() -> void:
	# dense vegetation/rocks/moss (VF lesson), deterministic hash scatter,
	# hub + valley + town rings; ground layer z, bushes/rocks y-sorted.
	var kinds := ["grass_a", "grass_b", "flowers", "grass_a", "moss", "grass_b", "flowers", "rock", "bush", "moss"]
	var areas := [Rect2(-500, -300, 2900, 1500), Rect2(5600, -4200, 1600, 1400), Rect2(5600, -300, 1600, 1400),
		Rect2(5600, 3000, 1600, 1400), Rect2(-1400, -4400, 1800, 1400), Rect2(-600, 3200, 1800, 1400),
		Rect2(-6800, -4400, 1600, 1400), Rect2(-6800, 3200, 1600, 1400)]
	for area in areas:
		var gx := int(area.position.x)
		while gx < int(area.position.x + area.size.x):
			var gy := int(area.position.y)
			while gy < int(area.position.y + area.size.y):
				var h: int = abs((gx * 73856093) ^ (gy * 19349663)) % 100
				if h < 42: # ~42% of 110px cells dressed
					var kind: String = kinds[h % kinds.size()]
					var pos := Vector2(gx + float(h * 37 % 70), gy + float(h * 53 % 70))
					var sp := Sprite2D.new()
					sp.texture = _tex("res://assets/sprites/btv_prop_veg_%s_v05.png" % kind)
					sp.centered = false
					var sc := 0.34 + float(h % 5) * 0.05
					sp.scale = Vector2(sc, sc)
					sp.position = pos - Vector2(64, 118) * sc
					sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
					if kind == "moss":
						sp.z_index = -86 # soft ground patch, breaks tile grid
						sp.modulate.a = 0.55
					elif kind == "bush" or kind == "rock":
						sp.z_index = _depth_z(pos.y)
						_vfq_shadow("veg_%d_%d" % [gx, gy], pos, 30.0 * sc / 0.34, sp.z_index - 1)
					else:
						sp.z_index = -72 # grass/flowers above tiles, below feet
					add_child(sp)
					vfq_veg += 1
				gy += 110
			gx += 110


func _vfq_tick() -> void:
	if not vfq_done:
		vfq_done = true
		_vfq_scatter_veg()
	# hero: complete body at world scale, feet anchored, grounded shadow.
	# Painted frame (128x192) has a baked oval base under the boots
	# (sole ~y176, base bottom y192): anchoring frame bottom exactly at
	# player_pos left boots ~10px above the detached shadow = floating.
	# Crop the baked platform base (region to y178, boot sole) so the
	# hero stands on the ground itself; contact shadow below provides
	# grounding, Y-sorted by feet at player_pos.
	if hero and is_instance_valid(hero):
		hero.scale = Vector2(VFQ_CHAR_SCALE, VFQ_CHAR_SCALE)
		hero.region_enabled = true
		hero.region_rect = Rect2(0, 0, 128, 178)
		hero.position = progression.player_pos - Vector2(64, 178) * VFQ_CHAR_SCALE
		hero.z_index = _depth_z(progression.player_pos.y)
	if fr_hero_shadow:
		fr_hero_shadow.position = progression.player_pos + Vector2(0, 2)
		fr_hero_shadow.scale = Vector2(1.05, 0.85)
		fr_hero_shadow.color = Color(0, 0, 0, 0.28)
		fr_hero_shadow.z_index = _depth_z(progression.player_pos.y) - 1
	# NPCs (hub + services): same scale/feet/shadow, y-sort by feet
	# P3-4: cache NPC entries (was full prop scan + string checks every frame)
	# and distance-cull shadow/position sync beyond view range.
	if vfq_npc_cache_size != prop_sprites.size():
		vfq_npc_cache_size = prop_sprites.size()
		vfq_npc_cache.clear()
		for i in range(prop_sprites.size()):
			var e0: Dictionary = prop_sprites[i]
			var sv0: Variant = e0["spr"]
			var sp0 := sv0 as Sprite2D if sv0 and is_instance_valid(sv0) else null
			if sp0 and sp0.texture and "btv_npc_" in sp0.texture.resource_path and not sp0.texture.resource_path.ends_with("_v05.png"):
				vfq_npc_cache.append([i, e0])
	for pair in vfq_npc_cache:
		var entry: Dictionary = pair[1]
		if (entry["pos"] as Vector2).distance_squared_to(progression.player_pos) > 1800.0 * 1800.0:
			continue
		var spr_v: Variant = entry["spr"]
		var spr := spr_v as Sprite2D if spr_v and is_instance_valid(spr_v) else null
		if spr:
			spr.scale = Vector2(VFQ_CHAR_SCALE, VFQ_CHAR_SCALE)
			spr.position = entry["pos"] - Vector2(64, 192) * VFQ_CHAR_SCALE
			spr.z_index = _depth_z(entry["pos"].y)
			_vfq_shadow("npc_%d" % int(pair[0]), entry["pos"], 30.0, spr.z_index - 1)
	for key in fr_town_npc_sprites:
		var tspr_v: Variant = fr_town_npc_sprites[key]["spr"]
		var tspr := tspr_v as Sprite2D if tspr_v and is_instance_valid(tspr_v) else null
		if tspr and tspr.position.distance_squared_to(progression.player_pos) <= 2000.0 * 2000.0: # P3-4 cull
			var parts := String(key).split(":")
			var np := _fr_npc_pos(parts[0], int(parts[1]))
			tspr.scale = Vector2(VFQ_CHAR_SCALE, VFQ_CHAR_SCALE)
			tspr.position = np - Vector2(64, 192) * VFQ_CHAR_SCALE
			tspr.z_index = _depth_z(np.y)
			_vfq_shadow("town_" + String(key), np, 30.0, tspr.z_index - 1)
	# mobs: top-down scale + contact shadow (feet anchored in _sync_monster)
	# R05: active set (1100px, refreshed 4Hz) instead of all 401 monsters;
	# beyond that sprites are culled/hidden anyway. Fallback before first refresh.
	var _vfq_mobs: Array = fr_active_monsters if not fr_active_monsters.is_empty() else monsters
	for m in _vfq_mobs:
		if (m["pos"] as Vector2).distance_squared_to(progression.player_pos) > 1800.0 * 1800.0:
			continue # P3-4: off-view mob shadow/scale sync resumes on approach
		var mspr_v: Variant = m["poly"]
		var mspr := mspr_v as Sprite2D if mspr_v and is_instance_valid(mspr_v) else null
		if mspr:
			mspr.scale = Vector2(VFQ_CHAR_SCALE, VFQ_CHAR_SCALE)
			if mspr.texture:
				mspr.position = m["pos"] - Vector2(mspr.texture.get_width() * VFQ_CHAR_SCALE * 0.5, mspr.texture.get_height() * VFQ_CHAR_SCALE)
			var _mon_key := "mon_%d" % (m["poly"] as Node).get_instance_id()
			if m["alive"]:
				_vfq_shadow(_mon_key, m["pos"], 28.0, _depth_z(m["pos"].y) - 1)
			elif vfq_shadows.has(_mon_key):
				var _shv: Variant = vfq_shadows[_mon_key]
				if _shv and is_instance_valid(_shv): (_shv as Polygon2D).visible = false


func _vr_tick() -> void:
	if vr_done:
		return
	vr_done = true
	# widened hub<->valley terrain crossfade (grey strip root: hard biome
	# boundary at x=800 + ash/scorched luminance gap, now asset-converged)
	for bx in range(640, 1024, 64):
		var a := 0.48 - absf(float(bx) - 800.0) / 560.0
		for y in range(-64, 1024, 64):
			var w := Sprite2D.new()
			w.texture = _tex("res://assets/sprites/btv_tile_hub_wash_v05.png")
			w.centered = false
			w.position = Vector2(bx, y)
			w.scale = Vector2(0.25, 0.25)
			w.z_index = -85
			w.modulate = Color(0.98, 0.94, 0.88, clampf(a, 0.10, 0.48))
			w.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			_ui_ground_add(w)
			vr_seam += 1
	# unified environment grade/filtering; quiet path tiles + veg stickers
	var stack: Array = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
			if c is Sprite2D:
				var sp := c as Sprite2D
				if not sp.texture:
					continue
				var rp := sp.texture.resource_path
				sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				if "btv_mx_tile_path" in rp:
					sp.modulate.a = minf(sp.modulate.a, 0.62) # path integrated, not ribbon
				elif "decal_ember" in rp:
					sp.modulate = Color(0.72, 0.62, 0.55, 0.42) # burn decal integrated
				elif "btv_prop_veg_bush" in rp or "btv_prop_veg_rock" in rp:
					sp.modulate = Color(0.92, 0.94, 0.90, 0.96)
					vr_props += 1
				elif "btv_prop_veg_" in rp:
					sp.modulate.a = minf(sp.modulate.a, 0.88)
				elif "stall" in rp or "barrel" in rp or "crate" in rp or "fence" in rp:
					sp.modulate = sp.modulate.lerp(Color(0.96, 0.93, 0.89), 0.35)
					vr_props += 1
	# softer, attached contact shadows (was dark detached ovals)
	for key in vfq_shadows:
		var sh := vfq_shadows[key] as Polygon2D
		if sh and is_instance_valid(sh):
			sh.color = Color(0, 0, 0, 0.24)
	if fr_hero_shadow:
		fr_hero_shadow.color = Color(0, 0, 0, 0.32)
	if hero and is_instance_valid(hero):
		hero.modulate = Color(1.12, 1.08, 1.0) # hero reads vs ground, design kept
	# HUD: slimmer equipment/status card, zero text overlap, minimap quiet
	if ctl_hud_backing:
		ctl_hud_backing.position = Vector2(964, 12)
		ctl_hud_backing.size = Vector2(608, 126)
		ctl_hud_backing.modulate.a = 0.88
	if ctl_hero_portrait:
		ctl_hero_portrait.position = Vector2(1500, 20)
		ctl_hero_portrait.size = Vector2(64, 64)
	if pol2_status_vbox:
		pol2_status_vbox.position = Vector2(1014, 74) # below meter bar, no overlap
		pol2_status_vbox.add_theme_constant_override("separation", 6)
	if hud_inv:
		hud_inv.custom_minimum_size = Vector2(446, 42)
	if hud_meter_text:
		hud_meter_text.custom_minimum_size = Vector2.ZERO
		hud_meter_text.position = Vector2(1034, 54)
		hud_meter_text.size = Vector2(424, 13)
		hud_meter_text.add_theme_font_size_override("font_size", 10)
	if hud_weapon_icon:
		hud_weapon_icon.position = Vector2(972, 72)
		hud_weapon_icon.size = Vector2(44, 44)
	for cell in minimap_cells:
		(cell as ColorRect).modulate.a = 0.88


func _fxc_house_rect(base: Vector2) -> Rect2:
	# 256px house at 0.80 = 205 wide; footprint inset from eaves,
	# front-wall strip only (base-44..base-2): roof overlap north
	# of the strip is walk-behind, y-sorted by _depth_z(base.y).
	return Rect2(base.x - 88.0, base.y - 44.0, 176.0, 42.0)


func _fxc_doorstep(base: Vector2) -> void:
	# stone slab + warm threshold at the closed front door (ground z,
	# above wash/paths, below feet) so the entry reads at a glance.
	var slab := Polygon2D.new()
	slab.polygon = PackedVector2Array([Vector2(-34, 0), Vector2(34, 0), Vector2(42, 18), Vector2(-42, 18)])
	slab.position = base + Vector2(0, 1)
	slab.color = Color(0.42, 0.38, 0.34, 0.9)
	slab.z_index = -81
	add_child(slab)
	var thr := Polygon2D.new()
	thr.polygon = PackedVector2Array([Vector2(-26, 0), Vector2(26, 0), Vector2(26, 5), Vector2(-26, 5)])
	thr.position = base + Vector2(0, -3)
	thr.color = Color(0.85, 0.62, 0.30, 0.85)
	thr.z_index = -80
	add_child(thr)
	fxc_doorsteps += 1


func _fxc_ensure() -> void:
	if fxc_done or prop_sprites.is_empty():
		return
	fxc_done = true
	# hub houses (visuals from _vf2_tick) + doorsteps
	for base in FXC_HUB_HOUSES:
		fxc_rects.append(_fxc_house_rect(base))
		_fxc_doorstep(base)
		fxc_houses += 1
	# towns: two timber houses framing the north edge like the hub,
	# wide centre gap keeps shrine/path/NPC schedules unobstructed
	var ti := 0
	for tid in FR_TOWNS:
		var c: Vector2 = FR_TOWNS[tid]["pos"]
		for side in [-320.0, 320.0]:
			var base := c + Vector2(side, -200.0)
			_vf2_prop("res://assets/sprites/btv_prop_hub_house_%s_v05.png" % ("a" if (ti % 2 == 0) == (side < 0.0) else "b"), base, 0.80)
			fxc_rects.append(_fxc_house_rect(base))
			_fxc_doorstep(base)
			fxc_houses += 1
		ti += 1
	# every merchant stall already placed (hub ring/Shuaa/stable/towns):
	# visual 128x96 at entry pos + (-32,-48); counter footprint inset
	for pr in prop_sprites:
		var spr_v: Variant = pr.get("spr")
		if spr_v and is_instance_valid(spr_v):
			var spr := spr_v as Sprite2D
			if spr.texture and "merchant_stall" in spr.texture.resource_path:
				var p: Vector2 = pr["pos"]
				fxc_rects.append(Rect2(p.x - 10.0, p.y + 8.0, 84.0, 36.0)) # awning overhang passable; dusk NPC spot west of town stall stays clear
				fxc_stalls += 1
	# hub props: ash shrine (merges with centre house, no squeeze gap),
	# well, forge, barrels, crates, south fences (centre gate stays open)
	fxc_rects.append(Rect2(348, 292, 104, 54)) # ash shrine base (400,348)
	fxc_rects.append(Rect2(234, 164, 68, 30)) # well (268,196)
	fxc_rects.append(Rect2(124, 492, 72, 36)) # forge qatir+(-80,20)
	for bp in [Vector2(90, 566), Vector2(710, 664), Vector2(660, 700)]:
		fxc_rects.append(Rect2(bp.x - 30.0, bp.y - 26.0, 60.0, 26.0)) # barrels
	for cp in [Vector2(556, 550), Vector2(150, 700)]:
		fxc_rects.append(Rect2(cp.x - 30.0, cp.y - 26.0, 60.0, 26.0)) # crates
	for fx in [90.0, 218.0, 560.0, 688.0]:
		fxc_rects.append(Rect2(fx - 52.0, 862, 104, 20)) # fences y884
	# nothing harvestable / spawnable may sit inside a footprint:
	# nudge scatter nodes and mob spawns just south of the rect
	for n in nodes:
		for r in fxc_rects:
			if (r as Rect2).grow(6.0).has_point(n["pos"]):
				var dy: float = (r as Rect2).position.y + (r as Rect2).size.y + 34.0 - (n["pos"] as Vector2).y
				n["pos"] = (n["pos"] as Vector2) + Vector2(0, dy)
				(n["poly"] as Sprite2D).position += Vector2(0, dy)
				break
	for m in monsters:
		for r in fxc_rects:
			if (r as Rect2).grow(10.0).has_point(m["spawn"]):
				var dy2: float = (r as Rect2).position.y + (r as Rect2).size.y + 40.0 - (m["spawn"] as Vector2).y
				m["spawn"] = (m["spawn"] as Vector2) + Vector2(0, dy2)
				m["pos"] = (m["pos"] as Vector2) + Vector2(0, dy2)
				break


func _fxc_blocked(pos: Vector2, radius: float) -> bool:
	_fxc_ensure()
	for r in fxc_rects:
		if (r as Rect2).grow(radius).has_point(pos):
			return true
	return false


func _fxc_resolve(pos: Vector2, radius: float) -> Vector2:
	# push feet point out of every footprint to the nearest edge of
	# the radius-grown rect; two passes settle corners/merged rects.
	_fxc_ensure()
	var p := pos
	for _pass in range(2):
		for r_v in fxc_rects:
			var r: Rect2 = (r_v as Rect2).grow(radius)
			if not r.has_point(p):
				continue
			var dl := p.x - r.position.x
			var dr := r.position.x + r.size.x - p.x
			var dt := p.y - r.position.y
			var db := r.position.y + r.size.y - p.y
			var m := minf(minf(dl, dr), minf(dt, db))
			if m == dl:
				p.x = r.position.x
			elif m == dr:
				p.x = r.position.x + r.size.x
			elif m == dt:
				p.y = r.position.y
			else:
				p.y = r.position.y + r.size.y
	return p


func _fxc_tick() -> void:
	_fxc_ensure()


func _hubfix_icon(btn_id: String, isz: float, bright: float) -> TextureRect:
	if not touch_buttons.has(btn_id):
		return null
	var b := touch_buttons[btn_id] as Button
	if not is_instance_valid(b) or not b.has_meta("ctl_icon"):
		return null
	var ic := b.get_meta("ctl_icon") as TextureRect
	ic.offset_left = -isz * 0.5; ic.offset_right = isz * 0.5
	ic.offset_top = -isz * 0.68; ic.offset_bottom = isz * 0.32
	ic.modulate = Color(bright, bright, bright, 1.0)
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return ic


func _hubfix_once() -> void:
	hubfix_done = true
	# attack: warm backing disc behind the sword so هجوم reads at a glance
	if touch_buttons.has("attack"):
		var ab := touch_buttons["attack"] as Button
		var disc := Panel.new()
		disc.name = "HubfixAttackDisc"
		disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		disc.set_anchors_preset(Control.PRESET_CENTER)
		disc.offset_left = -42; disc.offset_right = 42
		disc.offset_top = -56; disc.offset_bottom = 28
		disc.add_theme_stylebox_override("panel", _ctl_style(42, Color(0.30, 0.16, 0.07, 0.55), Color(0.95, 0.71, 0.27, 0.35), 1))
		ab.add_child(disc)
		ab.move_child(disc, 2) # above rings, below icon + label
	# bonus label: dark backing pill (label repositioned by _mo_tick)
	if hud_layer and idea_bonus_label:
		hubfix_bonus_pill = Panel.new()
		hubfix_bonus_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hubfix_bonus_pill.position = Vector2(592, 7)
		hubfix_bonus_pill.size = Vector2(416, 36)
		hubfix_bonus_pill.add_theme_stylebox_override("panel", _ctl_style(18, Color(0.03, 0.04, 0.06, 0.78), Color(0.77, 0.50, 0.26, 0.65), 1))
		hud_layer.add_child(hubfix_bonus_pill)
		hud_layer.move_child(hubfix_bonus_pill, idea_bonus_label.get_index())
	# stalls: tone down + vary (two existing roof textures, muted palette,
	# flip/scale variation) — no more repeated bright white stripes
	var stall_tex := ["res://assets/sprites/btv_prop_merchant_stall_v05.png",
		"res://assets/sprites/btv_prop_merchant_stall_v04.png",
		"res://assets/sprites/btv_prop_merchant_stall_v05.png",
		"res://assets/sprites/btv_prop_merchant_stall_v04.png"]
	var stall_tint := [Color(1.0, 0.98, 0.95), Color(0.90, 0.92, 1.0),
		Color(1.0, 0.94, 0.86), Color(0.92, 1.0, 0.96)]
	var stack: Array = [self]
	var stall_i := 0
	var shadow_specs: Array = []
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
			if not (c is Sprite2D):
				continue
			var sp := c as Sprite2D
			if not sp.texture:
				continue
			var rp := sp.texture.resource_path
			if "merchant_stall" in rp:
				var old_h := float(sp.texture.get_height()) * absf(sp.scale.y)
				sp.texture = _tex(stall_tex[stall_i % 4])
				var tint: Color = stall_tint[stall_i % 4]
				sp.modulate = Color(tint.r, tint.g, tint.b, sp.modulate.a)
				sp.flip_h = stall_i % 2 == 1
				var base_sc: float = float(sp.get_meta("hubfix_base_scale", absf(sp.scale.x)))
				sp.set_meta("hubfix_base_scale", base_sc)
				var ns := base_sc * (0.94 + float(stall_i % 3) * 0.045)
				sp.scale = Vector2(ns, ns)
				sp.position.y += old_h - float(sp.texture.get_height()) * ns # base stays planted
				sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				stall_i += 1
			# contact-shadow candidates: hub props only
			if "btv_prop_" in rp and not ("veg_" in rp or "light_pool" in rp or "fog" in rp):
				var w := float(sp.texture.get_width()) * absf(sp.scale.x)
				var h := float(sp.texture.get_height()) * absf(sp.scale.y)
				var cx := sp.position.x if sp.centered else sp.position.x + w * 0.5
				var by := sp.position.y + h * 0.5 if sp.centered else sp.position.y + h
				if cx > -120.0 and cx < 940.0 and by > -20.0 and by < 990.0 and w > 24.0 and w < 280.0:
					shadow_specs.append([Vector2(cx, by), clampf(w * 0.42, 18.0, 74.0), sp.z_index - 1])
	hubfix_stalls = stall_i
	for spec in shadow_specs:
		var sh := Polygon2D.new()
		var pts := PackedVector2Array()
		var rx: float = spec[1]
		for k in range(20):
			var ang := TAU * float(k) / 20.0
			pts.append(Vector2(cos(ang) * rx, sin(ang) * rx * 0.28))
		sh.polygon = pts
		sh.color = Color(0, 0, 0, 0.20)
		sh.position = (spec[0] as Vector2) + Vector2(0, 3)
		sh.z_index = int(spec[2])
		add_child(sh)
		hubfix_shadows += 1
	# dirt-path border: feathered wash columns + irregular worn-path strips
	# along the hub/valley seam (x=800) so no straight brown/grey edge
	for col in [[608.0, 0.05], [704.0, 0.09], [800.0, 0.11], [896.0, 0.07]]:
		for y in range(-64, 1024, 128):
			var w := Sprite2D.new()
			w.texture = _tex("res://assets/sprites/btv_tile_hub_wash_v05.png")
			w.centered = false
			w.position = Vector2(float(col[0]) - 64.0, float(y))
			w.scale = Vector2(0.5, 0.25)
			w.z_index = -81
			w.modulate = Color(0.88, 0.78, 0.66, float(col[1]))
			w.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			_ui_ground_add(w)
			hubfix_seam += 1
	for y in range(0, 1024, 256):
		var strip := Sprite2D.new()
		strip.texture = _tex("res://assets/sprites/btv_fx_worn_path_v05.png")
		strip.position = Vector2(800, float(y) + 64.0)
		strip.rotation = PI * 0.5
		strip.scale = Vector2(0.55, 0.90)
		strip.z_index = -80
		strip.modulate = Color(0.94, 0.86, 0.74, 0.20)
		strip.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_ui_ground_add(strip)
		hubfix_seam += 1
	# quick-bar: brighter, larger icons + labels
	for hb_v in hotbar_buttons:
		var hb := hb_v as Button
		for ch in hb.get_children():
			if ch is TextureRect:
				var ic := ch as TextureRect
				ic.offset_left = -17; ic.offset_right = 17
				ic.offset_top = 1; ic.offset_bottom = 31
				ic.modulate = Color(1.7, 1.7, 1.7, 1.0)
				ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if hb.has_meta("ui_label"):
			var lb := hb.get_meta("ui_label") as Label
			lb.add_theme_color_override("font_color", Color("#FFF8E6"))
			lb.modulate = Color(1.2, 1.2, 1.2, 1.0)
	# tome count badge: clear of the icon (top-right corner)
	if pol2_tome_badge:
		pol2_tome_badge.position = Vector2(64, 3)
	# drawer: tome duplicated the quick-bar كتاب — drawer keeps مطية/رفيق
	if ui_drawer_panel:
		ui_drawer_panel.size = Vector2(128, 80)


func _lt_once() -> void:
	lt_done = true
	# Opaque title panel -> transparent: live world shows through.
	title_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	title_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Light dim so menu text/buttons read over bright ground.
	lt_dim = ColorRect.new()
	lt_dim.name = "LiveTitleDim"
	lt_dim.position = Vector2.ZERO; lt_dim.size = Vector2(1600, 900)
	lt_dim.color = Color(0.02, 0.02, 0.05, 0.34)
	lt_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lt_dim.visible = false
	hud_layer.add_child(lt_dim)
	# Menu backing card behind title + buttons.
	lt_backing = Panel.new()
	lt_backing.name = "LiveTitleBacking"
	lt_backing.position = Vector2(500, 118); lt_backing.size = Vector2(600, 590)
	lt_backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.04, 0.07, 0.62)
	sb.border_color = Color(0.77, 0.50, 0.26, 0.75); sb.set_border_width_all(2)
	sb.set_corner_radius_all(22)
	sb.shadow_color = Color(0, 0, 0, 0.6); sb.shadow_size = 14; sb.shadow_offset = Vector2(0, 4)
	lt_backing.add_theme_stylebox_override("panel", sb)
	lt_backing.visible = false
	hud_layer.add_child(lt_backing)
	# Restore title/subtitle labels (key art no longer carries them).
	var ctrls: Array = title_panel.get_meta("controls")
	for i in range(1, mini(3, ctrls.size())):
		var l := ctrls[i] as Label
		l.modulate.a = 1.0
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		l.add_theme_constant_override("outline_size", 10 if i == 1 else 6)
	if ctrls.size() > 1:
		(ctrls[1] as Label).add_theme_color_override("font_color", Color("#E8D9AE"))
	# Ember motes drifting over the hub (title only).
	lt_particles = CPUParticles2D.new()
	lt_particles.name = "LiveTitleEmbers"
	lt_particles.amount = 40
	lt_particles.lifetime = 6.0
	lt_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	lt_particles.emission_rect_extents = Vector2(560, 320)
	lt_particles.direction = Vector2(0.25, -1)
	lt_particles.spread = 24.0
	lt_particles.initial_velocity_min = 12.0
	lt_particles.initial_velocity_max = 30.0
	lt_particles.gravity = Vector2(0, -6)
	lt_particles.scale_amount_min = 1.6
	lt_particles.scale_amount_max = 3.2
	lt_particles.color = Color(1.0, 0.62, 0.28, 0.55)
	lt_particles.z_index = 3900
	lt_particles.emitting = false
	add_child(lt_particles)
