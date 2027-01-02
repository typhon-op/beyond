extends "res://scripts/systems/services_ui.gd"

## Beyond the Veil — quest engine, collection/boss logs, replay goals.
## P3-5 module split: part of one inheritance chain (state_data -> ... -> save_title_flow -> main.gd).
## Shared state lives in state_data.gd; callees are always in this or an earlier file.

# R07 credits/licenses screen (local, no push until final game).
var r07_done := false
var r07_open := false
var r07_dim: ColorRect
var r07_panel: Panel
var r07_title: Label
var r07_scroll: ScrollContainer
var r07_body: Label
var r07_close_btn: Button
var r07_title_btn: Button
var r07_pause_btn: Button


func _r07_read(path: String) -> String:
	if FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		if f:
			return f.get_as_text()
	return ""


func _r07_credits_text() -> String:
	var parts: Array[String] = []
	parts.append("ما وراء الحِجاب\nBeyond the Veil\n\nتصميم وتطوير: TYPHON\nالمالك والمخرج: Lucas\nالقصة تتبع اللاعب، لا العكس.\n\nكل المحتوى الأصلي (الكود والفن والصوت والكتابة) خاص بهذا المشروع.\nالمكوّنات الخارجية أدناه تبقى تحت رخصها الخاصة.")
	var notice := _r07_read("res://NOTICE.txt")
	if notice != "":
		parts.append("—— NOTICE.txt ——\n" + notice)
	var lic := _r07_read("res://LICENSE.txt")
	if lic != "":
		parts.append("—— LICENSE.txt ——\n" + lic)
	var ofl := _r07_read("res://licenses/OFL-1.1.txt")
	if ofl != "":
		parts.append("—— SIL Open Font License 1.1 (Noto Sans / Noto Sans Arabic) ——\n" + ofl)
	parts.append("—— Godot Engine license ——\n" + Engine.get_license_text())
	return "\n\n".join(parts)


func _r07_setup() -> void:
	r07_done = true
	# Entry on title menu (bottom-right corner, title flow owns visibility).
	r07_title_btn = _style_btn(Button.new(), 22)
	r07_title_btn.name = "R07TitleCredits"
	r07_title_btn.text = "الاعتمادات والرخص"
	r07_title_btn.position = Vector2(1224, 812)
	r07_title_btn.size = Vector2(340, 56)
	r07_title_btn.pressed.connect(func() -> void: _r07_open_credits())
	hud_layer.add_child(r07_title_btn)
	if title_panel:
		var ctrls: Array = title_panel.get_meta("controls")
		if not ctrls.has(r07_title_btn):
			ctrls.append(r07_title_btn)
			title_panel.set_meta("controls", ctrls)
		r07_title_btn.visible = title_panel.visible
	# Entry in pause/settings, beside the help button.
	r07_pause_btn = _style_btn(Button.new(), 16)
	r07_pause_btn.name = "R07PauseCredits"
	r07_pause_btn.text = "اعتمادات"
	r07_pause_btn.position = Vector2(558, 48)
	r07_pause_btn.size = Vector2(104, 46)
	r07_pause_btn.visible = false
	r07_pause_btn.pressed.connect(func() -> void: _r07_open_credits())
	hud_layer.add_child(r07_pause_btn)
	# Screen: dim + panel + title + scrollable body + close, hidden at rest.
	r07_dim = ColorRect.new()
	r07_dim.position = Vector2.ZERO
	r07_dim.size = Vector2(1600, 900)
	r07_dim.color = Color(0.02, 0.02, 0.05, 0.78)
	r07_dim.visible = false
	hud_layer.add_child(r07_dim)
	r07_panel = _make_panel(hud_layer, Vector2(260, 36), Vector2(1080, 828))
	r07_panel.visible = false
	r07_title = _hud_label(hud_layer, Vector2(300, 52), Vector2(1000, 52), 36, Color("#F2B544"))
	r07_title.text = "الاعتمادات والرخص"
	r07_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r07_title.visible = false
	r07_scroll = ScrollContainer.new()
	r07_scroll.position = Vector2(320, 116)
	r07_scroll.size = Vector2(960, 636)
	r07_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r07_scroll.visible = false
	hud_layer.add_child(r07_scroll)
	r07_body = Label.new()
	r07_body.custom_minimum_size = Vector2(920, 0)
	r07_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r07_body.layout_direction = Control.LAYOUT_DIRECTION_LTR
	r07_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	r07_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r07_body.add_theme_font_size_override("font_size", 19)
	r07_body.add_theme_color_override("font_color", Color("#D8D2C4"))
	r07_body.text = _r07_credits_text()
	r07_scroll.add_child(r07_body)
	r07_close_btn = _style_btn(Button.new(), 24)
	r07_close_btn.name = "R07CreditsClose"
	r07_close_btn.text = "رجوع"
	r07_close_btn.position = Vector2(700, 770)
	r07_close_btn.size = Vector2(200, 56)
	r07_close_btn.visible = false
	r07_close_btn.pressed.connect(func() -> void: _r07_close_credits())
	hud_layer.add_child(r07_close_btn)


func _r07_controls() -> Array:
	return [r07_dim, r07_panel, r07_title, r07_scroll, r07_close_btn]


func _r07_open_credits() -> void:
	if not r07_done:
		_r07_setup()
	if tf_playing:
		_tf_skip() # logo never overlays the credits screen
	r07_open = true
	for c in _r07_controls():
		if c != null and is_instance_valid(c):
			(c as Control).visible = true
			hud_layer.move_child(c, -1)
	if r07_scroll:
		r07_scroll.scroll_vertical = 0
	play_sfx("ui_click")


func _r07_close_credits() -> void:
	r07_open = false
	for c in _r07_controls():
		if c != null and is_instance_valid(c):
			(c as Control).visible = false
	play_sfx("ui_click")


func _r07_tick() -> void:
	if not hud_layer:
		return
	if not r07_done:
		_r07_setup()
	if r07_pause_btn:
		r07_pause_btn.visible = paused and not r07_open and not p14_help_open and not (name_panel and name_panel.visible)
		if r07_pause_btn.visible and pause_panel and r07_pause_btn.get_index() < pause_panel.get_index():
			hud_layer.move_child(r07_pause_btn, -1)
	if r07_open:
		for c in _r07_controls():
			if c != null and is_instance_valid(c):
				(c as Control).visible = true


func _npc_stage_line(npc_id: String) -> String:
	# One narrative source for hub NPC services: stage from progression,
	# text from JSON, {hero} substituted before display.
	var stage := "first_visit"
	if progression.endgame_path == "FALLEN":
		stage = "post_rebirth_fallen"
	elif progression.seal_shards.size() >= 1 or progression.defeated_bosses.size() >= 1:
		stage = "mid_game"
	var entry := _npc_line(npc_id, stage)
	if entry.is_empty():
		entry = _npc_line(npc_id, "first_visit")
	if entry.is_empty():
		return ""
	var text := _locf(entry, "text_ar").replace("{hero}", progression.hero_name)
	var line := _locf(entry, "npc_name_ar") + ": " + text
	var aftermath := _qst_npc_aftermath(npc_id) # P2-6 boss aftermath
	return line + "\n" + aftermath if aftermath != "" and not line.contains(aftermath) else line


func _tree_text(key: String) -> String:
	var tree: Dictionary = narrative_json.get("tree_choice_ui", {})
	return _locf(tree, key)


func _open_journal() -> void:
	if journal_panel == null:
		return
	if _qst_open_journal(qst_filter): # P2-6 quests + memories
		return
	for child in journal_list.get_children():
		child.queue_free()
	var entries := _journal_entries()
	journal_title.text = _journal_text("title_ar") + "  (%d/%d)" % [entries.size(), _fragment_entries().size()]
	if entries.is_empty():
		var empty := Label.new()
		empty.text = _journal_text("empty_ar")
		empty.custom_minimum_size = Vector2(756, 60)
		empty.layout_direction = Control.LAYOUT_DIRECTION_LTR
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_font_size_override("font_size", 24)
		empty.add_theme_color_override("font_color", Color("#D8D2C4"))
		journal_list.add_child(empty)
	for entry in entries:
		var label := Label.new()
		label.text = _locf(entry, "title_ar") + "\n" + _locf(entry, "text_ar")
		label.custom_minimum_size = Vector2(756, 0)
		label.layout_direction = Control.LAYOUT_DIRECTION_LTR
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 23)
		label.add_theme_color_override("font_color", Color("#D8D2C4"))
		journal_list.add_child(label)
	journal_scroll.scroll_vertical = 0
	journal_panel.visible = true
	journal_title.visible = true
	journal_scroll.visible = true
	journal_close_btn.visible = true
	for node in [journal_panel, journal_title, journal_scroll, journal_close_btn]:
		hud_layer.move_child(node, -1)
	play_sfx("ui_click")


func try_attack() -> bool:
	if hero_dead or paused:
		attack_buffer = 0.0
		return false
	if attack_timer > 0.0 or heavy_windup >= 0.0:
		attack_buffer = 0.15 # K01 buffer
		return false
	if p2_mounted:
		_update_hud("انزل عن مطيّتك لتقاتل. اضغط زر مطية.")
		return false
	var w := weapon()
	if String(w.get("type", "")) == "magic":
		return _st_try_cast()
	if bool(w.get("ranged", false)):
		return _bow_try_shoot()
	# P1-5: soft lock (tap lock kept, else nearest in cone) + real combo.
	var cf_to_lock: Vector2 = _cf_lock_pos() - progression.player_pos
	var cf_lock_in_cone := _cf_lock_alive() and (cf_to_lock.length() <= 6.0 or rad_to_deg(absf(hero_facing.angle_to(cf_to_lock.normalized()))) <= 75.0)
	if not _cf_lock_alive() or cf_to_lock.length() > float(w["reach"]) + 110.0 or (not cf_lock_tapped and not cf_lock_in_cone):
		_cf_acquire_lock(float(w["reach"]) + 90.0, 75.0, 0.0) # melee: cone only, never behind
	elif _cf_lock_alive():
		_cf_set_lock(cf_lock_ref)
	cf_combo_step = cf_combo_step % 3 + 1 if cf_combo_window > 0.0 else 1
	cf_combo_window = 1.15
	var cf_prof := _cf_combo_profile(cf_combo_step)
	cf_swing_mult = float(cf_prof["dmg_mult"])
	var hit_any := false
	var landed := false
	for m in monsters:
		if not m["alive"]:
			continue
		var to: Vector2 = m["pos"] - progression.player_pos
		if to.length() > float(w["reach"]) + 18.0 + float(cf_prof["reach_bonus"]):
			continue
		if to.length() > 6.0 and rad_to_deg(absf(hero_facing.angle_to(to.normalized()))) > float(cf_prof["arc_deg"]) / 2.0:
			continue
		hit_any = true
		if _strike_monster(m, float(cf_prof["dmg_mult"]), false):
			landed = true
			if m["alive"]:
				_apply_buildup(m, String(w["type"]), float(w["buildup"]) * (float(cf_prof["buildup_mult"]) - 1.0))
				if bool(cf_prof["finisher"]): # K06 family finishers differ
					var _wt := String(w["type"])
					m["stagger"] = maxf(float(m.get("stagger", 0.0)), 1.4 if _wt == "blunt" else 0.7)
					if _wt == "slashing": _apply_buildup(m, "slashing", 35.0) # wide bleed finisher
					if _wt == "piercing": _apply_buildup(m, "piercing", 35.0) # poison thrust finisher
					m["pos"] += to.normalized() * 26.0 # finisher knockback
					_floater("ضربة ختامية!", m["pos"], Color("#F2B544"))
	if _vs_attack_boss(w):
		hit_any = true
		landed = true
	if _ra_attack_boss(w):
		hit_any = true
		landed = true
	if _rb_attack_boss(w):
		hit_any = true
		landed = true
	if _rc_attack_boss(w):
		hit_any = true
		landed = true
	if _p2_attack_tower(w):
		hit_any = true
		landed = true
	if _fr_attack_warden(w):
		hit_any = true
		landed = true
	# Playtest fix: every swing whiffs on cadence too (anim/sound/timer),
	# so hold-attack cannot hit instantly when a target enters the arc.
	if landed: _v01_event("attack")
	cf_swing_mult = 1.0
	if landed and bool(cf_prof["finisher"]):
		_cf_hitstop(true, false)
	play_sfx("swing", true)
	attack_timer = SWING_TIME / (1.0 + float(progression.stat_value("agility")) * 0.0025)
	attack_flash = 0.25
	_fa_start_attack()
	if landed:
		_gain_meter(8.0)
	return hit_any


func _release_heavy() -> void:
	_fa_release_heavy()
	if heat_marks > 0: # K05 quench: spend marks, break shields / stun nearby
		var spent := heat_marks; heat_marks = 0
		for m in monsters:
			if m["alive"] and progression.player_pos.distance_to(m["pos"]) <= 220.0:
				if int(m.get("shield", 0)) > 0: m["shield"] = 0
				m["stagger"] = maxf(float(m.get("stagger", 0.0)), 0.6 * spent)
		# V04 quench finish vs Bridge Keeper: breaks shield, long stagger
		if boss_active and boss.get("alive", false) and progression.player_pos.distance_to(boss["pos"]) <= 220.0:
			boss["shield"] = 0
			boss["stagger"] = maxf(float(boss.get("stagger", 0.0)), 1.2 + 0.6 * spent)
			boss["state"] = "stagger"
		# B02 quench vs story bosses (RA/RB/RC): same shield break + stagger
		for bd in [ra_bosses, rb_bosses, rc_bosses]:
			for bk in bd:
				var bb: Dictionary = bd[bk]
				if bb.get("alive", false) and progression.player_pos.distance_to(bb["pos"]) <= 220.0:
					bb["shield"] = 0
					bb["stagger"] = maxf(float(bb.get("stagger", 0.0)), 1.2 + 0.6 * spent)
		_floater("إخماد! كُسرت الدروع (%d)" % spent, progression.player_pos + Vector2(0, -80), Color("#F2B544"))
		play_sfx("meter_full")
	_cf_family_skill() # P1-5: blunt shockwave / bleed lunge / line thrust / staff nova


func _maybe_memory_fragment() -> void:
	_narrative_trigger("first_ore")


func _vs_interact() -> String:
	var pos := progression.player_pos
	if fishing_state == "bite":
		return _vs_catch_fish()
	if fishing_state == "cast":
		_update_hud("انتظر العضّة...")
		return "fishing_wait"
	if pos.distance_to(pool_pos) <= 90.0:
		return _vs_cast_fishing()
	if pos.distance_to(qatir_pos) <= 80.0:
		_vs_open_qatir(); return "qatir"
	if pos.distance_to(barbour_pos) <= 80.0:
		_vs_open_barbour(); return "barbour"
	if pos.distance_to(shuaa_pos) <= 90.0:
		_vs_open_shop(); return "shop"
	if pos.distance_to(bank_pos) <= 80.0:
		_vs_open_bank(); return "bank"
	if pos.distance_to(board_pos) <= 80.0:
		_vs_open_board(); return "board"
	if pos.distance_to(shrine_valley_pos) <= 80.0:
		_vs_open_shrine("valley"); return "shrine"
	# P0-6d: hub flame opens a choice menu; never auto-cook/auto-buy.
	if pos.distance_to(flame_pos) <= INTERACT_RANGE:
		_vs_open_flame_menu()
		return "flame_menu"
	return ""


# --- NPC services ---
func _vs_open_qatir() -> void:
	_qst_event("talk", "qatir", 1) # P2-6 quest talk
	var stage_line := _npc_stage_line("qatir")
	if progression.count("chain_cold") > 0 or progression.kills.get("blower", 0) > 0:
		stage_line += "\nقَطِير: «حارس الجسر مربوط بسلاسل باردة. انظر إلى السلاسل، لا إليه.»"
	var w := progression.equipped_weapon
	var tier := int(progression.upgrades.get(w, 0))
	_vs_open_service("الحَدّاد قَطِير", stage_line + "\nسلاحك: %s (+%d) · حديد الجمر: %d · خام: %d" % [WEAPONS[w]["name_ar"], tier, progression.count("mat_ember_iron"), progression.count("mat_cold_iron_ore")], [
		["ترقية السلاح الحالي", func() -> void: _vs_upgrade_weapon(); _vs_open_qatir()],
		[_sig_forge_label(), func() -> void: _upgrade_signature(); _vs_open_qatir()],
		["صهر: ٢ خام إلى سبيكة حديد بارد", func() -> void: _vs_smelt(); _vs_open_qatir()],
		["صنع درع رماد الجسر (٤ سبائك + ٤ رماد)", func() -> void: _vs_craft_armor(); _vs_open_qatir()],
		["صنع عند السندان (سيف/رمح)", func() -> void: craft_at_anvil(); _vs_open_qatir()],
		["نحت الجواهر وتسحير (مخاطرة!)", func() -> void: _p2_open_enchant()],
	])


func _vs_open_barbour() -> void:
	_qst_event("talk", "barbour", 1) # P2-6 quest talk
	if progression.count("tool_fishing_rod") == 0 and progression.count("tool_copper_rod") == 0:
		progression.add_item("tool_fishing_rod", 1)
		_vs_say("بَرْبُور: «القصبة لك. الصبر عليك. البركة هناك.»")
	var line := _npc_stage_line("barbour")
	if progression.count("fish_memory") > 0:
		line += "\nبَرْبُور: «هذه تحمل ذكرى. ليست ذكراك. بعد.»"
	_vs_open_service("الصيّاد بَرْبُور", line + "\nسمك رماد: %d · دخان: %d · ذكرى: %d" % [progression.count("fish_ash"), progression.count("fish_smoke"), progression.count("fish_memory")], [
		["أعطِ سمكة الذكرى (٣٠٠ فلس)", func() -> void:
			if progression.count("fish_memory") > 0:
				progression.add_item("fish_memory", -1)
				progression.add_item("seal_fals", 300)
				play_sfx("merchant_coin")
				_vs_say("بَرْبُور: «الماء يعيد ما أُخذ. ببطء. كالندم.»")
			_vs_open_barbour()],
		["اذهب إلى البركة واصطد", func() -> void: _vs_close_service(); _update_hud("البركة قرب بَرْبُور. اضغط تفاعل عندها.")],
	])


func _vs_open_shop() -> void:
	_qst_event("talk", "shuaa", 1) # P2-6 quest talk
	var acts: Array = []
	for entry in SHOP.slice(0, 4):
		var e: Array = entry
		acts.append(["اشترِ %s — %d فلس" % [e[1], int(e[2])], func() -> void: _vs_buy(String(e[0]), int(e[2])); _vs_open_shop()])
	acts.append(["المزيد من البضاعة...", func() -> void: _vs_open_shop2()])
	acts.append(["بِع كل الخردة", func() -> void: _vs_sell_all(); _vs_open_shop()])
	_vs_open_service("التاجر شُعَاع", _npc_stage_line("shuaa") + "\nأختامك: %d" % progression.count("seal_fals"), acts)


func _vs_open_shop2() -> void:
	var acts: Array = []
	for entry in SHOP.slice(4, 15):
		var e: Array = entry
		acts.append(["اشترِ %s — %d فلس" % [e[1], int(e[2])], func() -> void: _vs_buy(String(e[0]), int(e[2])); _vs_open_shop2()])
	acts.append(["عصيّ وكتب السحر...", func() -> void: _vs_open_shop3()])
	acts.append(["دروع وأطقم...", func() -> void: _vs_open_gear_shop(0)])
	acts.append(["رجوع", func() -> void: _vs_open_shop()])
	_vs_open_service("التاجر شُعَاع", "أختامك: %d" % progression.count("seal_fals"), acts)


func _vs_open_shop3() -> void:
	var acts: Array = []
	for entry in SHOP.slice(15):
		var e: Array = entry
		acts.append(["اشترِ %s — %d فلس" % [e[1], int(e[2])], func() -> void: _vs_buy(String(e[0]), int(e[2])); _vs_open_shop3()])
	acts.append(["رجوع", func() -> void: _vs_open_shop2()])
	_vs_open_service("التاجر شُعَاع — السحر", "شُعَاع: «العصا بلا كتاب عصا. والكتاب بلا عصا ورق. خذ الاثنين.»\nأختامك: %d" % progression.count("seal_fals"), acts)


func _vs_open_gear_shop(page: int) -> void: # Stage6 D1: every GEAR_DEF piece obtainable
	var ids: Array = ProgressionData.GEAR_DEF.keys()
	ids.sort()
	var acts: Array = []
	for gid in ids.slice(page * 10, page * 10 + 10):
		var id := String(gid)
		var price := 100 + int(ProgressionData.GEAR_DEF[id]["defence"]) * 40
		acts.append(["اشترِ %s (دفاع %d) — %d فلس" % [_inv_name(id), int(ProgressionData.GEAR_DEF[id]["defence"]), price], func() -> void: _vs_buy(id, price); _vs_open_gear_shop(page)])
	if page * 10 + 10 < ids.size(): acts.append(["المزيد...", func() -> void: _vs_open_gear_shop(page + 1)])
	if page > 0: acts.append(["السابق...", func() -> void: _vs_open_gear_shop(page - 1)])
	acts.append(["رجوع", func() -> void: _vs_open_shop2()])
	_vs_open_service("التاجر شُعَاع — الدروع والأطقم", "أختامك: %d" % progression.count("seal_fals"), acts)


func _vs_open_board(region_id := "") -> void:
	_p24_open_board(region_id)


func _rb_interact() -> String:
	var pos := progression.player_pos
	if pos.distance_to(rb_shrine_desert) <= 80.0:
		_rb_open_shrine("desert"); return "rb_shrine_desert"
	if pos.distance_to(rb_shrine_heights) <= 80.0:
		_rb_open_shrine("heights"); return "rb_shrine_heights"
	if pos.distance_to(rb_well_pos) <= 90.0:
		return _rb_use_well()
	if pos.distance_to(rb_npc_desert) <= 80.0:
		_qst_event("talk", "salama", 1) # P2-6 quest talk
		var salama_line := "سَلامة: «اجلس في ظلّي. الحساب بعدين. الظلّ دَين، والماء سرّ — والمارِد يخاف الاثنين.»"
		var salama_after := _qst_npc_aftermath("salama")
		_vs_say(salama_line + ("\n" + salama_after if salama_after != "" else ""), "npc_blip_bright")
		return "npc_salama"
	if pos.distance_to(rb_npc_heights) <= 80.0:
		_qst_event("talk", "hajar", 1) # P2-6 quest talk
		var hajar_line := "حَجَر: «ابنِ شيئًا يبقى. أو ارحل. البنّاء؟ الحديد يطيعه لكنه يأخذ يديه — اضرب اليد لا الرجل.»"
		var hajar_after := _qst_npc_aftermath("hajar")
		_vs_say(hajar_line + ("\n" + hajar_after if hajar_after != "" else ""), "npc_blip_low")
		return "npc_hajar"
	return ""


func _rc_interact() -> String:
	var pos := progression.player_pos
	if pos.distance_to(rc_tree_pos) <= 110.0:
		return _rc_open_tree()
	if pos.distance_to(rc_root_forge) <= 90.0:
		return "seal_nail" if _rc_forge_seal_nail() else "seal_nail_fail"
	if pos.distance_to(rc_shrine_ruins) <= 80.0:
		_rc_open_shrine("ruins"); return "rc_shrine_ruins"
	if pos.distance_to(rc_shrine_throne) <= 80.0:
		_rc_open_shrine("throne"); return "rc_shrine_throne"
	if pos.distance_to(rc_shrine_waste) <= 80.0:
		_rc_open_shrine("waste"); return "rc_shrine_waste"
	for b in rc_braziers:
		if pos.distance_to(b["pos"]) <= 80.0 and not b["lit"]:
			b["lit"] = true; b["timer"] = 25.0
			(b["spr"] as Sprite2D).modulate = Color.WHITE
			play_sfx("shrine_rest")
			var lit := 0
			for bb in rc_braziers: if bb["lit"]: lit += 1
			_update_hud("أشعلتَ موقدًا (%d/٣)." % lit)
			if lit >= 3 and rc_boss_active == "rootheart":
				var boss: Dictionary = rc_bosses["rootheart"]
				boss["exposed"] = 12.0; boss["shield"] = 0; boss["stagger_mult"] = 2.5
				_floater("قلب الجذر مكشوف!", boss["pos"], Color("#6FC7E8"))
			return "brazier_lit"
	if progression.count("item_seal_nail") > 0 and "boss_qalb_aljidhr" in progression.defeated_bosses and pos.distance_to(Vector2(-2700, 650)) <= 110.0:
		return _rc_reseal()
	return ""


func _rc_open_tree() -> String:
	if not ("boss_almalik_alsabi" in progression.defeated_bosses):
		_vs_say(_tree_text("locked_ar"), "npc_blip_low")
		return "tree_locked"
	save_game("user://save_before_tree.json", true)
	var actions: Array = [
		[_tree_text("accept_ar"), func() -> void: _rc_tree_confirm_eat(), 3.0],
		[_tree_text("refuse_ar"), func() -> void: _rc_tree_choice(false)],
	]
	_vs_open_service(_tree_text("title_ar"), _tree_text("prompt_ar") + "\n" + _tree_text("irreversibility_ar"), actions)
	return "tree_choice"


func _rc_tree_confirm_eat() -> void:
	var actions: Array = [
		[_tree_text("confirm_ar"), func() -> void: _rc_tree_choice(true), 3.0],
		[_tree_text("back_ar"), func() -> void: _vs_close_service()],
	]
	_vs_open_service(_tree_text("confirm_title_ar"), _tree_text("confirm_body_ar") + "\n" + _tree_text("irreversibility_ar"), actions)


func _p2_interact() -> String:
	var pos := progression.player_pos
	if vt_active:
		if vt_smith_present and pos.distance_to(VT_CENTER + Vector2(0, 180)) <= 90.0:
			_p2_open_smith()
			return "vt_smith"
		for b in vt_braziers:
			if not b["lit"] and pos.distance_to(b["pos"]) <= 80.0:
				b["lit"] = true
				(b["spr"] as Sprite2D).modulate = Color(1.6, 1.3, 0.8)
				play_sfx("shrine_rest")
				_floater("اشتعل الموقد", b["pos"], Color("#F2B544"))
				_p2_check_braziers()
				return "vt_brazier"
		if vt_floor == 5:
			for st in vt_stones:
				if String(st["kind"]) == "seal" and st["alive"] and pos.distance_to(st["pos"]) <= 85.0:
					if vt_keys > vt_seals_done:
						vt_seals_done += 1
						st["alive"] = false
						(st["spr"] as Sprite2D).modulate = Color(1.5, 1.3, 0.8)
						play_sfx("shrine_rest")
						_popup("ختم %d/٥" % vt_seals_done)
						if vt_seals_done >= 5:
							_p2_advance_floor()
					else:
						_update_hud("تحتاج مفتاحًا حجريًا من وحوش هذا الطابق. (مفاتيح: %d)" % vt_keys)
					return "vt_seal"
		if vt_floor == 8 and pos.distance_to(VT_CENTER) <= 95.0:
			if progression.count("item_tower_key") > 0:
				progression.add_item("item_tower_key", -1)
				_popup("انفتح باب النصب!")
				_p2_advance_floor()
			else:
				_update_hud("نصبٌ مغلق. مفتاح الختم مع وحوش الطابق — بعضها كاذب.")
			return "vt_monument"
		if pos.distance_to(VT_ARENA.position + Vector2(70, VT_ARENA.size.y - 70.0)) <= 80.0:
			_p2_tower_exit(false)
			return "vt_exit"
		return ""
	if pos.distance_to(P2_TOWER_DOOR) <= 130.0:
		_p2_tower_enter()
		return "vt_enter"
	if pos.distance_to(P2_TOWER_SHRINE) <= 110.0:
		if not ("tower" in progression.lit_shrines):
			progression.lit_shrines.append("tower")
		progression.last_shrine = "tower"
		progression.hero_hp = progression.max_hp()
		play_sfx("shrine_rest")
		_vs_open_service("مقام برج الحجاب", "«هذا البرج لا يرحم الضعفاء.»\nأفضل طابق: %d · إتمامات: %d" % [progression.tower_best_floor, progression.tower_clears], [
			["ادخل برج الحجاب", func() -> void: _vs_close_service(); _p2_tower_enter()],
			["ادخل بمعدِّل (أهداف إعادة اللعب)", func() -> void: _p27_open_tower_mods()],
			["سفر إلى مقام...", func() -> void: _mx_travel_menu(0)],
			["عصا وكتب (سحر)", func() -> void: _st_open_craft("heights")],
		])
		autosave()
		return "vt_shrine"
	if pos.distance_to(P2_STABLE) <= 90.0:
		_p2_open_companions()
		return "stable"
	return ""


func _p2_tower_enter() -> bool:
	_qst_event("enter", "tower", 1) # P2-6 quest enter
	if vt_active:
		return false
	p2_mounted = false
	_p2_refresh_companions()
	vt_active = true
	vt_smith_used_run = false
	vt_start_msec = Time.get_ticks_msec()
	progression.add_item("item_tower_key", -progression.count("item_tower_key"))
	progression.add_item("item_tower_map", -progression.count("item_tower_map"))
	_vs_say("رَاسِف (في ذهنك): «برجٌ بناه ملكٌ لم يثق بالحجاب. اصعد، أو لا تصعد. البرج لا يهتم.»", "npc_blip_low")
	_p2_tower_floor(1)
	return true


func _p2_vt_spawn(type_id: String, pos: Vector2, scale_hp := 1.0) -> Dictionary:
	var before := monsters.size()
	_add_monster(type_id, pos)
	var m: Dictionary = monsters[before]
	var cycle_mult := 1.0 + 0.6 * float(progression.rebirth_cycle)
	m["max_hp"] = int(round(float(m["max_hp"]) * scale_hp * _p27_tower_hp_scale())) # P2-7 modifier
	m["hp"] = m["max_hp"]
	m["respawn"] = 99999.0
	m["vt"] = true
	vt_monsters.append(m)
	return m


func _p2_tower_floor(f: int) -> void:
	_p2_tower_cleanup_floor()
	vt_floor = f
	vt_keys = 0
	vt_seals_done = 0
	vt_kills_floor = 0
	vt_key_dropped = false
	vt_wave_timer = 0.0
	vt_still_timer = 0.0
	vt_adds_enraged = false
	progression.tower_best_floor = maxi(progression.tower_best_floor, f)
	progression.player_pos = VT_ARENA.position + Vector2(120, VT_ARENA.size.y / 2.0)
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos
	camera.reset_smoothing()
	_fr_chunk_manager(true)
	_show_region("برج الحجاب — الطابق %d" % f)
	var scale_hp := 1.0 + 0.15 * float(f - 1)
	match f:
		1:
			_p2_vt_stone(VT_CENTER + Vector2(260, 0), 500, "toughness", true)
			_p2_vt_spawn("crawler", VT_CENTER + Vector2(120, -120), scale_hp)
			_p2_vt_spawn("dancer", VT_CENTER + Vector2(120, 120), scale_hp)
		2:
			for i in range(6):
				_p2_vt_spawn(["crawler", "dancer", "blower", "ayn_alzill", "nasij_saghir", "sand_crawler"][i],
					VT_CENTER + Vector2(-160.0 + float(i % 3) * 180.0, -140.0 + float(i / 3) * 260.0), scale_hp)
		3:
			_p2_vt_boss("حارس الطابق", "btv_boss_haris_aljisr_idle_v01", 1400, 60, 26, 10)
			_p2_vt_brazier(VT_CENTER + Vector2(-220, -200))
			_p2_vt_brazier(VT_CENTER + Vector2(-220, 200))
			_p2_vt_spawn("dancer", VT_CENTER + Vector2(60, -160), scale_hp)
			_p2_vt_spawn("dancer", VT_CENTER + Vector2(60, 160), scale_hp)
		4:
			_p2_vt_stone(VT_CENTER + Vector2(260, 0), 400, "whisper", true)
			vt_floor4_true = -1 # false stones spawn after whisper stone breaks
		5:
			for i in range(5):
				_p2_vt_stone(VT_CENTER + Vector2(-260.0 + float(i) * 130.0, -240), 1, "seal")
			_p2_vt_spawn("blower", VT_CENTER + Vector2(0, -80), scale_hp)
			_p2_vt_spawn("ayn_alzill", VT_CENTER + Vector2(-160, 100), scale_hp)
			_p2_vt_spawn("sand_crawler", VT_CENTER + Vector2(160, 100), scale_hp)
		6:
			_p2_vt_boss("الملك المتكبّر", "btv_boss_almutakabbir_idle_v01", 2600, 100, 34, 14)
			vt_light_circle = VT_CENTER + Vector2(-220, 0)
			_vs_prop("btv_tile_cracked_circle_v01", vt_light_circle, 2.0)
			_p2_vt_spawn("foundry_guard", VT_CENTER + Vector2(80, -180), scale_hp)
			_p2_vt_spawn("ice_sculptor", VT_CENTER + Vector2(80, 180), scale_hp)
			_boss_say("proud", "intro_ar", "(اهزمه أخيرًا!)")
		7:
			for i in range(4):
				_p2_vt_stone(VT_CENTER + Vector2(-240.0 + float(i % 2) * 420.0, -180.0 + float(i / 2) * 340.0), 600, "death")
		8:
			for i in range(5):
				_p2_vt_spawn(["shahid_alhibr", "kalb_alahd", "thuban_albarq", "zill_al_arsh", "hamsa_saghira"][i],
					VT_CENTER + Vector2(-180.0 + float(i % 3) * 190.0, -130.0 + float(i / 3) * 250.0), scale_hp)
			_vs_prop("btv_prop_chain_anchor_v01", VT_CENTER, 3.0)
			_vs_say("روح السادن: «قابض الرماد يخاف النار التي لا تنطفئ. أشعل مواقده وهو يقنّت.»", "npc_blip_soft")
		9:
			_p2_vt_boss("قابض الرماد", "btv_boss_qabid_alramad_idle_v01", 4200, 140, 42, 18)
			_boss_say("qabid", "intro_ar")
			_p2_vt_brazier(VT_CENTER + Vector2(-260, -220))
			_p2_vt_brazier(VT_CENTER + Vector2(-260, 220))
			_p2_vt_brazier(VT_CENTER + Vector2(300, 0))
	_update_hud("الطابق %d: %s" % [f, _p2_floor_task_ar()])
	autosave()


func _p2_advance_floor() -> void:
	_p2_floor_reward(vt_floor)
	if vt_floor >= 9:
		_p2_tower_clear()
		return
	_p2_tower_floor(vt_floor + 1)


# ---------- tower combat ----------
func _p2_attack_tower(w: Dictionary) -> bool:
	if not vt_active:
		return false
	var landed := false
	for st in vt_stones:
		if not st["alive"] or String(st["kind"]) == "seal":
			continue
		var to: Vector2 = st["pos"] - progression.player_pos
		if to.length() <= float(w["reach"]) + 30.0 and (to.length() <= 6.0 or rad_to_deg(absf(hero_facing.angle_to(to.normalized()))) <= ATTACK_ARC_DEG / 2.0):
			_p2_damage_stone(st, hero_damage())
			landed = true
	if not vt_boss.is_empty() and vt_boss.get("alive", false):
		var to2: Vector2 = vt_boss["pos"] - progression.player_pos
		if to2.length() <= float(w["reach"]) + 40.0 and (to2.length() <= 6.0 or rad_to_deg(absf(hero_facing.angle_to(to2.normalized()))) <= ATTACK_ARC_DEG / 2.0):
			if not force_hit and rng.randi_range(1, 100) > hit_chance(progression.accuracy() + int(w["acc"]), 12):
				_floater("أخطأت", vt_boss["pos"])
			else:
				_p2_damage_vt_boss(hero_damage(), false)
			landed = true
	return landed


func _p2_heavy_tower() -> void:
	if not vt_active:
		return
	for st in vt_stones:
		if st["alive"] and String(st["kind"]) != "seal" and progression.player_pos.distance_to(st["pos"]) <= 110.0:
			_p2_damage_stone(st, hero_damage() * 2)
	if not vt_boss.is_empty() and vt_boss.get("alive", false) and progression.player_pos.distance_to(vt_boss["pos"]) <= 120.0:
		_p2_damage_vt_boss(hero_damage() * 2, true)


func _p2_damage_stone(st: Dictionary, dmg: int) -> void:
	if not st["alive"]:
		return
	st["hp"] = int(st["hp"]) - maxi(1, dmg)
	play_sfx("hit", true)
	_floater(str(maxi(1, dmg)), st["pos"], Color("#B9C4CC"))
	if int(st["hp"]) > 0:
		return
	st["alive"] = false
	(st["spr"] as Sprite2D).modulate = Color(0.35, 0.35, 0.35, 0.55)
	play_sfx("monster_death")
	match String(st["kind"]):
		"toughness":
			_popup("تحطّم حجر الصلابة!")
			_p2_advance_floor()
		"whisper":
			_popup("انكسر حجر الوسواس... سبعة أحجار، واحد حقيقي يهمس.")
			vt_floor4_true = rng.randi_range(0, 6)
			for i in range(7):
				var ang := TAU * float(i) / 7.0
				_p2_vt_stone(VT_CENTER + Vector2(cos(ang) * 280.0, sin(ang) * 210.0), 350, "false", i == vt_floor4_true)
		"false":
			if bool(st["true_stone"]):
				_popup("الحجر الحقيقي! سمعتَ همسه.")
				_p2_advance_floor()
			else:
				_popup("حجر كاذب! موجة وحوش!")
				_p2_vt_spawn("ayn_alzill", VT_CENTER + Vector2(-120, -120), 1.45)
				_p2_vt_spawn("nasij_saghir", VT_CENTER + Vector2(-120, 120), 1.45)
		"death":
			var left := 0
			for s2 in vt_stones:
				if s2["alive"] and String(s2["kind"]) == "death":
					left += 1
			_popup("حجر موت تحطّم. باقي %d." % left)
			if left == 0:
				_p2_vt_stone(VT_CENTER + Vector2(260, 0), 800, "murder", true)
				_p2_vt_spawn("zill_al_arsh", VT_CENTER + Vector2(0, -160), 1.9)
				_p2_vt_spawn("hamsa_saghira", VT_CENTER + Vector2(0, 160), 1.9)
				_popup("ظهر حجر القتل!")
		"murder":
			# chest: true map or false map, pity 3rd guaranteed true
			var true_map := progression.tower_map_pity >= 2 or rng.randf() < 0.5
			if true_map:
				progression.tower_map_pity = 0
				progression.add_item("item_tower_map", 1)
				_popup("خريطة البرج الحقيقية في الصندوق!")
				_p2_advance_floor()
			else:
				progression.tower_map_pity += 1
				_popup("خريطة كاذبة! حجر قتل آخر يظهر...")
				_p2_vt_stone(VT_CENTER + Vector2(260, 0), 800, "murder", true)
				_p2_vt_spawn("haris_alfaragh", VT_CENTER + Vector2(0, 0), 1.9)


func _p2_damage_vt_boss(raw: int, guaranteed: bool) -> bool:
	if vt_boss.is_empty() or not vt_boss.get("alive", false):
		return false
	if int(vt_boss["shield"]) > 0 and not guaranteed and float(vt_boss["stagger"]) <= 0.0 and float(vt_boss["exposed"]) <= 0.0:
		_floater("%d (درع)" % raw, vt_boss["pos"], Color("#8A8D93"))
		play_sfx("hit", true)
		return true
	var mult := 1.0
	if float(vt_boss["exposed"]) > 0.0:
		mult = 2.5
	elif float(vt_boss["stagger"]) > 0.0:
		mult = 2.0
	var final := mitigate(float(raw) * mult, int(vt_boss["def"]))
	vt_boss["hp"] = int(vt_boss["hp"]) - final
	vt_boss["flash"] = 0.12
	play_sfx("hit", true)
	_floater(str(final), vt_boss["pos"], Color("#F2B544") if mult > 1.0 else Color("#D8D2C4"))
	var frac := float(vt_boss["hp"]) / float(vt_boss["max_hp"])
	var new_phase := 1 if frac > 0.66 else (2 if frac > 0.33 else 3)
	if new_phase > int(vt_boss["phase"]) and int(vt_boss["hp"]) > 0:
		vt_boss["phase"] = new_phase
		vt_boss["shield"] = int(vt_boss["shield"]) + 40
		_popup("ازداد غضب %s!" % String(vt_boss["name_ar"]))
		if vt_floor == 6:
			_boss_say("proud", "phase_ar")
		elif vt_floor == 9:
			_boss_say("qabid", "phase_ar")
		if vt_floor == 9:
			_p2_vt_spawn("zill_al_arsh", VT_CENTER + Vector2(-80, -180), 2.2)
			_p2_vt_spawn("hamsa_saghira", VT_CENTER + Vector2(-80, 180), 2.2)
	if int(vt_boss["hp"]) <= 0:
		_p2_vt_boss_die()
	return true


func _p2_vt_boss_die() -> void:
	if vt_floor == 6: narrative.record_boss_kill("boss_proud", hero_class()) # N01
	elif vt_floor == 9: narrative.record_boss_kill("boss_qabid", hero_class()) # N01
	vt_boss["alive"] = false
	if vt_floor == 6: call_deferred("_p27_fight_end", "proud") # P2-7 boss log
	elif vt_floor == 9: call_deferred("_p27_fight_end", "qabid")
	_fx_boss_death_seq(vt_boss["spr"], String(vt_boss.get("file", "btv_boss_haris_aljisr"))) # A03 death_1->2->3, was grey tint only
	boss_bar.visible = false
	boss_bar_bg.visible = false
	boss_name_label.visible = false
	play_sfx("boss_defeat_waste")
	_set_music("heights")
	if vt_floor == 6:
		_qst_event("kill", "boss:proud", 1) # P2-6 boss quest
		_lair_boss_loot("proud", not ("boss_proud" in progression.defeated_bosses))
		if not ("boss_proud" in progression.defeated_bosses): progression.defeated_bosses.append("boss_proud")
		_gain_combat_xp(3000)
		for m in vt_monsters:
			if m["alive"]:
				m["hp"] = int(round(float(m["hp"]) * 1.5))
				m["max_hp"] = int(round(float(m["max_hp"]) * 1.5))
				_floater("غضب الخدم!", m["pos"], Color("#C0392B"))
		# smith appears
		vt_smith_present = true
		vt_smith_spr = _sprite("res://assets/sprites/btv_npc_qatir_idle_v01.png", VT_CENTER + Vector2(-32, 84), 2.0)
		vt_smith_spr.modulate = Color(0.8, 0.85, 1.1)
		_boss_say("proud", "defeat_ar")
		_vs_say("الحدّاد الصامت: «...» (يرفع مطرقته نحو سلاحك. تسحير واحد مضمون.)", "npc_blip_low")
		_update_hud("سقط الملك المتكبّر. الحدّاد الصامت ظهر جنوب القاعة.")
		return
	if vt_floor == 9:
		_qst_event("kill", "boss:qabid", 1) # P2-6 boss quest
		_lair_boss_loot("qabid", not ("boss_qabid" in progression.defeated_bosses))
		if not ("boss_qabid" in progression.defeated_bosses): progression.defeated_bosses.append("boss_qabid")
		_gain_combat_xp(5000)
		_boss_say("qabid", "defeat_ar")
	_p2_advance_floor()


func _p2_open_smith() -> void:
	var acts: Array = []
	var items: Array = []
	for id in WEAPONS:
		if progression.count(id) > 0:
			items.append(id)
	var armor := _p2_best_armor()
	if armor != "":
		items.append(armor)
	for item_id in items.slice(0, 6):
		var iid := String(item_id)
		var tier := int(progression.upgrades.get(iid, 0))
		acts.append(["سحّر %s (+%d إلى +%d) مضمون — %d فلس" % [_p2_item_name(iid), tier, mini(5, tier + 1), _p2_smith_cost(tier)],
			func() -> void: _p2_guaranteed_enchant(iid); _p2_open_smith()])
	acts.append(["اصعد إلى الطابق السابع", func() -> void: _vs_close_service(); _p2_floor_reward(6); _p2_tower_floor(7)])
	var cd := _p2_smith_cooldown_left()
	_vs_open_service("الحدّاد الصامت", "تسحير واحد مضمون ١٠٠٪ في هذا الصعود، أختام فقط.\n%s · أختامك: %d" % [
		"استُخدم في هذا الصعود" if vt_smith_used_run else ("المطرقة تبرد (%d دقيقة)" % int(ceil(float(cd) / 60.0)) if cd > 0 and progression.tower_smith_last_used > 0 else "المطرقة جاهزة"),
		progression.count("seal_fals")], acts)


func _p2_physics(delta: float) -> void:
	_p2_apply_cosmetic()
	if _pet_bonus("regen") > 0.0 and progression.hero_hp > 0 and progression.hero_hp < progression.max_hp():
		progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + maxi(1, int(round(float(progression.max_hp()) * _pet_bonus("regen") * delta / 5.0 * 5.0))))
	# mount stamina
	if p2_mounted:
		if hero_moving:
			p2_mount_stamina = maxf(0.0, p2_mount_stamina - 6.0 * delta)
			if p2_mount_stamina <= 0.0:
				p2_mounted = false
				_p2_refresh_companions()
				_update_hud("تعبت مطيّتك. انزل واسترح.")
	else:
		p2_mount_stamina = minf(100.0, p2_mount_stamina + 10.0 * delta)
	if p2_mount_spr and p2_mount_spr.visible:
		# anim8: mount velocity/distance from actual hero travel (this tick
		# runs before hero movement, so the delta is last frame's stride);
		# _sf_tick turns it into move frames + flip. Teleports don't count.
		var mount_prev: Vector2 = p2_mount_spr.get_meta("mount_prev_pos", progression.player_pos)
		var mount_delta := progression.player_pos - mount_prev
		p2_mount_spr.set_meta("mount_prev_pos", progression.player_pos)
		p2_mount_spr.set_meta("mount_vel", mount_delta / maxf(delta, 0.001) if mount_delta.length() <= 240.0 else Vector2.ZERO)
		if mount_delta.length() <= 240.0:
			p2_mount_spr.set_meta("mount_dist", float(p2_mount_spr.get_meta("mount_dist", 0.0)) + mount_delta.length())
		p2_mount_spr.position = progression.player_pos - Vector2(48, 70)
		p2_mount_spr.z_index = _depth_z(progression.player_pos.y) - 1
	# pet follow + bite + owl warning
	p2_pet_bite_cd = maxf(0.0, p2_pet_bite_cd - delta)
	p2_pet_warn_cd = maxf(0.0, p2_pet_warn_cd - delta)
	if p2_pet_spr:
		var pet := progression.active_pet
		if pet == "" or not P2_PETS.has(pet):
			p2_pet_spr.visible = false
		else:
			if not p2_pet_spr.visible:
				_p2_refresh_companions()
			var target := progression.player_pos + Vector2(-46, 26)
			var cur := p2_pet_spr.position + Vector2(32, 64)
			var pet_prev := cur
			if cur.distance_to(target) > 420.0:
				cur = target
			else:
				cur = cur.move_toward(target, 190.0 * delta)
			# anim8: pet frames/flip follow the pet's own velocity, not the
			# stick (keyboard/gamepad movement previously idled the pet, and
			# a catching-up pet animated while the hero stood still).
			var pet_delta := cur - pet_prev
			p2_pet_spr.set_meta("pet_vel", pet_delta / maxf(delta, 0.001) if pet_delta.length() <= 240.0 else Vector2.ZERO)
			if pet_delta.length() <= 240.0:
				p2_pet_spr.set_meta("pet_dist", float(p2_pet_spr.get_meta("pet_dist", 0.0)) + pet_delta.length())
			p2_pet_spr.position = cur - Vector2(32, 64)
			p2_pet_spr.z_index = _depth_z(cur.y)
			if pet == "pet_shadow_owl" and p2_pet_warn_cd <= 0.0:
				for m in monsters:
					if m["alive"] and progression.player_pos.distance_to(m["pos"]) < 300.0 and progression.player_pos.distance_to(m["pos"]) > 150.0:
						_floater("البومة تحذّر: خطر قريب!", progression.player_pos, Color("#B9C4CC"))
						p2_pet_warn_cd = 8.0
						break
			if p2_pet_bite_cd <= 0.0 and not p2_mounted:
				var bite := int(P2_PETS[pet].get("attack_damage", 4)) + _p2_pet_level(pet) * 3
				if pet == "pet_frost_pup":
					bite *= 2
				var best: Dictionary = {}
				var best_d := 150.0
				for m in monsters:
					if m["alive"]:
						var d := progression.player_pos.distance_to(m["pos"])
						if d < best_d:
							best_d = d
							best = m
				if not best.is_empty():
					p2_pet_bite_cd = 2.0
					if int(best["shield"]) > 0:
						_floater("عضّة (درع)", best["pos"], Color("#8A8D93"))
					else:
						_apply_damage(best, bite)
						match String(P2_PETS[pet].get("attack_kind", "bite")):
							"root", "trip": best["stun"] = maxf(float(best.get("stun", 0.0)), 1.0)
							"burn", "soak": best["poison_stacks"] = mini(5, int(best.get("poison_stacks", 0)) + 1); best["poison_timer"] = 3.0
							"soften", "mark": best["shield"] = maxi(0, int(best.get("shield", 0)) - 15)
							"chain":
								for m2 in monsters:
									if m2["alive"] and m2 != best and (m2["pos"] as Vector2).distance_to(best["pos"]) < 180.0:
										_apply_damage(m2, maxi(1, bite / 2))
							"copy": _apply_damage(best, maxi(1, int(round(float(hero_damage()) * 0.30))))
							"taunt": best["stun"] = maxf(float(best.get("stun", 0.0)), 0.6)
				elif vt_active and not vt_boss.is_empty() and vt_boss.get("alive", false) and progression.player_pos.distance_to(vt_boss["pos"]) < 170.0:
					p2_pet_bite_cd = 2.0
					_p2_damage_vt_boss(bite, false)
	if not vt_active:
		return
	# tower monsters: no respawn, count kills
	var alive_vt := 0
	var dead_vt := 0
	for m in vt_monsters:
		m["respawn"] = 99999.0
		if m["alive"]:
			alive_vt += 1
		else:
			dead_vt += 1
	vt_kills_floor = dead_vt
	# friendly projectiles vs stones/boss (staff works in tower)
	var dead_proj: Array = []
	for p in projectiles:
		if not bool(p.get("friendly", false)):
			continue
		var hit := false
		for st in vt_stones:
			if st["alive"] and String(st["kind"]) != "seal" and (p["pos"] as Vector2).distance_to(st["pos"]) < 44.0:
				_p2_damage_stone(st, int(round(float(p.get("raw", 10.0)))))
				hit = true
				break
		if not hit and not vt_boss.is_empty() and vt_boss.get("alive", false) and (p["pos"] as Vector2).distance_to(vt_boss["pos"]) < 56.0:
			_p2_damage_vt_boss(int(round(float(p.get("raw", 10.0)))), false)
			hit = true
		if hit:
			dead_proj.append(p)
	for p in dead_proj:
		_release_proj_sprite(p["poly"])
		projectiles.erase(p)
	# floor logic
	match vt_floor:
		1:
			vt_wave_timer += delta
			if vt_wave_timer >= 20.0:
				vt_wave_timer = 0.0
				if alive_vt < 4:
					_p2_vt_spawn("crawler", VT_CENTER + Vector2(-200, rng.randf_range(-160.0, 160.0)), 1.0)
					_floater("مزيد من الخدم!", VT_CENTER, Color("#E86A2C"))
		2:
			if alive_vt == 0 and vt_monsters.size() > 0:
				_p2_advance_floor()
				return
		5:
			vt_keys = mini(5, dead_vt)
		8:
			if not vt_key_dropped and dead_vt >= 3:
				vt_key_dropped = true
				progression.add_item("item_tower_key", 1)
				_popup("وجدتَ مفتاح الختم الحقيقي! ضعه في النصب وسط القاعة.")
				play_sfx("shard_pickup")
	# boss AI
	if not vt_boss.is_empty() and vt_boss.get("alive", false):
		_p2_vt_boss_ai(delta)
		if boss_bar and boss_bar.visible:
			boss_bar.size.x = 576.0 * clampf(float(vt_boss["hp"]) / float(vt_boss["max_hp"]), 0.0, 1.0)
			boss_bar.color = Color("#6FC7E8") if int(vt_boss["shield"]) > 0 else Color("#C0392B")


func _jinn_bark() -> String:
	# v2.5 rotating Jinn-world NPC bark (currency/incense/covenant).
	if jinn_data.is_empty():
		var f := FileAccess.open("res://data/jinn_world.json", FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary: jinn_data = parsed
	var barks: Array = jinn_data.get("npc_barks", [])
	if barks.is_empty():
		return _tr("هنا لا تُوزن العملة بذهب البشر، بل بختمها ورنينها.", "Here coin is weighed not by human gold, but by its seal and its ring.")
	var line = barks[jinn_bark_idx % barks.size()]
	jinn_bark_idx += 1
	if line is Dictionary:
		var bark := _locf(line, "text_ar")
		return bark if bark != "" else String(line.get("ar", ""))
	return String(line)

func _town_tome_for_region(region: String) -> String:
	return {"nebula": "tome_shadow", "salt": "tome_heat", "reed": "tome_poison", "anvil": "tome_frost", "canyon": "tome_lightning", "balcony": "tome_void", "drowned": "tome_lightning"}.get(region, "tome_ash")


func _town_tome_bundle_price(tome: String) -> int:
	# 3 tomes at the tome's own buy price. The old flat 40 fals let
	# players buy 3 void tomes and sell-junk them back for 180.
	return 3 * int(TOMES[tome]["buy"])


func _fr_open_town_npc(tid: String, idx: int) -> void:
	_qst_event("talk", tid + ":" + str(idx), 1) # P2-6 quest talk
	var town: Dictionary = FR_TOWNS[tid]
	var npc: Array = town["npcs"][idx]
	progression.mx2_town_rep[tid] = int(progression.mx2_town_rep.get(tid, 0)) + 1
	var mem_key = tid + ":" + str(idx)
	var visits = int(progression.lw_npc_memory.get(mem_key, 0))
	progression.lw_npc_memory[mem_key] = visits + 1
	var greet = "أهلًا بعودتك. " if visits > 0 else ""
	var payback = ""
	if bool(progression.ev_flags.get("traveler_healed", false)) and not bool(progression.ev_flags.get("traveler_payback", false)):
		progression.ev_flags["traveler_payback"] = true; progression.add_item("seal_fals", 300)
		payback = "\nالمسافر الذي عالجتَه ترك لك ٣٠٠ فلس شكرًا."
	var sched = " (في الغسق العميق، لكنه يستقبلك)" if _fr_is_night() else ""
	var qst_after := _qst_npc_aftermath(tid + ":" + str(idx)) # P2-6 boss aftermath
	if qst_after != "": payback += "\n" + qst_after
	var town_tome := _town_tome_for_region(String(town["region"]))
	var town_tome_price := _town_tome_bundle_price(town_tome)
	_vs_open_service("%s — %s" % [npc[0], town["name_ar"]], greet + String(npc[1]) + sched + "\nخدمة البلدة الخاصة: %s.\n" % P21_TOWNS[tid]["service_ar"] + _fr_rumor_ar() + payback + "\n" + _jinn_bark() + "\nأختامك: %s" % ProgressionData.format_seals_ar(progression.seal_total()), [
		[String(P21_TOWNS[tid]["service_ar"]), func() -> void: _p21_unique_service(tid, idx)],
		["اشترِ جرعة (٢٥ فلسًا)", func() -> void:
			if progression.count("seal_fals") >= _fr_price(25):
				progression.add_item("seal_fals", -_fr_price(25)); progression.add_item("item_potion", 1)
				_update_hud("اشتريتَ جرعة.")
			else:
				_update_hud("أختامك لا تكفي.")
			_fr_open_town_npc(tid, idx)],
		["اشترِ ٣ × كتاب وقود المنطقة (%d فلسًا)" % town_tome_price, func() -> void:
			if progression.count("seal_fals") >= town_tome_price:
				progression.add_item("seal_fals", -town_tome_price); progression.add_item(town_tome, 3)
				_update_hud("اشتريتَ ٣ × %s." % _item_name(town_tome))
			else:
				_update_hud("أختامك لا تكفي.")
			_fr_open_town_npc(tid, idx)],
		["اشترِ بخور اللبان (٥ فلوس ختم)", func() -> void:
			if progression.count("seal_fals") >= 5:
				progression.add_item("seal_fals", -5); progression.add_item("mat_incense", 1)
				_update_hud("بخور اللبان: طعام الجنّ وعطر مجالسهم.")
			else:
				_update_hud("أختامك لا تكفي لشراء البخور.")
			_fr_open_town_npc(tid, idx)],
		["لوحة المهام", func() -> void: _vs_open_board(String(town["region"]))],
		["استرح حتى الفجر الرمادي", func() -> void:
			progression.hero_hp = progression.max_hp(); progression.day_time = 17.6 # v2.5 perpetual dusk
			_vs_close_service(); _update_hud("نمتَ في %s واستيقظتَ في فجرٍ رماديّ والغسق ما زال فوق البلدة." % town["name_ar"]); autosave()],
	])
	autosave()


func _ctl_premium_layout(layer: CanvasLayer) -> void:
	# --- decluttered top-right HUD card (portrait + bars + compact icons) ---
	if ctl_hud_backing:
		ctl_hud_backing.position = Vector2(932, 14); ctl_hud_backing.size = Vector2(640, 168)
		ctl_hud_backing.add_theme_stylebox_override("panel", _ctl_style(18, Color(0.05, 0.06, 0.09, 0.78), Color(0.77, 0.50, 0.26, 0.8), 2))
	if ctl_hero_portrait:
		ctl_hero_portrait.position = Vector2(1476, 26); ctl_hero_portrait.size = Vector2(84, 84)
	if ctl_heart:
		ctl_heart.visible = false # portrait + bar carry it; less clutter
	if ctl_hp_bg:
		ctl_hp_bg.position = Vector2(1034, 32); ctl_hp_bg.size = Vector2(424, 26)
	hud_hp_bar.position = Vector2(1036, 34); hud_hp_bar.size = Vector2(420, 22)
	hud_hp_text.position = Vector2(1034, 30); hud_hp_text.size = Vector2(424, 30)
	hud_hp_text.add_theme_font_size_override("font_size", 20)
	if ctl_meter_bg:
		ctl_meter_bg.position = Vector2(1034, 64); ctl_meter_bg.size = Vector2(424, 16)
	hud_meter_bar.position = Vector2(1036, 66); hud_meter_bar.size.y = 12
	hud_meter_text.position = Vector2(1034, 60); hud_meter_text.size = Vector2(424, 24)
	hud_meter_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_meter_text.add_theme_font_size_override("font_size", 12)
	hud_meter_text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	hud_meter_text.add_theme_constant_override("outline_size", 4)
	hud_weapon_icon.position = Vector2(948, 100); hud_weapon_icon.size = Vector2(58, 58)
	hud_inv.position = Vector2(1014, 84); hud_inv.size = Vector2(446, 48)
	hud_inv.add_theme_font_size_override("font_size", 20)
	for i in range(ctl_icon_row.size()):
		var tr := ctl_icon_row[i][0] as TextureRect
		var cl := ctl_icon_row[i][1] as Label
		var ix := 1518.0 - float(i) * 84.0
		tr.position = Vector2(ix, 136); tr.size = Vector2(32, 32)
		cl.position = Vector2(ix - 46, 138); cl.size = Vector2(44, 30)
		cl.add_theme_font_size_override("font_size", 19)
	# status becomes a centered toast above the hotbar, out of the HUD card
	hud_status.position = Vector2(400, 692); hud_status.size = Vector2(800, 36)
	hud_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_status.add_theme_font_size_override("font_size", 21)
	# --- boss bar: ornate frame, top-center, boss-only (see _set_hud_visible) ---
	ctl_boss_frame = Panel.new()
	ctl_boss_frame.position = Vector2(412, 4); ctl_boss_frame.size = Vector2(692, 92)
	ctl_boss_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ctl_boss_frame.add_theme_stylebox_override("panel", _ctl_style(16, Color(0.05, 0.05, 0.08, 0.85), Color("#F2B544"), 2))
	ctl_boss_frame.visible = false
	layer.add_child(ctl_boss_frame)
	layer.move_child(ctl_boss_frame, boss_bar_bg.get_index())
	boss_portrait.position = Vector2(424, 12); boss_portrait.size = Vector2(76, 76)
	boss_name_label.position = Vector2(512, 8); boss_name_label.size = Vector2(580, 30)
	boss_name_label.add_theme_font_size_override("font_size", 22)
	boss_bar_bg.position = Vector2(512, 42); boss_bar_bg.size = Vector2(580, 24)
	boss_bar.position = Vector2(514, 44); boss_bar.size = Vector2(576, 20)
	boss_bar.visible = false; boss_bar_bg.visible = false; boss_name_label.visible = false; boss_portrait.visible = false
	# --- service panel hidden at start ---
	if service_panel:
		service_panel.visible = false
		service_title.visible = false
		service_body.visible = false
	# --- ringed joystick, safe-area bottom-left ---
	stick_base = Vector2(154, 740)
	if ctl_stick_base_rect:
		ctl_stick_base_rect.position = stick_base - Vector2(88, 88)
		ctl_stick_base_rect.size = Vector2(176, 176)
		ctl_stick_base_rect.modulate = Color(1, 1, 1, 0.92)
		for ring_def in [[-8.0, Color(0.95, 0.71, 0.27, 0.6), 3], [14.0, Color(0.85, 0.78, 0.64, 0.35), 2]]:
			var ring := Panel.new()
			ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ring.set_anchors_preset(Control.PRESET_FULL_RECT)
			var off := float(ring_def[0])
			ring.offset_left = off; ring.offset_top = off; ring.offset_right = -off; ring.offset_bottom = -off
			ring.add_theme_stylebox_override("panel", _ctl_style(88 + int(-off), Color(0, 0, 0, 0), ring_def[1], int(ring_def[2])))
			ctl_stick_base_rect.add_child(ring)
	stick_knob_poly.size = Vector2(80, 80)
	stick_knob_poly.position = stick_base - Vector2(40, 40)
	stick_knob_poly.modulate = Color(1, 1, 1, 0.95)
	# --- ornate action cluster (arc, bottom-right) + utility column ---
	var cluster := {
		"attack": [Vector2(1466, 766), Vector2(154, 154), "res://assets/sprites/btv_wpn_storm_sword_v04.png", "هجوم", Color("#E07B39")],
		"dodge": [Vector2(1322, 784), Vector2(118, 118), "res://assets/sprites/btv_icon_marsh_boots_v01.png", "تفادي", Color("#6FC7E8")],
		"heavy": [Vector2(1458, 610), Vector2(118, 118), "res://assets/sprites/btv_wpn_builder_hammer_v04.png", "ضربة الحديد", Color("#F2B544")],
		"interact": [Vector2(1324, 652), Vector2(106, 106), "res://assets/sprites/btv_icon_lantern_v01.png", "تفاعل", Color("#9FE8C8")],
		"potion": [Vector2(1210, 748), Vector2(94, 94), "res://assets/sprites/btv_icon_potion_v01.png", "جرعة", Color("#FF6B5E")],
		"class_skill": [Vector2(1196, 656), Vector2(104, 104), "res://assets/sprites/btv_wpn_shadow_bow_v04.png", "مهارة", Color("#B48CE8")],
		"swap": [Vector2(1204, 636), Vector2(94, 94), "res://assets/sprites/btv_wpn_mirage_spear_v04.png", "تبديل", Color("#B9C4CC")],
		"tome": [Vector2(1498, 486), Vector2(84, 84), "res://assets/sprites/btv_wpn_tome_lightning_v04.png", "كتاب", Color("#6A4A8C")],
		"pet": [Vector2(1498, 394), Vector2(84, 84), "res://assets/sprites/btv_icon_fruit_ash_v01.png", "رفيق", Color("#C47F42")],
		"mount": [Vector2(1498, 302), Vector2(84, 84), "res://assets/sprites/btv_icon_darkwood_v01.png", "مطية", Color("#C47F42")],
		"pause": [Vector2(59, 55), Vector2(62, 62), "res://assets/sprites/btv_icon_map_v01.png", "إيقاف", Color("#C47F42")],
		"save": [Vector2(133, 55), Vector2(62, 62), "res://assets/sprites/btv_icon_bank_v01.png", "حفظ", Color("#C47F42")],
	}
	for id in cluster:
		if touch_buttons.has(id):
			var d: Array = cluster[id]
			_ctl_ornate(touch_buttons[id], d[0], d[1], d[2], d[3], d[4])
	# inventory / skills: jewel pills under the minimap
	if inv_btn_ref:
		_ctl_ornate(inv_btn_ref, Vector2(79, 400), Vector2(88, 72), "res://assets/sprites/btv_icon_inventory_v01.png", "الحقيبة")
	if skills_btn_ref:
		_ctl_ornate(skills_btn_ref, Vector2(183, 400), Vector2(88, 72), "res://assets/sprites/btv_icon_crown_void_v01.png", "المهارات")
	# hotbar: jewel slots bottom-center, icon over label, clear of stick/cluster
	var hot_icons := ["res://assets/sprites/btv_icon_potion_v01.png", "res://assets/sprites/btv_icon_fish_cooked_v01.png", "res://assets/sprites/btv_wpn_tome_lightning_v04.png", "res://assets/sprites/btv_icon_lantern_v01.png"]
	for i in range(hotbar_buttons.size()):
		var b := hotbar_buttons[i] as Button
		b.position = Vector2(582 + i * 112, 794); b.size = Vector2(100, 62)
		b.add_theme_font_size_override("font_size", 15)
		b.add_theme_stylebox_override("normal", _ctl_style(18, Color(0.07, 0.08, 0.11, 0.72), Color("#C47F42"), 2))
		b.add_theme_stylebox_override("pressed", _ctl_style(18, Color(0.48, 0.24, 0.10, 0.92), Color("#F2B544"), 3))
		b.add_theme_stylebox_override("hover", _ctl_style(18, Color(0.16, 0.12, 0.08, 0.85), Color("#F2B544"), 2))
		if not b.text.begins_with("\n"):
			b.text = "\n" + b.text
		var ic := TextureRect.new()
		ic.texture = _tex(hot_icons[i])
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		ic.set_anchors_preset(Control.PRESET_CENTER_TOP)
		ic.offset_left = -16; ic.offset_right = 16; ic.offset_top = 4; ic.offset_bottom = 36
		b.add_child(ic)
	# rebase touch-layout customization on the premium positions
	for id in touch_buttons:
		var b2 := touch_buttons[id] as Button
		fr_touch_base[id] = {"pos": b2.position, "size": b2.size}
	_fr_apply_touch_layout()
	_shot_fixes(layer) # screenshot inspect-fix cycle
	_sc2_fixes(layer) # cycle 2: minimap premium + skills icons
	_ui_fixes(layer) # Lucas UI/HUD/touch/world cleanup (exact spec)
	_map_fixes(layer) # minimap polish: frame/header/arrow/markers/tap-fullscreen
	_pol2_fixes(layer) # quick polish: status VBox/badge/radar/drawer
	_vfq_fixes(layer) # VF quality: big ornate buttons, minimal top HUD
	_mo_fixes(layer) # MASTER overhaul: compact mobile HUD redesign
	_l1_fixes(layer) # L1: phone-readable HUD text, decluttered card


# L1 (v2.6 plan): HUD text readable on a 6-inch phone. Design space is
# 1600x900 mapped to 1080px height on a 2400x1080 phone, so 1 design px
# = 1.2 physical px; at ~440ppi, 12sp ~= 27 design px. Key readouts
# (HP/status/prompt/boss/goal) go to 24-28, secondary labels >=18.
# Stats/materials/seals leave the card for the hero screen (H03 + L1),
# which frees the card height the bigger text needs.
func _l1_fixes(_layer: CanvasLayer) -> void:
	if ctl_hud_backing:
		ctl_hud_backing.position = Vector2(1046, 12); ctl_hud_backing.size = Vector2(542, 104)
	if ctl_hero_portrait:
		ctl_hero_portrait.position = Vector2(1508, 20); ctl_hero_portrait.size = Vector2(68, 68)
	if ctl_hp_bg:
		ctl_hp_bg.position = Vector2(1130, 22); ctl_hp_bg.size = Vector2(366, 32)
	hud_hp_bar.position = Vector2(1132, 24); hud_hp_bar.size = Vector2(362, 28)
	hud_hp_text.position = Vector2(1130, 14); hud_hp_text.size = Vector2(366, 48) # font line-height
	hud_hp_text.add_theme_font_size_override("font_size", 27)
	if ctl_meter_bg:
		ctl_meter_bg.position = Vector2(1130, 62); ctl_meter_bg.size = Vector2(366, 24)
	hud_meter_bar.position = Vector2(1132, 64); hud_meter_bar.size.y = 20
	hud_meter_text.position = Vector2(1130, 63); hud_meter_text.size = Vector2(366, 33) # below HP rect, no overlap
	hud_meter_text.add_theme_font_size_override("font_size", 20)
	if hud_weapon_icon:
		hud_weapon_icon.position = Vector2(1062, 58); hud_weapon_icon.size = Vector2(48, 48)
	if pol2_status_vbox:
		pol2_status_vbox.visible = false # L1: stats/materials on hero screen
	if name_hud_pill:
		name_hud_pill.visible = false # L1: name lives on hero screen title
	if name_hud_label:
		name_hud_label.visible = false
	hud_status.position = Vector2(480, 736); hud_status.size = Vector2(640, 40)
	hud_status.add_theme_font_size_override("font_size", 25)
	if ui_subtitle_scrim:
		ui_subtitle_scrim.position = Vector2(460, 730); ui_subtitle_scrim.size = Vector2(680, 52)
	if prompt_label:
		prompt_label.position = Vector2(500, 688); prompt_label.size = Vector2(600, 40)
		prompt_label.add_theme_font_size_override("font_size", 24)
	if boss_name_label:
		boss_name_label.add_theme_font_size_override("font_size", 26)
	if minimap_label:
		minimap_label.add_theme_font_size_override("font_size", 20)
	if fr_clock_label:
		fr_clock_label.add_theme_font_size_override("font_size", 19)
	for hb in hotbar_buttons:
		var b := hb as Button
		if b and b.has_meta("ui_label"):
			(b.get_meta("ui_label") as Label).add_theme_font_size_override("font_size", 18)
	for id in touch_buttons:
		var tb := touch_buttons[id] as Button
		if tb and tb.has_meta("ctl_label"):
			var lb := tb.get_meta("ctl_label") as Label
			lb.add_theme_font_size_override("font_size", 19 if tb.size.x >= 110.0 else 17)



func _map_fixes(layer: CanvasLayer) -> void:
	# --- bronze/gold rounded frame (matching الحقيبة/المهارات HUD) ---
	if minimap_bg:
		minimap_bg.position = MAP_FRAME_POS
		minimap_bg.size = MAP_FRAME_SIZE
		var fsb := StyleBoxFlat.new()
		fsb.bg_color = Color(0.08, 0.07, 0.06, 0.96)
		fsb.border_color = Color("#B08D57") # dark bronze/gold
		fsb.set_border_width_all(3); fsb.set_corner_radius_all(14)
		fsb.shadow_color = Color(0, 0, 0, 0.65); fsb.shadow_size = 10
		minimap_bg.add_theme_stylebox_override("panel", fsb)
	# --- slim docked header bar with الخريطة inside the frame ---
	map_header = Panel.new()
	map_header.position = MAP_FRAME_POS + Vector2(3, 3)
	map_header.size = Vector2(MAP_FRAME_SIZE.x - 6, 30)
	map_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.16, 0.11, 0.06, 0.98) # dark bronze
	hsb.border_color = Color(0.95, 0.71, 0.27, 0.35); hsb.set_border_width_all(1)
	hsb.corner_radius_top_left = 11; hsb.corner_radius_top_right = 11
	hsb.corner_radius_bottom_left = 4; hsb.corner_radius_bottom_right = 4
	map_header.add_theme_stylebox_override("panel", hsb)
	layer.add_child(map_header)
	map_header_line = Panel.new() # gold rule under the header
	map_header_line.position = MAP_FRAME_POS + Vector2(10, 35)
	map_header_line.size = Vector2(MAP_FRAME_SIZE.x - 20, 2)
	map_header_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lsb := StyleBoxFlat.new(); lsb.bg_color = Color(0.95, 0.71, 0.27, 0.75)
	map_header_line.add_theme_stylebox_override("panel", lsb)
	layer.add_child(map_header_line)
	if minimap_label:
		minimap_label.position = MAP_FRAME_POS + Vector2(0, 4)
		minimap_label.size = Vector2(MAP_FRAME_SIZE.x, 28)
		minimap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		minimap_label.add_theme_font_size_override("font_size", 18)
		layer.move_child(minimap_label, -1)
	if sc2_minimap_pill:
		sc2_minimap_pill.visible = false # header replaces the floating pill
	# --- silhouette/road/water detail layer over the cells ---
	map_detail_tex = _map_make_detail()
	map_detail = TextureRect.new()
	map_detail.texture = map_detail_tex
	map_detail.position = MAP_INNER_POS; map_detail.size = MAP_INNER_SIZE
	map_detail.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_detail.stretch_mode = TextureRect.STRETCH_SCALE
	map_detail.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	map_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(map_detail)
	# W03 minimap fog 18x12 (same revealed data, half resolution)
	map_mini_fog.clear()
	for cy in range(12):
		for cx in range(18):
			var fog := ColorRect.new()
			fog.color = Color("#141210")
			fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
			layer.add_child(fog)
			map_mini_fog.append(fog)
	# --- color-coded landmark/NPC/quest markers ---
	map_markers.clear()
	for lm in _map_landmarks():
		var node := _map_marker(layer, lm[1], 4.5, lm[2] in ["forge", "quest", "bank"])
		map_markers.append({"node": node, "pos": lm[0], "kind": lm[2]})
	map_quest_marker = _map_marker(layer, Color("#FF5DA2"), 6.5, true)
	# --- directional player arrow (replaces the tiny blue square) ---
	map_arrow_outline = Polygon2D.new()
	map_arrow_outline.polygon = PackedVector2Array([Vector2(0, -11), Vector2(7.5, 8), Vector2(0, 4), Vector2(-7.5, 8)])
	map_arrow_outline.color = Color(0.05, 0.04, 0.03, 0.95)
	layer.add_child(map_arrow_outline)
	map_arrow = Polygon2D.new()
	map_arrow.polygon = PackedVector2Array([Vector2(0, -9), Vector2(6, 6.5), Vector2(0, 3), Vector2(-6, 6.5)])
	map_arrow.color = Color("#FFD94D")
	layer.add_child(map_arrow)
	if minimap_hero: minimap_hero.visible = false
	if minimap_hero_ring: minimap_hero_ring.visible = false
	# --- tap the minimap -> fullscreen world map ---
	map_tap_btn = Button.new()
	map_tap_btn.position = MAP_FRAME_POS; map_tap_btn.size = MAP_FRAME_SIZE
	map_tap_btn.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "focus"]:
		map_tap_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	map_tap_btn.pressed.connect(func() -> void: _map_open_full())
	layer.add_child(map_tap_btn)
	_map_build_full(layer)
	_map_tick()


func _map_open_full() -> void:
	if not game_started or service_open or paused:
		return
	map_full_open = true
	play_sfx("map_open")
	_refresh_map_lair_pins() # discovered lairs only
	_w03_refresh_map() # W03 fog/secrets/pins
	if map_full:
		map_full.visible = true
		hud_layer.move_child(map_full, -1)
	_map_tick()


func _map_quest_pos() -> Vector2:
	# P2-4: active world event first; else tracked board goal / claim board.
	if not fr_event.is_empty() and fr_event.has("pos"):
		return fr_event["pos"]
	return _p24_tracker_pos()


func _map_tick() -> void:
	if not map_header or not minimap_bg:
		return
	_w03_tick(0.016) # throttled inside (0.5s)
	var v: bool = minimap_bg.visible and game_started
	var sc := mx_minimap_scale
	# frame + docked header follow 1x/2x/hidden
	minimap_bg.position = MAP_FRAME_POS
	minimap_bg.size = MAP_FRAME_SIZE * Vector2(1.0, 1.0) if sc <= 1.0 else Vector2(176, 109) * sc + Vector2(0, 36)
	map_header.visible = v
	map_header.position = MAP_FRAME_POS + Vector2(3, 3)
	map_header.size = Vector2(176 * sc - 6, 30)
	map_header_line.visible = v
	map_header_line.position = MAP_FRAME_POS + Vector2(10, 35)
	map_header_line.size = Vector2(176 * sc - 20, 2)
	if minimap_label:
		minimap_label.visible = v
		minimap_label.position = MAP_FRAME_POS + Vector2(0, 4)
		minimap_label.size = Vector2(176 * sc, 28)
	if sc2_minimap_pill:
		sc2_minimap_pill.visible = false # header bar replaces floating pill
	if map_detail:
		map_detail.visible = v
		map_detail.position = MAP_INNER_POS
		map_detail.size = MAP_INNER_SIZE * sc
	# parchment overlay + gilt frame hug the map area, not the header
	if sc2_minimap_overlay:
		sc2_minimap_overlay.visible = v
		sc2_minimap_overlay.position = MAP_INNER_POS
		sc2_minimap_overlay.size = MAP_INNER_SIZE * sc
	if sc2_minimap_frame:
		sc2_minimap_frame.visible = v
		sc2_minimap_frame.position = MAP_INNER_POS - Vector2(3, 3)
		sc2_minimap_frame.size = MAP_INNER_SIZE * sc + Vector2(6, 6)
	if map_tap_btn:
		map_tap_btn.visible = v and not map_full_open
		map_tap_btn.position = MAP_FRAME_POS
		map_tap_btn.size = minimap_bg.size
	# W03 minimap fog + pins sync
	# R05: fog cells (216) + pin nodes only change when revealed/pins/scale/
	# visibility change; previously pin Polygon2Ds were freed+recreated and
	# all fog rects repositioned every frame (alloc spike).
	var _mini_key := "%d|%s|%.2f|%s" % [progression.map_revealed.hash(), str(progression.map_pins), sc, str(v)]
	var _mini_dirty := _mini_key != map_mini_cache_key
	if _mini_dirty:
		map_mini_cache_key = _mini_key
	for i in range(map_mini_fog.size() if _mini_dirty else 0):
		var fog := map_mini_fog[i] as ColorRect
		var cx := i % 18
		var cy := i / 18
		fog.visible = v and not (((cy * 2) * 36 + cx * 2) in progression.map_revealed)
		fog.position = MAP_INNER_POS + Vector2(float(cx) * MAP_INNER_SIZE.x * sc / 18.0, float(cy) * MAP_INNER_SIZE.y * sc / 12.0)
		fog.size = Vector2(MAP_INNER_SIZE.x * sc / 18.0 + 1.0, MAP_INNER_SIZE.y * sc / 12.0 + 1.0)
	if _mini_dirty:
		for n in map_mini_dyn:
			if is_instance_valid(n):
				(n as Node).queue_free()
		map_mini_dyn.clear()
	if _mini_dirty and v and hud_layer:
		for p in progression.map_pins:
			var pin := Polygon2D.new()
			pin.polygon = PackedVector2Array([Vector2(0, 6), Vector2(4, -2), Vector2(0, -6), Vector2(-4, -2)])
			pin.color = W03_PIN_COLORS[clampi(int(p[2]), 0, 2)]
			pin.position = _minimap_map(Vector2(float(p[0]), float(p[1])))
			hud_layer.add_child(pin)
			map_mini_dyn.append(pin)
	# landmark markers + pulsing quest target
	for m in map_markers:
		var node := m["node"] as Polygon2D
		node.visible = v and _w03_revealed_at(m["pos"])
		node.position = _minimap_map(m["pos"])
	if map_quest_marker:
		map_quest_marker.visible = v
		map_quest_marker.position = _minimap_map(_map_quest_pos())
		var pulse := 1.0 + 0.25 * sin(Time.get_ticks_msec() / 220.0)
		map_quest_marker.scale = Vector2.ONE * pulse
	# directional arrow replaces the square hero dot
	if minimap_hero: minimap_hero.visible = false
	if minimap_hero_ring: minimap_hero_ring.visible = false
	var arrow_pos := _minimap_map(progression.player_pos)
	var arrow_rot := hero_facing.angle() + PI / 2.0
	for a in [map_arrow_outline, map_arrow]:
		if a:
			a.visible = v
			a.position = arrow_pos
			a.rotation = arrow_rot
	# keep detail/markers/arrow above cells+parchment, tap button on top
	if v and hud_layer and map_tap_btn and map_tap_btn.get_index() != hud_layer.get_child_count() - 1:
		if map_full_open and map_full:
			hud_layer.move_child(map_full, -1)
		else:
			hud_layer.move_child(map_tap_btn, -1)
	if map_full and not map_full_open:
		map_full.visible = false # never leak via bulk HUD show
	# fullscreen arrow/quest follow the player live
	if map_full_open:
		if map_full_arrow:
			map_full_arrow.position = MAP_FULL_INNER.position + _map_world_frac(progression.player_pos) * MAP_FULL_INNER.size
			map_full_arrow.rotation = arrow_rot
		if map_full_quest:
			map_full_quest.position = MAP_FULL_INNER.position + _map_world_frac(_map_quest_pos()) * MAP_FULL_INNER.size
			map_full_quest.scale = Vector2.ONE * (1.0 + 0.25 * sin(Time.get_ticks_msec() / 220.0))


func _bm_physics(delta: float) -> void:
	# track past positions for echo/grasp mechanics
	bm_past_pos.append(progression.player_pos)
	if bm_past_pos.size() > 90: bm_past_pos.pop_front()
	var act := _bm_active()
	var key := String(act[0])
	# zone timers / hits
	var dead: Array = []
	for z in bm_zones:
		z["timer"] = float(z["timer"]) - delta
		var poly := z["poly"] as Polygon2D
		if is_instance_valid(poly):
			poly.color.a = 0.22 + 0.30 * clampf(1.0 - float(z["timer"]), 0.0, 1.0)
		if float(z["timer"]) <= 0.0 and not z["hit"]:
			z["hit"] = true
			var inside := false
			if (z["rect"] as Rect2).size != Vector2.ZERO:
				inside = (z["rect"] as Rect2).has_point(progression.player_pos)
			else:
				var d: Vector2 = progression.player_pos - (z["pos"] as Vector2)
				inside = Vector2(d.x, d.y / 0.72).length() <= float(z["radius"])
			if inside and dodge_timer <= 0.0:
				damage_hero(int(z["dmg"]), 30)
			if is_instance_valid(poly): poly.color.a = 0.55
		if float(z["timer"]) <= -0.35:
			dead.append(z)
	for z2 in dead:
		if is_instance_valid(z2.get("poly")): (z2["poly"] as Polygon2D).queue_free()
		bm_zones.erase(z2)
	if key == "":
		if bm_key != "":
			bm_key = ""
			_bm_clear()
		return
	if key != bm_key:
		bm_key = key
		_p27_fight_begin(key) # P2-7 boss-log timer + drop snapshot
		bm_timer = 3.5
		bm_step = 0
		_bm_clear()
		if not bm_seen.has(key):
			bm_seen[key] = true
			_popup("%s — %s: %s" % [BM_DEFS[key]["name"], BM_DEFS[key]["mech"], BM_DEFS[key]["hint"]])
	# continuous forces
	if key == "qabid" and dodge_timer <= 0.0:
		progression.player_pos = progression.player_pos.move_toward(act[1], 26.0 * delta)
	if key == "balcony" and bm_step > 0 and dodge_timer <= 0.0:
		progression.player_pos += bm_wind_dir * 34.0 * delta
	bm_timer -= delta
	if bm_timer <= 0.0:
		_bm_spawn(key, act[1])
		_bm_punish(key)
		bm_timer = float(BM_DEFS[key]["cd"])


func _cf_family_skill() -> void:
	# One active skill per weapon family, fired by the heavy button at full
	# meter. Shield-break is preserved for every melee family.
	var w := weapon()
	var fam := String(w.get("type", "blunt"))
	cf_last_skill = fam
	if fam == "magic":
		_st_nova() # staff nova
		return
	play_sfx("heavy_strike")
	if bool(settings.get("vibration", true)):
		Input.vibrate_handheld(120)
	_duck_ambience()
	meter = 0.0
	if not _cf_lock_alive():
		_cf_acquire_lock(230.0, 75.0, 0.0)
	_vs_heavy_boss()
	_ra_heavy_boss()
	_rb_heavy_boss()
	_rc_heavy_boss()
	_p2_heavy_tower()
	_fr_heavy_warden()
	if fam == "slashing":
		# Bleed lunge: dash toward lock/facing, then a wide bleed arc.
		var dir := hero_facing
		if _cf_lock_alive():
			dir = (_cf_lock_pos() - progression.player_pos).normalized()
			hero_facing = dir
		var lunge_start := progression.player_pos
		progression.player_pos += dir * 76.0
		progression.player_pos.x = clampf(progression.player_pos.x, WORLD.position.x + 20.0, WORLD.position.x + WORLD.size.x - 20.0)
		progression.player_pos.y = clampf(progression.player_pos.y, WORLD.position.y + 40.0, WORLD.position.y + WORLD.size.y - 20.0)
		_resolve_collision()
		_cf_ring_fx(progression.player_pos, 92.0, Color(0.75, 0.15, 0.15, 0.5))
		_update_hud("اندفاع النزيف!")
		for m in monsters:
			if not m["alive"]:
				continue
			# Arc swept along the lunge path: point-blank targets are not overshot.
			var to: Vector2 = m["pos"] - progression.player_pos
			var to_start: Vector2 = m["pos"] - lunge_start
			var in_arc := to.length() <= 110.0 and (to.length() <= 6.0 or rad_to_deg(absf(hero_facing.angle_to(to.normalized()))) <= 75.0)
			var in_start_arc := to_start.length() <= 110.0 and (to_start.length() <= 6.0 or rad_to_deg(absf(hero_facing.angle_to(to_start.normalized()))) <= 75.0)
			if in_arc or in_start_arc:
				_cf_skill_hit(m, 2.2, "slashing", 60.0)
	elif fam == "piercing":
		# Line thrust: long narrow pierce that poisons everything on the line.
		var dir2 := hero_facing
		if _cf_lock_alive():
			dir2 = (_cf_lock_pos() - progression.player_pos).normalized()
			hero_facing = dir2
		_cf_ring_fx(progression.player_pos + dir2 * 85.0, 60.0, Color(0.35, 0.75, 0.35, 0.5))
		_update_hud("طعنة الخطّ!")
		for m in monsters:
			if not m["alive"]:
				continue
			var rel: Vector2 = m["pos"] - progression.player_pos
			var along := rel.dot(dir2)
			var side := absf(rel.dot(dir2.orthogonal()))
			if along >= 0.0 and along <= 175.0 and side <= 36.0:
				_cf_skill_hit(m, 2.6, "piercing", 60.0)
	else:
		# Blunt shockwave: wide ground ring, stun buildup, shield break.
		_cf_ring_fx(progression.player_pos, 115.0, Color(0.85, 0.70, 0.40, 0.5))
		_update_hud("موجة الصدمة!")
		for m in monsters:
			if m["alive"] and progression.player_pos.distance_to(m["pos"]) <= 115.0 + 18.0:
				_cf_skill_hit(m, 2.5, "blunt", 60.0)


func _p14_setup() -> void:
	p14_done = true
	ui_drawer_open = false # calm default: drawer closed at rest
	if ui_drawer_toggle:
		ui_drawer_toggle.text = "أدوات"
	# Drawer minimap entry: opens the full world map (minimap tap is off
	# at rest so the visible-control count stays at eight).
	p14_drawer_map_btn = _style_btn(Button.new(), 16)
	p14_drawer_map_btn.name = "P14DrawerMap"
	p14_drawer_map_btn.text = "الخريطة"
	p14_drawer_map_btn.visible = false
	p14_drawer_map_btn.pressed.connect(func() -> void:
		ui_drawer_open = false
		_map_open_full())
	hud_layer.add_child(p14_drawer_map_btn)
	# One-time drawer styling: uniform cells, existing icons/labels kept.
	var items := _p14_drawer_items()
	for i in range(items.size()):
		var b := items[i] as Button
		if b == null or not is_instance_valid(b):
			continue
		var center := Vector2(64 + (i % 3) * 90, 400 + (i / 3) * 62)
		if b.has_meta("ctl_icon") or b.has_meta("ctl_label"):
			_mo_btn(b, center, P14_DRAWER_CELL)
		else:
			b.position = center - P14_DRAWER_CELL * 0.5
			b.size = P14_DRAWER_CELL
			b.custom_minimum_size = P14_DRAWER_CELL
			b.add_theme_stylebox_override("normal", _ctl_style(14, Color(0.06, 0.07, 0.10, 0.88), Color(0.77, 0.50, 0.26, 0.85), 2))
			b.add_theme_stylebox_override("pressed", _ctl_style(14, Color(0.48, 0.26, 0.11, 0.95), Color("#FFE9B0"), 2))
			b.add_theme_stylebox_override("hover", _ctl_style(14, Color(0.14, 0.11, 0.08, 0.92), Color("#F2B544"), 2))
		b.visible = false
	for id in ["mount", "pet", "save", "swap"]:
		if touch_buttons.has(id):
			var tb := touch_buttons[id] as Button
			fr_touch_base[id] = {"pos": tb.position, "size": tb.size}
	if ui_drawer_panel:
		var min_idx := hud_layer.get_child_count() - 1
		for it in items:
			if it != null and is_instance_valid(it):
				min_idx = mini(min_idx, (it as Control).get_index())
		hud_layer.move_child(ui_drawer_panel, min_idx) # panel behind ALL drawer buttons
	# Help entry on the title menu (kept in title controls meta so the
	# existing show/hide title flow owns its visibility).
	p14_title_help_btn = _style_btn(Button.new(), 26)
	p14_title_help_btn.name = "P14TitleHelp"
	p14_title_help_btn.text = "المساعدة"
	p14_title_help_btn.position = Vector2(600, 668)
	p14_title_help_btn.size = Vector2(400, 56)
	p14_title_help_btn.pressed.connect(func() -> void: _p14_open_help())
	hud_layer.add_child(p14_title_help_btn)
	if title_panel:
		var ctrls: Array = title_panel.get_meta("controls")
		if not ctrls.has(p14_title_help_btn):
			ctrls.append(p14_title_help_btn)
			title_panel.set_meta("controls", ctrls)
		p14_title_help_btn.visible = title_panel.visible
	# Help entry in pause/settings (top-left inside the panel; the
	# rename button owns the top-right corner).
	p14_pause_help_btn = _style_btn(Button.new(), 18)
	p14_pause_help_btn.name = "P14PauseHelp"
	p14_pause_help_btn.text = "مساعدة"
	p14_pause_help_btn.position = Vector2(446, 48)
	p14_pause_help_btn.size = Vector2(104, 46)
	p14_pause_help_btn.visible = false
	p14_pause_help_btn.pressed.connect(func() -> void: _p14_open_help())
	hud_layer.add_child(p14_pause_help_btn)
	# Help page itself: dim + panel + title/body/close, hidden at rest.
	p14_help_dim = ColorRect.new()
	p14_help_dim.position = Vector2.ZERO
	p14_help_dim.size = Vector2(1600, 900)
	p14_help_dim.color = Color(0.02, 0.02, 0.05, 0.72)
	p14_help_dim.visible = false
	hud_layer.add_child(p14_help_dim)
	p14_help_panel = _make_panel(hud_layer, Vector2(360, 64), Vector2(880, 772))
	p14_help_panel.visible = false
	p14_help_title = _hud_label(hud_layer, Vector2(400, 84), Vector2(800, 52), 36, Color("#F2B544"))
	p14_help_title.text = "المساعدة — التحكم"
	p14_help_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p14_help_title.visible = false
	p14_help_body = _hud_label(hud_layer, Vector2(400, 140), Vector2(800, 608), 19)
	p14_help_body.text = P14_HELP_TEXT
	p14_help_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p14_help_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	p14_help_body.visible = false
	p14_help_close_btn = _style_btn(Button.new(), 24)
	p14_help_close_btn.name = "P14HelpClose"
	p14_help_close_btn.text = "رجوع"
	p14_help_close_btn.position = Vector2(700, 756)
	p14_help_close_btn.size = Vector2(200, 56)
	p14_help_close_btn.visible = false
	p14_help_close_btn.pressed.connect(func() -> void: _p14_close_help())
	hud_layer.add_child(p14_help_close_btn)
	_apply_language()


func _p14_open_help() -> void:
	if not p14_done:
		_p14_setup()
	if tf_playing:
		_tf_skip() # logo never overlays the help page
	p14_help_open = true
	for c in _p14_help_controls():
		if c != null and is_instance_valid(c):
			(c as Control).visible = true
			hud_layer.move_child(c, -1)
	play_sfx("ui_click")


func _p14_tick() -> void:
	if not hud_layer:
		return
	if not p14_done:
		_p14_setup()
	_r07_tick() # R07 credits/licenses entries + screen
	if lt_backing and is_instance_valid(lt_backing):
		lt_backing.size.y = maxf(lt_backing.size.y, 640.0) # room for title help button
	if p14_pause_help_btn:
		p14_pause_help_btn.visible = paused and not p14_help_open and not (name_panel and name_panel.visible)
		if p14_pause_help_btn.visible and pause_panel and p14_pause_help_btn.get_index() < pause_panel.get_index():
			hud_layer.move_child(p14_pause_help_btn, -1)
	if p14_help_open:
		for c in _p14_help_controls():
			if c != null and is_instance_valid(c):
				(c as Control).visible = true
	var hud_on: bool = game_started and not (title_panel and title_panel.visible)
	var drawer_on: bool = hud_on and ui_drawer_open and not paused and not service_open and not p14_help_open and not map_full_open
	# Bonus pill under the minimap (follows 1x/2x/hidden), never a
	# top-center banner competing with the region title.
	var mini_end_y := MAP_FRAME_POS.y
	if minimap_visible and minimap_bg:
		mini_end_y = minimap_bg.position.y + minimap_bg.size.y
	var bonus_y := mini_end_y + 6.0
	if hubfix_bonus_pill and idea_bonus_label:
		hubfix_bonus_pill.position = Vector2(16, bonus_y)
		hubfix_bonus_pill.size = Vector2(232, 34)
		idea_bonus_label.position = Vector2(20, bonus_y + 4)
		idea_bonus_label.size = Vector2(224, 26)
		idea_bonus_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		idea_bonus_label.add_theme_font_size_override("font_size", 14)
		var bonus_on: bool = hud_on and idea_bonus_label.visible
		hubfix_bonus_pill.visible = bonus_on
		if not hud_on:
			idea_bonus_label.visible = false
	# Drawer toggle + panel below the bonus pill.
	if ui_drawer_toggle:
		ui_drawer_toggle.position = Vector2(16, bonus_y + 40)
		ui_drawer_toggle.size = Vector2(112, 48)
		ui_drawer_toggle.visible = hud_on
		ui_drawer_toggle.text = "أدوات (إخفاء)" if ui_drawer_open else "أدوات"
	var panel_pos := Vector2(16, bonus_y + 103)
	if ui_drawer_panel:
		ui_drawer_panel.position = panel_pos
		ui_drawer_panel.size = Vector2(276, 254)
		ui_drawer_panel.visible = drawer_on
	# Drawer contents: uniform grid inside the panel, hidden at rest.
	var items := _p14_drawer_items()
	for i in range(items.size()):
		var b := items[i] as Button
		if b == null or not is_instance_valid(b):
			continue
		b.custom_minimum_size = P14_DRAWER_CELL
		b.position = panel_pos + Vector2(6 + (i % 3) * 90, 6 + (i / 3) * 62)
		b.size = P14_DRAWER_CELL
		b.visible = drawer_on
		if drawer_on:
			b.modulate.a = 1.0
			for child in b.get_children():
				if child is CanvasItem:
					(child as CanvasItem).modulate.a = 1.0
	# Calm rest layout: stick + combat arc + potion + drawer + pause.
	for id in ["attack", "dodge", "heavy", "interact", "class_skill", "pause"]:
		if touch_buttons.has(id):
			(touch_buttons[id] as Button).visible = hud_on
	if touch_buttons.has("tome"):
		(touch_buttons["tome"] as Button).visible = false # كتاب lives in the drawer hotbar slot
	if hotbar_buttons.size() > 0:
		var potion := hotbar_buttons[0] as Button
		potion.position = Vector2(748, 800)
		potion.size = Vector2(104, 52)
		potion.visible = hud_on
	if map_tap_btn:
		map_tap_btn.visible = false # full map opens from the drawer الخريطة button
		map_tap_btn.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _p27_fish_ids() -> Array:
	var out: Array = []
	for id in ITEM_AR:
		if String(id).begins_with("fish_"):
			out.append(String(id))
	return out


func _p27_collection_counts() -> Dictionary:
	var c := {"mob": 0, "fish": 0, "pet": 0, "bossdrop": 0,
		"mob_total": MONSTER_TYPES.size(), "fish_total": _p27_fish_ids().size(),
		"pet_total": P2_PETS.size(), "bossdrop_total": 0}
	var drop_ids := {}
	for key in progression.boss_log:
		for d in progression.boss_log[key].get("drops", []):
			drop_ids[String(d)] = true
	c["bossdrop_total"] = drop_ids.size()
	for k in progression.col_seen:
		var kind := String(k).split(":")[0]
		if c.has(kind):
			c[kind] = int(c[kind]) + 1
	# Owned pets / defeated-mob kills also count even if noted before P2-7.
	for pet in progression.pets_owned:
		if not progression.col_seen.has("pet:" + String(pet)):
			c["pet"] = int(c["pet"]) + 1
	return c


func _p27_fight_begin(key: String) -> void:
	p27_fight_key = key
	p27_fight_start_msec = Time.get_ticks_msec()
	p27_fight_inv = progression.inventory.duplicate()


# --- Tower modifiers ---
func _p27_tower_set_mod(mod_id: String) -> void:
	p27_tower_mod = mod_id if P27_TOWER_MODS.has(mod_id) else ""


func _p27_tower_hp_scale() -> float:
	if p27_tower_mod == "":
		return 1.0
	return float(P27_TOWER_MODS[p27_tower_mod].get("hp", 1.0))


func _p27_daily_claim(idx: int) -> bool:
	if idx < 0 or idx >= progression.daily_goals.size():
		return false
	var g: Dictionary = progression.daily_goals[idx]
	if bool(g.get("claimed", false)) or int(g["have"]) < int(g["need"]):
		return false
	g["claimed"] = true
	progression.daily_done_total += 1
	progression.add_item("seal_fals", int(g["reward"]))
	_popup("هدف اليوم أُتمّ! +%d فلس" % int(g["reward"]))
	play_sfx("board_complete")
	autosave()
	return true


func _p27_open_goals_count() -> int:
	_p27_daily_refresh()
	var n := 0
	for g in progression.daily_goals:
		if not bool(g.get("claimed", false)):
			n += 1
	# Replay goals that stay open after the final boss: collection, boss log,
	# tower modifiers, NG+ cycle.
	var col := _p27_collection_counts()
	if int(col["mob"]) < int(col["mob_total"]):
		n += 1
	if progression.boss_log.size() < BM_DEFS.size():
		n += 1
	if progression.tower_mods_done.size() < P27_TOWER_MODS.size():
		n += 1
	n += 1 # NG+ / next rebirth cycle always open
	return n


func _p27_goals_text() -> String:
	_p27_daily_refresh()
	var col := _p27_collection_counts()
	var lines: Array = []
	lines.append("أهداف اليوم (%s):" % progression.daily_date)
	for g in progression.daily_goals:
		var mark := "أُتمّ" if bool(g.get("claimed", false)) else "%d/%d" % [int(g["have"]), int(g["need"])]
		lines.append("• %s — %s (+%d فلس)" % [String(g.get("text_ar", g["id"])), mark, int(g["reward"])])
	lines.append("")
	lines.append("سجلّ الجمع: وحوش %d/%d · سمك %d/%d · رفقاء %d/%d · غنائم زعماء %d" % [
		int(col["mob"]), int(col["mob_total"]), int(col["fish"]), int(col["fish_total"]),
		int(col["pet"]), int(col["pet_total"]), int(col["bossdrop"])])
	lines.append("سجلّ الزعماء: %d/%d زعيمًا سُجّل" % [progression.boss_log.size(), BM_DEFS.size()])
	for key in BM_DEFS:
		if progression.boss_log.has(key):
			var e: Dictionary = progression.boss_log[key]
			lines.append("• %s — انتصارات %d · أسرع %.0f ثانية · غنائم %d" % [
				String(BM_DEFS[key]["name"]), int(e.get("kills", 0)),
				float(e.get("best_sec", 0.0)), (e.get("drops", []) as Array).size()])
	lines.append("معدِّلات البرج المُتمّة: %d/%d" % [progression.tower_mods_done.size(), P27_TOWER_MODS.size()])
	lines.append("دورة البعث (NG+): %d — أنماط هجوم جديدة كل دورة" % progression.rebirth_cycle)
	return "\n".join(lines)


func _p27_open_goals() -> void:
	_p27_daily_refresh()
	var acts: Array = []
	for i in range(progression.daily_goals.size()):
		var g: Dictionary = progression.daily_goals[i]
		if not bool(g.get("claimed", false)) and int(g["have"]) >= int(g["need"]):
			var idx := i
			acts.append(["استلم مكافأة: %s" % String(g.get("text_ar", g["id"])),
				func() -> void: _p27_daily_claim(idx); _p27_open_goals()])
	acts.append(["الإنجازات (%d/%d)" % [progression.achievements_unlocked.size(), 12], func() -> void: _r04_open_achievements()])
	acts.append(["سجلّ الجمع والزعماء", func() -> void: _p27_open_goals()])
	_vs_open_service("أهداف إعادة اللعب", _p27_goals_text(), acts)


func _r04_open_achievements() -> void:
	_vs_close_service()
	for child in journal_list.get_children(): child.queue_free()
	journal_title.text = "الإنجازات (%d/%d)" % [progression.achievements_unlocked.size(), 12]
	for def in ProgressionData.ACHIEVEMENT_DEFS:
		var done: bool = String(def["id"]) in progression.achievements_unlocked
		var label := Label.new()
		label.text = ("أُتمّ — %s" % String(def["name_ar"])) if done else ("%s — %d/%d" % [String(def["name_ar"]), mini(_r04_progress(String(def["kind"])), int(def["need"])), int(def["need"])])
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.add_theme_font_size_override("font_size", 24)
		label.add_theme_color_override("font_color", Color("#F2B544") if done else Color("#D8D2C4"))
		journal_list.add_child(label)
	journal_panel.visible = true; journal_title.visible = true; journal_scroll.visible = true; journal_close_btn.visible = true
	for node in [journal_panel, journal_title, journal_scroll, journal_close_btn]: hud_layer.move_child(node, -1)
	play_sfx("ui_click")


func _p27_open_tower_mods() -> void:
	var acts: Array = [["بدون معدِّل", func() -> void: _p27_tower_set_mod(""); _vs_close_service(); _p2_tower_enter()]]
	for mod_id in P27_TOWER_MODS:
		var mid := String(mod_id)
		var done := " (أُتمّ)" if mid in progression.tower_mods_done else ""
		acts.append(["%s%s — %s" % [String(P27_TOWER_MODS[mid]["name_ar"]), done, String(P27_TOWER_MODS[mid]["desc_ar"])],
			func() -> void: _p27_tower_set_mod(mid); _vs_close_service(); _p2_tower_enter()])
	_vs_open_service("معدِّلات برج الحجاب", "اختر معدِّلًا لهذا الصعود. الغنيمة تكبر مع الخطر.", acts)


func _p24_open_board(region_id := "") -> void:
	play_sfx("board_open")
	var has_accepted := progression.board.any(func(t): return String(t.get("state", "")) == "accepted")
	if progression.board.is_empty() or (region_id != "" and not has_accepted and String(progression.board[0].get("region", "")) != region_id):
		_vs_board_generate(region_id)
	var board_region := String(progression.board[0].get("region", "valley")) if not progression.board.is_empty() else "valley"
	var acts: Array = []
	for i in range(progression.board.size()):
		var task: Dictionary = progression.board[i]
		var idx := i
		var label := _vs_task_text(task)
		if String(task.get("state", "")) == "offered":
			label = "اقبل: " + label
		elif _vs_task_done(task):
			label = "استلم المكافأة: " + label
		else:
			label = "جارية: " + label
		acts.append([label, func() -> void: _vs_board_action(idx); _vs_open_board(region_id)])
	acts.append(["سجل المهام والمذكرات", func() -> void: _vs_close_service(); _qst_open_journal("active")]) # P2-6
	acts.append(["تخلَّ عن المهام وتجديدها", func() -> void: _vs_board_generate(region_id); _vs_open_board(region_id)])
	_vs_open_service("لوح الهمس — " + _mx_region_name(board_region),
		"مهام %s: صيد وجمع وصنع ونخبة وسراديب وصدى ملك.\nالهدف التالي يظهر في المتتبّع، والعلامة الوردية على الخريطة." % _mx_region_name(board_region), acts)
	_p24_refresh_tracker()


func _p24_tracker_pos() -> Vector2:
	if _qst_tracked_id() != "": # P2-6 tracked story quest wins the marker
		return _qst_tracker_pos()
	var task := _p24_tracker_task()
	if task.is_empty() or _p24_task_done(task):
		return board_pos
	return _p24_task_pos(task)


func _p21_open_service(tid: String, service: String) -> String:
	var town: Dictionary = FR_TOWNS[tid]
	match service:
		"board":
			_vs_open_board()
			return "p21_board_" + tid
		"forge":
			_vs_open_service("مسبك %s" % town["name_ar"], "سندان البلدة جاهز. الترقية والصهر هنا، وخدمة البلدة الخاصة عند أهلها.", [
				["ترقية السلاح الحالي", func() -> void: _vs_upgrade_weapon(); _p21_open_service(tid, "forge")],
				[_sig_forge_label(), func() -> void: _upgrade_signature(); _p21_open_service(tid, "forge")],
				["صهر: ٢ خام إلى سبيكة حديد بارد", func() -> void: _vs_smelt(); _p21_open_service(tid, "forge")],
				["صنع عند السندان", func() -> void: craft_at_anvil(); _p21_open_service(tid, "forge")],
			])
			return "p21_forge_" + tid
		"well":
			_vs_open_service("بئر %s" % town["name_ar"], "ماءٌ بارد وآمن. اشرب، املأ قارورتك، ودع الحرّاس يبعدون الوحوش.", [
				["اشرب واستعد نصف صحتك", func() -> void:
					progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + int(progression.max_hp() * 0.5))
					rb_thirst = 0.0
					_update_hud("شربتَ من بئر %s." % town["name_ar"]); autosave(); _p21_open_service(tid, "well")],
				["املأ قارورة ماء", func() -> void:
					if progression.count("item_water_flask") + progression.count("item_water_flask_big") > 0:
						rb_thirst = 0.0
						_update_hud("قارورتك ممتلئة.")
					else:
						_update_hud("لا قارورة معك.")
					_p21_open_service(tid, "well")],
				["اشترِ قارورة ماء (٣٠ فلسًا)", func() -> void:
					if progression.count("seal_fals") >= 30:
						progression.add_item("seal_fals", -30); progression.add_item("item_water_flask", 1)
						_update_hud("اشتريتَ قارورة ماء."); autosave()
					else:
						_update_hud("أختامك لا تكفي.")
					_p21_open_service(tid, "well")],
			])
			return "p21_well_" + tid
	return ""


func _p21_unique_service(tid: String, idx: int) -> String:
	var def: Dictionary = P21_TOWNS[tid]
	p21_last_unique_service = String(def["service_id"])
	match String(def["service_id"]):
		"lantern_enchanter":
			_p2_open_enchant()
		"caravan_rotating_stock":
			var acts: Array = []
			for entry in _p21_rotating_stock():
				var item := String(entry[0])
				var price := int(entry[1])
				acts.append(["اشترِ %s (%d فلسًا)" % [_item_name(item), price], func() -> void:
					if progression.count("seal_fals") >= price:
						progression.add_item("seal_fals", -price); progression.add_item(item, 1)
						_update_hud("من بضاعة اليوم: %s." % _item_name(item)); autosave()
					else:
						_update_hud("أختامك لا تكفي.")
					_p21_unique_service(tid, idx)])
			_vs_open_service("بضاعة القافلة المتجددة", "تتبدّل البضاعة كل يوم مع وصول قافلة جديدة. بضاعة اليوم ثلاثٌ فقط.", acts)
		"reed_cooking_trainer":
			var cooked := false
			for pair in [["fish_copper", "food_salt_cure"], ["fish_ash", "food_ash_fish"], ["fish_smoke", "food_smoke_fish"]]:
				if progression.count(pair[0]) > 0:
					progression.add_item(pair[0], -1); progression.add_item(pair[1], 1)
					_gain_xp("cooking", 18); cooked = true
					_update_hud("طبختَ %s بإشراف مدرّبة القصب." % _item_name(pair[1]))
					break
			if not cooked:
				_update_hud("أحضر سمكة نيئة وسأعلّمك طبخها.")
			autosave(); _fr_open_town_npc(tid, idx)
		"mine_smithing_trainer":
			if progression.count("mat_frost_iron") >= 1:
				progression.add_item("mat_frost_iron", -1); progression.add_item("mat_cold_iron_bar", 1)
				_gain_xp("smithing", 24)
				_update_hud("درّبك حدّاد المناجم: حديد صقيعي صار سبيكة.")
			else:
				_update_hud("أحضر حديدًا صقيعيًا لدرس الحدادة.")
			autosave(); _fr_open_town_npc(tid, idx)
		"well_guide_water":
			progression.hero_hp = progression.max_hp()
			rb_thirst = 0.0
			if progression.count("item_water_flask") + progression.count("item_water_flask_big") == 0:
				progression.add_item("item_water_flask", 1)
			_update_hud("دليل الآبار ملأ قارورتك ودلّك على ماء الطريق.")
			autosave(); _fr_open_town_npc(tid, idx)
		"void_scribe_memory":
			_vs_close_service()
			_open_journal()
		"tide_salvage_archive":
			var sold := 0
			for item in ["mat_drowned_wood", "mat_tide_ink", "mat_storm_ore"]:
				var n := progression.count(item)
				if n > 0:
					progression.add_item(item, -n)
					sold += n * 28
			if sold > 0:
				progression.add_item("seal_fals", sold)
				_update_hud("أرشيف المدّ اشترى حطامك بـ%d فلسًا." % sold)
			else:
				_update_hud("أحضر خشبًا غارقًا أو حبر مدّ أو خام عاصفة للأرشيف.")
			autosave(); _fr_open_town_npc(tid, idx)
	return p21_last_unique_service


func _qst_boss_defeated_id(key: String) -> String:
	match key:
		"bridge": return "boss_bridge_keeper"
		"proud", "qabid": return "boss_" + key
	if RA_BOSS_DEFS.has(key): return String(RA_BOSS_DEFS[key]["id"])
	if RB_BOSS_DEFS.has(key): return String(RB_BOSS_DEFS[key]["id"])
	if RC_BOSS_DEFS.has(key): return String(RC_BOSS_DEFS[key]["id"])
	if FR_WARDENS.has(key): return String(FR_WARDENS[key]["id"])
	return ""


func _qst_boss_done(key: String) -> bool:
	var bid := _qst_boss_defeated_id(key)
	if bid != "" and bid in progression.defeated_bosses:
		return true
	var log: Dictionary = progression.boss_log.get(key, {})
	return int(log.get("kills", 0)) > 0


func _qst_sync_objective(obj: Dictionary, current: int) -> int:
	# Reactive sync: past deeds count. Returns progress at least `current`.
	var typ := String(obj.get("type", ""))
	var target := String(obj.get("target", ""))
	var need := int(obj.get("need", 1))
	var found := current
	match typ:
		"gather":
			found = maxi(found, mini(progression.count(target), need))
		"craft":
			found = maxi(found, mini(progression.count(target), need))
			if target in progression.crafted_once:
				found = maxi(found, mini(1, need))
		"kill":
			if target == "boss:any":
				# Q1: only seal shards count (wardens/tower give none)
				found = maxi(found, need if progression.seal_shards.size() >= 3 else mini(maxi(0, progression.seal_shards.size() - 1), need))
			elif target.begins_with("boss:"):
				if _qst_boss_done(target.trim_prefix("boss:")):
					found = maxi(found, 1)
			else:
				found = maxi(found, mini(int(progression.kills.get(target, 0)), need))
		"light":
			if target in progression.lit_shrines:
				found = maxi(found, 1)
		"enter":
			if target == region or target == fr_dungeon_active or target in progression.visited_regions:
				found = maxi(found, 1)
			elif FR_DUNGEONS.has(target) and int(progression.mx2_dungeon_clears.get(target, 0)) > 0:
				found = maxi(found, 1)
			elif target == "tower" and (vt_active or progression.tower_best_floor > 0):
				found = maxi(found, 1)
			elif FR_TOWNS.has(target) and _p21_town_at(progression.player_pos) == target:
				found = maxi(found, 1)
	return mini(found, need)


func _qst_accept(qid: String) -> bool:
	play_sfx("quest_accept")
	if _qst_state(qid) != "available":
		return false
	var def := _qst_def(qid)
	var progress: Array = []
	for obj in def.get("objectives", []):
		progress.append(_qst_sync_objective(obj, 0))
	var st := _qst_ensure_state()
	(st["active"] as Dictionary)[qid] = {"progress": progress}
	if String(st.get("tracked", "")) == "" or _qst_state(String(st["tracked"])) != "active":
		st["tracked"] = qid
	_update_hud(_qst_ui("accepted_ar") % _locf(def, "title_ar"))
	play_sfx("board_accept")
	_qst_maybe_complete(qid)
	_p24_refresh_tracker()
	autosave()
	return true


func _qst_track(qid: String) -> bool:
	if _qst_state(qid) != "active":
		return false
	# N05: tapping the tracked quest again untracks — no forced path
	_qst_ensure_state()["tracked"] = "" if _qst_tracked_id() == qid else qid
	_p24_refresh_tracker()
	autosave()
	return true


func _qst_tick() -> void:
	# Inventory/shrine/region sync for craft/gather/light/enter objectives
	# (craft success paths are many; possession is the honest signal).
	if not game_started or title_panel.visible:
		return
	qst_tick_timer -= get_process_delta_time()
	if qst_tick_timer > 0.0:
		return
	qst_tick_timer = 0.5
	_qst_load()
	var st := _qst_ensure_state()
	if not bool(progression.ev_flags.get("qst_hint_seen", false)):
		for q in _qst_all():
			if _qst_state(String(q.get("id", ""))) == "available":
				progression.ev_flags["qst_hint_seen"] = true
				_popup("مهمة جديدة متاحة — افتح دفتر المهام")
				break
	for qid in (st["active"] as Dictionary).keys().duplicate():
		var def := _qst_def(String(qid))
		var entry: Dictionary = (st["active"] as Dictionary).get(qid, {})
		var progress: Array = entry.get("progress", [])
		var objectives: Array = def.get("objectives", [])
		for i in range(mini(progress.size(), objectives.size())):
			progress[i] = _qst_sync_objective(objectives[i], int(progress[i]))
		entry["progress"] = progress
		_qst_maybe_complete(String(qid))


func _qst_npc_exists(npc_id: String) -> bool:
	if npc_id in ["rasif", "qatir", "barbour", "shuaa", "salama", "hajar"]:
		return true
	var parts := npc_id.split(":")
	return parts.size() == 2 and FR_TOWNS.has(parts[0]) and int(parts[1]) >= 0 and int(parts[1]) < (FR_TOWNS[parts[0]]["npcs"] as Array).size()


func _qst_npc_pos(npc_id: String) -> Vector2:
	match npc_id:
		"rasif": return npc_pos
		"qatir": return qatir_pos
		"barbour": return barbour_pos
		"shuaa": return shuaa_pos
		"salama": return rb_npc_desert
		"hajar": return rb_npc_heights
	var parts := npc_id.split(":")
	if parts.size() == 2 and FR_TOWNS.has(parts[0]):
		return _fr_npc_pos(parts[0], int(parts[1]))
	return board_pos


func _qst_objective_pos(obj: Dictionary) -> Vector2:
	var typ := String(obj.get("type", ""))
	var target := String(obj.get("target", ""))
	if typ == "talk":
		return _qst_npc_pos(target)
	if typ == "light" and _mx_all_shrines().has(target):
		return _mx_all_shrines()[target]["pos"]
	if typ == "enter":
		if FR_TOWNS.has(target): return FR_TOWNS[target]["pos"]
		if FR_DUNGEONS.has(target): return FR_DUNGEONS[target]["pos"]
		if target == "tower": return P2_TOWER_DOOR
		if target == "tree": return rc_tree_pos
		var defs := _p24_region_defs()
		if defs.has(target): return defs[target]["anchor"]
	if typ == "kill" and target.begins_with("boss:"):
		var key := target.trim_prefix("boss:")
		if FR_WARDENS.has(key): return FR_WARDENS[key]["pos"]
		if key in ["proud", "qabid"]: return P2_TOWER_DOOR
		for rid in _p24_region_defs():
			var rd: Dictionary = _p24_region_defs()[rid]
			if String(rd.get("boss_id", "")) == _qst_boss_defeated_id(key):
				return rd["boss_pos"]
	var raw: Array = obj.get("pos", [])
	if raw.size() >= 2:
		return Vector2(float(raw[0]), float(raw[1]))
	return board_pos


func _qst_tracker_pos() -> Vector2:
	var qid := _qst_tracked_id()
	if qid == "":
		return board_pos
	var obj: Dictionary = _qst_current_objective(qid)
	return _qst_objective_pos(obj) if not obj.is_empty() else board_pos


func _qst_npc_aftermath(npc_id: String) -> String:
	# Latest boss aftermath for this NPC, once its quest is done or the boss
	# has fallen by any path. Changes NPC lines; never gates anything.
	var line := ""
	for q in _qst_all():
		if String(q.get("chain", "")) != "boss" or String(q.get("npc", "")) != npc_id:
			continue
		if _qst_state(String(q["id"])) == "completed" or _qst_boss_done(String(q.get("boss", ""))):
			line = _locf(q, "npc_aftermath_ar")
	return line.replace("{hero}", progression.hero_name)


func _qst_quest_text(q: Dictionary) -> String:
	var qid := String(q["id"])
	var state: String = _qst_state(qid)
	var state_ar: String = {"available": _qst_ui("available_ar"), "active": _qst_ui("active_state_ar"),
		"completed": _qst_ui("completed_ar"), "locked": _qst_ui("locked_ar")}.get(state, state)
	var lines: Array = ["%s  [%s]" % [_locf(q, "title_ar"), state_ar], _locf(q, "body_ar")]
	var progress: Array = _qst_progress(qid)
	var objectives: Array = q.get("objectives", [])
	for i in range(objectives.size()):
		var have: int = int(progress[i]) if i < progress.size() else (int(objectives[i].get("need", 1)) if state == "completed" else 0)
		lines.append("%s: %s (%d/%d)" % [_qst_ui("objective_ar"), _locf(objectives[i], "text_ar"), have, int(objectives[i].get("need", 1))])
	lines.append("%s: %s" % [_qst_ui("reward_ar"), _locf(q.get("reward", {}) as Dictionary, "text_ar")])
	return "\n".join(lines)


func _qst_filter_match(q: Dictionary, filter: String) -> bool:
	var chain := String(q.get("chain", ""))
	match filter:
		"story": return false # N05 chronicle: no objectives, no markers
		"all": return true
		"main": return chain == "main"
		"region": return chain.begins_with("region_")
		"side": return chain == "side"
		"boss": return chain == "boss"
		"active": return _qst_state(String(q["id"])) in ["active", "available"]
	return true


# ---- N05 journal: what happened / what changed, no forcing markers ----
func _n05_story_lines() -> Array:
	var lines: Array = []
	var bosses: Array = progression.defeated_bosses
	var deaths := int(narrative.memory.get("deaths", 0))
	if bosses.is_empty() and deaths == 0 and progression.seal_shards.is_empty():
		return [_tr("حكايتك لم تُكتب بعد يا %s. الطرق كلها مفتوحة، والقصة تتبعك لا العكس.", "Your story is not written yet, %s. Every road is open, and the story follows you, not the opposite.") % progression.hero_name]
	lines.append(_tr("— ما حدث —", "— What Happened —"))
	for bid in bosses:
		var name_ar := _boss_name_loc(String(bid))
		if name_ar == "": continue
		var line := _tr("سقط %s", "%s fell") % name_ar
		var cls := String((narrative.memory.get("boss_kill_class", {}) as Dictionary).get(String(bid), ""))
		if cls != "" and progression.CLASS_DEFS.has(cls):
			line += _tr(" بيد %s", " by the %s hand") % _locf(progression.CLASS_DEFS[cls], "name_ar")
		var fell := int((narrative.memory.get("deaths_by_boss", {}) as Dictionary).get(String(bid), 0))
		if fell > 0:
			line += _tr("، بعد أن وقعتَ أمامه %d مرّات", ", after you fell before him %d times") % fell
		lines.append(line + ".")
	if not progression.seal_shards.is_empty():
		lines.append(_tr("قطع الختم في يدك: %d من ٦. أيّ ثلاث تفتح العرش.", "Seal shards in your hand: %d of 6. Any three open the throne.") % progression.seal_shards.size())
	if deaths == 0:
		lines.append(_tr("لم تسقط قطّ. من لا يسقط، لا يعرف أين الأرض.", "You never fell. Whoever never falls does not know where the ground is."))
	elif deaths >= 10:
		lines.append(_tr("عدتَ من الرماد %d مرّات، وما زلتَ تمشي.", "You returned from the ash %d times, and you still walk.") % deaths)
	else:
		lines.append(_tr("سقطتَ وقمتَ %d مرّات.", "You fell and rose %d times.") % deaths)
	if progression.lw_mercy >= 20:
		lines.append(_tr("اسمك يمشي قبلك طيّبًا؛ الناس يذكرون رحمتك.", "Your name walks before you, kindly; people remember your mercy."))
	elif progression.lw_mercy <= -20:
		lines.append(_tr("الناس يغلقون أبوابهم حين تقترب؛ قسوتك تسبقك.", "People close their doors when you approach; your harshness goes before you."))
	var helped: Array = narrative.memory.get("helped", [])
	if not helped.is_empty():
		lines.append(_tr("مددتَ يدك لـ%d من أهل هذا العالم.", "You lent your hand to %d of this world\u2019s people.") % helped.size())
	var completed: int = (_qst_ensure_state()["completed"] as Array).size()
	if completed > 0:
		lines.append(_tr("أتممتَ %d من مهام أهل المَارِج.", "You completed %d of the quests of the people of al-Marij.") % completed)
	lines.append(_tr("— ما تغيّر —", "— What Changed —"))
	for st in N04_STORIES:
		var sid := String(st["id"])
		var step := _n04_step(sid)
		if step == 0: continue
		if step < 3:
			lines.append(_tr("%s: حكاية %s بدأت ولم تنتهِ.", "%s: the story of %s began and has not ended.") % [_locf(st, "region_ar"), _locf(st, "npc_ar")])
		else:
			var ch := _n04_choice(sid)
			lines.append("%s: %s" % [_locf(st, "region_ar"), _locf(st, ch + "_callback_ar").replace("{hero}", progression.hero_name)])
	if progression.first_choice_title != "":
		lines.append(_tr("لقبك الأول الذي لا يتغيّر: %s.", "Your first title, which never changes: %s.") % _title_loc(progression.first_choice_title))
	if progression.rebirth_cycle > 0:
		lines.append(_tr("دورة البعث %d: العالم نسي، وأنت تذكّر.", "Rebirth cycle %d: the world forgot, and you remember.") % progression.rebirth_cycle)
	if progression.resealed:
		lines.append(_tr("أغلقتَ الحِجاب من الداخل، ومشيتَ نحو بيتك وذاكرتك كاملة.", "You closed the Veil from within, and walked toward your home with your memory whole."))
	elif progression.endgame_path == "STEADFAST":
		lines.append(_tr("رفضتَ الثمرة، وأرض البوار مفتوحة للثابت وحده.", "You refused the fruit, and the Land of Ruin is open to the Steadfast alone."))
	return lines

func _qst_open_journal(filter := "active") -> bool:
	if journal_panel == null or not _qst_load():
		return false
	qst_filter = filter
	for child in journal_list.get_children():
		child.queue_free()
	var completed: int = (_qst_ensure_state()["completed"] as Array).size()
	journal_title.text = "%s  (%d/%d)" % [_qst_ui("title_ar"), completed, _qst_all().size()]
	var filters := HBoxContainer.new()
	filters.layout_direction = Control.LAYOUT_DIRECTION_LTR
	filters.add_theme_constant_override("separation", 8)
	for pair in [["story", _tr("حكايتي", "My Story")], ["active", _qst_ui("active_ar")], ["main", _qst_ui("main_ar")], ["region", _qst_ui("region_ar")],
			["side", _qst_ui("side_ar")], ["boss", _qst_ui("boss_ar")], ["all", _qst_ui("all_ar")]]:
		var fid := String(pair[0])
		var b := _style_btn(Button.new(), 20)
		b.text = String(pair[1])
		b.custom_minimum_size = Vector2(118, 48)
		b.pressed.connect(func() -> void: _qst_open_journal(fid))
		filters.add_child(b)
	journal_list.add_child(filters)
	if filter == "story":
		for line in _n05_story_lines():
			var sl := Label.new()
			sl.text = String(line)
			sl.custom_minimum_size = Vector2(756, 0)
			sl.layout_direction = Control.LAYOUT_DIRECTION_LTR
			sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sl.add_theme_font_size_override("font_size", 23)
			sl.add_theme_color_override("font_color", Color("#F2E28A") if String(line).begins_with("—") else Color("#D8D2C4"))
			journal_list.add_child(sl)
	var head := Label.new()
	head.text = _qst_ui("quests_ar")
	head.custom_minimum_size = Vector2(756, 44)
	head.layout_direction = Control.LAYOUT_DIRECTION_LTR
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.add_theme_font_size_override("font_size", 28)
	head.add_theme_color_override("font_color", Color("#F2B544"))
	journal_list.add_child(head)
	for q in _qst_all():
		if not _qst_filter_match(q, filter):
			continue
		var qid := String(q["id"])
		var label := Label.new()
		label.text = _qst_quest_text(q)
		label.custom_minimum_size = Vector2(756, 0)
		label.layout_direction = Control.LAYOUT_DIRECTION_LTR
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 22)
		label.add_theme_color_override("font_color", Color("#D8D2C4"))
		journal_list.add_child(label)
		var state: String = _qst_state(qid)
		if state in ["available", "active"]:
			var row := HBoxContainer.new()
			row.layout_direction = Control.LAYOUT_DIRECTION_LTR
			row.alignment = BoxContainer.ALIGNMENT_END
			var b := _style_btn(Button.new(), 20)
			b.custom_minimum_size = Vector2(220, 48)
			if state == "available":
				b.text = _qst_ui("accept_ar")
				b.pressed.connect(func() -> void: _qst_accept(qid); _qst_open_journal(qst_filter))
			else:
				b.text = _qst_ui("tracked_ar") if _qst_tracked_id() == qid else _qst_ui("track_ar")
				b.pressed.connect(func() -> void: _qst_track(qid); _qst_open_journal(qst_filter))
			row.add_child(b)
			journal_list.add_child(row)
	for line in _lair_journal_lines():
		var ll := Label.new()
		ll.text = String(line)
		ll.custom_minimum_size = Vector2(756, 0)
		ll.layout_direction = Control.LAYOUT_DIRECTION_LTR
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ll.add_theme_font_size_override("font_size", 21)
		ll.add_theme_color_override("font_color", Color("#D8D2C4"))
		journal_list.add_child(ll)
	var mem_head := Label.new()
	mem_head.text = _qst_ui("memories_ar")
	mem_head.custom_minimum_size = Vector2(756, 44)
	mem_head.layout_direction = Control.LAYOUT_DIRECTION_LTR
	mem_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	mem_head.add_theme_font_size_override("font_size", 28)
	mem_head.add_theme_color_override("font_color", Color("#F2B544"))
	journal_list.add_child(mem_head)
	var entries := _journal_entries()
	if entries.is_empty():
		var empty := Label.new()
		empty.text = _journal_text("empty_ar")
		empty.custom_minimum_size = Vector2(756, 60)
		empty.layout_direction = Control.LAYOUT_DIRECTION_LTR
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_font_size_override("font_size", 24)
		empty.add_theme_color_override("font_color", Color("#D8D2C4"))
		journal_list.add_child(empty)
	for entry in entries:
		var label := Label.new()
		label.text = _locf(entry, "title_ar") + "\n" + _locf(entry, "text_ar")
		label.custom_minimum_size = Vector2(756, 0)
		label.layout_direction = Control.LAYOUT_DIRECTION_LTR
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 23)
		label.add_theme_color_override("font_color", Color("#D8D2C4"))
		journal_list.add_child(label)
	journal_scroll.scroll_vertical = 0
	journal_panel.visible = true
	journal_title.visible = true
	journal_scroll.visible = true
	journal_close_btn.visible = true
	for node in [journal_panel, journal_title, journal_scroll, journal_close_btn]:
		hud_layer.move_child(node, -1)
	play_sfx("ui_click")
	return true


