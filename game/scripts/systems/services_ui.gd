extends "res://scripts/systems/towns_dungeons_tower.gd"

## Beyond the Veil — NPC services, menus, map, name entry, intro, TYPHON logo.
## P3-5 module split: part of one inheritance chain (state_data -> ... -> save_title_flow -> main.gd).
## Shared state lives in state_data.gd; callees are always in this or an earlier file.




func _build_journal(layer: CanvasLayer) -> void:
	journal_panel = _make_panel(layer, Vector2(350, 64), Vector2(900, 772))
	journal_panel.visible = false
	journal_title = _hud_label(layer, Vector2(400, 82), Vector2(800, 52), 34, Color("#F2B544"))
	journal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	journal_title.visible = false
	journal_scroll = ScrollContainer.new()
	journal_scroll.position = Vector2(410, 148)
	journal_scroll.size = Vector2(780, 574)
	journal_scroll.layout_direction = Control.LAYOUT_DIRECTION_LTR
	journal_scroll.visible = false
	layer.add_child(journal_scroll)
	journal_list = VBoxContainer.new()
	journal_list.custom_minimum_size = Vector2(756, 0)
	journal_list.layout_direction = Control.LAYOUT_DIRECTION_LTR
	journal_list.add_theme_constant_override("separation", 18)
	journal_scroll.add_child(journal_list)
	journal_close_btn = _style_btn(Button.new(), 22)
	journal_close_btn.text = _journal_text("close_ar")
	journal_close_btn.position = Vector2(610, 742)
	journal_close_btn.size = Vector2(380, 56)
	journal_close_btn.visible = false
	journal_close_btn.pressed.connect(func() -> void: _close_journal())
	layer.add_child(journal_close_btn)


func _close_journal() -> void:
	if journal_panel:
		journal_panel.visible = false
		journal_title.visible = false
		journal_scroll.visible = false
		journal_close_btn.visible = false


func _build_world() -> void:
	var ash_tiles := ["a", "b", "c"]
	for x in range(0, 800, 64):
		for y in range(0, 900, 64):
			_sprite("res://assets/sprites/btv_tile_ash_ground_%s_v01.png" % ash_tiles[(x / 64 + y / 64) % 3], Vector2(x, y), 2.0, -100)
	for x in range(800, 2400, 64):
		for y in range(0, 900, 64):
			_sprite("res://assets/sprites/btv_tile_scorched_ground_%s_v01.png" % ("a" if (x / 64 + y / 64) % 2 == 0 else "b"), Vector2(x, y), 2.0, -100)
	# blend hub/valley seam: alpha crossfade columns + scattered transition props
	for bx in range(704, 896, 64):
		for y in range(0, 900, 64):
			var blend_file := "btv_tile_scorched_ground_a_v01.png" if bx < 800 else "btv_tile_ash_ground_b_v01.png"
			var blend := _sprite("res://assets/sprites/" + blend_file, Vector2(bx, y), 2.0, -99)
			blend.modulate.a = 0.22 if bx == 704 else (0.45 if bx == 768 else 0.30)
			seam_overlays += 1
	for sp in [Vector2(752, 120), Vector2(816, 300), Vector2(760, 540), Vector2(824, 760)]:
		_sprite("res://assets/sprites/btv_tile_ruined_stone_v01.png", sp, 1.0, -98)
		seam_overlays += 1
	for patch in patches: # ember burn hazard decal (designer sprite)
		var decal := _sprite("res://assets/sprites/btv_decal_ember_patch_v01.png", patch.position, 1.0, -50)
		decal.scale = Vector2(patch.size.x / 128.0, patch.size.y / 80.0)
	_sprite("res://assets/sprites/btv_tile_cracked_circle_v01.png", flame_pos - Vector2(64, 32), 2.0, -90)
	prop_sprites.append({"pos": flame_pos, "spr": _sprite("res://assets/sprites/btv_prop_blue_flame_brazier_v01.png", flame_pos - Vector2(32, 96))})
	prop_sprites.append({"pos": anvil_pos, "spr": _sprite("res://assets/sprites/btv_prop_anvil_v01.png", anvil_pos - Vector2(32, 64))})
	prop_sprites.append({"pos": npc_pos, "spr": _sprite("res://assets/sprites/btv_npc_rasif_idle_v01.png", npc_pos - Vector2(32, 96))})
	_vs_build_world()
	ash_pile_poly = _sprite("res://assets/sprites/btv_prop_ash_pile_v01.png", Vector2(-200, -200), 1.0)
	ash_pile_poly.visible = progression.ash_pile_seals > 0
	# nodes: 3 iron + 4 trees hub/valley edge, 1 rich guarded in valley
	_add_node("node_cold_iron", Vector2(700, 220))
	_add_node("node_cold_iron", Vector2(880, 640))
	_add_node("node_cold_iron", Vector2(1020, 420))
	_add_node("node_cold_iron_rich", Vector2(1420, 430))
	_add_node("node_ash_tree", Vector2(620, 700))
	_add_node("node_ash_tree", Vector2(760, 480))
	_add_node("node_ash_tree", Vector2(660, 140))
	_add_node("node_ash_tree", Vector2(900, 180))
	# monsters: 4 crawlers, 3 dancers, 1 blower deep in the valley.
	# P0-5: first shielded mob sits past the rich node / first-sword route,
	# isolated from other spawns, so the heavy tutorial lands first.
	for p in [Vector2(950, 300), Vector2(1000, 560), Vector2(1120, 380), Vector2(920, 760)]:
		_add_monster("crawler", p)
	for p in [Vector2(1200, 250), Vector2(1250, 650), Vector2(1350, 520)]:
		_add_monster("dancer", p)
	_add_monster("blower", Vector2(1700, 700))
	_add_node("node_cold_iron", Vector2(1500, 250))
	_add_node("node_ash_tree", Vector2(1580, 680))
	_add_monster("crawler", Vector2(1500, 520))
	_add_monster("dancer", Vector2(1620, 350))
	_ra_build_world() # after base nodes/monsters so indices stable
	_rb_build_world() # RB after RA, indices stable
	_rc_build_world() # RC after RB
	_mx_build_world() # v1.1 outer bands append-only, indices stable
	_p2_build_world() # v1.1 phase2 tower/stable/pets/mounts (append-only)
	_fr_build_world() # final push East/events (append-only)
	_lair_build_doors() # v2.3 boss lair doors
	_v02_build_world() # V02 valley layout
	hero = _sprite("res://assets/sprites/btv_char_hero_idle_down_v01.png", progression.player_pos - Vector2(32, 96))
	hero.visible = true
	hero.modulate = Color(1.10, 1.06, 1.0) # hero reads against ground
	hero.z_index = _depth_z(progression.player_pos.y)
	fr_hero_shadow = Polygon2D.new()
	fr_hero_shadow.polygon = PackedVector2Array([Vector2(-26,0),Vector2(-14,-7),Vector2(14,-7),Vector2(26,0),Vector2(14,7),Vector2(-14,7)])
	fr_hero_shadow.color = Color(0,0,0,0.45)
	fr_hero_shadow.position = progression.player_pos + Vector2(0, 2)
	add_child(fr_hero_shadow)
	camera = Camera2D.new()
	camera.zoom = Vector2(1.5, 1.5)
	camera.position = progression.player_pos
	camera.limit_left = int(WORLD.position.x)
	camera.limit_top = int(WORLD.position.y)
	camera.limit_right = int(WORLD.position.x + WORLD.size.x)
	camera.limit_bottom = int(WORLD.position.y + WORLD.size.y)
	camera.position_smoothing_enabled = false # set to player_pos every frame; smoothing left hero off-center
	camera.anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
	add_child(camera)
	camera.make_current()
	_fr_chunk_manager(true)
	_apply_depth()


func _collect_hud_controls(layer: CanvasLayer) -> void:
	hud_controls.clear()
	var excluded: Array = [title_panel, pause_panel, dialogue_box, dialogue_label, memory_card, memory_label, exit_confirm_panel, service_panel, service_title, service_body, boss_bar, boss_bar_bg, boss_name_label, boss_portrait, ctl_boss_frame, dialogue_portrait, ctl_heart, journal_panel, journal_title, journal_scroll, journal_close_btn] # P1-4: journal never leaks into hub HUD
	for c in exit_confirm_controls:
		excluded.append(c)
	excluded.append(pause_panel.get_meta("label"))
	for c in title_panel.get_meta("controls"):
		excluded.append(c)
	for k in setting_controls:
		excluded.append(setting_controls[k])
	for c in layer.get_children():
		if c is Control and not excluded.has(c):
			hud_controls.append(c)


func _hide_title() -> void:
	if tf_playing: _tf_skip() # logo never overlays gameplay / eats Back
	title_panel.visible = false
	if lt_done and lt_active: _lt_set_active(false) # live title off instantly
	for c in title_panel.get_meta("controls"):
		(c as Control).visible = false


func _update_prompt() -> void:
	var txt := _fr_prompt()
	if txt == "": txt = _p2_prompt()
	if txt == "": txt = _n04_prompt() # N04 prompt mirrors interact priority
	if txt == "":
		txt = _vs_prompt() if fishing_state != "" else _mx_prompt()
	if txt == "": txt = _rc_prompt()
	if txt == "": txt = _rb_prompt()
	if txt == "": txt = _ra_prompt()
	if txt == "":
		txt = _vs_prompt()
	if txt != "":
		prompt_label.text = txt
		return
	var pos := progression.player_pos
	if pos.distance_to(npc_pos) <= 72.0 and not (pos.distance_to(flame_pos) <= INTERACT_RANGE and pos.distance_to(flame_pos) < pos.distance_to(npc_pos)):
		txt = "تفاعل: تحدّث مع رَاسِف"
	elif progression.ash_pile_seals > 0 and pos.distance_to(progression.ash_pile_pos) <= INTERACT_RANGE:
		txt = "تفاعل: استعد أختامك من الرماد"
	elif pos.distance_to(flame_pos) <= INTERACT_RANGE:
		txt = "تفاعل: اللهب الأزرق — راحة / طبخ / جرعة"
	elif pos.distance_to(anvil_pos) <= INTERACT_RANGE:
		txt = "تفاعل: اصنع عند السندان"
	else:
		var n := nearest_node()
		if not n.is_empty():
			txt = "تفاعل (اضغط مطولًا): " + ("عدّن " if String(NODE_TYPES[n["type"]]["skill"]) == "mining" else "اقطع ") + String(NODE_TYPES[n["type"]]["name_ar"]) + " (درجة %d)" % int(NODE_TYPES[n["type"]].get("tier", 1))
	prompt_label.text = txt


func _vs_build_world() -> void:
	_vs_prop("btv_npc_qatir_idle_v01", qatir_pos)
	_vs_prop("btv_npc_barbur_idle_v01", barbour_pos)
	_vs_prop("btv_npc_shuaa_idle_v01", shuaa_pos)
	_vs_prop("btv_prop_bank_chest_v01", bank_pos)
	_vs_prop("btv_prop_board_of_whispers_v01", board_pos)
	_vs_prop("btv_prop_merchant_stall_v01", shuaa_pos + Vector2(70, -10))
	_vs_prop("btv_prop_forge_v01", qatir_pos + Vector2(-80, 20))
	_vs_prop("btv_prop_fishing_pool_v01", pool_pos, 3.0)
	_vs_prop("btv_prop_flame_shrine_v01", shrine_valley_pos)
	# bridge arena deck + rails + gate + anchors + braziers
	for x in range(int(BOSS_DECK.position.x), int(BOSS_DECK.position.x + BOSS_DECK.size.x), 64):
		for y in range(int(BOSS_DECK.position.y), int(BOSS_DECK.position.y + BOSS_DECK.size.y), 64):
			_sprite("res://assets/sprites/btv_tile_bridge_plank_%s_v01.png" % ("a" if (x / 64 + y / 64) % 2 == 0 else "b"), Vector2(x, y), 2.0, -90)
	for x in range(int(BOSS_DECK.position.x), int(BOSS_DECK.position.x + BOSS_DECK.size.x), 64):
		_sprite("res://assets/sprites/btv_prop_bridge_rail_v01.png", Vector2(x, BOSS_DECK.position.y - 32), 2.0, -80)
		_sprite("res://assets/sprites/btv_prop_bridge_rail_v01.png", Vector2(x, BOSS_DECK.position.y + BOSS_DECK.size.y), 2.0, -80)
	_vs_prop("btv_prop_bridge_gate_v01", Vector2(BOSS_DECK.position.x + BOSS_DECK.size.x + 30, 450), 2.5)
	_vs_boss_reset()
	lantern_light = PointLight2D.new()
	lantern_light.energy = 0.0
	lantern_light.texture_scale = 4.0
	add_child(lantern_light)


# ---- V02 valley layout: landmark, 2 side paths, shortcut, cave, elite, lore ----
const V02_LANDMARK := Vector2(1500, 110)
const V02_CAVE := Vector2(1880, 150)
const V02_ELITE := Vector2(1810, 230)
const V02_SHORTCUT_WEST := Vector2(950, 720)
const V02_SHORTCUT_EAST := Vector2(1900, 720)
const V02_LORE := [
	{"id": "v02_lore_anchor", "pos": Vector2(1050, 180), "text": "لوح المرساة: «أربع مراسٍ باردة تُمسك الجسر. اكسرها، يسقط الدرع.»", "text_en": "Anchor tablet: \u201cFour cold anchors hold the bridge. Break them, and the shield falls.\u201d"},
	{"id": "v02_lore_toll", "pos": Vector2(1400, 720), "text": "لوح الرسم: «حارس الجسر لا يطلب مالًا. يطلب أن تعود أخفّ مما جئت.»", "text_en": "Toll tablet: \u201cThe Bridge Keeper does not ask for money. He asks that you return lighter than you came.\u201d"},
	{"id": "v02_lore_cave", "pos": Vector2(1720, 180), "text": "نقشٌ على الصخر: «خلف أشجار الرماد، كهفٌ نسيه الرسم. فيه جمرٌ لا يبرد.»", "text_en": "Inscription on the rock: \u201cBehind the ash trees, a cave the toll forgot. In it, ember that does not cool.\u201d"},
]

func _v02_build_world() -> void:
	# tall landmark, culling-exempt, seen from hub approach
	_mx_landmark("btv_prop_chain_anchor_v01", V02_LANDMARK, 7.0)
	_mx_landmark("btv_prop_bridge_gate_v01", V02_LANDMARK + Vector2(0, 90), 3.0)
	# two side paths: north to cave/elite, south to lore/shortcut
	for x in range(880, 1920, 64):
		_sprite("res://assets/sprites/btv_tile_ruined_stone_v01.png", Vector2(x, 168), 1.0, -95)
		_sprite("res://assets/sprites/btv_tile_ruined_stone_v01.png", Vector2(x, 708), 1.0, -95)
	# hidden cave: dark gate behind ash trees, cache inside
	var cave := _vs_prop("btv_prop_bridge_gate_v01", V02_CAVE, 3.0)
	cave.modulate = Color(0.25, 0.22, 0.30)
	for off in [Vector2(-90, 30), Vector2(90, 30), Vector2(0, 80)]:
		_vs_prop("btv_prop_ash_tree_v01", V02_CAVE + off, 2.5)
	_vs_prop("btv_mx_prop_secret_cache_v01", V02_CAVE + Vector2(0, -70), 1.5)
	# elite guarding cave mouth
	_add_monster("dancer", V02_ELITE)
	var elite: Dictionary = monsters[monsters.size() - 1]
	elite["elite"] = true
	elite["hp_mult"] = 6.0
	elite["hp"] = int(elite["hp"]) * 6
	elite["max_hp"] = elite["hp"]
	(elite["poly"] as Sprite2D).modulate = Color(1.3, 0.75, 0.55)
	(elite["poly"] as Sprite2D).scale *= 1.35
	# lore tablets + shortcut doors
	for lore in V02_LORE:
		_vs_prop("btv_prop_archive_pillar_v01", lore["pos"], 1.2)
	_vs_prop("btv_prop_bridge_gate_v01", V02_SHORTCUT_WEST, 2.0)
	_vs_prop("btv_prop_bridge_gate_v01", V02_SHORTCUT_EAST, 2.0)
	_v03_build_world() # V03 valley life
	_w02_build_world() # W02 regions valley standard
	_n04_build_world() # N04 side-story people (forest..throne; valley = وهج)

# ---- V03 valley life: 3 named people, daily places, post-boss lines ----
# Work in the grey dawn/dusk, gather at the ember brazier in ember dusk,
# home in deep dusk. Lines change once حارس الجسر falls; never a gate.
const V03_PEOPLE := [
	{"id": "wahaj", "name_ar": "وَهَج", "role_ar": "صبيّ الجنّ المتدرّب",
		"sprite": "btv_npc_town_lantern_town_3_idle_v04", "tint": Color(1.15, 0.85, 0.65),
		"work": Vector2(1420, 270), "social": Vector2(1450, 560), "home": Vector2(1250, 800),
		"name_en": "Wahaj", "role_en": "Jinni apprentice boy", "work_en": "At the high anchor", "social_en": "At the ember brazier", "home_en": "In his camp south of the valley", "before_en": ["\u201cYou hold cold iron and your skin does not burn! Teach me how you do that, {hero}.\u201d", "\u201cThe Bridge Keeper clinks his chains every dusk. I count the clinks from here.\u201d"], "after_en": ["\u201cThe chains have fallen silent! The bridge became a road, not a mouth. Will you teach me smithing now?\u201d", "\u201cI gathered a link from the keeper\u2019s chain. Cold... still cold. Strange.\u201d"],
		"work_ar": "عند المرساة العالية", "social_ar": "عند موقد الجمر", "home_ar": "في مخيّمه جنوب الوادي",
		"before": ["«أنت تمسك الحديد البارد ولا يحترق جلدك! علّمني كيف تفعل ذلك، يا {hero}.»",
			"«حارس الجسر يقرع سلاسله كلّ غسق. أَعُدُّ القرعات من هنا.»"],
		"after": ["«سكتت السلاسل! صار الجسر طريقًا لا فمًا. هل تعلّمني الحدادة الآن؟»",
			"«جمعتُ حلقةً من سلسلة الحارس. باردةٌ... ما زالت باردةً. عجيب.»"]},
	{"id": "suhayla", "name_ar": "سُهَيْلَة", "role_ar": "جامعة بخور اللبان",
		"sprite": "btv_npc_town_reed_port_2_idle_v04", "tint": Color(0.95, 1.05, 0.85),
		"work": Vector2(1150, 640), "social": Vector2(1550, 545), "home": Vector2(1020, 800),
		"name_en": "Suhayla", "role_en": "Frankincense gatherer", "work_en": "Among the ash trees", "social_en": "At the ember brazier", "home_en": "In her camp south of the valley", "before_en": ["\u201cI gather frankincense from ash bark. Its incense calms gatherings, not the Bridge Keeper.\u201d", "\u201cIf you cross the bridge, do not carry your anger with you. The toll takes the heaviest thing first.\u201d"], "after_en": ["\u201cYou crossed, and the valley breathes again. Tonight\u2019s gathering is in your name.\u201d", "\u201cThe frankincense smells sweeter since the ringing stopped. Or I became lighter.\u201d"],
		"work_ar": "بين أشجار الرماد", "social_ar": "عند موقد الجمر", "home_ar": "في مخيّمها جنوب الوادي",
		"before": ["«أجمع اللبان من لحاء الرماد. بخوره يهدّئ المجالس، لا حارس الجسر.»",
			"«إن عبرتَ الجسر، فلا تحمل معك غضبك. الرسم يأخذ الأثقل أولًا.»"],
		"after": ["«عبرتَ وعاد الوادي يتنفّس. مجلس الليلة باسمك.»",
			"«صار اللبان أطيبَ رائحةً منذ سكت الرنين. أو صرتُ أنا أخفّ.»"]},
	{"id": "atiq", "name_ar": "عَتِيق", "role_ar": "حارسُ الرسمِ القديمُ",
		"sprite": "btv_npc_town_salt_market_0_idle_v04", "tint": Color(0.85, 0.85, 1.0),
		"work": Vector2(1870, 470), "social": Vector2(1650, 560), "home": Vector2(1150, 215),
		"name_en": "Atiq", "role_en": "Old toll warden", "work_en": "At the bridge entrance", "social_en": "At the ember brazier", "home_en": "In his camp north of the valley", "before_en": ["\u201cI used to record the crossing toll before the keeper took my place. Look at his four anchors, not at his face.\u201d", "\u201cEveryone who crossed before you left something. Some left their name.\u201d"], "after_en": ["\u201cThe toll has ended, {hero}. I wrote your name on the last page, then closed the ledger.\u201d", "\u201cI sit by the bridge now to enjoy the silence. Try it; it is the most precious thing that crossed.\u201d"],
		"work_ar": "عند مدخل الجسر", "social_ar": "عند موقد الجمر", "home_ar": "في مخيّمه شمال الوادي",
		"before": ["«كنتُ أدوّن رسم العبور قبل أن يأخذ الحارس مكاني. انظر إلى مراسيه الأربع، لا إلى وجهه.»",
			"«كلّ من عبر قبلك ترك شيئًا. بعضهم ترك اسمه.»"],
		"after": ["«انتهى الرسم، يا {hero}. دوّنتُ اسمك في آخر صفحة، ثم أغلقتُ الدفتر.»",
			"«أجلس عند الجسر الآن لأستمتع بالصمت. جرّبه، إنه أثمن ما عبر.»"]},
]
var v03_sprites: Dictionary = {} # id -> {spr, label}

func _v03_phase() -> String:
	var h = progression.day_time
	if h >= 19.0 or h < 5.5: return "home"
	if h >= 17.0: return "social"
	return "work"

func _v03_person(id: String) -> Dictionary:
	for p in V03_PEOPLE:
		if String(p["id"]) == id: return p
	return {}

func _v03_pos(id: String) -> Vector2:
	var p := _v03_person(id)
	return p[_v03_phase()] if not p.is_empty() else Vector2.ZERO

func _v03_bridge_down() -> bool:
	return "boss_bridge_keeper" in progression.defeated_bosses

func _v03_line(id: String) -> String:
	var p := _v03_person(id)
	if p.is_empty(): return ""
	var lines: Array = p[("after_en" if _lang() == "en" else "after") if _v03_bridge_down() else ("before_en" if _lang() == "en" else "before")]
	var visits = int(progression.lw_npc_memory.get("v03:" + id, 0))
	return String(lines[visits % lines.size()])

func _v03_build_world() -> void:
	_vs_prop("btv_prop_brazier_v05", Vector2(1550, 600), 1.6) # ember-dusk gathering fire
	for p in V03_PEOPLE:
		var pos: Vector2 = p[_v03_phase()]
		var spr = _vs_prop(String(p["sprite"]), pos)
		spr.modulate = p["tint"]
		var lab = _label(_locf(p, "name_ar"), pos + Vector2(-200, -145), 17, Color("#E8D9B0"))
		v03_sprites[String(p["id"])] = {"spr": spr, "label": lab}

func _v03_update_schedules() -> void:
	for id in v03_sprites:
		var np := _v03_pos(String(id))
		var entry: Dictionary = v03_sprites[id]
		_npc_orient(entry["spr"] as Sprite2D, np - (entry.get("pos", np) as Vector2))
		entry["pos"] = np
		(entry["spr"] as Sprite2D).position = np - Vector2(32, 96)
		(entry["label"] as Label).position = np + Vector2(-200, -145)

func _fr_update_schedules() -> void:
	super()
	_v03_update_schedules()

func _v03_nearest(pos: Vector2) -> String:
	var best := ""
	var best_d := 80.0
	for p in V03_PEOPLE:
		var d := pos.distance_to(_v03_pos(String(p["id"])))
		if d <= best_d:
			best_d = d
			best = String(p["id"])
	return best

func _v03_open(id: String) -> String:
	var p := _v03_person(id)
	_qst_event("talk", "v03:" + id, 1)
	var line := _v03_line(id).replace("{hero}", progression.hero_name)
	progression.lw_npc_memory["v03:" + id] = int(progression.lw_npc_memory.get("v03:" + id, 0)) + 1
	var place := _locf(p, _v03_phase() + "_ar")
	var react := _n03_reaction_line()
	var acts: Array = _n04_actions("valley") if id == "wahaj" else []
	acts.append([_tr("اسأل عن الجسر", "Ask about the bridge"), func() -> void:
			_vs_say("%s: %s" % [_locf(p, "name_ar"), _tr("«الجسر مفتوح، والطريق لك.»", "\u201cThe bridge is open, and the road is yours.\u201d") if _v03_bridge_down() else _tr("«اكسر المراسي الباردة الأربع، يسقط درع الحارس.»", "\u201cBreak the four cold anchors, and the keeper\u2019s shield falls.\u201d")])
			_vs_close_service()])
	_vs_open_service("%s — %s" % [_locf(p, "name_ar"), _locf(p, "role_ar")],
		"%s: %s%s\n(%s · %s)" % [_locf(p, "name_ar"), line, ("\n" + react) if react != "" else "", place, _fr_phase_ar()], acts)
	autosave()
	return "v03:" + id

# ---- N02 Whisperer / N03 reactions / N04 side stories (valley+forest) ----
# Story only: reads progression+memory, gates nothing, once per whisper id.
const N02_LINES := {
	"whisper_first_shard": "الهمّاس: «أول قطعة من الختم في يد من طين. الملوك لم يتفقوا قطّ... لكنك لست ملكًا.»",
	"whisper_first_bridge": "الهمّاس: «بدأتَ بالجسر. كل الطرق بعد الجسر أرخص... وكلها تصل إليّ.»",
	"whisper_first_hard": "الهمّاس: «اخترتَ الأصعب أولًا. هذا ما فعله الملك السابع أيضًا. اسأل عرشه كيف انتهى.»",
	"whisper_second_shard": "الهمّاس: «قطعتان. بقيت واحدة ويُفتح باب العرش. هل تريد الباب... أم تريد ما خلفه؟»",
	"whisper_third_shard": "الهمّاس: «ثلاث. صارت لك الأغلبية. العرش ينتظر، والشجرة أيضًا. واحد منهما فقط ينتظر بصبر.»",
	"whisper_six_shards": "الهمّاس: «ستّ كلها. لم يطلب منك أحد هذا. هكذا تبدأ العهود.»",
	"whisper_first_death": "الهمّاس: «سقطتَ، وقمتَ. الرماد يحفظ مالك، وأنا أحفظ عدد مرّاتك.»",
	"whisper_repeated_death": "الهمّاس: «هو لا يتعب، وأنت لا تتوقف. أستطيع أن أجعل ضربتك أثقل... والثمن صغير: ذكرى واحدة لا تحتاجها.»",
	"whisper_ten_deaths": "الهمّاس: «عشر مرّات عدتَ من الرماد. البيت الذي تبحث عنه... هل ما زال ينتظر؟»",
	"whisper_deathless": "الهمّاس: «لم تسقط قطّ. من لا يسقط، لا يعرف أين الأرض.»",
	"whisper_mercy": "الهمّاس: «ترحم الغرباء، فيمشي اسمك قبلك طيّبًا. أستطيع أن أجعله يمشي أسرع... إن تركتَ لي اختيار الطريق.»",
	"whisper_cruel": "الهمّاس: «تأخذ ما تريد، فتثقل الأسعار عليك. عندي سعر واحد لا يثقل أبدًا: أن تصغي مرة واحدة.»",
	"whisper_helped": "الهمّاس: «أعطيتَ من وقتك لغريب. أنا لا أعطي مجانًا أبدًا... ولهذا أراقبك.»",
	"whisper_melee": "الهمّاس: «حديدك البارد لا يخضع لوعودي. لكن يدك التي تحمل المطرقة... من يحملها حين تتعب؟»",
	"whisper_mage": "الهمّاس: «تقرأ كتب النار بيد من طين. كل صفحة تقرؤها، أقرأ أنا صفحة منك.»",
	"whisper_archer": "الهمّاس: «تصيب من بعيد ولا تقترب. أنا أيضًا لا أقترب أبدًا. انظر كم نتشابه.»",
	"whisper_duelist": "الهمّاس: «نصلك يرقص ولا يثبت. علّمني الرقصة، وأعلّمك أين تنتهي.»",
	"whisper_seal_scribe": "الهمّاس: «تكتب الختم على جلودهم. أنا أكتبه على الأبواب. كلانا يعرف ثمن الحبر.»",
	"whisper_anvil_warden": "الهمّاس: «تحمل السندان كأنه درع. حين تتعب ذراعك، سأحمله عنك... بثمن صغير.»",
	"whisper_listened": "الهمّاس: «أصغيتَ مرة. الإصغاء عادة، والعادة باب.»",
	"whisper_ngplus": "الهمّاس: «أكلتَ، وعدتَ، والعالم نسي. أنا لم أنسَ. هل تريد أن نتظاهر أن هذه أول مرة؟»",
}
const N02_LINES_EN := {
	"whisper_first_shard": "Al-Hammas: \u201cThe first piece of the seal in a hand of clay. The kings never agreed... but you are not a king.\u201d",
	"whisper_first_bridge": "Al-Hammas: \u201cYou began with the bridge. Every road after the bridge is cheaper... and they all reach me.\u201d",
	"whisper_first_hard": "Al-Hammas: \u201cYou chose the hardest first. That is what the Seventh King did too. Ask his throne how it ended.\u201d",
	"whisper_second_shard": "Al-Hammas: \u201cTwo pieces. One remains and the throne door opens. Do you want the door... or what is behind it?\u201d",
	"whisper_third_shard": "Al-Hammas: \u201cThree. The majority is yours. The throne waits, and the tree too. Only one of them waits patiently.\u201d",
	"whisper_six_shards": "Al-Hammas: \u201cAll six. No one asked this of you. That is how covenants begin.\u201d",
	"whisper_first_death": "Al-Hammas: \u201cYou fell, and rose. The ash keeps your money, and I keep your count.\u201d",
	"whisper_repeated_death": "Al-Hammas: \u201cHe does not tire, and you do not stop. I can make your blow heavier... and the price is small: one memory you do not need.\u201d",
	"whisper_ten_deaths": "Al-Hammas: \u201cTen times you returned from the ash. The home you search for... is it still waiting?\u201d",
	"whisper_deathless": "Al-Hammas: \u201cYou never fell. Whoever never falls does not know where the ground is.\u201d",
	"whisper_mercy": "Al-Hammas: \u201cYou show mercy to strangers, so your name walks before you, kindly. I can make it walk faster... if you leave me the choice of road.\u201d",
	"whisper_cruel": "Al-Hammas: \u201cYou take what you want, so prices weigh on you. I have one price that never weighs: that you listen once.\u201d",
	"whisper_helped": "Al-Hammas: \u201cYou gave of your time to a stranger. I never give for free... and that is why I watch you.\u201d",
	"whisper_melee": "Al-Hammas: \u201cYour cold iron does not submit to my promises. But your hand that holds the hammer... who holds it when you tire?\u201d",
	"whisper_mage": "Al-Hammas: \u201cYou read fire books with a hand of clay. Every page you read, I read a page of you.\u201d",
	"whisper_archer": "Al-Hammas: \u201cYou strike from afar and do not come near. I also never come near. See how alike we are.\u201d",
	"whisper_duelist": "Al-Hammas: \u201cYour blade dances and never settles. Teach me the dance, and I will teach you where it ends.\u201d",
	"whisper_seal_scribe": "Al-Hammas: \u201cYou write the seal on their hides. I write it on doors. We both know the price of ink.\u201d",
	"whisper_anvil_warden": "Al-Hammas: \u201cYou carry the anvil like a shield. When your arm tires, I will carry it for you... for a small price.\u201d",
	"whisper_listened": "Al-Hammas: \u201cYou listened once. Listening is a habit, and habit is a door.\u201d",
	"whisper_ngplus": "Al-Hammas: \u201cYou ate, and returned, and the world forgot. I did not forget. Shall we pretend this is the first time?\u201d",
}
var n02_cooldown := 0.0
func _n02_pending() -> String:
	var heard: Array = narrative.memory.get("whisper_heard", [])
	var shards := progression.seal_shards.size()
	var deaths := int(narrative.memory.get("deaths", 0))
	var cand := ""
	if shards >= 6: cand = "whisper_six_shards"
	elif shards == 3 and deaths == 0: cand = "whisper_deathless"
	elif shards == 3: cand = "whisper_third_shard"
	elif shards == 2: cand = "whisper_second_shard"
	elif shards == 1 and not progression.defeated_bosses.is_empty():
		cand = "whisper_first_bridge" if String(progression.defeated_bosses[0]) == "boss_bridge_keeper" else "whisper_first_hard"
	elif deaths >= 10: cand = "whisper_ten_deaths"
	elif deaths >= 1:
		var rep := false
		for k in narrative.memory.get("deaths_by_boss", {}):
			if int(narrative.memory["deaths_by_boss"][k]) >= 3: rep = true
		cand = "whisper_repeated_death" if rep else "whisper_first_death"
	elif progression.lw_mercy >= 30: cand = "whisper_mercy"
	elif progression.lw_mercy <= -30: cand = "whisper_cruel"
	elif not (narrative.memory.get("helped", []) as Array).is_empty(): cand = "whisper_helped"
	elif narrative.lore_flags.get("ambush_listened", false): cand = "whisper_listened"
	elif int(progression.get("rebirth_cycle")) > 0: cand = "whisper_ngplus"
	if cand != "" and cand not in heard: return cand
	# class line once shards>=1 (after shard lines heard)
	if shards >= 1:
		var cls := "whisper_" + _n02_class()
		if cls in N02_LINES and cls not in heard: return cls
	if shards == 1 and "whisper_first_shard" not in heard: return "whisper_first_shard"
	return ""
func _n02_class() -> String:
	var w: Dictionary = WEAPONS.get(progression.equipped_weapon, {})
	return progression.class_for_weapon(String(w.get("type", "")), bool(w.get("ranged", false)))
func _n02_say(id: String) -> bool:
	if id == "" or id in narrative.memory.get("whisper_heard", []): return false
	narrative.memory["whisper_heard"].append(id)
	_update_hud(String(N02_LINES_EN.get(id, N02_LINES[id])) if _lang() == "en" else String(N02_LINES[id]))
	autosave()
	return true
func _n02_tick(delta: float) -> void:
	for st in N04_STORIES: # N04 later-callback: leaving the area unlocks it
		var sid := String(st["id"])
		if _n04_step(sid) == 2 and not narrative.lore_flags.get("n04_%s_left" % sid, false):
			var anchor: Vector2 = _v03_pos("wahaj") if sid == "valley" else st["pos"]
			if progression.player_pos.distance_to(anchor) > 300.0:
				narrative.lore_flags["n04_%s_left" % sid] = true
	n02_cooldown -= delta
	if n02_cooldown > 0.0 or service_open: return
	n02_cooldown = 20.0
	_n02_say(_n02_pending())
# N03: reaction to boss order / mercy / choices, appended to NPC dialogue
func _n03_reaction_line() -> String:
	var bosses := progression.defeated_bosses
	if narrative.lore_flags.get("n04_wahaj_taught", false):
		return _tr("«وَهَج يطرق الحديد البارد الآن ولا يحترق. كل الوادي يتحدث عنك.»", "\u201cWahaj hammers cold iron now and does not burn. The whole valley talks about you.\u201d")
	if narrative.lore_flags.get("n04_thread_returned", false):
		return _tr("«عاد خيط الذكرى إلى صاحبه. الغابة أخفّ منذ ذلك اليوم.»", "\u201cThe memory thread returned to its owner. The forest is lighter since that day.\u201d")
	for st in N04_STORIES:
		if _n04_step(String(st["id"])) == 3:
			return _tr("«حكاية %s في %s صارت تُروى في المجالس.»", "\u201cThe story of %s in %s is told in the gatherings now.\u201d") % [_locf(st, "npc_ar"), _locf(st, "region_ar")]
	if bosses.size() >= 3:
		return _tr("«ثلاثة ملوك سقطوا بترتيب اخترتَه أنت. القصة تتبعك، لا العكس.»", "\u201cThree kings fell in an order you chose. The story follows you, not the opposite.\u201d")
	if bosses.size() == 1:
		return _tr("«سمعنا بسقوط أول ملك على يدك. الطرق كلها صارت تنظر إليك.»", "\u201cWe heard of the first king falling by your hand. Every road looks at you now.\u201d")
	if progression.lw_mercy >= 20: return _tr("«اسمك يمشي قبلك طيّبًا يا %s.»", "\u201cYour name walks before you, kindly, %s.\u201d") % progression.hero_name
	if progression.lw_mercy <= -20: return _tr("«الناس يغلقون أبوابهم حين تقترب. ماذا فعلتَ؟»", "\u201cPeople close their doors when you approach. What did you do?\u201d")
	return ""
# ---- N04 side stories: 3 steps in every core region ----
# Step 1 meet/hear, step 2 choice (visible result prop appears in world),
# step 3 callback. Optional, never a gate; state in narrative.lore_flags
# (n04_<id>_step / n04_<id>_choice), old valley/forest flags migrate.
const N04_WEAVER_POS := Vector2(1350, -520)
const N04_STORIES := [
	{"id": "valley", "region_ar": "وادي الجَمْر", "npc_ar": "وَهَج", "role_ar": "صبيّ الجنّ المتدرّب",
		"pos": Vector2(1420, 270), "sprite": "", "tint": Color(1, 1, 1), "title_ar": "الحديد البارد",
		"intro_ar": "«أنت تمسك الحديد البارد ولا يحترق جلدك! علّمني، يا {hero}، أو قل لي لماذا لا يجوز.»",
		"task_ar": "وَهَج ينتظر جوابك عند المرساة العالية: تعليمه سرّ الحديد البارد، أو رفضه.",
		"choice_ar": "«جهّزتُ المطرقة والرماد. القرار لك: تعلّمني، أم يبقى السرّ في يدك؟»",
		"a_label": "علّم وَهَج الحديد البارد", "a_result_ar": "«لم يحترق! طرقتُ أول مسمار بارد في أرض المَارِج.» صار لوَهَج موقد صغير عند المرساة.",
		"a_callback_ar": "«موقدي يعمل كل غسق. أصلحتُ به سلسلة الجسر، وكل الوادي يعرف اسمك.»",
		"a_reward": "mat_ember_iron", "a_n": 2, "helped_id": "wahaj",
		"region_en": "Valley of Embers (Wadi al-Jamr)", "npc_en": "Wahaj", "role_en": "Jinni apprentice boy", "title_en": "Cold Iron", "intro_en": "\u201cYou hold cold iron and your skin does not burn! Teach me, {hero}, or tell me why it is not allowed.\u201d", "task_en": "Wahaj waits for your answer at the high anchor: teach him the secret of cold iron, or refuse him.", "choice_en": "\u201cI prepared the hammer and the ash. The decision is yours: teach me, or does the secret stay in your hand?\u201d", "a_label_en": "Teach Wahaj cold iron", "a_result_en": "\u201cIt did not burn! I hammered the first cold nail in Ard al-Marij.\u201d Wahaj now has a small brazier at the anchor.", "a_callback_en": "\u201cMy brazier works every dusk. I mended the bridge chain with it, and the whole valley knows your name.\u201d", "b_label_en": "Refuse to teach him", "b_result_en": "\u201cI understand. Some secrets stay in the hand that knows their price.\u201d Wahaj put out his small brazier.", "b_callback_en": "\u201cI still count the chains\u2019 clinks. Some doors do not open, and I learned to respect them.\u201d",
		"b_label": "ارفض تعليمه", "b_result_ar": "«أفهم. بعض الأسرار تبقى في اليد التي تعرف ثمنها.» أطفأ وَهَج موقده الصغير.",
		"b_callback_ar": "«ما زلتُ أعدّ قرعات السلاسل. بعض الأبواب لا تُفتح، وأنا تعلّمتُ احترامها.»",
		"b_reward": "mat_warm_ash", "b_n": 2,
		"result_prop": "btv_prop_forge_v01", "result_off": Vector2(110, 40)},
	{"id": "forest", "region_ar": "غابة العُتْمَة", "npc_ar": "نَسّاجة الغابة", "role_ar": "حارسة خيوط الذكرى",
		"pos": N04_WEAVER_POS, "sprite": "btv_npc_town_reed_port_2_idle_v04", "tint": Color(0.8, 0.9, 1.1), "title_ar": "خيط الذكرى",
		"intro_ar": "«هذا الخيط يحمل ذكرى طفلٍ من أهل الغابة. اسمع حكايته أولًا، ثم قرّر.»",
		"task_ar": "النسّاجة تنتظر: إعادة خيط الذكرى إلى الطفل، أو أخذه مادةً لصنعك.",
		"choice_ar": "«أعده إليّ فيعود إلى الطفل اسمه، أو خذه واصنع منه ما تشاء. لا ثالث.»",
		"a_label": "أعد الخيط إلى النسّاجة", "a_result_ar": "«عاد الاسم إلى صاحبه.» علّقت النسّاجة جرسًا صغيرًا ينادي الطفل باسمه.",
		"a_callback_ar": "«الطفل ينادي أمه باسمها الآن، والجرس يردّ عليه. شكرًا يا {hero}.»",
		"a_reward": "mat_shadow_silk", "a_n": 3, "helped_id": "forest_weaver",
		"region_en": "Forest of Gloom (Ghabat al-Utma)", "npc_en": "Forest Weaver", "role_en": "Keeper of memory threads", "title_en": "Thread of Memory", "intro_en": "\u201cThis thread carries a forest child\u2019s memory. Hear its story first, then decide.\u201d", "task_en": "The weaver waits: return the memory thread to the child, or take it as material for your making.", "choice_en": "\u201cReturn it to me and the child\u2019s name returns to him, or take it and make of it what you wish. There is no third.\u201d", "a_label_en": "Return the thread to the weaver", "a_result_en": "\u201cThe name returned to its owner.\u201d The weaver hung a small bell that calls the child by his name.", "a_callback_en": "\u201cThe child calls his mother by her name now, and the bell answers him. Thank you, {hero}.\u201d", "b_label_en": "Take the thread for yourself", "b_result_en": "\u201cThen the memory became a thread in your hand.\u201d The bell\u2019s place stayed empty on the branch.", "b_callback_en": "\u201cThe branch is still empty. The memory became material, and that was your choice; I carry it with you in silence.\u201d",
		"b_label": "خذ الخيط لنفسك", "b_result_ar": "«إذن صارت الذكرى خيطًا في يدك.» بقي مكان الجرس فارغًا على الغصن.",
		"b_callback_ar": "«الغصن ما زال فارغًا. الذكرى صارت مادة، وهذا اختيارك، أحمله معك في صمت.»",
		"b_reward": "mat_void_thread", "b_n": 2,
		"result_prop": "btv_prop_copper_bell_v01", "result_off": Vector2(90, -40)},
	{"id": "marsh", "region_ar": "سَبْخَة النُّحاس", "npc_ar": "غوّاص الجرس", "role_ar": "حارس جرس العائلة الغارقة",
		"pos": Vector2(1080, 1350), "sprite": "btv_npc_town_reed_port_0_idle_v04", "tint": Color(0.85, 1.05, 1.0), "title_ar": "جرس الغارقين",
		"intro_ar": "«تحت هذا الماء جرس عائلة غرقت قبل أن تولد. أحرسه، ولا أعرف: أرفعه أم أدعه يرقد؟»",
		"task_ar": "غوّاص الجرس ينتظر قرارك: رفع الجرس إلى البرج، أو تركه يرقد مع أهله.",
		"choice_ar": "«الحبال جاهزة والماء ساكن. نرفع الجرس فيُسمع اسمهم، أم نتركه فينامون بسلام؟»",
		"a_label": "ارفع الجرس إلى البرج", "a_result_ar": "رُنّ الجرس فوق السبخة أول مرة منذ الغرق. «سمعتَ؟ صار لهم صوت من جديد.»",
		"a_callback_ar": "«أهل القصب يمرّون بالبرج ويذكرون أسماء الغارقين. لم يعودوا مجهولين.»",
		"a_reward": "mat_mud_pearl", "a_n": 2, "helped_id": "marsh_diver",
		"region_en": "Copper Salt-Marsh (Sabkhat al-Nuhas)", "npc_en": "Bell Diver", "role_en": "Keeper of the drowned family\u2019s bell", "title_en": "Bell of the Drowned", "intro_en": "\u201cUnder this water is the bell of a family that drowned before I was born. I guard it, and I do not know: raise it, or let it rest?\u201d", "task_en": "The bell diver waits for your decision: raise the bell to the tower, or leave it resting with its people.", "choice_en": "\u201cThe ropes are ready and the water is still. Raise the bell so their name is heard, or leave it so they sleep in peace?\u201d", "a_label_en": "Raise the bell to the tower", "a_result_en": "The bell rang over the salt-marsh for the first time since the drowning. \u201cDid you hear? They have a voice again.\u201d", "a_callback_en": "\u201cThe reed folk pass by the tower and remember the names of the drowned. They are no longer unknown.\u201d", "b_label_en": "Let them rest", "b_result_en": "\u201cThen they sleep in peace, and I guard their silence.\u201d The diver set a reed marker over the water.", "b_callback_en": "\u201cThe water is still, and the marker remains. Some rest is truer than any ringing.\u201d",
		"b_label": "دعهم يرقدون", "b_result_ar": "«إذن ينامون بسلام، وأحرس صمتهم.» وضع الغوّاص علامة قصب فوق الماء.",
		"b_callback_ar": "«الماء ساكن، والعلامة باقية. بعض الراحة أصدق من كل رنين.»",
		"b_reward": "mat_reed_silk", "b_n": 2,
		"result_prop": "btv_mx_prop_bell_tower_v01", "result_off": Vector2(120, -60)},
	{"id": "desert", "region_ar": "صحراء الصَّهْد", "npc_ar": "شيخا البئر", "role_ar": "ممثّلا قبيلتين متنازعتين",
		"pos": Vector2(-620, 1160), "sprite": "btv_npc_town_salt_market_1_idle_v04", "tint": Color(1.1, 0.95, 0.75), "title_ar": "بئر القبيلتين",
		"intro_ar": "«قبيلتان وبئر واحدة، يا {hero}. كلٌّ تقول: الماء لنا. احكم بيننا، فأنت غريب لا يميل.»",
		"task_ar": "شيخا البئر ينتظران حكمك: قسمة الماء بالعدل بين القبيلتين، أو إعطاؤه لمن يدفع أكثر.",
		"choice_ar": "«الدلاء مصفوفة والشمس عالية. احكم الآن: قسمة عادلة، أم مزاد لمن يدفع؟»",
		"a_label": "اقسم الماء بالعدل", "a_result_ar": "حفرت القبيلتان قناة صغيرة مشتركة. «صار للبئر ظلّان، ولا خصومة.»",
		"a_callback_ar": "«القناة تجري، والقبيلتان تتقاسمان الحراسة. اسمك يُقال عند الماء بلا غضب.»",
		"a_reward": "mat_sandglass", "a_n": 2, "helped_id": "desert_clans",
		"region_en": "Desert of al-Sahd", "npc_en": "Two Well Elders", "role_en": "Representatives of two disputing tribes", "title_en": "Well of the Two Tribes", "intro_en": "\u201cTwo tribes and one well, {hero}. Each says: the water is ours. Judge between us, for you are a stranger who does not lean.\u201d", "task_en": "The two well elders wait for your judgment: divide the water justly between the tribes, or give it to whoever pays more.", "choice_en": "\u201cThe buckets are lined up and the sun is high. Judge now: a just division, or an auction for whoever pays?\u201d", "a_label_en": "Divide the water justly", "a_result_en": "The two tribes dug a small shared channel. \u201cThe well now has two shades, and no dispute.\u201d", "a_callback_en": "\u201cThe channel flows, and the two tribes share the guarding. Your name is spoken at the water without anger.\u201d", "b_label_en": "Sell it to whoever pays more", "b_result_en": "One tribe paid and the other withdrew angry. At the well there is now a guard and a price board.", "b_callback_en": "\u201cWater is sold, and thirst grows. We gained money and lost neighbors. That is what you chose.\u201d",
		"b_label": "بعه لمن يدفع أكثر", "b_result_ar": "دفعت قبيلة وانسحبت الأخرى غاضبة. صار عند البئر حارس ولوحة أسعار.",
		"b_callback_ar": "«الماء يباع، والعطش يزيد. ربحنا مالًا وخسرنا جيرانًا. هكذا اخترتَ.»",
		"b_reward": "mat_salt", "b_n": 3,
		"result_prop": "btv_prop_merchant_stall_v05", "result_off": Vector2(120, 30)},
	{"id": "heights", "region_ar": "مرتفعات الحديد", "npc_ar": "جريح المرتفعات", "role_ar": "خصم سابق يطلب المأوى",
		"pos": Vector2(1650, -1170), "sprite": "btv_npc_town_mine_village_2_idle_v04", "tint": Color(0.9, 0.9, 1.05), "title_ar": "مأوى الخصم",
		"intro_ar": "«كنتُ أقاتلك أمس، واليوم ساقي مكسورة والريح تأكلني. أطلب مأوى ليلة واحدة، لا أكثر.»",
		"task_ar": "الجريح ينتظر: بناء مأوى له عند الحافة، أو تركه للريح.",
		"choice_ar": "«الثلج يقترب. ابنِ لي سقفًا من خشب وحجر، أو امضِ ودع الريح تحكم.»",
		"a_label": "ابنِ له مأوى", "a_result_ar": "قام مأوى صغير عند الحافة وموقد داخله. «عدوٌّ يبني لعدوّه... سأذكر هذا.»",
		"a_callback_ar": "«ساقي شفيت، والمأوى صار ملجأ لكل عابر. تركتُ لك حديدًا صقيعيًا عند بابه.»",
		"a_reward": "mat_frost_iron", "a_n": 2, "helped_id": "heights_foe",
		"region_en": "Iron Heights", "npc_en": "Wounded of the Heights", "role_en": "Former foe asking for shelter", "title_en": "Shelter for the Foe", "intro_en": "\u201cI was fighting you yesterday, and today my leg is broken and the wind eats me. I ask for shelter for one night, no more.\u201d", "task_en": "The wounded man waits: build him a shelter at the edge, or leave him to the wind.", "choice_en": "\u201cThe snow approaches. Build me a roof of wood and stone, or go on and let the wind judge.\u201d", "a_label_en": "Build him a shelter", "a_result_en": "A small shelter rose at the edge, with a brazier inside it. \u201cA foe builds for his foe... I will remember this.\u201d", "a_callback_en": "\u201cMy leg healed, and the shelter became a refuge for every passer-by. I left you frost iron at its door.\u201d", "b_label_en": "Leave him to the wind", "b_result_en": "\u201cThen let the wind judge.\u201d The wounded man crawled toward a rock, and his place stayed empty except for the ash of a dead brazier.", "b_callback_en": "\u201cI survived alone, as I expected. No debt between us now, and no peace either.\u201d",
		"b_label": "اتركه للريح", "b_result_ar": "«إذن تحكم الريح.» زحف الجريح نحو صخرة، وبقي مكانه فارغًا إلا من رماد موقد مطفأ.",
		"b_callback_ar": "«نجوتُ وحدي، كما توقّعت. لا دين بيننا الآن، ولا سلام أيضًا.»",
		"b_reward": "mat_frost_fur", "b_n": 2,
		"result_prop": "btv_prop_brazier_v05", "result_off": Vector2(100, 40)},
	{"id": "ruins", "region_ar": "أطلال المدينة الغارقة", "npc_ar": "بنّاء الجدار الأخير", "role_ar": "آخر بنّائي المدينة",
		"pos": Vector2(-1620, 320), "sprite": "btv_npc_town_mine_village_0_idle_v04", "tint": Color(0.85, 0.95, 1.05), "title_ar": "الجدار الأخير",
		"intro_ar": "«هذا جداري الأخير، يا {hero}. خلفه شيء يطرق منذ الغرق. أكمله فيسكت، أم أكسره فيخرج؟»",
		"task_ar": "البنّاء ينتظر: إتمام الجدار وختم ما خلفه، أو كسره وإخراج ما يطرق.",
		"choice_ar": "«الحجارة جاهزة والمطرقة بيدي. أتمم الجدار، أم أكسره؟ الطرق يزداد.»",
		"a_label": "أتمم الجدار واختمه", "a_result_ar": "اكتمل الجدار وسكت الطرق. «نام ما خلفه، ونمتُ أنا أول مرة منذ سنين.»",
		"a_callback_ar": "«الجدار صامت، والمدينة أهدأ. نقش البنّاءون اسمك على آخر حجر.»",
		"a_reward": "mat_tide_ink", "a_n": 2, "helped_id": "ruins_builder",
		"region_en": "Ruins of the Drowned City", "npc_en": "Builder of the Last Wall", "role_en": "Last of the city\u2019s builders", "title_en": "The Last Wall", "intro_en": "\u201cThis is my last wall, {hero}. Behind it something has been knocking since the drowning. Complete it so it falls silent, or break it so it comes out?\u201d", "task_en": "The builder waits: complete the wall and seal what is behind it, or break it and bring out what knocks.", "choice_en": "\u201cThe stones are ready and the hammer is in my hand. Complete the wall, or break it? The knocking grows.\u201d", "a_label_en": "Complete the wall and seal it", "a_result_en": "The wall was completed and the knocking fell silent. \u201cWhat was behind it slept, and I slept for the first time in years.\u201d", "a_callback_en": "\u201cThe wall is silent, and the city calmer. The builders engraved your name on the last stone.\u201d", "b_label_en": "Break the wall", "b_result_en": "The wall broke and old air and a small treasure came out, no beast. \u201cIt was knocking because it only wanted out.\u201d", "b_callback_en": "\u201cThe opening remains, and air enters the city. Some seals are prisons; I learned late.\u201d",
		"b_label": "اكسر الجدار", "b_result_ar": "انكسر الجدار وخرج هواء قديم وكنز صغير، لا وحش. «كان يطرق لأنه يريد الخروج فقط.»",
		"b_callback_ar": "«الفتحة باقية، والهواء يدخل المدينة. بعض الأختام سجون، تعلّمتُ متأخرًا.»",
		"b_reward": "mat_storm_ore", "b_n": 2,
		"result_prop": "btv_prop_archive_pillar_v01", "result_off": Vector2(110, -30)},
	{"id": "throne", "region_ar": "عرش الحِجاب", "npc_ar": "كاتب المحو", "role_ar": "ناسخ سجلّ الأعمال",
		"pos": Vector2(-1220, -1050), "sprite": "btv_npc_town_balcony_outpost_1_idle_v04", "tint": Color(1.0, 0.9, 1.1), "title_ar": "محو عمل واحد",
		"intro_ar": "«أكتب أعمال العابرين في سجلّ العرش، يا {hero}. أستطيع محو عمل واحد من سجلّك. واحد فقط.»",
		"task_ar": "كاتب المحو ينتظر: محو عمل تندم عليه، أو حفظ سجلّك كما هو.",
		"choice_ar": "«الممحاة فوق الصفحة. أمحو عملًا واحدًا فينساه العرش، أم أغلق السجلّ كما هو؟»",
		"a_label": "احفظ سجلّك كما هو", "a_result_ar": "«كما تشاء.» أغلق الكاتب السجلّ وختمه. «من يحمل أعماله كاملة، يمشي أثقل وأصدق.»",
		"a_callback_ar": "«سجلّك مختوم كما هو، بلا محو. قرأه العرش وقبله. هذا نادر.»",
		"a_reward": "mat_whisper_page", "a_n": 1, "helped_id": "throne_scribe",
		"region_en": "Throne of the Veil", "npc_en": "Scribe of Erasure", "role_en": "Copyist of the ledger of deeds", "title_en": "Erasing One Deed", "intro_en": "\u201cI write passers-by\u2019 deeds in the throne ledger, {hero}. I can erase one deed from your ledger. Only one.\u201d", "task_en": "The scribe of erasure waits: erase a deed you regret, or keep your ledger as it is.", "choice_en": "\u201cThe eraser is over the page. Erase one deed so the throne forgets it, or close the ledger as it is?\u201d", "a_label_en": "Keep your ledger as it is", "a_result_en": "\u201cAs you wish.\u201d The scribe closed the ledger and sealed it. \u201cWhoever carries his deeds whole walks heavier, and truer.\u201d", "a_callback_en": "\u201cYour ledger is sealed as it is, without erasure. The throne read it and accepted it. That is rare.\u201d", "b_label_en": "Erase one deed", "b_result_en": "A line was erased from the page and its place stayed white. \u201cThe throne forgot, but you did not. Is that not so?\u201d", "b_callback_en": "\u201cThe white emptiness is still on your page. Everyone who reads asks about it, so it became the most famous line.\u201d",
		"b_label": "امحُ عملًا واحدًا", "b_result_ar": "مُحي سطر من الصفحة وبقي مكانه أبيض. «نسي العرش، لكنك أنت لم تنسَ. أليس كذلك؟»",
		"b_callback_ar": "«الفراغ الأبيض ما زال في صفحتك. كل من يقرأ يسأل عنه، فصار أشهر سطر.»",
		"b_reward": "mat_void_iron", "b_n": 2,
		"result_prop": "btv_prop_archive_pillar_v01", "result_off": Vector2(110, -30)},
]
var n04_result_spawned: Dictionary = {}
var n04_result_sprites: Dictionary = {}

func _n04_story(id: String) -> Dictionary:
	for st in N04_STORIES:
		if String(st["id"]) == id: return st
	return {}

func _n04_step(id: String) -> int:
	# legacy 1-step saves: valley/forest already decided = story complete
	if id == "valley" and narrative.lore_flags.get("n04_wahaj_done", false): return 3
	if id == "forest" and narrative.lore_flags.get("n04_thread_done", false): return 3
	return clampi(int(narrative.lore_flags.get("n04_%s_step" % id, 0)), 0, 3)

func _n04_choice(id: String) -> String:
	if id == "valley" and narrative.lore_flags.get("n04_wahaj_done", false):
		return "a" if narrative.lore_flags.get("n04_wahaj_taught", false) else "b"
	if id == "forest" and narrative.lore_flags.get("n04_thread_done", false):
		return "a" if narrative.lore_flags.get("n04_thread_returned", false) else "b"
	return String(narrative.lore_flags.get("n04_%s_choice" % id, ""))

func _n04_build_world() -> void:
	for st in N04_STORIES:
		if String(st["sprite"]) != "":
			var spr = _vs_prop(String(st["sprite"]), st["pos"])
			spr.modulate = st["tint"]
			_label(_locf(st, "npc_ar"), (st["pos"] as Vector2) + Vector2(-200, -145), 17, Color("#E8D9B0"))
		if _n04_choice(String(st["id"])) != "":
			_n04_spawn_result(st)

func _n04_spawn_result(st: Dictionary) -> void:
	var id := String(st["id"])
	if n04_result_spawned.get(id, false):
		_n04_refresh_results()
		return
	n04_result_spawned[id] = true
	var prop = _vs_prop(String(st["result_prop"]), (st["pos"] as Vector2) + (st["result_off"] as Vector2), 1.4)
	n04_result_sprites[id] = prop
	_n04_refresh_results()

func _n04_refresh_results() -> void:
	# World builds before load: re-sync visible results after load/new game
	for st in N04_STORIES:
		var id := String(st["id"])
		var choice := _n04_choice(id)
		if choice != "" and not n04_result_spawned.get(id, false):
			_n04_spawn_result(st)
			continue
		if n04_result_sprites.has(id):
			var spr = n04_result_sprites[id]
			spr.visible = choice != ""
			spr.modulate = Color(0.55, 0.55, 0.62) if choice == "b" else Color(1, 1, 1)

func _n04_prompt() -> String:
	var pos := progression.player_pos
	if pos.distance_to(_v03_pos("wahaj")) <= 80.0 and _n04_step("valley") < 3:
		return _tr("تفاعل: تحدّث مع وَهَج", "Interact: Talk to Wahaj")
	var n04 := _n04_nearest(pos)
	if n04 != "":
		return _tr("تفاعل: تحدّث مع %s", "Interact: Talk to %s") % _locf(_n04_story(n04), "npc_ar")
	return ""

func _n04_nearest(pos: Vector2) -> String:
	var best := ""
	var best_d := 80.0
	for st in N04_STORIES:
		if String(st["id"]) == "valley": continue # وهج moves with V03 schedule
		var d := pos.distance_to(st["pos"])
		if d <= best_d:
			best_d = d
			best = String(st["id"])
	return best

func _n04_begin(id: String) -> void:
	var st := _n04_story(id)
	narrative.lore_flags["n04_%s_step" % id] = 1
	_vs_say("%s: %s" % [_locf(st, "npc_ar"), _locf(st, "task_ar")])
	_vs_close_service(); autosave()

func _n04_choose(id: String, choice: String) -> void:
	var st := _n04_story(id)
	narrative.lore_flags["n04_%s_choice" % id] = choice
	narrative.lore_flags["n04_%s_step" % id] = 2
	if id == "valley":
		narrative.lore_flags["n04_wahaj_taught"] = choice == "a"
		narrative.lore_flags["n04_wahaj_refused"] = choice == "b"
	if id == "forest":
		narrative.lore_flags["n04_thread_returned"] = choice == "a"
		narrative.lore_flags["n04_thread_traded"] = choice == "b"
	narrative.lore_flags["n04_%s_left" % id] = false # callback is later: leave first
	if choice == "a":
		narrative.record_helped(String(st["helped_id"]))
		_fr_rep(5, 0, "kind")
	else:
		progression.add_item(String(st["b_reward"]), int(st["b_n"]))
		_fr_rep(-5, 0)
		if id == "throne":
			# erase a deed for real: last helped entry + mercy toward zero
			var helped: Array = narrative.memory.get("helped", [])
			if not helped.is_empty():
				narrative.lore_flags["n04_throne_erased"] = String(helped[helped.size() - 1])
				helped.remove_at(helped.size() - 1)
			progression.lw_mercy = move_toward(progression.lw_mercy, 0, 10)
	_n04_spawn_result(st)
	_vs_say("%s: %s" % [_locf(st, "npc_ar"), _locf(st, choice + "_result_ar")])
	_vs_close_service(); autosave()

func _n04_finish(id: String) -> void:
	var st := _n04_story(id)
	var choice := _n04_choice(id)
	narrative.lore_flags["n04_%s_step" % id] = 3
	if id == "valley": narrative.lore_flags["n04_wahaj_done"] = true
	if id == "forest": narrative.lore_flags["n04_thread_done"] = true
	if choice == "a":
		progression.add_item(String(st["a_reward"]), int(st["a_n"]))
	_vs_say("%s: %s" % [_locf(st, "npc_ar"), _locf(st, choice + "_callback_ar").replace("{hero}", progression.hero_name)])
	_vs_close_service(); autosave()

func _n04_actions(id: String) -> Array:
	match _n04_step(id):
		0:
			return [[_tr("اسمع الحكاية", "Hear the story"), func() -> void: _n04_begin(id)]]
		1:
			var st := _n04_story(id)
			return [[_locf(st, "a_label"), func() -> void: _n04_choose(id, "a")],
				[_locf(st, "b_label"), func() -> void: _n04_choose(id, "b")]]
		2:
			if narrative.lore_flags.get("n04_%s_left" % id, false):
				return [[_tr("عد لترى ما تغيّر", "Return to see what changed"), func() -> void: _n04_finish(id)]]
			return [] # return later, after leaving the area
	return []

func _n04_open(id: String) -> String:
	var st := _n04_story(id)
	_qst_event("talk", "n04:" + id, 1)
	var step := _n04_step(id)
	var body := ""
	match step:
		0: body = "%s: %s" % [_locf(st, "npc_ar"), _locf(st, "intro_ar").replace("{hero}", progression.hero_name)]
		1: body = "%s: %s" % [_locf(st, "npc_ar"), _locf(st, "choice_ar").replace("{hero}", progression.hero_name)]
		2: body = "%s: %s%s" % [_locf(st, "npc_ar"), _locf(st, _n04_choice(id) + "_result_ar"),
			"" if narrative.lore_flags.get("n04_%s_left" % id, false) else _tr("\n(عد لاحقًا لترى ما تغيّر.)", "\n(Return later to see what changed.)")]
		_: body = "%s: %s" % [_locf(st, "npc_ar"), _locf(st, _n04_choice(id) + "_callback_ar").replace("{hero}", progression.hero_name)]
	_vs_open_service("%s — %s (%s)" % [_locf(st, "npc_ar"), _locf(st, "title_ar"), _locf(st, "region_ar")], body, _n04_actions(id))
	autosave()
	return "n04:" + id

# compat wrappers (older tests/callers)
func _n04_wahaj_actions() -> Array:
	return _n04_actions("valley")
func _n04_weaver_open() -> String:
	return _n04_open("forest")

func _v02_prompt() -> String:
	var pos := progression.player_pos
	var n04 := _n04_nearest(pos)
	if n04 != "":
		return _tr("تفاعل: تحدّث مع %s", "Interact: Talk to %s") % _locf(_n04_story(n04), "npc_ar")
	var v03 := _v03_nearest(pos)
	if v03 != "":
		return _tr("تفاعل: تحدّث مع %s", "Interact: Talk to %s") % _locf(_v03_person(v03), "name_ar")
	for lore in V02_LORE:
		if pos.distance_to(lore["pos"]) <= 80.0: return "تفاعل: اقرأ النقش"
	if pos.distance_to(V02_CAVE) <= 90.0:
		return "الكهف فارغ الآن" if narrative.lore_flags.get("v02_cave_looted", false) else "تفاعل: ادخل الكهف المخفي"
	if pos.distance_to(V02_SHORTCUT_EAST) <= 90.0:
		return "تفاعل: اعبر المختصر إلى أول الوادي" if narrative.lore_flags.get("v02_shortcut_open", false) else "تفاعل: افتح المختصر من هذه الجهة"
	if pos.distance_to(V02_SHORTCUT_WEST) <= 90.0:
		return "تفاعل: اعبر المختصر إلى آخر الوادي" if narrative.lore_flags.get("v02_shortcut_open", false) else "باب مختصر مغلق — يُفتح من الجهة البعيدة"
	return _w02_prompt()

func _v02_interact() -> String:
	var pos := progression.player_pos
	var n04 := _n04_nearest(pos)
	if n04 != "":
		return _n04_open(n04)
	var v03 := _v03_nearest(pos)
	if v03 != "":
		return _v03_open(v03)
	for lore in V02_LORE:
		if pos.distance_to(lore["pos"]) <= 80.0:
			narrative.lore_flags[String(lore["id"])] = true
			_update_hud(_locf(lore, "text"))
			play_sfx("ui_click")
			autosave()
			return String(lore["id"])
	if pos.distance_to(V02_CAVE) <= 90.0 and not narrative.lore_flags.get("v02_cave_looted", false):
		narrative.lore_flags["v02_cave_looted"] = true
		progression.add_item("mat_ember_iron", 2)
		progression.add_item("item_potion", 1)
		_update_hud("كهفٌ مخفي خلف أشجار الرماد: حديد جمر ×٢ وجرعة شفاء.")
		play_sfx("pickup")
		autosave()
		return "v02_cave"
	if pos.distance_to(V02_SHORTCUT_EAST) <= 90.0:
		if not narrative.lore_flags.get("v02_shortcut_open", false):
			narrative.lore_flags["v02_shortcut_open"] = true
			_update_hud("فتحتَ المختصر من الجهة البعيدة. صار الطريق قصيرًا.")
			play_sfx("pickup")
			autosave()
			return "v02_shortcut_opened"
		progression.player_pos = V02_SHORTCUT_WEST + Vector2(0, 80)
		autosave()
		return "v02_shortcut_west"
	if pos.distance_to(V02_SHORTCUT_WEST) <= 90.0 and narrative.lore_flags.get("v02_shortcut_open", false):
		progression.player_pos = V02_SHORTCUT_EAST + Vector2(0, 80)
		autosave()
		return "v02_shortcut_east"
	return _w02_interact()

# ---- W02 regions: valley standard (V02/V03) applied per core region ----
# Landmark near entrance, side path, hidden cave + elite, 3 lore, far-side
# shortcut, plus the region mechanic. Never a gate; flags in lore_flags.
const W02_REGIONS := [
	{"id": "forest", "name_ar": "غابة العُتْمَة", "landmark": Vector2(700, -700), "prop": "btv_mx_prop_web_arch_v01",
		"cave": Vector2(1500, -820), "elite_pos": Vector2(1420, -730), "elite": "ayn_alzill", "loot": "mat_shadow_silk",
		"near": Vector2(550, -140), "far": Vector2(1650, -140), "mech": Vector2(1000, -450), "mech_id": "w02_forest_light",
		"mech_prompt": "تفاعل: أشعل موقد النور", "path_y": -140.0, "path_x": [550, 1650],
		"lore": [[Vector2(650, -300), "لوح النسّاج: «الظلّ يملك من يختبئ. قف في النور، يعمى عنك.»"],
			[Vector2(1050, -700), "نقشٌ: «الموقد المشتعل يفتح عينًا في العتمة لا تنام.»"],
			[Vector2(1380, -820), "نقشٌ على لحاء: «خلف الخيوط كهفٌ نسجه من لا يريد أن يُرى.»"]]},
	{"id": "marsh", "name_ar": "سَبْخَة النُّحاس", "landmark": Vector2(700, 1050), "prop": "btv_mx_prop_bell_tower_v01",
		"cave": Vector2(1500, 1780), "elite_pos": Vector2(1420, 1690), "elite": "saratan_alnuhas", "loot": "mat_mud_pearl",
		"near": Vector2(550, 1680), "far": Vector2(1650, 1680), "mech": Vector2(900, 1350), "mech_id": "w02_marsh_boat",
		"mech_prompt": "تفاعل: اركب قارب القصب", "path_y": 1680.0, "path_x": [550, 1650],
		"lore": [[Vector2(650, 1200), "لوح الغوّاص: «السبخة لا تسرق. السبخة تحتفظ، والقارب يعرف الطريق.»"],
			[Vector2(1050, 1550), "نقشٌ: «الجرس يُسمع تحت الماء قبل أن يُرى البرج.»"],
			[Vector2(1380, 1780), "نقشٌ على قصب: «حيث يثقل الطين، يختبئ اللؤلؤ.»"]]},
	{"id": "desert", "name_ar": "صحراء الصَّهْد", "landmark": Vector2(-550, 120), "prop": "btv_mx_prop_ribcage_v01",
		"cave": Vector2(-1100, 1280), "elite_pos": Vector2(-1020, 1190), "elite": "sand_crawler", "loot": "mat_sandglass",
		"near": Vector2(-220, 780), "far": Vector2(-1080, 780), "mech": Vector2(-620, 980), "mech_id": "w02_desert_well",
		"mech_prompt": "تفاعل: اشرب من بئر الطريق", "path_y": 780.0, "path_x": [-1080, -220],
		"lore": [[Vector2(-350, 300), "لوح المارِد: «الصهد يأخذ الماء أولًا، ثم الأسماء.»"],
			[Vector2(-700, 900), "نقشٌ: «بئر الطريق لا تروي الملوك، تروي العابرين.»"],
			[Vector2(-1000, 1280), "نقشٌ على عظم: «تحت الضلوع ظلٌّ، وتحت الظلّ كهف.»"]]},
	{"id": "heights", "name_ar": "مرتفعات الحديد", "landmark": Vector2(1450, -1680), "prop": "btv_prop_forge_v01",
		"cave": Vector2(1500, -920), "elite_pos": Vector2(1420, -1000), "elite": "frost_wolf", "loot": "mat_frost_iron",
		"near": Vector2(1320, -1050), "far": Vector2(1980, -1050), "mech": Vector2(1650, -1350), "mech_id": "w02_heights_wind",
		"mech_prompt": "تفاعل: اصعد مع ريح الحافة", "path_y": -1050.0, "path_x": [1320, 1980],
		"lore": [[Vector2(1300, -1200), "لوح البنّاء: «الحجر لا يكرهك. الحجر لا يبالي، فابنِ على مهل.»"],
			[Vector2(1600, -1550), "نقشٌ: «ريح الحافة تحمل من يثق بها، وتسقط من يقاتلها.»"],
			[Vector2(1400, -920), "نقشٌ على جليد: «في الكهف حديدٌ لم تمسّه نار.»"]]},
	{"id": "ruins", "name_ar": "أطلال المدينة الغارقة", "landmark": Vector2(-1650, 40), "prop": "btv_mx_prop_archive_tower_v01",
		"cave": Vector2(-2280, 1380), "elite_pos": Vector2(-2200, 1290), "elite": "shahid_alhibr", "loot": "mat_tide_ink",
		"near": Vector2(-1220, 680), "far": Vector2(-2280, 680), "mech": Vector2(-1800, 320), "mech_id": "w02_ruins_puzzle",
		"mech_prompt": "تفاعل: المس قضبان العهد بالترتيب", "path_y": 680.0, "path_x": [-2280, -1220],
		"lore": [[Vector2(-1450, 150), "لوح كاتب العهد: «كلّ عهدٍ يُقرأ مرتين: مرةً بالعين، ومرةً بالثمن.»"],
			[Vector2(-1800, 500), "نقشٌ: «القضبان ثلاثة: ماءٌ، ثم برقٌ، ثم حبر. من خلط، نادى العاصفة.»"],
			[Vector2(-2180, 1380), "نقشٌ على رخام: «الغارق لا يموت، ينتظر من يقرأ اسمه.»"]]},
]

func _w02_build_world() -> void:
	for r in W02_REGIONS:
		_mx_landmark(String(r["prop"]), r["landmark"], 4.0)
		var x0 := int(r["path_x"][0]); var x1 := int(r["path_x"][1])
		for x in range(x0, x1, 64):
			_sprite("res://assets/sprites/btv_tile_ruined_stone_v01.png", Vector2(x, float(r["path_y"]) - 12.0), 1.0, -95)
		var cave := _vs_prop("btv_prop_bridge_gate_v01", r["cave"], 3.0)
		cave.modulate = Color(0.25, 0.22, 0.30)
		_vs_prop("btv_mx_prop_secret_cache_v01", (r["cave"] as Vector2) + Vector2(0, -70), 1.5)
		_add_monster(String(r["elite"]), r["elite_pos"])
		var elite: Dictionary = monsters[monsters.size() - 1]
		elite["elite"] = true; elite["hp_mult"] = 5.0
		elite["hp"] = int(elite["hp"]) * 5; elite["max_hp"] = elite["hp"]
		(elite["poly"] as Sprite2D).modulate = Color(1.3, 0.85, 0.6)
		(elite["poly"] as Sprite2D).scale *= 1.35
		for lore in r["lore"]:
			_vs_prop("btv_prop_archive_pillar_v01", lore[0], 1.2)
		_vs_prop("btv_prop_bridge_gate_v01", r["near"], 2.0)
		_vs_prop("btv_prop_bridge_gate_v01", r["far"], 2.0)
		_vs_prop("btv_prop_brazier_v05", r["mech"], 1.6)

func _w02_region(id: String) -> Dictionary:
	for r in W02_REGIONS:
		if String(r["id"]) == id: return r
	return {}

func _w02_prompt() -> String:
	var pos := progression.player_pos
	for r in W02_REGIONS:
		var id := String(r["id"])
		if pos.distance_to(r["mech"]) <= 90.0: return String(r["mech_prompt"])
		for i in range(r["lore"].size()):
			if pos.distance_to(r["lore"][i][0]) <= 80.0: return "تفاعل: اقرأ النقش"
		if pos.distance_to(r["cave"]) <= 90.0:
			return "الكهف فارغ الآن" if narrative.lore_flags.get("w02_cave_" + id, false) else "تفاعل: ادخل الكهف المخفي"
		if pos.distance_to(r["far"]) <= 90.0:
			return "تفاعل: اعبر المختصر" if narrative.lore_flags.get("w02_shortcut_" + id, false) else "تفاعل: افتح المختصر من هذه الجهة"
		if pos.distance_to(r["near"]) <= 90.0:
			return "تفاعل: اعبر المختصر" if narrative.lore_flags.get("w02_shortcut_" + id, false) else "باب مختصر مغلق — يُفتح من الجهة البعيدة"
	return ""

func _w02_interact() -> String:
	var pos := progression.player_pos
	for r in W02_REGIONS:
		var id := String(r["id"])
		if pos.distance_to(r["mech"]) <= 90.0:
			return _w02_mechanic(r)
		for i in range(r["lore"].size()):
			if pos.distance_to(r["lore"][i][0]) <= 80.0:
				narrative.lore_flags["w02_lore_%s_%d" % [id, i]] = true
				_update_hud(String(r["lore"][i][1])); play_sfx("ui_click"); autosave()
				return "w02_lore_%s_%d" % [id, i]
		if pos.distance_to(r["cave"]) <= 90.0 and not narrative.lore_flags.get("w02_cave_" + id, false):
			narrative.lore_flags["w02_cave_" + id] = true
			progression.add_item(String(r["loot"]), 2); progression.add_item("item_potion", 1)
			_update_hud("كهفٌ مخفي في %s: %s ×٢ وجرعة شفاء." % [r["name_ar"], _item_name(String(r["loot"]))])
			play_sfx("pickup"); autosave()
			return "w02_cave_" + id
		if pos.distance_to(r["far"]) <= 90.0:
			if not narrative.lore_flags.get("w02_shortcut_" + id, false):
				narrative.lore_flags["w02_shortcut_" + id] = true
				_update_hud("فتحتَ مختصر %s من الجهة البعيدة." % r["name_ar"]); play_sfx("pickup"); autosave()
				return "w02_shortcut_opened_" + id
			progression.player_pos = (r["near"] as Vector2) + Vector2(0, 80); autosave()
			return "w02_shortcut_near_" + id
		if pos.distance_to(r["near"]) <= 90.0 and narrative.lore_flags.get("w02_shortcut_" + id, false):
			progression.player_pos = (r["far"] as Vector2) + Vector2(0, 80); autosave()
			return "w02_shortcut_far_" + id
	return ""

func _w02_mechanic(r: Dictionary) -> String:
	var id := String(r["id"])
	match id:
		"forest": # light vs dark: lit brazier calms darkness, lantern on
			narrative.lore_flags["w02_forest_lit"] = true
			lantern_on = true
			if lantern_light: lantern_light.energy = 1.2
			_update_hud("اشتعل موقد النور. العتمة تتراجع حول الطريق.")
		"marsh": # boat across the mud, both ways by nearest dock side
			var east := progression.player_pos.x > 1250.0
			progression.player_pos = Vector2(900, 1350) if east else Vector2(1600, 1350)
			_update_hud("قارب القصب يعبر بك الطين بصمت.")
		"desert": # route well: thirst reset + small heal, never a gate
			rb_thirst = 0.0
			progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + 25)
			_update_hud("شربتَ من بئر الطريق. خفّ العطش.")
		"heights": # wind ledge lift to the high shelf and back
			var high := progression.player_pos.y < -1500.0
			progression.player_pos = Vector2(1650, -1350) if high else Vector2(1650, -1780)
			_update_hud("ريح الحافة تحملك كما تحمل الثلج.")
		"ruins": # covenant rods puzzle: 3 touches in lore order, then cache
			var step := int(narrative.lore_flags.get("w02_ruins_step", 0))
			if step >= 3:
				_update_hud("القضبان صامتة. العهد قُرئ وانتهى.")
				return "w02_ruins_done"
			narrative.lore_flags["w02_ruins_step"] = step + 1
			if step + 1 >= 3:
				progression.add_item("mat_tide_ink", 2); progression.add_item("mat_storm_ore", 1)
				_update_hud("ماءٌ، برقٌ، حبر. انفتح درج العهد: حبر المدّ ×٢ وخام عاصفة.")
			else:
				_update_hud("رنّ قضيبٌ تحت يدك. بقي %d." % (2 - step))
	play_sfx("pickup"); autosave()
	return String(r["mech_id"])

func _vs_build_hud(layer: CanvasLayer) -> void:
	# boss bar top-center
	boss_bar_bg = ColorRect.new(); boss_bar_bg.position = Vector2(330, 18); boss_bar_bg.size = Vector2(580, 26)
	boss_bar_bg.color = Color("#1B1E24"); boss_bar_bg.visible = false; layer.add_child(boss_bar_bg)
	boss_bar = ColorRect.new(); boss_bar.position = Vector2(332, 20); boss_bar.size = Vector2(576, 22)
	boss_bar.color = Color("#C0392B"); boss_bar.visible = false; layer.add_child(boss_bar)
	boss_name_label = _hud_label(layer, Vector2(330, 46), Vector2(580, 36), 24, Color("#F2B544"))
	boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name_label.visible = false
	boss_portrait = TextureRect.new(); boss_portrait.position = Vector2(238, 10); boss_portrait.size = Vector2(80, 80)
	boss_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; boss_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	boss_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; boss_portrait.visible = false; layer.add_child(boss_portrait)
	# minimap top-left: region-tint cells sampled from the real region map + hero/boss dots
	# Aspect must match WORLD 9000x5400 (5:3): inner 216x129.6. Old 212x88 stretched it.
	minimap_bg = Panel.new(); minimap_bg.position = Vector2(24, 182); minimap_bg.size = Vector2(224, 177.0)
	var msb := StyleBoxFlat.new(); msb.bg_color = Color(0.16,0.17,0.20,0.92)
	msb.border_color = Color("#C47F42"); msb.set_border_width_all(2); msb.set_corner_radius_all(10)
	minimap_bg.add_theme_stylebox_override("panel", msb); layer.add_child(minimap_bg)
	var region_colors := {"hub": Color("#9A8F7A"), "valley": Color("#C46A2C"), "forest": Color("#2E5C3A"),
		"marsh": Color("#3E7A72"), "desert": Color("#D9B380"), "heights": Color("#B9C4CC"),
		"ruins": Color("#2E6E8C"), "throne": Color("#6A4A8C"), "waste": Color("#8A8D93"), "nebula": Color("#1E4630"), "salt": Color("#EDE3C8"), "reed": Color("#2E7A6E")}
	minimap_cells.clear()
	for cx in range(18):
		for cy in range(12):
			var world_pos := WORLD.position + Vector2((float(cx) + 0.5) / 18.0 * WORLD.size.x, (float(cy) + 0.5) / 12.0 * WORLD.size.y)
			var cell := ColorRect.new()
			cell.position = Vector2(20, 148) + Vector2(float(cx) * 168.0 / 18.0, float(cy) * 101.0 / 12.0)
			cell.size = Vector2(168.0 / 18.0 + 1.0, 101.0 / 12.0 + 1.0)
			cell.color = region_colors.get(_mx_region_at(world_pos), Color("#9A8F7A"))
			layer.add_child(cell); minimap_cells.append(cell)
	minimap_label = _hud_label(layer, Vector2(24, 150), Vector2(224, 28), 17, Color("#FFFFFF"))
	minimap_label.text = "الخريطة"; minimap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	minimap_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	minimap_label.add_theme_constant_override("outline_size", 6)
	minimap_boss = ColorRect.new(); minimap_boss.size = Vector2(10, 10); minimap_boss.color = Color("#FF3B30"); layer.add_child(minimap_boss)
	minimap_hero_ring = ColorRect.new(); minimap_hero_ring.size = Vector2(16, 16); minimap_hero_ring.color = Color("#FFFFFF"); layer.add_child(minimap_hero_ring)
	minimap_hero = ColorRect.new(); minimap_hero.size = Vector2(10, 10); minimap_hero.color = Color("#00C2FF"); layer.add_child(minimap_hero)
	minimap_tower = ColorRect.new(); minimap_tower.size = Vector2(9, 9); minimap_tower.color = Color("#F2B544"); layer.add_child(minimap_tower)
	_update_minimap()
	# hotbar bottom-center 4 slots + inventory/skills buttons
	var labels := ["جرعة", "طعام", "كتاب", "فانوس"]
	for i in range(4):
		var b := _style_btn(Button.new(), 17); b.text = labels[i]; b.clip_text = true
		b.position = Vector2(577 + i * 114, 786); b.size = Vector2(104, 60) # bottom 846: inside safe area, clear of stick/buttons
		var idx := i
		if idx == 2:
			b.button_down.connect(func() -> void: st_hotbar_down_at = Time.get_ticks_msec(); st_hotbar_long = false)
			b.button_up.connect(func() -> void:
				if Time.get_ticks_msec() - st_hotbar_down_at >= 500:
					st_hotbar_long = true
					_st_open_tome_picker()
				else:
					_vs_use_hotbar(2))
		else:
			b.pressed.connect(func() -> void: _vs_use_hotbar(idx))
		layer.add_child(b); hotbar_buttons.append(b)
	var inv_btn := _style_btn(Button.new(), 18); inv_btn.text = "الحقيبة"
	inv_btn.position = Vector2(24, 334); inv_btn.size = Vector2(110, 56); inv_btn_ref = inv_btn
	inv_btn.pressed.connect(func() -> void: _vs_open_inventory()); layer.add_child(inv_btn)
	var sk_btn := _style_btn(Button.new(), 18); sk_btn.text = "المهارات"
	sk_btn.position = Vector2(24, 398); sk_btn.size = Vector2(110, 56); skills_btn_ref = sk_btn
	sk_btn.pressed.connect(func() -> void: _vs_open_skills()); layer.add_child(sk_btn)
	# generic service panel
	service_panel = _make_panel(layer, Vector2(350, 90), Vector2(900, 720)); service_panel.visible = false
	service_title = _hud_label(layer, Vector2(400, 108), Vector2(800, 52), 34, Color("#F2B544"))
	service_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; service_title.visible = false
	service_body = _hud_label(layer, Vector2(410, 166), Vector2(780, 150), 21)
	service_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	service_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; service_body.visible = false


func _vs_toggle_minimap() -> void:
	# v1.1: 1x -> 2x panel -> hidden -> 1x
	if not minimap_visible:
		minimap_visible = true; mx_minimap_scale = 1.0
	elif mx_minimap_scale < 1.5:
		mx_minimap_scale = 2.0
	else:
		minimap_visible = false; mx_minimap_scale = 1.0
	_mx_minimap_layout()
	_apply_minimap_visibility(game_started)
	_update_minimap()


func _vs_prompt() -> String:
	var v02 := _v02_prompt()
	if v02 != "": return v02
	var pos := progression.player_pos
	if fishing_state == "bite": return "تفاعل الآن! السمكة تعضّ!"
	if fishing_state == "cast": return "تنتظر... الماء يسمع."
	if pos.distance_to(qatir_pos) <= 80.0: return "تفاعل: قَطِير — ترقية وحدادة"
	if pos.distance_to(barbour_pos) <= 80.0: return "تفاعل: بَرْبُور — صيد"
	if pos.distance_to(pool_pos) <= 90.0: return "تفاعل: اصطد في البركة"
	if pos.distance_to(shuaa_pos) <= 90.0: return "تفاعل: شُعَاع — متجر"
	if pos.distance_to(bank_pos) <= 80.0: return "تفاعل: صندوق البنك"
	if pos.distance_to(board_pos) <= 80.0: return "تفاعل: لوح الهمس"
	if pos.distance_to(shrine_valley_pos) <= 80.0: return "تفاعل: مقام اللهب — راحة وسفر"
	if boss_active and boss.get("alive", false): return _boss_line("bridge", "weakness_bark_ar")
	return ""


func _vs_open_flame_menu() -> void:
	var fish := progression.count("fish_ash") + progression.count("fish_smoke")
	var waystone_acts: Array = []
	for key in progression.lair_opened:
		if BOSS_LAIR.has(key):
			var k := String(key)
			waystone_acts.append(["طريق الوكر: %s" % String(BOSS_LAIR[k]["name_ar"]), func() -> void:
				_vs_close_service()
				progression.player_pos = _lair_door_pos(k) + Vector2(0, 90)
				hero.position = progression.player_pos - Vector2(32, 96)
				camera.position = progression.player_pos
				autosave()])
	_vs_open_service("اللهب الأزرق", "صحتك: %d/%d · سمك نيئ: %d · جرعات: %d · أختامك: %s" % [progression.hero_hp, progression.max_hp(), fish, progression.count("item_potion"), ProgressionData.format_seals_ar(progression.seal_total())], [
		["استرح عند اللهب الأزرق", func() -> void:
			progression.hero_hp = progression.max_hp()
			_update_hud("جلستَ قرب اللهب الأزرق. عادت صحتك كاملة.")
			_vs_close_service()
			autosave()],
		["اطبخ سمكة", func() -> void:
			if progression.count("fish_ash") > 0 or progression.count("fish_smoke") > 0:
				_vs_cook()
			else:
				_update_hud("لا سمك نيئ معك للطبخ.")
			_vs_close_service()],
		["اشترِ جرعة شفاء (١٠ فلوس ختم)", func() -> void:
			if progression.count("seal_fals") >= 10:
				progression.add_item("seal_fals", -10)
				progression.add_item("item_potion", 1)
				_update_hud("اشتريتَ جرعة شفاء بعشرة فلوس ختم.")
				autosave()
			else:
				_update_hud("صحتك كاملة. الجرعة بعشرة فلوس ختم.")
			_vs_close_service()],
		["اشترِ بخور اللبان (٥ فلوس ختم)", func() -> void:
			if progression.count("seal_fals") >= 5:
				progression.add_item("seal_fals", -5)
				progression.add_item("mat_incense", 1)
				_update_hud("بخور اللبان طعام الجنّ وعطر مجالسهم. احمله هديةً أو اصنع كعكة بخور.")
				autosave()
			else:
				_update_hud("أختامك لا تكفي لشراء البخور.")
			_vs_close_service()],
		["اصنع كعكة بخور (بخور + رماد دافئ)", func() -> void:
			if progression.count("mat_incense") >= 1 and progression.count("mat_warm_ash") >= 1:
				progression.add_item("mat_incense", -1)
				progression.add_item("mat_warm_ash", -1)
				progression.add_item("food_incense_cake", 1)
				_gain_xp("cooking", 12)
				_update_hud("كعكة بخور: رمادٌ وملحٌ وعطرٌ يليق بمجلس الجنّ.")
				autosave()
			else:
				_update_hud("تحتاج بخور اللبان ورمادًا دافئًا.")
			_vs_close_service()],
		["البطل ونقاط الخصائص", func() -> void: _vs_close_service(); _hero_screen()],
	] + waystone_acts)


func _upgrade_odds(tier: int) -> float: # S01 target tier = tier+1
	if tier < 3: return 1.0
	if tier < 6: return 0.70
	if tier < 9: return 0.40
	return 0.20

func _vs_upgrade_weapon(force_roll := -1.0) -> bool:
	var w := progression.equipped_weapon
	var tier := int(progression.upgrades.get(w, 0))
	if tier >= 10:
		_update_hud("السلاح في أعلى ترقية (+10)."); return false
	var costs := [[2,0,20],[3,1,40],[4,2,80],[0,2,150],[0,4,300],[0,6,450],[2,8,650],[4,10,900],[6,14,1300],[8,20,2000]]
	var c: Array = costs[tier]
	var odds := minf(1.0, _upgrade_odds(tier) + _pet_bonus("forge")) # Stage6 D2 ember fox
	var fails := int(progression.upgrade_fails.get(w, 0))
	if fails >= 5: odds = 1.0 # pity
	if progression.count("mat_cold_iron_ore") < int(c[0]) or progression.count("mat_ember_iron") < int(c[1]) or progression.count("seal_fals") < int(c[2]):
		_update_hud("مواد الترقية ناقصة (فرصة %d%%): خام %d، حديد جمر %d، فلوس ختم %d" % [int(odds*100), int(c[0]), int(c[1]), int(c[2])])
		return false
	progression.add_item("mat_cold_iron_ore", -int(c[0])); progression.add_item("mat_ember_iron", -int(c[1])); progression.add_item("seal_fals", -int(c[2]))
	var roll := force_roll if force_roll >= 0.0 else rng.randf()
	if roll >= odds: # failure: keep level, pity++
		progression.upgrade_fails[w] = fails + 1
		if progression.count("item_enchant_protection") > 0:
			progression.add_item("item_enchant_protection", -1)
			progression.add_item("mat_cold_iron_ore", int(c[0])); progression.add_item("mat_ember_iron", int(c[1])); progression.add_item("seal_fals", int(c[2]))
			_update_hud("فشلت الترقية (%d%%) — حجر الحماية أعاد المواد. محاولات: %d/5" % [int(odds*100), fails+1])
		else:
			_update_hud("فشلت الترقية (%d%%) وبقي +%d. محاولات: %d/5" % [int(odds*100), tier, fails+1])
		play_sfx("ui_click"); autosave(); return false
	progression.upgrades[w] = tier + 1
	progression.upgrade_fails[w] = 0
	play_sfx("craft"); _gain_xp("smithing", 15); _v01_event("upgrade")
	_update_hud("رُقّي %s إلى +%d! (فرصة %d%%)" % [WEAPONS[w]["name_ar"], tier + 1, int(odds*100)])
	autosave(); return true


func _vs_smelt() -> bool:
	if progression.count("mat_cold_iron_ore") < 2:
		_update_hud("تحتاج خامين للصهر."); return false
	progression.add_item("mat_cold_iron_ore", -2)
	progression.add_item("mat_cold_iron_bar", 1)
	play_sfx("craft"); _gain_xp("smithing", 8)
	_update_hud("+١ سبيكة حديد بارد"); autosave(); return true


func _vs_craft_armor() -> bool:
	if progression.count("armor_bridge_ash") > 0:
		_update_hud("عندك عندك الدرع من قبل."); return false
	if not ("armor_bridge_ash" in progression.recipes):
		_update_hud("الوصفة تأتي من حارس الجسر."); return false
	if progression.count("mat_cold_iron_bar") < 4 or progression.count("mat_warm_ash") < 4:
		_update_hud("تحتاج ٤ سبائك و٤ رماد دافئ."); return false
	progression.add_item("mat_cold_iron_bar", -4)
	progression.add_item("mat_warm_ash", -4)
	progression.add_item("armor_bridge_ash", 1)
	play_sfx("craft"); _gain_xp("smithing", 40)
	_update_hud("صنعتَ درع رماد الجسر! دفاع +%d" % 6); autosave(); return true


func _vs_cast_fishing() -> String:
	if progression.best_tool_tier("rod") == 0:
		progression.add_item("tool_fishing_rod", 1)
		_update_hud("أخذتَ قصبة بسيطة.")
	play_sfx("fishing_cast")
	fishing_state = "cast"
	var fast := 1.0 / progression.tool_speed_mult("rod") * (0.9 if _p25_perk("fishing", "c") else 1.0) * (1.0 - _pet_bonus("fishing")) # reed heron
	fishing_timer = rng.randf_range(3.0, 8.0) * fast
	_update_hud("رميتَ القصبة... انتظر العضّة.")
	return "fishing_cast"


func _vs_catch_fish() -> String:
	fishing_state = ""
	play_sfx("fishing_catch")
	var roll := rng.randf()
	var rare_bonus := 0.05 * float(maxi(0, progression.best_tool_tier("rod") - 1)) + (0.03 if _p25_perk("fishing", "a") or _p25_perk("fishing", "c") else 0.0)
	var item := "fish_ash"; var xp := 12
	if roll < 0.05 + rare_bonus:
		item = "fish_memory"; xp = 30
	elif roll < 0.15 + rare_bonus:
		item = "scrap_copper"
	elif roll < 0.40:
		item = "fish_smoke"
	progression.add_item(item, 1)
	if item.begins_with("fish_"): _p27_note("fish", item) # P2-7
	_p27_daily_progress("fish", item)
	_gain_xp("fishing", xp)
	_narrative_trigger("first_fish")
	_update_hud("اصطدتَ: %s!" % _item_name(item))
	autosave()
	return "caught_" + item


func _vs_cook() -> String:
	var raw := "fish_smoke" if progression.count("fish_smoke") > 0 else "fish_ash"
	var food := "food_smoke_fish" if raw == "fish_smoke" else "food_ash_fish"
	progression.add_item(raw, -1)
	progression.add_item(food, 1)
	play_sfx("craft"); _gain_xp("cooking", 15)
	_update_hud("طبختَ: %s" % _item_name(food))
	autosave()
	return "cooked"


func _vs_buy(item: String, price: int) -> bool:
	if progression.count("seal_fals") < price:
		_update_hud("أختامك لا تكفي."); return false
	progression.add_item("seal_fals", -price)
	if item == "bundle_mage":
		if progression.count("wpn_staff_ash") == 0:
			progression.add_item("wpn_staff_ash", 1)
		progression.add_item("tome_ember", 10)
		progression.equipped_tome = "tome_ember"
	elif item == "ammo_arrow":
		progression.add_item(item, 10)
	else:
		progression.add_item(item, 1)
	play_sfx("merchant_coin")
	_update_hud("اشتريتَ %s." % _inv_name(item))
	autosave(); return true


func _vs_sell_junk() -> int:
	# S07 sell all junk: stacked materials only; equipped, hotbar and
	# accepted board quest targets are always kept.
	var keep := {}
	for id in [progression.equipped_weapon, progression.equipped_tome, progression.equipped_armor, progression.equipped_helm, progression.equipped_boots, progression.equipped_trinket, "fish_memory"]:
		keep[id] = true
	for id in progression.hotbar:
		keep[String(id)] = true
	for task in progression.board:
		if String(task.get("state", "")) == "accepted":
			keep[String(task.get("target", ""))] = true
	var total := 0
	for item in SELL_PRICES:
		var n := progression.count(item)
		if n > 0 and not keep.has(item):
			total += n * int(SELL_PRICES[item])
			progression.add_item(item, -n)
	progression.add_item("seal_fals", total)
	play_sfx("merchant_coin")
	_update_hud("بعتَ الخردة بـ %d فلس." % total)
	autosave()
	return total


func _vs_sell_all() -> int:
	return _vs_sell_junk()


func _vs_open_bank() -> void:
	var stored := 0
	for k in progression.bank: stored += int(progression.bank[k])
	_vs_open_service("صندوق البنك", "المخزّن: %d / %d · خام معك: %d · خشب: %d\nالأختام لا تُخزّن. رمادك يبقى مخاطرة." % [stored, progression.bank_slots * 99, progression.count("mat_cold_iron_ore"), progression.count("mat_ash_wood")], [
		["إيداع المواد كلها", func() -> void: _vs_bank_deposit(); _vs_open_bank()],
		["سحب المواد كلها", func() -> void: _vs_bank_withdraw(); _vs_open_bank()],
		["توسيع البنك +٣٠ (٥٠٠ فلس)", func() -> void:
			if progression.bank_slots < 90 and progression.count("seal_fals") >= 500:
				progression.add_item("seal_fals", -500); progression.bank_slots += 30; play_sfx("bank_deposit")
			_vs_open_bank()],
	])


func _vs_bank_deposit() -> void:
	for item in ["mat_cold_iron_ore","mat_ash_wood","mat_warm_ash","mat_smoke_thread","mat_ember_iron","mat_cold_iron_bar","mat_ember_heart","tome_ash","tome_ember","tome_shadow","tome_poison","tome_heat","tome_frost","tome_lightning","tome_void"]:
		var n := progression.count(item)
		if n > 0:
			progression.bank[item] = int(progression.bank.get(item, 0)) + n
			progression.add_item(item, -n)
	play_sfx("bank_deposit"); _update_hud("أودعتَ المواد."); autosave()


func _vs_bank_withdraw() -> void:
	for item in progression.bank.keys():
		progression.add_item(String(item), int(progression.bank[item]))
	progression.bank.clear()
	play_sfx("bank_withdraw"); _update_hud("سحبتَ المواد."); autosave()


func _vs_board_generate(region_id := "", level_override := -1) -> void:
	_p24_board_generate(region_id, level_override) # P2-4 regional board


func _vs_task_text(task: Dictionary) -> String:
	return _p24_task_text(task)


func _vs_task_done(task: Dictionary) -> bool:
	return _p24_task_done(task)


func _vs_board_action(idx: int) -> void:
	_p24_board_action(idx)


func _vs_spawn_elite(task: Dictionary = {}) -> void:
	_p24_spawn_elite(task)


func _vs_open_shrine(which: String) -> void:
	_vs_rest_shrine(which)
	_vs_open_service("مقام اللهب", "استرحتَ. صحتك كاملة، والمهام تجدّدت، والأصداء عادت.\nالشظايا: %d/٦" % progression.seal_shards.size(), [
		["سفر إلى عَتَبَة الرَّماد", func() -> void: _vs_travel("hub")],
		["سفر إلى مقام الوادي", func() -> void: _vs_travel("valley")],
		["إعادة توزيع المزايا", func() -> void: _vs_respec(); _vs_open_shrine(which)],
		["عصا وكتب (سحر)", func() -> void: _st_open_craft(which)],
		["سفر إلى مقام بعيد...", func() -> void: _mx_travel_menu(0)],
	])


func _vs_rest_shrine(which: String) -> void:
	if not (which in progression.lit_shrines):
		progression.lit_shrines.append(which)
	progression.last_shrine = which
	progression.hero_hp = progression.max_hp()
	if progression.board.all(func(t): return String(t.get("state","")) != "accepted"):
		_vs_board_generate()
	if "boss_bridge_keeper" in progression.defeated_bosses:
		progression.boss_echo_ready = true
		_vs_boss_reset()
	play_sfx("shrine_rest")
	_update_hud("استرحتَ عند مقام اللهب.")
	autosave()


func _vs_travel(which: String) -> void:
	if not (which in progression.lit_shrines):
		_update_hud("هذا المقام لم يُشعل بعد."); return
	_vs_close_service()
	progression.player_pos = (flame_pos if which == "hub" else shrine_valley_pos) + Vector2(70, 30)
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos; camera.reset_smoothing()
	region = which
	_set_ambience(which, true)
	_show_region("عَتَبَة الرَّماد" if which == "hub" else "وادي الجَمْر")
	autosave()


func _vs_respec() -> bool:
	var pts := progression.perks.size()
	var cost := 50 * pts
	if pts == 0 or progression.count("seal_fals") < cost:
		_update_hud("لا مزايا أو أختام ناقصة (%d)." % cost); return false
	progression.add_item("seal_fals", -cost)
	progression.perks.clear()
	play_sfx("shrine_rest"); _update_hud("أعدتَ توزيع المزايا."); autosave(); return true


func _vs_open_inventory() -> void:
	if not game_started or service_open: return
	var lines: Array = []
	for item in ITEM_AR:
		if progression.count(item) > 0:
			lines.append("%s\u200F: \u2066%d\u2069" % [_item_name(item), progression.count(item)])
	for id in WEAPONS:
		if progression.count(id) > 0:
			lines.append("%s\u200F \u2066+%d\u2069%s" % [WEAPONS[id]["name_ar"], int(progression.upgrades.get(id,0)), " (مجهّز)" if progression.equipped_weapon == id else ""])
	lines.append("الكتاب المحمّل\u200F: %s \u2066×%d\u2069" % [_item_name(progression.equipped_tome), progression.count(progression.equipped_tome)])
	if progression.seal_shards.size() > 0:
		lines.append("شظايا الختم\u200F: \u2066%d\u2069" % progression.seal_shards.size())
	_vs_open_service("الحقيبة", "\n".join(lines), [])
	_polish_inventory_grid()


func _vs_open_skills() -> void:
	if not game_started or service_open: return
	var lines: Array = []
	for skill in SKILL_AR:
		var pr := progression.xp_progress(skill)
		var _un := progression.next_skill_unlock(skill)
		lines.append("%s\u200F: مستوى \u2066%d\u2069 (\u2066%d/%d\u2069)%s — فتح مستوى \u2066%d\u2069: %s" % [SKILL_AR[skill], progression.skill_level(skill), pr.x, pr.y,
			" (مزية!)" if progression.perk_points(skill) > 0 else "", int(_un.get("level", 60)), String(_un.get("title_ar", ""))])
	lines.append("مستوى القتال\u200F: \u2066%d\u2069" % (progression.skill_level("melee") + progression.skill_level("magic")))
	var acts: Array = []
	for skill in SKILL_AR:
		if progression.perk_points(skill) > 0:
			var sk: String = skill
			acts.append(["اختر مزية %s" % SKILL_AR[sk], func() -> void: _vs_close_service(); _vs_choose_perk(sk)])
	_vs_open_service("المهارات", "\n".join(lines), acts)


func _vs_choose_perk(skill: String) -> void:
	var lvl := 5
	var levels: Array = [5, 15, 30, 45, 60] if skill == "magic" else [5, 10, 15, 20, 25, 30, 40, 50, 60]
	for l in levels:
		if progression.skill_level(skill) >= l and not progression.perks.has("%s:%d" % [skill, l]):
			lvl = l; break
	var choices: Array = ST_PERK_CHOICES.get(lvl, PERK_CHOICES["magic"]) if skill == "magic" else PERK_CHOICES[skill]
	_vs_open_service("مزية %s — مستوى %d" % [SKILL_AR[skill], lvl], "اختر واحدة من ثلاث. يمكن إعادة التوزيع عند المقام.\n" + "\n".join(choices), [
		[choices[0], func() -> void: progression.perks["%s:%d" % [skill, lvl]] = "a"; play_sfx("board_complete"); _vs_close_service(); autosave()],
		[choices[1], func() -> void: progression.perks["%s:%d" % [skill, lvl]] = "b"; play_sfx("board_complete"); _vs_close_service(); autosave()],
		[choices[2], func() -> void: progression.perks["%s:%d" % [skill, lvl]] = "c"; play_sfx("board_complete"); _vs_close_service(); autosave()],
	])


func _vs_use_hotbar(idx: int) -> void:
	if not game_started or service_open or paused: return
	match idx:
		0: use_potion()
		1:
			if progression.count("food_incense_cake") > 0:
				progression.add_item("food_incense_cake", -1)
				progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + 45)
				_gain_meter(20.0)
				play_sfx("pickup"); _update_hud("أكلتَ كعكة بخور. +٤٥ صحة، وحديدك يتنفّس.")
			elif progression.count("food_smoke_fish") > 0:
				progression.add_item("food_smoke_fish", -1)
				progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + 30)
				fire_resist_timer = 180.0
				play_sfx("pickup"); _update_hud("أكلتَ سمك دخان. مقاومة نار ٣ دقائق.")
			elif progression.count("food_ash_fish") > 0:
				progression.add_item("food_ash_fish", -1)
				progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + 30)
				play_sfx("pickup"); _update_hud("أكلتَ سمك رماد. +٣٠ صحة.")
			else:
				_update_hud("لا طعام. اصطد واطبخ عند اللهب.")
		2:
			_st_cycle_tome()
		3:
			if progression.count("lantern_brass") <= 0:
				_update_hud("لا فانوس. شُعَاع يبيع واحدًا.")
			else:
				lantern_on = not lantern_on
				lantern_light.energy = 1.2 if lantern_on else 0.0
				lantern_light.texture_scale = 4.0 * (1.0 + _pet_bonus("lantern"))
				play_sfx("ui_click")
				_update_hud("الفانوس %s." % ("مشتعل" if lantern_on else "مطفأ"))
	_update_hud()


func _vs_boss_start() -> void:
	boss["active"] = true; boss_active = true
	play_sfx("boss_intro_valley") # D1 unique Bridge sting (procedural, core_util)
	_set_music("boss")
	boss_bar.visible = true; boss_bar_bg.visible = true; boss_name_label.visible = true
	boss_name_label.text = ("صدى حارس الجسر · مستوى ٦" if boss["echo"] else "حارس الجسر · مستوى ٣ · الرتبة الأولى")
	_boss_say("bridge", "intro_ar")
	_boss_splash("bridge", bool(boss["echo"]), true)
	_popup("اكسر المراسي الأربع المضيئة لتُسقط درعه!") # P0-4: weakness readability
	_show_region("جسر الجمر")


func _vs_damage_boss(dmg: int, guaranteed: bool) -> bool:
	if not boss.get("alive", false) or not boss_active:
		return false
	if int(boss["shield"]) > 0 and not guaranteed:
		_sig_on_hit(boss, dmg, true) # D1 shield-strip signatures work on bosses
		_floater("%d (درع)" % dmg, boss["pos"], Color("#8A8D93"))
		play_sfx("hit", true)
		return true
	var mult := 2.0 if float(boss["stagger"]) > 0.0 else 1.0
	var defence := 2 if _vs_anchors_alive() == 0 else 8
	var final := mitigate(float(dmg) * mult, defence)
	boss["hp"] = int(boss["hp"]) - final
	if int(boss["hp"]) > 0: _sig_on_hit(boss, final, true)
	boss["flash"] = 0.12
	play_sfx("hit", true)
	_floater(str(final), boss["pos"], Color("#F2B544") if mult > 1.0 else Color("#D8D2C4"))
	var frac := float(boss["hp"]) / float(boss["max_hp"])
	var new_phase := 1 if frac > 0.66 else (2 if frac > 0.33 else 3)
	if new_phase > int(boss["phase"]) and int(boss["hp"]) > 0:
		boss["phase"] = new_phase
		boss["shield"] = int(boss["shield"]) + 30 # P0-4: gentler phase shield
		_popup("ازداد غضب حارس الجسر!")
		_vs_boss_summon(new_phase)
	if int(boss["hp"]) <= 0:
		_vs_boss_die()
	return true


func _vs_anchors_alive() -> int:
	var n := 0
	for a in boss.get("anchors", []):
		if a["alive"]: n += 1
	return n


func _vs_break_anchor(a: Dictionary) -> void:
	a["alive"] = false
	(a["spr"] as Sprite2D).modulate = Color(0.4, 0.4, 0.4, 0.6)
	boss["stagger"] = 3.0
	boss["shield"] = 0
	boss["state"] = "stagger"
	boss["pos"] = boss["pos"].move_toward(a["pos"], 60.0)
	play_sfx("heavy_strike")
	_floater("انقطعت سلسلة! اضربه الآن!", boss["pos"], Color("#6FC7E8"))
	if _vs_anchors_alive() == 0:
		_boss_say("bridge", "weakness_bark_ar")


func _vs_attack_boss(w: Dictionary) -> bool:
	if not boss_active or not boss.get("alive", false):
		return false
	var landed := false
	# anchors first (weakness)
	for a in boss["anchors"]:
		if a["alive"] and progression.player_pos.distance_to(a["pos"]) <= float(w["reach"]) + 30.0:
			a["hp"] = int(a["hp"]) - hero_damage()
			play_sfx("hit", true)
			_floater(str(hero_damage()), a["pos"])
			if int(a["hp"]) <= 0:
				_vs_break_anchor(a)
			landed = true
	for b in boss["braziers"]:
		if b["alive"] and progression.player_pos.distance_to(b["pos"]) <= float(w["reach"]) + 26.0:
			b["hp"] = int(b["hp"]) - hero_damage()
			if int(b["hp"]) <= 0:
				b["alive"] = false
				(b["spr"] as Sprite2D).visible = false
				play_sfx("heavy_strike")
				if progression.player_pos.distance_to(b["pos"]) <= 64.0:
					damage_hero(8, 99)
				_vs_damage_boss(18, true)
			landed = true
	if progression.player_pos.distance_to(boss["pos"]) <= float(w["reach"]) + 34.0:
		var acc := progression.accuracy() + int(w["acc"])
		if force_hit or rng.randi_range(1, 100) <= hit_chance(acc, 8):
			if _vs_damage_boss(hero_damage(), false):
				landed = true
		else:
			_floater("أخطأت", boss["pos"])
	return landed


func _vs_heavy_boss() -> void:
	if not boss_active or not boss.get("alive", false):
		return
	for a in boss["anchors"]:
		if a["alive"] and progression.player_pos.distance_to(a["pos"]) <= 96.0:
			_vs_break_anchor(a)
			return
	if progression.player_pos.distance_to(boss["pos"]) <= 110.0:
		if int(boss["shield"]) > 0:
			boss["shield"] = 0
			_floater("انكسر الدرع!", boss["pos"], Color("#6FC7E8"))
		boss["stagger"] = maxf(float(boss["stagger"]), 1.0)
		_vs_damage_boss(int(hero_damage() * 2.5), true)


func _vs_boss_summon(phase: int) -> void:
	var alive_adds := 0
	for m in monsters:
		if m.get("boss_add", false) and m["alive"]: alive_adds += 1
	var spawns := ["crawler", "crawler"] if phase == 2 else ["crawler", "crawler", "dancer"]
	for t in spawns:
		if alive_adds >= 3: break
		_add_monster(t, boss["pos"] + Vector2(rng.randf_range(-120, 120), rng.randf_range(-70, 70)))
		monsters[monsters.size() - 1]["boss_add"] = true
		alive_adds += 1
	_boss_say("bridge", "phase_ar")


func _vs_boss_die() -> void:
	narrative.record_boss_kill("boss_bridge_keeper", hero_class()) # N01
	_qst_event("kill", "boss:bridge", 1) # P2-6 boss quest
	_p24_on_boss_defeated("boss_bridge_keeper") # P2-4 boss echo task
	boss["alive"] = false; boss_active = false
	call_deferred("_p27_fight_end", "bridge") # P2-7 boss log; deferred so loot lands first
	boss_bar.visible = false; boss_bar_bg.visible = false; boss_name_label.visible = false
	_fx_boss_death_seq(boss["spr"], "btv_boss_haris_aljisr")
	play_sfx("monster_death")
	_set_music("valley")
	var first := not ("boss_bridge_keeper" in progression.defeated_bosses)
	if first:
		progression.defeated_bosses.append("boss_bridge_keeper")
		if not ("shard_bridge" in progression.seal_shards):
			progression.seal_shards.append("shard_bridge")
			play_sfx("shard_pickup")
		progression.add_item("seal_fals", 300)
		progression.add_item("wpn_crossing_hammer", 1)
		if not ("armor_bridge_ash" in progression.recipes):
			progression.recipes.append("armor_bridge_ash")
		_gain_combat_xp(400)
		_boss_say("bridge", "defeat_ar", "حصلتَ على شظية الجسر ومطرقة العبور!")
	else:
		progression.boss_echo_ready = false
		progression.add_item("seal_fals", 120)
		progression.add_item("mat_ember_iron", rng.randi_range(2, 3))
		if rng.randf() < 0.10:
			if progression.count("helm_bridge_keeper") == 0:
				progression.add_item("helm_bridge_keeper", 1)
				_popup("خوذة حارس الجسر!")
			else:
				progression.add_item("seal_fals", 150)
		_gain_combat_xp(240)
		_update_hud("سقط صدى الملك. حديد جمر وأختام.")
	_st_boss_loot("bridge", first)
	autosave()


func _update_minimap() -> void:
	if minimap_hero:
		minimap_hero.position = _minimap_map(progression.player_pos) - minimap_hero.size * 0.5
	if minimap_hero_ring:
		minimap_hero_ring.position = _minimap_map(progression.player_pos) - minimap_hero_ring.size * 0.5
	if minimap_boss:
		var any_boss := boss_active or ra_boss_active != "" or rb_boss_active != "" or rc_boss_active != ""
		minimap_boss.visible = minimap_visible and any_boss
		minimap_boss.position = _minimap_map(_nearest_boss_pos()) - minimap_boss.size * 0.5
	if minimap_tower:
		minimap_tower.position = _minimap_map(P2_TOWER_DOOR) - minimap_tower.size * 0.5
	_mx_update_minimap_shrines()


func _minimap_map(pos: Vector2) -> Vector2:
	var fx := clampf((pos.x - WORLD.position.x) / WORLD.size.x, 0.0, 1.0)
	var fy := clampf((pos.y - WORLD.position.y) / WORLD.size.y, 0.0, 1.0)
	return Vector2(20, 148) + Vector2(fx * 168.0, fy * 101.0) * mx_minimap_scale

func _vs_physics(delta: float) -> void:
	fire_resist_timer = maxf(0.0, fire_resist_timer - delta)
	if lantern_light:
		lantern_light.position = progression.player_pos
	# minimap dots
	_update_minimap()
	# fishing timers
	if fishing_state == "cast":
		fishing_timer -= delta
		if fishing_timer <= 0.0:
			fishing_state = "bite"; fishing_timer = 0.8
			play_sfx("fishing_splash", true)
			_popup("! السمكة تعضّ — تفاعل الآن")
	elif fishing_state == "bite":
		fishing_timer -= delta
		if fishing_timer <= 0.0:
			fishing_state = ""
			_update_hud("هربت السمكة...")
	_vs_tele_sync()
	# boss trigger / retreat reset
	if boss.get("alive", false) and not boss_active and progression.player_pos.x > BOSS_DECK.position.x + 110.0 and absf(progression.player_pos.y - 450.0) < 140.0:
		_vs_boss_start()
	if boss_active and boss.get("alive", false):
		if progression.player_pos.x < BOSS_DECK.position.x - 80.0:
			_vs_boss_reset()
			_update_hud("تراجعتَ. عاد حارس الجسر إلى مكانه.")
			return
		_vs_boss_update(delta)
		boss_bar.size.x = 576.0 * clampf(float(boss["hp"]) / float(boss["max_hp"]), 0.0, 1.0)
		boss_bar.color = Color("#6FC7E8") if int(boss["shield"]) > 0 else Color("#C0392B")


func _vs_boss_cd(name: String, cd: float) -> bool:
	var cds: Dictionary = boss["cooldowns"]
	if float(cds.get(name, 0.0)) > 0.0:
		return false
	cds[name] = cd * (0.8 if int(boss["phase"]) == 3 else 1.0)
	return true


const BossTelegraph := preload("res://scripts/boss_telegraph.gd")
var vs_tele: Node2D = null


func _vs_tele_sync() -> void:
	var state := String(boss.get("state", ""))
	var show: bool = boss_active and boss.get("alive", false) and float(boss.get("stagger", 0.0)) <= 0.0 \
		and state in ["tele_sweep", "tele_slam", "tele_charge"]
	if not show:
		if vs_tele:
			vs_tele.visible = false
		return
	if not vs_tele:
		vs_tele = BossTelegraph.new()
		vs_tele.z_index = -50 # above the deck, under every actor
		add_child(vs_tele)
	var pos: Vector2 = boss["pos"]
	vs_tele.visible = true
	vs_tele.progress = clampf(1.0 - float(boss["timer"]) / maxf(0.01, float(boss.get("tele_dur", 1.0))), 0.0, 1.0)
	if state == "tele_charge":
		vs_tele.kind = "lane"
		vs_tele.position = Vector2(0, pos.y)
		vs_tele.from_left = (boss["charge_dir"] as Vector2).x >= 0.0
		var x0 := pos.x if vs_tele.from_left else BOSS_DECK.position.x
		var x1 := BOSS_DECK.end.x if vs_tele.from_left else pos.x
		vs_tele.lane = Rect2(x0, -52.0, x1 - x0, 104.0)
	else:
		vs_tele.kind = "circle"
		vs_tele.position = boss["slam_pos"] if state == "tele_slam" else pos
		vs_tele.radius = 56.0 if state == "tele_slam" else 100.0
	vs_tele.queue_redraw()


func _vs_boss_update(delta: float) -> void:
	var cds: Dictionary = boss["cooldowns"]
	for k in cds: cds[k] = maxf(0.0, float(cds[k]) - delta)
	boss["flash"] = maxf(0.0, float(boss["flash"]) - delta)
	var spr := boss["spr"] as Sprite2D
	spr.position = boss["pos"] - Vector2(96, 190) # L4: 256px v04 frame at 0.75, feet anchored
	spr.z_index = _depth_z(boss["pos"].y)
	spr.modulate = Color(2,2,2) if float(boss["flash"]) > 0.0 else (Color(0.75,0.85,1.0,0.8) if boss["echo"] else Color.WHITE)
	for a in boss["anchors"]: # P0-4: anchors pulse warm so the weakness reads at a glance
		if a["alive"] and is_instance_valid(a.get("spr")):
			var pulse := 0.5 + 0.5 * sin(float(Time.get_ticks_msec()) / 220.0)
			(a["spr"] as Sprite2D).modulate = Color(1.15 + 0.35 * pulse, 0.95 + 0.2 * pulse, 0.65)
	if float(boss["stagger"]) > 0.0:
		boss["stagger"] = float(boss["stagger"]) - delta
		spr.texture = _tex("res://assets/sprites/btv_boss_haris_aljisr_hurt_v01.png")
		_apply_orientation(spr, boss)
		return
	boss["timer"] = float(boss["timer"]) - delta
	var dist := progression.player_pos.distance_to(boss["pos"])
	var phase := int(boss["phase"])
	match String(boss["state"]):
		"idle", "chase":
			spr.texture = _tex("res://assets/sprites/btv_boss_haris_aljisr_%s_v01.png" % _walk_frame2(boss, 34.0)) if dist > 90.0 else _tex("res://assets/sprites/btv_boss_haris_aljisr_idle_v01.png") # anim8 distance+phase
			var speed := 60.0 * (1.2 if phase == 3 else 1.0) * (1.15 if _vs_anchors_alive() == 0 else 1.0)
			if dist > 90.0:
				boss["pos"] = boss["pos"].move_toward(progression.player_pos, speed * delta)
				boss["pos"].x = clampf(boss["pos"].x, BOSS_DECK.position.x + 30, BOSS_DECK.position.x + BOSS_DECK.size.x - 30)
				boss["pos"].y = clampf(boss["pos"].y, BOSS_DECK.position.y + 30, BOSS_DECK.position.y + BOSS_DECK.size.y - 30)
			# pick attack
			if dist < 100.0 and _vs_boss_cd("sweep", 2.4):
				boss["state"] = "tele_sweep"; boss["timer"] = 0.8; boss["tele_dur"] = 0.8
			elif phase >= 2 and absf(progression.player_pos.y - boss["pos"].y) < 28.0 and dist > 160.0 and _vs_boss_cd("charge", 9.0):
				boss["state"] = "tele_charge"; boss["timer"] = 0.9; boss["tele_dur"] = 0.9
				boss["charge_dir"] = Vector2(signf(progression.player_pos.x - boss["pos"].x), 0)
			elif dist > 140.0 and phase >= 2 and _vs_boss_cd("toll", 6.0):
				boss["state"] = "tele_toll"; boss["timer"] = 0.6
			elif dist > 110.0 and _vs_boss_cd("slam", 5.0):
				boss["state"] = "tele_slam"; boss["timer"] = 0.9; boss["tele_dur"] = 0.9
				boss["slam_pos"] = progression.player_pos
			elif phase == 3 and _vs_boss_cd("rain", 11.0):
				boss["state"] = "rain"; boss["timer"] = 0.1; boss["rain_left"] = 6
		"tele_sweep", "tele_slam", "tele_toll", "tele_charge":
			spr.texture = _tex("res://assets/sprites/btv_boss_haris_aljisr_telegraph_v01.png")
			if float(boss["timer"]) <= 0.0:
				match String(boss["state"]):
					"tele_sweep":
						spr.texture = _tex("res://assets/sprites/btv_boss_haris_aljisr_attack_v01.png")
						if dist <= 100.0:
							damage_hero(12 if phase == 1 else 16, 16) # P0-4: gentler phase-1 sweep
							progression.player_pos += (progression.player_pos - boss["pos"]).normalized() * 40.0
						boss["state"] = "recover"; boss["timer"] = 0.8
					"tele_slam":
						spr.texture = _tex("res://assets/sprites/btv_boss_haris_aljisr_attack_v01.png") # A03
						play_sfx("heavy_strike")
						if progression.player_pos.distance_to(boss.get("slam_pos", boss["pos"])) <= 56.0:
							damage_hero(16 if phase == 1 else 20, 99) # P0-4: gentler phase-1 slam
						if phase >= 2 and not boss.get("slam_delayed", false):
							# V04 delayed attack: held second slam tracks late, 1.1s wind-up
							boss["slam_delayed"] = true
							boss["state"] = "tele_slam"; boss["timer"] = 1.1; boss["tele_dur"] = 1.1
							boss["slam_pos"] = progression.player_pos
							_floater("ضربة مؤجّلة!", boss["pos"], Color("#F2B544"))
						else:
							boss["slam_delayed"] = false
							boss["state"] = "recover"; boss["timer"] = 1.6 # V04 opening after big attack
					"tele_toll":
						spr.texture = _tex("res://assets/sprites/btv_boss_haris_aljisr_attack_v01.png") # A03
						for ang in [-0.35, 0.0, 0.35]:
							var dir: Vector2 = (progression.player_pos - boss["pos"]).normalized().rotated(ang)
							projectiles.append({"pos": boss["pos"] + Vector2(0, -60), "vel": dir * 200.0,
								"poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", boss["pos"], 1.0, 3950),
								"dmg": 10, "acc": 16, "life": 3.0}) # P0-4
						boss["state"] = "recover"; boss["timer"] = 0.8
					"tele_charge":
						boss["state"] = "charge"; boss["timer"] = 1.4; boss["charge_hit"] = false
		"charge":
			spr.texture = _tex("res://assets/sprites/btv_boss_haris_aljisr_attack_v01.png") # A03 charge strike frame
			boss["pos"] += boss["charge_dir"] * 260.0 * delta
			if not boss.get("charge_hit", false) and dist < 52.0:
				boss["charge_hit"] = true
				damage_hero(20, 16) # P0-4
			if boss["pos"].x <= BOSS_DECK.position.x + 34 or boss["pos"].x >= BOSS_DECK.position.x + BOSS_DECK.size.x - 34:
				boss["pos"].x = clampf(boss["pos"].x, BOSS_DECK.position.x + 34, BOSS_DECK.position.x + BOSS_DECK.size.x - 34)
				boss["stagger"] = 2.0
				_floater("اصطدم بالحاجز! اضربه!", boss["pos"], Color("#6FC7E8"))
				boss["state"] = "recover"; boss["timer"] = 1.6 # V04 opening
			elif float(boss["timer"]) <= 0.0:
				boss["state"] = "recover"; boss["timer"] = 1.6 # V04 opening after charge
		"rain":
			spr.texture = _tex("res://assets/sprites/btv_boss_haris_aljisr_attack_v01.png") # A03 channel frame
			if float(boss["timer"]) <= 0.0 and int(boss.get("rain_left", 0)) > 0:
				boss["rain_left"] = int(boss["rain_left"]) - 1
				boss["timer"] = 0.4
				var target := progression.player_pos + Vector2(rng.randf_range(-90, 90), rng.randf_range(-70, 70))
				projectiles.append({"pos": target + Vector2(0, -220), "vel": Vector2(0, 300),
					"poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", target, 1.0, 3950),
					"dmg": 12, "acc": 99, "life": 0.75}) # P0-4
			if int(boss.get("rain_left", 0)) <= 0:
				boss["state"] = "recover"; boss["timer"] = 1.6 # V04 opening after rain
		"recover", "stagger":
			if float(boss["timer"]) <= 0.0:
				boss["state"] = "chase"
	if float(boss["flash"]) > 0.0: spr.texture = _tex("res://assets/sprites/btv_boss_haris_aljisr_hurt_v01.png") # A03 hit frame
	_apply_orientation(spr, boss) # 4-orientation idle/move swap


func _mx_build_hud(layer: CanvasLayer) -> void:
	mx_minimap_shrines.clear()
	for id in _mx_all_shrines():
		var dot := ColorRect.new()
		dot.size = Vector2(6, 6)
		dot.color = Color("#8A8D93")
		dot.set_meta("shrine_id", id)
		layer.add_child(dot)
		mx_minimap_shrines.append(dot)
	_mx_minimap_layout()
	_mx_update_minimap_shrines()


func _mx_update_minimap_shrines() -> void:
	var all := _mx_all_shrines()
	for dot in mx_minimap_shrines:
		var id := String(dot.get_meta("shrine_id"))
		if not all.has(id):
			continue
		(dot as ColorRect).position = _minimap_map(all[id]["pos"]) - Vector2(3, 3)
		(dot as ColorRect).color = Color("#6FC7E8") if (id == "hub" or id in progression.lit_shrines) else Color("#8A8D93")


func _mx_interact() -> String:
	var pos := progression.player_pos
	for id in MX_SECRETS:
		if not (id in progression.mx_secret_loot) and pos.distance_to(MX_SECRETS[id]["pos"]) <= 80.0:
			return _mx_claim_secret(id)
	for id in MX_SHRINES:
		if pos.distance_to(MX_SHRINES[id]["pos"]) <= 80.0:
			_mx_open_shrine(id)
			return "mx_shrine_" + id
	for pos2 in mx_fishing_spots:
		if pos.distance_to(pos2) <= 90.0:
			return _vs_cast_fishing()
	return ""


func _mx_open_shrine(id: String) -> void:
	var def: Dictionary = MX_SHRINES[id]
	var reg := String(def["region"])
	if not (id in progression.lit_shrines):
		progression.lit_shrines.append(id)
	progression.last_shrine = id
	progression.hero_hp = progression.max_hp()
	progression.day_time = 17.6 # v2.5 perpetual dusk
	ra_hero_poison = 0.0
	rb_thirst = 0.0
	rb_frost = 0.0
	rc_fear = 0.0
	if progression.board.all(func(t): return String(t.get("state", "")) != "accepted"):
		_vs_board_generate()
	# echo refresh for parent region kings
	if reg == "valley" and "boss_bridge_keeper" in progression.defeated_bosses:
		progression.boss_echo_ready = true
		_vs_boss_reset()
	for key in RA_BOSS_DEFS:
		if String(RA_BOSS_DEFS[key]["id"]) in progression.defeated_bosses:
			progression.ra_echo_ready[key] = true
			_ra_boss_reset(key)
	for key in RB_BOSS_DEFS:
		if String(RB_BOSS_DEFS[key]["id"]) in progression.defeated_bosses:
			progression.rb_echo_ready[key] = true
			_rb_boss_reset(key)
	for key in RC_BOSS_DEFS:
		if String(RC_BOSS_DEFS[key]["id"]) in progression.defeated_bosses:
			progression.rc_echo_ready[key] = true
			_rc_boss_reset(key)
	play_sfx("shrine_rest")
	_vs_open_service(String(def["name_ar"]), String(def["lore"]) + "\nالشظايا: %d/٦ · صحتك كاملة." % progression.seal_shards.size(), [
		["سفر إلى مقام...", func() -> void: _mx_travel_menu(0)],
		["عصا وكتب (سحر)", func() -> void: _st_open_craft(reg)],
		["صنع في هذه المنطقة", func() -> void: _mx_region_craft(reg); _mx_open_shrine(id)],
		["إعادة توزيع المزايا", func() -> void: _vs_respec(); _mx_open_shrine(id)],
	])
	autosave()


func _st_hit_boss(raw: float, elem: String, buildup: float, tome_id: String, guaranteed := false, meter_gain := 6.0) -> bool:
	var ab := _st_active_boss()
	if ab.is_empty():
		return false
	var acc := int(weapon().get("acc", 0)) + progression.accuracy("magic") # P1-6: magic accuracy parity
	if not guaranteed and not force_hit and rng.randi_range(1, 100) > hit_chance(acc, int(ab["eva"])):
		_floater("أخطأت", ab["pos"])
		return false
	var b: Dictionary = ab["dict"]
	if elem == "void" and int(b.get("shield", 0)) > 0:
		var strip := maxi(1, int(round(float(b["shield"]) * 0.08)))
		b["shield"] = maxi(0, int(b["shield"]) - strip)
		_floater("محو الدرع -%d" % strip, ab["pos"], Color("#8C7AB8"))
	# pre-scale so boss mitigate() yields magic-pierce (30% def) result
	var def_f := float(ab["def"])
	var input_dmg := raw * _st_element_mult(elem, _st_boss_element(String(ab["key"])), true) * (50.0 + def_f) / (50.0 + def_f * 0.7)
	var landed := false
	match String(ab["kind"]):
		"vs": landed = _vs_damage_boss(int(round(input_dmg)), guaranteed)
		"ra": landed = _ra_damage_boss(int(round(input_dmg)), guaranteed)
		"rb": landed = _rb_damage_boss(int(round(input_dmg)), guaranteed)
		"rc": landed = _rc_damage_boss(int(round(input_dmg)), guaranteed)
	if landed:
		_st_apply_element_boss(b, elem, buildup, raw)
		_gain_meter(meter_gain)
		if tome_id != "":
			_gain_xp("magic", int(TOMES[tome_id]["xp"]) * 2)
	return landed


func _st_nova() -> bool:
	var tome_id := progression.equipped_tome
	var burned := 0
	if _st_ensure_tome():
		tome_id = progression.equipped_tome
		burned = mini(3, progression.count(tome_id))
		progression.add_item(tome_id, -burned)
	var elem := _st_status_element(tome_id)
	var radius := 150.0 + (30.0 if _st_perk(45, "a") else 0.0)
	var raw := _st_cast_raw(tome_id) * 2.2 * (0.7 + 0.1 * float(burned))
	if _st_perk(45, "a"):
		raw *= 1.35
	play_sfx("nova_" + elem)
	if bool(settings.get("vibration", true)):
		Input.vibrate_handheld(120)
	_duck_ambience()
	var ring := _sprite("res://assets/sprites/btv_vfx_nova_ring_v01.png", progression.player_pos - Vector2(radius, radius), radius / 32.0, 3950)
	ring.modulate = ST_ELEMENT_COLOR[elem]
	st_fx.append({"spr": ring, "timer": 0.45})
	var buildup := 100.0
	for m in monsters:
		if m["alive"] and progression.player_pos.distance_to(m["pos"]) <= radius + 18.0:
			m["pos"] += (m["pos"] - progression.player_pos).normalized() * 40.0
			_st_hit_monster(m, raw, elem, buildup, "", true, 0.0)
	var ab := _st_active_boss()
	if not ab.is_empty() and progression.player_pos.distance_to(ab["pos"]) <= radius + 44.0:
		_st_hit_boss(raw, elem, buildup, "", true, 0.0)
	if burned > 0 and progression.count(tome_id) <= 0:
		_st_ensure_tome()
	meter = 0.0 # heavy consumes meter after hit gains, net zero
	_update_hud("انفجار %s! احترق %d كتب." % [ST_ELEMENT_AR[elem], burned])
	return true


func _st_physics(delta: float) -> void:
	st_save_floater_cd = maxf(0.0, st_save_floater_cd - delta)
	var dead_fx: Array = []
	for fx in st_fx:
		fx["timer"] = float(fx["timer"]) - delta
		(fx["spr"] as Sprite2D).modulate.a = clampf(float(fx["timer"]) / 0.45, 0.0, 1.0)
		if float(fx["timer"]) <= 0.0:
			dead_fx.append(fx)
	for fx in dead_fx:
		(fx["spr"] as Sprite2D).queue_free()
		st_fx.erase(fx)
	# boss elemental DoT
	var ab := _st_active_boss()
	if not ab.is_empty():
		var b: Dictionary = ab["dict"]
		var st: Dictionary = b.get("elem_status", {})
		for kind in ["burn", "poison"]:
			if float(st.get(kind, 0.0)) > 0.0:
				st[kind] = float(st[kind]) - delta
				st[kind + "_tick"] = float(st.get(kind + "_tick", 0.0)) + delta
				if float(st[kind + "_tick"]) >= 1.0:
					st[kind + "_tick"] = 0.0
					var dmg := maxi(1, int(round(float(st.get(kind + "_dmg", 1.0)))))
					match String(ab["kind"]):
						"vs": _vs_damage_boss(dmg, true)
						"ra": _ra_damage_boss(dmg, true)
						"rb": _rb_damage_boss(dmg, true)
						"rc": _rc_damage_boss(dmg, true)
		b["elem_status"] = st
	# friendly projectiles
	var dead: Array = []
	for p in projectiles:
		if not bool(p.get("friendly", false)):
			continue
		p["pos"] += p["vel"] * delta
		p["life"] = float(p["life"]) - delta
		(p["poly"] as Sprite2D).position = p["pos"] - Vector2(16, 16)
		(p["poly"] as Sprite2D).rotation = (p["vel"] as Vector2).angle()
		var consumed := false
		# weakness objects first (anchors/desks/seats): magic can exploit mechanics
		if boss_active and boss.get("alive", false):
			for a in boss.get("anchors", []):
				if a["alive"] and p["pos"].distance_to(a["pos"]) <= 36.0:
					a["hp"] = int(a["hp"]) - int(round(float(p["raw"])))
					_floater(str(int(round(float(p["raw"])))), a["pos"])
					if int(a["hp"]) <= 0:
						_vs_break_anchor(a)
					consumed = true
					break
		if not consumed and rc_boss_active == "katib":
			for d in rc_desks:
				if d["alive"] and p["pos"].distance_to(d["pos"]) <= 36.0:
					d["hp"] = int(d["hp"]) - int(round(float(p["raw"])))
					if int(d["hp"]) <= 0:
						d["alive"] = false
						(d["spr"] as Sprite2D).visible = false
						var kb: Dictionary = rc_bosses["katib"]
						kb["stagger"] = 3.5
						kb["shield"] = 0
						kb["state"] = "recover"
						kb["timer"] = 0.8
						_floater("انكسر المكتب! اضربه!", kb["pos"], Color("#6FC7E8"))
					consumed = true
					break
		if not consumed and rc_boss_active == "seventh":
			for seat in rc_seats:
				if seat["alive"] and p["pos"].distance_to(seat["pos"]) <= 36.0:
					seat["hp"] = int(seat["hp"]) - int(round(float(p["raw"])))
					if int(seat["hp"]) <= 0:
						seat["alive"] = false
						(seat["spr"] as Sprite2D).modulate = Color(0.4, 0.4, 0.4, 0.6)
						var broken := 0
						for s2 in rc_seats:
							if not s2["alive"]:
								broken += 1
						if broken >= 2:
							var sb: Dictionary = rc_bosses["seventh"]
							sb["stagger"] = 4.0
							sb["shield"] = 0
							_floater("انكسر مقعدان باردان!", sb["pos"], Color("#6FC7E8"))
					consumed = true
					break
		if not consumed:
			for m in monsters:
				if not m["alive"] or p["checked"].has(m):
					continue
				if p["pos"].distance_to(m["pos"]) <= 30.0:
					p["checked"][m] = true
					if bool(p.get("bow", false)):
						if _strike_monster(m, 1.0, false): consumed = true
					elif _st_hit_monster(m, float(p["raw"]), String(p["element"]), float(p["buildup"]), String(p["tome_id"])):
						consumed = true
					break
		if not consumed:
			var ab2 := _st_active_boss()
			if not ab2.is_empty() and p["pos"].distance_to(ab2["pos"]) <= 46.0:
				if _st_hit_boss(float(p["raw"]), String(p["element"]), float(p["buildup"]), String(p["tome_id"])):
					consumed = true
				else:
					p["life"] = 0.0
		if consumed or float(p["life"]) <= 0.0 or not WORLD.has_point(p["pos"]):
			dead.append(p)
	for p in dead:
		_release_proj_sprite(p["poly"])
		projectiles.erase(p)


func _fr_open_shrine(id: String) -> void:
	var def: Dictionary = FR_SHRINES[id]
	if not (id in progression.lit_shrines):
		progression.lit_shrines.append(id)
	progression.last_shrine = id
	progression.hero_hp = progression.max_hp()
	progression.day_time = 17.6 # v2.5 rest until grey dawn-dusk
	ra_hero_poison = 0.0; rb_thirst = 0.0; rb_frost = 0.0; rc_fear = 0.0
	var parent = _fr_parent_region(String(def["region"]))
	# Warden echo refresh at sector shrines.
	for key in FR_WARDENS:
		if String(FR_WARDENS[key]["id"]) in progression.defeated_bosses:
			progression.mx2_warden_echo_ready[key] = true
	_fr_reset_wardens()
	play_sfx("shrine_rest")
	_vs_open_service(String(def["name_ar"]), String(def["lore"]) + "\nصحتك كاملة، والفجر قريب.", [
		["سفر إلى مقام...", func() -> void: _mx_travel_menu(0)],
		["عصا وكتب (سحر)", func() -> void: _st_open_craft(parent)],
		["صنع في المنطقة الأم", func() -> void: _mx_region_craft(parent); _fr_open_shrine(id)],
		["إعادة توزيع المزايا", func() -> void: _vs_respec(); _fr_open_shrine(id)],
	])
	autosave()


func _inv_action(id: String) -> bool:
	if progression.count(id) <= 0:
		return false
	if progression.is_equipped(id) and _inv_slot(id) in ["armor", "helm", "boots", "trinket"]:
		progression.unequip_gear(_inv_slot(id))
	elif WEAPONS.has(id):
		progression.equipped_weapon = id
	elif TOMES.has(id):
		progression.equipped_tome = id
	elif progression.gear_slot(id) != "":
		if not progression.equip_gear(id):
			return false
	elif id == "item_potion":
		if service_open:
			# use_potion guards on service_open via hotbar only; direct heal here
			if progression.hero_hp >= progression.max_hp():
				return false
			progression.add_item(id, -1)
			progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + int(round(progression.max_hp() * 0.35)))
		elif not use_potion():
			return false
	elif id == "item_antidote":
		progression.add_item(id, -1)
		ra_hero_poison = 0.0
	elif id.begins_with("food_"):
		progression.add_item(id, -1)
		progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + 30)
		if id == "food_smoke_fish":
			fire_resist_timer = 180.0
	elif id in ["item_water_flask", "item_water_flask_big"]:
		if _pet_flask_consume():
			progression.add_item(id, -1)
		rb_thirst = 0.0
	elif id == "item_pet_food":
		if not _p2_feed_pet():
			return false
	else:
		return false
	play_sfx("ui_click")
	autosave()
	_update_hud()
	if service_open and inv_detail_label:
		_inv_refresh()
	return true


func _inv_refresh() -> void:
	if service_open:
		_polish_inventory_grid()


func _polish_inventory_grid() -> void:
	_polish_clear_inventory()
	if not hud_layer:
		return
	service_body.visible = false # real inventory UI replaces the text list
	var entries := _inv_entries(inv_filter, inv_sort)
	if inv_selected == "" or (progression.count(inv_selected) <= 0 and inv_selected != "seal_shards"):
		inv_selected = String(entries[0][0]) if entries.size() > 0 else "wpn_cold_hammer"
	# Filter tabs (Arabic reading order: الكل at the right)
	for i in range(INV_FILTERS.size()):
		var f: Array = INV_FILTERS[i]
		var fb := _style_btn(Button.new(), 18)
		fb.text = String(f[1])
		fb.position = Vector2(1230 - (i + 1) * 143, 156)
		fb.size = Vector2(136, 44)
		if String(f[0]) == inv_filter:
			fb.modulate = Color(1.25, 1.1, 0.8)
		var fid := String(f[0])
		fb.pressed.connect(func() -> void: inv_filter = fid; _inv_refresh())
		_inv_add(fb)
	# Sort cycle + skills/companions shortcuts
	var sort_ar: String = {"power": "القوة", "count": "العدد", "name": "الاسم"}.get(inv_sort, "القوة")
	var sort_b := _style_btn(Button.new(), 17)
	sort_b.text = "ترتيب: " + String(sort_ar)
	sort_b.position = Vector2(370, 208); sort_b.size = Vector2(150, 40)
	sort_b.pressed.connect(func() -> void:
		inv_sort = {"power": "count", "count": "name", "name": "power"}.get(inv_sort, "power")
		_inv_refresh())
	_inv_add(sort_b)
	var sk_b := _style_btn(Button.new(), 17)
	sk_b.text = "المهارات"
	sk_b.position = Vector2(528, 208); sk_b.size = Vector2(120, 40)
	sk_b.pressed.connect(func() -> void: _vs_close_service(); _vs_open_skills())
	_inv_add(sk_b)
	var cp_b := _style_btn(Button.new(), 17)
	cp_b.text = "الرفقاء"
	cp_b.position = Vector2(656, 208); cp_b.size = Vector2(120, 40)
	cp_b.pressed.connect(func() -> void: _vs_close_service(); _p2_open_companions())
	_inv_add(cp_b)
	var count_l := _hud_label(hud_layer, Vector2(784, 212), Vector2(446, 34), 17, Color("#B9C4CC"))
	count_l.text = "%d صنفًا · دفاعك %d" % [entries.size(), progression.defence()]
	polish_inv_nodes.append(count_l)
	# Gear-slot column (right, Arabic start): one label per slot
	var slot_ids := {"weapon": progression.equipped_weapon, "tome": progression.equipped_tome,
		"armor": progression.equipped_armor, "helm": progression.equipped_helm,
		"boots": progression.equipped_boots, "trinket": progression.equipped_trinket}
	var sy := 252.0
	for slot in ["weapon", "tome", "armor", "helm", "boots", "trinket"]:
		var gid := String(slot_ids[slot])
		var sl := _hud_label(hud_layer, Vector2(930, sy), Vector2(300, 34), 17,
			Color("#F2B544") if gid != "" else Color("#8A8D93"))
		sl.text = "%s: %s" % [String(INV_SLOT_AR[slot]), _inv_name(gid) if gid != "" else "فارغة"]
		polish_inv_nodes.append(sl)
		inv_slot_labels.append(sl)
		sy += 32.0
	# Detail pane under the slots
	inv_detail_icon = TextureRect.new()
	inv_detail_icon.position = Vector2(930, 448); inv_detail_icon.size = Vector2(64, 64)
	inv_detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	inv_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	inv_detail_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_inv_add(inv_detail_icon)
	inv_detail_label = _hud_label(hud_layer, Vector2(930, 448), Vector2(300, 278), 15)
	inv_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inv_detail_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	inv_detail_label.clip_text = false
	polish_inv_nodes.append(inv_detail_label)
	inv_action_btn = _style_btn(Button.new(), 19)
	inv_action_btn.position = Vector2(370, 646); inv_action_btn.size = Vector2(540, 42)
	inv_action_btn.pressed.connect(func() -> void: _inv_action(inv_selected))
	_inv_add(inv_action_btn)
	# Scrollable tappable grid (no 42-cell truncation)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(370, 256); scroll.size = Vector2(540, 380)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_inv_add(scroll)
	var grid := GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)
	for e in entries:
		var id := String(e[0])
		var cell := _style_btn(Button.new(), 13)
		cell.custom_minimum_size = Vector2(70, 70)
		cell.clip_contents = true
		cell.size = Vector2(70, 70)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.10, 0.11, 0.14, 0.92)
		sb.border_color = Color("#FFFFFF") if id == inv_selected else (Color("#F2B544") if bool(e[2]) else Color(0.77, 0.50, 0.26, 0.55))
		sb.set_border_width_all(3 if id == inv_selected or bool(e[2]) else 1)
		sb.set_corner_radius_all(8)
		cell.add_theme_stylebox_override("normal", sb)
		cell.add_theme_stylebox_override("hover", sb)
		cell.add_theme_stylebox_override("pressed", sb)
		var icon_path := "res://assets/sprites/btv_icon_shard_v01.png" if id == "seal_shards" else _polish_item_icon(id)
		cell.icon = _tex(icon_path)
		cell.expand_icon = true
		cell.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var cl := Label.new()
		cl.position = Vector2(2, 46); cl.size = Vector2(66, 20)
		cl.layout_direction = Control.LAYOUT_DIRECTION_LTR
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cl.add_theme_font_size_override("font_size", 14)
		cl.add_theme_color_override("font_color", Color("#FFFFFF"))
		cl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		cl.add_theme_constant_override("outline_size", 4)
		var tier := int(progression.upgrades.get(id, 0))
		cl.text = ("×%d" % int(e[1]) if int(e[1]) > 1 else "") + (" +%d" % tier if tier > 0 else ("مجهز" if bool(e[2]) else ""))
		cl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(cl)
		var cid := id
		cell.pressed.connect(func() -> void: _inv_select(cid); _inv_refresh())
		grid.add_child(cell)
		inv_grid_buttons.append(cell)
	_inv_select(inv_selected)
	for n in polish_inv_nodes:
		if is_instance_valid(n) and (n as Node).get_parent() == hud_layer:
			hud_layer.move_child(n, -1)


func _shot_fixes(layer: CanvasLayer) -> void:
	# Title: key art already carries baked calligraphy title + tagline;
	# the UI labels duplicated them overlapping. Keep labels (tests/text)
	# but transparent — the painted logo is the title now.
	var ctrls: Array = title_panel.get_meta("controls")
	for i in range(1, mini(3, ctrls.size())):
		(ctrls[i] as Control).modulate.a = 0.0
	# Clock: was top-center colliding with compass prop/event banner.
	# Move under the HUD card with a dark outline pill effect.
	if fr_clock_label:
		fr_clock_label.position = Vector2(1232, 188); fr_clock_label.size = Vector2(200, 32)
		fr_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fr_clock_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		fr_clock_label.add_theme_constant_override("outline_size", 6)
	# Hotbar: icon overlapped/clipped the Arabic label (كتاب -> كتا).
	# Smaller icon top, label anchored bottom.
	for b in hotbar_buttons:
		var hb := b as Button
		hb.clip_text = false
		for ch in hb.get_children():
			if ch is TextureRect:
				var ic := ch as TextureRect
				ic.custom_minimum_size = Vector2.ZERO
				ic.offset_left = -14; ic.offset_right = 14
				ic.offset_top = 3; ic.offset_bottom = 31
	# Pause bottom row: all five (رسوم/لمس/مذكرات/أهداف/هروب لمقام) share
	# one row inside the panel. Widening only three overlapped the other two
	# (P2 gate screenshot), so keep the original 132px cells for all five.
	var fr_keys := ["fr_رسوم", "fr_لمس", "btn_journal", "btn_goals", "btn_fr_هروب لمقام"]
	for i in range(fr_keys.size()):
		if setting_controls.has(fr_keys[i]):
			var fb := setting_controls[fr_keys[i]] as Button
			fb.position = Vector2(462 + i * 140, 798); fb.size = Vector2(132, 50)
	# Menu dim backdrop: service/pause panels floated over live HUD/controls.
	shot_dim = ColorRect.new()
	shot_dim.position = Vector2.ZERO; shot_dim.size = Vector2(1600, 900)
	shot_dim.color = Color(0.01, 0.01, 0.03, 0.62)
	shot_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shot_dim.visible = false
	layer.add_child(shot_dim)


func _shot_tick() -> void:
	_sc2_tick()
	if not shot_dim or not hud_layer:
		return
	var show := game_started and (service_open or paused)
	if shot_dim.visible != show:
		shot_dim.visible = show
	if show:
		# Sit directly under the open panel, above HUD/touch controls.
		var panel: Control = service_panel if service_open else pause_panel
		if panel and shot_dim.get_index() != panel.get_index() - 1:
			hud_layer.move_child(shot_dim, panel.get_index())


func _sc2_fixes(layer: CanvasLayer) -> void:
	# --- premium minimap: muted parchment palette instead of flat blocks ---
	var palette := {"hub": Color("#8A7B5C"), "valley": Color("#9C5A34"), "forest": Color("#33513A"),
		"marsh": Color("#3D6157"), "desert": Color("#B99B6B"), "heights": Color("#8E9AA2"),
		"ruins": Color("#3A5E73"), "throne": Color("#55436E"), "waste": Color("#6E6A63"),
		"nebula": Color("#2A4234"), "salt": Color("#CBBd9C"), "reed": Color("#38665C")}
	for i in range(minimap_cells.size()):
		var cx := i / 12
		var cy := i % 12
		var world_pos := WORLD.position + Vector2((float(cx) + 0.5) / 18.0 * WORLD.size.x,
			(float(cy) + 0.5) / 12.0 * WORLD.size.y)
		var cell := minimap_cells[i] as ColorRect
		cell.color = palette.get(_mx_region_at(world_pos), Color("#8A7B5C"))
		cell.color.a = 0.94
	if minimap_bg:
		var msb := StyleBoxFlat.new()
		msb.bg_color = Color(0.09, 0.08, 0.07, 0.96)
		msb.border_color = Color("#8A5A2E"); msb.set_border_width_all(3)
		msb.set_corner_radius_all(14)
		msb.shadow_color = Color(0, 0, 0, 0.65); msb.shadow_size = 10
		minimap_bg.add_theme_stylebox_override("panel", msb)
	# parchment/contour/compass overlay above cells, below dots (tick syncs scale)
	sc2_minimap_overlay = TextureRect.new()
	sc2_minimap_overlay.texture = _tex("res://assets/ui/minimap_parchment_sc2.png")
	sc2_minimap_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sc2_minimap_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	sc2_minimap_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sc2_minimap_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc2_minimap_overlay.modulate.a = 0.85
	layer.add_child(sc2_minimap_overlay)
	# inner gilt frame line
	sc2_minimap_frame = Panel.new()
	sc2_minimap_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0, 0, 0, 0)
	fsb.border_color = Color(0.95, 0.71, 0.27, 0.55); fsb.set_border_width_all(1)
	fsb.set_corner_radius_all(11)
	sc2_minimap_frame.add_theme_stylebox_override("panel", fsb)
	layer.add_child(sc2_minimap_frame)
	# label pill backing
	sc2_minimap_pill = Panel.new()
	sc2_minimap_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.05, 0.06, 0.09, 0.78)
	psb.border_color = Color(0.77, 0.50, 0.26, 0.8); psb.set_border_width_all(1)
	psb.set_corner_radius_all(14)
	sc2_minimap_pill.add_theme_stylebox_override("panel", psb)
	layer.add_child(sc2_minimap_pill)
	if minimap_label:
		minimap_label.add_theme_color_override("font_color", Color("#F2D8A0"))
	# diamond markers instead of square dots
	for dot in [minimap_hero, minimap_hero_ring, minimap_boss, minimap_tower]:
		if dot:
			(dot as ColorRect).pivot_offset = (dot as ColorRect).size * 0.5
			(dot as ColorRect).rotation_degrees = 45.0
	if minimap_hero:
		minimap_hero.color = Color("#FFE9B0")
	if minimap_hero_ring:
		minimap_hero_ring.color = Color(0.95, 0.71, 0.27, 0.85)
	if minimap_tower:
		minimap_tower.color = Color("#F2B544")


func _sc2_tick() -> void:
	# minimap overlay/frame/pill follow panel pos/size/visibility (1x/2x/hidden)
	if sc2_minimap_overlay and minimap_bg:
		var v: bool = minimap_bg.visible
		sc2_minimap_overlay.visible = v
		sc2_minimap_overlay.position = minimap_bg.position + Vector2(4, 4)
		sc2_minimap_overlay.size = minimap_bg.size - Vector2(8, 8)
		if sc2_minimap_frame:
			sc2_minimap_frame.visible = v
			sc2_minimap_frame.position = minimap_bg.position + Vector2(5, 5)
			sc2_minimap_frame.size = minimap_bg.size - Vector2(10, 10)
		if sc2_minimap_pill and minimap_label:
			sc2_minimap_pill.visible = v
			if sc2_minimap_pill.get_index() > minimap_label.get_index():
				hud_layer.move_child(sc2_minimap_pill, minimap_label.get_index()) # pill behind label text
			sc2_minimap_pill.position = minimap_label.position + Vector2(52, 1)
			sc2_minimap_pill.size = Vector2(120, 27) * mx_minimap_scale
		# keep overlay/frame above cells, below hero/boss dots
		if v and hud_layer and minimap_hero:
			var target := minimap_hero.get_index()
			if sc2_minimap_overlay.get_index() != target - 2:
				hud_layer.move_child(sc2_minimap_overlay, target - 2)
				hud_layer.move_child(sc2_minimap_frame, target - 1)
	# shrine dots: gold when lit, dim parchment when not
	for dot in mx_minimap_shrines:
		var id := String((dot as Control).get_meta("shrine_id"))
		(dot as ColorRect).color = Color("#F2B544") if (id == "hub" or id in progression.lit_shrines) else Color(0.85, 0.80, 0.68, 0.55)
	# skills icon cards replace the plain text list
	var want: bool = service_open and service_title and service_title.text == "المهارات"
	if want and not sc2_skills_shown:
		_sc2_show_skills()
	elif not want and sc2_skills_shown:
		_sc2_clear_skills()
		if service_open and polish_inv_nodes.is_empty() and service_body:
			service_body.visible = true
	if want:
		# perk-choice buttons sit below the card grid, close stays put
		var y := 592.0
		for i in range(service_buttons.size() - 1):
			var b := service_buttons[i] as Button
			if is_instance_valid(b):
				b.position = Vector2(520, y); b.size = Vector2(560, 48)
				y += 54.0


func _sc2_clear_skills() -> void:
	for n in sc2_skill_nodes:
		if is_instance_valid(n):
			(n as Node).queue_free()
	sc2_skill_nodes.clear()
	sc2_skills_shown = false


func _sc2_show_skills() -> void:
	_sc2_clear_skills()
	if not hud_layer:
		return
	sc2_skills_shown = true
	service_body.visible = false # icon cards replace text list (body kept for tests)
	var skills: Array = SKILL_AR.keys()
	var origin := Vector2(398, 168)
	var cell := Vector2(272, 132)
	for i in range(skills.size()):
		var skill := String(skills[i])
		var pos := origin + Vector2(float(i % 3) * cell.x, float(i / 3) * cell.y)
		var perk: bool = progression.perk_points(skill) > 0
		var card := Panel.new()
		card.position = pos; card.size = Vector2(260, 120)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.09, 0.10, 0.13, 0.94)
		sb.border_color = Color("#F2B544") if perk else Color(0.77, 0.50, 0.26, 0.55)
		sb.set_border_width_all(2 if perk else 1); sb.set_corner_radius_all(14)
		sb.shadow_color = Color(0, 0, 0, 0.55); sb.shadow_size = 6
		card.add_theme_stylebox_override("panel", sb)
		hud_layer.add_child(card); sc2_skill_nodes.append(card)
		var ic := TextureRect.new()
		ic.texture = _tex("res://assets/sprites/btv_icon_skill_%s_v04.png" % skill)
		ic.custom_minimum_size = Vector2.ZERO
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud_layer.add_child(ic); sc2_skill_nodes.append(ic)
		ic.position = pos + Vector2(176, 14); ic.size = Vector2(72, 72) # icon right (RTL lead)
		var name_l := _hud_label(hud_layer, pos + Vector2(14, 14), Vector2(156, 36), 25, Color("#F2D8A0"))
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		name_l.text = SKILL_AR[skill] + (" (مزية)" if perk else "")
		sc2_skill_nodes.append(name_l)
		var pr := progression.xp_progress(skill)
		var lvl_l := _hud_label(hud_layer, pos + Vector2(14, 52), Vector2(156, 30), 19, Color("#D8D2C4"))
		lvl_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lvl_l.text = "مستوى %d" % progression.skill_level(skill)
		sc2_skill_nodes.append(lvl_l)
		var _un2 := progression.next_skill_unlock(skill)
		var un_l := _hud_label(hud_layer, pos + Vector2(14, 78), Vector2(156, 24), 14, Color("#9FE8C8"))
		un_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		un_l.text = "فتح %d: %s" % [int(_un2.get("level", 60)), String(_un2.get("title_ar", ""))]
		sc2_skill_nodes.append(un_l)
		# XP bar
		var bar_bg := Panel.new()
		bar_bg.position = pos + Vector2(16, 92); bar_bg.size = Vector2(228, 13)
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color(0.16, 0.15, 0.13, 0.95); bsb.set_corner_radius_all(6)
		bar_bg.add_theme_stylebox_override("panel", bsb)
		hud_layer.add_child(bar_bg); sc2_skill_nodes.append(bar_bg)
		var frac := clampf(float(pr.x) / float(maxi(pr.y, 1)), 0.0, 1.0)
		if frac > 0.01:
			var bar := Panel.new()
			bar.position = pos + Vector2(16 + 228.0 * (1.0 - frac), 92) # fills from right (RTL)
			bar.size = Vector2(228.0 * frac, 13)
			var fsb2 := StyleBoxFlat.new()
			fsb2.bg_color = Color("#E07B39"); fsb2.set_corner_radius_all(6)
			bar.add_theme_stylebox_override("panel", fsb2)
			hud_layer.add_child(bar); sc2_skill_nodes.append(bar)
		var xp_l := _hud_label(hud_layer, pos + Vector2(176, 84), Vector2(72, 26), 15, Color("#B9C4CC"))
		xp_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		xp_l.text = "%d/%d" % [pr.x, pr.y]
		xp_l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		xp_l.add_theme_constant_override("outline_size", 4)
		sc2_skill_nodes.append(xp_l)
	var note := _hud_label(hud_layer, Vector2(410, 566), Vector2(780, 30), 19, Color("#B9C4CC"))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.text = "مستوى القتال: %d — مزية بانتظار الاختيار" % (progression.skill_level("melee") + progression.skill_level("magic"))
	sc2_skill_nodes.append(note)
	for n in sc2_skill_nodes:
		hud_layer.move_child(n, -1)


func _ui_panel(layer: CanvasLayer, pos: Vector2, size: Vector2, alpha: float, radius := 16) -> Panel:
	var pn := Panel.new()
	pn.position = pos; pn.size = size
	pn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pn.add_theme_stylebox_override("panel", _ctl_style(radius, Color(0.04, 0.05, 0.08, alpha), Color(0.77, 0.50, 0.26, 0.65), 1))
	layer.add_child(pn)
	return pn


func _ui_resize_ornate(b: Button, center: Vector2, sz: Vector2) -> void:
	b.custom_minimum_size = sz # first: old min-size would clamp shrink
	b.position = center - sz * 0.5
	b.size = sz
	if b.has_meta("ctl_icon"):
		var ic := b.get_meta("ctl_icon") as TextureRect
		var isz := minf(sz.x, sz.y) * 0.46
		ic.offset_left = -isz * 0.5; ic.offset_right = isz * 0.5
		ic.offset_top = -isz * 0.62; ic.offset_bottom = isz * 0.38
	if b.has_meta("ctl_label"):
		var lb := b.get_meta("ctl_label") as Label
		lb.add_theme_font_size_override("font_size", 17 if sz.x >= 110.0 else 14)
		lb.offset_top = -28.0; lb.offset_bottom = -5.0


func _ui_enlarge_hitbox(b: Button) -> void:
	# Invisible hitbox +20% beyond the visible circle: grow the Button,
	# inset rings/label so the painted circle keeps its exact size/center.
	var center := b.position + b.size * 0.5
	var visible := b.size
	var grown := visible * 1.2
	var inset := (grown - visible) * 0.5
	b.position = center - grown * 0.5
	b.size = grown
	b.custom_minimum_size = grown
	b.set_meta("ui_visible_size", visible)
	for ch in b.get_children():
		if ch is Panel: # gilt rings: full-rect anchors, inset by the growth
			var ring := ch as Panel
			ring.offset_left += inset.x; ring.offset_top += inset.y
			ring.offset_right -= inset.x; ring.offset_bottom -= inset.y
		elif ch is Label:
			var lb := ch as Label
			lb.offset_left += inset.x; lb.offset_right -= inset.x
			lb.offset_bottom -= inset.y; lb.offset_top -= inset.y


func _ui_fixes(layer: CanvasLayer) -> void:
	# --- 1. dedupe potion: hotbar only, right-cluster copy removed ---
	if touch_buttons.has("potion"):
		var potion := touch_buttons["potion"] as Button
		potion.visible = false
		potion.disabled = true
		potion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# --- 1. clean 4-button radial arc, bottom-right ---
	_ui_resize_ornate(touch_buttons["attack"], Vector2(1466, 764), Vector2(154, 154))
	_ui_resize_ornate(touch_buttons["dodge"], Vector2(1316, 782), Vector2(118, 118))
	_ui_resize_ornate(touch_buttons["heavy"], Vector2(1466, 604), Vector2(118, 118))
	_ui_resize_ornate(touch_buttons["interact"], Vector2(1324, 648), Vector2(106, 106))
	# swap: small icon near the weapon name (under the status card)
	_ui_resize_ornate(touch_buttons["swap"], Vector2(972, 176), Vector2(56, 56))
	# --- 1. mount/companion/book: left-edge collapsible drawer ---
	ui_drawer_toggle = _style_btn(Button.new(), 18)
	ui_drawer_toggle.text = _tr("أدوات (إخفاء)", "Tools (hide)")
	ui_drawer_toggle.position = Vector2(24, 448); ui_drawer_toggle.size = Vector2(110, 52)
	ui_drawer_toggle.pressed.connect(func() -> void:
		ui_drawer_open = not ui_drawer_open
		ui_drawer_toggle.text = _tr("أدوات (إخفاء)", "Tools (hide)") if ui_drawer_open else "أدوات")
	layer.add_child(ui_drawer_toggle)
	ui_drawer_panel = _ui_panel(layer, Vector2(24, 504), Vector2(232, 96), 0.72, 16)
	layer.move_child(ui_drawer_panel, (touch_buttons["mount"] as Button).get_index()) # behind drawer buttons
	var drawer_centers := {"mount": Vector2(64, 552), "pet": Vector2(136, 552), "tome": Vector2(208, 552)}
	var drawer_icons := {"mount": "res://assets/sprites/btv_mount_ash_horse_idle_v04.png", "pet": "res://assets/sprites/btv_pet_ash_pup_idle_v04.png", "tome": "res://assets/sprites/btv_wpn_tome_lightning_v04.png"}
	for id in UI_DRAWER_IDS:
		var db := touch_buttons[id] as Button
		_ui_resize_ornate(db, drawer_centers[id], Vector2(72, 72))
		db.add_theme_stylebox_override("normal", _ctl_style(36, Color(0.10, 0.11, 0.14, 0.92), Color("#C47F42"), 2))
		if db.has_meta("ctl_icon"):
			(db.get_meta("ctl_icon") as TextureRect).texture = _tex(drawer_icons[id])
		if db.has_meta("ctl_label"):
			(db.get_meta("ctl_label") as Label).add_theme_font_size_override("font_size", 16)
	# --- 2. hotbar: كتاب unclipped, even padding, height -15% (62 -> 53) ---
	var hot_labels := ["جرعة", "طعام", "كتاب", "فانوس"]
	for i in range(hotbar_buttons.size()):
		var hb := hotbar_buttons[i] as Button
		hb.position = Vector2(571 + i * 118, 800) # 104 wide + 14 padding
		hb.size = Vector2(104, 53)
		hb.text = ""
		hb.clip_text = false
		for ch in hb.get_children():
			if ch is TextureRect:
				var ic := ch as TextureRect
				ic.offset_left = -13; ic.offset_right = 13
				ic.offset_top = 2; ic.offset_bottom = 28
		var lb := Label.new()
		lb.text = hot_labels[i]
		lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lb.layout_direction = Control.LAYOUT_DIRECTION_LTR
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.add_theme_font_size_override("font_size", 16)
		lb.add_theme_color_override("font_color", Color("#EDE3C8"))
		lb.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		lb.add_theme_constant_override("outline_size", 4)
		lb.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		lb.offset_top = -25.0; lb.offset_bottom = -2.0
		hb.add_child(lb)
		hb.set_meta("ui_label", lb)
	_st_refresh_hotbar()
	# --- 3. clock pill above the minimap/radar, never overlapping it ---
	ui_clock_pill = _ui_panel(layer, Vector2(16, 76), Vector2(176, 30), 0.72, 15)
	if fr_clock_label:
		fr_clock_label.position = Vector2(16, 79); fr_clock_label.size = Vector2(176, 26)
		fr_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fr_clock_label.add_theme_font_size_override("font_size", 17)
		layer.move_child(fr_clock_label, -1)
	if fr_event_marker:
		fr_event_marker.position = Vector2(260, 368); fr_event_marker.size = Vector2(320, 30)
	# --- 3. status card: height -20% (168 -> 134), opacity 0.75, padding ---
	if ctl_hud_backing:
		ctl_hud_backing.position = Vector2(932, 12); ctl_hud_backing.size = Vector2(640, 134)
		ctl_hud_backing.add_theme_stylebox_override("panel", _ctl_style(18, Color(0.05, 0.06, 0.09, 0.75), Color(0.77, 0.50, 0.26, 0.8), 2))
	if ctl_hero_portrait:
		ctl_hero_portrait.position = Vector2(1488, 22); ctl_hero_portrait.size = Vector2(72, 72)
	if ctl_hp_bg:
		ctl_hp_bg.position = Vector2(1034, 26); ctl_hp_bg.size = Vector2(424, 24)
	hud_hp_bar.position = Vector2(1036, 28); hud_hp_bar.size = Vector2(420, 20)
	hud_hp_text.position = Vector2(1034, 24); hud_hp_text.size = Vector2(424, 28)
	if ctl_meter_bg:
		ctl_meter_bg.position = Vector2(1034, 56); ctl_meter_bg.size = Vector2(424, 14)
	hud_meter_bar.position = Vector2(1036, 58); hud_meter_bar.size.y = 10
	hud_meter_text.custom_minimum_size = Vector2.ZERO
	hud_meter_text.position = Vector2(1034, 54); hud_meter_text.size = Vector2(424, 16) # inside meter bar, no weapon-line overlap
	hud_weapon_icon.position = Vector2(948, 74); hud_weapon_icon.size = Vector2(48, 48)
	hud_inv.position = Vector2(1014, 68); hud_inv.size = Vector2(446, 44)
	hud_inv.add_theme_font_size_override("font_size", 16)
	hud_inv.add_theme_constant_override("line_spacing", -6)
	for i in range(ctl_icon_row.size()):
		var tr := ctl_icon_row[i][0] as TextureRect
		var cl := ctl_icon_row[i][1] as Label
		var ix := 1526.0 - float(i) * 80.0
		tr.position = Vector2(ix, 116); tr.size = Vector2(24, 24) # 6px bottom padding in card
		cl.position = Vector2(ix - 44, 114); cl.size = Vector2(42, 28)
		cl.add_theme_font_size_override("font_size", 18)
	# --- 4. subtitle scrim above the hotbar ---
	ui_subtitle_scrim = _ui_panel(layer, Vector2(430, 682), Vector2(740, 48), 0.70, 18)
	hud_status.position = Vector2(450, 688); hud_status.size = Vector2(700, 36)
	hud_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.move_child(hud_status, -1)
	if prompt_label:
		prompt_label.position = Vector2(500, 638); prompt_label.size = Vector2(600, 36)
	# --- 5. hitboxes +20% (idle/press opacity in _ui_tick) ---
	for id in UI_COMBAT_IDS:
		_ui_enlarge_hitbox(touch_buttons[id])
	# rebase touch-layout customization on the cleaned positions
	for id in touch_buttons:
		var b2 := touch_buttons[id] as Button
		fr_touch_base[id] = {"pos": b2.position, "size": b2.size}
	_fr_apply_touch_layout()
	if touch_buttons.has("potion"):
		(touch_buttons["potion"] as Button).visible = false
	# --- 6. world: y-sort, ground layer, shadows, filtering, camera ---
	y_sort_enabled = true
	ui_ground_layer = Node2D.new()
	ui_ground_layer.name = "GroundLayer"
	ui_ground_layer.z_index = -1 # ground band below feet/shadows/entities
	ui_ground_layer.y_sort_enabled = false
	add_child(ui_ground_layer)
	for child in get_children():
		if child is Sprite2D and (child as Sprite2D).z_index <= -60:
			(child as Sprite2D).reparent(ui_ground_layer)
	if hero:
		hero.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ui_shadow_count = 0
	for pr in prop_sprites:
		var spr := pr["spr"] as Sprite2D
		if not is_instance_valid(spr):
			continue
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR # illustrated v04 hub, unified
		var pos := pr["pos"] as Vector2
		var w := 44.0
		if spr.texture:
			w = clampf(float(spr.texture.get_width()) * absf(spr.scale.x) * 0.42, 22.0, 72.0)
		var shadow := Polygon2D.new()
		var pts := PackedVector2Array()
		for k in range(20):
			var ang := TAU * float(k) / 20.0
			pts.append(Vector2(cos(ang) * w, sin(ang) * w * 0.30))
		shadow.polygon = pts
		shadow.color = Color(0, 0, 0, 0.35)
		shadow.position = pos + Vector2(0, 6)
		shadow.z_index = _depth_z(pos.y) - 1
		add_child(shadow)
		ui_shadow_count += 1
	for child in layer.get_children():
		if child is TextureRect:
			(child as TextureRect).texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if camera:
		# player dead-center of the SAFE area: above hotbar, left of combat arc
		camera.offset = Vector2(70, 45)


func _ui_tick() -> void:
	if touch_buttons.has("potion"):
		(touch_buttons["potion"] as Button).visible = false # deduped, always
	if not ui_drawer_toggle:
		return
	var hud_on: bool = ui_drawer_toggle.visible and game_started
	if ui_drawer_panel:
		ui_drawer_panel.visible = hud_on and ui_drawer_open
	for id in UI_DRAWER_IDS:
		if touch_buttons.has(id):
			(touch_buttons[id] as Button).visible = hud_on and ui_drawer_open
			(touch_buttons[id] as Button).modulate.a = 1.0
	if ui_clock_pill and fr_clock_label:
		ui_clock_pill.visible = fr_clock_label.visible
	if ui_subtitle_scrim and hud_status:
		ui_subtitle_scrim.visible = hud_status.visible
	# inventory/skills pills stay under the 1x minimap (mx layout shifts them)
	if mx_minimap_scale <= 1.0:
		if inv_btn_ref:
			inv_btn_ref.position = Vector2(18, 268)
		if skills_btn_ref:
			skills_btn_ref.position = Vector2(106, 268)
	# idle opacity 0.60, brighten to 1.0 on press (joystick + combat arc)
	for id in UI_COMBAT_IDS:
		if touch_buttons.has(id):
			var b := touch_buttons[id] as Button
			b.modulate.a = 1.0 if b.is_pressed() else 0.72
	if camera and fr_shake_timer <= 0.0:
		camera.offset = Vector2(70, 45) # safe-area center (shake adds on top)
	var stick_a := 1.0 if stick_active else 0.60
	if ctl_stick_base_rect:
		ctl_stick_base_rect.modulate.a = stick_a
	if stick_knob_poly:
		stick_knob_poly.modulate.a = stick_a


func _map_world_frac(pos: Vector2) -> Vector2:
	return Vector2(clampf((pos.x - WORLD.position.x) / WORLD.size.x, 0.0, 1.0),
		clampf((pos.y - WORLD.position.y) / WORLD.size.y, 0.0, 1.0))


func _map_img_rect(img: Image, r: Rect2i, c: Color) -> void:
	img.fill_rect(r.intersection(Rect2i(0, 0, img.get_width(), img.get_height())), c)


func _map_img_disc(img: Image, center: Vector2, radius: float, c: Color) -> void:
	var x0 := int(center.x - radius); var x1 := int(center.x + radius)
	var y0 := int(center.y - radius); var y1 := int(center.y + radius)
	for y in range(maxi(y0, 0), mini(y1, img.get_height() - 1) + 1):
		for x in range(maxi(x0, 0), mini(x1, img.get_width() - 1) + 1):
			if Vector2(x, y).distance_to(center) <= radius:
				img.set_pixel(x, y, c)


func _map_img_line(img: Image, a: Vector2, b: Vector2, width: float, c: Color) -> void:
	var steps := maxi(2, int(a.distance_to(b) / 3.0))
	for i in range(steps + 1):
		_map_img_disc(img, a.lerp(b, float(i) / float(steps)), width, c)


func _map_make_detail() -> ImageTexture:
	# Painted silhouette layer: water distinct, roads lighter, buildings
	# darker — drawn over the region cells so the map reads at a glance.
	var w := 864; var h := 676
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var water := Color(0.16, 0.45, 0.62, 0.48)
	var water_edge := Color(0.45, 0.75, 0.88, 0.9)
	# water bodies: sample the real region map (marsh/ruins/reed = wet)
	for gy in range(0, h, 6):
		for gx in range(0, w, 6):
			var wp := WORLD.position + Vector2(float(gx) / w * WORLD.size.x, float(gy) / h * WORLD.size.y)
			if _mx_region_at(wp) in ["marsh", "ruins", "reed"]:
				_map_img_rect(img, Rect2i(gx, gy, 6, 6), water)
	# hub pool + shoreline highlight
	var pool := _map_world_frac(pool_pos) * Vector2(w, h)
	_map_img_disc(img, pool, 13.0, water_edge)
	_map_img_disc(img, pool, 10.0, water)
	# roads: hub spokes to towns/shrines + the authored path lines, lighter
	var road := Color(0.92, 0.82, 0.60, 0.52)
	var road_edge := Color(0.45, 0.34, 0.20, 0.55)
	var hub := Vector2(400, 560)
	var segs: Array = [[hub, shrine_valley_pos], [shrine_valley_pos, Vector2(2250, 450)],
		[Vector2(4300, 450), Vector2(6600, 300)], [Vector2(6600, 300), Vector2(9000, 300)],
		[Vector2(4500, -200), Vector2(6200, -3600)], [Vector2(6200, -3600), Vector2(8800, -3800)],
		[Vector2(4300, 1600), Vector2(6400, 3600)], [Vector2(6400, 3600), Vector2(9000, 4200)],
		[Vector2(1200, -2500), Vector2(-600, -3800)], [Vector2(-600, -3800), Vector2(3800, -4400)],
		[Vector2(-300, 2500), Vector2(200, 3800)], [Vector2(200, 3800), Vector2(3600, 4600)],
		[Vector2(-1300, -2000), Vector2(-6000, -3800)], [Vector2(-6000, -3800), Vector2(-8000, -4400)],
		[Vector2(-1400, 2400), Vector2(-6000, 3800)], [Vector2(-6000, 3800), Vector2(-8000, 4400)],
		[Vector2(-3200, 0), Vector2(-8000, 0)], [hub, Vector2(-1200, -900)], [hub, Vector2(-900, 1600)]]
	for s in segs:
		var a := _map_world_frac(s[0]) * Vector2(w, h)
		var b := _map_world_frac(s[1]) * Vector2(w, h)
		_map_img_line(img, a, b, 4.5, road_edge)
		_map_img_line(img, a, b, 2.0, road)
	# building silhouettes: dark blocks at hub + every town (stalls/forge)
	var bld := Color(0.10, 0.09, 0.08, 0.72)
	var roof := Color(0.30, 0.20, 0.12, 0.9)
	var clusters: Array = [hub, Vector2(400, 780), anvil_pos]
	for tid in FR_TOWNS:
		clusters.append(FR_TOWNS[tid]["pos"])
	for c in clusters:
		var cp := _map_world_frac(c) * Vector2(w, h)
		for k in range(7):
			var off := Vector2(float((k * 37) % 25) - 12.0, float((k * 53) % 17) - 8.0)
			_map_img_rect(img, Rect2i(int(cp.x + off.x), int(cp.y + off.y), 9, 7), bld)
			_map_img_rect(img, Rect2i(int(cp.x + off.x), int(cp.y + off.y), 9, 2), roof)
	return ImageTexture.create_from_image(img)


func _map_marker(layer: CanvasLayer, color: Color, radius: float, diamond := true) -> Polygon2D:
	var p := Polygon2D.new()
	var pts := PackedVector2Array()
	if diamond:
		pts = PackedVector2Array([Vector2(0, -radius), Vector2(radius, 0), Vector2(0, radius), Vector2(-radius, 0)])
	else:
		for k in range(12):
			var ang := TAU * float(k) / 12.0
			pts.append(Vector2(cos(ang), sin(ang)) * radius)
	p.polygon = pts
	p.color = color
	layer.add_child(p)
	return p


func _map_landmarks() -> Array:
	# [world pos, color, kind] — forge/anvil, stalls, hub NPCs, bank/board
	return [
		[anvil_pos, Color("#FF8C42"), "forge"], [flame_pos, Color("#FFB347"), "forge"],
		[shuaa_pos, Color("#2EC4B6"), "stall"], [Vector2(400, 780), Color("#2EC4B6"), "stall"],
		[npc_pos, Color("#FFFFFF"), "npc"], [qatir_pos, Color("#FFD166"), "npc"],
		[barbour_pos, Color("#8FE388"), "npc"], [bank_pos, Color("#C39BD3"), "bank"],
		[board_pos, Color("#FF5DA2"), "quest"]]


func _map_build_full(layer: CanvasLayer) -> void:
	map_full = Control.new()
	map_full.position = Vector2.ZERO; map_full.size = Vector2(1600, 900)
	map_full.visible = false
	layer.add_child(map_full)
	var dim := ColorRect.new()
	dim.size = Vector2(1600, 900); dim.color = Color(0.01, 0.01, 0.03, 0.78)
	map_full.add_child(dim)
	var panel := Panel.new()
	panel.position = Vector2(70, 50); panel.size = Vector2(1460, 800)
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.08, 0.07, 0.06, 0.98)
	psb.border_color = Color("#B08D57"); psb.set_border_width_all(3)
	psb.set_corner_radius_all(18)
	psb.shadow_color = Color(0, 0, 0, 0.7); psb.shadow_size = 14
	panel.add_theme_stylebox_override("panel", psb)
	map_full.add_child(panel)
	var header := Panel.new()
	header.position = Vector2(73, 53); header.size = Vector2(1454, 54)
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.16, 0.11, 0.06, 0.98)
	hsb.corner_radius_top_left = 15; hsb.corner_radius_top_right = 15
	hsb.corner_radius_bottom_left = 4; hsb.corner_radius_bottom_right = 4
	header.add_theme_stylebox_override("panel", hsb)
	map_full.add_child(header)
	var title := Label.new()
	title.text = "خريطة العالم — ما وراء الحِجاب"
	title.position = Vector2(70, 60); title.size = Vector2(1460, 42)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.layout_direction = Control.LAYOUT_DIRECTION_LTR
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("#F2D8A0"))
	map_full.add_child(title)
	# region cells (finer sampling) + silhouette detail, world aspect kept
	var palette := {"hub": Color("#8A7B5C"), "valley": Color("#9C5A34"), "forest": Color("#33513A"),
		"marsh": Color("#3D6157"), "desert": Color("#B99B6B"), "heights": Color("#8E9AA2"),
		"ruins": Color("#3A5E73"), "throne": Color("#55436E"), "waste": Color("#6E6A63"),
		"nebula": Color("#2A4234"), "salt": Color("#CBBD9C"), "reed": Color("#38665C")}
	for cx in range(36):
		for cy in range(24):
			var wp := WORLD.position + Vector2((float(cx) + 0.5) / 36.0 * WORLD.size.x,
				(float(cy) + 0.5) / 24.0 * WORLD.size.y)
			var cell := ColorRect.new()
			cell.position = MAP_FULL_INNER.position + Vector2(float(cx) * MAP_FULL_INNER.size.x / 36.0,
				float(cy) * MAP_FULL_INNER.size.y / 24.0)
			cell.size = Vector2(MAP_FULL_INNER.size.x / 36.0 + 1.0, MAP_FULL_INNER.size.y / 24.0 + 1.0)
			cell.color = palette.get(_mx_region_at(wp), Color("#8A7B5C"))
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			map_full.add_child(cell)
	var detail := TextureRect.new()
	detail.texture = map_detail_tex
	detail.position = MAP_FULL_INNER.position; detail.size = MAP_FULL_INNER.size
	detail.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	detail.stretch_mode = TextureRect.STRETCH_SCALE
	detail.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_full.add_child(detail)
	# W03 fog overlay: dark ash over unrevealed cells (above detail, below markers)
	map_fog_cells.clear()
	for cy in range(24):
		for cx in range(36):
			var fog := ColorRect.new()
			fog.position = MAP_FULL_INNER.position + Vector2(float(cx) * MAP_FULL_INNER.size.x / 36.0, float(cy) * MAP_FULL_INNER.size.y / 24.0)
			fog.size = Vector2(MAP_FULL_INNER.size.x / 36.0 + 1.0, MAP_FULL_INNER.size.y / 24.0 + 1.0)
			fog.color = Color("#141210")
			fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
			map_full.add_child(fog)
			map_fog_cells.append(fog)
	var frame := Panel.new()
	frame.position = MAP_FULL_INNER.position - Vector2(4, 4)
	frame.size = MAP_FULL_INNER.size + Vector2(8, 8)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0, 0, 0, 0)
	fsb.border_color = Color(0.95, 0.71, 0.27, 0.6); fsb.set_border_width_all(2)
	fsb.set_corner_radius_all(10)
	frame.add_theme_stylebox_override("panel", fsb)
	map_full.add_child(frame)
	# shrines, landmarks, town names
	for id in _mx_all_shrines():
		var dot := Polygon2D.new()
		dot.polygon = PackedVector2Array([Vector2(0, -6), Vector2(6, 0), Vector2(0, 6), Vector2(-6, 0)])
		dot.color = Color("#F2B544") if (id == "hub" or id in progression.lit_shrines) else Color(0.85, 0.80, 0.68, 0.55)
		dot.position = MAP_FULL_INNER.position + _map_world_frac(_mx_all_shrines()[id]["pos"]) * MAP_FULL_INNER.size
		map_full.add_child(dot)
		map_poi_nodes.append({"node": dot, "pos": _mx_all_shrines()[id]["pos"], "kind": "shrine", "id": id})
	for lm in _map_landmarks():
		var node := Polygon2D.new()
		var r := 7.0
		node.polygon = PackedVector2Array([Vector2(0, -r), Vector2(r, 0), Vector2(0, r), Vector2(-r, 0)]) if lm[2] in ["forge", "quest", "bank"] else PackedVector2Array([Vector2(-r, -r), Vector2(r, -r), Vector2(r, r), Vector2(-r, r)])
		node.color = lm[1]
		node.position = MAP_FULL_INNER.position + _map_world_frac(lm[0]) * MAP_FULL_INNER.size
		map_full.add_child(node)
		map_poi_nodes.append({"node": node, "pos": lm[0], "kind": "landmark", "id": lm[2]})
	for tid in FR_TOWNS:
		var lab := Label.new()
		lab.text = String(FR_TOWNS[tid]["name_ar"])
		lab.size = Vector2(240, 28)
		lab.position = MAP_FULL_INNER.position + _map_world_frac(FR_TOWNS[tid]["pos"]) * MAP_FULL_INNER.size - Vector2(120, 34)
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lab.layout_direction = Control.LAYOUT_DIRECTION_LTR
		lab.add_theme_font_size_override("font_size", 19)
		lab.add_theme_color_override("font_color", Color("#F2D8A0"))
		lab.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		lab.add_theme_constant_override("outline_size", 5)
		lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_full.add_child(lab)
		map_poi_nodes.append({"node": lab, "pos": FR_TOWNS[tid]["pos"], "kind": "town", "id": tid})
	map_full_quest = Polygon2D.new()
	map_full_quest.polygon = PackedVector2Array([Vector2(0, -11), Vector2(11, 0), Vector2(0, 11), Vector2(-11, 0)])
	map_full_quest.color = Color("#FF5DA2")
	map_full.add_child(map_full_quest)
	map_full_arrow = Polygon2D.new()
	map_full_arrow.polygon = PackedVector2Array([Vector2(0, -16), Vector2(11, 12), Vector2(0, 6), Vector2(-11, 12)])
	map_full_arrow.color = Color("#FFD94D")
	map_full.add_child(map_full_arrow)
	# legend (RTL column, right side)
	var legend := [["#FFD94D", "أنت (اتجاه النظر)"], ["#FF8C42", "الحدّاد / السندان"],
		["#2EC4B6", "أكشاك التجار"], ["#FFFFFF", "شخصيات البلدة"], ["#FF5DA2", "هدف / مهمة"],
		["#F2B544", "مقام"], ["#C39BD3", "المصرف"], ["#E86A2C", "وكر مكتشف"], ["#5E8FB0", "ماء / مستنقع"],
		["#EAD19A", "طريق"], ["#F2B544", "سرّ وُجد"], ["#FF5DA2", "علاماتك"]]
	var ly := 150.0
	for row in legend:
		var sw := ColorRect.new()
		sw.position = Vector2(1472, ly + 4); sw.size = Vector2(18, 18)
		sw.color = Color(row[0]); sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_full.add_child(sw)
		var lab := Label.new()
		lab.text = row[1]
		lab.position = Vector2(1252, ly); lab.size = Vector2(212, 28)
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lab.layout_direction = Control.LAYOUT_DIRECTION_LTR
		lab.add_theme_font_size_override("font_size", 20)
		lab.add_theme_color_override("font_color", Color("#EDE3C8"))
		map_full.add_child(lab)
		ly += 42.0
	var close_btn := _style_btn(Button.new(), 22)
	close_btn.text = "إغلاق"
	close_btn.position = Vector2(1280, 756); close_btn.size = Vector2(210, 60)
	close_btn.pressed.connect(func() -> void: _map_close_full())
	map_full.add_child(close_btn)
	var hint := Label.new()
	hint.text = "اضغط الخريطة لوضع علامة (٥ كحدّ أقصى) — اضغط العلامة لحذفها"
	hint.position = Vector2(110, 806); hint.size = Vector2(1120, 30)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.layout_direction = Control.LAYOUT_DIRECTION_LTR
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color("#B9C4CC"))
	map_full.add_child(hint)
	# W03 tap-to-pin over map inner only (legend/close outside inner, stay tappable)
	var tap := Button.new()
	tap.position = MAP_FULL_INNER.position; tap.size = MAP_FULL_INNER.size
	tap.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "focus"]:
		tap.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	tap.gui_input.connect(_w03_map_gui_input)
	map_full.add_child(tap)


func _map_close_full() -> void:
	play_sfx("map_close")
	map_full_open = false
	if map_full:
		map_full.visible = false


# ================= W03 map fog / secrets / pins =================
func _w03_cell_idx(pos: Vector2) -> int:
	var f := _map_world_frac(pos)
	var cx := clampi(int(f.x * 36.0), 0, 35)
	var cy := clampi(int(f.y * 24.0), 0, 23)
	return cy * 36 + cx

func _w03_cell_center(idx: int) -> Vector2:
	var cx := idx % 36
	var cy := idx / 36
	return WORLD.position + Vector2((float(cx) + 0.5) / 36.0 * WORLD.size.x, (float(cy) + 0.5) / 24.0 * WORLD.size.y)

func _w03_revealed_at(pos: Vector2) -> bool:
	return _w03_cell_idx(pos) in progression.map_revealed

func _w03_reveal_around(pos: Vector2, radius := 700.0) -> int:
	var added := 0
	var c := _w03_cell_idx(pos)
	for cy in range(maxi(0, c / 36 - 2), mini(24, c / 36 + 3)):
		for cx in range(maxi(0, c % 36 - 2), mini(36, c % 36 + 3)):
			var idx := cy * 36 + cx
			if not (idx in progression.map_revealed) and _w03_cell_center(idx).distance_to(pos) <= radius + 260.0:
				progression.map_revealed.append(idx)
				added += 1
	return added

func _w03_seed_old_save() -> void:
	if not progression.w03_needs_seed:
		return
	progression.w03_needs_seed = false
	for idx in range(36 * 24):
		if _mx_region_at(_w03_cell_center(idx)) in progression.visited_regions and not (idx in progression.map_revealed):
			progression.map_revealed.append(idx)
	for id in progression.lit_shrines:
		if _mx_all_shrines().has(id):
			_w03_reveal_around(_mx_all_shrines()[id]["pos"], 900.0)

func _w03_tick(delta: float) -> void:
	if not game_started:
		return
	w03_reveal_timer -= delta
	if w03_reveal_timer > 0.0:
		return
	w03_reveal_timer = 0.5
	_w03_seed_old_save()
	var _added := _w03_reveal_around(progression.player_pos)
	if _added >= 3: play_sfx("discovery")
	if _added > 0 and map_full_open:
		_w03_refresh_map()

func _w03_secret_marks() -> Array:
	var out: Array = []
	for id in progression.mx_secret_loot:
		if MX_SECRETS.has(id):
			out.append(MX_SECRETS[id]["pos"])
	for id in progression.mx2_secret_loot:
		if FR_SECRETS.has(id):
			out.append(FR_SECRETS[id]["pos"])
	return out

func _w03_place_pin(world_pos: Vector2) -> void:
	# tap near an existing pin removes it; else place (max 5, FIFO)
	for i in range(progression.map_pins.size()):
		var p: Array = progression.map_pins[i]
		if Vector2(float(p[0]), float(p[1])).distance_to(world_pos) <= 420.0:
			progression.map_pins.remove_at(i)
			play_sfx("map_unpin")
			_w03_refresh_map()
			return
	progression.map_pins.append([world_pos.x, world_pos.y, w03_pin_color])
	play_sfx("map_pin")
	w03_pin_color = (w03_pin_color + 1) % 3
	while progression.map_pins.size() > 5:
		progression.map_pins.pop_front()
	_w03_refresh_map()

func _w03_map_gui_input(event: InputEvent) -> void:
	var pressed := false
	var local := Vector2.ZERO
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = true
		local = event.position
	elif event is InputEventScreenTouch and event.pressed:
		pressed = true
		local = event.position
	if not pressed:
		return
	var frac := local / MAP_FULL_INNER.size
	_w03_place_pin(WORLD.position + frac * WORLD.size)

func _w03_refresh_map() -> void:
	_w03_seed_old_save()
	_w03_reveal_around(progression.player_pos)
	for idx in range(map_fog_cells.size()):
		(map_fog_cells[idx] as ColorRect).visible = not (idx in progression.map_revealed)
	for poi in map_poi_nodes:
		var node := poi["node"] as CanvasItem
		if not is_instance_valid(node):
			continue
		if poi["kind"] == "shrine":
			(node as Polygon2D).color = Color("#F2B544") if (poi["id"] == "hub" or poi["id"] in progression.lit_shrines) else Color(0.85, 0.80, 0.68, 0.55)
		if poi["kind"] == "shrine" and (poi["id"] == "hub" or poi["id"] in progression.lit_shrines):
			node.visible = true # lit shrines always findable (travel)
		else:
			node.visible = _w03_revealed_at(poi["pos"])
	for n in map_dyn_nodes:
		if is_instance_valid(n):
			(n as Node).queue_free()
	map_dyn_nodes.clear()
	if map_full:
		for pos in _w03_secret_marks():
			var star := Polygon2D.new()
			var pts := PackedVector2Array()
			for k in range(8):
				var r := 10.0 if k % 2 == 0 else 4.0
				pts.append(Vector2(cos(TAU * k / 8.0), sin(TAU * k / 8.0)) * r)
			star.polygon = pts
			star.color = Color("#F2B544")
			star.position = MAP_FULL_INNER.position + _map_world_frac(pos) * MAP_FULL_INNER.size
			map_full.add_child(star)
			map_dyn_nodes.append(star)
		for p in progression.map_pins:
			var pin := Polygon2D.new()
			pin.polygon = PackedVector2Array([Vector2(0, 12), Vector2(8, -4), Vector2(0, -12), Vector2(-8, -4)])
			pin.color = W03_PIN_COLORS[clampi(int(p[2]), 0, 2)]
			pin.position = MAP_FULL_INNER.position + _map_world_frac(Vector2(float(p[0]), float(p[1]))) * MAP_FULL_INNER.size
			map_full.add_child(pin)
			map_dyn_nodes.append(pin)
		# quest + arrow stay above fog/pins, always visible
		if map_full_quest:
			map_full.move_child(map_full_quest, -1)
			map_full_quest.visible = true
		if map_full_arrow:
			map_full.move_child(map_full_arrow, -1)
			map_full_arrow.visible = true


func _qp_tick() -> void:
	if qp_done:
		return
	qp_done = true
	y_sort_enabled = true
	for pr in prop_sprites:
		if (pr["pos"] as Vector2) != qatir_pos:
			continue
		var spr := pr["spr"] as Sprite2D
		if not is_instance_valid(spr):
			return
		for child in get_children(): # drop generic UI shadow at Qatir, ours replaces it
			if child is Polygon2D and (child as Polygon2D).position == qatir_pos + Vector2(0, 6):
				(child as Polygon2D).visible = false
		qp_wrapper = Node2D.new()
		qp_wrapper.name = "QatirTopDown"
		qp_wrapper.position = qatir_pos # origin at bottom of feet
		qp_wrapper.y_sort_enabled = true
		qp_wrapper.z_index = _depth_z(qatir_pos.y)
		add_child(qp_wrapper)
		qp_shadow = Polygon2D.new()
		var pts := PackedVector2Array()
		for k in range(24):
			var ang := TAU * float(k) / 24.0
			pts.append(Vector2(cos(ang) * 30.0, sin(ang) * 9.0))
		qp_shadow.polygon = pts
		qp_shadow.color = Color(0, 0, 0, 1.0)
		qp_shadow.modulate = Color(0, 0, 0, 0.35) # effective alpha 0.35
		qp_shadow.position = Vector2(0, 2)
		qp_shadow.z_index = -1 # relative: under feet, above ground layer
		qp_wrapper.add_child(qp_shadow)
		spr.reparent(qp_wrapper)
		spr.texture = _tex("res://assets/sprites/btv_npc_qatir_idle_v05.png")
		spr.centered = false
		spr.scale = Vector2(0.5, 0.5) # 128x160 -> 64x80, hero/NPC footprint
		spr.position = Vector2(-32, -80) # feet grounded on wrapper origin
		spr.z_index = 0
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		qp_sprite = spr
		return


func _pol2_fixes(layer: CanvasLayer) -> void:
	# --- 1. status panel: VBox separation 6, stats above resource row ---
	pol2_status_vbox = VBoxContainer.new()
	pol2_status_vbox.position = Vector2(1014, 60)
	pol2_status_vbox.size = Vector2(446, 74)
	pol2_status_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pol2_status_vbox.add_theme_constant_override("separation", 2)
	layer.add_child(pol2_status_vbox)
	hud_inv.reparent(pol2_status_vbox)
	hud_inv.custom_minimum_size = Vector2(446, 42)
	hud_inv.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	hud_inv.add_theme_font_size_override("font_size", 16)
	hud_inv.add_theme_constant_override("line_spacing", -4)
	pol2_resource_row = HBoxContainer.new()
	pol2_resource_row.layout_direction = Control.LAYOUT_DIRECTION_RTL
	pol2_resource_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pol2_resource_row.custom_minimum_size = Vector2(446, 22)
	pol2_resource_row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	pol2_resource_row.add_theme_constant_override("separation", 12)
	pol2_status_vbox.add_child(pol2_resource_row)
	for i in range(ctl_icon_row.size()):
		var item := HBoxContainer.new()
		item.layout_direction = Control.LAYOUT_DIRECTION_RTL
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.add_theme_constant_override("separation", 4)
		pol2_resource_row.add_child(item)
		var tr := ctl_icon_row[i][0] as TextureRect
		var cl := ctl_icon_row[i][1] as Label
		tr.reparent(item)
		tr.custom_minimum_size = Vector2(22, 22)
		tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cl.reparent(item)
		cl.custom_minimum_size = Vector2(36, 22)
		cl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cl.add_theme_font_size_override("font_size", 16)
	# --- 2. hotbar كتاب: count in a small corner badge, label breathes ---
	if hotbar_buttons.size() > 2:
		var hb := hotbar_buttons[2] as Button
		pol2_tome_badge = Panel.new()
		pol2_tome_badge.position = Vector2(3, 3)
		pol2_tome_badge.size = Vector2(36, 18)
		pol2_tome_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pol2_tome_badge.add_theme_stylebox_override("panel", _ctl_style(9, Color(0.05, 0.06, 0.09, 0.88), Color("#F2B544"), 1))
		hb.add_child(pol2_tome_badge)
		pol2_tome_badge_label = Label.new()
		pol2_tome_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pol2_tome_badge_label.layout_direction = Control.LAYOUT_DIRECTION_LTR
		pol2_tome_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pol2_tome_badge_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pol2_tome_badge_label.add_theme_font_size_override("font_size", 12)
		pol2_tome_badge_label.add_theme_color_override("font_color", Color("#F2D8A0"))
		pol2_tome_badge_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		pol2_tome_badge.add_child(pol2_tome_badge_label)
		hb.set_meta("pol2_badge", pol2_tome_badge_label)
		_st_refresh_hotbar()
	# --- 3. delete the top-center compass/radar circle ---
	# It was the hub flame cracked-circle ground decal (grey/blue, opaque
	# square) peeking at the top edge; upgraded الخريطة minimap navigates.
	var radar_pos := flame_pos - Vector2(64, 32)
	for key in mx_tiles_by_chunk:
		var specs: Array = mx_tiles_by_chunk[key]
		for i in range(specs.size() - 1, -1, -1):
			var spec: Dictionary = specs[i]
			if "cracked_circle" in String(spec["path"]) and (spec["pos"] as Vector2).distance_to(radar_pos) < 2.0:
				for node_key in ["spr", "template"]:
					var node = spec.get(node_key)
					if node != null and is_instance_valid(node):
						(node as Node).queue_free()
				specs.remove_at(i)
				pol2_radar_removed += 1
	# --- 4. brighten أدوات drawer icons + labels (readable expanded) ---
	if ui_drawer_panel:
		ui_drawer_panel.add_theme_stylebox_override("panel", _ctl_style(16, Color(0.10, 0.11, 0.15, 0.90), Color("#F2B544"), 2))
	if ui_drawer_toggle:
		ui_drawer_toggle.modulate = Color(1.2, 1.2, 1.2, 1.0)
		ui_drawer_toggle.add_theme_color_override("font_color", Color("#FFF3D6"))
	for id in UI_DRAWER_IDS:
		if not touch_buttons.has(id):
			continue
		var db := touch_buttons[id] as Button
		db.modulate = Color(1.35, 1.35, 1.35, 1.0)
		db.add_theme_stylebox_override("normal", _ctl_style(36, Color(0.18, 0.17, 0.20, 0.96), Color("#F2B544"), 3))
		db.add_theme_stylebox_override("hover", _ctl_style(36, Color(0.26, 0.22, 0.16, 0.97), Color("#FFE9B0"), 3))
		db.add_theme_stylebox_override("pressed", _ctl_style(36, Color(0.48, 0.28, 0.12, 0.97), Color("#FFE9B0"), 3))
		if db.has_meta("ctl_icon"):
			(db.get_meta("ctl_icon") as TextureRect).modulate = Color(1.6, 1.6, 1.6, 1.0)
		if db.has_meta("ctl_label"):
			var dl := db.get_meta("ctl_label") as Label
			dl.add_theme_font_size_override("font_size", 17)
			dl.add_theme_color_override("font_color", Color("#FFF8E6"))
			dl.modulate = Color(1.25, 1.25, 1.25, 1.0)


func _vfq_fixes(layer: CanvasLayer) -> void:
	# large circular ornate action cluster, bottom-right (VF lesson)
	if touch_buttons.has("attack"):
		_ui_resize_ornate(touch_buttons["attack"], Vector2(1448, 752), Vector2(176, 176))
		_ui_resize_ornate(touch_buttons["dodge"], Vector2(1288, 772), Vector2(132, 132))
		_ui_resize_ornate(touch_buttons["heavy"], Vector2(1462, 580), Vector2(124, 124))
		_ui_resize_ornate(touch_buttons["interact"], Vector2(1300, 632), Vector2(112, 112))
		for id in ["attack", "dodge", "heavy", "interact"]:
			_ui_enlarge_hitbox(touch_buttons[id])
	# minimal top HUD: slimmer, more transparent status card
	if ctl_hud_backing:
		ctl_hud_backing.modulate.a = 0.82
	for id in touch_buttons:
		var b2 := touch_buttons[id] as Button
		fr_touch_base[id] = {"pos": b2.position, "size": b2.size}
	_fr_apply_touch_layout()


func _mo_btn(b: Button, center: Vector2, sz: Vector2, accent := Color("#C47F42")) -> void:
	# one gold-black button language: thin border, no heavy gilt rings
	_ui_resize_ornate(b, center, sz)
	var r := int(minf(sz.x, sz.y) * 0.5)
	b.add_theme_stylebox_override("normal", _ctl_style(r, Color(0.06, 0.07, 0.10, 0.74), accent, 2))
	b.add_theme_stylebox_override("hover", _ctl_style(r, Color(0.14, 0.11, 0.08, 0.86), Color("#F2B544"), 2))
	b.add_theme_stylebox_override("pressed", _ctl_style(r, Color(0.48, 0.26, 0.11, 0.95), Color("#FFE9B0"), 3))
	b.add_theme_stylebox_override("focus", _ctl_style(r, Color(0.06, 0.07, 0.10, 0.74), accent, 2))
	for ch in b.get_children():
		if ch is Panel: # decorative rings -> single hairline, quieter
			var ring := ch as Panel
			ring.modulate.a = 0.35
	if b.has_meta("ctl_label"):
		var lb := b.get_meta("ctl_label") as Label
		lb.add_theme_font_size_override("font_size", 16 if sz.x >= 120.0 else (14 if sz.x >= 88.0 else 13))
		lb.offset_top = -26.0; lb.offset_bottom = -4.0
	if b.has_meta("ctl_icon"):
		var ic := b.get_meta("ctl_icon") as TextureRect
		var isz := minf(sz.x, sz.y) * 0.42
		ic.offset_left = -isz * 0.5; ic.offset_right = isz * 0.5
		ic.offset_top = -isz * 0.66; ic.offset_bottom = isz * 0.34


func _mo_hitbox(b: Button, grow := 1.12) -> void:
	# comfortable touch target, modest growth so buttons never overlap
	var center := b.position + b.size * 0.5
	var visible := b.size
	var grown := visible * grow
	var inset := (grown - visible) * 0.5
	b.position = center - grown * 0.5
	b.size = grown
	b.custom_minimum_size = grown
	b.set_meta("ui_visible_size", visible)
	for ch in b.get_children():
		if ch is Panel:
			var ring := ch as Panel
			ring.offset_left += inset.x; ring.offset_top += inset.y
			ring.offset_right -= inset.x; ring.offset_bottom -= inset.y
		elif ch is Label:
			var lb := ch as Label
			lb.offset_left += inset.x; lb.offset_right -= inset.x
			lb.offset_bottom -= inset.y; lb.offset_top -= inset.y


func _mo_fixes(layer: CanvasLayer) -> void:
	# --- compact joystick: clean, smaller footprint, same input/dead zone ---
	stick_base = Vector2(112, 764)
	if ctl_stick_base_rect:
		ctl_stick_base_rect.position = stick_base - Vector2(68, 68)
		ctl_stick_base_rect.size = Vector2(136, 136)
		for ch in ctl_stick_base_rect.get_children():
			if ch is Panel:
				(ch as Panel).modulate.a = 0.4 # thin ring, no heavy border
	if stick_knob_poly:
		stick_knob_poly.size = Vector2(60, 60)
		stick_knob_poly.position = stick_base - Vector2(30, 30)
	# --- combat hierarchy: attack dominant, dodge/interact/heavy clear ---
	_mo_btn(touch_buttons["attack"], Vector2(1452, 756), Vector2(132, 132), Color("#E07B39"))
	_mo_btn(touch_buttons["dodge"], Vector2(1318, 780), Vector2(104, 104), Color("#6FC7E8"))
	_mo_btn(touch_buttons["heavy"], Vector2(1452, 612), Vector2(104, 104), Color("#F2B544"))
	_mo_btn(touch_buttons["interact"], Vector2(1324, 656), Vector2(92, 92), Color("#9FE8C8"))
	for id in UI_COMBAT_IDS:
		_mo_hitbox(touch_buttons[id])
	# swap: small, beside weapon info in status card
	_mo_btn(touch_buttons["swap"], Vector2(1074, 46), Vector2(52, 52), Color("#B9C4CC")) # audit: >=48 touch target
	# pause/save: compact top-left pair
	_mo_btn(touch_buttons["pause"], Vector2(48, 48), Vector2(56, 56))
	_mo_btn(touch_buttons["save"], Vector2(112, 48), Vector2(56, 56))
	# --- compact left navigation: minimap 176 wide (constants), pills, drawer ---
	if inv_btn_ref:
		_mo_btn(inv_btn_ref, Vector2(58, 298), Vector2(80, 60))
	if skills_btn_ref:
		_mo_btn(skills_btn_ref, Vector2(146, 298), Vector2(80, 60))
	if ui_drawer_toggle:
		ui_drawer_toggle.position = Vector2(16, 330); ui_drawer_toggle.size = Vector2(96, 48) # audit: >=48
		ui_drawer_toggle.add_theme_font_size_override("font_size", 16)
	if ui_drawer_panel:
		ui_drawer_panel.position = Vector2(16, 384); ui_drawer_panel.size = Vector2(176, 80)
	var drawer_centers := {"mount": Vector2(48, 424), "pet": Vector2(104, 424), "tome": Vector2(160, 424)} # audit: no overlap
	for id in UI_DRAWER_IDS:
		if touch_buttons.has(id):
			_mo_btn(touch_buttons[id], drawer_centers[id], Vector2(54, 54), Color("#F2B544"))
			(touch_buttons[id] as Button).modulate = Color(1.35, 1.35, 1.35, 1.0)
			if (touch_buttons[id] as Button).has_meta("ctl_icon"):
				((touch_buttons[id] as Button).get_meta("ctl_icon") as TextureRect).modulate = Color(1.6, 1.6, 1.6, 1.0)
			if (touch_buttons[id] as Button).has_meta("ctl_label"):
				((touch_buttons[id] as Button).get_meta("ctl_label") as Label).add_theme_color_override("font_color", Color("#FFF8E6"))
	# --- slim status/equipment card top-right, clear hierarchy ---
	if ctl_hud_backing:
		ctl_hud_backing.position = Vector2(1046, 12); ctl_hud_backing.size = Vector2(542, 134)
		ctl_hud_backing.add_theme_stylebox_override("panel", _ctl_style(14, Color(0.05, 0.06, 0.09, 0.75), Color(0.77, 0.50, 0.26, 0.55), 1))
	if ctl_hero_portrait:
		ctl_hero_portrait.position = Vector2(1516, 20); ctl_hero_portrait.size = Vector2(60, 60)
	if ctl_hp_bg:
		ctl_hp_bg.position = Vector2(1130, 24); ctl_hp_bg.size = Vector2(374, 24)
	hud_hp_bar.position = Vector2(1132, 26); hud_hp_bar.size = Vector2(370, 20)
	hud_hp_text.position = Vector2(1130, 22); hud_hp_text.size = Vector2(374, 24)
	hud_hp_text.add_theme_font_size_override("font_size", 19)
	if ctl_meter_bg:
		ctl_meter_bg.position = Vector2(1130, 52); ctl_meter_bg.size = Vector2(374, 13)
	hud_meter_bar.position = Vector2(1132, 54); hud_meter_bar.size.y = 9
	hud_meter_text.position = Vector2(1130, 56); hud_meter_text.size = Vector2(374, 15)
	hud_meter_text.add_theme_font_size_override("font_size", 10)
	if hud_weapon_icon:
		hud_weapon_icon.position = Vector2(1060, 76); hud_weapon_icon.size = Vector2(40, 40)
	if pol2_status_vbox:
		pol2_status_vbox.position = Vector2(1130, 72); pol2_status_vbox.size = Vector2(374, 56)
		pol2_status_vbox.add_theme_constant_override("separation", 2)
	if hud_inv:
		hud_inv.custom_minimum_size = Vector2(374, 24)
		hud_inv.add_theme_font_size_override("font_size", 16)
	if pol2_resource_row:
		pol2_resource_row.custom_minimum_size = Vector2(374, 16)
	# --- quick bar: uniform slots, clear of joystick/combat/subtitle ---
	for i in range(hotbar_buttons.size()):
		var hb := hotbar_buttons[i] as Button
		hb.position = Vector2(548 + i * 118, 800); hb.size = Vector2(104, 52)
		hb.add_theme_stylebox_override("normal", _ctl_style(14, Color(0.06, 0.07, 0.10, 0.74), Color(0.77, 0.50, 0.26, 0.8), 2))
		hb.add_theme_stylebox_override("pressed", _ctl_style(14, Color(0.48, 0.26, 0.11, 0.95), Color("#FFE9B0"), 2))
		hb.add_theme_stylebox_override("hover", _ctl_style(14, Color(0.14, 0.11, 0.08, 0.86), Color("#F2B544"), 2))
		if hb.has_meta("ui_label"):
			(hb.get_meta("ui_label") as Label).add_theme_font_size_override("font_size", 15)
	# --- notifications/subtitle: narrower, never covering play area ---
	if ui_subtitle_scrim:
		ui_subtitle_scrim.position = Vector2(520, 736); ui_subtitle_scrim.size = Vector2(560, 42)
	hud_status.position = Vector2(540, 742); hud_status.size = Vector2(520, 32)
	hud_status.add_theme_font_size_override("font_size", 20)
	if prompt_label:
		prompt_label.position = Vector2(560, 696); prompt_label.size = Vector2(480, 32)
		prompt_label.add_theme_font_size_override("font_size", 19)
	if hud_region_bg:
		hud_region_bg.position = Vector2(560, 64); hud_region_bg.size = Vector2(480, 52)
	if hud_region:
		hud_region.position = Vector2(540, 70); hud_region.size = Vector2(520, 42)
		hud_region.add_theme_font_size_override("font_size", 32)
	if popup_label:
		popup_label.position = Vector2(560, 300); popup_label.size = Vector2(480, 36)
	# minimap frame: thin bronze border, quieter cells
	if minimap_bg:
		var fsb := StyleBoxFlat.new()
		fsb.bg_color = Color(0.08, 0.07, 0.06, 0.92)
		fsb.border_color = Color("#B08D57")
		fsb.set_border_width_all(2); fsb.set_corner_radius_all(12)
		fsb.shadow_color = Color(0, 0, 0, 0.5); fsb.shadow_size = 6
		minimap_bg.add_theme_stylebox_override("panel", fsb)
	for cell in minimap_cells:
		(cell as ColorRect).modulate.a = 0.82
	# boss bar: clear of status card; dialogue clear of subtitle/combat
	if ctl_boss_frame:
		ctl_boss_frame.position = Vector2(380, 4); ctl_boss_frame.size = Vector2(640, 84)
	if boss_portrait:
		boss_portrait.position = Vector2(392, 10); boss_portrait.size = Vector2(68, 68)
	if boss_name_label:
		boss_name_label.position = Vector2(472, 8); boss_name_label.size = Vector2(530, 28)
	if boss_bar_bg:
		boss_bar_bg.position = Vector2(472, 42); boss_bar_bg.size = Vector2(530, 22)
	if boss_bar:
		boss_bar.position = Vector2(474, 44); boss_bar.size = Vector2(526, 18)
	if dialogue_box:
		dialogue_box.position = Vector2(360, 596); dialogue_box.size = Vector2(760, 82)
	if dialogue_label:
		dialogue_label.position = Vector2(386, 606); dialogue_label.size = Vector2(620, 64)
	if dialogue_portrait:
		dialogue_portrait.position = Vector2(1024, 600); dialogue_portrait.size = Vector2(74, 74)
	# rebase touch-layout customization on redesigned positions
	for id in touch_buttons:
		var b2 := touch_buttons[id] as Button
		fr_touch_base[id] = {"pos": b2.position, "size": b2.size}
	_fr_apply_touch_layout()
	if touch_buttons.has("potion"):
		(touch_buttons["potion"] as Button).visible = false
	mo_done = true


func _mo_tick() -> void:
	if not mo_world_done:
		mo_world_done = true
		# terrain: second, wider seam crossfade band hub<->valley (existing
		# wash sprite, lower alpha) so no grey strip / dark rectangle edge
		for bx in range(512, 1152, 64):
			var a := 0.30 - absf(float(bx) - 800.0) / 1400.0
			for y in range(-128, 1088, 64):
				var w := Sprite2D.new()
				w.texture = _tex("res://assets/sprites/btv_tile_hub_wash_v05.png")
				w.centered = false
				w.position = Vector2(bx, y)
				w.scale = Vector2(0.25, 0.25)
				w.z_index = -84
				w.modulate = Color(0.97, 0.93, 0.87, clampf(a, 0.06, 0.30))
				w.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				_ui_ground_add(w)
				mo_seam += 1
		# soft existing-wash patches break the tile grid (hub + valley)
		for gx in range(-256, 2560, 256):
			for gy in range(-256, 1152, 256):
				var hh: int = abs((gx * 31) ^ (gy * 57)) % 100
				var wp := Sprite2D.new()
				wp.texture = _tex("res://assets/sprites/btv_tile_hub_wash_v05.png")
				wp.centered = false
				wp.position = Vector2(gx + hh, gy + (hh * 3 % 128))
				wp.scale = Vector2(1.15, 1.15)
				wp.z_index = -83
				wp.modulate = Color(0.96, 0.92, 0.86, 0.16)
				wp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				_ui_ground_add(wp)
				mo_seam += 1
		# integration: quiet clutter/decals, unify filtering, soften shadows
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
					if "decal_ember" in rp or "tile_detail" in rp:
						sp.modulate.a = minf(sp.modulate.a, 0.34)
						mo_clutter_quieted += 1
					elif "btv_prop_veg_flowers" in rp or "btv_prop_veg_grass" in rp:
						sp.modulate.a = minf(sp.modulate.a, 0.80)
						mo_clutter_quieted += 1
					elif "light_pool" in rp:
						sp.modulate.a = minf(sp.modulate.a, 0.20) # gentle falloff, no glow blobs
					elif "veg_rock" in rp or "_node_" in rp or "signpost" in rp:
						sp.modulate = Color(0.74, 0.69, 0.62, sp.modulate.a) # pale stone into palette
					elif "stall" in rp or "crate" in rp or "barrel" in rp or "fence" in rp:
						var hv := 0.92 + float(abs(int(sp.position.x * 7.0 + sp.position.y * 13.0)) % 5) * 0.035
						sp.modulate = Color(hv, hv * 0.98, hv * 0.94, sp.modulate.a) # no identical clones
				elif c is Polygon2D:
					var pg := c as Polygon2D
					if pg.color.r < 0.05 and pg.color.g < 0.05 and pg.color.b < 0.05 and pg.color.a > 0.28:
						pg.color.a = 0.26 # contact shadow: attached, not detached oval
		if ctl_hud_backing: # _vr_tick resets card; master geometry wins
			ctl_hud_backing.position = Vector2(1046, 12); ctl_hud_backing.size = Vector2(542, 134)
		if ctl_hero_portrait:
			ctl_hero_portrait.position = Vector2(1516, 20); ctl_hero_portrait.size = Vector2(60, 60)
		if pol2_status_vbox:
			pol2_status_vbox.position = Vector2(1130, 72); pol2_status_vbox.size = Vector2(374, 56)
		if hud_inv:
			hud_inv.custom_minimum_size = Vector2(374, 24)
		if hud_meter_text:
			hud_meter_text.position = Vector2(1130, 56); hud_meter_text.size = Vector2(374, 15)
		if hud_weapon_icon:
			hud_weapon_icon.position = Vector2(1060, 76); hud_weapon_icon.size = Vector2(40, 40)
		if fr_hero_shadow:
			fr_hero_shadow.color = Color(0, 0, 0, 0.30)
			fr_hero_shadow.scale = Vector2(1.1, 1.1)
	# seal pips + bonus label into compact HUD geometry (once labels exist)
	if idea_pips:
		idea_pips.position = Vector2(1060, 118); idea_pips.size = Vector2(64, 24)
		idea_pips.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		idea_pips.add_theme_font_size_override("font_size", 17)
	if idea_bonus_label:
		idea_bonus_label.position = Vector2(560, 12); idea_bonus_label.size = Vector2(480, 26)
		idea_bonus_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		idea_bonus_label.add_theme_font_size_override("font_size", 16)
	if idea_combo_label:
		idea_combo_label.position = Vector2(1240, 540); idea_combo_label.size = Vector2(160, 36)


func _sf_tick() -> void:
	var now := Time.get_ticks_msec()
	var delta := clampf(float(now - sf_last_msec) / 1000.0, 0.0, 0.05) if sf_last_msec > 0 else 0.016
	sf_last_msec = now
	# subtitle lifetime + bottom-center single owner (dialogue wins)
	if hud_status and is_instance_valid(hud_status):
		if hud_status.text != sf_status_text:
			sf_status_text = hud_status.text; sf_status_t = 0.0
		else:
			sf_status_t += delta
		var dlg_open: bool = dialogue_box and dialogue_box.visible
		if sf_status_t > 5.0 and hud_status.text != "":
			hud_status.text = ""; sf_status_text = ""
		hud_status.visible = hud_status.text != "" and not dlg_open and game_started
		if ui_subtitle_scrim: ui_subtitle_scrim.visible = hud_status.visible
		if prompt_label and dlg_open: prompt_label.visible = false
		elif prompt_label: prompt_label.visible = prompt_label.text != ""
	# speaker portrait follows dialogue prefix; narration hides portrait
	if dialogue_box and dialogue_box.visible and dialogue_label and dialogue_portrait:
		var line := dialogue_label.text
		var speakers := {"رَاسِف": "rasif", "قَطِير": "qatir", "بَرْبُور": "barbur", "شُعَاع": "shuaa", "سَلامة": "salama", "حَجَر": "hajar"}
		var found := ""
		for k in speakers:
			if line.begins_with(k): found = String(speakers[k])
		if found != "":
			dialogue_portrait.texture = _tex("res://assets/ui/portrait_%s_framed_v04.png" % found)
			dialogue_portrait.visible = true
		elif ":" in line or "：" in line:
			var bp := _boss_portrait_path(line.split(":")[0])
			if bp != "" and ResourceLoader.exists(bp):
				dialogue_portrait.texture = _tex(bp); dialogue_portrait.visible = true
	# bar fills never overflow frames; hero HP/meter ease to their targets
	# (anim8 smoothed bars; text readouts stay instant in _update_hud).
	if boss_bar and boss_bar_bg and boss_bar.visible:
		boss_bar.size.x = minf(boss_bar.size.x, boss_bar_bg.size.x - 4.0)
	_ui_bar_tick(hud_hp_bar, delta)
	_ui_bar_tick(hud_meter_bar, delta)
	# NPC idle cycle (existing idle_2/idle_3 frames), direction-preserving:
	# a directional idle only cycles to a same-direction idle_2/3 when that
	# art exists, never back to the plain idle that loses facing. Per-NPC
	# phase offset so the town does not breathe in lockstep.
	# R05: frames change only on the 900ms phase; skip string/path/exists
	# work for every town NPC on all other frames.
	var phase := int(now / 900) % 3
	for key in (fr_town_npc_sprites if phase != sf_npc_phase else {}):
		var entry: Dictionary = fr_town_npc_sprites[key]
		var spr_v: Variant = entry.get("spr")
		if spr_v and is_instance_valid(spr_v):
			var spr := spr_v as Sprite2D
			if spr.texture:
				var npc_phase := (phase + absi(hash(String(key))) % 3) % 3
				var path := spr.texture.resource_path
				var file := path.get_file()
				var base := ""
				var dir_suffix := ""
				for dir_name in DIR8_NAMES:
					for stem in ["_idle_%s_v04.png", "_idle_2_%s_v04.png", "_idle_3_%s_v04.png"]:
						if file.ends_with(stem % String(dir_name)):
							base = file.substr(0, file.length() - (stem % String(dir_name)).length())
							dir_suffix = "_" + String(dir_name)
							break
					if base != "":
						break
				if base == "":
					base = file.replace("_idle_v04.png", "").replace("_idle_2_v04.png", "").replace("_idle_3_v04.png", "")
				var suffix := "_idle%s_v04.png" % dir_suffix if npc_phase == 0 else "_idle_%d%s_v04.png" % [npc_phase + 1, dir_suffix]
				var np := "res://assets/sprites/" + base + suffix
				if path != np and _res_exists(np): spr.texture = _tex(np)
	sf_npc_phase = phase
	# pet/mount move frames + grounding shadows. anim8: frames and flip
	# follow each companion's own velocity/distance (tracked in
	# _p2_physics), so keyboard/gamepad, catch-up and mount speed all read
	# correctly; attack frames still win for the pet.
	if p2_pet_spr and is_instance_valid(p2_pet_spr) and p2_pet_spr.visible and progression.active_pet != "" and P2_PETS.has(progression.active_pet):
		var pet_vel: Vector2 = p2_pet_spr.get_meta("pet_vel", Vector2.ZERO)
		if absf(pet_vel.x) > 14.0:
			p2_pet_spr.flip_h = pet_vel.x < 0.0
		var pet_moving := pet_vel.length() > 24.0
		var pet_frame := "move_2" if int(float(p2_pet_spr.get_meta("pet_dist", 0.0)) / 22.0) % 2 == 0 else "move_1"
		var pf := "attack" if p2_pet_bite_cd > 1.7 else ("attack_2" if p2_pet_bite_cd > 1.45 else (pet_frame if pet_moving else "idle"))
		var pf_key := progression.active_pet + ":" + pf
		if pf_key != sf_pet_frame: # R05
			sf_pet_frame = pf_key
			var pp := "res://assets/sprites/%s.png" % String(P2_PETS[progression.active_pet]["file"]).replace("_idle_v02", "_" + pf + "_v04").replace("_idle_v04", "_" + pf + "_v04")
			if _res_exists(pp): p2_pet_spr.texture = _tex(pp)
		_vfq_shadow("sf_pet", p2_pet_spr.position + Vector2(32, 64), 20.0, p2_pet_spr.z_index - 1)
	if p2_mount_spr and is_instance_valid(p2_mount_spr) and p2_mount_spr.visible and progression.active_mount != "" and P2_MOUNTS.has(progression.active_mount):
		var mount_vel: Vector2 = p2_mount_spr.get_meta("mount_vel", Vector2.ZERO)
		if absf(mount_vel.x) > 14.0:
			p2_mount_spr.flip_h = mount_vel.x < 0.0
		var mount_frame := "idle"
		if mount_vel.length() > 24.0:
			mount_frame = "move_2" if int(float(p2_mount_spr.get_meta("mount_dist", 0.0)) / 30.0) % 2 == 0 else "move_1"
		var mount_key := progression.active_mount + ":" + mount_frame
		if mount_key != String(p2_mount_spr.get_meta("mount_frame_key", "")):
			p2_mount_spr.set_meta("mount_frame_key", mount_key)
			var mp := "res://assets/sprites/%s.png" % String(P2_MOUNTS[progression.active_mount]["file"]).replace("_idle_v02", "_" + mount_frame + "_v04").replace("_idle_v04", "_" + mount_frame + "_v04")
			if _res_exists(mp): p2_mount_spr.texture = _tex(mp)
		_vfq_shadow("sf_mount", progression.player_pos + Vector2(0, 6), 42.0, p2_mount_spr.z_index - 1)


func _name_is_arabic_letter(cp: int) -> bool:
	# Arabic letters only: 0621-064A (excl. tatweel 0640), 066E-06D3,
	# 06FA-06FC, 06FF. Digits (0660-0669, 06F0-06F9), punctuation
	# (060C, 061F...), Latin and symbols are NOT letters here.
	if cp == 0x0640:
		return false
	return (cp >= 0x0621 and cp <= 0x064A) or (cp >= 0x066E and cp <= 0x06D3) or (cp >= 0x06FA and cp <= 0x06FC) or cp == 0x06FF


func _name_is_diacritic(cp: int) -> bool:
	return (cp >= 0x064B and cp <= 0x065F) or cp == 0x0670 # harakat/shadda on a letter


# Returns [ok: bool, clean_name: String, error_ar: String]. Empty -> default.
func _name_validate(raw: String) -> Array:
	var clean := raw.strip_edges()
	while clean.contains("  "):
		clean = clean.replace("  ", " ")
	if clean == "":
		return [true, NAME_DEFAULT, ""]
	var letters := 0
	for i in range(clean.length()):
		var cp := clean.unicode_at(i)
		if cp == 32: # single space between words
			continue
		if _name_is_arabic_letter(cp):
			letters += 1
			continue
		if _name_is_diacritic(cp) and letters > 0:
			continue
		return [false, "", "الاسم بالحروف العربية فقط، دون أرقام أو رموز أو حروف أجنبية."]
	if letters < 2:
		return [false, "", "الاسم قصير جدًّا. اكتب حرفين عربيين على الأقل."]
	if clean.length() > 18:
		return [false, "", "الاسم طويل جدًّا. ثمانية عشر حرفًا على الأكثر."]
	if not _name_is_arabic_letter(clean.unicode_at(0)) or not _name_is_arabic_letter(clean.unicode_at(clean.length() - 1)):
		return [false, "", "يبدأ الاسم وينتهي بحرف عربي."]
	return [true, clean, ""]


func _name_controls() -> Array:
	return [name_dim, name_panel, name_title, name_panel.get_meta("hint"), name_edit,
		name_error, name_confirm_btn, name_panel.get_meta("suggest"), name_panel.get_meta("cancel")]


func _name_close() -> void:
	if not name_done:
		return
	for c in _name_controls():
		(c as Control).visible = false
	name_edit.release_focus()
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		DisplayServer.virtual_keyboard_hide()
	play_sfx("ui_click")


func _name_refresh() -> void:
	var v := _name_validate(name_edit.text)
	name_confirm_btn.disabled = not bool(v[0])
	name_error.text = String(v[2])
	name_error.visible = String(v[2]) != ""


func _tf_build() -> void:
	tf_done = true
	tf_bg = ColorRect.new(); tf_bg.name = "TyphonFireBg"
	tf_bg.position = Vector2.ZERO; tf_bg.size = Vector2(1600, 900)
	tf_bg.color = Color(0.01, 0.01, 0.02, 1); hud_layer.add_child(tf_bg)
	tf_logo = TextureRect.new(); tf_logo.name = "TyphonFireLogo"
	tf_logo.position = Vector2.ZERO; tf_logo.size = Vector2(1600, 900)
	tf_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tf_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tf_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if ResourceLoader.exists("res://assets/ui/typhon_logo_anim.png"):
		tf_logo.texture = load("res://assets/ui/typhon_logo_anim.png")
	hud_layer.add_child(tf_logo)
	# soft radial particle texture (no extra asset)
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 0.85, 0.45, 1)); grad.set_color(1, Color(1, 0.25, 0.02, 0))
	var gtex := GradientTexture2D.new(); gtex.gradient = grad
	gtex.fill = GradientTexture2D.FILL_RADIAL; gtex.width = 64; gtex.height = 64
	gtex.fill_from = Vector2(0.5, 0.5); gtex.fill_to = Vector2(1.0, 0.5)
	# fire breath: dragon mouth ~ (762,493) in logo space, throws down-left
	tf_fire = CPUParticles2D.new(); tf_fire.name = "TyphonFireBreath"
	tf_fire.position = Vector2(762, 493); tf_fire.amount = 150
	tf_fire.lifetime = 0.85; tf_fire.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	tf_fire.emission_sphere_radius = 10.0
	tf_fire.direction = Vector2(-0.42, 1.0); tf_fire.spread = 17.0
	tf_fire.gravity = Vector2(-30, 130); tf_fire.initial_velocity_min = 300.0
	tf_fire.initial_velocity_max = 520.0; tf_fire.damping_min = 60.0; tf_fire.damping_max = 140.0
	tf_fire.scale_amount_min = 0.30; tf_fire.scale_amount_max = 0.85
	tf_fire.color_ramp = grad; tf_fire.texture = gtex; tf_fire.emitting = false
	hud_layer.add_child(tf_fire)
	tf_embers = CPUParticles2D.new(); tf_embers.name = "TyphonEmbers"
	tf_embers.position = Vector2(800, 760); tf_embers.amount = 42
	tf_embers.lifetime = 1.6; tf_embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	tf_embers.emission_rect_extents = Vector2(520, 30)
	tf_embers.direction = Vector2(0, -1); tf_embers.spread = 28.0
	tf_embers.gravity = Vector2(0, -46); tf_embers.initial_velocity_min = 26.0
	tf_embers.initial_velocity_max = 74.0; tf_embers.scale_amount_min = 0.12
	tf_embers.scale_amount_max = 0.34; tf_embers.color_ramp = grad
	tf_embers.texture = gtex; tf_embers.emitting = false
	hud_layer.add_child(tf_embers)
	tf_skip_btn = Button.new(); tf_skip_btn.name = "TyphonFireSkip"
	tf_skip_btn.position = Vector2.ZERO; tf_skip_btn.size = Vector2(1600, 900)
	tf_skip_btn.flat = true; tf_skip_btn.focus_mode = Control.FOCUS_NONE
	tf_skip_btn.pressed.connect(_tf_skip); hud_layer.add_child(tf_skip_btn)
	_tf_set_visible(false)


func _tf_set_visible(v: bool) -> void:
	for c in [tf_bg, tf_logo, tf_fire, tf_embers, tf_skip_btn]:
		if c: c.visible = v


func _tf_play() -> void:
	if not tf_done: _tf_build()
	tf_playing = true; tf_start_ms = Time.get_ticks_msec()
	_tf_set_visible(true)
	tf_fire.emitting = false; tf_embers.emitting = true
	if has_method("play_sfx"): play_sfx("boss_intro")


func _tf_skip() -> void:
	if not tf_playing: return
	tf_playing = false
	if tf_fire: tf_fire.emitting = false
	if tf_embers: tf_embers.emitting = false
	_tf_set_visible(false)


func _tf_tick() -> void:
	if not hud_layer: return
	if not tf_done:
		_tf_build()
		if not game_started: _tf_play() # first in-game logo animation
		return
	if not tf_playing: return
	if game_started: _tf_skip(); return # logo never blocks gameplay
	for c in [tf_bg, tf_logo, tf_fire, tf_embers, tf_skip_btn]:
		hud_layer.move_child(c, -1)
	var t := float(Time.get_ticks_msec() - tf_start_ms) / 1000.0
	# fade in, dragon throws fire 0.45-2.0s, fade out, done 2.8s
	var a := clampf(t / 0.4, 0.0, 1.0)
	if t > 2.3: a = clampf((2.8 - t) / 0.5, 0.0, 1.0)
	tf_bg.modulate.a = a; tf_logo.modulate.a = a
	var s := 1.0 + 0.018 * clampf(t / 2.8, 0.0, 1.0) # slow push-in
	tf_logo.pivot_offset = Vector2(800, 450); tf_logo.scale = Vector2(s, s)
	tf_fire.emitting = t >= 0.45 and t <= 2.0
	if t >= 2.8: _tf_skip()


func _p14_drawer_items() -> Array:
	return [inv_btn_ref, skills_btn_ref, p14_drawer_map_btn,
		touch_buttons.get("mount"), touch_buttons.get("pet"), hotbar_buttons[2] if hotbar_buttons.size() > 2 else null,
		touch_buttons.get("save"), touch_buttons.get("swap"), hotbar_buttons[1] if hotbar_buttons.size() > 1 else null,
		hotbar_buttons[3] if hotbar_buttons.size() > 3 else null]


func _p14_help_controls() -> Array:
	return [p14_help_dim, p14_help_panel, p14_help_title, p14_help_body, p14_help_close_btn]


func _p14_close_help() -> void:
	p14_help_open = false
	for c in _p14_help_controls():
		if c != null and is_instance_valid(c):
			(c as Control).visible = false
	play_sfx("ui_click")


func _p24_board_action(idx: int) -> void:
	if idx < 0 or idx >= progression.board.size():
		return
	var task: Dictionary = progression.board[idx]
	if String(task.get("state", "")) == "offered":
		task["state"] = "accepted"
		if String(task.get("kind", "")) == "craft":
			task["baseline"] = progression.count(String(task.get("target", "")))
			task["have"] = 0
		play_sfx("board_accept")
		if String(task.get("kind", "")) == "elite":
			_vs_spawn_elite(task)
		_update_hud("قبلتَ المهمة.")
	elif _vs_task_done(task):
		if String(task.get("kind", "")) in ["gather", "bind"]:
			progression.add_item(String(task["target"]), -int(task["need"]))
		progression.add_item("seal_fals", int(task.get("reward_seals", 0)))
		_gain_xp("melee", int(task.get("reward_xp", 0)))
		if String(task.get("kind", "")) == "elite":
			progression.add_item(String(task.get("reward_item", "mat_ember_iron")), int(task.get("reward_item_count", 1)))
		progression.board.remove_at(idx)
		play_sfx("board_complete")
		_update_hud("أكملتَ مهمة اللوح!")
	_p24_refresh_tracker()
	autosave()
