extends "res://scripts/systems/jinn_world.gd"

## Beyond the Veil — load/start/continue/pause/back flow.
## P3-5 module split: part of one inheritance chain (state_data -> ... -> save_title_flow -> main.gd).
## Shared state lives in state_data.gd; callees are always in this or an earlier file.




func _sync_boss_portrait() -> void:
	_polish_ceremony_tick()
	_shot_tick() # screenshot-cycle menu dim (per-frame, cheap)
	_ui_tick() # UI cleanup: drawer/potion/opacity (per-frame, cheap)
	_map_tick() # minimap polish sync (per-frame, cheap)
	_qp_tick() # Qatir 3/4 top-down perspective fix (once)
	_vf2_tick() # VF2-study hub atmosphere (once + pool flicker)
	_vf3_tick() # VF3 worn paths/shrine/braziers/fog/panels
	_idea_tick() # agent-brainstorm best set (2026-12-29)
	_vfq_tick() # VF quality match: complete chars, top-down mobs, vegetation
	_vr_tick() # visual repair both screenshots (2026-12-29)
	_mo_tick() # master overhaul world/HUD sync
	_fa_tick() # fight animations: combo/heavy/dodge/hurt/death, feet grounded
	_sf_tick() # sprite-forge audit upgrade
	_fx_tick() # _fx_ hook: fix-remaining A (framing/messages/loot/tower/controls/fog)
	_hubfix_tick() # hub screenshot fixes: icons/stalls/seam/NPC/shadows/crab
	_p14_tick() # P1-4 calm HUD + drawer + help page
	_qst_tick() # P2-6 quest sync (craft/gather/light/enter)
	_p24_tick() # P2-4 quest tracker + craft progress
	_lt_tick() # live title background: hub world behind menu
	_name_tick() # _name_: Arabic character naming UI + HUD name pill
	_intro_tick() # _intro_: story cinematic before new game + replay
	_tf_tick() # _tf_: TYPHON dragon fire logo animation
	_fxc_tick() # town houses/collision + doorsteps (once)
	_p21_tick() # P2-1 rebuilt towns: buildings/services/guards/safe zones
	_cf_tick(get_process_delta_time()) # P1-5 combat feel
	_h03_tick() # H03: combat HUD = health/meter/potions/boss/buttons only
	_a4_music_tick(get_process_delta_time()) # A4: combat up / dialogue duck
	if not boss_portrait or not boss_bar:
		return
	var show := boss_bar.visible and game_started
	if ctl_boss_frame: ctl_boss_frame.visible = show
	boss_portrait.visible = show
	if show and boss_name_label and boss_name_label.text != boss_portrait_key:
		boss_portrait_key = boss_name_label.text
		var p := _boss_portrait_path(boss_portrait_key)
		boss_portrait.texture = _tex(p) if p != "" and ResourceLoader.exists(p) else null
		boss_portrait.visible = boss_portrait.texture != null


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	hud_layer = layer
	add_child(layer)
	var hud_backing := Panel.new()
	hud_backing.position = Vector2(936, 10); hud_backing.size = Vector2(620, 238)
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.07, 0.08, 0.10, 0.82)
	hsb.border_color = Color(0.77, 0.50, 0.26, 0.55); hsb.set_border_width_all(1); hsb.set_corner_radius_all(12)
	hud_backing.add_theme_stylebox_override("panel", hsb)
	layer.add_child(hud_backing); ctl_hud_backing = hud_backing
	# HP + meter top-right (RTL) with heart icon
	var heart := TextureRect.new(); heart.texture = _tex("res://assets/sprites/btv_icon_heart_v01.png")
	heart.position = Vector2(1504, 16); heart.size = Vector2(40, 40)
	heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	heart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; layer.add_child(heart); ctl_heart = heart
	var hp_bg := ColorRect.new(); hp_bg.position = Vector2(1064, 22); hp_bg.size = Vector2(424, 28)
	hp_bg.color = Color("#1B1E24"); layer.add_child(hp_bg); ctl_hp_bg = hp_bg
	hud_hp_bar = ColorRect.new(); hud_hp_bar.position = Vector2(1066, 24); hud_hp_bar.size = Vector2(420, 24)
	hud_hp_bar.color = Color("#C0392B"); layer.add_child(hud_hp_bar)
	hud_hp_text = _hud_label(layer, Vector2(1064, 20), Vector2(424, 32), 22)
	hud_hp_text.layout_direction = Control.LAYOUT_DIRECTION_LTR
	hud_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var m_bg := ColorRect.new(); m_bg.position = Vector2(1064, 58); m_bg.size = Vector2(424, 18)
	m_bg.color = Color("#1B1E24"); layer.add_child(m_bg); ctl_meter_bg = m_bg
	hud_meter_bar = ColorRect.new(); hud_meter_bar.position = Vector2(1066, 60); hud_meter_bar.size = Vector2(0, 14)
	hud_meter_bar.color = Color("#B9C4CC"); layer.add_child(hud_meter_bar)
	hud_meter_text = _hud_label(layer, Vector2(952, 50), Vector2(104, 32), 18, Color("#B9C4CC"))
	hud_inv = _hud_label(layer, Vector2(952, 130), Vector2(588, 62), 20)
	hud_status = _hud_label(layer, Vector2(952, 198), Vector2(588, 38), 20, Color("#F2B544"))
	# inventory icons row (top-right under meter)
	var icon_defs := [["mat_cold_iron_ore", "ore"], ["mat_ash_wood", "wood"], ["seal_fals", "seal_fals"], ["item_potion", "potion"], ["mat_ember_heart", "shard"]]
	var ix := 1500.0
	for def in icon_defs:
		var tr := TextureRect.new(); tr.texture = _tex("res://assets/sprites/btv_jinn_fals.png" if def[0] == "seal_fals" else "res://assets/sprites/btv_icon_%s_v01.png" % def[1])
		tr.position = Vector2(ix, 84); tr.size = Vector2(40, 40)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; layer.add_child(tr)
		var cl := _hud_label(layer, Vector2(ix - 48, 86), Vector2(44, 36), 22)
		cl.layout_direction = Control.LAYOUT_DIRECTION_LTR
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		icon_labels[def[0]] = cl; ctl_icon_row.append([tr, cl])
		ix -= 98.0
	hud_region_bg = Panel.new()
	hud_region_bg.position = Vector2(500, 104); hud_region_bg.size = Vector2(600, 76)
	var rsb := StyleBoxFlat.new()
	rsb.bg_color = Color(0.05, 0.06, 0.08, 0.78)
	rsb.border_color = Color(0.44, 0.78, 0.91, 0.65); rsb.set_border_width_all(1); rsb.set_corner_radius_all(14)
	hud_region_bg.add_theme_stylebox_override("panel", rsb)
	layer.add_child(hud_region_bg)
	hud_region = _hud_label(layer, Vector2(440, 112), Vector2(720, 60), 44, Color("#FFFFFF"))
	hud_region.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_region.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	hud_region.add_theme_constant_override("outline_size", 10)
	hud_region.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	hud_region.add_theme_constant_override("shadow_offset_x", 2)
	hud_region.add_theme_constant_override("shadow_offset_y", 2)
	popup_label = _hud_label(layer, Vector2(440, 300), Vector2(720, 40), 24, Color("#6FC7E8"))
	popup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label = _hud_label(layer, Vector2(500, 642), Vector2(600, 40), 22, Color("#F2B544"))
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for ol in [popup_label, prompt_label, hud_status]:
		ol.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		ol.add_theme_constant_override("outline_size", 6)
	dialogue_box = _make_panel(layer, Vector2(300, 686), Vector2(1000, 88)); dialogue_box.visible = false
	var dlg_portrait := TextureRect.new(); dlg_portrait.texture = _tex("res://assets/ui/portrait_rasif_framed_v04.png")
	dlg_portrait.position = Vector2(1212, 692); dlg_portrait.size = Vector2(76, 76)
	dlg_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; dlg_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	dlg_portrait.visible = false; layer.add_child(dlg_portrait); dialogue_portrait = dlg_portrait
	var hero_portrait := TextureRect.new(); hero_portrait.texture = _tex("res://assets/ui/portrait_hero_framed_v04.png")
	hero_portrait.position = Vector2(944, 16); hero_portrait.size = Vector2(104, 104)
	hero_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; hero_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	layer.add_child(hero_portrait); ctl_hero_portrait = hero_portrait
	hud_weapon_icon = TextureRect.new(); hud_weapon_icon.texture = _tex(_weapon_icon_path(progression.equipped_weapon))
	hud_weapon_icon.position = Vector2(944, 122); hud_weapon_icon.size = Vector2(64, 64)
	hud_weapon_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; hud_weapon_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hud_weapon_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; layer.add_child(hud_weapon_icon)
	dialogue_label = _hud_label(layer, Vector2(330, 700), Vector2(940, 64), 23, Color("#D8D2C4"))
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_label.visible = false
	memory_card = _make_panel(layer, Vector2(400, 260), Vector2(800, 300)); memory_card.visible = false
	memory_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	memory_label = _hud_label(layer, Vector2(450, 290), Vector2(700, 250), 24)
	memory_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	memory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	memory_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	memory_label.visible = false
	_build_pause(layer)
	_build_journal(layer)
	_build_title(layer)
	# touch controls: thumbstick bottom-left (designer sprites), buttons bottom-right
	var base := TextureRect.new(); base.texture = _tex("res://assets/sprites/btv_ui_thumbstick_base_v01.png")
	base.position = stick_base - Vector2(64, 64); base.size = Vector2(128, 128)
	base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; layer.add_child(base); ctl_stick_base_rect = base
	stick_knob_poly = TextureRect.new(); stick_knob_poly.texture = _tex("res://assets/sprites/btv_ui_thumbstick_knob_v01.png")
	stick_knob_poly.position = stick_base - stick_knob_poly.size * 0.5; stick_knob_poly.size = Vector2(64, 64)
	stick_knob_poly.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; layer.add_child(stick_knob_poly)
	touch_buttons["attack"] = _touch_button(layer, "هجوم", Vector2(1400, 712), func(v: bool) -> void: touch_attack = v)
	touch_buttons["interact"] = _touch_button(layer, "تفاعل", Vector2(1240, 712), func(v: bool) -> void: touch_interact = v)
	var dodge_btn := _style_btn(Button.new()); dodge_btn.text = "تفادي"; dodge_btn.position = Vector2(1400, 600); dodge_btn.size = Vector2(144, 96)
	dodge_btn.pressed.connect(func() -> void: try_dodge()); layer.add_child(dodge_btn); touch_buttons["dodge"] = dodge_btn
	heavy_btn = _style_btn(Button.new(), 20); heavy_btn.text = "ضربة الحديد"; heavy_btn.position = Vector2(1240, 600); heavy_btn.size = Vector2(144, 96)
	heavy_btn.pressed.connect(func() -> void: try_heavy()); layer.add_child(heavy_btn); touch_buttons["heavy"] = heavy_btn
	var potion_btn := _style_btn(Button.new()); potion_btn.text = "جرعة"; potion_btn.position = Vector2(1240, 500); potion_btn.size = Vector2(144, 84)
	potion_btn.pressed.connect(func() -> void: use_potion()); layer.add_child(potion_btn); touch_buttons["potion"] = potion_btn
	var swap_btn := _style_btn(Button.new(), 20); swap_btn.text = "تبديل السلاح"; swap_btn.position = Vector2(1400, 500); swap_btn.size = Vector2(144, 84)
	swap_btn.pressed.connect(func() -> void: swap_weapon()); layer.add_child(swap_btn); touch_buttons["swap"] = swap_btn
	var pause_btn := _style_btn(Button.new()); pause_btn.text = "إيقاف"; pause_btn.position = Vector2(24, 16); pause_btn.size = Vector2(110, 60)
	pause_btn.pressed.connect(func() -> void: toggle_pause(true)); layer.add_child(pause_btn); touch_buttons["pause"] = pause_btn
	var save_btn := _style_btn(Button.new()); save_btn.text = "حفظ"; save_btn.position = Vector2(24, 84); save_btn.size = Vector2(110, 60)
	save_btn.pressed.connect(func() -> void: save_game()); layer.add_child(save_btn); touch_buttons["save"] = save_btn
	_vs_build_hud(layer)
	_mx_build_hud(layer)
	_fr_build_hud(layer)
	_ctl_premium_layout(layer)
	_build_exit_confirm(layer)
	_collect_hud_controls(layer)


func _clear_stick() -> void:
	stick_active = false
	stick_touch_index = -1
	stick_vector = Vector2.ZERO
	if stick_knob_poly and is_instance_valid(stick_knob_poly):
		stick_knob_poly.position = stick_base - stick_knob_poly.size * 0.5


func _set_hud_visible(v: bool) -> void:
	for c in hud_controls:
		(c as Control).visible = v
	_apply_minimap_visibility(v)
	if hud_region:
		hud_region.visible = v and region_title_timer > 0.0
	if hud_region_bg:
		hud_region_bg.visible = v and region_title_timer > 0.0
		hud_region_bg.modulate.a = hud_region.modulate.a if hud_region else 1.0
	if fr_edit_banner:
		fr_edit_banner.visible = v and fr_edit_mode
	if fr_edit_done:
		fr_edit_done.visible = v and fr_edit_mode
	if fr_event_banner:
		fr_event_banner.visible = v and not fr_event.is_empty()
	if fr_event_marker:
		fr_event_marker.visible = v and not fr_event.is_empty()
	# Premium layout: service panel + boss bar never leak into normal HUD.
	if service_panel:
		var svc := v and service_open
		service_panel.visible = svc
		if service_title: service_title.visible = svc
		if service_body: service_body.visible = svc
	if boss_bar and not v:
		boss_bar.visible = false
		if boss_bar_bg: boss_bar_bg.visible = false
		if boss_name_label: boss_name_label.visible = false
		if boss_portrait: boss_portrait.visible = false
		if ctl_boss_frame: ctl_boss_frame.visible = false
	if not v:
		dialogue_box.visible = false
		dialogue_label.visible = false
		memory_card.visible = false
		memory_label.visible = false
		touch_attack = false
		touch_interact = false
		_clear_stick()


func _build_pause(layer: CanvasLayer) -> void:
	pause_panel = _make_panel(layer, Vector2(430, 36), Vector2(740, 828)); pause_panel.visible = false
	var title := _hud_label(layer, Vector2(500, 52), Vector2(600, 50), 34)
	title.text = "إيقاف مؤقت — الإعدادات"; title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.visible = false; pause_panel.set_meta("label", title)
	var rows := [["master", "الصوت العام"], ["music", "الموسيقى"], ["sfx", "المؤثرات"], ["ambience", "الأجواء"]]
	var y := 122.0
	for row in rows:
		var l := _hud_label(layer, Vector2(900, y), Vector2(220, 36), 22); l.text = row[1]; l.visible = false
		var sl := HSlider.new(); sl.min_value = 0.0; sl.max_value = 1.0; sl.step = 0.05
		sl.position = Vector2(500, y + 4); sl.size = Vector2(360, 32); sl.visible = false
		sl.value = float(settings[row[0]])
		var key: String = row[0]
		sl.value_changed.connect(func(v: float) -> void: settings[key] = v; _apply_settings(); _save_settings())
		layer.add_child(sl)
		setting_controls[key] = sl; setting_controls[key + "_label"] = l
		y += 48.0
	for row_i in range(2):
		var row: Array = [["mute", "كتم الصوت"], ["vibration", "الاهتزاز"]][row_i]
		var cb := CheckBox.new(); cb.text = row[1]
		cb.position = Vector2(910 if row_i == 0 else 690, y); cb.size = Vector2(210, 46)
		cb.layout_direction = Control.LAYOUT_DIRECTION_LTR
		cb.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		cb.add_theme_font_size_override("font_size", 24); cb.visible = false
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			cb.add_theme_color_override(state, Color("#FFFFFF"))
		cb.add_theme_icon_override("checked", _checkbox_icon(true))
		cb.add_theme_icon_override("unchecked", _checkbox_icon(false))
		cb.add_theme_icon_override("checked_disabled", _checkbox_icon(true))
		cb.add_theme_icon_override("unchecked_disabled", _checkbox_icon(false))
		var cbsb := StyleBoxFlat.new(); cbsb.bg_color = Color(0.16, 0.15, 0.14, 0.95)
		cbsb.border_color = Color("#C47F42"); cbsb.set_border_width_all(2); cbsb.set_corner_radius_all(10)
		cb.add_theme_stylebox_override("normal", cbsb)
		cb.add_theme_stylebox_override("hover", cbsb)
		cb.add_theme_stylebox_override("pressed", cbsb)
		cb.add_theme_stylebox_override("focus", cbsb)
		cb.button_pressed = bool(settings[row[0]])
		var key2: String = row[0]
		cb.toggled.connect(func(v: bool) -> void: settings[key2] = v; _apply_settings(); _save_settings())
		layer.add_child(cb)
		setting_controls[key2] = cb
	var lang_btn := _style_btn(Button.new(), 20)
	lang_btn.position = Vector2(470, y); lang_btn.size = Vector2(210, 46); lang_btn.visible = false
	lang_btn.pressed.connect(func() -> void: settings["language"] = "ar" if _lang() == "en" else "en"; _save_settings(); _apply_language())
	layer.add_child(lang_btn)
	setting_controls["language"] = lang_btn
	y += 52.0
	# FPS choice is visible in the main Settings panel (title + pause),
	# not buried in Graphics: exactly 30 or 60, saved and applied at once.
	var fps_label := _hud_label(layer, Vector2(900, y + 4), Vector2(220, 40), 22)
	fps_label.text = "معدل الإطارات"; fps_label.visible = false
	setting_controls["fps_label"] = fps_label
	var fps_group := ButtonGroup.new()
	for fps_i in range(2):
		var fps_value: int = [30, 60][fps_i]
		var fps_btn := _style_btn(Button.new(), 22)
		fps_btn.text = "%d إطارًا" % fps_value
		fps_btn.position = Vector2(500 + fps_i * 190, y); fps_btn.size = Vector2(180, 48)
		fps_btn.toggle_mode = true; fps_btn.button_group = fps_group; fps_btn.visible = false
		fps_btn.add_theme_color_override("font_pressed_color", Color("#F2B544"))
		fps_btn.set_pressed_no_signal(_fps_cap_value() == fps_value)
		var fps_handler := func(v: bool, chosen_fps: int) -> void:
			if v:
				settings["fps_cap"] = chosen_fps
				_apply_settings(); _save_settings(); _fps_refresh_buttons()
		fps_btn.toggled.connect(fps_handler.bind(fps_value))
		layer.add_child(fps_btn)
		setting_controls["fps_%d" % fps_value] = fps_btn
	y += 56.0
	var btns := [["متابعة", func() -> void: toggle_pause(false)],
		["حفظ", func() -> void: save_game()],
		["تحميل", func() -> void: load_game(); toggle_pause(false)],
		["تبديل السلاح", func() -> void: swap_weapon()],
		["القائمة الرئيسية", func() -> void: toggle_pause(false); _show_title()],
		["خروج", func() -> void: _show_exit_confirm()]]
	for bdef in btns:
		var b := _style_btn(Button.new()); b.text = bdef[0]
		b.position = Vector2(610, y); b.size = Vector2(380, 48); b.visible = false
		b.pressed.connect(bdef[1]); layer.add_child(b)
		setting_controls["btn_" + bdef[0]] = b
		y += 56.0
	var fr_btns := [["رسوم", func() -> void: _fr_open_graphics()], ["لمس", func() -> void: _fr_open_touch_settings()], ["مذكرات", func() -> void: _open_journal()], ["أهداف", func() -> void: _p27_open_goals()], ["البطل", func() -> void: toggle_pause(false); _hero_screen()], ["هروب لمقام", func() -> void: _fr_escape_to_shrine()], ["وصول", func() -> void: _r01_open_accessibility()]]
	for i in range(fr_btns.size()):
		var fb := _style_btn(Button.new(), 20); fb.text = fr_btns[i][0]
		fb.position = Vector2(392 + i * 118, 758); fb.size = Vector2(112, 52); fb.visible = false
		fb.pressed.connect(fr_btns[i][1]); layer.add_child(fb)
		setting_controls["btn_journal" if i == 2 else ("btn_goals" if i == 3 else ("btn_hero" if i == 4 else (("btn_fr_" if i == 5 else "fr_") + fr_btns[i][0])))] = fb


func _build_title(layer: CanvasLayer) -> void:
	title_panel = _make_panel(layer, Vector2(0, 0), Vector2(1600, 900))
	var t := _hud_label(layer, Vector2(300, 170), Vector2(1000, 90), 72, Color("#D8D2C4"))
	t.text = "ما وراء الحِجاب"; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sub := _hud_label(layer, Vector2(300, 275), Vector2(1000, 50), 26, Color("#6FC7E8"))
	sub.text = "القصة تتبع اللاعب، لا العكس"; sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	continue_btn = _style_btn(Button.new(), 30); continue_btn.text = "متابعة"
	continue_btn.position = Vector2(600, 400); continue_btn.size = Vector2(400, 72)
	continue_btn.pressed.connect(func() -> void: continue_game()); layer.add_child(continue_btn)
	var new_btn := _style_btn(Button.new(), 30); new_btn.text = "لعبة جديدة"
	new_btn.position = Vector2(600, 492); new_btn.size = Vector2(400, 72)
	new_btn.pressed.connect(func() -> void: _vrisk_new_game_pressed()); layer.add_child(new_btn) # _name_: Arabic name entry first
	var set_btn := _style_btn(Button.new(), 30); set_btn.text = "الإعدادات"
	set_btn.position = Vector2(600, 584); set_btn.size = Vector2(400, 72)
	set_btn.pressed.connect(func() -> void: toggle_pause(true, true)); layer.add_child(set_btn)
	title_panel.set_meta("controls", [t, sub, continue_btn, new_btn, set_btn])
	title_panel.set_meta("r02_title", [t, sub, continue_btn, new_btn, set_btn])
	_apply_language()


func interact() -> String:
	var fr := _fr_interact()
	if fr != "":
		return fr
	var p2 := _p2_interact()
	if p2 != "":
		return p2
	if fishing_state != "" or progression.player_pos.distance_to(pool_pos) <= 90.0:
		var vs_first := _vs_interact()
		if vs_first != "":
			return vs_first
	var v02 := _v02_interact()
	if v02 != "":
		return v02
	var mx := _mx_interact()
	if mx != "":
		return mx
	var rc := _rc_interact()
	if rc != "":
		return rc
	var rb := _rb_interact()
	if rb != "":
		return rb
	var ra := _ra_interact()
	if ra != "":
		return ra
	var vs := _vs_interact()
	if vs != "":
		return vs
	# Playtest fix: nearest-interactable wins in the Rasif/flame overlap.
	var _npc_d := progression.player_pos.distance_to(npc_pos)
	var _flame_d := progression.player_pos.distance_to(flame_pos)
	if _npc_d <= 56.0 + 16.0 and not (_flame_d <= INTERACT_RANGE and _flame_d < _npc_d):
		play_sfx("ui_click")
		var line := rasif_line()
		_narrative_trigger("first_npc_talk")
		_qst_event("talk", "rasif", 1) # P2-6 quest talk
		dialogue_label.text = line
		dialogue_box.visible = true
		dialogue_label.visible = true
		dialogue_portrait.visible = true
		dialogue_timer = 6.0
		return line
	if progression.ash_pile_seals > 0 and progression.player_pos.distance_to(progression.ash_pile_pos) <= INTERACT_RANGE:
		var got := progression.ash_pile_seals
		progression.add_item("seal_fals", got)
		play_sfx("pickup")
		progression.ash_pile_seals = 0
		ash_pile_poly.visible = false
		_update_hud("استعدتَ %d أختام من رمادك." % got)
		return "ash_pile"
	if progression.player_pos.distance_to(flame_pos) <= INTERACT_RANGE:
		play_sfx("pickup")
		if progression.hero_hp < progression.max_hp():
			progression.hero_hp = progression.max_hp()
			_update_hud("جلستَ قرب اللهب الأزرق. عادت صحتك كاملة.")
			return "rest"
		if progression.count("seal_fals") >= 10:
			progression.add_item("seal_fals", -10)
			progression.add_item("item_potion", 1)
			_update_hud("اشتريتَ جرعة شفاء بعشرة فلوس ختم.")
			autosave()
			return "potion_bought"
		_update_hud("صحتك كاملة. الجرعة بعشرة فلوس ختم.")
		return "rest"
	if progression.player_pos.distance_to(anvil_pos) <= INTERACT_RANGE:
		return craft_at_anvil()
	var n := nearest_node()
	if not n.is_empty():
		return strike_node(n)
	_update_hud("لا شيء قريبًا.")
	return ""


func load_game(path := SAVE_PATH) -> bool:
	var parsed := _read_save(path)
	if parsed.is_empty():
		parsed = _read_save(path + ".old") # R06 forced close between renames
	if parsed.is_empty():
		parsed = _read_save(SAVE_BACKUP_PATH) # corrupt/future main -> valid backup
	if parsed.is_empty():
		parsed = _read_save(SAVE_BACKUP_PATH + "2")
	if parsed.is_empty():
		_update_hud("لا يوجد حفظ صالح لهذه النسخة.")
		return false
	# Fresh objects: no stale fields from the previous run can survive a load.
	progression = ProgressionData.new()
	narrative = NarrativeData.new()
	progression.from_dict(parsed.get("progression", {}))
	narrative.from_dict(parsed.get("narrative", {}))
	_n04_refresh_results() # N04 visible results survive Continue
	_r04_check(true) # R04 retroactive silent
	meter = 0.0
	attack_timer = 0.0; attack_flash = 0.0; dodge_timer = 0.0; dodge_cooldown = 0.0
	heavy_windup = -1.0; hero_dead = false
	_td_clear_drops()
	_fx_dismiss_dialogue()
	fx_dlg_queue.clear(); fx_dlg_current = ""
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos
	camera.reset_smoothing()
	_vs_boss_reset()
	_vs_close_service()
	ash_pile_poly.position = progression.ash_pile_pos - Vector2(32, 28)
	ash_pile_poly.visible = progression.ash_pile_seals > 0
	region = _mx_region_at(progression.player_pos)
	_fr_on_load()
	_ra_boss_reset_all()
	_rb_boss_reset_all()
	_rc_boss_reset_all()
	_set_ambience(region, true)
	play_sfx("ui_click")
	_update_hud("حُمّلت اللعبة.")
	return true



# ---------- title / settings / pause / autosave (Hajar fixes) ----------
func _show_title() -> void:
	game_started = false
	_set_hud_visible(false)
	title_panel.visible = true
	if hud_layer:
		hud_layer.move_child(title_panel, -1)
		for c in title_panel.get_meta("controls"):
			hud_layer.move_child(c, -1)
	for c in title_panel.get_meta("controls"):
		(c as Control).visible = true
	continue_btn.disabled = not _vrisk_has_any_save() or (_read_save(SAVE_PATH).is_empty() and _read_save(SAVE_PATH + ".old").is_empty() and _read_save(SAVE_BACKUP_PATH).is_empty() and _read_save(SAVE_BACKUP_PATH + "2").is_empty())


func _reset_world_state() -> void:
	# Playtest Bug 2: fresh game must reset world, not only progression.
	for m in monsters:
		var t: Dictionary = MONSTER_TYPES[m["type"]]
		m["hp"] = int(float(t["hp"]) * float(m.get("hp_mult", 1.0))); m["max_hp"] = m["hp"]; m["shield"] = int(t["shield"])
		m["pos"] = m["spawn"]; m["alive"] = true; m["state"] = "idle"
		m["timer"] = 0.0; m["cooldown"] = 0.0; m["respawn"] = 0.0
		m["stun"] = 0.0; m["stun_immune"] = 0.0; m["stagger"] = 0.0; m["flash"] = 0.0
		m["buildup"] = {"blunt": 0.0, "slashing": 0.0, "piercing": 0.0}
		m["poison_stacks"] = 0; m["poison_timer"] = 0.0; m["poison_tick"] = 0.0
		m["elem_buildup"] = {}; m["elem_status"] = {}
		_sync_monster(m)
	for n in nodes:
		n["depleted"] = false; n["respawn"] = 0.0
		n["strikes_left"] = int(NODE_TYPES[n["type"]]["strikes"])
		(n["poly"] as Sprite2D).modulate.a = 1.0
		(n["poly"] as Sprite2D).visible = true
	for pr in projectiles:
		_release_proj_sprite(pr.get("poly"))
	projectiles.clear()
	attack_timer = 0.0; attack_flash = 0.0; dodge_timer = 0.0; dodge_cooldown = 0.0
	heavy_windup = -1.0; hero_dead = false; shield_hint_shown = false
	ra_hero_poison = 0.0; rc_strikes.clear(); bm_zones.clear() # F2 no status carry-over into fresh start
	heavy_tutorial_shown = false; heavy_tutorial_timer = 0.0 # P0-5 fresh game re-teaches
	if heavy_tutorial_card: heavy_tutorial_card.visible = false
	_v01_reset()
	p2_mounted = false
	if vt_active:
		_p2_tower_cleanup_floor()
		vt_active = false; vt_floor = 0
	_vs_boss_reset()
	_ra_boss_reset_all(); _rb_boss_reset_all(); _rc_boss_reset_all()
	_vs_close_service()


func start_new_game(hero_name := "") -> void:
	progression = ProgressionData.new()
	if hero_name != "":
		progression.hero_name = hero_name # _name_: validated Arabic name from entry panel
	narrative = NarrativeData.new()
	meter = 0.0
	region = "hub"
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos
	camera.reset_smoothing()
	ash_pile_poly.visible = false
	_td_clear_drops()
	_reset_world_state()
	_n04_refresh_results() # hide previous run's N04 results
	_fr_on_load()
	_hide_title()
	game_started = true
	_v01_start()
	_set_hud_visible(true)
	_set_ambience("hub", true)
	_show_region("عَتَبَة الرَّماد")
	_fx_awakening() # _fx_ hook: one-shot, narrative-seen, autosaved below
	autosave()


func continue_game() -> void:
	if load_game():
		_hide_title()
		game_started = true
		_set_hud_visible(true)
		_show_region(_mx_region_name(region))


func toggle_pause(show: bool, from_title := false) -> void:
	play_sfx("ui_click")
	if not show:
		_close_journal()
	if show:
		_clear_stick()
		settings_only = from_title or not game_started
	paused = show
	if show:
		_fps_refresh_buttons()
	pause_panel.modulate.a = 1.0
	pause_panel.visible = show
	var pause_title := pause_panel.get_meta("label") as Label
	_apply_language()
	pause_title.visible = show
	for k in setting_controls:
		var ctl := setting_controls[k] as Control
		# From title: pure settings only — sliders, checkboxes, back. No save/load/quit/swap/menu.
		ctl.visible = show and (not settings_only or not String(k).begins_with("btn_") or k == "btn_متابعة")
	if setting_controls.has("btn_متابعة"):
		(setting_controls["btn_متابعة"] as Button).text = _tr("رجوع", "Back") if settings_only else _tr("متابعة", "Resume")
	if show and hud_layer:
		hud_layer.move_child(pause_panel, -1)
		hud_layer.move_child(pause_panel.get_meta("label"), -1)
		for k in setting_controls:
			hud_layer.move_child(setting_controls[k], -1)
	if show and not settings_only:
		autosave()
	if not show and settings_only:
		settings_only = false
		if not game_started:
			_show_title()


func _handle_back(source := "direct") -> void:
	# One Back press unwinds exactly one layer; exit always needs confirmation.
	if not vrisk_boot_ready:
		return # loading: never exit or stack panels mid-boot
	if source != "direct":
		# Android/emulators may deliver one press twice: WM go-back
		# notification and a KEY_BACK/Escape key event. Dedupe only that
		# cross-source pair; rapid same-source presses still unwind layers.
		var now_msec := Time.get_ticks_msec()
		if back_last_source != "" and back_last_source != source and now_msec - back_last_msec < 400:
			return
		back_last_source = source
		back_last_msec = now_msec
	if r07_open: # R07: Back closes credits first, stays in pause/title
		_r07_close_credits()
		return
	if p14_help_open: # P1-4: Back closes help first, stays in pause/title
		_p14_close_help()
		return
	if tf_playing and not game_started:
		_tf_skip()
		return
	if vrisk_warn_panel and vrisk_warn_panel.visible:
		_vrisk_hide_overwrite_warning()
		return
	if intro_playing: # _intro_: Back skips cinematic
		_intro_finish()
		return
	if name_panel and name_panel.visible: # _name_: Back closes name entry first
		_name_close()
		return
	if exit_confirm_panel and exit_confirm_panel.visible:
		_hide_exit_confirm()
		return
	if journal_panel and journal_panel.visible:
		_close_journal()
		return
	if map_full_open:
		_map_close_full()
		return
	if dialogue_box and dialogue_box.visible:
		_fx_dismiss_dialogue()
		return
	if service_open:
		_vs_close_service()
		return
	if paused:
		toggle_pause(false) # settings-from-title returns to title; in-game resumes
		return
	if game_started and not (title_panel and title_panel.visible):
		toggle_pause(true)
		return
	_show_exit_confirm()


func _save_settings() -> void:
	_vrisk_write_atomic(SETTINGS_PATH, JSON.stringify(settings)) # R06 same atomic path as saves


func _fr_build_hud(layer: CanvasLayer) -> void:
	# P3-4: live title replaces key art (Lucas override) and fr_title_art is always
	# hidden, so do not load/decode the 670KB texture at boot; excluded from export.
	if true:
		fr_title_art = TextureRect.new()
		fr_title_art.position = Vector2.ZERO; fr_title_art.size = Vector2(1600, 900)
		fr_title_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fr_title_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		fr_title_art.modulate = Color(0.82, 0.82, 0.88, 1.0)
		layer.add_child(fr_title_art)
		var ctrls: Array = title_panel.get_meta("controls")
		ctrls.insert(0, fr_title_art)
		title_panel.set_meta("controls", ctrls)
	# Day/night overlay + clock + event banner/marker (collected as HUD).
	fr_day_overlay = ColorRect.new()
	fr_day_overlay.position = Vector2.ZERO; fr_day_overlay.size = Vector2(1600, 900)
	fr_day_overlay.color = Color(0.02, 0.04, 0.12, 0.0)
	fr_day_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fr_day_overlay)
	fr_clock_label = _hud_label(layer, Vector2(700, 8), Vector2(200, 34), 20, Color("#F2B544"))
	fr_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fr_event_banner = _hud_label(layer, Vector2(500, 44), Vector2(600, 38), 22, Color("#F2B544"))
	fr_event_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fr_event_banner.visible = false
	fr_event_marker = _hud_label(layer, Vector2(24, 130), Vector2(224, 26), 18, Color("#F2B544"))
	fr_event_marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fr_event_marker.visible = false
	# First-class touch buttons: mount / pet / tome.
	var mount_btn = _style_btn(Button.new(), 19); mount_btn.text = "مطية"
	mount_btn.position = Vector2(1080, 712); mount_btn.size = Vector2(132, 96)
	mount_btn.pressed.connect(func() -> void: _p2_toggle_mount()); layer.add_child(mount_btn)
	touch_buttons["mount"] = mount_btn
	var pet_btn = _style_btn(Button.new(), 19); pet_btn.text = "رفيق"
	pet_btn.position = Vector2(1080, 600); pet_btn.size = Vector2(132, 84)
	pet_btn.pressed.connect(func() -> void: _p2_open_companions()); layer.add_child(pet_btn)
	touch_buttons["pet"] = pet_btn
	var tome_btn = _style_btn(Button.new(), 19); tome_btn.text = "كتاب"
	tome_btn.position = Vector2(1080, 500); tome_btn.size = Vector2(132, 84)
	tome_btn.pressed.connect(func() -> void: _st_cycle_tome()); layer.add_child(tome_btn)
	touch_buttons["tome"] = tome_btn
	var class_btn = _style_btn(Button.new(), 19); class_btn.text = "مهارة"
	class_btn.position = Vector2(1144, 604); class_btn.size = Vector2(104, 104)
	class_btn.pressed.connect(func() -> void: try_class_skill()); layer.add_child(class_btn)
	touch_buttons["class_skill"] = class_btn
	# Touch-layout edit banner + done (not HUD-collected; toggled explicitly).
	fr_edit_banner = _hud_label(layer, Vector2(400, 18), Vector2(800, 44), 26, Color("#F2B544"))
	fr_edit_banner.text = "حرّك الأزرار بإصبعك — تُحفظ تلقائيًا"
	fr_edit_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fr_edit_banner.visible = false
	fr_edit_done = _style_btn(Button.new(), 24); fr_edit_done.text = "تمّ"
	fr_edit_done.position = Vector2(700, 70); fr_edit_done.size = Vector2(200, 60)
	fr_edit_done.visible = false
	fr_edit_done.pressed.connect(func() -> void: _fr_set_edit_mode(false))
	layer.add_child(fr_edit_done)
	_fr_capture_touch_base()
	_fr_apply_touch_layout()
	_fr_update_daynight(0.0)


func _fr_capture_touch_base() -> void:
	fr_touch_base.clear()
	for id in touch_buttons:
		var b = touch_buttons[id] as Button
		fr_touch_base[id] = {"pos": b.position, "size": b.size}
		var bid = String(id)
		b.gui_input.connect(func(event: InputEvent) -> void: _fr_touch_gui_input(bid, event))


func _fr_touch_gui_input(id: String, event: InputEvent) -> void:
	if not fr_edit_mode:
		return
	var b = touch_buttons[id] as Button
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		b.position = _p07_clamp_design_pos(b.position + (event as InputEventMouseMotion).relative / maxf(p07_hud_scale, 0.001), b.size) # P0-7 real safe area
		_fr_store_touch_pos(id)
	elif event is InputEventScreenDrag:
		b.position = _p07_clamp_design_pos(b.position + (event as InputEventScreenDrag).relative / maxf(p07_hud_scale, 0.001), b.size) # P0-7 real safe area
		_fr_store_touch_pos(id)


func _fr_store_touch_pos(id: String) -> void:
	var b = touch_buttons[id] as Button
	var layout: Dictionary = settings.get("touch_layout", {})
	layout[id] = [clampf((b.position.x + b.size.x * 0.5) / 1600.0, 0.03, 0.97), clampf((b.position.y + b.size.y * 0.5) / 900.0, 0.04, 0.96)]
	settings["touch_layout"] = layout
	settings["touch_preset"] = "custom"
	_save_settings()


func _fr_touch_preset(preset: String) -> void:
	settings["touch_preset"] = preset
	var layout = {}
	if preset == "one_hand_right":
		layout = {"attack": [0.90, 0.78], "interact": [0.78, 0.82], "dodge": [0.90, 0.60], "heavy": [0.78, 0.62], "potion": [0.90, 0.44], "swap": [0.78, 0.44], "mount": [0.66, 0.82], "pet": [0.66, 0.64], "tome": [0.66, 0.46]}
	elif preset == "one_hand_left":
		layout = {"attack": [0.10, 0.78], "interact": [0.22, 0.82], "dodge": [0.10, 0.60], "heavy": [0.22, 0.62], "potion": [0.10, 0.44], "swap": [0.22, 0.44], "mount": [0.34, 0.82], "pet": [0.34, 0.64], "tome": [0.34, 0.46]}
	elif preset == "tablet":
		settings["touch_scale"] = 1.15
	settings["touch_layout"] = layout
	_save_settings()
	_fr_apply_touch_layout()


func _fr_set_edit_mode(on: bool) -> void:
	fr_edit_mode = on
	if fr_edit_banner: fr_edit_banner.visible = on
	if fr_edit_done: fr_edit_done.visible = on
	if on:
		_vs_close_service()
		if paused:
			toggle_pause(false)
		if not game_started:
			_hide_title()
		_set_hud_visible(true)
		if hud_layer:
			hud_layer.move_child(fr_edit_banner, -1)
			hud_layer.move_child(fr_edit_done, -1)
	else:
		_save_settings()
		if not game_started:
			_show_title()
		_update_hud("حُفظ تخطيط اللمس.")


func _fr_open_touch_settings() -> void:
	_vs_open_service("تخطيط أزرار اللمس", "اسحب الأزرار في وضع التحرير. الحجم %.0f%% · الشفافية %.0f%% · عصا %s" % [float(settings.get("touch_scale", 1.0)) * 100.0, float(settings.get("touch_opacity", 1.0)) * 100.0, "عائمة" if bool(settings.get("floating_stick", false)) else "ثابتة"], [
		["تحرير مواضع الأزرار", func() -> void: _fr_set_edit_mode(true)],
		["يد واحدة — يمين", func() -> void: _fr_touch_preset("one_hand_right"); _fr_open_touch_settings()],
		["يد واحدة — يسار", func() -> void: _fr_touch_preset("one_hand_left"); _fr_open_touch_settings()],
		["لوحيّ / افتراضيّ", func() -> void: _fr_touch_preset("tablet"); _fr_open_touch_settings()],
		["حجم الأزرار +", func() -> void: settings["touch_scale"] = clampf(float(settings.get("touch_scale", 1.0)) + 0.1, 0.6, 1.8); _save_settings(); _fr_apply_touch_layout(); _fr_open_touch_settings()],
		["حجم الأزرار -", func() -> void: settings["touch_scale"] = clampf(float(settings.get("touch_scale", 1.0)) - 0.1, 0.6, 1.8); _save_settings(); _fr_apply_touch_layout(); _fr_open_touch_settings()],
		["الشفافية +/-", func() -> void: settings["touch_opacity"] = 0.55 if float(settings.get("touch_opacity", 1.0)) > 0.8 else 1.0; _save_settings(); _fr_apply_touch_layout(); _fr_open_touch_settings()],
		["عصا عائمة / ثابتة", func() -> void: settings["floating_stick"] = not bool(settings.get("floating_stick", false)); _save_settings(); _fr_open_touch_settings()],
	])


func _fr_open_graphics() -> void:
	_vs_open_service("إعدادات الرسوم", "الجودة: %s · إطارات: %s · مقياس: %.2f\nجسيمات: %s · ظلال: %s · اهتزاز شاشة: %s · أرقام ضرر: %s" % [
		String(settings.get("quality", "high")), str(_fps_cap_value()),
		float(settings.get("resolution_scale", 1.0)), "نعم" if bool(settings.get("particles", true)) else "لا",
		"نعم" if bool(settings.get("shadows", true)) else "لا", "نعم" if bool(settings.get("screen_shake", true)) else "لا",
		"نعم" if bool(settings.get("damage_numbers", true)) else "لا"], [
		["الجودة: منخفضة/متوسطة/عالية", func() -> void:
			var q = String(settings.get("quality", "high"))
			settings["quality"] = "medium" if q == "low" else ("high" if q == "medium" else "low")
			_apply_settings(); _save_settings(); _fr_open_graphics()],
		["معدل الإطارات: 30 / 60", func() -> void:
			settings["fps_cap"] = 60 if _fps_cap_value() == 30 else 30
			_apply_settings(); _save_settings(); _fps_refresh_buttons(); _fr_open_graphics()],
		["مقياس الدقة +/-", func() -> void:
			settings["resolution_scale"] = 0.75 if float(settings.get("resolution_scale", 1.0)) > 0.9 else (1.0 if float(settings.get("resolution_scale", 1.0)) < 0.9 else 1.25)
			_apply_settings(); _save_settings(); _fr_open_graphics()],
		["الجسيمات", func() -> void: settings["particles"] = not bool(settings.get("particles", true)); _apply_settings(); _save_settings(); _fr_open_graphics()],
		["الظلال", func() -> void: settings["shadows"] = not bool(settings.get("shadows", true)); _apply_settings(); _save_settings(); _fr_open_graphics()],
		["اهتزاز الشاشة", func() -> void: settings["screen_shake"] = not bool(settings.get("screen_shake", true)); _save_settings(); _fr_open_graphics()],
		["أرقام الضرر", func() -> void: settings["damage_numbers"] = not bool(settings.get("damage_numbers", true)); _save_settings(); _fr_open_graphics()],
		["حجم النص +/-", func() -> void:
			settings["text_scale"] = 1.15 if float(settings.get("text_scale", 1.0)) < 1.1 else 1.0
			_apply_settings(); _save_settings(); _fr_open_graphics()],
	])


func _r01_open_accessibility() -> void:
	var diff_ar := "القصة (ضرر النصف)" if String(settings.get("difficulty", "normal")) == "story" else "عادية"
	_vs_open_service("إمكانية الوصول", "حجم النص %.0f%% · الصعوبة: %s\nالتحذيرات بشكل وحافة، لا باللون وحده." % [float(settings.get("text_scale", 1.0)) * 100.0, diff_ar], [
		["حجم النص: عادي/كبير/أكبر", func() -> void:
			var ts := float(settings.get("text_scale", 1.0))
			settings["text_scale"] = 1.15 if ts < 1.1 else (1.3 if ts < 1.25 else 1.0)
			_apply_settings(); _save_settings(); _r01_open_accessibility()],
		["الصعوبة: عادية / قصة", func() -> void:
			settings["difficulty"] = "normal" if String(settings.get("difficulty", "normal")) == "story" else "story"
			_save_settings(); _r01_open_accessibility()],
		["تحرير مواضع الأزرار", func() -> void: _fr_open_touch_settings()],
		["اهتزاز الشاشة", func() -> void: settings["screen_shake"] = not bool(settings.get("screen_shake", true)); _save_settings(); _r01_open_accessibility()],
		["الاهتزاز", func() -> void: settings["vibration"] = not bool(settings.get("vibration", true)); _save_settings(); _r01_open_accessibility()],
		["أرقام الضرر", func() -> void: settings["damage_numbers"] = not bool(settings.get("damage_numbers", true)); _save_settings(); _r01_open_accessibility()],
	])


func _fr_interact() -> String:
	var pos = progression.player_pos
	if not fr_event.is_empty() and pos.distance_to(fr_event["pos"]) <= 110.0:
		_fr_open_event()
		return "fr_event_" + String(fr_event["id"])
	for key in fr_weak_objects:
		if fr_warden_active == key:
			for o in fr_weak_objects[key]:
				if not o["lit"] and pos.distance_to(o["pos"]) <= 90.0:
					return _fr_trigger_weakness(key, o)
	var c := _fr_nearest_candidate(pos)
	if c.is_empty():
		return ""
	match String(c["kind"]):
		"secret":
			var id := String(c["id"])
			progression.mx2_secret_loot.append(id)
			var parts: Array = []
			for item in FR_SECRETS[id]["loot"]:
				progression.add_item(item, int(FR_SECRETS[id]["loot"][item]))
				parts.append("%s ×%d" % [ITEM_AR.get(item, item), int(FR_SECRETS[id]["loot"][item])])
			(fr_secret_sprites[id] as Sprite2D).visible = false
			play_sfx("shard_pickup")
			_update_hud("وجدتَ %s: %s" % [FR_SECRETS[id]["name_ar"], "، ".join(parts)])
			autosave()
			return "fr_secret_" + id
		"shrine":
			_fr_open_shrine(String(c["id"]))
			return "fr_shrine_" + String(c["id"])
		"dungeon":
			var did := String(c["id"])
			_fr_dungeon_enter(did)
			return "fr_dungeon_" + did
		"dungeon_gate":
			if not fr_dungeon_exit_unlocked:
				return _p22_locked_gate()
			_fr_dungeon_exit()
			return "fr_dungeon_exit"
		"dungeon_chest":
			return _p22_chest()
		"town":
			_fr_open_town_npc(String(c["id"]), int(c["idx"]))
			return "fr_town_" + String(c["id"])
		"p21_service":
			return _p21_open_service(String(c["id"]), String(c["service"]))
		"p21_guard":
			return _p21_open_guard(String(c["id"]), int(c["idx"]))
		"lair_door":
			return _lair_try_door(String(c["id"]))
		"lair_mural", "lair_tool", "lair_side", "lair_exit", "lair_use_tool":
			return _lair_interact(String(c["kind"]))
	return ""


func _fr_escape_to_shrine() -> bool:
	var all = _mx_all_shrines()
	var best = "hub"; var best_d := 1e18
	for id in all:
		if id == "hub" or id in progression.lit_shrines:
			var d = progression.player_pos.distance_squared_to(all[id]["pos"])
			if d < best_d:
				best_d = d; best = id
	if fr_dungeon_active != "":
		return _p22_emergency_escape() # P2-2: dungeon emergency escape is always free
	if progression.count("seal_fals") < 50 and best != "hub":
		_update_hud("الهروب إلى مقام يحتاج ٥٠ فلسًا.")
		return false
	if best != "hub":
		progression.add_item("seal_fals", -50)
	toggle_pause(false)
	_p22_cleanup() # P2-2 pause escape always leaves a dungeon
	_lair_cleanup()
	return _mx_travel(best) if best != "hub" else _fr_travel_hub()


func _name_build() -> void:
	name_done = true
	name_dim = ColorRect.new()
	name_dim.position = Vector2.ZERO; name_dim.size = Vector2(1600, 900)
	name_dim.color = Color(0.02, 0.02, 0.05, 0.72)
	name_dim.visible = false
	hud_layer.add_child(name_dim)
	name_panel = _make_panel(hud_layer, Vector2(440, 190), Vector2(720, 520))
	name_panel.visible = false
	name_title = _hud_label(hud_layer, Vector2(480, 226), Vector2(640, 60), 40, Color("#F2B544"))
	name_title.text = "ما اسمك أيها الحدّاد؟"
	name_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_title.visible = false
	var hint := _hud_label(hud_layer, Vector2(480, 292), Vector2(640, 64), 21, Color("#B9C4CC"))
	hint.text = "اكتب اسمك بالحروف العربية فقط.\nاتركه فارغًا ليكون اسمك: " + NAME_DEFAULT
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.visible = false
	name_panel.set_meta("hint", hint)
	name_edit = LineEdit.new()
	name_edit.position = Vector2(540, 372); name_edit.size = Vector2(520, 72)
	name_edit.layout_direction = Control.LAYOUT_DIRECTION_LTR # manual pos; Arabic shaped, right-aligned
	name_edit.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	name_edit.placeholder_text = "اكتب اسمك هنا"
	name_edit.max_length = 24
	name_edit.add_theme_font_size_override("font_size", 34)
	name_edit.add_theme_color_override("font_color", Color("#F2E8CE"))
	name_edit.add_theme_color_override("font_placeholder_color", Color(0.72, 0.70, 0.64, 0.7))
	var esb := StyleBoxFlat.new()
	esb.bg_color = Color(0.05, 0.06, 0.09, 0.97)
	esb.border_color = Color("#C47F42"); esb.set_border_width_all(2); esb.set_corner_radius_all(14)
	esb.content_margin_left = 18; esb.content_margin_right = 18
	name_edit.add_theme_stylebox_override("normal", esb)
	name_edit.add_theme_stylebox_override("focus", esb)
	name_edit.virtual_keyboard_enabled = true # Android soft keyboard (Arabic layout = device setting)
	name_edit.visible = false
	name_edit.text_changed.connect(func(_t: String) -> void: _name_refresh())
	name_edit.text_submitted.connect(func(_t: String) -> void: _name_confirm())
	hud_layer.add_child(name_edit)
	name_error = _hud_label(hud_layer, Vector2(480, 452), Vector2(640, 40), 20, Color("#E86A5A"))
	name_error.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_error.visible = false
	name_confirm_btn = _style_btn(Button.new(), 28)
	name_confirm_btn.text = "ابدأ الرحلة"
	name_confirm_btn.position = Vector2(820, 520); name_confirm_btn.size = Vector2(300, 72)
	name_confirm_btn.visible = false
	name_confirm_btn.pressed.connect(func() -> void: _name_confirm())
	hud_layer.add_child(name_confirm_btn)
	var suggest_btn := _style_btn(Button.new(), 22)
	suggest_btn.text = "اسم مقترح"
	suggest_btn.position = Vector2(540, 520); suggest_btn.size = Vector2(260, 72)
	suggest_btn.visible = false
	suggest_btn.pressed.connect(func() -> void:
		name_suggest_i = (name_suggest_i + 1) % NAME_SUGGESTIONS.size()
		name_edit.text = NAME_SUGGESTIONS[name_suggest_i]
		_name_refresh()
		play_sfx("ui_click"))
	hud_layer.add_child(suggest_btn)
	name_panel.set_meta("suggest", suggest_btn)
	var cancel_btn := _style_btn(Button.new(), 22)
	cancel_btn.text = "رجوع"
	cancel_btn.position = Vector2(700, 616); cancel_btn.size = Vector2(200, 56)
	cancel_btn.visible = false
	cancel_btn.pressed.connect(func() -> void: _name_close())
	hud_layer.add_child(cancel_btn)
	name_panel.set_meta("cancel", cancel_btn)
	# HUD name pill under the status card (top-right, RTL side).
	name_hud_pill = Panel.new()
	name_hud_pill.position = Vector2(1316, 188); name_hud_pill.size = Vector2(256, 34)
	name_hud_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.05, 0.06, 0.09, 0.72)
	psb.border_color = Color(0.77, 0.50, 0.26, 0.55); psb.set_border_width_all(1); psb.set_corner_radius_all(12)
	name_hud_pill.add_theme_stylebox_override("panel", psb)
	name_hud_pill.visible = false
	hud_layer.add_child(name_hud_pill)
	name_hud_label = _hud_label(hud_layer, Vector2(1328, 190), Vector2(232, 30), 19, Color("#F2D8A0"))
	name_hud_label.visible = false
	# Rename entry in pause/settings (in-game only).
	name_rename_btn = _style_btn(Button.new(), 16)
	name_rename_btn.text = "تغيير الاسم"
	name_rename_btn.position = Vector2(1042, 48); name_rename_btn.size = Vector2(112, 46)
	name_rename_btn.visible = false
	name_rename_btn.pressed.connect(func() -> void: _name_open(true))
	hud_layer.add_child(name_rename_btn)


func _name_open(rename: bool) -> void:
	if not name_done:
		_name_build()
	name_rename = rename
	name_title.text = "تغيير الاسم" if rename else "ما اسمك أيها الحدّاد؟"
	name_confirm_btn.text = "حفظ الاسم" if rename else "ابدأ الرحلة"
	name_edit.text = progression.hero_name if rename else ""
	for c in _name_controls():
		(c as Control).visible = true
		hud_layer.move_child(c, -1)
	_name_refresh()
	name_edit.grab_focus()
	play_sfx("ui_click")


func _name_confirm() -> void:
	var v := _name_validate(name_edit.text)
	if not bool(v[0]):
		_name_refresh() # Arabic rejection message stays visible
		return
	var chosen := String(v[1])
	var was_rename := name_rename
	_name_close()
	if was_rename:
		progression.hero_name = chosen
		autosave()
		_update_hud("صار اسمك: " + chosen)
	else:
		_intro_play_then_start(chosen) # _intro_: cinematic, then start (skippable)


func _name_tick() -> void:
	if not hud_layer:
		return
	if not name_done:
		_name_build()
	var show_hud: bool = game_started and not (title_panel and title_panel.visible)
	name_hud_pill.visible = show_hud
	name_hud_label.visible = show_hud
	if show_hud and name_hud_label.text != progression.hero_name:
		name_hud_label.text = progression.hero_name
	name_rename_btn.visible = paused and game_started and not name_panel.visible and not p14_help_open # P1-4: help page owns the screen
	if name_rename_btn.visible:
		hud_layer.move_child(name_rename_btn, -1)


func _intro_build() -> void:
	intro_done = true
	intro_bg = ColorRect.new()
	intro_bg.name = "IntroBg"
	intro_bg.position = Vector2.ZERO; intro_bg.size = Vector2(1600, 900)
	intro_bg.color = Color(0, 0, 0, 1)
	intro_bg.visible = false
	hud_layer.add_child(intro_bg)
	intro_player = VideoStreamPlayer.new()
	intro_player.name = "IntroPlayer"
	intro_player.position = Vector2.ZERO; intro_player.size = Vector2(1600, 900)
	intro_player.expand = true
	intro_player.volume_db = -4.0
	intro_player.visible = false
	if ResourceLoader.exists(INTRO_PATH):
		intro_player.stream = load(INTRO_PATH)
	intro_player.finished.connect(_intro_finish)
	hud_layer.add_child(intro_player)
	intro_sub = _hud_label(hud_layer, Vector2(200, 772), Vector2(1200, 64), 34, Color("#F0E6CC"))
	intro_sub.name = "IntroSubtitle"
	intro_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	intro_sub.add_theme_constant_override("outline_size", 10)
	intro_sub.visible = false
	intro_skip_btn = _style_btn(Button.new(), 24)
	intro_skip_btn.name = "IntroSkip"
	intro_skip_btn.text = "تخطي »"
	intro_skip_btn.position = Vector2(36, 812); intro_skip_btn.size = Vector2(176, 56)
	intro_skip_btn.visible = false
	intro_skip_btn.pressed.connect(_intro_finish)
	hud_layer.add_child(intro_skip_btn)
	intro_replay_btn = _style_btn(Button.new(), 22)
	intro_replay_btn.name = "IntroReplay"
	intro_replay_btn.text = "المقدمة"
	intro_replay_btn.position = Vector2(36, 812); intro_replay_btn.size = Vector2(200, 56)
	intro_replay_btn.visible = false
	intro_replay_btn.pressed.connect(func() -> void: _intro_play(progression.hero_name, ""))
	hud_layer.add_child(intro_replay_btn)


func _intro_play(hero_name: String, pending_start_name: String) -> void:
	if not intro_done:
		_intro_build()
	intro_hero_name = hero_name if hero_name != "" else NAME_DEFAULT
	intro_pending_name = pending_start_name
	if not intro_player.stream:
		_intro_finish() # missing video never blocks the game
		return
	intro_playing = true
	for c in [intro_bg, intro_player, intro_sub, intro_skip_btn]:
		(c as Control).visible = true
		hud_layer.move_child(c, -1)
	intro_replay_btn.visible = false
	intro_player.stop()
	intro_player.play()


func _intro_play_then_start(chosen: String) -> void:
	_intro_play(chosen, chosen)


func _intro_finish() -> void:
	if not intro_playing and intro_pending_name == "":
		return
	intro_playing = false
	if intro_player:
		intro_player.stop()
	for c in [intro_bg, intro_player, intro_sub, intro_skip_btn]:
		if c:
			(c as Control).visible = false
	var pending := intro_pending_name
	intro_pending_name = ""
	if pending != "":
		start_new_game(pending)


func _intro_tick() -> void:
	if not hud_layer:
		return
	if not intro_done:
		_intro_build()
	# Replay button lives on the title screen only.
	var on_title: bool = title_panel and title_panel.visible and not game_started and not paused
	intro_replay_btn.visible = on_title and not intro_playing and not (name_panel and name_panel.visible)
	if intro_replay_btn.visible:
		hud_layer.move_child(intro_replay_btn, -1)
	if not intro_playing:
		return
	for c in [intro_bg, intro_player, intro_sub, intro_skip_btn]:
		hud_layer.move_child(c, -1)
	var pos := intro_player.stream_position
	var line := ""
	for entry in INTRO_SUBS:
		if pos >= float(entry[0]):
			line = String(entry[1])
	intro_sub.text = line # shards story: no hero/player mention


func _vrisk_warn_build() -> void:
	if vrisk_warn_done or not hud_layer:
		return
	vrisk_warn_done = true
	vrisk_warn_dim = ColorRect.new()
	vrisk_warn_dim.position = Vector2.ZERO; vrisk_warn_dim.size = Vector2(1600, 900)
	vrisk_warn_dim.color = Color(0.02, 0.02, 0.05, 0.78)
	vrisk_warn_dim.visible = false
	hud_layer.add_child(vrisk_warn_dim)
	vrisk_warn_panel = _make_panel(hud_layer, Vector2(400, 250), Vector2(800, 380))
	vrisk_warn_panel.visible = false
	vrisk_warn_label = _hud_label(hud_layer, Vector2(460, 292), Vector2(680, 170), 30, Color("#F2D8A0"))
	vrisk_warn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vrisk_warn_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vrisk_warn_label.visible = false
	vrisk_warn_yes = _style_btn(Button.new(), 26)
	vrisk_warn_yes.text = "نعم، ابدأ من جديد"
	vrisk_warn_yes.position = Vector2(830, 500); vrisk_warn_yes.size = Vector2(300, 68)
	vrisk_warn_yes.visible = false
	vrisk_warn_yes.pressed.connect(func() -> void:
		vrisk_overwrite_confirmed = true
		var future := _vrisk_future_save_path()
		if future != "":
			_vrisk_preserve_future(future)
		_vrisk_hide_overwrite_warning()
		_name_open(false))
	hud_layer.add_child(vrisk_warn_yes)
	vrisk_warn_no = _style_btn(Button.new(), 26)
	vrisk_warn_no.text = "إلغاء"
	vrisk_warn_no.position = Vector2(470, 500); vrisk_warn_no.size = Vector2(300, 68)
	vrisk_warn_no.visible = false
	vrisk_warn_no.pressed.connect(func() -> void: _vrisk_hide_overwrite_warning())
	hud_layer.add_child(vrisk_warn_no)


func _vrisk_new_game_pressed() -> void:
	if not _vrisk_has_any_save():
		_name_open(false)
		return
	_vrisk_warn_build()
	var future := _vrisk_future_save_path()
	vrisk_warn_label.text = "يوجد حفظ سابق.\nبدء لعبة جديدة سيستبدله بعد تأكيدك." + \
		("\nحفظ من نسخة أحدث سيُحفظ في أرشيف منفصل ولن يُفقد." if future != "" else "")
	for c in [vrisk_warn_dim, vrisk_warn_panel, vrisk_warn_label, vrisk_warn_yes, vrisk_warn_no]:
		(c as Control).visible = true
		hud_layer.move_child(c, -1)
	play_sfx("ui_click")


func _p22_emergency_escape() -> bool:
	if fr_dungeon_active == "":
		return false
	var d: Dictionary = FR_DUNGEONS[fr_dungeon_active]
	_vs_close_service()
	toggle_pause(false)
	_p22_cleanup()
	progression.player_pos = d["pos"] + Vector2(0, 130)
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos
	_update_hud("هربتَ طارئًا من %s. لا غنيمة، ولا خسارة." % d["name_ar"])
	autosave()
	return true


func _p22_locked_gate() -> String:
	_update_hud("البوابة مقفلة. اهزم الزعيم الصغير… أو اهرب طارئًا بلا غنيمة.")
	_vs_open_service("البوابة مقفلة", "الختم لا ينفتح إلا بسقوط الزعيم الصغير.\nالهروب الطارئ مجاني دائمًا، لكنك تترك الغنيمة.", [
		["هروب طارئ (مجاني)", func() -> void: _p22_emergency_escape()],
		["ابقَ وقاتل", func() -> void: _vs_close_service()],
	])
	return "fr_dungeon_locked"
