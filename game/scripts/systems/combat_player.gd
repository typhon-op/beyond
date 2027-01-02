extends "res://scripts/systems/mobs_bosses.gd"

## Beyond the Veil — hero combat, staff/tomes, fight animation, combo.
## P3-5 module split: part of one inheritance chain (state_data -> ... -> save_title_flow -> main.gd).
## Shared state lives in state_data.gd; callees are always in this or an earlier file.




func _add_monster(type_id: String, pos: Vector2) -> void:
	var t: Dictionary = MONSTER_TYPES[type_id]
	var mon_file: String = {"crawler": "jamra_zahifa", "dancer": "raqis_aldukhan", "blower": "nafikh_aljamr"}.get(type_id, type_id) # P1-7: every other mob owns its sprite set
	var poly := _sprite("res://assets/sprites/btv_mon_%s_idle_v01.png" % mon_file, pos)
	var bar_bg := _rect(pos + Vector2(-24, -t["size"].y - 12), Vector2(48, 6), Color("#1B1E24"))
	var bar := _rect(pos + Vector2(-24, -t["size"].y - 12), Vector2(48, 6), Color("#C0392B"))
	monsters.append({"type": type_id, "pos": pos, "spawn": pos, "poly": poly,
		"bar": bar, "bar_bg": bar_bg, "hp": int(round(int(t["hp"]) * (1.0 + 0.6 * progression.rebirth_cycle))), "max_hp": int(round(int(t["hp"]) * (1.0 + 0.6 * progression.rebirth_cycle))), "shield": int(t["shield"]),
		"alive": true, "state": "idle", "timer": 0.0, "cooldown": 0.0, "respawn": 0.0,
		"stun": 0.0, "stun_immune": 0.0, "stagger": 0.0,
		"buildup": {"blunt": 0.0, "slashing": 0.0, "piercing": 0.0},
		"buildup_idle": 99.0, "poison_stacks": 0, "poison_timer": 0.0, "poison_tick": 0.0,
		"strafe_dir": 1.0, "dash_dir": Vector2.ZERO, "flash": 0.0, "file": mon_file, "prev_pos": pos, "face_left": false,
		"element": _st_monster_element(type_id), "elem_buildup": {}, "elem_status": {},
		"elem_idle": 99.0, "last_hit_magic": false, "poison_tick_dmg": 0.0,
		"summon_cd": 0.0, "summoned_refs": [], "trick_fired": false})


# ---------- combat ----------
func weapon() -> Dictionary:
	if not WEAPONS.has(progression.equipped_weapon) or progression.count(progression.equipped_weapon) <= 0:
		if progression.count("wpn_cold_hammer") <= 0:
			progression.add_item("wpn_cold_hammer", 1)
		progression.equipped_weapon = "wpn_cold_hammer"
	return WEAPONS[progression.equipped_weapon]


func hero_damage() -> int: # expected raw (pre-mitigation) for HUD/tests
	if String(weapon().get("type", "")) == "magic":
		return int(round((_st_cast_raw(progression.equipped_tome) + float(progression.stat_value("spirit")) * 0.5) * progression.set_damage_mult())) + _p2_socket_dmg() # set bonus dmg
	var tier := clampi(int(progression.upgrades.get(progression.equipped_weapon, 0)), 0, 10)
	var mult: float = 1.0 + [0.0,0.08,0.16,0.25,0.35,0.50,0.58,0.66,0.75,0.85,0.96][tier] # Stage6 D2 +6..+10 real
	var mark := 1.15 if progression.endgame_path == "FALLEN" else 1.0
	# D2 + slice A: weapon damage scales with the derived class's stat
	# (+0.5/point; fortune caps at 25 so seal_scribe gets +1.0/point).
	# Was strength-only, then marksmanship for bows; now duelist=agility,
	# seal_scribe=fortune, anvil_warden=vitality, warrior=strength.
	var stat_id := String(progression.CLASS_DEFS.get(hero_class(), {}).get("stat", "strength"))
	var per_point := 1.0 if stat_id == "fortune" else 0.5
	var class_stat := float(progression.stat_value(stat_id)) * per_point
	return int(round((float(weapon()["dmg"]) + progression.strength() * 0.6 + class_stat) * mult * mark * cf_swing_mult * progression.set_damage_mult())) + _p2_socket_dmg() # set bonus dmg


func hit_chance(acc: int, eva: int) -> int:
	return clampi(75 + 2 * (acc - eva), 50, 95)


func mitigate(raw: float, defence: int) -> int:
	return maxi(1, int(round(raw * 50.0 / (50.0 + float(defence)))))


func _p23_maybe_summon(m: Dictionary, summon_type: String) -> void:
	if _p23_trick(m) != "summoner" or float(m.get("summon_cd", 0.0)) > 0.0:
		return
	var refs: Array = m.get("summoned_refs", [])
	refs = refs.filter(func(r): return is_instance_valid(r) and r.get("alive", false))
	m["summoned_refs"] = refs
	if refs.size() >= 2:
		return
	m["summon_cd"] = 12.0
	_add_monster(summon_type, m["pos"] + Vector2(70, 40))
	var s: Dictionary = monsters[monsters.size() - 1]
	s["summoned"] = true
	refs.append(s)
	_floater("استدعى %s!" % MONSTER_TYPES[summon_type]["name_ar"], m["pos"], Color("#8C7AB8"))


func try_dodge() -> bool:
	if hero_dead or paused:
		return false
	if dodge_cooldown > 0.0:
		idea_dodge_buffer = 0.18 # controls: input buffering (Wyatt responsiveness)
		return false
	if String(weapon().get("type", "")) == "magic":
		attack_timer = 0.0 # dodge cancels cast recovery
		st_cast_root = 0.0
	play_sfx("dodge")
	dodge_timer = DODGE_TIME
	dodge_cooldown = DODGE_COOLDOWN * progression.dodge_cooldown_mult() # S03 armor weight
	dodge_dir = stick_vector.normalized() if stick_active and stick_vector.length() > 0.15 else hero_facing # dodge toward stick
	_fa_start_dodge()
	idea_perfect_done = false
	_v01_event("dodge")
	return true


func try_heavy() -> bool:
	if hero_dead or paused:
		heavy_buffer = 0.0
		return false
	if meter < 100.0 or heavy_windup >= 0.0:
		heavy_buffer = 0.15 # K01 buffer
		return false
	heavy_windup = 0.35
	_fa_start_heavy_windup()
	_v01_event("heavy")
	return true

# S05 class follows weapon
func hero_class() -> String:
	var w := weapon()
	return progression.class_for_weapon(String(w.get("type", "")), bool(w.get("ranged", false)))

# ---------- P0-5 heavy tutorial (before first shielded mob) ----------
func _p05_show_heavy_tutorial() -> void:
	if heavy_tutorial_shown:
		return
	heavy_tutorial_shown = true
	shield_hint_shown = true
	if heavy_tutorial_card == null or not is_instance_valid(heavy_tutorial_card):
		heavy_tutorial_card = _make_panel(hud_layer, Vector2(400, 110), Vector2(800, 160))
		heavy_tutorial_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := Label.new()
		l.position = Vector2(30, 18)
		l.size = Vector2(740, 130)
		l.layout_direction = Control.LAYOUT_DIRECTION_LTR # manual layout; Arabic right-aligned
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 25)
		l.add_theme_color_override("font_color", Color("#D8D2C4"))
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.text = "ضربة الحديد تحطّم الدرع\nالدرع العنصري يمتصّ الضربات العادية. اضرب العدو لتعبئة عداد الحديد، وعند امتلائه اضغط «ضربة الحديد» لتحطيم درعه."
		heavy_tutorial_card.add_child(l)
	heavy_tutorial_card.visible = true
	heavy_tutorial_timer = 8.0
	play_sfx("ui_click")


func _p05_tick(delta: float) -> void:
	if heavy_tutorial_timer > 0.0:
		heavy_tutorial_timer -= delta
		if heavy_tutorial_timer <= 0.0 and heavy_tutorial_card:
			heavy_tutorial_card.visible = false
	if heavy_tutorial_shown:
		return
	if int(progression.kills.get("blower", 0)) > 0:
		heavy_tutorial_shown = true # returning player already knows
		return
	# Backup trigger for players who skip the sword craft: teach on
	# approach, well outside the blower's 240px aggro range.
	for m in monsters:
		if m["alive"] and int(m["shield"]) > 0 and progression.player_pos.distance_to(m["pos"]) <= 430.0:
			_p05_show_heavy_tutorial()
			return


# ---------- V01 first ten minutes: teach by doing, one short chip ----------
const V01_TEXTS := ["حرّك العصا للمشي", "اضرب عدوًّا بزر الهجوم", "تفادَ بزر التفادي", "تفادَ لحظة وصول الضربة: تفادٍ مثالي", "املأ عداد الحديد واضغط ضربة الحديد", "رقِّ سلاحك عند السندان"]
const V01_EVENTS := ["move", "attack", "dodge", "perfect", "heavy", "upgrade"]

func _v01_reset() -> void:
	v01_step = -1; v01_move_acc = 0.0; v01_step_t = 0.0
	if v01_chip: v01_chip.visible = false

func _v01_start() -> void:
	# Fresh hero only; returning players are never re-taught.
	var total_kills := 0
	for k in progression.kills: total_kills += int(progression.kills[k])
	if total_kills > 0 or int(progression.upgrades.get(progression.equipped_weapon, 0)) > 0:
		v01_step = 6; return
	v01_step = 0; v01_move_acc = 0.0; v01_step_t = 0.0
	v01_last_pos = progression.player_pos
	_v01_show()

func _v01_show() -> void:
	if v01_step < 0 or v01_step >= 6:
		if v01_chip: v01_chip.visible = false
		return
	if v01_chip == null or not is_instance_valid(v01_chip):
		v01_chip = _make_panel(hud_layer, Vector2(500, 790), Vector2(600, 64))
		v01_label = Label.new()
		v01_label.position = Vector2(110, 12); v01_label.size = Vector2(470, 42)
		v01_label.layout_direction = Control.LAYOUT_DIRECTION_LTR
		v01_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v01_label.add_theme_font_size_override("font_size", 24)
		v01_label.add_theme_color_override("font_color", Color("#F2E8D5"))
		v01_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v01_chip.add_child(v01_label)
		var skip := Button.new()
		skip.text = "تخطّي"; skip.position = Vector2(12, 10); skip.size = Vector2(86, 44)
		_style_btn(skip, 20)
		skip.pressed.connect(func() -> void: v01_step = 6; _v01_show())
		v01_chip.add_child(skip)
	v01_label.text = "%d/6 · %s" % [v01_step + 1, V01_TEXTS[v01_step]]
	v01_chip.visible = true
	hud_layer.move_child(v01_chip, -1)

func _v01_event(ev: String) -> void:
	if v01_step >= 0 and v01_step < 6 and V01_EVENTS[v01_step] == ev:
		v01_step += 1; v01_step_t = 0.0; v01_move_acc = 0.0
		play_sfx("ui_click")
		_v01_show()

func _v01_tick(delta: float) -> void:
	if v01_step < 0 or v01_step >= 6:
		return
	v01_step_t += delta
	if v01_step == 0:
		var d := progression.player_pos.distance_to(v01_last_pos)
		if d < 60.0: v01_move_acc += d # ignore respawn teleports
		v01_last_pos = progression.player_pos
		if v01_move_acc >= 140.0:
			_v01_event("move"); return
	# Never a gate: a step the player ignores fades on its own.
	if v01_step_t > 150.0:
		v01_step += 1; v01_step_t = 0.0; _v01_show()

# V5: hazard pools were one sprite resized AFTER chunk registration,
# so the chunk manager overwrote the scale and pools rendered ~8px
# (invisible hazards). Tile 64px cells of the painted v05 variants,
# registered directly with correct scale/modulate in the spec.
func _v5_tile_pool(rect: Rect2, base: String, tint := Color.WHITE) -> void:
	var cx := rect.position.x
	while cx < rect.position.x + rect.size.x:
		var cy := rect.position.y
		while cy < rect.position.y + rect.size.y:
			var letter := "abcdefgh"[absi(int(cx / 64.0) * 7 + int(cy / 64.0) * 13) % 8]
			var path := "res://assets/sprites/btv_tile_%s_%s_v05.png" % [base, letter]
			var sp := Sprite2D.new()
			sp.texture = _tex(path)
			sp.centered = false
			sp.scale = Vector2(2.0, 2.0) # 32px v05 pool tile -> 64px cell
			sp.position = Vector2(cx, cy)
			sp.z_index = -60
			sp.modulate = tint
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			_mx_register_tile(path, sp)
			cy += 64.0
		cx += 64.0


func _ra_build_world() -> void:
	# forest tiles north
	for x in range(0, 2400, 64):
		for y in range(-900, 0, 64):
			var f := "btv_tile_web_ground_v01.png" if (x > 1700 and y > -720) else "btv_tile_forest_ground_%s_v01.png" % ("a" if (x / 64 + y / 64) % 2 == 0 else "b")
			_sprite("res://assets/sprites/" + f, Vector2(x, y), 2.0, -100)
	# marsh tiles south
	for x in range(0, 2400, 64):
		for y in range(900, 1800, 64):
			var f2 := "btv_tile_marsh_water_v01.png"
			if x < 1100: f2 = "btv_tile_marsh_mud_a_v01.png" if (x / 64 + y / 64) % 2 == 0 else "btv_tile_reed_bank_v01.png"
			elif x > 1700 and y > 1080: f2 = "btv_tile_marsh_water_v01.png"
			elif (x / 64 + y / 64) % 3 == 0: f2 = "btv_tile_copper_salt_ground_v01.png"
			_sprite("res://assets/sprites/" + f2, Vector2(x, y), 2.0, -100)
	for pool in ra_poison_pools:
		_v5_tile_pool(pool, "poison_pool")
	# shrines + props
	_vs_prop("btv_prop_flame_shrine_v01", ra_shrine_forest)
	_vs_prop("btv_prop_flame_shrine_v01", ra_shrine_marsh)
	for bp in [Vector2(1800, -650), Vector2(2200, -650), Vector2(1800, -250), Vector2(2200, -250)]:
		var spr := _sprite("res://assets/sprites/btv_prop_brazier_light_v01.png", bp - Vector2(32, 64), 2.0)
		spr.modulate = Color(0.45, 0.45, 0.5)
		ra_braziers.append({"pos": bp, "lit": false, "spr": spr})
	for bp2 in [Vector2(1820, 1180), Vector2(2180, 1180), Vector2(2000, 1560)]:
		var spr2 := _sprite("res://assets/sprites/btv_prop_copper_bell_v01.png", bp2 - Vector2(32, 64), 2.0)
		ra_bells.append({"pos": bp2, "spr": spr2, "cd": 0.0})
	# nodes
	for p in [Vector2(600, -650), Vector2(950, -250), Vector2(1350, -600), Vector2(1550, -200)]:
		_add_node("node_darkwood", p)
	for p in [Vector2(750, -450), Vector2(1250, -750), Vector2(1500, -420)]:
		_add_node("node_poison_herb", p)
	for p in [Vector2(650, 1200), Vector2(1050, 1500), Vector2(1450, 1250), Vector2(1550, 1600)]:
		_add_node("node_salted_copper", p)
	for p in [Vector2(550, 1450), Vector2(900, 1100), Vector2(1300, 1550)]:
		_add_node("node_reed", p)
	# monsters forest
	for p in [Vector2(800, -550), Vector2(1100, -300), Vector2(1400, -650)]:
		_add_monster("ayn_alzill", p)
	for p in [Vector2(1000, -600), Vector2(1300, -250), Vector2(1600, -500)]:
		_add_monster("nasij_saghir", p)
	for p in [Vector2(700, -250), Vector2(1450, -350)]:
		_add_monster("difdaa_alatma", p)
	_add_monster("haris_alsitar", Vector2(1650, -450))
	# monsters marsh
	for p in [Vector2(800, 1250), Vector2(1200, 1400), Vector2(1500, 1200)]:
		_add_monster("ghatis_saghir", p)
	for p in [Vector2(950, 1550), Vector2(1400, 1500)]:
		_add_monster("saratan_alnuhas", p)
	for p in [Vector2(1100, 1200), Vector2(1550, 1400)]:
		_add_monster("sayyad_alqasab", p)
	_add_monster("wahsh_altin", Vector2(1600, 1350))
	# darkness overlay follows hero (forest)
	ra_dark_overlay = _rect(Vector2.ZERO, Vector2(2400, 1400), Color(0.02, 0.03, 0.06, 0.0))
	ra_dark_overlay.z_index = 150 # above ground, below every entity (depth band starts 200)
	_ra_boss_reset_all()


func _rb_build_world() -> void:
	# desert west strip
	for x in range(-1200, 0, 64):
		for y in range(-900, 1800, 64):
			var f := "btv_tile_sand_%s_v01.png" % ("a" if (x / 64 + y / 64) % 2 == 0 else "b")
			if (x / 64 + y / 64) % 7 == 0: f = "btv_tile_sand_cracked_v01.png"
			_sprite("res://assets/sprites/" + f, Vector2(x, y), 2.0, -100)
	# heights north
	for x in range(-1200, 2400, 64):
		for y in range(-1800, -900, 64):
			var f2 := "btv_tile_snow_a_v01.png"
			if x > 1700 and y > -1620: f2 = "btv_tile_forge_floor_v01.png"
			elif x > 300: f2 = "btv_tile_ice_a_v01.png" if (x / 64 + y / 64) % 3 != 0 else "btv_tile_iron_stone_v01.png"
			elif (x / 64 + y / 64) % 4 == 0: f2 = "btv_tile_frost_rock_v01.png"
			_sprite("res://assets/sprites/" + f2, Vector2(x, y), 2.0, -100)
	for z in rb_shade_zones:
		_v5_tile_pool(z, "shade_pool")
	for z in rb_quicksand:
		_v5_tile_pool(z, "quicksand")
	for p in rb_mirage_pools:
		_sprite("res://assets/sprites/btv_tile_mirage_pool_v01.png", p - Vector2(64, 32), 4.0, -60)
	_vs_prop("btv_prop_flame_shrine_v01", rb_shrine_desert)
	_vs_prop("btv_prop_flame_shrine_v01", rb_shrine_heights)
	_vs_prop("btv_prop_old_well_v01", rb_well_pos)
	for p in [Vector2(-1050, 180), Vector2(-550, 180), Vector2(-1050, 720), Vector2(-550, 720)]:
		_vs_prop("btv_prop_shade_pillar_v01", p)
	for v in rb_vents:
		_vs_prop("btv_prop_forge_vent_v01", v)
	for p in [Vector2(1900, -1500), Vector2(2200, -1200)]:
		_vs_prop("btv_prop_iron_construct_v01", p)
	var npc1 := _vs_prop("btv_npc_shuaa_idle_v01", rb_npc_desert)
	npc1.modulate = Color(0.85, 0.75, 1.0)
	var npc2 := _vs_prop("btv_npc_qatir_idle_v01", rb_npc_heights)
	npc2.modulate = Color(0.8, 0.9, 1.0)
	for p in [Vector2(-1000, 100), Vector2(-600, 550), Vector2(-300, 1150), Vector2(-850, 1550)]:
		_add_node("node_sandglass", p)
	for p in [Vector2(-450, 300), Vector2(-750, 950), Vector2(-250, 1450)]:
		_add_node("node_desert_palm", p)
	for p in [Vector2(-650, 1250), Vector2(-350, 650)]:
		_add_node("node_salt_sahd", p)
	for p in [Vector2(500, -1200), Vector2(1000, -1550), Vector2(1500, -1150), Vector2(1650, -1600)]:
		_add_node("node_frost_iron", p)
	for p in [Vector2(650, -1500), Vector2(1250, -1100), Vector2(1550, -1450)]:
		_add_node("node_frost_pine", p)
	for p in [Vector2(850, -1300), Vector2(1400, -1650)]:
		_add_node("node_ice_crystal", p)
	for p in [Vector2(-500, 250), Vector2(-900, 700), Vector2(-400, 1250)]:
		_add_monster("sand_crawler", p)
	for p in [Vector2(-700, 500), Vector2(-300, 950)]:
		_add_monster("shade_thief", p)
	for p in [Vector2(-950, 300), Vector2(-550, 1450)]:
		_add_monster("heat_blower", p)
	_add_monster("bone_camel", Vector2(-650, 1650))
	for p in [Vector2(700, -1250), Vector2(1100, -1450), Vector2(1450, -1200)]:
		_add_monster("frost_wolf", p)
	for p in [Vector2(1300, -1600), Vector2(1650, -1300)]:
		_add_monster("foundry_guard", p)
	for p in [Vector2(950, -1650), Vector2(1550, -1550)]:
		_add_monster("ice_sculptor", p)
	_add_monster("iron_bear", Vector2(600, -1650))
	_rb_boss_reset_all()


func _rc_build_world() -> void:
	# ruins SW x[-2400,-1200) y[0,1800)
	for x in range(-2400, -1200, 64):
		for y in range(0, 1800, 64):
			var f := "btv_tile_drowned_stone_%s_v01.png" % ("a" if (x / 64 + y / 64) % 2 == 0 else "b")
			if _rc_in_water(Vector2(x + 32, y + 32)) and (x / 64 + y / 64) % 2 == 0:
				f = "btv_tile_drowned_water_v01.png"
			_sprite("res://assets/sprites/" + f, Vector2(x, y), 2.0, -100)
	# throne NW x[-2400,-1200) y[-1800,-900)
	for x in range(-2400, -1200, 64):
		for y in range(-1800, -900, 64):
			_sprite("res://assets/sprites/btv_tile_void_floor_%s_v01.png" % ("a" if (x / 64 + y / 64) % 2 == 0 else "b"), Vector2(x, y), 2.0, -100)
	# waste far west x[-3000,-2400)
	for x in range(-3000, -2400, 64):
		for y in range(-1800, 1800, 64):
			_sprite("res://assets/sprites/btv_tile_waste_ash_%s_v01.png" % ("a" if (x / 64 + y / 64) % 2 == 0 else "b"), Vector2(x, y), 2.0, -100)
	_vs_prop("btv_prop_flame_shrine_v01", rc_shrine_ruins)
	_vs_prop("btv_prop_flame_shrine_v01", rc_shrine_throne)
	_vs_prop("btv_prop_flame_shrine_v01", rc_shrine_waste)
	for p in [Vector2(-2200, 250), Vector2(-1600, 450), Vector2(-2100, 1450), Vector2(-1450, 1550)]:
		_vs_prop("btv_prop_archive_pillar_v01", p)
	for p in rc_rods:
		_vs_prop("btv_prop_lightning_rod_v01", p)
	_vs_prop("btv_prop_throne_v01", Vector2(-1800, -1500))
	_vs_prop("btv_prop_veil_crack_v01", Vector2(-1800, -1700))
	_vs_prop("btv_prop_seal_circle_v01", rc_seal_pos)
	for i in range(6):
		var sp := Vector2(-2050 + i * 100, -1420) if i < 3 else Vector2(-2050 + (i - 3) * 100, -1250)
		# seats flank arena; stored for weakness
		sp = [Vector2(-2020, -1500), Vector2(-2020, -1350), Vector2(-2020, -1200), Vector2(-1580, -1500), Vector2(-1580, -1350), Vector2(-1580, -1200)][i]
		var sspr := _vs_prop("btv_prop_cold_seat_v01", sp)
		rc_seats.append({"pos": sp, "hp": 150, "alive": true, "spr": sspr})
	var tree := _sprite("res://assets/sprites/btv_prop_tree_eternal_ash_v01.png", rc_tree_pos - Vector2(96, 256), 2.0)
	prop_sprites.append({"pos": rc_tree_pos, "spr": tree})
	_vs_prop("btv_prop_forge_v01", rc_root_forge)
	_vs_prop("btv_prop_root_heart_v01", Vector2(-2700, 650))
	for bp in [Vector2(-2900, 500), Vector2(-2500, 500), Vector2(-2700, 850)]:
		var bspr := _vs_prop("btv_prop_blue_flame_brazier_v01", bp)
		bspr.modulate = Color(0.45, 0.45, 0.5)
		rc_braziers.append({"pos": bp, "lit": false, "spr": bspr, "timer": 0.0})
	for p in [Vector2(-2000, 350), Vector2(-1550, 650), Vector2(-2150, 1300), Vector2(-1500, 1400)]:
		_add_node("node_storm_ore", p)
	for p in [Vector2(-2250, 600), Vector2(-1700, 250), Vector2(-1350, 1100)]:
		_add_node("node_drowned_wood", p)
	for p in [Vector2(-2200, -1150), Vector2(-1500, -1650), Vector2(-1350, -1250)]:
		_add_node("node_void_iron", p)
	for p in [Vector2(-2300, -1500), Vector2(-1400, -1000)]:
		_add_node("node_void_wood", p)
	for p in [Vector2(-2900, -800), Vector2(-2550, 1100), Vector2(-2850, 1500)]:
		_add_node("node_waste_ash", p)
	for p in [Vector2(-2050, 450), Vector2(-1600, 800), Vector2(-1900, 1400)]:
		_add_monster("shahid_alhibr", p)
	for p in [Vector2(-1750, 550), Vector2(-2200, 1050), Vector2(-1500, 1250)]:
		_add_monster("kalb_alahd", p)
	for p in [Vector2(-1950, 1000), Vector2(-1450, 750)]:
		_add_monster("thuban_albarq", p)
	_add_monster("haris_alarchive", Vector2(-1800, 1550))
	_add_monster("qadi_ghariq", Vector2(-2250, 1650))
	for p in [Vector2(-2100, -1100), Vector2(-1500, -1150)]:
		_add_monster("zill_al_arsh", p)
	_add_monster("haris_alfaragh", Vector2(-1650, -1600))
	for p in [Vector2(-1950, -1000), Vector2(-1400, -1450)]:
		_add_monster("hamsa_saghira", p)
	for p in [Vector2(-2850, -100), Vector2(-2550, 900)]:
		_add_monster("jidhr_jai", p)
	for p in [Vector2(-2750, 150), Vector2(-2600, -900)]:
		_add_monster("ramad_mashi", p)
	_add_monster("haris_albawwar", Vector2(-2800, 1250))
	_rc_boss_reset_all()


func _mx_scatter_monsters(type_id: String, center: Vector2, count: int, spread := 320.0) -> void:
	for i in range(count):
		_add_monster(type_id, _mx_scatter_pos(center, i + 7, spread))


func _mx_build_world() -> void:
	# outer band ground (chunk-culled tiles)
	_mx_fill_rect(Rect2(2400, -2700, 2400, 5400)) # east
	_mx_fill_rect(Rect2(-4200, -2700, 6600, 900)) # north
	_mx_fill_rect(Rect2(-4200, 1800, 6600, 900)) # south
	_mx_fill_rect(Rect2(-4200, -1800, 1200, 3600)) # west deep
	# worn paths (visual guides only, no gates)
	_mx_path_line(Vector2(600, 448), Vector2(1920, 448))
	_mx_path_line(Vector2(448, 448), ra_shrine_forest)
	_mx_path_line(Vector2(448, 448), ra_shrine_marsh)
	_mx_path_line(Vector2(448, 448), rb_shrine_desert)
	_mx_path_line(shrine_valley_pos, Vector2(4300, 450))
	_mx_path_line(ra_shrine_forest, Vector2(4500, -200))
	_mx_path_line(ra_shrine_marsh, Vector2(2000, 2400))
	_mx_path_line(rb_shrine_desert, Vector2(-300, 2500))
	_mx_path_line(rb_shrine_heights, Vector2(1200, -2500))
	_mx_path_line(rc_shrine_ruins, Vector2(-1400, 2400))
	_mx_path_line(rc_shrine_throne, Vector2(-1300, -2000))
	_mx_path_line(rc_shrine_waste, Vector2(-3200, 0))
	# hub densify: Ash Market stalls ring (props only) — wide ring south of
	# spawn so the hero is never hidden behind a stall on new game (shot cycle)
	for i in range(6):
		var ang := TAU * float(i) / 6.0
		# +24px stall row spacing (UI cleanup: south row down, spawn stays clear)
		var stall := _vs_prop("btv_prop_merchant_stall_v01", Vector2(400, 792) + Vector2(cos(ang) * 232.0, sin(ang) * 88.0 + (24.0 if sin(ang) > 0.5 else 0.0)))
		stall.flip_h = i % 2 == 1 # varied flip/tint/scale: no identical stall clones
		stall.modulate = [Color(1, 1, 1), Color(0.92, 0.88, 0.84), Color(0.96, 0.90, 0.80)][i % 3]
		stall.scale *= 0.94 + float(i % 3) * 0.05
	_vs_prop("btv_mx_prop_signpost_v01", Vector2(640, 448))
	# landmarks (visible from afar)
	_mx_landmark("btv_mx_prop_toll_tower_v01", Vector2(4400, 300))
	_mx_landmark("btv_mx_prop_web_arch_v01", Vector2(3200, -450), 4.0)
	_mx_landmark("btv_mx_prop_bell_tower_v01", Vector2(4300, 1600))
	_mx_landmark("btv_mx_prop_ribcage_v01", Vector2(-1000, 2000), 4.0)
	_mx_landmark("btv_mx_prop_archive_tower_v01", Vector2(-1800, 2300))
	_mx_landmark("btv_mx_prop_veil_crack_giant_v01", Vector2(-1800, -2300), 4.0)
	_mx_landmark("btv_mx_prop_smithy_ruin_v01", Vector2(-3600, 900))
	_mx_landmark("btv_prop_forge_v01", Vector2(1800, -2100))
	# shrines + signposts
	for id in MX_SHRINES:
		_vs_prop("btv_prop_flame_shrine_v01", MX_SHRINES[id]["pos"])
		_vs_prop("btv_mx_prop_signpost_v01", MX_SHRINES[id]["pos"] + Vector2(70, 20))
	# secrets (one-time caches, no markers until close)
	for id in MX_SECRETS:
		var spr := _vs_prop("btv_mx_prop_secret_cache_v01", MX_SECRETS[id]["pos"])
		spr.visible = not (id in progression.mx_secret_loot)
		mx_secret_sprites[id] = spr
	# fishing spots (copper delta)
	for pos in mx_fishing_spots:
		_vs_prop("btv_prop_fishing_pool_v01", pos, 3.0)
	# shelters (waste deep)
	for pos in mx_shelters:
		_vs_prop("btv_prop_shade_pillar_v01", pos + Vector2(60, -40))
	# hazards in outer bands (reuse existing hazard systems)
	ra_poison_pools.append(Rect2(4050, -850, 220, 130))
	ra_poison_pools.append(Rect2(4350, -550, 200, 120))
	ra_web_zones.append(Rect2(2950, -700, 500, 500))
	ra_mud_zones.append(Rect2(2900, 1150, 700, 500))
	ra_mud_zones.append(Rect2(900, 2050, 700, 500))
	for i in range(4):
		rb_shade_zones.append(Rect2(-1050 + i * 260, 2050 + (i % 2) * 320, 220, 180))
	rb_quicksand.append(Rect2(-800, 2150, 280, 160))
	rb_quicksand.append(Rect2(-350, 2350, 240, 140))
	rb_ice_zones.append(Rect2(-1200, -2700, 3600, 900))
	rb_vents.append(Vector2(1650, -2250))
	rb_vents.append(Vector2(1950, -1950))
	rc_water_zones.append(Rect2(-2150, 2050, 700, 500))
	rc_ink_pools.append(Rect2(-1950, 2200, 220, 140))
	rc_ink_pools.append(Rect2(-1600, 2450, 220, 140))
	rc_ink_pools.append(Rect2(-2150, 2500, 200, 130))
	# V5: appended outer hazards had no visual at all; tile them now.
	_v5_tile_pool(Rect2(4050, -850, 220, 130), "poison_pool")
	_v5_tile_pool(Rect2(4350, -550, 200, 120), "poison_pool")
	for i in range(4):
		_v5_tile_pool(Rect2(-1050 + i * 260, 2050 + (i % 2) * 320, 220, 180), "shade_pool")
	_v5_tile_pool(Rect2(-800, 2150, 280, 160), "quicksand")
	_v5_tile_pool(Rect2(-350, 2350, 240, 140), "quicksand")
	for z in rc_ink_pools: # initial + appended; ink never had a visual
		_v5_tile_pool(z, "shade_pool", Color(0.35, 0.30, 0.55, 0.92))
	rc_rods.append(Vector2(-2000, 2150))
	rc_rods.append(Vector2(-1600, 2150))
	rc_rods.append(Vector2(-1800, 2550))
	# --- sub-area nodes/monsters (append-only) ---
	# valley east: ember mines / ashfall / far bank
	_mx_scatter_nodes("node_cold_iron", Vector2(2600, 200), 6)
	_mx_scatter_nodes("node_cold_iron_rich", Vector2(2750, 350), 2, 180.0)
	_mx_scatter_nodes("node_ash_tree", Vector2(3400, 600), 4)
	_mx_scatter_monsters("crawler", Vector2(3400, 600), 6)
	_mx_scatter_monsters("dancer", Vector2(3700, 450), 4)
	_mx_scatter_monsters("blower", Vector2(2600, 200), 2, 200.0)
	# forest east: web cathedral / glowcap grove
	_mx_scatter_nodes("node_glowcap", Vector2(4200, -700), 5)
	_mx_scatter_nodes("node_darkwood", Vector2(3500, -600), 3)
	_mx_scatter_nodes("node_poison_herb", Vector2(3900, -350), 2)
	_mx_scatter_monsters("ayn_alzill", Vector2(3800, -500), 5)
	_mx_scatter_monsters("nasij_saghir", Vector2(3200, -450), 5)
	_mx_scatter_monsters("difdaa_alatma", Vector2(4200, -700), 3)
	_add_monster("haris_alsitar", Vector2(3050, -450))
	_add_monster("haris_alsitar", Vector2(3350, -450))
	# marsh east/south: delta / bell tower / reeds
	_mx_scatter_nodes("node_salted_copper", Vector2(3200, 1400), 5)
	_mx_scatter_nodes("node_reed", Vector2(1200, 2300), 6)
	_mx_scatter_monsters("ghatis_saghir", Vector2(3200, 1400), 5)
	_mx_scatter_monsters("saratan_alnuhas", Vector2(3600, 1600), 4)
	_mx_scatter_monsters("sayyad_alqasab", Vector2(1200, 2300), 4)
	_add_monster("wahsh_altin", Vector2(3600, 2250)) # guards pearl secret
	# desert south: dune sea / bone graveyard
	_mx_scatter_nodes("node_sandglass", Vector2(-600, 2300), 4)
	_mx_scatter_nodes("node_desert_palm", Vector2(-600, 2250), 3, 220.0)
	_mx_scatter_nodes("node_salt_sahd", Vector2(-450, 2450), 2)
	_mx_scatter_monsters("sand_crawler", Vector2(-600, 2300), 5)
	_mx_scatter_monsters("shade_thief", Vector2(-500, 2150), 4)
	_mx_scatter_monsters("heat_blower", Vector2(-750, 2400), 3)
	_add_monster("bone_camel", Vector2(-1050, 1950))
	_add_monster("bone_camel", Vector2(-950, 2100))
	# heights north: frost peaks / foundry ruins
	_mx_scatter_nodes("node_frost_iron", Vector2(800, -2300), 5)
	_mx_scatter_nodes("node_ice_crystal", Vector2(950, -2400), 4)
	_mx_scatter_nodes("node_frost_pine", Vector2(600, -2150), 3)
	_mx_scatter_monsters("frost_wolf", Vector2(800, -2300), 5)
	_mx_scatter_monsters("ice_sculptor", Vector2(1400, -2250), 4)
	_mx_scatter_monsters("foundry_guard", Vector2(1800, -2100), 3, 240.0)
	_add_monster("iron_bear", Vector2(450, -2450))
	_add_monster("iron_bear", Vector2(2050, -2350))
	# ruins south: sunken archive / contract vault
	_mx_scatter_nodes("node_storm_ore", Vector2(-1800, 2300), 5)
	_mx_scatter_nodes("node_drowned_wood", Vector2(-1650, 2450), 4)
	_mx_scatter_monsters("shahid_alhibr", Vector2(-1800, 2300), 4)
	_mx_scatter_monsters("kalb_alahd", Vector2(-1700, 2400), 4)
	_mx_scatter_monsters("thuban_albarq", Vector2(-1950, 2250), 3)
	_add_monster("qadi_ghariq", Vector2(-2200, 2450)) # vault echo guardian
	# throne north: veil balcony (outside any-3 gate, lore/loot)
	_mx_scatter_nodes("node_void_iron", Vector2(-1800, -2300), 3)
	_mx_scatter_nodes("node_void_wood", Vector2(-1650, -2400), 2)
	_mx_scatter_monsters("zill_al_arsh", Vector2(-1800, -2300), 4)
	_mx_scatter_monsters("haris_alfaragh", Vector2(-1950, -2400), 3)
	_mx_scatter_monsters("hamsa_saghira", Vector2(-1600, -2200), 4)
	# waste deep (Steadfast gate unchanged)
	_mx_scatter_nodes("node_void_iron", Vector2(-3600, -400), 4)
	_mx_scatter_nodes("node_waste_ash", Vector2(-3500, 500), 4)
	_mx_scatter_monsters("jidhr_jai", Vector2(-3900, -800), 4)
	_mx_scatter_monsters("ramad_mashi", Vector2(-3400, 0), 4)
	_add_monster("haris_albawwar", Vector2(-3950, -650))
	_add_monster("haris_albawwar", Vector2(-3650, 1050))


func _st_perk(lvl: int, choice: String) -> bool:
	if String(progression.perks.get("magic:%d" % lvl, "")) == choice:
		return true
	if lvl == 5 and String(progression.perks.get("magic:10", "")) == choice:
		return true # 1.0.1 magic perk migration
	return false


func _st_staff_element() -> String:
	return String(weapon().get("element", "ash"))


func _st_status_element(tome_id: String) -> String:
	var te := String(TOMES.get(tome_id, TOMES["tome_ember"])["element"])
	if te != "ash":
		return te
	var se := _st_staff_element()
	return "void" if se in ["root", "tower"] else se


func _st_is_match(tome_id: String) -> bool:
	var se := _st_staff_element()
	var te := String(TOMES.get(tome_id, TOMES["tome_ember"])["element"])
	if se == "root":
		return te in ["ash", "void"]
	if se == "tower":
		return te in ["ash", "void"]
	return se == te


func _st_match_mult(tome_id := "") -> float:
	if tome_id == "":
		tome_id = progression.equipped_tome
	var se := _st_staff_element()
	var te := String(TOMES.get(tome_id, TOMES["tome_ember"])["element"])
	if _st_is_match(tome_id):
		return 1.30 if _st_perk(60, "a") else 1.20
	if se == "ash":
		return 1.10
	if te == "ash":
		return 1.00
	return 0.90


func _st_soft_req_mult(tome_id: String) -> float:
	var mlv := progression.skill_level("magic")
	if mlv < int(weapon().get("magic_lv", 1)) or mlv < int(TOMES.get(tome_id, TOMES["tome_ember"])["magic_lv"]):
		return 0.6
	return 1.0


func _st_save_chance(tome_id: String) -> float:
	if _st_soft_req_mult(tome_id) < 1.0:
		return 0.0
	var chance := float(weapon().get("save_chance", 0.0))
	var se := _st_staff_element()
	var te := String(TOMES.get(tome_id, TOMES["tome_ember"])["element"])
	if _st_is_match(tome_id):
		chance += 0.10
	elif se == "ash":
		chance += 0.05
	elif te != "ash":
		chance -= 0.10
	chance += 0.02 * clampi(int(progression.upgrades.get(progression.equipped_weapon, 0)), 0, 5)
	if _st_perk(5, "b"):
		chance += 0.10
	if _st_perk(60, "a"):
		chance += 0.10
	return clampf(chance, 0.0, 0.60)


func _st_element_mult(elem: String, target_elem: String, is_boss := false) -> float:
	var mult := 1.0
	if elem == "void":
		mult = 0.75 if target_elem == "void" else 1.10
	elif elem == "ash" or target_elem == "ash":
		mult = 1.10 if elem == "ash" and target_elem == "void" else 1.0
	elif target_elem in ST_STRONG.get(elem, []):
		mult = 1.25
	elif target_elem in ST_WEAK.get(elem, []):
		mult = 0.75
	if is_boss:
		mult = clampf(mult, 0.85, 1.15)
	return mult


func _st_monster_element(type_id: String) -> String:
	if type_id in ["crawler", "dancer", "blower"]:
		return "ember"
	if type_id in ["ayn_alzill", "nasij_saghir", "haris_alsitar"]:
		return "shadow"
	if type_id in ["difdaa_alatma", "ghatis_saghir", "saratan_alnuhas", "sayyad_alqasab", "wahsh_altin"]:
		return "poison"
	if type_id in ["sand_crawler", "shade_thief", "heat_blower", "bone_camel"]:
		return "heat"
	if type_id in ["frost_wolf", "foundry_guard", "ice_sculptor", "iron_bear"]:
		return "frost"
	if type_id in ["shahid_alhibr", "kalb_alahd", "thuban_albarq", "haris_alarchive", "qadi_ghariq"]:
		return "lightning"
	if type_id == "ramad_mashi":
		return "ash"
	return "void"


func _st_boss_element(key: String) -> String:
	return {"bridge": "ember", "nassaj": "shadow", "ghawwas": "poison", "marid": "heat",
		"banna": "frost", "katib": "lightning", "seventh": "void", "rootheart": "void"}.get(key, "ash")


func _st_cast_raw(tome_id: String) -> float:
	var w := weapon()
	var tier := clampi(int(progression.upgrades.get(progression.equipped_weapon, 0)), 0, 10)
	var power := float(w.get("dmg", 5)) * (1.0 + 0.08 * float(tier))
	var tome_power := float(TOMES.get(tome_id, TOMES["tome_ember"])["power"])
	var raw := (power + tome_power + float(progression.skill_level("magic")) * 0.6) * _st_match_mult(tome_id) * _st_soft_req_mult(tome_id)
	if _st_perk(5, "a"):
		raw *= 1.10
	if progression.endgame_path == "FALLEN":
		raw *= 1.15
	return raw * progression.magic_damage_mult() + float(_p2_socket_dmg()) # S03 cloth magic


func _st_cast_time() -> float:
	var t := float(weapon().get("cast_time", 0.85))
	if progression.skill_level("magic") < int(weapon().get("magic_lv", 1)):
		t += 0.15
	if _st_perk(15, "a"):
		t *= 0.88
	return t


func _st_total_tomes() -> int:
	var n := 0
	for id in TOMES:
		n += progression.count(id)
	return n


func _st_ensure_tome() -> bool:
	if progression.count(progression.equipped_tome) > 0:
		return true
	for id in TOMES:
		if progression.count(id) > 0:
			progression.equipped_tome = id
			return true
	return false


func _st_refresh_hotbar() -> void:
	if hotbar_buttons.size() <= 2:
		return
	var b := hotbar_buttons[2] as Button
	var tome_id := progression.equipped_tome
	var n := progression.count(tome_id)
	b.icon = null # ctl child icon carries it; button icon + long text clipped (shot cycle)
	if b.has_meta("ui_label"):
		b.text = ""
		if b.has_meta("pol2_badge"): # count in corner badge, label breathes
			(b.get_meta("ui_label") as Label).text = "كتاب"
			(b.get_meta("pol2_badge") as Label).text = "×%d%s" % [n, "" if n > 0 and _st_match_mult() > 1.0 else ""]
		else:
			(b.get_meta("ui_label") as Label).text = "كتاب ×%d%s" % [n, " (مطابق)" if _st_match_mult() > 1.0 else ""]
	else:
		b.text = "\nكتاب ×%d%s" % [n, " (مطابق)" if _st_match_mult() > 1.0 else ""]
	b.add_theme_color_override("font_color", Color("#FF6B5E") if n <= 0 else (Color("#9FE8C8") if _st_match_mult() > 1.0 else Color("#D8D2C4")))


func _st_active_boss() -> Dictionary:
	if boss_active and boss.get("alive", false):
		return {"kind": "vs", "key": "bridge", "pos": boss["pos"], "dict": boss, "def": 8, "eva": 8}
	if ra_boss_active != "" and ra_bosses[ra_boss_active].get("alive", false):
		var d: Dictionary = RA_BOSS_DEFS[ra_boss_active]
		return {"kind": "ra", "key": ra_boss_active, "pos": ra_bosses[ra_boss_active]["pos"], "dict": ra_bosses[ra_boss_active], "def": int(d["def"]), "eva": 12}
	if rb_boss_active != "" and rb_bosses[rb_boss_active].get("alive", false):
		var d2: Dictionary = RB_BOSS_DEFS[rb_boss_active]
		return {"kind": "rb", "key": rb_boss_active, "pos": rb_bosses[rb_boss_active]["pos"], "dict": rb_bosses[rb_boss_active], "def": int(d2["def"]), "eva": 12}
	if rc_boss_active != "" and rc_bosses[rc_boss_active].get("alive", false):
		var d3: Dictionary = RC_BOSS_DEFS[rc_boss_active]
		return {"kind": "rc", "key": rc_boss_active, "pos": rc_bosses[rc_boss_active]["pos"], "dict": rc_bosses[rc_boss_active], "def": int(d3["def"]), "eva": 14}
	return {}


func _st_apply_element_boss(b: Dictionary, elem: String, buildup: float, hit_dmg: float) -> void:
	if elem == "ash":
		return
	var eb: Dictionary = b.get("elem_buildup", {})
	eb[elem] = float(eb.get(elem, 0.0)) + buildup
	b["elem_buildup"] = eb
	if float(eb[elem]) < 300.0: # kings: threshold x3
		return
	eb[elem] = 0.0
	var st: Dictionary = b.get("elem_status", {})
	match elem:
		"ember":
			st["burn"] = 1.5
			st["burn_dmg"] = hit_dmg * 0.15
			st["burn_tick"] = 0.0
		"poison":
			st["poison"] = 3.0
			st["poison_dmg"] = hit_dmg * 0.08
			st["poison_tick"] = 0.0
		"lightning":
			b["stagger"] = maxf(float(b.get("stagger", 0.0)), 0.2)
		_:
			st[elem] = 1.5
	_floater("حالة %s!" % ST_ELEMENT_AR[elem], b["pos"], ST_ELEMENT_COLOR[elem])
	b["elem_status"] = st


func _st_bind_yield_bonus() -> int:
	var bonus := 0
	if _st_perk(15, "b"):
		bonus += 1
	for k in progression.perks:
		if String(k).begins_with("spellbinding:") and String(progression.perks[k]) == "a":
			bonus += 1
			break
	return mini(2, bonus)


func _st_recipe_cost(mats: Dictionary) -> Dictionary:
	var reduce := 0
	if _st_perk(45, "b"):
		reduce += 1
	for k in progression.perks:
		if String(k).begins_with("spellbinding:") and String(progression.perks[k]) == "b":
			reduce += 1
			break
	var cost := {}
	for item in mats:
		cost[item] = maxi(1, int(mats[item]) - reduce) if reduce > 0 else int(mats[item])
	return cost


func _st_pay(cost: Dictionary) -> bool:
	for item in cost:
		if progression.count(item) < int(cost[item]):
			return false
	for item in cost:
		progression.add_item(item, -int(cost[item]))
	return true


func _st_cost_text(cost: Dictionary) -> String:
	var parts: Array = []
	for item in cost:
		parts.append("%s ×%d (معك %d)" % [_item_name(item), int(cost[item]), progression.count(item)])
	return "، ".join(parts)


# ---------- enchantment risk + gems/sockets ----------
func _p2_socket_dmg() -> int:
	var gem := String(progression.sockets.get(progression.equipped_weapon, ""))
	return (int(P2_GEMS[gem]["dmg"]) if P2_GEMS.has(gem) else 0) + progression.enchant_bonus("damage")


func _p2_socket_def() -> int:
	var total := 0
	for item_id in progression.sockets:
		if String(item_id).begins_with("armor_") or String(item_id).begins_with("helm_") or String(item_id) == "crown_void":
			var gem := String(progression.sockets[item_id])
			if P2_GEMS.has(gem) and progression.count(String(item_id)) > 0:
				total += int(P2_GEMS[gem]["def"])
	return total

func _fr_build_world() -> void:
	# Paths east (registered tiles, chunk-culled) + sector paths.
	_mx_path_line(Vector2(4300, 450), Vector2(6600, 300))
	_mx_path_line(Vector2(4500, -200), Vector2(6200, -3600))
	_mx_path_line(Vector2(6200, -3600), Vector2(8800, -3800))
	_mx_path_line(Vector2(6600, 300), Vector2(9000, 300))
	_mx_path_line(Vector2(4300, 1600), Vector2(6400, 3600))
	_mx_path_line(Vector2(6400, 3600), Vector2(9000, 4200))
	_mx_path_line(Vector2(1200, -2500), Vector2(-600, -3800)); _mx_path_line(Vector2(-600, -3800), Vector2(3800, -4400))
	_mx_path_line(Vector2(-300, 2500), Vector2(200, 3800)); _mx_path_line(Vector2(200, 3800), Vector2(3600, 4600))
	_mx_path_line(Vector2(-1300, -2000), Vector2(-6000, -3800)); _mx_path_line(Vector2(-6000, -3800), Vector2(-8000, -4400))
	_mx_path_line(Vector2(-1400, 2400), Vector2(-6000, 3800)); _mx_path_line(Vector2(-6000, 3800), Vector2(-8000, 4400))
	_mx_path_line(Vector2(-3200, 0), Vector2(-8000, 0))
	# Shrines, towns, NPCs, landmarks, secrets, dungeons, wardens.
	for id in FR_SHRINES:
		_vs_prop("btv_prop_flame_shrine_v01", FR_SHRINES[id]["pos"])
		_vs_prop("btv_mx_prop_signpost_v01", FR_SHRINES[id]["pos"] + Vector2(70, 20))
		_label(FR_SHRINES[id]["name_ar"], FR_SHRINES[id]["pos"] + Vector2(-200, -150), 20, Color("#6FC7E8"))
	for tid in FR_TOWNS:
		var town: Dictionary = FR_TOWNS[tid]
		var c: Vector2 = town["pos"]
		_label(town["name_ar"], c + Vector2(-200, -230), 30, Color("#F2B544"))
		for i in range(6):
			var ang = TAU * float(i) / 6.0
			_vs_prop("btv_prop_merchant_stall_v01", c + Vector2(cos(ang) * 190.0, sin(ang) * 95.0))
		for i in range(town["npcs"].size()):
			var np: Vector2 = _fr_npc_pos(tid, i)
			var nspr = _vs_prop("btv_npc_town_%s_%d_idle_v04" % [tid, i], np) # P2-1 distinct town NPC art
			var nlab = _label(String(town["npcs"][i][0]), np + Vector2(-200, -145), 17, Color("#D8D2C4"))
			fr_town_npc_sprites[tid + ":" + str(i)] = {"spr": nspr, "label": nlab}
	_mx_landmark("btv_mx_prop_web_arch_v01", Vector2(7200, -4200), 4.0)
	_mx_landmark("btv_mx_prop_toll_tower_v01", Vector2(8600, -900), 3.5)
	_mx_landmark("btv_mx_prop_bell_tower_v01", Vector2(8600, 3000), 3.5)
	_mx_landmark("btv_prop_forge_v01", Vector2(3200, -3600), 4.0)
	_mx_landmark("btv_mx_prop_ribcage_v01", Vector2(-2400, 3600), 4.0)
	_mx_landmark("btv_mx_prop_veil_crack_giant_v01", Vector2(-7800, -3400), 4.0)
	_mx_landmark("btv_mx_prop_archive_tower_v01", Vector2(-7800, 3400), 4.0)
	_mx_landmark("btv_mx_prop_smithy_ruin_v01", Vector2(-7800, 1200), 4.0)
	for id in FR_SECRETS:
		var spr = _vs_prop("btv_mx_prop_secret_cache_v01", FR_SECRETS[id]["pos"])
		spr.visible = not (id in progression.mx2_secret_loot)
		fr_secret_sprites[id] = spr
	for did in FR_DUNGEONS:
		var d: Dictionary = FR_DUNGEONS[did]
		_vs_prop("btv_prop_bridge_gate_v01", d["pos"], 2.5)
		_label(d["name_ar"], d["pos"] + Vector2(-200, -170), 24, Color("#F2B544"))
	# East content density (append-only): ~30 monsters + ~22 nodes per sector.
	_mx_scatter_nodes("node_darkwood", Vector2(6500, -3400), 7, 700.0)
	_mx_scatter_nodes("node_glowcap", Vector2(7200, -4200), 6, 600.0)
	_mx_scatter_nodes("node_poison_herb", Vector2(5800, -3000), 4, 500.0)
	_mx_scatter_nodes("node_mirror_crystal", Vector2(7600, -4600), 5, 500.0)
	_mx_scatter_monsters("ayn_alzill", Vector2(6500, -3400), 10, 800.0)
	_mx_scatter_monsters("nasij_saghir", Vector2(7200, -4000), 9, 700.0)
	_mx_scatter_monsters("difdaa_alatma", Vector2(5800, -3000), 8, 600.0)
	_mx_scatter_monsters("haris_alsitar", Vector2(8400, -3000), 3, 500.0)
	_mx_scatter_nodes("node_salt_sahd", Vector2(7200, 900), 7, 650.0)
	_mx_scatter_nodes("node_sandglass", Vector2(8600, -900), 5, 550.0)
	_mx_scatter_nodes("node_cold_iron_rich", Vector2(8000, 1200), 4, 500.0)
	_mx_scatter_nodes("node_desert_palm", Vector2(6000, 300), 6, 600.0)
	_mx_scatter_monsters("sand_crawler", Vector2(6500, 300), 10, 800.0)
	_mx_scatter_monsters("shade_thief", Vector2(7200, 700), 8, 700.0)
	_mx_scatter_monsters("heat_blower", Vector2(8400, -600), 8, 650.0)
	_mx_scatter_monsters("bone_camel", Vector2(7600, 1300), 4, 500.0)
	_mx_scatter_nodes("node_reed", Vector2(6400, 3600), 7, 700.0)
	_mx_scatter_nodes("node_salted_copper", Vector2(7200, 4200), 6, 650.0)
	_mx_scatter_nodes("node_reed_silk", Vector2(8600, 3200), 5, 550.0)
	_mx_scatter_nodes("node_drowned_wood", Vector2(7600, 4600), 4, 500.0)
	_mx_scatter_monsters("ghatis_saghir", Vector2(6500, 3600), 10, 800.0)
	_mx_scatter_monsters("saratan_alnuhas", Vector2(7200, 4200), 9, 700.0)
	_mx_scatter_monsters("sayyad_alqasab", Vector2(8400, 3400), 8, 650.0)
	_mx_scatter_monsters("wahsh_altin", Vector2(8200, 4600), 3, 500.0)
	# North Anvil / South Canyon / West Balcony+Drowned+Waste-deep density.
	_mx_scatter_nodes("node_frost_iron", Vector2(-600, -3800), 7, 800.0); _mx_scatter_nodes("node_ice_crystal", Vector2(600, -4600), 6, 700.0); _mx_scatter_nodes("node_frost_pine", Vector2(-2400, -3600), 6, 700.0); _mx_scatter_nodes("node_cold_iron_rich", Vector2(3200, -3600), 5, 600.0)
	_mx_scatter_monsters("frost_wolf", Vector2(-600, -3800), 9, 850.0); _mx_scatter_monsters("foundry_guard", Vector2(3200, -3800), 8, 750.0); _mx_scatter_monsters("ice_sculptor", Vector2(600, -4600), 8, 700.0); _mx_scatter_monsters("iron_bear", Vector2(2400, -4400), 5, 600.0)
	_mx_scatter_nodes("node_sandglass", Vector2(200, 3800), 7, 800.0); _mx_scatter_nodes("node_desert_palm", Vector2(-2400, 3600), 6, 650.0); _mx_scatter_nodes("node_storm_ore", Vector2(600, 4600), 5, 650.0); _mx_scatter_nodes("node_drowned_wood", Vector2(3200, 3600), 4, 600.0)
	_mx_scatter_monsters("sand_crawler", Vector2(200, 3800), 9, 850.0); _mx_scatter_monsters("heat_blower", Vector2(3200, 3600), 8, 750.0); _mx_scatter_monsters("shahid_alhibr", Vector2(600, 4600), 7, 700.0); _mx_scatter_monsters("kalb_alahd", Vector2(1600, 4400), 6, 650.0)
	_mx_scatter_nodes("node_void_iron", Vector2(-6000, -3800), 7, 800.0); _mx_scatter_nodes("node_void_wood", Vector2(-6600, -4600), 7, 700.0); _mx_scatter_nodes("node_mirror_crystal", Vector2(-7800, -3400), 6, 600.0)
	_mx_scatter_monsters("hamsa_saghira", Vector2(-6000, -3800), 10, 850.0); _mx_scatter_monsters("haris_alfaragh", Vector2(-7000, -4400), 9, 750.0); _mx_scatter_monsters("ayn_alzill", Vector2(-5200, -3600), 9, 700.0)
	_mx_scatter_nodes("node_storm_ore", Vector2(-6000, 3800), 7, 800.0); _mx_scatter_nodes("node_drowned_wood", Vector2(-6600, 4600), 7, 700.0); _mx_scatter_nodes("node_reed", Vector2(-5200, 3600), 5, 650.0); _mx_scatter_nodes("node_salted_copper", Vector2(-7800, 3400), 3, 550.0)
	_mx_scatter_monsters("shahid_alhibr", Vector2(-6000, 3800), 9, 850.0); _mx_scatter_monsters("thuban_albarq", Vector2(-7000, 4400), 8, 750.0); _mx_scatter_monsters("haris_alarchive", Vector2(-6600, 4600), 6, 650.0); _mx_scatter_monsters("qadi_ghariq", Vector2(-7600, 4000), 5, 600.0)
	_mx_scatter_nodes("node_void_iron", Vector2(-6000, 0), 7, 850.0); _mx_scatter_nodes("node_waste_ash", Vector2(-5200, 0), 6, 750.0); _mx_scatter_nodes("node_void_wood", Vector2(-6600, -1400), 5, 700.0)
	_mx_scatter_monsters("jidhr_jai", Vector2(-6000, 0), 9, 850.0); _mx_scatter_monsters("ramad_mashi", Vector2(-5200, 0), 8, 750.0); _mx_scatter_monsters("haris_albawwar", Vector2(-7000, 800), 7, 700.0)
	# Hazards reuse existing systems.
	ra_poison_pools.append(Rect2(7000, -4400, 420, 260))
	ra_web_zones.append(Rect2(6100, -3900, 900, 700))
	ra_mud_zones.append(Rect2(6100, 3300, 1000, 800))
	ra_mud_zones.append(Rect2(8200, 3900, 900, 700))
	rb_quicksand.append(Rect2(7000, 750, 420, 260))
	ra_mud_zones.append(Rect2(-6800, 4200, 900, 700)); ra_poison_pools.append(Rect2(-2600, 3400, 360, 240))
	for i in range(4): rb_shade_zones.append(Rect2(-2800 + i * 1300, 3400 + (i % 2) * 700, 280, 220))
	for i in range(4):
		rb_shade_zones.append(Rect2(5800 + i * 800, -250 + (i % 2) * 500, 260, 200))
	_v5_tile_pool(Rect2(7000, -4400, 420, 260), "poison_pool")
	_v5_tile_pool(Rect2(7000, 750, 420, 260), "quicksand")
	_v5_tile_pool(Rect2(-2600, 3400, 360, 240), "poison_pool")
	for i in range(4):
		_v5_tile_pool(Rect2(-2800 + i * 1300, 3400 + (i % 2) * 700, 280, 220), "shade_pool")
		_v5_tile_pool(Rect2(5800 + i * 800, -250 + (i % 2) * 500, 260, 200), "shade_pool")
	_fr_reset_wardens()
	_fr_refresh_spatial()
	_fr_refresh_active(true)


func _fr_on_load() -> void:
	fr_event = {}
	_p22_cleanup() # P2-2 load never soft-locks a dungeon
	_fr_reset_wardens()
	_fr_refresh_spatial()
	_fr_refresh_active(true)
	fr_last_chunk = Vector2i(99999, 99999)
	_fr_chunk_manager(true)
	_fr_update_daynight(0.0)
	_fr_apply_touch_layout()


func _idea_bonus_region() -> String:
	return IDEA_BONUS_REGIONS[int(Time.get_unix_time_from_system() / 3600.0) % IDEA_BONUS_REGIONS.size()]


func _idea_on_kill() -> void:
	idea_kills_since_pity += 1
	if idea_kills_since_pity >= 25: # gameplay: Ashen Luck pity, dry streaks progress
		idea_kills_since_pity = 0
		progression.add_item("seal_fals", 25)
		_floater("حظّ الرماد +٢٥", progression.player_pos + Vector2(0, -56), Color("#F2B544"))
		play_sfx("merchant_coin")


func _idea_setup() -> void:
	idea_done = true
	if not hud_layer:
		return
	idea_grade = ColorRect.new()
	idea_grade.size = Vector2(1600, 900)
	idea_grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	idea_grade.color = Color(1, 0.62, 0.3, 0.05)
	hud_layer.add_child(idea_grade)
	hud_layer.move_child(idea_grade, 0)
	for r in [Rect2(0, 0, 1600, 46), Rect2(0, 854, 1600, 46), Rect2(0, 0, 46, 900), Rect2(1554, 0, 46, 900)]:
		var v := ColorRect.new()
		v.position = r.position
		v.size = r.size
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.color = Color(0.45, 0.05, 0.05, 0.0)
		hud_layer.add_child(v)
		idea_vignette.append(v)
	idea_pips = _label("شظايا: ٠/٦", Vector2(972, 150), 22, Color("#F2B544"), hud_layer)
	idea_combo_label = _label("", Vector2(1180, 500), 30, Color("#F2B544"), hud_layer)
	idea_bonus_label = _label("", Vector2(420, 14), 19, Color("#D8C9A3"), hud_layer)
	idea_bonus_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	idea_bonus_label.add_theme_constant_override("outline_size", 5)
	for i in range(16): # visuals: seal-shard ember motes orbiting hero
		var mote := Polygon2D.new()
		mote.polygon = PackedVector2Array([Vector2(-3, 0), Vector2(0, -3), Vector2(3, 0), Vector2(0, 3)])
		mote.color = Color(1.0, 0.62, 0.25, 0.85)
		mote.z_index = 3950
		add_child(mote)
		idea_motes.append(mote)
	for i in range(12): # visuals: footstep dust pool
		var d := Polygon2D.new()
		d.polygon = PackedVector2Array([Vector2(-10, 0), Vector2(0, -4), Vector2(10, 0), Vector2(0, 4)])
		d.color = Color(0.75, 0.68, 0.55, 0.0)
		d.z_index = 210
		add_child(d)
		idea_dust.append({"node": d, "life": 0.0})


func _idea_tick() -> void:
	if not idea_done:
		_idea_setup()
	var delta := get_process_delta_time()
	idea_time += delta
	if paused or hero_dead: # K01/K02 clear on pause/death
		attack_buffer = 0.0; heavy_buffer = 0.0
		if idea_slow_until > 0:
			Engine.time_scale = 1.0; idea_slow_until = 0
	if idea_slow_until > 0 and Time.get_ticks_msec() >= idea_slow_until:
		Engine.time_scale = 1.0
		idea_slow_until = 0
	if attack_buffer > 0.0:
		attack_buffer -= delta
		if attack_timer <= 0.0 and heavy_windup < 0.0 and attack_buffer > 0.0:
			attack_buffer = 0.0; call("try_attack")
	if heavy_buffer > 0.0:
		heavy_buffer -= delta
		if meter >= 100.0 and heavy_windup < 0.0 and heavy_buffer > 0.0:
			heavy_buffer = 0.0; try_heavy()
	if idea_dodge_buffer > 0.0: # controls: buffered dodge fires first legal frame
		idea_dodge_buffer -= delta
		if dodge_cooldown <= 0.0 and idea_dodge_buffer > 0.0:
			idea_dodge_buffer = 0.0
			try_dodge()
	if idea_combo_timer > 0.0:
		idea_combo_timer -= delta
		if idea_combo_timer <= 0.0:
			idea_combo = 0
	if not hud_layer or not game_started:
		return
	var region := _fr_parent_region(amb_region) if amb_region != "" else "hub"
	if idea_grade:
		var target: Color = IDEA_GRADE.get(region, IDEA_GRADE["hub"])
		idea_grade.color = idea_grade.color.lerp(target, clampf(delta * 2.0, 0.0, 1.0))
	var frac := clampf(float(progression.hero_hp) / float(maxi(1, progression.max_hp())), 0.0, 1.0)
	var pulse := 0.0
	if frac < 0.25 and not hero_dead: # UI: low-HP vignette pulse, no full flash
		pulse = 0.16 + 0.10 * sin(idea_time * 5.0)
	for v in idea_vignette:
		(v as ColorRect).color.a = pulse
	if idea_pips: # UI: six seal pips, gold = held, 3+ completes unlock ring
		var held := progression.seal_shards.size()
		idea_pips.text = "شظايا: %d/٦" % held
		idea_pips.modulate = Color(1.4, 1.2, 0.7) if held >= 3 else Color.WHITE
	if idea_bonus_label and boss_bar:
		idea_bonus_label.visible = not boss_bar.visible # never under boss bar
	if idea_combo_label:
		idea_combo_label.text = "×%d" % idea_combo if idea_combo >= 3 else ""
	if idea_bonus_label: # gameplay: rotating bonus, predictable offline cycle
		var bonus := _idea_bonus_region()
		idea_bonus_label.text = "بركة المنطقة: %s" % String(IDEA_BONUS_AR[bonus])
		idea_bonus_label.modulate = Color(1.3, 1.15, 0.7) if region == bonus else Color(1, 1, 1, 0.75)
	var mote_count := 4 + progression.seal_shards.size() * 2
	for i in range(idea_motes.size()):
		var mote: Polygon2D = idea_motes[i]
		mote.visible = i < mote_count and not hero_dead
		var ang := idea_time * 1.6 + float(i) * TAU / float(maxi(1, mote_count))
		mote.position = progression.player_pos + Vector2(cos(ang) * 46.0, sin(ang) * 20.0 - 34.0 + sin(idea_time * 3.0 + float(i)) * 5.0)
	_v06_footstep_tick(delta); _water_proximity_tick(delta) # V06 footsteps while moving
	idea_dust_timer -= delta
	if hero_moving and idea_dust_timer <= 0.0:
		idea_dust_timer = 0.22
		for entry in idea_dust:
			if float(entry["life"]) <= 0.0:
				entry["life"] = 0.55
				(entry["node"] as Polygon2D).position = progression.player_pos + Vector2(0, 16)
				break
	for entry in idea_dust:
		if float(entry["life"]) > 0.0:
			entry["life"] = float(entry["life"]) - delta
			(entry["node"] as Polygon2D).color.a = clampf(float(entry["life"]), 0.0, 0.4)
	if touch_buttons.has("dodge"): # UI: cooldown dim + ready flash
		var db: Button = touch_buttons["dodge"]
		if dodge_cooldown > 0.0:
			db.modulate.a = 0.45
		elif idea_prev_dodge_cd > 0.0:
			db.modulate = Color(1.5, 1.4, 1.1, 1.0)
		elif db.modulate.r > 1.05:
			db.modulate = db.modulate.lerp(Color.WHITE, clampf(delta * 6.0, 0.0, 1.0))
	idea_prev_dodge_cd = dodge_cooldown


func _fa_facing_name() -> String:
	# anim8: same hysteresis cardinal as locomotion, so attack poses never
	# flicker axis on a near-diagonal aim.
	return String(_hero_facing()[0])


func _fa_set_tex(path: String) -> void:
	# anim8: prefer painted diagonal pose art when it exists; the cardinal
	# path callers build is the exact fallback until then.
	var facing := _hero_facing()
	if String(facing[1]) != String(facing[0]):
		var diag := path.replace("_%s_v05.png" % String(facing[0]), "_%s_v05.png" % String(facing[1]))
		if diag != path and _res_exists(diag):
			path = diag
	if hero and is_instance_valid(hero) and fr_hero_tex_key != path:
		fr_hero_tex_key = path
		hero.texture = _tex(path)


func _fa_start_attack() -> void:
	if hero: hero.modulate = Color(1.12, 1.08, 1.0)
	fa_combo = fa_combo % 3 + 1 if fa_combo_window > 0.0 else 1
	fa_combo_window = 0.95 # chain window; mechanics cadence untouched
	fa_state = "attack"; fa_t = 0.0; fa_dur = 0.36
	fa_dir = hero_facing


func _fa_start_dodge() -> void:
	fa_state = "dodge"; fa_t = 0.0; fa_dur = DODGE_TIME
	fa_dir = dodge_dir; fa_ghost_timer = 0.0


func _fa_start_heavy_windup() -> void:
	fa_state = "heavy_windup"; fa_t = 0.0; fa_dur = 0.35; fa_dir = hero_facing


func _fa_release_heavy() -> void:
	if String(weapon().get("type", "")) == "magic":
		return # nova has its own cast presentation
	fa_state = "heavy"; fa_t = 0.0; fa_dur = 0.34; fa_dir = hero_facing
	_slowmo(0.10, 70) # slam hit-stop K02


func _fa_start_hurt() -> void:
	if fa_state in ["", "dodge"]: # never interrupt strike/heavy pose
		fa_state = "hurt"; fa_t = 0.0; fa_dur = 0.25; fa_dir = hero_facing


func _fa_start_death(pos: Vector2) -> void:
	if not fa_death or not is_instance_valid(fa_death):
		fa_death = Sprite2D.new(); fa_death.centered = true
		fa_death.region_enabled = true; fa_death.region_rect = Rect2(0, 0, 128, 178)
		fa_death.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(fa_death)
	fa_death.position = pos + Vector2(0, -FA_FEET)
	fa_death.scale = Vector2(VFQ_CHAR_SCALE, VFQ_CHAR_SCALE)
	fa_death.z_index = _depth_z(pos.y)
	fa_death.visible = true; fa_death_t = 0.9


func _fa_arc_poly(centre: Vector2, radius: float, a0: float, a1: float, col: Color) -> void:
	if not fa_arc or not is_instance_valid(fa_arc):
		fa_arc = Polygon2D.new(); add_child(fa_arc)
	var pts := PackedVector2Array()
	for i in range(13):
		var a := lerpf(a0, a1, float(i) / 12.0)
		pts.append(Vector2(cos(a), sin(a)) * radius)
	for i in range(12, -1, -1):
		var a := lerpf(a0, a1, float(i) / 12.0)
		pts.append(Vector2(cos(a), sin(a)) * (radius - 20.0))
	fa_arc.polygon = pts; fa_arc.position = centre; fa_arc.color = col
	fa_arc.z_index = _depth_z(progression.player_pos.y) + 1
	fa_arc.visible = true


func _fa_spawn_ghost() -> void:
	if not hero or not hero.texture:
		return
	var g := Sprite2D.new()
	g.texture = hero.texture; g.centered = true; g.region_enabled = true; g.region_rect = Rect2(0, 0, 128, 178)
	g.position = hero.position; g.scale = hero.scale; g.rotation = hero.rotation
	g.modulate = Color(0.55, 0.80, 1.0, 0.38); g.z_index = hero.z_index - 1
	g.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(g); fa_ghosts.append({"node": g, "life": 0.22})


func _fa_tick() -> void:
	var delta := minf(get_process_delta_time(), 0.05) # hitch-proof phases
	if fa_combo_window > 0.0:
		fa_combo_window -= delta
		if fa_combo_window <= 0.0:
			fa_combo = 0
	for i in range(fa_ghosts.size() - 1, -1, -1):
		var e: Dictionary = fa_ghosts[i]
		e["life"] = float(e["life"]) - delta
		var gn := e["node"] as Sprite2D
		if float(e["life"]) <= 0.0 or not is_instance_valid(gn):
			if is_instance_valid(gn): gn.queue_free()
			fa_ghosts.remove_at(i)
		else:
			gn.modulate.a = 0.38 * float(e["life"]) / 0.22
	if fa_death_t > 0.0 and fa_death and is_instance_valid(fa_death):
		fa_death_t -= delta
		var dp := 1.0 - clampf(fa_death_t / 0.9, 0.0, 1.0)
		fa_death.texture = _tex("res://assets/sprites/btv_char_hero_death_%d_%s_v05.png" % [1 + mini(1, int(dp * 2.0)), _fa_facing_name()])
		fa_death.modulate.a = 1.0 - dp * dp
		fa_death.position.y += delta * 6.0 # settles, never floats up
		if fa_death_t <= 0.0:
			fa_death.visible = false
	if not hero or not is_instance_valid(hero) or not game_started:
		return
	# grounded pivot: sprite centre placed so feet (anchor y186) sit
	# exactly on player_pos at any squash; lunge moves feet+shadow.
	var lunge := Vector2.ZERO
	var lean := 0.0
	var squash := Vector2.ONE
	var face := _fa_facing_name()
	if fa_arc and is_instance_valid(fa_arc):
		fa_arc.visible = false
	if fa_state != "":
		fa_t += delta
		var p := clampf(fa_t / maxf(fa_dur, 0.01), 0.0, 1.0)
		var side := 1.0 if fa_dir.x >= 0.0 else -1.0
		match fa_state:
			"attack":
				var rev := -1.0 if fa_combo == 2 else 1.0 # combo 2 backhand
				if p < 0.20: # anticipation: coil back (Wyatt: brief)
					var q := p / 0.20
					lean = -0.05 * side * rev * q
					lunge = -fa_dir * 5.0 * q
					squash = Vector2(1.0 + 0.05 * q, 1.0 - 0.06 * q)
					_fa_set_tex("res://assets/sprites/btv_char_hero_%s_%s_v05.png" % [["atk1_windup", "idle", "heavy_windup"][fa_combo - 1], face])
				elif p < 0.55: # strike: lunge + sweep arc through facing
					var q := (p - 0.20) / 0.35
					var e := 1.0 - pow(1.0 - q, 3.0)
					lean = lerpf(-0.05, 0.07, e) * side * rev
					lunge = fa_dir * (16.0 if fa_combo < 3 else 22.0) * e
					squash = Vector2(1.0 + 0.08 * e, 1.0 - 0.05 * e)
					_fa_set_tex("res://assets/sprites/btv_char_hero_atk%d_strike_%s_v05.png" % [fa_combo, face])
					var wt := String(weapon().get("type", "blunt"))
					var col := Color(1.0, 0.72, 0.30, 0.78) if wt == "blunt" else Color(0.85, 0.92, 1.0, 0.78) if wt == "slashing" else Color(0.45, 0.85, 1.0, 0.78)
					var mid := fa_dir.angle()
					var sweep := lerpf(-1.0, 1.0, e) * rev
					_fa_arc_poly(progression.player_pos + Vector2(0, -42), float(weapon().get("reach", 48.0)) + 34.0, mid + sweep * 0.95 - 0.55, mid + sweep * 0.95 + 0.55, col)
				else: # recover to guard
					var q := (p - 0.55) / 0.45
					lean = 0.07 * side * rev * (1.0 - q)
					lunge = fa_dir * 16.0 * (1.0 - q)
					_fa_set_tex("res://assets/sprites/btv_char_hero_walk_2_%s_v05.png" % face)
			"heavy_windup":
				lean = -0.08 * side * p
				lunge = -fa_dir * 7.0 * p
				squash = Vector2(1.0 + 0.06 * p, 1.0 - 0.08 * p)
				_fa_set_tex("res://assets/sprites/btv_char_hero_heavy_windup_%s_v05.png" % face)
			"heavy":
				if p < 0.45:
					var e := 1.0 - pow(1.0 - p / 0.45, 3.0)
					lean = lerpf(-0.08, 0.10, e) * side
					lunge = fa_dir * 26.0 * e
					squash = Vector2(1.0 + 0.12 * e, 1.0 - 0.10 * e)
					_fa_set_tex("res://assets/sprites/btv_char_hero_heavy_slam_%s_v05.png" % face)
					_fa_arc_poly(progression.player_pos + Vector2(0, -42), 96.0, fa_dir.angle() - 1.2, fa_dir.angle() + 1.2, Color(1.0, 0.62, 0.22, 0.65))
				else:
					var q := (p - 0.45) / 0.55
					lean = 0.10 * side * (1.0 - q); lunge = fa_dir * 26.0 * (1.0 - q)
					squash = Vector2(1.12 - 0.12 * q, 0.90 + 0.10 * q)
			"dodge":
				lean = 0.16 * (1.0 if fa_dir.x >= 0.0 else -1.0) * sin(p * PI)
				squash = Vector2(1.0 + 0.10 * sin(p * PI), 1.0 - 0.12 * sin(p * PI))
				_fa_set_tex("res://assets/sprites/btv_char_hero_dodge_%s_v05.png" % face)
				fa_ghost_timer -= delta
				if fa_ghost_timer <= 0.0:
					fa_ghost_timer = 0.045; _fa_spawn_ghost()
			"hurt":
				var q := sin(p * PI)
				lean = -0.07 * side * q; lunge = -fa_dir * 10.0 * q
				hero.modulate = Color(2.2, 0.55, 0.45)
				_fa_set_tex("res://assets/sprites/btv_char_hero_hurt_%s_v05.png" % face)
		if p >= 1.0:
			if fa_state == "hurt":
				hero.modulate = Color(1.12, 1.08, 1.0)
			fa_state = ""; fa_t = 0.0; lean = 0.0; lunge = Vector2.ZERO; squash = Vector2.ONE
	hero.centered = true
	hero.region_enabled = true
	hero.region_rect = Rect2(0, 0, 128, 178) # baked platform cropped (floating fix)
	hero.scale = Vector2(VFQ_CHAR_SCALE, VFQ_CHAR_SCALE) * squash
	hero.rotation = lean
	hero.position = progression.player_pos + lunge + Vector2(sin(lean) * FA_FEET * squash.y, -FA_FEET * squash.y)
	hero.z_index = _depth_z(progression.player_pos.y + lunge.y)
	if fr_hero_shadow:
		fr_hero_shadow.position = progression.player_pos + lunge + Vector2(0, 2)
		fr_hero_shadow.z_index = hero.z_index - 1


func _cf_combo_profile(step: int) -> Dictionary:
	match clampi(step, 1, 3):
		1:
			return {"dmg_mult": 1.0, "reach_bonus": 0.0, "arc_deg": 110.0, "buildup_mult": 1.0, "finisher": false}
		2:
			return {"dmg_mult": 1.18, "reach_bonus": 8.0, "arc_deg": 122.0, "buildup_mult": 1.35, "finisher": false}
		_:
			return {"dmg_mult": 1.5, "reach_bonus": 16.0, "arc_deg": 140.0, "buildup_mult": 1.8, "finisher": true}


func _cf_element_texture(elem: String) -> String:
	# Four-plus distinct painted projectile textures, one per element family.
	var known := ["ash", "ember", "shadow", "poison", "heat", "frost", "lightning", "void"]
	var e := elem if elem in known else "ember"
	return "res://assets/sprites/btv_vfx_proj_%s_v04.png" % e


func _slowmo(scale: float, ms: int) -> void: # K02 overlapping effects: deepest scale, latest end
	Engine.time_scale = minf(Engine.time_scale, scale) if idea_slow_until > Time.get_ticks_msec() else scale
	idea_slow_until = maxi(idea_slow_until, Time.get_ticks_msec() + ms)

func _cf_hitstop(crit: bool, killing: bool) -> void:
	if not crit and not killing:
		return
	_slowmo(0.08, 90 if killing else 55)


func _cf_clear_lock() -> void:
	cf_lock_ref = {}
	cf_lock_tapped = false


func _cf_lock_alive() -> bool:
	return not cf_lock_ref.is_empty() and bool(cf_lock_ref.get("alive", false))


func _cf_lock_pos() -> Vector2:
	return cf_lock_ref.get("pos", progression.player_pos)


func _cf_set_lock(ref: Dictionary) -> Dictionary:
	cf_lock_ref = ref
	var to: Vector2 = _cf_lock_pos() - progression.player_pos
	if to.length() > 6.0:
		hero_facing = to.normalized()
	return cf_lock_ref


func _cf_acquire_lock(range_px: float, cone_deg: float, pointblank_px := 0.0) -> Dictionary:
	# Nearest living enemy in the facing cone (point-blank always counts);
	# active king boss competes on the same terms.
	var best: Dictionary = {}
	var best_d := range_px
	for m in monsters:
		if not m["alive"]:
			continue
		var to: Vector2 = m["pos"] - progression.player_pos
		var d := to.length()
		if d >= best_d:
			continue
		if d >= pointblank_px and rad_to_deg(absf(hero_facing.angle_to(to.normalized()))) > cone_deg:
			continue
		best_d = d
		best = m
	var ab := _st_active_boss()
	if not ab.is_empty():
		var to2: Vector2 = ab["pos"] - progression.player_pos
		var d2 := to2.length()
		if d2 < best_d and (d2 < pointblank_px or rad_to_deg(absf(hero_facing.angle_to(to2.normalized()))) <= cone_deg):
			best = ab["dict"]
	if best.is_empty():
		return {}
	cf_lock_tapped = false
	return _cf_set_lock(best)


func _cf_refresh_lock() -> Dictionary:
	# Locked target died/left: switch to the next nearest enemy, else clear.
	if _cf_lock_alive() and progression.player_pos.distance_to(_cf_lock_pos()) <= 420.0:
		return cf_lock_ref
	_cf_clear_lock()
	return _cf_acquire_lock(280.0, 100.0, 0.0)


func _cf_tap_target(world_pos: Vector2) -> bool:
	# Tap-to-target: the tapped enemy wins, even outside the facing cone.
	var best: Dictionary = {}
	var best_d := 90.0
	for m in monsters:
		if not m["alive"]:
			continue
		var d := world_pos.distance_to(m["pos"])
		if d < best_d:
			best_d = d
			best = m
	var ab := _st_active_boss()
	if not ab.is_empty() and world_pos.distance_to(ab["pos"]) < best_d:
		best = ab["dict"]
	if best.is_empty():
		return false
	_cf_set_lock(best)
	cf_lock_tapped = true
	return true


func _cf_has_telegraph(m: Dictionary) -> bool:
	return cf_telegraphs.has((m["poly"] as Node).get_instance_id())


func _h04_ground_ring(radius: float, color: Color) -> Line2D:
	# H04: thin ellipse ring so hero/enemies separate from dusk ground.
	var ring := Line2D.new()
	var pts := PackedVector2Array()
	for i in range(33):
		var a := TAU * float(i) / 32.0
		pts.append(Vector2(cos(a), sin(a) * 0.42) * radius)
	ring.points = pts
	ring.width = 5.0 # V3: actors must separate from ground at phone width
	ring.default_color = color
	ring.antialiased = true
	var shadow := Polygon2D.new() # V3 soft contact shadow under actor
	shadow.polygon = pts
	shadow.color = Color(0.01, 0.01, 0.03, 0.38)
	shadow.position = Vector2(0, 3)
	shadow.z_index = -2
	ring.add_child(shadow)
	var under := Line2D.new() # L3 dark under-ring: contrast on pale ground too
	under.points = pts
	under.width = 9.0
	under.default_color = Color(0.02, 0.02, 0.04, 0.65)
	under.antialiased = true
	under.position = Vector2(0, 2)
	under.z_index = -1
	ring.add_child(under)
	add_child(ring)
	return ring


func _h04_tick_rings() -> void:
	if h04_hero_ring == null or not is_instance_valid(h04_hero_ring):
		h04_hero_ring = _h04_ground_ring(30.0, Color(1.0, 0.85, 0.45, 0.95))
	h04_hero_ring.position = progression.player_pos + Vector2(0, 6)
	h04_hero_ring.z_index = _depth_z(progression.player_pos.y) - 1
	h04_hero_ring.visible = game_started and not hero_dead
	var seen := {}
	if game_started and not hero_dead:
		# R05: rings only exist within 1100px = exactly the active set.
		for m in (fr_active_monsters if not fr_active_monsters.is_empty() else monsters):
			if not m["alive"] or progression.player_pos.distance_squared_to(m["pos"]) > 1100.0 * 1100.0:
				continue
			var mid := (m["poly"] as Node).get_instance_id()
			seen[mid] = true
			var ring: Line2D = h04_rings.get(mid)
			if ring == null or not is_instance_valid(ring):
				var t: Dictionary = MONSTER_TYPES[m["type"]]
				ring = _h04_ground_ring(maxf(float((t["size"] as Vector2).x) * 0.72, 26.0), Color(1.0, 0.42, 0.30, 0.95)) # L3 alpha up: dark sprites rely on ring
				h04_rings[mid] = ring
			ring.position = m["pos"] + Vector2(0, 6)
			ring.z_index = _depth_z(m["pos"].y) - 1
			ring.visible = true
		# L3: bosses/wardens were unringed ("every enemy" failed, worst east).
		var boss_dicts: Array = []
		if not boss.is_empty(): boss_dicts.append(["bridge", boss])
		if not vt_boss.is_empty(): boss_dicts.append(["tower", vt_boss])
		for bd in [ra_bosses, rb_bosses, rc_bosses, fr_wardens]:
			for bk in bd: boss_dicts.append([String(bk), bd[bk]])
		for pair in boss_dicts:
			var b: Dictionary = pair[1]
			if not b.get("alive", false) or not b.has("pos"): continue
			if progression.player_pos.distance_squared_to(b["pos"]) > 1100.0 * 1100.0: continue
			var bkey := "boss:" + String(pair[0])
			seen[bkey] = true
			var bring: Line2D = h04_rings.get(bkey)
			if bring == null or not is_instance_valid(bring):
				bring = _h04_ground_ring(68.0, Color(1.0, 0.42, 0.30, 0.95))
				h04_rings[bkey] = bring
			bring.position = b["pos"] + Vector2(0, 6)
			bring.z_index = _depth_z(b["pos"].y) - 1
			bring.visible = true
	for key in h04_rings.keys():
		if not seen.has(key):
			var ring = h04_rings[key]
			if is_instance_valid(ring):
				(ring as Line2D).queue_free()
			h04_rings.erase(key)


func _k03_hit_radius(type_id: String) -> float: # K03 decal = real hit footprint
	match type_id:
		"crawler": return 52.0
		"wahsh_altin": return 110.0
		"ghatis_saghir": return 90.0
		"sand_crawler": return 80.0
		"blower": return 76.0
		"frost_wolf", "foundry_guard", "ice_sculptor": return 72.0
		"haris_alarchive", "haris_alfaragh", "haris_albawwar": return 86.0
		_: return 64.0

func _cf_telegraph_decal(key: int, pos: Vector2, radius: float, color: Color) -> void:
	var decal: Polygon2D = cf_telegraphs.get(key)
	if decal == null or not is_instance_valid(decal):
		decal = Polygon2D.new()
		var pts := PackedVector2Array()
		for i in range(28):
			var a := TAU * float(i) / 28.0
			pts.append(Vector2(cos(a), sin(a) * 0.42) * radius)
		decal.polygon = pts
		add_child(decal)
		var edge := Line2D.new() # H04 bright rim: warning survives dusk tint
		var epts := PackedVector2Array(pts)
		epts.append(pts[0])
		edge.points = epts
		edge.width = 4.0
		edge.default_color = Color(1.0, 0.30, 0.18, 0.95)
		edge.antialiased = true
		decal.add_child(edge)
		decal.set_meta("base_radius", radius)
		cf_telegraphs[key] = decal
	decal.scale = Vector2.ONE * radius / maxf(float(decal.get_meta("base_radius", radius)), 1.0)
	decal.position = pos + Vector2(0, 6)
	decal.color = color
	decal.visible = true
	if key >= 770001 and key <= 770004: decal.set_meta("r01_ttl", 1.5) # R01 signature warning persists
	decal.z_index = _depth_z(pos.y) - 2 # ground decal, under the sprite


func _cf_ring_fx(pos: Vector2, radius: float, color: Color) -> void:
	var ring := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(32):
		var a := TAU * float(i) / 32.0
		pts.append(Vector2(cos(a), sin(a) * 0.45) * radius)
	ring.polygon = pts
	ring.position = pos + Vector2(0, 6)
	ring.color = color
	ring.z_index = _depth_z(pos.y) + 3
	add_child(ring)
	cf_skill_fx.append({"node": ring, "timer": 0.35})


func _cf_tick(delta: float) -> void:
	_h04_tick_rings()
	if cf_combo_window > 0.0:
		cf_combo_window -= delta
		if cf_combo_window <= 0.0:
			cf_combo_step = 0
	var dead_fx: Array = []
	for fx in cf_skill_fx:
		fx["timer"] = float(fx["timer"]) - delta
		var node := fx["node"] as Polygon2D
		if is_instance_valid(node):
			node.color.a = clampf(float(fx["timer"]) / 0.35, 0.0, 1.0) * 0.5
			node.scale += Vector2.ONE * delta * 1.6
		if float(fx["timer"]) <= 0.0:
			dead_fx.append(fx)
	for fx in dead_fx:
		if is_instance_valid(fx["node"]):
			(fx["node"] as Polygon2D).queue_free()
		cf_skill_fx.erase(fx)
	# Ground telegraphs: every melee wind-up paints its strike footprint.
	var seen := {}
	if game_started and not hero_dead:
		# R05: only active mobs can be telegraphing (others never update).
		for m in (fr_active_monsters if not fr_active_monsters.is_empty() else monsters):
			if not m["alive"] or String(m["state"]) != "telegraph":
				continue
			if progression.player_pos.distance_squared_to(m["pos"]) > 900.0 * 900.0:
				continue
			var mid := (m["poly"] as Node).get_instance_id()
			seen[mid] = true
			var t: Dictionary = MONSTER_TYPES[m["type"]]
			var radius := _k03_hit_radius(String(m["type"])) # K03 true footprint
			var pulse := 0.42 + 0.16 * sin(Time.get_ticks_msec() / 70.0) # H04 floor raised
			_cf_telegraph_decal(mid, m["pos"], radius, Color(0.85, 0.16, 0.10, pulse))
		if heavy_windup >= 0.0: # hero AoE wind-up footprint
			seen[-1] = true
			_cf_telegraph_decal(-1, progression.player_pos, 96.0, Color(0.95, 0.72, 0.25, 0.30))
	for key in cf_telegraphs.keys():
		var _d = cf_telegraphs[key]
		if is_instance_valid(_d) and float((_d as Polygon2D).get_meta("r01_ttl", 0.0)) > 0.0:
			(_d as Polygon2D).set_meta("r01_ttl", float((_d as Polygon2D).get_meta("r01_ttl")) - delta)
			seen[key] = true # R01 keep boss signature decal, rim+shape not colour only
		if not seen.has(key):
			var decal = cf_telegraphs[key]
			if is_instance_valid(decal):
				(decal as Polygon2D).queue_free()
			cf_telegraphs.erase(key)
	# Lock marker ring under the locked enemy; auto-switch on death.
	if _cf_lock_alive():
		if cf_lock_marker == null or not is_instance_valid(cf_lock_marker):
			cf_lock_marker = Polygon2D.new()
			var pts := PackedVector2Array()
			for i in range(24):
				var a := TAU * float(i) / 24.0
				pts.append(Vector2(cos(a), sin(a) * 0.42) * 34.0)
			cf_lock_marker.polygon = pts
			cf_lock_marker.color = Color(0.95, 0.72, 0.25, 0.35)
			add_child(cf_lock_marker)
		cf_lock_marker.position = _cf_lock_pos() + Vector2(0, 6)
		cf_lock_marker.z_index = _depth_z(_cf_lock_pos().y) - 1
		cf_lock_marker.visible = game_started and not hero_dead
	elif not cf_lock_ref.is_empty():
		_cf_refresh_lock()
		if cf_lock_marker and is_instance_valid(cf_lock_marker):
			cf_lock_marker.visible = _cf_lock_alive()


func _p22_free_interior() -> void:
	if fr_dungeon_interior and is_instance_valid(fr_dungeon_interior):
		fr_dungeon_interior.queue_free()
	fr_dungeon_interior = null
	fr_dungeon_chest_spr = null
	fr_dungeon_gate_spr = null


func _p22_cleanup() -> void:
	# Remove this run's monsters entirely: no respawn ghosts, no soft-lock.
	for m in fr_dungeon_monsters:
		monsters.erase(m)
		fr_active_monsters.erase(m)
		for key in ["poly", "bar", "bar_bg"]:
			var n = m.get(key)
			if n and is_instance_valid(n):
				(n as Node).queue_free()
	fr_dungeon_monsters.clear()
	fr_dungeon_miniboss = {}
	fr_dungeon_wave = 0
	fr_dungeon_exit_unlocked = false
	fr_dungeon_chest_claimed = false
	fr_dungeon_walls = []
	fr_dungeon_traps = []
	fr_dungeon_active = ""
	_p22_free_interior()
