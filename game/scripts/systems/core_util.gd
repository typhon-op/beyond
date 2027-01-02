extends "res://scripts/systems/state_data.gd"

## Beyond the Veil — audio, textures, labels, style, narrative/item lookup.
## P3-5 module split: part of one inheritance chain (state_data -> ... -> save_title_flow -> main.gd).
## Shared state lives in state_data.gd; callees are always in this or an earlier file.





# ---------- audio (Nour cycle1-audio.md: buses/volumes/pool/crossfade/duck) ----------
func _ensure_bus(bus_name: String, volume_db: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, "Master")
	AudioServer.set_bus_volume_db(idx, volume_db)


func _setup_audio() -> void:
	_ensure_bus("SFX", -2.0)
	_ensure_bus("Ambience", -10.0)
	_ensure_bus("UI", -6.0)
	_ensure_bus("Music", -8.0)
	for id in ["swing", "hit", "monster_death", "mine", "chop", "craft", "pickup", "ui_click", "dodge", "meter_full", "heavy_strike", "boss_intro", "shard_pickup", "shrine_rest", "region_title", "bank_deposit", "bank_withdraw", "board_open", "board_accept", "board_complete", "fishing_cast", "fishing_splash", "fishing_catch", "merchant_coin", "npc_blip_low", "npc_blip_bright", "npc_blip_soft", "boss_intro_forest", "boss_intro_marsh", "boss_intro_desert", "boss_intro_heights", "boss_defeat_forest", "boss_defeat_marsh", "boss_defeat_desert", "boss_defeat_heights", "boss_intro_ruins", "boss_intro_throne", "boss_intro_waste", "boss_defeat_ruins", "boss_defeat_throne", "boss_defeat_waste", "cast_ash", "cast_ember", "cast_shadow", "cast_poison", "cast_heat", "cast_frost", "cast_lightning", "cast_void", "nova_ash", "nova_ember", "nova_shadow", "nova_poison", "nova_heat", "nova_frost", "nova_lightning", "nova_void", "tome_saved", "tome_empty", "hero_hurt", "hero_death", "level_up", "potion_drink", "equip", "weapon_swap", "ui_open", "ui_close", "ui_back", "ui_denied", "ui_confirm", "save_done", "quest_accept", "dialogue_open", "pause_open", "pause_close", "map_open", "map_close", "map_pin", "map_unpin", "map_zoom", "discovery", "door_open", "door_locked", "chest_open", "teleport", "shrine_light", "crit", "miss", "shield_break", "boss_phase", "pet_summon", "mount", "buy", "sell", "upgrade", "enchant", "cook", "eat", "well_drink", "splash_step", "gather_done", "error"]:
		sfx_streams[id] = load("res://assets/audio/sfx_%s.wav" % id)
	sfx_streams["heavy"] = sfx_streams["heavy_strike"] # V06: callers used "heavy", was silent
	sfx_streams["footstep"] = _v06_footstep_stream() # V06: original procedural ash step
	sfx_streams["boss_roar"] = _a05_boss_roar_stream() # A05: miniboss roar was a missing-file fallback to shard_pickup
	sfx_streams["boss_intro_valley"] = _d1_valley_sting_stream() # D1 Bridge Keeper unique sting (no valley file existed)
	for i in range(12):
		var pl := AudioStreamPlayer.new()
		pl.bus = "SFX"
		add_child(pl)
		sfx_pool.append(pl)
	for i in range(2):
		var ap := AudioStreamPlayer.new()
		ap.bus = "Ambience"
		ap.volume_db = -40.0
		add_child(ap)
		amb_players.append(ap)
	for i in range(2):
		var mp := AudioStreamPlayer.new()
		mp.bus = "Music"
		mp.volume_db = -40.0
		add_child(mp)
		music_players.append(mp)
	var wp := AudioStreamPlayer.new(); wp.bus = "Ambience"; wp.volume_db = -40.0; add_child(wp); water_player = wp
	var ws: AudioStream = load("res://assets/audio/amb_water_loop.ogg")
	if ws is AudioStreamOggVorbis: (ws as AudioStreamOggVorbis).loop = true
	wp.stream = ws; wp.play()
	var lim := AudioEffectLimiter.new(); lim.ceiling_db = -1.0
	AudioServer.add_bus_effect(0, lim)
	audio_ready = true


func _v06_footstep_stream() -> AudioStreamWAV:
	# Short filtered-noise crunch (ash/gravel), generated — no external sample.
	var rate := 22050
	var frames := int(rate * 0.11)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var lp := 0.0
	var seed_v := 12345
	for i in frames:
		seed_v = (seed_v * 1103515245 + 12345) & 0x7fffffff
		var noise := float(seed_v % 2000) / 1000.0 - 1.0
		lp = lp * 0.72 + noise * 0.28
		var env := sin(PI * float(i) / float(frames))
		var v := int(clampf(lp * env * 0.55, -1.0, 1.0) * 32767.0)
		data[i * 2] = v & 0xff
		data[i * 2 + 1] = (v >> 8) & 0xff
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav


func _a05_boss_roar_stream() -> AudioStreamWAV:
	# Original procedural roar: falling low saw + sub sine + breath noise, ~0.9s.
	var rate := 22050
	var frames := int(rate * 0.9)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var phase := 0.0
	var lp := 0.0
	var seed_v := 987654
	for i in frames:
		var t := float(i) / float(frames)
		var freq := lerpf(105.0, 52.0, t) * (1.0 + 0.06 * sin(TAU * 11.0 * float(i) / rate))
		phase += TAU * freq / rate
		seed_v = (seed_v * 1103515245 + 12345) & 0x7fffffff
		var noise := float(seed_v % 2000) / 1000.0 - 1.0
		lp = lp * 0.82 + noise * 0.18
		var env := sin(PI * pow(t, 0.7)) # fast attack, long decay
		var saw: float = 2.0 * (phase / TAU - floorf(phase / TAU + 0.5))
		var v := int(clampf((saw * 0.32 + sin(phase * 0.5) * 0.38 + lp * 0.30) * env * 0.8, -1.0, 1.0) * 32767.0)
		data[i * 2] = v & 0xff
		data[i * 2 + 1] = (v >> 8) & 0xff
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav


func _d1_valley_sting_stream() -> AudioStreamWAV:
	# D1 original procedural sting: anvil toll (inharmonic partials) over a
	# low chain-rattle noise bed, ~1.4s. No external sample, no binary asset.
	var rate := 22050
	var frames := int(rate * 1.4)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var seed_v := 424242
	var lp := 0.0
	for i in frames:
		var t := float(i) / rate
		seed_v = (seed_v * 1103515245 + 12345) & 0x7fffffff
		var noise := float(seed_v % 2000) / 1000.0 - 1.0
		lp = lp * 0.55 + noise * 0.45
		var toll := (sin(TAU * 196.0 * t) * 0.42 + sin(TAU * 196.0 * 2.76 * t) * 0.24 + sin(TAU * 196.0 * 5.40 * t) * 0.12) * exp(-3.2 * t)
		var toll2 := (sin(TAU * 147.0 * maxf(0.0, t - 0.45)) * 0.36 + sin(TAU * 147.0 * 2.76 * maxf(0.0, t - 0.45)) * 0.18) * (exp(-3.0 * maxf(0.0, t - 0.45)) if t >= 0.45 else 0.0)
		var chain := lp * 0.16 * exp(-1.6 * t) * (0.6 + 0.4 * sin(TAU * 23.0 * t))
		var v := int(clampf(toll + toll2 + chain, -1.0, 1.0) * 32767.0)
		data[i * 2] = v & 0xff
		data[i * 2 + 1] = (v >> 8) & 0xff
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _v06_footstep_tick(delta: float) -> void:
	v06_step_timer -= delta
	if hero_moving and not hero_dead and v06_step_timer <= 0.0:
		v06_step_timer = 0.34
		v06_step_count += 1
		play_sfx("footstep", true)


func _water_proximity_tick(delta: float) -> void:
	# rivers/lakes/marsh/drowned/wells: volume by nearest water (Lucas)
	if not audio_ready or not water_player: return
	water_timer -= delta
	if water_timer > 0.0: return
	water_timer = 0.25
	var pos: Vector2 = progression.player_pos
	var d := 1e9
	for z in rc_water_zones: d = minf(d, pos.distance_to((z as Rect2).get_center()))
	d = minf(d, pos.distance_to(Vector2(268, 196))) # hub well
	if region in ["marsh", "reed", "drowned", "ruins"]: d = minf(d, 260.0)
	var target := clampf(1.0 - d / 900.0, 0.0, 1.0)
	water_player.volume_db = lerpf(-40.0, -12.0, target)
	if hero_moving and target > 0.55 and rng.randf() < 0.3: play_sfx("splash_step", true)

func play_sfx(id: String, pitch_random := false) -> void:
	if not audio_ready or not sfx_streams.has(id):
		return
	var pl: AudioStreamPlayer = sfx_pool[sfx_pool_i]
	sfx_pool_i = (sfx_pool_i + 1) % sfx_pool.size()
	pl.stream = sfx_streams[id]
	pl.bus = "UI" if id.begins_with("ui_") or id.begins_with("map_") else "SFX"
	pl.pitch_scale = rng.randf_range(0.94, 1.06) if pitch_random else 1.0
	pl.play()


func _duck_ambience() -> void:
	if not audio_ready:
		return
	var idx := AudioServer.get_bus_index("Ambience")
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: AudioServer.set_bus_volume_db(idx, v), -14.0, -14.0, 0.05)
	tw.tween_interval(0.8)
	tw.tween_method(func(v: float) -> void: AudioServer.set_bus_volume_db(idx, v), -14.0, -10.0, 0.4)


func _stream(path: String) -> AudioStream:
	if not stream_cache.has(path):
		stream_cache[path] = load(path)
	return stream_cache[path]


# ---------- P1-2: one narrative source ----------
# Canonical text lives in res://data/narrative_data.json (root copy generated
# byte-identical). Boss/item/tree/fragment/journal text is read here only;
# narrative reacts to progression and never gates it.
func _load_narrative_json() -> void:
	var f := FileAccess.open("res://data/narrative_data.json", FileAccess.READ)
	if f:
		var parsed = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			narrative_json = parsed


func _narrative_find(section: String, key: String, value: String) -> Dictionary:
	for entry in narrative_json.get(section, []):
		if entry is Dictionary and String(entry.get(key, "")) == value:
			return entry
	return {}


func _npc_line(npc_id: String, stage: String) -> Dictionary:
	for entry in narrative_json.get("npc_dialogue", []):
		if entry is Dictionary and String(entry.get("npc_id", "")) == npc_id and String(entry.get("stage", "")) == stage:
			return entry
	return {}


func rasif_line() -> String:
	var stage := "first_visit"
	if progression.endgame_path == "FALLEN":
		stage = "post_rebirth_fallen"
	elif progression.seal_shards.size() >= 1 or progression.defeated_bosses.size() >= 1:
		stage = "mid_game"
	var entry := _npc_line("rasif", stage)
	if not entry.is_empty():
		if String(entry.get("id", "")) in narrative.seen_dialogue and stage == "first_visit":
			var repeat_entry := _npc_line("rasif", "repeat")
			if not repeat_entry.is_empty():
				return _locf(repeat_entry, "npc_name_ar") + ": " + _locf(repeat_entry, "text_ar").replace("{hero}", progression.hero_name)
		narrative.mark_seen(String(entry.get("id", "")))
		return _locf(entry, "npc_name_ar") + ": " + _locf(entry, "text_ar").replace("{hero}", progression.hero_name)
	return _tr("رَاسِف: «...»", "Rasif: \u201c...\u201d")


func _item_entry(id: String) -> Dictionary:
	return _narrative_find("item_descriptions", "id", id)


func _item_name(id: String) -> String:
	# D3: English item name from narrative name_en; Arabic ITEM_AR is default.
	if _lang() == "en":
		var en := String(_item_entry(id).get("name_en", ""))
		if en != "":
			return en
	return String(ITEM_AR.get(id, id))


func _item_description(id: String) -> String:
	return _locf(_item_entry(id), "description_ar")


func _item_source(id: String) -> String:
	return _locf(_item_entry(id), "source_ar")


# ---------- world (designer sprites, camera, depth) ----------
func _rect(pos: Vector2, size: Vector2, color: Color, parent: Node = null) -> Polygon2D:
	var p := Polygon2D.new()
	p.polygon = PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)])
	p.position = pos
	p.color = color
	(parent if parent else self).add_child(p)
	return p


func _res_exists(path: String) -> bool: # R05 memoised exists check
	if res_exists_cache.has(path):
		return bool(res_exists_cache[path])
	var ok := ResourceLoader.exists(path)
	res_exists_cache[path] = ok
	return ok


func _tex(path: String) -> Texture2D:
	# Premium v04: painted boss frames, seamless biome tiles, VFX, weapon icons.
	# R05: resolve v01/v02->v04 once per input path; hot callers (_sync_monster
	# per active mob per frame) then hit texture_cache directly.
	var _input_path := path
	if tex_resolve_cache.has(path):
		path = String(tex_resolve_cache[path])
		if texture_cache.has(path):
			return texture_cache[path]
	else:
		if "_v01.png" in path and ("btv_boss_" in path or "btv_tile_" in path or "btv_vfx_" in path or "btv_fx_" in path or "btv_wpn_" in path or "btv_char_" in path or "btv_npc_" in path or "btv_mon_" in path or "btv_pet_" in path or "btv_mount_" in path or "btv_prop_" in path or "btv_icon_" in path or "btv_mx_" in path):
			var v04 := path.replace("_v01.png", "_v04.png")
			if ResourceLoader.exists(v04): path = v04
		if "_v02.png" in path and ("btv_char_" in path or "btv_npc_" in path or "btv_mon_" in path or "btv_pet_" in path or "btv_mount_" in path):
			var v04b := path.replace("_v02.png", "_v04.png")
			if ResourceLoader.exists(v04b): path = v04b
		if "_v01.png" in path and ("btv_char_" in path or "btv_npc_" in path or "btv_mon_" in path or "btv_boss_" in path):
			var v02 := path.replace("_v01.png", "_v02.png")
			if ResourceLoader.exists(v02): path = v02
		tex_resolve_cache[_input_path] = path
	if texture_cache.has(path): # LRU touch: reinsert at back (dict order)
		var hit: Texture2D = texture_cache[path]
		texture_cache.erase(path); texture_cache[path] = hit
		return hit
	var tex: Texture2D = load(path)
	if tex:
		var bytes := int(tex.get_width()) * int(tex.get_height()) * 4
		if bool(settings.get("mipmaps", true)): bytes = int(bytes * 1.34)
		texture_cache[path] = tex; texture_cache_sizes[path] = bytes
		texture_cache_bytes += bytes
		_polish_tex_evict(path)
	return tex


# ---------- 8-orientation sprites, cardinal fallback (Yassine, anim8) ----------
# Directional art exists for idle/move_1/move_2 (monsters+bosses) and idle
# (NPCs): <base>_<frame>_<up|down|left|right>_v04.png. Diagonal art
# (<base>_<frame>_<up_left|up_right|down_left|down_right>_v04.png, hero
# poses *_<dir>_v05.png) is plumbed but not painted yet: every lookup tries
# the 8-dir name first and falls back to the exact cardinal the old 4-dir
# code chose, so missing diagonal art is zero-regression. Attack/telegraph/
# hurt/death have no directional variants, so those flip for left only.
const DIR8_NAMES := ["right", "down_right", "down", "down_left",
	"left", "up_left", "up", "up_right"] # index = 45-degree sector from +x
const DIR8_HYSTERESIS_RAD := 0.16 # ~9 degrees past a sector edge before switching
func _orient_from_delta(delta: Vector2, prev: String) -> String:
	if delta.length() < 0.20:
		return prev if prev in ["up", "down", "left", "right"] else "down"
	# Hysteresis: near-diagonal movement keeps the previous axis.
	if absf(delta.x) > absf(delta.y) * 1.15:
		return "right" if delta.x > 0.0 else "left"
	if absf(delta.y) > absf(delta.x) * 1.15:
		return "down" if delta.y > 0.0 else "up"
	if prev in ["left", "right"] and absf(delta.x) > 0.20:
		return "right" if delta.x > 0.0 else "left"
	if prev in ["up", "down"] and absf(delta.y) > 0.20:
		return "down" if delta.y > 0.0 else "up"
	return "right" if absf(delta.x) >= absf(delta.y) and delta.x > 0.0 else ("left" if absf(delta.x) >= absf(delta.y) else ("down" if delta.y > 0.0 else "up"))


func _dir8_from_delta(delta: Vector2, prev: String) -> String:
	# 8-way facing with sector hysteresis: a stick wobbling on a 45-degree
	# boundary keeps the previous sector until it is clearly past the edge,
	# so diagonal/cardinal art never flickers frame to frame.
	if delta.length() < 0.20:
		return prev if prev in DIR8_NAMES else "down"
	var ang := delta.angle()
	if prev in DIR8_NAMES:
		var prev_ang := float(DIR8_NAMES.find(prev)) * PI / 4.0
		if absf(angle_difference(prev_ang, ang)) <= PI / 8.0 + DIR8_HYSTERESIS_RAD:
			return prev
	var sector := int(round(ang / (PI / 4.0))) % 8
	if sector < 0:
		sector += 8
	return String(DIR8_NAMES[sector])


func _cardinal_of_dir8(dir8: String) -> String:
	# Diagonal -> its vertical cardinal, matching the old dominant-axis
	# choice on an exact diagonal (abs x == abs y picked up/down).
	match dir8:
		"up", "up_left", "up_right":
			return "up"
		"left":
			return "left"
		"right":
			return "right"
		_:
			return "down"


func _dir8_tex_path(template: String, dir8: String, cardinal: String) -> String:
	# template holds one %s for the direction. Prefer painted diagonal art;
	# until it exists, return the cardinal path the 4-dir code would use.
	if dir8 != cardinal and dir8 in DIR8_NAMES:
		var dp := template % dir8
		if _res_exists(dp):
			return dp
	return template % cardinal


func _hero_facing() -> Array:
	# [cardinal, dir8] for the hero, both hysteresis-filtered from
	# hero_facing and stored on the hero sprite (no new save/state vars).
	# Cardinal matches the old dominant-axis choice except near a diagonal,
	# where it now holds the previous axis instead of flickering.
	var prev_cardinal := "down"
	var prev_dir8 := "down"
	if hero and is_instance_valid(hero):
		prev_cardinal = String(hero.get_meta("hero_orient", "down"))
		prev_dir8 = String(hero.get_meta("hero_orient8", prev_cardinal))
	var cardinal := _orient_from_delta(hero_facing, prev_cardinal)
	var dir8 := _dir8_from_delta(hero_facing, prev_dir8)
	if hero and is_instance_valid(hero):
		hero.set_meta("hero_orient", cardinal)
		hero.set_meta("hero_orient8", dir8)
	return [cardinal, dir8]


func _hero_advance_walk(dist_px: float) -> int:
	# Distance-based hero walk frame (0..3): ~19px per frame matches the
	# old 8fps cycle at HERO_SPEED 155, and scales with mount/slow/root.
	var total := dist_px
	if hero and is_instance_valid(hero):
		total += float(hero.get_meta("hero_walk_dist", 0.0))
		hero.set_meta("hero_walk_dist", total)
	return int(total / 19.0) % 4


func _entity_phase(e: Dictionary) -> float:
	# Stable per-entity animation phase in [0,1), seeded once from spawn
	# identity/position so a crowd never steps in lockstep on a global clock.
	if e.has("anim_phase"):
		return float(e["anim_phase"])
	var seed_text := "%s|%s|%s" % [String(e.get("type", e.get("file", ""))),
		str(e.get("spawn", e.get("pos", Vector2.ZERO))), String(e.get("id", ""))]
	var phase := float(absi(hash(seed_text)) % 1000) / 1000.0
	e["anim_phase"] = phase
	return phase


func _walk_frame2(e: Dictionary, stride_px := 26.0) -> String:
	# Distance-based 2-frame walk: frame advances per stride travelled
	# (plus the entity phase), not per wall-clock tick, so slow/fast movers
	# keep feet planted and neighbours stay out of sync.
	var dist := float(e.get("anim_dist", 0.0)) + _entity_phase(e) * stride_px * 2.0
	return "move_2" if int(dist / stride_px) % 2 == 0 else "move_1"


func _track_orientation(e: Dictionary) -> String:
	# Updates e["orient"] (cardinal, unchanged semantics), e["orient8"],
	# e["anim_dist"] (travelled px, for distance-based walk frames),
	# e["prev_pos"]/e["face_left"] from movement since the last sync;
	# returns the cardinal orientation.
	var pos: Vector2 = e.get("pos", Vector2.ZERO)
	var prev_pos: Vector2 = e.get("prev_pos", pos)
	var delta := pos - prev_pos
	var orient := _orient_from_delta(delta, String(e.get("orient", "down")))
	e["orient"] = orient
	e["orient8"] = _dir8_from_delta(delta, String(e.get("orient8", orient)))
	# Teleports (schedule/arena resets) must not spin the walk cycle.
	if delta.length() <= 240.0:
		e["anim_dist"] = float(e.get("anim_dist", 0.0)) + delta.length()
	_entity_phase(e)
	e["prev_pos"] = pos
	e["face_left"] = orient == "left"
	return orient


func _dir_frame_path(base: String, frame: String, orient: String) -> String:
	# Directional path when that art exists, else the plain frame (v04, then v01).
	if frame in ["idle", "move_1", "move_2"]:
		var dp := "res://assets/sprites/%s_%s_%s_v04.png" % [base, frame, orient]
		if _res_exists(dp):
			return dp
	var p04 := "res://assets/sprites/%s_%s_v04.png" % [base, frame]
	if _res_exists(p04):
		return p04
	return "res://assets/sprites/%s_%s_v01.png" % [base, frame]


func _dir_frame_path8(base: String, frame: String, dir8: String, cardinal: String) -> String:
	# 8-dir first, then the exact cardinal path, then plain frame. With no
	# diagonal art painted this returns precisely _dir_frame_path's result.
	if frame in ["idle", "move_1", "move_2"] and dir8 != cardinal and dir8 in DIR8_NAMES:
		var dp := "res://assets/sprites/%s_%s_%s_v04.png" % [base, frame, dir8]
		if _res_exists(dp):
			return dp
	return _dir_frame_path(base, frame, cardinal)


func _apply_orientation(spr: Sprite2D, e: Dictionary) -> void:
	# Post-process a boss sprite whose texture was set by its AI state:
	# swap idle/move to the directional variant, flip other frames for left.
	if spr == null or spr.texture == null:
		return
	var orient := _track_orientation(e)
	var path := spr.texture.resource_path
	var file := path.get_file().trim_suffix(".png")
	for frame in ["move_1", "move_2", "idle"]:
		# Plain frame, or an already-directional frame from last sync: the
		# latter must re-swap when facing changes (it previously fell
		# through to flip-only and kept the stale direction).
		var base := ""
		if file.ends_with("_" + frame + "_v04") or file.ends_with("_" + frame + "_v01"):
			base = file.substr(0, file.length() - frame.length() - 5)
		else:
			for dir_name in DIR8_NAMES:
				var suffix: String = "_" + String(frame) + "_" + String(dir_name) + "_v04"
				if file.ends_with(suffix):
					base = file.substr(0, file.length() - suffix.length())
					break
		if base != "":
			var dp := _dir_frame_path8(base, frame, String(e.get("orient8", orient)), orient)
			if dp != path and _res_exists(dp):
				spr.texture = _tex(dp)
			spr.flip_h = false # directional art already faces its way
			return
	spr.flip_h = orient == "left"


func _npc_orient(spr: Sprite2D, delta: Vector2) -> void:
	# NPC idle art is directional; derive the base from the live texture once.
	# Idle fix: a sprite spawned with a directional idle (e.g. _idle_left)
	# keeps that facing when delta is zero instead of snapping to "down".
	if spr == null or spr.texture == null:
		return
	if not spr.has_meta("npc_base"):
		var file := spr.texture.resource_path.get_file().trim_suffix(".png")
		for dir_name in DIR8_NAMES:
			var suffix := "_idle_" + String(dir_name) + "_v04"
			if file.ends_with(suffix):
				spr.set_meta("npc_base", file.substr(0, file.length() - suffix.length()))
				spr.set_meta("npc_orient", _cardinal_of_dir8(String(dir_name)))
				spr.set_meta("npc_orient8", String(dir_name))
				break
		if not spr.has_meta("npc_base"):
			for suffix in ["_idle_v04", "_idle_v05", "_idle_v01"]:
				if file.ends_with(suffix):
					spr.set_meta("npc_base", file.substr(0, file.length() - suffix.length()))
					break
		if not spr.has_meta("npc_base"):
			return
	var orient := _orient_from_delta(delta, String(spr.get_meta("npc_orient", "down")))
	var orient8 := _dir8_from_delta(delta, String(spr.get_meta("npc_orient8", orient)))
	spr.set_meta("npc_orient", orient)
	spr.set_meta("npc_orient8", orient8)
	var dp := _dir_frame_path8(String(spr.get_meta("npc_base")), "idle", orient8, orient)
	if _res_exists(dp):
		spr.texture = _tex(dp)
	spr.flip_h = false


# ---------- UI motion (Yassine, anim8): fade/slide + smoothed bars ----------
# Modal panels (service/pause) deliberately open full-alpha instantly
# (smoke gate), so motion applies to non-modal surfaces (dialogue) and to
# bar widths, never to modal visibility/alpha.
func _ui_fade_slide_in(controls: Array, slide_px := 14.0, dur := 0.18) -> void:
	for c_v in controls:
		var c := c_v as Control
		if c == null or not c.is_inside_tree():
			continue
		if not c.has_meta("ui_home_pos"):
			c.set_meta("ui_home_pos", c.position)
		var home: Vector2 = c.get_meta("ui_home_pos")
		if c.has_meta("ui_tween"):
			var old := c.get_meta("ui_tween") as Tween
			if old and old.is_valid():
				old.kill()
		c.position = home + Vector2(0.0, slide_px)
		c.modulate.a = 0.0
		var tw := c.create_tween().set_parallel(true)
		tw.tween_property(c, "position", home, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(c, "modulate:a", 1.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		c.set_meta("ui_tween", tw)


func _ui_bar_set_target(bar: Control, target_w: float) -> void:
	# First set snaps (boot/layout); later sets are targets _ui_bar_tick
	# eases toward, so damage drains and healing fills instead of jumping.
	if bar == null:
		return
	if not bar.has_meta("ui_bar_target"):
		bar.size.x = target_w
	bar.set_meta("ui_bar_target", target_w)


func _ui_bar_tick(bar: Control, delta: float) -> void:
	if bar == null or not bar.has_meta("ui_bar_target"):
		return
	var target := float(bar.get_meta("ui_bar_target"))
	if absf(bar.size.x - target) < 0.5:
		bar.size.x = target
		return
	var rate := 14.0 if target > bar.size.x else 7.0 # fill fast, drain readable
	bar.size.x = lerpf(bar.size.x, target, 1.0 - exp(-rate * delta))


func _weapon_icon_path(wid: String) -> String:
	# Premium v04 weapon icons wired to inventory/HUD (fallbacks share a painted cousin).
	var m := {"wpn_cold_hammer": "builder_hammer", "wpn_crossing_hammer": "builder_hammer",
		"wpn_judge_hammer": "judge_hammer", "wpn_anvil_hammer": "builder_hammer",
		"wpn_frost_hammer": "frost_hammer", "wpn_tide_hammer": "frost_hammer",
		"wpn_builder_hammer": "builder_hammer", "wpn_cold_sword": "cold_sword",
		"wpn_sandglass_sword": "storm_sword", "wpn_storm_sword": "storm_sword",
		"wpn_void_blade": "void_blade", "wpn_salt_sword": "salt_sword",
		"wpn_ash_spear": "mirage_spear", "wpn_diver_spear": "mirage_spear",
		"wpn_mirage_spear": "mirage_spear", "wpn_reed_spear": "reed_spear",
		"wpn_storm_pen": "mirage_spear", "wpn_well_quill": "mirage_spear",
		"wpn_darkwood_bow": "shadow_bow", "wpn_reed_bow": "shadow_bow", "wpn_sandglass_bow": "shadow_bow", "wpn_frost_bow": "shadow_bow", "wpn_void_bow": "shadow_bow", "wpn_shadow_dagger": "shadow_bow",
		"wpn_staff_ash": "staff_ash", "wpn_staff_ember": "staff_ember",
		"wpn_staff_frost": "staff_frost", "wpn_staff_lightning": "staff_lightning",
		"wpn_staff_poison": "staff_poison", "wpn_staff_void": "staff_void",
		"wpn_staff_shadow": "staff_shadow", "wpn_staff_heat": "staff_heat",
		"wpn_staff_tower": "staff_tower", "wpn_staff_root": "staff_root", "wpn_heartroot_maul": "heartroot_maul", "wpn_ruinroot_scythe": "ruinroot_scythe", "wpn_mirror_kingslayer": "mirror_kingslayer", "wpn_ashgrip_greatsword": "ashgrip_greatsword"}
	return "res://assets/sprites/btv_wpn_%s_v04.png" % String(m.get(wid, "builder_hammer"))


func _tome_icon_path(tid: String) -> String:
	return "res://assets/sprites/btv_wpn_tome_%s_v04.png" % tid.replace("tome_", "")


func _depth_z(y: float) -> int:
	# World y is negative in north regions; raw int(y) put hero/props UNDER ground
	# tiles (z=-100) and darkness (z=900) -> invisible player. Offset into a
	# always-above-ground band while preserving y-sort order.
	return clampi(int((y + 5400.0) * 0.34) + 200, 200, 3900) # z_index hard limit is 4096


func _label(text: String, pos: Vector2, size_px := 22, color := Color("#D8D2C4"), parent: Node = null) -> Label:
	var l := Label.new()
	l.z_index = 4000
	l.text = _ui(text)
	l.position = pos
	l.size = Vector2(400, 40)
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", color)
	l.layout_direction = Control.LAYOUT_DIRECTION_LTR # manual positions; Arabic text still shaped, right-aligned
	l.clip_text = true # P0-1: theme font line-height must not expand HUD label rects
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	(parent if parent else self).add_child(l)
	return l


# ---------- HUD (Arabic RTL, palette-locked) ----------
func _hud_label(layer: CanvasLayer, pos: Vector2, size: Vector2, px: int, color := Color("#D8D2C4")) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size
	l.layout_direction = Control.LAYOUT_DIRECTION_LTR # manual positions; Arabic text still shaped, right-aligned
	l.clip_text = true # P0-1: theme font line-height must not expand HUD label rects
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95)) # H04 readable over dusk
	l.add_theme_constant_override("outline_size", 6)
	layer.add_child(l)
	return l


func _panel_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.08, 0.11, 0.96)
	sb.border_color = Color("#C47F42")
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(16)
	sb.shadow_color = Color(0,0,0,0.65); sb.shadow_size = 12; sb.shadow_offset = Vector2(0,4)
	sb.set_content_margin_all(18)
	return sb


func _make_panel(layer: CanvasLayer, pos: Vector2, size: Vector2) -> Panel:
	var pn := Panel.new()
	pn.position = pos; pn.size = size
	pn.add_theme_stylebox_override("panel", _panel_style())
	layer.add_child(pn)
	return pn


func _style_btn(b: Button, px := 22) -> Button:
	b.focus_mode = Control.FOCUS_ALL # R03 gamepad menu focus; Back handled in _input
	b.add_theme_font_size_override("font_size", px)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.11, 0.14, 0.94)
	sb.border_color = Color("#C47F42"); sb.set_border_width_all(2); sb.set_corner_radius_all(14)
	sb.shadow_color = Color(0,0,0,0.55); sb.shadow_size = 8; sb.shadow_offset = Vector2(0,3)
	b.add_theme_stylebox_override("normal", sb)
	var sb2 := sb.duplicate() as StyleBoxFlat; sb2.bg_color = Color("#7A4A26")
	b.add_theme_stylebox_override("pressed", sb2)
	b.add_theme_stylebox_override("hover", sb2)
	var sbf := sb.duplicate() as StyleBoxFlat; sbf.border_color = Color("#F2B544"); sbf.set_border_width_all(5); sbf.bg_color = Color(0.22,0.16,0.08,0.98)
	b.add_theme_stylebox_override("focus", sbf)
	var sbd := sb.duplicate() as StyleBoxFlat
	sbd.bg_color = Color(0.10, 0.10, 0.11, 0.85)
	sbd.border_color = Color("#8A5A30")
	b.add_theme_stylebox_override("disabled", sbd)
	b.add_theme_color_override("font_color", Color("#D8D2C4"))
	b.add_theme_color_override("font_disabled_color", Color("#9A958A"))
	b.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	b.clip_text = false
	return b


func _checkbox_icon(checked: bool) -> ImageTexture:
	var img := Image.create(30, 30, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.10, 0.11, 0.13, 1.0))
	for i in range(30):
		for j in range(3):
			img.set_pixel(i, j, Color("#F2B544")); img.set_pixel(i, 29 - j, Color("#F2B544"))
			img.set_pixel(j, i, Color("#F2B544")); img.set_pixel(29 - j, i, Color("#F2B544"))
	if checked:
		for i in range(7, 24):
			var y := 17 - int(abs(i - 13) * 0.7) if i < 14 else 20 - int((i - 13) * 1.1)
			for j in range(-2, 3):
				if y + j >= 0 and y + j < 30:
					img.set_pixel(i, y + j, Color("#6FC7E8"))
	return ImageTexture.create_from_image(img)


# R02+D3: Arabic is the default and source of truth; English covers core UI
# plus story text (every *_ar field in narrative/quests/jinn JSON has an
# *_en twin, shown only when settings language=en via _locf).
func _lang() -> String:
	return "en" if String(settings.get("language", "ar")) == "en" else "ar"

func _tr(ar: String, en: String) -> String:
	return en if _lang() == "en" else ar


# English UI sweep: central chrome dictionary. Display funnels (_popup,
# _floater, _label, _update_hud status, service panels) pass text through
# _ui(), so common HUD/shop/prompt strings localize in English mode without
# touching every producer. Arabic stays default/source of truth; hero name
# and story text are NOT translated here (story uses *_en twins via _locf).
const UI_EN := {
	"رجوع": "Back", "متابعة": "Continue", "حفظ": "Save", "تحميل": "Load",
	"إغلاق": "Close", "نعم": "Yes", "لا": "No", "تأكيد": "Confirm",
	"إلغاء": "Cancel", "خروج": "Exit", "الإعدادات": "Settings",
	"المساعدة": "Help", "مساعدة": "Help", "أدوات": "Tools",
	"أدوات (إخفاء)": "Tools (hide)", "الحقيبة": "Bag", "المهارات": "Skills",
	"البطل": "Hero", "مذكرات": "Journal", "أهداف": "Goals",
	"تبديل السلاح": "Swap Weapon", "القائمة الرئيسية": "Main Menu",
	"لعبة جديدة": "New Game", "ما وراء الحِجاب": "Beyond the Veil",
	"تفاعل": "Interact", "هجوم": "Attack", "تفادٍ": "Dodge",
	"ثقيل": "Heavy", "ضربة الحديد": "Iron Strike", "جرعة": "Potion",
	"الخريطة": "Map", "القوة": "Power", "ضرر": "Damage", "دفاع": "Defence",
	"عادي": "Common", "نادر": "Rare", "أسطوري": "Legendary",
	"محارب": "Warrior", "ساحر": "Mage", "رامٍ": "Archer",
	"كتاب": "Tome", "مطابق": "matched", "تخطي »": "Skip »", "تخطّي": "Skip",
	"أخطأت": "Miss", "صعقة!": "Stun!", "انكسر الدرع!": "Shield broken!",
	"أختامك لا تكفي.": "Not enough seals.",
	"هذا المقام لم يُشعل بعد.": "This shrine is not lit yet.",
	"سقط صدى الملك. غنائم وأختام.": "The king's echo fell. Loot and seals.",
	"تراجعتَ. عاد الملك إلى محكمته.": "You retreated. The king returned to his court.",
	"صحتك كاملة.": "Your health is full.",
	"لا جرعات معك. اشترِ من اللهب الأزرق.": "No potions. Buy from the blue flame.",
	"عند موقد الجمر": "At the ember brazier",
	"إعادة توزيع المزايا": "Respec perks",
	"سفر إلى عَتَبَة الرَّماد": "Travel to Ash Threshold",
	"سفر إلى مقام بعيد...": "Travel to a far shrine...",
	"سفر إلى مقام...": "Travel to a shrine...",
	"مقام برج الحجاب": "Veil Tower shrine",
	"يضعف أمام الضربات الثقيلة": "Weak to heavy strikes",
	"يضعف أمام الضربات القاطعة": "Weak to slashing strikes",
	"يضعف أمام الضربات الثاقبة": "Weak to piercing strikes",
	"عصا وكتب (سحر)": "Staff and tomes (magic)",
	"عَتَبَة الرَّماد": "Ash Threshold", "وادي الجَمْر": "Valley of Embers",
	"غابة العُتْمَة": "Forest of Gloom", "سَبْخَة النُّحاس": "Copper Salt-Marsh",
	"صحراء الصَّهْد": "Desert of al-Sahd", "مرتفعات الحديد": "Iron Heights",
	"أطلال المدينة الغارقة": "Ruins of the Drowned City",
	"عرش الحِجاب": "Throne of the Veil", "أرض البوار": "Land of Ruin",
	"حارس الجسر": "Bridge Keeper", "نسّاج الظلّ": "Shadow Weaver",
	"الغوّاص": "The Diver", "المارِد": "The Marid", "البنّاء": "The Builder",
	"كاتب العهد": "Scribe of the Covenant", "الملك السابع": "The Seventh King",
	"قلب الجذر": "Rootheart", "الملك المتكبّر": "The Proud King",
	"قابض الرماد": "Grasper of Ash", "حارس السديم": "Nebula Warden",
	"أمير الملح": "Prince of Salt", "سيّدة القصب": "Lady of the Reeds",
	"حدّاد القمم": "Smith of the Peaks", "كاتب الآبار": "Scribe of the Wells",
	"حارس الشرفة": "Balcony Warden", "قاضي المدّ": "Judge of the Tide",
	"جذر البوار": "Root of Ruin", "الثابت": "The Steadfast",
	"الساقط": "The Fallen",
	"اشترِ": "Buy", "بِع": "Sell", "بِع كل الخردة": "Sell all junk",
	"اصنع": "Craft", "طوّر": "Upgrade", "اسحر": "Enchant",
	"استرح": "Rest", "اطبخ": "Cook", "كل": "Eat", "اشرب": "Drink",
	"افتح": "Open", "خذ": "Take", "اجمع": "Gather", "عدّن": "Mine",
	"اقطع": "Chop", "اصطد": "Fish", "تحدّث": "Talk",
	"المتجر": "Shop", "الحدّاد": "Blacksmith", "المقام": "Shrine",
	"لوحة المهام": "Task board", "البنك": "Bank", "الختم": "Seal",
	"فلس": "fals", "فلس الختم": "seal fals", "درهم الختم": "seal dirham",
	"حلقة الجمر": "ember ring", "مستوى": "Level", "الرتبة": "Rank",
	"الصحة": "Health", "الحديد": "Iron", "السلاح": "Weapon",
	"قتال": "Melee", "سحر": "Magic", "تعدين": "Mining",
	"حدادة": "Smithing", "الأختام": "Seals", "شظايا": "Shards",
	"مقفل": "Locked", "مفتوح": "Open", "جديد": "New",
	"اكتملت المهمة": "Quest complete", "مهمة جديدة": "New quest",
	"حفظ تلقائي": "Autosaved", "تم الحفظ": "Saved",
	"لا يمكن الآن": "Not now", "بعيد جدًا": "Too far",
	"الحقيبة ممتلئة": "Bag is full", "لا شيء هنا": "Nothing here",
}

# Format templates seen at display funnels: [arabic regex, english $1..]
const UI_EN_PATTERNS := [
	["^حصلتَ على (.+)!$", "You got $1!"],
	["^السلاح: (.+)$", "Weapon: $1"],
	["^اشترِ (.+) — ([0-9]+) فلس$", "Buy $1 — $2 fals"],
	["^بِع (.+) — ([0-9]+) فلس$", "Sell $1 — $2 fals"],
	["^شربتَ جرعة\\. \\+([0-9]+) صحة\\.$", "You drank a potion. +$1 health."],
	["^المنطقة المباركة اليوم: (.+)$", "Today's blessed region: $1"],
	["^وكر (.+) · مستوى ([0-9]+) · (.+)$", "Lair of $1 · Level $2 · $3"],
	["^شظايا: ([0-9]+)/٦$", "Shards: $1/6"],
	["^الحديد ([0-9]+)%$", "Iron $1%"],
]


func _ui(text: String) -> String:
	if _lang() != "en" or text == "":
		return text
	if UI_EN.has(text):
		return String(UI_EN[text])
	for p in UI_EN_PATTERNS:
		var re := RegEx.new()
		if re.compile(String(p[0])) == OK:
			var m := re.search(text)
			if m:
				var out := String(p[1])
				for i in range(1, m.get_group_count() + 1):
					out = out.replace("$%d" % i, _ui(m.get_string(i)))
				return out
	return text


# D3: localized field from a data entry. Callers keep asking for the *_ar
# field; English mode returns the *_en twin when present, else Arabic.
func _locf(entry: Dictionary, field: String) -> String:
	if _lang() == "en":
		var en_key := field.substr(0, field.length() - 3) + "_en" if field.ends_with("_ar") else field + "_en"
		var en := String(entry.get(en_key, ""))
		if en != "":
			return en
	return String(entry.get(field, ""))


func _rank_text(rank: int) -> String:
	return String(RANK_EN.get(rank, "")) if _lang() == "en" else String(RANK_AR.get(rank, ""))


func _seals_text(amount: int) -> String:
	return ProgressionData.format_seals_en(amount) if _lang() == "en" else ProgressionData.format_seals_ar(amount)

func _apply_language() -> void:
	settings["language"] = _lang()
	if title_panel and title_panel.has_meta("r02_title"):
		var c: Array = title_panel.get_meta("r02_title")
		if c.size() >= 5 and is_instance_valid(c[0]) and is_instance_valid(c[2]):
			(c[0] as Label).text = _tr("ما وراء الحِجاب", "Beyond the Veil")
			(c[1] as Label).text = _tr("القصة تتبع اللاعب، لا العكس", "The story follows the player, not the opposite")
			(c[2] as Button).text = _tr("متابعة", "Continue")
			(c[3] as Button).text = _tr("لعبة جديدة", "New Game")
			(c[4] as Button).text = _tr("الإعدادات", "Settings")
	if pause_panel and pause_panel.has_meta("label") and is_instance_valid(pause_panel.get_meta("label")):
		(pause_panel.get_meta("label") as Label).text = _tr("الإعدادات", "Settings") if settings_only else _tr("إيقاف مؤقت — الإعدادات", "Paused — Settings")
	var texts := {"master_label": ["الصوت العام", "Master"], "music_label": ["الموسيقى", "Music"], "sfx_label": ["المؤثرات", "Effects"], "ambience_label": ["الأجواء", "Ambience"], "mute": ["كتم الصوت", "Mute"], "vibration": ["الاهتزاز", "Vibration"], "fps_label": ["معدل الإطارات", "Frame Rate"], "fps_30": ["30 إطارًا", "30 FPS"], "fps_60": ["60 إطارًا", "60 FPS"], "language": ["اللغة: العربية", "Language: English"], "btn_متابعة": ["رجوع" if settings_only else "متابعة", "Back" if settings_only else "Resume"], "btn_حفظ": ["حفظ", "Save"], "btn_تحميل": ["تحميل", "Load"], "btn_تبديل السلاح": ["تبديل السلاح", "Swap Weapon"], "btn_القائمة الرئيسية": ["القائمة الرئيسية", "Main Menu"], "btn_خروج": ["خروج", "Exit"], "fr_رسوم": ["رسوم", "Graphics"], "fr_لمس": ["لمس", "Touch"], "btn_journal": ["مذكرات", "Journal"], "btn_goals": ["أهداف", "Goals"], "btn_hero": ["البطل", "Hero"], "btn_fr_هروب لمقام": ["هروب لمقام", "Escape"], "fr_وصول": ["وصول", "Access"]}
	for k in texts:
		if setting_controls.has(k):
			var ctl = setting_controls[k]
			if ctl is Label or ctl is Button or ctl is CheckBox:
				ctl.text = _tr(texts[k][0], texts[k][1])
	if p14_title_help_btn: p14_title_help_btn.text = _tr("المساعدة", "Help")
	if p14_pause_help_btn: p14_pause_help_btn.text = _tr("مساعدة", "Help")
	if p14_help_title: p14_help_title.text = _tr("المساعدة — التحكم", "Help — Controls")
	if p14_help_body: p14_help_body.text = P14_HELP_TEXT_EN if _lang() == "en" else P14_HELP_TEXT
	if p14_help_close_btn: p14_help_close_btn.text = _tr("رجوع", "Back")
	if hud_hp_bar and game_started:
		call("_update_hud") # defined later in chain (hud_dialogue); direct call breaks parse


func _fps_cap_value() -> int:
	# Lucas: Settings offers exactly 30 or 60 FPS. Legacy unlimited/other
	# values normalize to 60 so Engine.max_fps always matches the UI.
	return 30 if int(settings.get("fps_cap", 60)) == 30 else 60


func _fps_refresh_buttons() -> void:
	var cap := _fps_cap_value()
	settings["fps_cap"] = cap
	for fps in [30, 60]:
		var key := "fps_%d" % fps
		if setting_controls.has(key):
			(setting_controls[key] as Button).set_pressed_no_signal(cap == fps)


func _touch_button(layer: CanvasLayer, text: String, pos: Vector2, setter: Callable) -> Button:
	var b := _style_btn(Button.new()); b.text = text; b.position = pos; b.size = Vector2(144, 104)
	b.button_down.connect(func() -> void: play_sfx("ui_click"); setter.call(true))
	b.button_up.connect(func() -> void: setter.call(false))
	layer.add_child(b)
	return b


func _circle_points(r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(24):
		var a := TAU * float(i) / 24.0
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts


func _popup(text: String) -> void:
	popup_label.text = _ui(text)
	popup_label.modulate.a = 1.0
	popup_timer = 1.6


# P3-4: pooled projectile sprite. Same v01->v04 remap/scale/filter rules as _sprite
# for fx/vfx paths, but the node is reused from proj_sprite_pool when available.
func _proj_sprite(path: String, pos: Vector2, scale2 := 1.0, z := 3950) -> Sprite2D:
	if "_v01.png" in path and ("btv_fx_" in path or "btv_vfx_" in path):
		var v04 := path.replace("_v01.png", "_v04.png")
		if ResourceLoader.exists(v04):
			path = v04; scale2 *= 0.25
	var sp: Sprite2D
	if not proj_sprite_pool.is_empty():
		sp = proj_sprite_pool.pop_back()
		perf_pool_reused += 1
	else:
		sp = Sprite2D.new()
		add_child(sp)
		perf_pool_created += 1
	sp.texture = _tex(path)
	sp.z_index = z
	sp.centered = false
	sp.scale = Vector2(scale2, scale2)
	sp.position = pos
	sp.rotation = 0.0
	sp.modulate = Color.WHITE
	sp.visible = true
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if "_v04" in path else CanvasItem.TEXTURE_FILTER_NEAREST
	return sp


func _release_proj_sprite(sp: Variant) -> void:
	if not is_instance_valid(sp):
		return
	var spr := sp as Sprite2D
	spr.visible = false
	spr.rotation = 0.0
	spr.modulate = Color.WHITE
	if proj_sprite_pool.size() < 128:
		proj_sprite_pool.append(spr)
	else:
		spr.queue_free()


func _release_floater(l: Variant) -> void:
	if not is_instance_valid(l):
		return
	var lab := l as Label
	lab.visible = false
	if floater_pool.size() < 64:
		floater_pool.append(lab)
	else:
		lab.queue_free()


func _floater(text: String, pos: Vector2, color := Color("#D8D2C4")) -> void:
	if not bool(settings.get("damage_numbers", true)) and text.is_valid_int():
		return
	if not bool(settings.get("particles", true)) and text in ["!", "صعقة!"]:
		return
	text = _ui(text) # after the صعقة! filter check above
	var l: Label
	if not floater_pool.is_empty():
		l = floater_pool.pop_back()
		perf_pool_reused += 1
		l.text = text
		l.position = pos + Vector2(-200, -20)
		l.size = Vector2(400, 40)
		l.add_theme_font_size_override("font_size", 19)
		l.add_theme_color_override("font_color", color)
		l.modulate = Color.WHITE
		l.visible = true
	else:
		l = _label(text, pos + Vector2(-200, -20), 19, color)
		perf_pool_created += 1
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	floaters.append({"label": l, "timer": 0.9})


func _canonical_json(v) -> String:
	# Stable across JSON round-trips: sorted keys, integral floats as ints.
	if v is Dictionary:
		var keys: Array = v.keys(); keys.sort()
		var parts: Array = []
		for k in keys:
			parts.append(JSON.stringify(String(k)) + ":" + _canonical_json(v[k]))
		return "{" + ",".join(parts) + "}"
	if v is Array:
		var parts2: Array = []
		for e in v:
			parts2.append(_canonical_json(e))
		return "[" + ",".join(parts2) + "]"
	if v is float and is_equal_approx(v, roundf(v)) and absf(v) < 9007199254740992.0:
		return str(int(v))
	return JSON.stringify(v)


func _load_settings() -> void:
	if FileAccess.file_exists(SETTINGS_PATH):
		var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				for k in settings:
					if parsed.has(k):
						settings[k] = parsed[k]
	settings["fps_cap"] = _fps_cap_value()
	settings["language"] = _lang()
	if not String(settings.get("difficulty","normal")) in ["story","normal"]: settings["difficulty"]="normal"


func _apply_depth() -> void:
	if hero:
		hero.z_index = _depth_z(progression.player_pos.y)
		hero.visible = true
	if not fr_depth_static_done:
		fr_depth_static_done = true
		for pr in prop_sprites:
			(pr["spr"] as Sprite2D).z_index = _depth_z((pr["pos"] as Vector2).y)
		for n in nodes:
			(n["poly"] as Sprite2D).z_index = _depth_z((n["pos"] as Vector2).y)
	if ash_pile_poly:
		ash_pile_poly.z_index = _depth_z(progression.ash_pile_pos.y) - 1


func _apply_minimap_visibility(hud_visible: bool) -> void:
	var v := hud_visible and minimap_visible
	if minimap_bg: minimap_bg.visible = v
	if minimap_label: minimap_label.visible = v
	if minimap_hero: minimap_hero.visible = v
	if minimap_hero_ring: minimap_hero_ring.visible = v
	if minimap_boss: minimap_boss.visible = v
	if minimap_tower: minimap_tower.visible = v
	for cell in minimap_cells:
		(cell as Control).visible = v
	for dot in mx_minimap_shrines:
		(dot as Control).visible = v


func _polish_tex_budget() -> int:
	var q := String(settings.get("quality", "high"))
	return (48 if q == "low" else (72 if q == "medium" else 112)) * 1024 * 1024


func _polish_tex_evict(keep: String) -> void:
	var budget := _polish_tex_budget()
	var cap := 384 if String(settings.get("quality", "high")) == "low" else 640
	while (texture_cache_bytes > budget or texture_cache.size() > cap) and texture_cache.size() > 1:
		var oldest: String = texture_cache.keys()[0]
		if oldest == keep:
			break
		texture_cache.erase(oldest)
		texture_cache_bytes -= int(texture_cache_sizes.get(oldest, 0))
		texture_cache_sizes.erase(oldest)


# ---------- Premium control layout (Lucas: control layout basic) ----------
# Ornate circular icon buttons in an arc cluster, ringed joystick, decluttered
# HUD, boss bar framed + boss-only, service panel hidden at start. Safe margin
# 28px on the 1600x900 canvas; touch-layout customization still applies on top.
func _ctl_style(radius: int, bg: Color, border: Color, bw := 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0, 0, 0, 0.6); sb.shadow_size = 10; sb.shadow_offset = Vector2(0, 4)
	sb.set_content_margin_all(0)
	return sb


func _ctl_ornate(b: Button, center: Vector2, sz: Vector2, icon_path: String, label_ar: String, accent := Color("#C47F42")) -> Button:
	b.position = center - sz * 0.5
	b.size = sz
	b.text = "" # icon + child Arabic label carry it; text would inflate min size
	b.tooltip_text = label_ar
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = true
	b.custom_minimum_size = sz
	var r := int(minf(sz.x, sz.y) * 0.5)
	b.add_theme_stylebox_override("normal", _ctl_style(r, Color(0.07, 0.08, 0.11, 0.62), accent, 3))
	b.add_theme_stylebox_override("hover", _ctl_style(r, Color(0.16, 0.12, 0.08, 0.78), Color("#F2B544"), 3))
	b.add_theme_stylebox_override("pressed", _ctl_style(r, Color(0.48, 0.24, 0.10, 0.92), Color("#F2B544"), 4))
	b.add_theme_stylebox_override("disabled", _ctl_style(r, Color(0.07, 0.08, 0.11, 0.38), Color(0.45, 0.36, 0.26, 0.6), 2))
	b.add_theme_stylebox_override("focus", _ctl_style(r, Color(0.07, 0.08, 0.11, 0.62), accent, 3))
	# outer gilt ring + inner hairline ring (children, scale with touch layout)
	for ring_def in [[-7.0, Color(0.95, 0.71, 0.27, 0.55), 2], [6.0, Color(0.85, 0.78, 0.64, 0.35), 1]]:
		var ring := Panel.new()
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ring.set_anchors_preset(Control.PRESET_FULL_RECT)
		var off := float(ring_def[0])
		ring.offset_left = off; ring.offset_top = off; ring.offset_right = -off; ring.offset_bottom = -off
		ring.add_theme_stylebox_override("panel", _ctl_style(r + int(-off), Color(0, 0, 0, 0), ring_def[1], int(ring_def[2])))
		b.add_child(ring)
	if icon_path != "" and ResourceLoader.exists(icon_path):
		var ic := TextureRect.new()
		ic.texture = _tex(icon_path)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var isz := minf(sz.x, sz.y) * 0.46
		ic.set_anchors_preset(Control.PRESET_CENTER)
		ic.offset_left = -isz * 0.5; ic.offset_right = isz * 0.5
		ic.offset_top = -isz * 0.62; ic.offset_bottom = isz * 0.38
		b.add_child(ic)
		b.set_meta("ctl_icon", ic)
	var lb := Label.new()
	lb.text = label_ar
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb.layout_direction = Control.LAYOUT_DIRECTION_LTR
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.add_theme_font_size_override("font_size", 17 if sz.x >= 110.0 else 15)
	lb.add_theme_color_override("font_color", Color("#EDE3C8"))
	lb.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	lb.add_theme_constant_override("outline_size", 5)
	lb.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	lb.offset_top = -30.0; lb.offset_bottom = -6.0
	b.add_child(lb)
	b.set_meta("ctl_label", lb)
	b.position = center - sz * 0.5 # re-assert: old text min-size may have clamped
	b.size = sz
	return b


func _p07_to_design(viewport_pos: Vector2) -> Vector2:
	return (viewport_pos - p07_hud_offset) / maxf(p07_hud_scale, 0.001)


func _p07_to_viewport(design_pos: Vector2) -> Vector2:
	return p07_hud_offset + design_pos * p07_hud_scale


func _p07_design_safe_rect() -> Rect2:
	# Safe area expressed in HUD design coordinates, intersected with the
	# design canvas. Touch-layout editing clamps against this, replacing
	# the old fixed 8..1592 x 8..892 clamp.
	var inv := Rect2(_p07_to_design(p07_safe_rect.position), p07_safe_rect.size / maxf(p07_hud_scale, 0.001))
	var clipped := inv.intersection(Rect2(Vector2.ZERO, P07_DESIGN_SIZE))
	return clipped if clipped.size.x > 0.0 and clipped.size.y > 0.0 else Rect2(Vector2.ZERO, P07_DESIGN_SIZE)


func _p07_clamp_design_pos(pos: Vector2, size: Vector2) -> Vector2:
	var safe := _p07_design_safe_rect()
	var min_pos := safe.position + Vector2(8, 8)
	var max_pos := safe.end - size - Vector2(8, 8)
	if max_pos.x < min_pos.x:
		max_pos.x = min_pos.x
	if max_pos.y < min_pos.y:
		max_pos.y = min_pos.y
	return pos.clamp(min_pos, max_pos)


func _p07_compute_safe_rect(viewport_rect: Rect2) -> Rect2:
	# DisplayServer safe area is in physical display pixels. Intersect it
	# with the actual window (desktop windows need not fill the display),
	# then convert to logical viewport coordinates.
	var win_size := DisplayServer.window_get_size()
	var display_safe := DisplayServer.get_display_safe_area()
	if win_size.x <= 0 or win_size.y <= 0 or display_safe.size.x <= 0 or display_safe.size.y <= 0:
		return viewport_rect
	var win_rect := Rect2(Vector2(DisplayServer.window_get_position()), Vector2(win_size))
	var safe_px := Rect2(display_safe).intersection(win_rect)
	if safe_px.size.x <= 0.0 or safe_px.size.y <= 0.0:
		return viewport_rect
	safe_px.position -= win_rect.position
	var ratio := viewport_rect.size / Vector2(win_size)
	var safe := Rect2(viewport_rect.position + safe_px.position * ratio, safe_px.size * ratio).intersection(viewport_rect)
	return safe if safe.size.x > 0.0 and safe.size.y > 0.0 else viewport_rect


func _p07_apply_safe_layout(force := false) -> void:
	var viewport_rect := get_viewport().get_visible_rect()
	var safe_rect := _p07_compute_safe_rect(viewport_rect)
	# Child counts in the key: late-created full-screen overlays (boss
	# ceremony bands, service buttons) get expanded on the next frame.
	var key := "%s|%s|%d|%d" % [viewport_rect, safe_rect,
		hud_layer.get_child_count() if hud_layer else 0,
		vrisk_boot_layer.get_child_count() if vrisk_boot_layer else 0]
	if not force and key == p07_last_key:
		return
	p07_last_key = key
	_p07_apply_layout_for(viewport_rect, safe_rect)


func _p07_apply_layout_for(viewport_rect: Rect2, safe_rect: Rect2) -> void:
	if viewport_rect.size.x <= 0.0 or viewport_rect.size.y <= 0.0:
		return
	var safe := safe_rect.intersection(viewport_rect)
	if safe.size.x <= 0.0 or safe.size.y <= 0.0:
		safe = viewport_rect
	p07_viewport_rect = viewport_rect
	p07_safe_rect = safe
	p07_hud_scale = minf(safe.size.x / P07_DESIGN_SIZE.x, safe.size.y / P07_DESIGN_SIZE.y)
	p07_hud_offset = safe.position + (safe.size - P07_DESIGN_SIZE * p07_hud_scale) * 0.5
	var xf := Transform2D(Vector2(p07_hud_scale, 0), Vector2(0, p07_hud_scale), p07_hud_offset)
	if hud_layer:
		hud_layer.transform = xf
		_p07_expand_fullscreen(hud_layer)
	if vrisk_boot_layer:
		vrisk_boot_layer.transform = xf
		_p07_expand_fullscreen(vrisk_boot_layer)


func _p07_expand_fullscreen(layer: CanvasLayer) -> void:
	# Design-space rect that covers the whole expanded viewport.
	var design_vp := Rect2(_p07_to_design(p07_viewport_rect.position),
		p07_viewport_rect.size / maxf(p07_hud_scale, 0.001))
	for child in layer.get_children():
		if not (child is Control):
			continue
		var c := child as Control
		if c == intro_player or c == tf_logo:
			continue # keep correct aspect, centred in safe area
		if c == map_full:
			# Container stays in design space (panel/labels centred); only
			# its dim child counter-expands to cover the viewport.
			if c.get_child_count() > 0 and c.get_child(0) is Control:
				var dim := c.get_child(0) as Control
				dim.set_meta("p07_fullscreen", true)
				dim.position = design_vp.position - c.position
				dim.size = design_vp.size
			continue
		var is_full := bool(c.get_meta("p07_fullscreen", false)) \
			or (c.position.length() <= 1.0 and c.size.is_equal_approx(P07_DESIGN_SIZE))
		if is_full:
			c.set_meta("p07_fullscreen", true)
			c.position = design_vp.position
			c.size = design_vp.size
		elif c.size.x >= P07_DESIGN_SIZE.x - 10.0 and c.position.x <= 1.0:
			# Top/bottom edge bands (boss ceremony, low-HP vignette).
			var at_bottom := c.position.y + c.size.y >= P07_DESIGN_SIZE.y - 10.0
			c.position.x = design_vp.position.x
			c.size.x = design_vp.size.x
			c.position.y = design_vp.end.y - c.size.y if at_bottom else design_vp.position.y
		elif c.size.y >= P07_DESIGN_SIZE.y - 10.0 and c.position.y <= 1.0:
			# Left/right edge bands (low-HP vignette).
			var at_right := c.position.x + c.size.x >= P07_DESIGN_SIZE.x - 10.0
			c.position.y = design_vp.position.y
			c.size.y = design_vp.size.y
			c.position.x = design_vp.end.x - c.size.x if at_right else design_vp.position.x
		else:
			# Any other top-level HUD control must lie inside the design
			# canvas, hence inside the safe area after the layer transform
			# (e.g. the hidden heart icon whose texture minimum size had
			# pushed it past the right edge).
			var max_pos := P07_DESIGN_SIZE - c.size
			c.position = c.position.clamp(Vector2.ZERO,
				Vector2(maxf(max_pos.x, 0.0), maxf(max_pos.y, 0.0)))
