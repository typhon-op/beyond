extends "res://scripts/systems/world_regions.gd"

## Beyond the Veil — monster/boss spawn, sync, mechanisms, signatures.
## P3-5 module split: part of one inheritance chain (state_data -> ... -> save_title_flow -> main.gd).
## Shared state lives in state_data.gd; callees are always in this or an earlier file.




func _boss_entry(key: String) -> Dictionary:
	return _narrative_find("boss_lines", "boss_id", key)


func _boss_line(key: String, field: String) -> String:
	var entry := _boss_entry(key)
	var text := String(entry.get(field, ""))
	if text == "":
		return ""
	var name_ar := String(entry.get("name_ar", ""))
	return name_ar + ": " + text if name_ar != "" else text


func _boss_portrait_path(name_ar: String) -> String:
	# Boss bar portrait by Arabic display name (echo/warden suffixes stripped by contains).
	var m := {"حارس الجسر": "haris_aljisr", "نسّاج الظلّ": "nassaj_alzill", "الغوّاص": "alghawwas",
		"المارِد": "almarid", "البنّاء": "albanna", "كاتب العهد": "katib_alahd",
		"الملك السابع": "almalik_alsabi", "الملك المتكبّر": "almutakabbir",
		"قابض الرماد": "qabid_alramad", "قلب الجذر": "qalb_aljidhr",
		"حارس السديم": "warden_nebula", "أمير الملح": "warden_salt", "سيّدة القصب": "warden_reed",
		"حدّاد القمم": "warden_anvil", "كاتب الآبار": "warden_canyon", "حارس الشرفة": "warden_balcony",
		"قاضي المدّ": "warden_drowned", "جذر البوار": "warden_waste_deep"}
	for k in m:
		if k in name_ar:
			return "res://assets/ui/portrait_boss_%s_v04.png" % String(m[k])
	return ""


func _add_node(type_id: String, pos: Vector2) -> void:
	var t: Dictionary = NODE_TYPES[type_id]
	var prop: String = {"node_cold_iron": "btv_prop_iron_node_v01", "node_cold_iron_rich": "btv_prop_iron_node_rich_v01", "node_ash_tree": "btv_prop_ash_tree_v01", "node_darkwood": "btv_prop_darkwood_tree_v01", "node_poison_herb": "btv_prop_poison_herb_v01", "node_salted_copper": "btv_prop_salted_copper_node_v01", "node_reed": "btv_prop_reed_clump_v01", "node_sandglass": "btv_prop_sandglass_node_v01", "node_desert_palm": "btv_prop_desert_palm_v01", "node_salt_sahd": "btv_prop_salt_deposit_v01", "node_frost_iron": "btv_prop_frost_iron_node_v01", "node_frost_pine": "btv_prop_frost_pine_v01", "node_ice_crystal": "btv_prop_ice_crystal_v01", "node_storm_ore": "btv_prop_storm_ore_node_v01", "node_drowned_wood": "btv_prop_darkwood_tree_v01", "node_void_iron": "btv_prop_void_node_v01", "node_void_wood": "btv_prop_darkwood_tree_v01", "node_waste_ash": "btv_prop_ash_pile_v01", "node_glowcap": "btv_icon_glowcap_v01", "node_mirror_crystal": "btv_prop_ice_crystal_v01", "node_reed_silk": "btv_prop_reed_clump_v01"}[type_id]
	var poly := _sprite("res://assets/sprites/%s.png" % prop, pos - Vector2(32, 128 if type_id in ["node_ash_tree", "node_darkwood", "node_desert_palm", "node_frost_pine", "node_drowned_wood", "node_void_wood"] else 64))
	var node_tints := {"node_ash_tree": Color(0.72, 0.66, 0.60), "node_salt_sahd": Color(0.78, 0.72, 0.62), "node_frost_pine": Color(0.80, 0.86, 0.88), "node_ice_crystal": Color(0.82, 0.88, 0.92), "node_mirror_crystal": Color(0.82, 0.88, 0.92), "node_desert_palm": Color(0.88, 0.84, 0.72), "node_cold_iron": Color(0.80, 0.82, 0.86), "node_cold_iron_rich": Color(0.78, 0.80, 0.84), "node_frost_iron": Color(0.82, 0.86, 0.90)}
	if node_tints.has(type_id):
		poly.modulate = node_tints[type_id] # pale/white node art into world palette
	poly.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	nodes.append({"type": type_id, "pos": pos, "poly": poly,
		"strikes_left": int(t["strikes"]), "depleted": false, "respawn": 0.0})


func _p23_trick(m: Dictionary) -> String:
	return String(MONSTER_TYPES[m["type"]].get("trick", "charger"))


func _p23_weakness(m: Dictionary, weapon_type: String) -> Dictionary:
	# Data-driven weakness from MONSTER_TYPES[*].weak (P2-3: no hardcoded
	# per-mob bonuses in combat code). Returns raw_mult / def / acc_bonus.
	var weak: Dictionary = MONSTER_TYPES[m["type"]].get("weak", {})
	var out := {"raw_mult": 1.0, "def": -1, "acc_bonus": 0}
	if weak.is_empty():
		return out
	if String(weak.get("weapon", "")) != "" and String(weak["weapon"]) != weapon_type:
		return out
	match String(weak.get("cond", "")):
		"hero_in_light":
			if not _ra_in_light(progression.player_pos): return out
		"hero_in_sun":
			if _rb_in_shade(progression.player_pos): return out
		"away_from_vent":
			if _rb_near_vent(m["pos"]): return out
		"telegraph":
			if String(m["state"]) != "telegraph": return out
	out["raw_mult"] = float(weak.get("mult", 1.0))
	out["def"] = int(weak.get("def", -1))
	out["acc_bonus"] = int(weak.get("acc_bonus", 0))
	return out


func _p23_attack_slot_free(m: Dictionary) -> bool:
	# Cap simultaneous melee attackers (telegraph/dash) at 3; ranged tricks
	# keep their distance and do not take a melee slot.
	if _p23_trick(m) in P23_RANGED_TRICKS:
		return true
	var active := 0
	for o in monsters:
		if o == m or not o.get("alive", false):
			continue
		if String(o.get("state", "")) in ["telegraph", "dash"] and _p23_trick(o) not in P23_RANGED_TRICKS:
			active += 1
	return active < P23_MAX_MELEE_ATTACKERS


# K04 roles: trick -> role + Arabic answer shown once per type.
const K04_ROLE_ANSWER := {"charger": "تفادَ جانبيًا ثم عاقبه", "ambusher": "ابتعد عن الدائرة الحمراء", "shooter": "تحرّك جانبيًا واقترب منه", "shield": "اكسر درعه بالثقيل أو المطرقة", "summoner": "اقتله أولًا قبل أتباعه", "poisoner": "تفادَ السهم واحمل ترياقًا", "heavy": "ابتعد عن ضربته الواسعة ثم عاقبه"}
var k04_seen_roles := {}
func _k04_role(m: Dictionary) -> String:
	match _p23_trick(m):
		"kiter", "volley": return "shooter"
		"shielded": return "shield"
		"splitter": return "heavy"
		var tr: return tr

func _p23_try_telegraph(m: Dictionary, timer: float) -> bool:
	if not _p23_attack_slot_free(m):
		m["cooldown"] = maxf(float(m["cooldown"]), 0.35) # wait/circle, retry soon
		if String(m["state"]) == "strafe":
			m["timer"] = 0.3
		return false
	m["state"] = "telegraph"
	m["timer"] = maxf(timer, 0.5) # K03 minimum warning
	var _role := _k04_role(m)
	if not k04_seen_roles.has(String(m["type"])):
		k04_seen_roles[String(m["type"])] = true
		_floater(String(K04_ROLE_ANSWER.get(_role, "")), m["pos"] + Vector2(0, -70), Color("#F2B544"))
	return true


func _sync_monster(m: Dictionary) -> void:
	var t: Dictionary = MONSTER_TYPES[m["type"]]
	var size: Vector2 = t["size"]
	var spr := m["poly"] as Sprite2D
	# P1-7 facing: remember horizontal travel with hysteresis so side-view
	# mobs never walk backwards; vertical/idle movement keeps last facing.
	var _prev_pos: Vector2 = m.get("prev_pos", m["pos"])
	var _dx: float = (m["pos"] as Vector2).x - _prev_pos.x
	if _dx < -0.20: m["face_left"] = true
	elif _dx > 0.20: m["face_left"] = false
	m["prev_pos"] = m["pos"]
	spr.flip_h = bool(m.get("face_left", false))
	# A03: AI moves mobs while state stays "idle" (and strafe/dash/recover
	# had no frame), so derive move from actual displacement, held briefly
	# so a second sync in the same frame cannot flicker back to idle.
	var _now := Time.get_ticks_msec()
	if (m["pos"] as Vector2).distance_to(_prev_pos) > 0.20: m["anim_moved_msec"] = _now
	var _moving: bool = _now - int(m.get("anim_moved_msec", -10000)) < 180
	var _frame := "idle"
	if not m["alive"]:
		# A03: play death_1->2->3 where painted (27/30), else hold death.
		if int(m.get("anim_death_msec", 0)) <= 0: m["anim_death_msec"] = _now
		var _dstep := 1 + mini(2, int((_now - int(m["anim_death_msec"])) / 350))
		_frame = "death_%d" % _dstep if _res_exists("res://assets/sprites/btv_mon_%s_death_%d_v01.png" % [m["file"], _dstep]) else "death"
	elif float(m["flash"]) > 0.0: _frame = "hurt"
	elif String(m["state"]) == "telegraph": _frame = "telegraph"
	elif String(m["state"]) == "dash": _frame = "attack" if _res_exists("res://assets/sprites/btv_mon_%s_attack_v04.png" % m["file"]) else "telegraph"
	elif String(m["state"]) == "recover" and _res_exists("res://assets/sprites/btv_mon_%s_attack_v04.png" % m["file"]): _frame = "attack"
	elif _moving or String(m["state"]) in ["chase", "move", "wander", "strafe"]: _frame = "move_2" if int(_now / 280) % 2 == 0 else "move_1"
	if m["alive"]: m["anim_death_msec"] = 0
	var _tp := "res://assets/sprites/btv_mon_%s_%s_v04.png" % [m["file"], _frame]
	spr.texture = _tex(_tp if _res_exists(_tp) else "res://assets/sprites/btv_mon_%s_%s_v01.png" % [m["file"], _frame] if _res_exists("res://assets/sprites/btv_mon_%s_%s_v01.png" % [m["file"], _frame]) else "res://assets/sprites/btv_mon_%s_idle_v01.png" % m["file"])
	spr.position = m["pos"] - Vector2(spr.texture.get_width() * spr.scale.x * 0.5, spr.texture.get_height() * spr.scale.y) # feet anchored (vfq), after frame swap
	spr.visible = true # death frame shows; cleanup hides
	spr.z_index = _depth_z(m["pos"].y)
	var frac := clampf(float(m["hp"]) / float(m.get("max_hp", t["hp"])), 0.0, 1.0)
	(m["bar_bg"] as Polygon2D).position = m["pos"] + Vector2(-24, -size.y - 12)
	(m["bar"] as Polygon2D).position = m["pos"] + Vector2(-24, -size.y - 12)
	(m["bar"] as Polygon2D).scale.x = frac
	(m["bar"] as Polygon2D).color = Color("#6FC7E8") if int(m["shield"]) > 0 else Color("#C0392B")
	var show_bar: bool = m["alive"] and frac < 0.999 # no stray full-HP bars
	(m["bar"] as Polygon2D).visible = show_bar
	(m["bar_bg"] as Polygon2D).visible = show_bar
	(m["bar"] as Polygon2D).z_index = _depth_z(m["pos"].y) + 2
	(m["bar_bg"] as Polygon2D).z_index = _depth_z(m["pos"].y) + 1
	spr.modulate = Color(2, 2, 2) if float(m["flash"]) > 0.0 else Color.WHITE


# --- BOSS حارس الجسر ---
func _vs_boss_reset() -> void:
	for a in boss.get("anchors", []):
		if is_instance_valid(a.get("spr")): (a["spr"] as Sprite2D).queue_free()
	for b in boss.get("braziers", []):
		if is_instance_valid(b.get("spr")): (b["spr"] as Sprite2D).queue_free()
	if is_instance_valid(boss.get("spr")): (boss["spr"] as Sprite2D).queue_free()
	var echo: bool = progression.boss_echo_ready and ("boss_bridge_keeper" in progression.defeated_bosses)
	boss = {"pos": Vector2(2250, 450), "hp": 893 if echo else 1050, "max_hp": 893 if echo else 1050, # P0-4: first-boss fairness (starter-loadout kill gate)
		"shield": 60, "alive": true, "active": false, "echo": echo, "phase": 1,
		"state": "idle", "timer": 0.0, "cooldowns": {}, "stagger": 0.0, "flash": 0.0,
		"anchors": [], "braziers": [], "adds_spawned": {}, "charge_dir": Vector2.ZERO, "rain": []}
	boss_active = false
	if boss_bar: boss_bar.visible = false; boss_bar_bg.visible = false; boss_name_label.visible = false
	if music_region == "boss":
		_set_music(region if region != "" else "valley")
	var spr := _sprite("res://assets/sprites/btv_boss_haris_aljisr_idle_v01.png", boss["pos"] - Vector2(48, 144), 3.0)
	if echo: spr.modulate = Color(0.75, 0.85, 1.0, 0.8)
	boss["spr"] = spr
	for ap in [Vector2(1980, 380), Vector2(2310, 380), Vector2(1980, 520), Vector2(2310, 520)]:
		var aspr := _sprite("res://assets/sprites/btv_prop_chain_anchor_v01.png", ap - Vector2(32, 64), 2.0)
		boss["anchors"].append({"pos": ap, "hp": 50, "alive": true, "spr": aspr}) # P0-4: 4 hammer / 3 sword hits
	for bp in [Vector2(2080, 450), Vector2(2200, 450)]:
		var bspr := _sprite("res://assets/sprites/btv_prop_blue_flame_brazier_v01.png", bp - Vector2(32, 96), 2.0)
		boss["braziers"].append({"pos": bp, "hp": 30, "alive": true, "spr": bspr})

func _nearest_boss_pos() -> Vector2:
	var best := Vector2(2250, 450)
	var best_d := 1e18
	var cands: Array = [best]
	for d in [ra_bosses, rb_bosses, rc_bosses]:
		for k in d:
			if d[k] is Dictionary and d[k].has("pos"):
				cands.append(d[k]["pos"])
	for c in cands:
		var dd := progression.player_pos.distance_squared_to(c)
		if dd < best_d:
			best_d = dd; best = c
	return best


func _ra_prompt() -> String:
	var pos := progression.player_pos
	if pos.distance_to(ra_shrine_forest) <= 80.0: return "تفاعل: مقام الغابة — راحة وصنع"
	if pos.distance_to(ra_shrine_marsh) <= 80.0: return "تفاعل: مقام السبخة — راحة وصنع"
	for b in ra_braziers:
		if not b["lit"] and pos.distance_to(b["pos"]) <= 80.0: return "تفاعل: أشعل الموقد — النور يُعمي النسّاج"
	for b in ra_bells:
		if pos.distance_to(b["pos"]) <= 80.0: return "تفاعل: اقرع جرس النحاس"
	for pool in ra_bait_pools:
		if pos.distance_to(pool) <= 90.0: return "تفاعل: ارمِ طُعمًا في الماء (سمكة أو ٢٠ فلسًا)"
	if ra_boss_active == "nassaj": return _boss_line("nassaj", "weakness_bark_ar")
	if ra_boss_active == "ghawwas": return _boss_line("ghawwas", "weakness_bark_ar")
	return ""


func _rb_prompt() -> String:
	var pos := progression.player_pos
	if pos.distance_to(rb_shrine_desert) <= 80.0: return "تفاعل: مقام الصحراء — راحة وصنع"
	if pos.distance_to(rb_shrine_heights) <= 80.0: return "تفاعل: مقام المرتفعات — راحة وصنع"
	if pos.distance_to(rb_well_pos) <= 90.0:
		return "تفاعل: اسكب الماء في البئر الجافة!" if rb_boss_active == "marid" else "تفاعل: املأ قارورة الماء من البئر"
	if pos.distance_to(rb_npc_desert) <= 80.0: return "تفاعل: تحدّث مع سَلامة، تاجرة الظلّ"
	if pos.distance_to(rb_npc_heights) <= 80.0: return "تفاعل: تحدّث مع حَجَر، البنّاء الحجري"
	if rb_boss_active == "marid": return _boss_line("marid", "weakness_bark_ar")
	if rb_boss_active == "banna": return _boss_line("banna", "weakness_bark_ar")
	if _mx_region_at(pos) == "desert" and rb_thirst > 60.0: return "عطشك يشتدّ — ابحث عن ظلّ أو ماء"
	if _mx_region_at(pos) == "heights" and rb_frost > 60.0: return "الصقيع ينهشك — اقترب من موقد أو فتحة فرن"
	return ""


func _rc_prompt() -> String:
	var pos := progression.player_pos
	if pos.distance_to(rc_tree_pos) <= 110.0:
		if "boss_almalik_alsabi" in progression.defeated_bosses:
			return "تفاعل: شجرة الرماد الخالد — الهمّاس ينتظر"
		return "شجرة الرماد الخالد. الثمرة تنتظر من يصل إلى العرش."
	if pos.distance_to(rc_root_forge) <= 90.0: return "تفاعل: موقد الجذر — اصنع مسمار الختم"
	if pos.distance_to(rc_shrine_ruins) <= 80.0: return "تفاعل: مقام الأطلال — راحة وصنع"
	if pos.distance_to(rc_shrine_throne) <= 80.0: return "تفاعل: مقام العرش — راحة وصنع"
	if pos.distance_to(rc_shrine_waste) <= 80.0: return "تفاعل: مقام البوار — راحة وصنع"
	for b in rc_braziers:
		if pos.distance_to(b["pos"]) <= 80.0 and not b["lit"]:
			return "تفاعل: أشعل الموقد بالحديد البارد!"
	if rc_boss_active == "katib": return _boss_line("katib", "weakness_bark_ar")
	if rc_boss_active == "seventh": return _boss_line("seventh", "weakness_bark_ar")
	if rc_boss_active == "rootheart": return _boss_line("rootheart", "weakness_bark_ar")
	if _mx_region_at(pos) == "throne" and pos.y >= -1800.0 and progression.seal_shards.size() < 3: # balcony outside gate
		return "عرش الحِجاب يحتاج أي ٣ شظايا ختم. معك %d." % progression.seal_shards.size()
	return ""


func _mx_scatter_nodes(type_id: String, center: Vector2, count: int, spread := 300.0) -> void:
	for i in range(count):
		_add_node(type_id, _mx_scatter_pos(center, i, spread))



# ================= P1-7 WARDEN IDENTITY (_p17_) =================
# Each warden owns painted frames/portrait (tools/p1_7_art_pass.py) and one
# signature attack beyond the shared melee/projectile pattern. Signatures
# are telegraphed zones/projectiles and fire exactly once per phase.
func _p17_sync_warden(key: String) -> void:
	var b: Dictionary = fr_wardens.get(key, {})
	if b.is_empty() or not is_instance_valid(b.get("spr")):
		return
	var def: Dictionary = FR_WARDENS[key]
	var spr := b["spr"] as Sprite2D
	var dx: float = (b["pos"] as Vector2).x - (b.get("prev_pos", b["pos"]) as Vector2).x
	if dx < -0.20: b["face_left"] = true
	elif dx > 0.20: b["face_left"] = false
	b["prev_pos"] = b["pos"]
	spr.flip_h = bool(b.get("face_left", false))
	var frame := "idle"
	if not b.get("alive", false): frame = "death_1"
	elif float(b.get("flash", 0.0)) > 0.0: frame = "hurt"
	elif String(b.get("state", "idle")) in ["signature", "recover"]: frame = "attack" # A03: melee strike resolves into recover
	elif String(b.get("state", "idle")) == "telegraph": frame = "telegraph"
	elif fr_warden_active == key and (b["pos"] as Vector2).distance_to(progression.player_pos) > 105.0:
		frame = "move_2" if int(Time.get_ticks_msec() / 300) % 2 == 0 else "move_1"
	var path := "res://assets/sprites/%s_%s_v04.png" % [String(def["file"]), frame]
	if not ResourceLoader.exists(path):
		path = "res://assets/sprites/%s_idle_v03.png" % String(def["file"])
	spr.texture = _tex(path)
	spr.scale = Vector2(0.75, 0.75)
	spr.position = (b["pos"] as Vector2) - Vector2(96, 192) # 256px frame, feet anchored
	spr.z_index = _depth_z((b["pos"] as Vector2).y)
	spr.visible = progression.player_pos.distance_squared_to(b["pos"]) <= 1700.0 * 1700.0
	if float(b.get("flash", 0.0)) > 0.0:
		spr.modulate = Color(2, 2, 2)
	elif not b.get("alive", false):
		spr.modulate = Color(0.72, 0.72, 0.78, 0.92)
	elif bool(b.get("echo", false)):
		spr.modulate = Color(0.75, 0.85, 1.0, 0.85)
	else:
		spr.modulate = Color.WHITE


func _p17_warden_signature(key: String, phase: int) -> bool:
	var b: Dictionary = fr_wardens.get(key, {})
	if b.is_empty() or not b.get("alive", false) or phase < 1 or phase > 3:
		return false
	var done: Dictionary = b.get("sig_done", {})
	if done.has(phase):
		return false
	done[phase] = true
	b["sig_done"] = done
	b["sig_count"] = int(b.get("sig_count", 0)) + 1
	b["sig_timer"] = 1.15
	b["state"] = "signature"
	b["timer"] = 0.75
	b["cooldown"] = maxf(float(b.get("cooldown", 0.0)), 1.35)
	var def: Dictionary = FR_WARDENS[key]
	var arena: Rect2 = def["arena"]
	var bpos: Vector2 = b["pos"]
	var p := progression.player_pos
	var dmg := int(BM_DEFS[key]["dmg"]) + (phase - 1) * 4
	var col: Color = BM_DEFS[key]["color"]
	match key:
		"nebula": # mirror blink: warden swaps side, star cross marks hero
			b["pos"] = Vector2(clampf(2.0 * p.x - bpos.x, arena.position.x + 50, arena.position.x + arena.size.x - 50), clampf(bpos.y, arena.position.y + 50, arena.position.y + arena.size.y - 50))
			_bm_zone(p, 0, Rect2(p.x - 260, p.y - 34, 520, 68), 1.0, dmg, col)
			_bm_zone(p, 0, Rect2(p.x - 34, p.y - 220, 68, 440), 1.2, dmg, col)
			_popup("حارس السديم — قفزة المرآة!")
		"salt": # crystal shell bursts in a full radial volley
			for i in range(12):
				var dir := Vector2.from_angle(TAU * float(i) / 12.0 + float(phase) * 0.22)
				projectiles.append({"pos": bpos + Vector2(0, -54), "vel": dir * 235.0, "poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", bpos, 1.0, 3950), "dmg": dmg - 6, "acc": int(def["acc"]), "life": 3.2, "poison": false})
			_bm_zone(bpos, 150.0, Rect2(), 1.05, dmg, col)
			_popup("أمير الملح — انفجار القشرة!")
		"reed": # flood lanes rise from the three bait pools
			for o in fr_weak_objects.get(key, []):
				_bm_zone(o["pos"], 0, Rect2((o["pos"] as Vector2).x - 42, arena.position.y + 30, 84, arena.size.y - 60), 1.0, dmg, col)
			_bm_zone(p, 76.0, Rect2(), 1.25, dmg, col)
			_popup("سيّدة القصب — فيضان الأحواض!")
		"anvil": # forge leap: marked slam, warden lands beside the mark
			_bm_zone(p, 112.0, Rect2(), 1.05, dmg + 6, col)
			b["pos"] = Vector2(clampf(p.x + 118.0, arena.position.x + 50, arena.position.x + arena.size.x - 50), clampf(p.y, arena.position.y + 50, arena.position.y + arena.size.y - 50))
			_popup("حدّاد القمم — قفزة السندان!")
		"canyon": # ink echoes fire from every contract desk/well
			for o in fr_weak_objects.get(key, []):
				var from: Vector2 = o["pos"]
				_bm_zone(from, 72.0, Rect2(), 0.95, dmg, col)
				projectiles.append({"pos": from + Vector2(0, -40), "vel": (p - from).normalized() * 285.0, "poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", from, 1.0, 3950), "dmg": dmg - 5, "acc": int(def["acc"]), "life": 3.0, "poison": false})
			_popup("كاتب الآبار — صدى الحبر!")
		"balcony": # cold seats fall while the balcony wind shoves the hero
			for o in fr_weak_objects.get(key, []):
				_bm_zone(o["pos"], 86.0, Rect2(), 1.0, dmg, col)
			_bm_zone(p, 82.0, Rect2(), 1.2, dmg, col)
			if dodge_timer <= 0.0:
				progression.player_pos.x = clampf(progression.player_pos.x + (72.0 if phase % 2 == 1 else -72.0), arena.position.x + 30, arena.position.x + arena.size.x - 30)
			_popup("حارس الشرفة — سقوط المقاعد!")
		"drowned": # lightning rails cross at the hero, rods answer
			_bm_zone(p, 0, Rect2(arena.position.x + 25, p.y - 30, arena.size.x - 50, 60), 1.0, dmg, col)
			_bm_zone(p, 0, Rect2(p.x - 30, arena.position.y + 25, 60, arena.size.y - 50), 1.22, dmg, col)
			for o in fr_weak_objects.get(key, []):
				_bm_zone(o["pos"], 64.0, Rect2(), 1.35, dmg, col)
			_popup("قاضي المدّ — قضبان البرق!")
		"waste_deep": # root grasp predicts the hero's facing
			_bm_zone(p, 88.0, Rect2(), 0.95, dmg, col)
			_bm_zone(p + hero_facing * 145.0, 88.0, Rect2(), 1.18, dmg, col)
			for i in range(4):
				var a := TAU * float(i) / 4.0 + float(phase) * 0.6
				_bm_zone(bpos + Vector2(cos(a), sin(a)) * 185.0, 62.0, Rect2(), 1.3, dmg, col)
			_popup("جذر البوار — قبضة الجذور!")
	_p17_sync_warden(key)
	play_sfx("boss_intro", true)
	return true


func _hubfix_tick() -> void:
	if not hubfix_done:
		_hubfix_once()
	# هجوم icon clearly visible; ضربة الحديد icon = equipped weapon
	_hubfix_icon("attack", 72.0, 1.65)
	var heavy_ic := _hubfix_icon("heavy", 74.0, 1.55)
	if heavy_ic:
		var wp := _weapon_icon_path(progression.equipped_weapon)
		if not heavy_ic.texture or heavy_ic.texture.resource_path != wp:
			heavy_ic.texture = _tex(wp)
	# floating grey icon below تبديل was the status weapon icon: removed
	# (weapon name is in the card text; heavy button carries the icon)
	if hud_weapon_icon:
		hud_weapon_icon.visible = false
	# duplicate كتاب: drawer tome hidden (quick-bar slot + long-press picker)
	if touch_buttons.has("tome"):
		(touch_buttons["tome"] as Button).visible = false
	# ×0 badge: hidden at zero, never overlapping the كتاب icon/label
	if pol2_tome_badge:
		pol2_tome_badge.visible = progression.count(progression.equipped_tome) > 0
	# bonus pill tracks its label
	if hubfix_bonus_pill and idea_bonus_label:
		hubfix_bonus_pill.visible = idea_bonus_label.visible and game_started
		hubfix_bonus_pill.position = Vector2(592, 7)
	# تفاعل icon: lantern medallion read as a padlock — board icon instead
	var interact_ic := _hubfix_icon("interact", 52.0, 0.55 if fx_interact_locked else 1.35)
	if interact_ic and (not interact_ic.texture or "btv_icon_board" not in interact_ic.texture.resource_path):
		interact_ic.texture = _tex("res://assets/sprites/btv_icon_board_v04.png")
	# safe hub: no padlock badge on تفاعل (dim only); outside hub _fx_ rules
	var in_hub := progression.player_pos.x < HUB_X and progression.player_pos.y >= 0.0 and progression.player_pos.y < 900.0
	if in_hub:
		if fx_lock and is_instance_valid(fx_lock):
			fx_lock.visible = false
		if touch_buttons.has("interact"):
			var ib := touch_buttons["interact"] as Button
			if is_instance_valid(ib) and not ib.is_pressed():
				ib.modulate.a = 0.62 if fx_interact_locked else 0.95
	# blue-robed NPC (شُعَاع): smaller than hero frame, smooth outline
	if hubfix_shuaa_entry.is_empty(): # P3-4: find once, not full prop scan per frame
		for entry in prop_sprites:
			var sv: Variant = entry["spr"]
			var sp := sv as Sprite2D if sv and is_instance_valid(sv) else null
			if sp and sp.texture and "btv_npc_shuaa" in sp.texture.resource_path:
				hubfix_shuaa_entry = entry
				break
	if not hubfix_shuaa_entry.is_empty():
		var spr_v: Variant = hubfix_shuaa_entry["spr"]
		var spr := spr_v as Sprite2D if spr_v and is_instance_valid(spr_v) else null
		if spr:
			spr.scale = Vector2(0.54, 0.54)
			spr.position = (hubfix_shuaa_entry["pos"] as Vector2) - Vector2(64, 192) * 0.54
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			spr.modulate = Color(0.94, 0.96, 1.02, spr.modulate.a)
	# character contact shadows a touch deeper (hero + NPC/mob pool)
	if fr_hero_shadow:
		fr_hero_shadow.color = Color(0, 0, 0, 0.32)
	if not hubfix_shadow_color_done: # P3-4: once; new shadows spawn at final color
		hubfix_shadow_color_done = true
		for key in vfq_shadows:
			var sh_v: Variant = vfq_shadows[key]
			if sh_v and is_instance_valid(sh_v):
				(sh_v as Polygon2D).color = Color(0, 0, 0, 0.38)
	# safe hub guard (P0-2): only a monster whose SPAWN is inside the hub
	# rectangle is clamped to the hub edge. Foreign-region monsters are
	# never moved and m["spawn"] is never overwritten — the leash code in
	# _update_monster returns them to their own spawn. (Old guard dragged
	# 22 desert/ruins/waste spawns into an x=980 starter-valley column.)
	# P3-4: guard scan only matters when hero can see the hub.
	if progression.player_pos.x > HUB_X + 1200.0 or progression.player_pos.y < -700.0 or progression.player_pos.y > 1600.0:
		return
	for m in monsters:
		if not m.get("alive", false):
			continue
		var mp: Vector2 = m["pos"]
		var sp2: Vector2 = m["spawn"]
		var spawn_in_hub := sp2.x >= -20.0 and sp2.x < HUB_X + 20.0 and sp2.y > -20.0 and sp2.y < 920.0
		if spawn_in_hub and mp.x >= -20.0 and mp.x < HUB_X + 20.0 and mp.y > -20.0 and mp.y < 920.0:
			m["pos"] = Vector2(HUB_X + 20.0, clampf(mp.y, 40.0, 860.0))
			m["state"] = "idle"
			hubfix_relocated += 1
			_sync_monster(m)


func _lt_set_active(on: bool) -> void:
	lt_active = on
	if lt_dim: lt_dim.visible = on
	if lt_backing: lt_backing.visible = on
	if lt_particles: lt_particles.emitting = on
	if fr_title_art: fr_title_art.visible = false # live world replaces key art
	if not on:
		# Restore gameplay state exactly: camera, mobs, NPC sprites.
		if camera:
			camera.zoom = Vector2(1.5, 1.5)
			camera.position = progression.player_pos
		for m in monsters:
			if m.get("alive", false) and not m.get("boss", false):
				m["pos"] = m["spawn"]
				_sync_monster(m)
		for spr in lt_npc_base:
			if is_instance_valid(spr):
				(spr as Sprite2D).position = lt_npc_base[spr]


func _lt_tick() -> void:
	var delta := get_process_delta_time()
	if not title_panel or not hud_layer or not camera:
		return
	if not lt_done:
		_lt_once()
	var on: bool = title_panel.visible and not game_started and not paused
	if on != lt_active:
		_lt_set_active(on)
	if not on:
		return
	lt_time += delta
	# Keep dim/backing under title controls, key art hidden.
	hud_layer.move_child(lt_dim, title_panel.get_index() + 1)
	hud_layer.move_child(lt_backing, title_panel.get_index() + 2)
	if fr_title_art: fr_title_art.visible = false
	if idea_pips: idea_pips.visible = false # HUD leak on title
	if idea_bonus_label: idea_bonus_label.visible = false
	# Slow cinematic pan around the hub plaza + market (24s ellipse).
	var a := lt_time * TAU / 24.0
	camera.zoom = Vector2(1.28, 1.28)
	camera.position = lt_cam_center + Vector2(cos(a) * 190.0, sin(a) * 78.0)
	if lt_particles:
		lt_particles.position = camera.position
	# Hero idle breathing bob (feet stay on contact shadow).
	if hero and is_instance_valid(hero):
		hero.position.y += sin(lt_time * 2.2) * 1.6
	# NPC idle bob (hub NPCs only, base positions restored on exit).
	for entry in prop_sprites:
		var spr = entry.get("spr")
		if is_instance_valid(spr) and spr is Sprite2D and spr.texture:
			if "btv_npc_" in spr.texture.resource_path:
				if not lt_npc_base.has(spr):
					lt_npc_base[spr] = spr.position
				spr.position = (lt_npc_base[spr] as Vector2) + Vector2(0, sin(lt_time * 2.0 + float(spr.get_instance_id() % 7)) * 2.0)
	# Valley mobs wander around spawn (visible life, no combat/AI).
	var mi := 0
	for m in monsters:
		mi += 1
		if not m.get("alive", false) or m.get("boss", false):
			continue
		var sp: Vector2 = m["spawn"]
		if sp.x < 820.0 or sp.x > 1750.0 or sp.y < 0.0 or sp.y > 900.0:
			continue
		m["pos"] = sp + Vector2(sin(lt_time * 0.35 + float(mi) * 1.7) * 38.0, cos(lt_time * 0.27 + float(mi) * 2.3) * 24.0)
		_sync_monster(m)


func _bm_active() -> Array:
	if boss_active and boss.get("alive", false): return ["bridge", boss["pos"]]
	if ra_boss_active != "" and ra_bosses.get(ra_boss_active, {}).get("alive", false): return [ra_boss_active, ra_bosses[ra_boss_active]["pos"]]
	if rb_boss_active != "" and rb_bosses.get(rb_boss_active, {}).get("alive", false): return [rb_boss_active, rb_bosses[rb_boss_active]["pos"]]
	if rc_boss_active != "" and rc_bosses.get(rc_boss_active, {}).get("alive", false): return [rc_boss_active, rc_bosses[rc_boss_active]["pos"]]
	if fr_warden_active != "" and fr_wardens.get(fr_warden_active, {}).get("alive", false): return [fr_warden_active, fr_wardens[fr_warden_active]["pos"]]
	if not vt_boss.is_empty() and vt_boss.get("alive", false) and vt_floor >= 6:
		return ["proud" if vt_floor == 6 else "qabid", vt_boss["pos"]]
	return ["", Vector2.ZERO]


func _bm_zone(pos: Vector2, radius: float, rect: Rect2, delay: float, dmg: int, color: Color) -> void:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	if rect.size != Vector2.ZERO:
		pts = PackedVector2Array([rect.position, rect.position + Vector2(rect.size.x, 0), rect.position + rect.size, rect.position + Vector2(0, rect.size.y)])
	else:
		for i in range(24):
			var a := TAU * float(i) / 24.0
			pts.append(pos + Vector2(cos(a), sin(a) * 0.72) * radius)
	poly.polygon = pts
	poly.color = color
	poly.z_index = 3900
	add_child(poly)
	bm_zones.append({"poly": poly, "pos": pos, "radius": radius, "rect": rect, "timer": delay, "dmg": dmg, "hit": false})


func _bm_clear() -> void:
	for z in bm_zones:
		if is_instance_valid(z.get("poly")): (z["poly"] as Polygon2D).queue_free()
	bm_zones.clear()


func _bm_punish(key: String) -> void:
	# Reward clean dodge cycles: brief stagger window every 3rd pattern.
	if bm_step % 3 != 0: return
	var b: Dictionary = {}
	if key == "bridge": b = boss
	elif ra_bosses.has(key): b = ra_bosses[key]
	elif rb_bosses.has(key): b = rb_bosses[key]
	elif rc_bosses.has(key): b = rc_bosses[key]
	elif fr_wardens.has(key): b = fr_wardens[key]
	elif not vt_boss.is_empty(): b = vt_boss
	if not b.is_empty() and b.get("alive", false):
		b["stagger"] = maxf(float(b.get("stagger", 0.0)), 1.2)
		_floater("نافذة عقاب! اضرب الآن!", b["pos"], Color("#6FC7E8"))


func _bm_spawn(key: String, bpos: Vector2) -> void:
	var def: Dictionary = BM_DEFS[key]
	var dmg := int(def["dmg"])
	var col: Color = def["color"]
	var p := progression.player_pos
	bm_step += 1
	var s := bm_step
	match key:
		"bridge": # alternating tolling lanes with one safe gap row
			for i in range(4):
				if i == s % 4: continue
				_bm_zone(bpos, 0, Rect2(bpos.x - 280, bpos.y - 240 + i * 120, 560, 74), 1.0, dmg, col)
		"nassaj": # shrinking shadow ring: hazard everywhere except centre gap near braziers -> ring of circles around hero
			for i in range(8):
				var a := TAU * float(i) / 8.0 + float(s) * 0.4
				_bm_zone(p + Vector2(cos(a), sin(a)) * 150.0, 78.0, Rect2(), 1.1, dmg, col)
		"ghawwas": # expanding tide rings with rotating gap
			for ring in range(3):
				for i in range(10):
					if i == (s + ring) % 10: continue
					var a2 := TAU * float(i) / 10.0
					_bm_zone(bpos + Vector2(cos(a2), sin(a2) * 0.8) * (110.0 + ring * 95.0), 52.0, Rect2(), 0.8 + ring * 0.45, dmg, col)
		"marid": # heat lanes diagonal, alternating
			for i in range(5):
				if i % 2 == s % 2: continue
				_bm_zone(bpos, 0, Rect2(bpos.x - 300 + i * 120, bpos.y - 260, 70, 520), 1.0, dmg, col)
		"banna": # checkerboard falling anvils
			for gx in range(4):
				for gy in range(4):
					if (gx + gy) % 2 != s % 2: continue
					_bm_zone(bpos + Vector2(-210 + gx * 140, -180 + gy * 120), 58.0, Rect2(), 1.1, dmg, col)
		"katib": # rotating contract lines (cross at step angle)
			var ang := float(s) * PI / 4.0
			for i in range(7):
				var off := -240.0 + i * 80.0
				_bm_zone(bpos + Vector2(cos(ang), sin(ang)) * off, 44.0, Rect2(), 1.0, dmg, col)
				_bm_zone(bpos + Vector2(-sin(ang), cos(ang)) * off, 44.0, Rect2(), 1.25, dmg, col)
		"seventh": # throne decree: cross + radial shards with gap
			for i in range(12):
				if i == s % 12: continue
				var a3 := TAU * float(i) / 12.0
				_bm_zone(bpos + Vector2(cos(a3), sin(a3) * 0.8) * 190.0, 56.0, Rect2(), 1.1, dmg, col)
			_bm_zone(p, 70.0, Rect2(), 1.4, dmg, col)
		"rootheart": # root lanes crawling from edges
			for i in range(4):
				_bm_zone(bpos, 0, Rect2(bpos.x - 280, bpos.y - 240 + i * 130, 560, 54), 0.7 + i * 0.35, dmg, col)
		"proud": # mirror shards burst around hero in sequence
			for i in range(6):
				var a4 := TAU * float(i) / 6.0 + float(s)
				_bm_zone(p + Vector2(cos(a4), sin(a4)) * 120.0, 62.0, Rect2(), 0.7 + i * 0.18, dmg, col)
		"qabid": # ember rain + vacuum pull handled in tick
			for i in range(9):
				_bm_zone(p + Vector2(rng.randf_range(-260, 260), rng.randf_range(-200, 200)), 58.0, Rect2(), 1.0 + float(i % 3) * 0.3, dmg, col)
		"nebula": # constellation starfall sequential
			for i in range(7):
				_bm_zone(bpos + Vector2(-240 + i * 80, sin(float(i + s)) * 150.0), 60.0, Rect2(), 0.6 + i * 0.22, dmg, col)
		"salt": # salt spikes alternating rows
			for gx2 in range(5):
				for gy2 in range(3):
					if (gx2 + s) % 2 == 0 and gy2 == 1: continue
					_bm_zone(bpos + Vector2(-240 + gx2 * 120, -160 + gy2 * 150), 54.0, Rect2(), 1.0, dmg, col)
		"reed": # flood wave sweeping lane with gap
			for i in range(5):
				if i == s % 5: continue
				_bm_zone(bpos, 0, Rect2(bpos.x - 280 + i * 112, bpos.y - 260, 84, 520), 0.8 + i * 0.25, dmg, col)
		"anvil": # forge hammer intersecting lines
			_bm_zone(bpos, 0, Rect2(bpos.x - 280, p.y - 36, 560, 72), 1.0, dmg, col)
			_bm_zone(bpos, 0, Rect2(p.x - 36, bpos.y - 260, 72, 520), 1.3, dmg, col)
			for i in range(5):
				_bm_zone(bpos + Vector2(-200 + i * 100, -160 + i * 80), 48.0, Rect2(), 1.55, dmg, col)
		"canyon": # echo wells: blast where hero stood
			var bm_pi := 0
			while bm_pi < bm_past_pos.size():
				_bm_zone(bm_past_pos[bm_pi], 74.0, Rect2(), 0.9, dmg, col)
				bm_pi += 30
			_bm_zone(p, 74.0, Rect2(), 1.2, dmg, col)
			if bm_past_pos.size() < 60: # sparse history still telegraphs a full pattern
				_bm_zone(p + Vector2(-150, 0), 74.0, Rect2(), 1.05, dmg, col)
				_bm_zone(p + Vector2(150, 0), 74.0, Rect2(), 1.35, dmg, col)
		"balcony": # wind gust + falling shards
			bm_wind_dir = Vector2.RIGHT if s % 2 == 0 else Vector2.LEFT
			for i in range(8):
				_bm_zone(p + Vector2(rng.randf_range(-280, 280), rng.randf_range(-220, 220)), 56.0, Rect2(), 1.0, dmg, col)
			_popup("ريح الشرفة تدفعك %s!" % ("شرقًا" if bm_wind_dir.x > 0 else "غربًا"))
		"drowned": # contracting judgement rings (reverse tide)
			for ring2 in range(3):
				for i in range(10):
					if i == (s + ring2 * 3) % 10: continue
					var a5 := TAU * float(i) / 10.0
					_bm_zone(bpos + Vector2(cos(a5), sin(a5) * 0.8) * (300.0 - ring2 * 85.0), 52.0, Rect2(), 0.7 + ring2 * 0.5, dmg, col)
		"waste_deep": # root grasp at hero + predicted position
			_bm_zone(p, 82.0, Rect2(), 0.9, dmg, col)
			_bm_zone(p + hero_facing * 130.0, 82.0, Rect2(), 1.15, dmg, col)
			for i in range(4):
				var a6 := TAU * float(i) / 4.0 + float(s) * 0.7
				_bm_zone(bpos + Vector2(cos(a6), sin(a6)) * 200.0, 64.0, Rect2(), 1.3, dmg, col)
	# P2-7 NG+: rebirth cycles add a NEW pattern layer (echo ring + cross
	# lanes at step angle), not only bigger numbers. Telegraphs stay fair.
	if progression.rebirth_cycle >= 1:
		var ng_ang := float(s) * PI / 5.0
		for i in range(10):
			if i == s % 10: continue
			var na := TAU * float(i) / 10.0 + ng_ang
			_bm_zone(bpos + Vector2(cos(na), sin(na) * 0.8) * 240.0, 50.0, Rect2(), 1.5, dmg, col)
		_bm_zone(p + hero_facing * 160.0, 66.0, Rect2(), 1.7, dmg, col)
	play_sfx("boss_intro", true)
