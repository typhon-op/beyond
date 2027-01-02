extends "res://scripts/systems/combat_player.gd"

## Beyond the Veil — HUD refresh, dialogue/say, gain popups, region banner.
## P3-5 module split: part of one inheritance chain (state_data -> ... -> save_title_flow -> main.gd).
## Shared state lives in state_data.gd; callees are always in this or an earlier file.




func _boss_say(key: String, field: String, extra := "") -> String:
	var line := _boss_line(key, field)
	if extra != "":
		line += "\n" + extra
	return _vs_say(line, "npc_blip_low")


func _show_region(name_ar: String) -> void:
	hud_region.text = _ui(name_ar)
	hud_region.modulate.a = 1.0
	region_title_timer = 1.7
	if game_started:
		hud_region.visible = true
		hud_region_bg.visible = true
		hud_region_bg.modulate.a = 1.0


func _update_hud(status := "") -> void:
	if hud_hp_bar:
		var frac := clampf(float(progression.hero_hp) / float(progression.max_hp()), 0.0, 1.0)
		_ui_bar_set_target(hud_hp_bar, 362.0 * frac) # L1 card width; anim8 smoothed in _sf_tick
		hud_hp_text.text = "%d / %d" % [progression.hero_hp, progression.max_hp()]
		_ui_bar_set_target(hud_meter_bar, 362.0 * clampf(meter / 100.0, 0.0, 1.0))
		hud_meter_text.text = _tr("الحديد %d%%", "Iron %d%%") % int(meter)
		heavy_btn.disabled = meter < 100.0
		var w: Dictionary = weapon()
		var tome_line := ""
		if String(w.get("type", "")) == "magic":
			tome_line = " · %s ×%d %s" % [_item_name(progression.equipped_tome), progression.count(progression.equipped_tome), _tr("مطابق", "matched") if _st_match_mult() > 1.0 else ""]
		hud_inv.text = _tr("السلاح: %s%s%s\nقتال: %d · سحر: %d · تعدين: %d · حدادة: %d\nالأختام: %s", "Weapon: %s%s%s\nMelee: %d · Magic: %d · Mining: %d · Smithing: %d\nSeals: %s") % [
			_locf(w, "name_ar"), tome_line, (" · " + _ui(progression.equipped_title)) if progression.equipped_title != "" else "",
			progression.skill_level("melee"), progression.skill_level("magic"),
			progression.skill_level("mining"), progression.skill_level("smithing"),
			_seals_text(progression.seal_total())]
		if hud_weapon_icon:
			hud_weapon_icon.texture = _tex(_weapon_icon_path(progression.equipped_weapon))
		_st_refresh_hotbar()
		for item_id in icon_labels:
			(icon_labels[item_id] as Label).text = str(progression.count(item_id))
	if status != "" and hud_status:
		hud_status.text = _ui(status)


# H03: in combat show only health, meter, potions, boss bar and buttons.
# Stats/seals live on the hero screen. Runs last each frame (after _p14_tick)
# so other HUD ticks cannot re-show what combat hides.
func _h03_tick() -> void:
	var combat: bool = game_started and fx_in_combat and not paused and not service_open
	if combat:
		h03_combat_hud = true
		if pol2_status_vbox: pol2_status_vbox.visible = false # weapon/skill stats/seals/resources
		if ctl_hud_backing: ctl_hud_backing.size.y = 104.0 # L1 slim card already HP+meter only
		if idea_bonus_label: idea_bonus_label.visible = false
		if hubfix_bonus_pill: hubfix_bonus_pill.visible = false
		if ui_drawer_toggle: ui_drawer_toggle.visible = false
		if ui_drawer_panel: ui_drawer_panel.visible = false
		if p24_tracker_panel: p24_tracker_panel.visible = false
		if p24_tracker_label: p24_tracker_label.visible = false
		if hud_region: hud_region.visible = false
		if hud_region_bg: hud_region_bg.visible = false
		if stat_badge: stat_badge.visible = false
		if idea_pips: idea_pips.visible = false # declutter: seal pips are explore-only
		if name_hud_pill: name_hud_pill.visible = false
		if name_hud_label: name_hud_label.visible = false
		if ui_clock_pill: ui_clock_pill.visible = false
		if fr_clock_label: fr_clock_label.visible = false
		_apply_minimap_visibility(false)
		if sc2_minimap_overlay: sc2_minimap_overlay.visible = false
		if sc2_minimap_frame: sc2_minimap_frame.visible = false
		if sc2_minimap_pill: sc2_minimap_pill.visible = false
	elif h03_combat_hud:
		h03_combat_hud = false
		if pol2_status_vbox: pol2_status_vbox.visible = false # L1: stats/materials stay on hero screen
		if idea_pips: idea_pips.visible = game_started
		_apply_minimap_visibility(game_started)
		# bonus pill/drawer/tracker/region/badge: their own ticks re-show as needed.

	if touch_buttons.has("class_skill"):
		var cb := touch_buttons["class_skill"] as Button
		cb.disabled = class_skill_cd > 0.0
		var clbl := _tr("مهارة", "Skill") if class_skill_cd <= 0.0 else _tr("مهارة %d", "Skill %d") % int(ceil(class_skill_cd))
		cb.tooltip_text = clbl
		if cb.has_meta("ctl_label"):
			(cb.get_meta("ctl_label") as Label).text = clbl
	_l1_tick() # L1 goal banner size/fade


# L1/V1 goal banner: 27 design px (~12sp on 6-inch 2400x1080 phone),
# solid backing panel; label fades after 5s, backing stays solid.
# Tracker is created lazily, so style it here. Runs last and wins.
func _l1_tick() -> void:
	# older ticks (_mo/_vr) reset card geometry; L1 runs last and wins
	if ctl_hud_backing:
		ctl_hud_backing.position = Vector2(1046, 12); ctl_hud_backing.size = Vector2(542, 104 if fx_in_combat else 128)
	if pol2_status_vbox:
		pol2_status_vbox.visible = false
	if name_hud_pill:
		name_hud_pill.visible = false
	if name_hud_label:
		name_hud_label.visible = false
	if pol2_status_vbox:
		pol2_status_vbox.position = Vector2(1130, 200) # L1: hidden stats box parked clear of card
	if hud_hp_text and hud_meter_text:
		# V1: key readouts 27 design px (~12sp). Labels expand to the
		# Arabic font line-height, so stack by real minimum height.
		hud_hp_text.add_theme_font_size_override("font_size", 27)
		hud_meter_text.add_theme_font_size_override("font_size", 27)
		var hp_h := hud_hp_text.get_combined_minimum_size().y
		hud_hp_text.position = Vector2(1130, 14); hud_hp_text.size = Vector2(366, hp_h)
		hud_meter_text.position = Vector2(1130, 15.0 + hp_h)
		hud_meter_text.size = Vector2(366, hud_meter_text.get_combined_minimum_size().y)
	if hud_status:
		hud_status.add_theme_font_size_override("font_size", 27)
		hud_status.position = Vector2(500, 738); hud_status.size = Vector2(600, 46)
	if ui_subtitle_scrim:
		ui_subtitle_scrim.position = Vector2(480, 732); ui_subtitle_scrim.size = Vector2(640, 56)
	if prompt_label:
		prompt_label.add_theme_font_size_override("font_size", 27)
		prompt_label.position = Vector2(500, 682); prompt_label.size = Vector2(600, 46)
	if boss_name_label:
		boss_name_label.add_theme_font_size_override("font_size", 27)
	# V4 blessing line: wording cannot read as current location, and it
	# shows only in the hub and on the full map (never in combat).
	if idea_bonus_label:
		var bonus := _idea_bonus_region()
		idea_bonus_label.text = _tr("المنطقة المباركة اليوم: %s", "Today's blessed region: %s") % _ui(String(IDEA_BONUS_AR[bonus]))
		idea_bonus_label.add_theme_font_size_override("font_size", 27)
		var here := _fr_parent_region(amb_region) if amb_region != "" else "hub"
		var show_bonus: bool = game_started and not fx_in_combat and (here == "hub" or map_full_open)
		if boss_bar and boss_bar.visible:
			show_bonus = false
		idea_bonus_label.visible = show_bonus
		if hubfix_bonus_pill:
			hubfix_bonus_pill.visible = show_bonus
			hubfix_bonus_pill.size = Vector2(460, 48)
			idea_bonus_label.size = Vector2(452, 44)
			idea_bonus_label.position = hubfix_bonus_pill.position + Vector2(4, 2)
			if ui_drawer_toggle:
				ui_drawer_toggle.position.y = hubfix_bonus_pill.position.y + 54.0
			if show_bonus and map_full_open and hud_layer:
				hud_layer.move_child(hubfix_bonus_pill, -1)
				hud_layer.move_child(idea_bonus_label, -1)
	if idea_pips and game_started and not fx_in_combat:
		idea_pips.visible = true
		idea_pips.text = _ui(idea_pips.text)
		idea_pips.position = Vector2(1058, 108); idea_pips.size = Vector2(120, 26)
		idea_pips.add_theme_font_size_override("font_size", 20) # secondary floor >=18
	if ui_drawer_toggle:
		ui_drawer_toggle.add_theme_font_size_override("font_size", 18)
	# bottom single-owner: toast wins over interact prompt (no stacked bars)
	if prompt_label and hud_status and hud_status.visible and hud_status.text != "":
		prompt_label.visible = false
	if not p24_tracker_label or not is_instance_valid(p24_tracker_label):
		return
	p24_tracker_panel.position = Vector2(1086, 148); p24_tracker_panel.size = Vector2(486, 54)
	if not p24_tracker_panel.has_meta("v1_solid"):
		p24_tracker_panel.set_meta("v1_solid", true)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.05, 0.07, 0.96) # V1 solid backing
		sb.border_color = Color(0.85, 0.65, 0.30, 0.95)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(12)
		p24_tracker_panel.add_theme_stylebox_override("panel", sb)
	p24_tracker_label.position = Vector2(1096, 152); p24_tracker_label.size = Vector2(466, 46)
	p24_tracker_label.add_theme_font_size_override("font_size", 27)
	var now := Time.get_ticks_msec()
	if String(p24_tracker_label.get_meta("l1_text", "")) != p24_tracker_label.text:
		p24_tracker_label.set_meta("l1_text", p24_tracker_label.text)
		p24_tracker_label.set_meta("l1_since", now)
	var age := float(now - int(p24_tracker_label.get_meta("l1_since", now))) / 1000.0
	var a := 1.0 if age < 5.0 else 0.5
	p24_tracker_panel.modulate.a = 1.0 # V1: backing stays solid while visible
	p24_tracker_label.modulate.a = a
	# declutter: stale tracker collapses until its text changes (goal updates re-show)
	var stale: bool = age >= 12.0 and p24_tracker_label.text != ""
	if stale and not fx_in_combat and not service_open and not paused:
		p24_tracker_panel.visible = false
		p24_tracker_label.visible = false


func _gain_meter(amount: float) -> void:
	var was_full := meter >= 100.0
	meter = clampf(meter + amount, 0.0, 100.0)
	if meter >= 100.0 and not was_full:
		play_sfx("meter_full")
		_duck_ambience()
	meter_idle = 0.0
	_update_hud()


func swap_weapon() -> void:
	if st_swap_cd > 0.0 or (attack_timer > 0.0 and String(weapon().get("type", "")) == "magic"):
		return
	st_swap_cd = 0.4
	var owned: Array = []
	for id in WEAPONS:
		if progression.count(id) > 0:
			owned.append(id)
	if owned.size() < 2:
		return
	var i := owned.find(progression.equipped_weapon)
	play_sfx("weapon_swap")
	progression.equipped_weapon = owned[(i + 1) % owned.size()]
	_update_hud(_tr("السلاح: %s", "Weapon: %s") % _locf(weapon(), "name_ar"))


func _show_exit_confirm() -> void:
	if not exit_confirm_panel:
		return
	exit_confirm_panel.modulate.a = 1.0
	exit_confirm_panel.visible = true
	for c in exit_confirm_controls:
		(c as Control).visible = true
	if hud_layer:
		hud_layer.move_child(exit_confirm_panel, -1)
		for c in exit_confirm_controls:
			hud_layer.move_child(c, -1)
	play_sfx("ui_click")


func _hide_exit_confirm() -> void:
	if exit_confirm_panel:
		exit_confirm_panel.visible = false
	for c in exit_confirm_controls:
		(c as Control).visible = false


func use_potion() -> bool:
	if progression.count("item_potion") <= 0:
		_update_hud("لا جرعات معك. اشترِ من اللهب الأزرق.")
		return false
	if progression.hero_hp >= progression.max_hp():
		_update_hud("صحتك كاملة.")
		return false
	progression.add_item("item_potion", -1)
	var heal := int(round(progression.max_hp() * 0.35))
	progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + heal)
	play_sfx("potion_drink")
	_update_hud("شربتَ جرعة. +%d صحة." % heal)
	return true


func _vs_open_service(title: String, body: String, actions: Array) -> void:
	# actions: [label, Callable]
	service_open = true
	service_panel.modulate.a = 1.0; service_title.modulate.a = 1.0; service_body.modulate.a = 1.0
	service_panel.visible = true; service_title.visible = true; service_body.visible = true
	service_title.text = _ui(title); service_body.text = _ui(body)
	for b in service_buttons:
		if is_instance_valid(b): (b as Button).queue_free() # shot cycle: freed cast guard
	service_buttons.clear()
	var y := 330.0 if actions.size() <= 6 else 300.0
	var step := 62.0 if actions.size() <= 6 else 54.0
	for a in actions.slice(0, 8):
		var b := _style_btn(Button.new(), 21); b.text = _ui(String(a[0]))
		b.position = Vector2(520, y); b.size = Vector2(560, 54 if actions.size() <= 6 else 48)
		var cb: Callable = a[1]
		if a.size() > 2 and float(a[2]) > 0.0:
			var need := float(a[2])
			var lbl := String(a[0])
			b.button_down.connect(func() -> void: hold_btn = b; hold_time = 0.0; hold_needed = need; hold_cb = cb; hold_label = lbl)
			b.button_up.connect(func() -> void: if hold_btn == b: hold_btn = null; b.text = lbl)
		else:
			b.pressed.connect(func() -> void: cb.call())
		hud_layer.add_child(b); service_buttons.append(b)
		y += step
	var close_b := _style_btn(Button.new(), 21); close_b.text = _tr("إغلاق", "Close")
	close_b.position = Vector2(520, 736); close_b.size = Vector2(560, 54)
	close_b.pressed.connect(func() -> void: _vs_close_service())
	hud_layer.add_child(close_b); service_buttons.append(close_b)
	hud_layer.move_child(service_panel, -1)
	hud_layer.move_child(service_title, -1)
	hud_layer.move_child(service_body, -1)
	for b in service_buttons: hud_layer.move_child(b, -1)
	play_sfx("ui_click")

func _vs_close_service() -> void:
	play_sfx("ui_close")
	_polish_clear_inventory()
	hold_btn = null
	service_open = false
	if service_panel: service_panel.visible = false
	if service_title: service_title.visible = false
	if service_body: service_body.visible = false
	for b in service_buttons:
		if is_instance_valid(b): (b as Button).queue_free() # shot cycle: freed cast guard
	service_buttons.clear()


func _vs_say(line: String, blip := "npc_blip_soft") -> String:
	line = line.replace("{hero}", progression.hero_name) # _name_: NPCs address the smith by name
	if _fx_say(line, blip): return line # _fx_ hook: sequential queue, no overwrite
	play_sfx(blip)
	dialogue_label.text = line
	dialogue_box.visible = true; dialogue_label.visible = true; dialogue_portrait.visible = true
	dialogue_timer = 6.0
	return line


func _ra_throw_bait() -> String:
	if progression.count("fish_copper") > 0:
		progression.add_item("fish_copper", -1)
	elif progression.count("fish_ash") > 0:
		progression.add_item("fish_ash", -1)
	elif progression.count("seal_fals") >= 20:
		progression.add_item("seal_fals", -20)
	else:
		_update_hud("تحتاج سمكة أو ٢٠ فلسًا للطُعم.")
		return "bait_fail"
	play_sfx("fishing_splash")
	if ra_boss_active == "ghawwas":
		var b: Dictionary = ra_bosses["ghawwas"]
		b["pos"] = progression.player_pos + Vector2(70, 0)
		b["stagger"] = 4.0
		b["shield"] = 0
		_floater("لا يترك شيئًا يغرق! اضربه!", b["pos"], Color("#6FC7E8"))
		_boss_say("ghawwas", "weakness_bark_ar")
	else:
		_update_hud("سقط الطُعم في الماء. شيء ما تحرّك تحته.")
	return "bait"


func _ra_blind_nassaj() -> void:
	var b: Dictionary = ra_bosses["nassaj"]
	b["stagger"] = 4.0
	b["shield"] = 0
	_floater("النور يُعميه! اضربه الآن!", b["pos"], Color("#F2B544"))
	_boss_say("nassaj", "weakness_bark_ar")


func _ra_boss_summon(key: String, phase: int) -> void:
	_boss_say(key, "phase_ar")
	var b: Dictionary = ra_bosses[key]
	var types := ["ayn_alzill", "ayn_alzill"] if key == "nassaj" else ["ghatis_saghir", "ghatis_saghir"]
	if phase == 3: types.append("nasij_saghir" if key == "nassaj" else "sayyad_alqasab")
	for t in types:
		_add_monster(t, b["pos"] + Vector2(rng.randf_range(-140, 140), rng.randf_range(-90, 90)))
		monsters[monsters.size() - 1]["boss_add"] = true


func _ra_boss_start(key: String) -> void:
	if has_method("_boss_splash"): call("_boss_splash", key, bool(ra_bosses[key].get("echo", false)), true)
	ra_boss_active = key
	var b: Dictionary = ra_bosses[key]
	b["active"] = true
	play_sfx("boss_intro_forest" if key == "nassaj" else "boss_intro_marsh")
	_set_music("boss")
	boss_bar.visible = true; boss_bar_bg.visible = true; boss_name_label.visible = true
	boss_name_label.text = _tr("%s · مستوى %d · %s", "%s · Level %d · %s") % [(_tr(String(RA_BOSS_DEFS[key]["echo_ar"]), "Echo of " + _locf(_boss_entry(key), "name_ar")) if b["echo"] else _locf(_boss_entry(key), "name_ar")), int(BOSS_LAIR[key]["echo_level"] if b["echo"] else BOSS_LAIR[key]["level"]), _rank_text(int(BOSS_LAIR[key]["rank"]))]
	if key == "nassaj":
		_boss_say("nassaj", "intro_ar")
		_show_region("محكمة النسيج")
	else:
		_boss_say("ghawwas", "intro_ar")
		_show_region("محكمة الغرق")


func _rb_use_well() -> String:
	if rb_boss_active == "marid":
		if progression.count("item_water_flask") + progression.count("item_water_flask_big") <= 0:
			_update_hud("قارورتك فارغة! املأها أولًا.")
			return "well_fail"
		if progression.count("item_water_flask") > 0: progression.add_item("item_water_flask", -1)
		else: progression.add_item("item_water_flask_big", -1)
		var b: Dictionary = rb_bosses["marid"]
		b["stagger"] = 4.0
		b["shield"] = 0
		rb_thirst = 0.0
		play_sfx("fishing_splash")
		_floater("الماء! المارِد يترنّح — اضربه!", b["pos"], Color("#6FC7E8"))
		_boss_say("marid", "weakness_bark_ar")
		return "well_burst"
	progression.add_item("item_water_flask", 1)
	rb_thirst = 0.0
	play_sfx("fishing_splash")
	_update_hud("ملأتَ قارورة الماء وشربتَ. ذهب العطش.")
	return "well_fill"


func _rb_boss_summon(key: String, phase: int) -> void:
	_boss_say(key, "phase_ar")
	var b: Dictionary = rb_bosses[key]
	var types := ["sand_crawler", "sand_crawler"] if key == "marid" else ["foundry_guard", "foundry_guard"]
	if phase == 3: types.append("shade_thief" if key == "marid" else "frost_wolf")
	for t in types:
		_add_monster(t, b["pos"] + Vector2(rng.randf_range(-150, 150), rng.randf_range(-90, 90)))
		monsters[monsters.size() - 1]["boss_add"] = true


func _rb_boss_start(key: String) -> void:
	if has_method("_boss_splash"): call("_boss_splash", key, bool(rb_bosses[key].get("echo", false)), true)
	rb_boss_active = key
	var b: Dictionary = rb_bosses[key]
	b["active"] = true
	play_sfx("boss_intro_desert" if key == "marid" else "boss_intro_heights")
	_set_music("boss")
	boss_bar.visible = true; boss_bar_bg.visible = true; boss_name_label.visible = true
	boss_name_label.text = _tr("%s · مستوى %d · %s", "%s · Level %d · %s") % [(_tr(String(RB_BOSS_DEFS[key]["echo_ar"]), "Echo of " + _locf(_boss_entry(key), "name_ar")) if b["echo"] else _locf(_boss_entry(key), "name_ar")), int(BOSS_LAIR[key]["echo_level"] if b["echo"] else BOSS_LAIR[key]["level"]), _rank_text(int(BOSS_LAIR[key]["rank"]))]
	if key == "marid":
		_boss_say("marid", "intro_ar")
		_show_region("محكمة البئر الجافة")
	else:
		_boss_say("banna", "intro_ar")
		_show_region("محكمة المسبك")


func _rc_boss_summon(key: String, phase: int) -> void:
	_boss_say(key, "phase_ar")
	var b: Dictionary = rc_bosses[key]
	var types := ["shahid_alhibr", "shahid_alhibr"] if key == "katib" else (["zill_al_arsh", "zill_al_arsh"] if key == "seventh" else ["ramad_mashi", "ramad_mashi"])
	if phase == 3:
		types.append("kalb_alahd" if key == "katib" else ("hamsa_saghira" if key == "seventh" else "jidhr_jai"))
	for t in types:
		_add_monster(t, b["pos"] + Vector2(rng.randf_range(-160, 160), rng.randf_range(-100, 100)))
		monsters[monsters.size() - 1]["boss_add"] = true


func _rc_boss_start(key: String) -> void:
	if has_method("_boss_splash"): call("_boss_splash", key, bool(rc_bosses[key].get("echo", false)), true)
	rc_boss_active = key
	var b: Dictionary = rc_bosses[key]
	b["active"] = true
	play_sfx("boss_intro_" + String(RC_BOSS_DEFS[key]["region"]))
	_set_music("boss")
	boss_bar.visible = true; boss_bar_bg.visible = true; boss_name_label.visible = true
	boss_name_label.text = _tr("%s · مستوى %d · %s", "%s · Level %d · %s") % [(_tr(String(RC_BOSS_DEFS[key]["echo_ar"]), "Echo of " + _locf(_boss_entry(key), "name_ar")) if b["echo"] else _locf(_boss_entry(key), "name_ar")), int(BOSS_LAIR[key]["echo_level"] if b["echo"] else BOSS_LAIR[key]["level"]), _rank_text(int(BOSS_LAIR[key]["rank"]))]
	if key == "katib":
		_boss_say("katib", "intro_ar")
		_show_region("المخطوطة الغارقة")
	elif key == "seventh":
		_boss_say("seventh", "intro_ar")
		_show_region("عرش الحِجاب")
	else:
		_boss_say("rootheart", "intro_ar")
		_show_region("قلب الجذر")


func _st_open_tome_picker() -> void:
	if not game_started or service_open:
		return
	var acts: Array = []
	for id in TOMES:
		var tid := String(id)
		var n := progression.count(tid)
		var match_txt := "مطابق +٢٠٪" if _st_is_match(tid) else ("مختلف" if _st_match_mult(tid) < 1.0 else "محايد")
		acts.append(["%s ×%d · قوة %d · %s" % [_item_name(tid), n, int(TOMES[tid]["power"]), match_txt], func() -> void:
			progression.equipped_tome = tid
			_vs_close_service()
			_update_hud("الكتاب المحمّل: %s ×%d" % [_item_name(tid), progression.count(tid)])])
	_vs_open_service("اختر كتاب الوقود", "العصا: %s · اضغط مطولًا على خانة الكتاب لفتح هذا دائمًا." % weapon()["name_ar"], acts)


func _st_consume_tome(tome_id: String) -> bool:
	# returns true if a tome was actually burned
	st_cast_count += 1
	if _st_perk(60, "b") and st_cast_count % 4 == 0:
		_floater("قلب الجذر: إلقاء مجاني", progression.player_pos, Color("#9FE8C8"))
		return false
	if force_save or rng.randf() < _st_save_chance(tome_id):
		if st_save_floater_cd <= 0.0:
			st_save_floater_cd = 2.0
			_floater("حُفظت الصفحة", progression.player_pos, Color("#9FE8C8"))
			play_sfx("tome_saved")
			var spr := _sprite("res://assets/sprites/btv_vfx_page_flutter_v01.png", progression.player_pos - Vector2(16, 70), 1.5, 3950)
			st_fx.append({"spr": spr, "timer": 0.5})
		return false
	progression.add_item(tome_id, -1)
	if progression.count(tome_id) <= 0 and _st_total_tomes() > 0:
		var old := tome_id
		_st_ensure_tome()
		_floater("نفد الكتاب — بدّلتَ إلى %s" % _item_name(progression.equipped_tome), progression.player_pos, Color("#F2B544"))
		_update_hud("نفد %s. الكتاب المحمّل الآن: %s" % [_item_name(old), _item_name(progression.equipped_tome)])
	return true


func _fr_trigger_weakness(key: String, obj: Dictionary) -> String:
	if key == "salt" and progression.count("item_water_flask") <= 0 and progression.count("item_water_flask_big") <= 0:
		_update_hud("تحتاج قارورة ماء لتبليل الملح.")
		return "fr_weak_no_water"
	if key == "reed":
		if progression.count("fish_copper") > 0:
			progression.add_item("fish_copper", -1)
		elif progression.count("seal_fals") >= 20:
			progression.add_item("seal_fals", -20)
		else:
			_update_hud("تحتاج سمكة نحاس أو ٢٠ فلسًا للطُعم.")
			return "fr_weak_no_bait"
	obj["lit"] = true; obj["timer"] = 25.0
	if key == "canyon" and progression.equipped_weapon == "wpn_crossing_hammer":
		obj["timer"] = 75.0; _popup("مطرقة العبور: كسرتَ مكتب البئر بضربة واحدة!")
	elif key == "balcony" and progression.equipped_weapon == "wpn_diver_spear":
		obj["timer"] = 75.0; _popup("رمح الغوّاص: رنينه شقّ المقعد البارد بضربة واحدة!")
	elif key == "drowned" and progression.equipped_weapon == "wpn_anvil_hammer":
		obj["timer"] = 75.0; _popup("حكم السندان: قضيب البرق المتجمّد شُحن فورًا!")
	(obj["spr"] as Sprite2D).modulate = Color(1.4, 1.25, 0.7)
	var lit = 0
	for o in fr_weak_objects[key]:
		if o["lit"]: lit += 1
	play_sfx("shrine_rest")
	if lit >= 3:
		var b: Dictionary = fr_wardens[key]
		b["stagger"] = 4.0; b["shield"] = 0
		_popup("ضعف %s مكشوف! اضرب ×٢" % FR_WARDENS[key]["name_ar"])
		for o in fr_weak_objects[key]:
			o["lit"] = false; o["timer"] = 0.0
			(o["spr"] as Sprite2D).modulate = Color.WHITE
	else:
		_popup("%s (%d/٣)" % [FR_WARDENS[key]["weak_ar"], lit])
	return "fr_weak_" + key


func _polish_clear_inventory() -> void:
	for n in polish_inv_nodes:
		if is_instance_valid(n):
			(n as Node).queue_free()
	polish_inv_nodes.clear()
	inv_grid_buttons.clear()
	inv_slot_labels.clear()
	inv_detail_label = null
	inv_detail_icon = null
	inv_action_btn = null


func _k08_feedback(kind: String) -> void: # K08 sound+flash+shake+vibration, off switches honoured
	match kind:
		"hit": play_sfx("hit", true)
		"kill": play_sfx("monster_death", true)
		"dodge": play_sfx("meter_full", true)
		"break": play_sfx("meter_full", true)
	if bool(settings.get("screen_shake", true)):
		fr_shake_timer = maxf(fr_shake_timer, 0.18 if kind in ["kill", "break"] else 0.08)
	if bool(settings.get("vibration", true)):
		Input.vibrate_handheld(70 if kind in ["kill", "break"] else 25)

func _idea_on_hit(crit: bool, killing: bool) -> void:
	if killing: _k08_feedback("kill")
	elif crit: _k08_feedback("hit")
	idea_combo += 1
	idea_combo_timer = 2.5
	if idea_combo % 5 == 0:
		play_sfx("meter_full", true) # sound: pitch-ladder milestone cue
		_gain_meter(4.0)
	_cf_hitstop(crit, killing) # P1-5 hit-stop on crit/kill


func _idea_perfect_dodge() -> void:
	if idea_perfect_done:
		return
	idea_perfect_done = true
	_v01_event("perfect")
	_slowmo(0.35, 220) # perfect-dodge, K02-safe
	_gain_meter(10.0)
	heat_marks = mini(3, heat_marks + 1) # K05
	_floater("تفادٍ مثالي! حرارة %d/3" % heat_marks, progression.player_pos + Vector2(0, -64), Color("#6FC7E8"))
	_k08_feedback("dodge") # K08 over ducked world


func _fx_awakening() -> void:
	# One-shot: New Game only, persisted in NarrativeData seen_dialogue
	# (story state; progression never reads it). Continue/load never call
	# this, and _ready no longer seeds the subtitle behind the title.
	if "awakening_hub" in narrative.seen_dialogue:
		return
	narrative.mark_seen("awakening_hub")
	_update_hud("استيقظتَ يا %s في عَتَبَة الرَّماد." % progression.hero_name) # _name_; start_new_game autosaves right after


func _fx_flush_toasts(keep_current: bool) -> void:
	# Transition flush: stale toast/popup/prompt die at region/tower/boss
	# boundaries. A toast set by the transition itself (tower floor task)
	# differs from the pre-transition snapshot and is kept.
	if hud_status and not keep_current:
		hud_status.text = ""
		if ui_subtitle_scrim: ui_subtitle_scrim.visible = false
	if popup_label:
		popup_label.text = ""; popup_timer = 0.0
	if prompt_label:
		prompt_label.text = ""


func _fx_is_boss_line(line: String) -> bool:
	var who := line.split(":")[0]
	return _boss_portrait_path(who) != "" or who.contains("حارس الطابق") or who.contains("روح السادن")


func _fx_say(line: String, blip: String) -> bool:
	# Sequential boss dialogue: a boss bark never overwrites a boss line
	# still being read. NPC lines replace normally (and drop stale barks).
	if dialogue_box and dialogue_box.visible and fx_dlg_current != "" and line != fx_dlg_current and _fx_is_boss_line(line) and (_fx_is_boss_line(fx_dlg_current) or (boss_bar and boss_bar.visible)):
		if fx_dlg_queue.size() >= 3:
			fx_dlg_queue.remove_at(0) # cap: oldest queued bark yields
		fx_dlg_queue.append({"line": line, "blip": blip})
		return true
	if not _fx_is_boss_line(line):
		fx_dlg_queue.clear()
	_fx_show_line(line, blip)
	return true


func _fx_show_line(line: String, blip: String) -> void:
	play_sfx(blip)
	fx_dlg_current = line; fx_dlg_age = 0.0; fx_move_t = 0.0
	dialogue_label.text = line
	var was_hidden: bool = not dialogue_box.visible
	dialogue_box.visible = true; dialogue_label.visible = true
	if dialogue_portrait: dialogue_portrait.visible = true
	if was_hidden:
		# anim8: non-modal dialogue fades/slides in; line replacements
		# while open stay put so queued barks never flicker.
		_ui_fade_slide_in([dialogue_box, dialogue_label, dialogue_portrait])
	dialogue_timer = 6.0
	# bottom-center single owner: dialogue wins over toast + prompt
	if hud_status: hud_status.visible = false
	if ui_subtitle_scrim: ui_subtitle_scrim.visible = false
	if prompt_label: prompt_label.visible = false


func _fx_dismiss_dialogue() -> void:
	# Tap/movement/expiry advance: next queued line, else close cleanly.
	if not fx_dlg_queue.is_empty():
		var nxt: Dictionary = fx_dlg_queue.pop_front()
		_fx_show_line(String(nxt["line"]), String(nxt["blip"]))
		return
	fx_dlg_current = ""; fx_dlg_age = 0.0; fx_move_t = 0.0
	dialogue_timer = 0.0
	if dialogue_box: dialogue_box.visible = false
	if dialogue_label: dialogue_label.visible = false
	if dialogue_portrait: dialogue_portrait.visible = false


func _fx_dialogue_tap(event: InputEvent) -> bool:
	# Unhandled tap only: buttons/joystick GUI already consumed their taps,
	# so this is a tap on the world/dialogue. Never eats movement input
	# in the stick zone (that path dismisses via sustained movement).
	if not dialogue_box or not dialogue_box.visible:
		return false
	var pos := Vector2(-1, -1)
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		pos = _p07_to_design((event as InputEventMouseButton).position) # P0-7 design coords
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		pos = _p07_to_design((event as InputEventScreenTouch).position) # P0-7 design coords
	if pos.x < 0.0 or pos.distance_to(stick_base) < 130.0:
		return false
	_fx_dismiss_dialogue()
	return true


func _fx_fog_target(reg: String) -> float:
	# Forest fog must actually read: floor above the old 0.20 target whose
	# slow lerp + wide offsets made it invisible in screenshots.
	match reg:
		"forest", "nebula": return 0.27
		"marsh", "reed", "drowned": return 0.24
		"ruins", "throne", "balcony": return 0.19
		"waste": return 0.17
		"heights", "anvil": return 0.18
		"desert", "canyon", "salt": return 0.08
		"hub", "valley": return 0.09
	return 0.12


func _fx_once() -> void:
	fx_done = true
	# --- 1. framing A1: everything inside 1600x900 with real margins ---
	# Boss frame widened so bar writers (576*frac everywhere) fit the bg
	# exactly: no overflow, no _sf_ clamp underfill. Top margin 12,
	# right gap to status card (1046) is 24, left clear of minimap (192).
	if ctl_boss_frame:
		ctl_boss_frame.position = Vector2(338, 12); ctl_boss_frame.size = Vector2(684, 84)
	if boss_portrait:
		boss_portrait.position = Vector2(350, 18); boss_portrait.size = Vector2(68, 68)
	if boss_name_label:
		boss_name_label.position = Vector2(430, 16); boss_name_label.size = Vector2(580, 28)
	if boss_bar_bg:
		boss_bar_bg.position = Vector2(430, 50); boss_bar_bg.size = Vector2(580, 22)
	if boss_bar:
		boss_bar.position = Vector2(432, 52); boss_bar.size.y = 18
	# Region title below boss frame (was y64, overlapping frame 4..88);
	# label inside its backing. Clear of status card (x>=1046).
	if hud_region_bg:
		hud_region_bg.position = Vector2(560, 104); hud_region_bg.size = Vector2(480, 48)
	if hud_region:
		hud_region.position = Vector2(570, 108); hud_region.size = Vector2(460, 40)
	# Quick bar / subtitle / prompt / dialogue stack already disjoint
	# (596..678 / 696..728 / 736..778 / 800..852); assert in smoke.
	# --- 6. controls: hitboxes >=48, heavy label parity, stick contrast ---
	for id in touch_buttons:
		var b := touch_buttons[id] as Button
		if not is_instance_valid(b) or id == "potion":
			continue
		if b.size.x < 48.0 or b.size.y < 48.0:
			var c := b.position + b.size * 0.5
			b.size = Vector2(maxf(b.size.x, 48.0), maxf(b.size.y, 48.0))
			b.custom_minimum_size = b.size
			b.position = c - b.size * 0.5
	if touch_buttons.has("heavy"):
		var hb := touch_buttons["heavy"] as Button
		hb.tooltip_text = "ضربة الحديد"
		if hb.has_meta("ctl_label"):
			var hl := hb.get_meta("ctl_label") as Label
			hl.text = "ضربة الحديد" # parity: label == tooltip == heavy_btn
			hl.add_theme_font_size_override("font_size", 16) # was 14 vs attack 16
	# Interact padlock: drawn (no emoji glyph risk), child of the button,
	# sits above the تفاعل label; visibility driven per-frame by prompt.
	if touch_buttons.has("interact"):
		var ib := touch_buttons["interact"] as Button
		fx_lock = Control.new()
		fx_lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx_lock.set_anchors_preset(Control.PRESET_CENTER)
		fx_lock.offset_left = -13; fx_lock.offset_right = 13
		fx_lock.offset_top = -34; fx_lock.offset_bottom = -4
		var shackle := Panel.new()
		shackle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shackle.position = Vector2(5, 0); shackle.size = Vector2(16, 16)
		shackle.add_theme_stylebox_override("panel", _ctl_style(8, Color(0, 0, 0, 0), Color("#F2B544"), 3))
		fx_lock.add_child(shackle)
		var body := Panel.new()
		body.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.position = Vector2(2, 12); body.size = Vector2(22, 17)
		body.add_theme_stylebox_override("panel", _ctl_style(4, Color(0.10, 0.09, 0.07, 0.95), Color("#F2B544"), 2))
		fx_lock.add_child(body)
		ib.add_child(fx_lock)
	# Joystick contrast: dark backing disc behind the base sprite so the
	# ring reads on bright ground; geometry/input untouched.
	if hud_layer and ctl_stick_base_rect:
		fx_stick_backing = Panel.new()
		fx_stick_backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx_stick_backing.size = Vector2(148, 148)
		fx_stick_backing.position = stick_base - Vector2(74, 74)
		fx_stick_backing.add_theme_stylebox_override("panel", _ctl_style(74, Color(0.03, 0.04, 0.06, 0.42), Color(0.95, 0.71, 0.27, 0.55), 2))
		hud_layer.add_child(fx_stick_backing)
		hud_layer.move_child(fx_stick_backing, ctl_stick_base_rect.get_index())
	# --- 5. tower readability: floor tint + gold rim + bottom orbs ---
	fx_tower_floor = Polygon2D.new()
	var a := VT_ARENA
	fx_tower_floor.polygon = PackedVector2Array([a.position, a.position + Vector2(a.size.x, 0), a.position + a.size, a.position + Vector2(0, a.size.y)])
	fx_tower_floor.color = Color(0.10, 0.12, 0.22, 0.20)
	fx_tower_floor.z_index = -60 # above ground tiles, below entities
	add_child(fx_tower_floor)
	var rim_specs := [
		[Vector2(a.position.x, a.position.y), Vector2(a.size.x, 6)],
		[Vector2(a.position.x, a.position.y + a.size.y - 6), Vector2(a.size.x, 6)],
		[Vector2(a.position.x, a.position.y), Vector2(6, a.size.y)],
		[Vector2(a.position.x + a.size.x - 6, a.position.y), Vector2(6, a.size.y)]]
	for spec in rim_specs:
		var rim := Polygon2D.new()
		var p: Vector2 = spec[0]; var s: Vector2 = spec[1]
		rim.polygon = PackedVector2Array([p, p + Vector2(s.x, 0), p + s, p + Vector2(0, s.y)])
		rim.color = Color(0.95, 0.71, 0.27, 0.55)
		rim.z_index = -55
		add_child(rim)
		fx_tower_rim.append(rim)
	# Bottom brazier orbs sat on the arena south edge, hidden behind the
	# quick bar at the south wall: lift visuals 64 world px (96 screen).
	fx_tower_bottom_shifted = 0
	for pr in prop_sprites:
		var pp: Vector2 = pr["pos"]
		var spr_v: Variant = pr.get("spr")
		if spr_v and is_instance_valid(spr_v) and a.has_point(pp) and pp.y > a.position.y + a.size.y - 40.0:
			(spr_v as Sprite2D).position.y -= 64.0
			fx_tower_bottom_shifted += 1
	fx_prev_region = region
	fx_prev_vt = "%s:%d" % [str(vt_active), vt_floor]
	fx_prev_boss = boss_bar.visible if boss_bar else false
	fx_prev_status = hud_status.text if hud_status else ""


func _fx_loot_tidy() -> void:
	# 4. Loot: toned beam, tight de-overlapped labels, weapon = bare
	# transparent sprite (no square card). One pass per drop.
	for i in range(td_drops.size()):
		var drop: Dictionary = td_drops[i]
		if bool(drop.get("fx_done", false)):
			continue
		var root_v: Variant = drop.get("root")
		if not root_v or not is_instance_valid(root_v):
			continue
		drop["fx_done"] = true
		var root := root_v as Node2D
		var kids := root.get_children()
		# children: 3 beam columns, glow, frame, edge, icon, label
		for k in range(mini(3, kids.size())):
			var col := kids[k] as Polygon2D
			if col:
				var pts := col.polygon
				for j in range(pts.size()):
					pts[j].y = maxf(pts[j].y * 0.55, -30.0) # height toned
					pts[j].x *= 0.8
				col.polygon = pts
				col.color.a *= 0.55 # alpha toned
		if kids.size() > 3 and kids[3] is Polygon2D:
			(kids[3] as Polygon2D).color.a = 0.16
		var is_weapon: bool = WEAPONS.has(String(drop.get("item", "")))
		if kids.size() > 5:
			if is_weapon:
				(kids[4] as CanvasItem).visible = false # frame card gone
				(kids[5] as CanvasItem).visible = false # edge gone
			elif kids[4] is Polygon2D:
				(kids[4] as Polygon2D).color.a = 0.45
		if kids.size() > 6 and kids[6] is Sprite2D:
			var icon := kids[6] as Sprite2D
			if is_weapon and icon.texture:
				var iw := float(icon.texture.get_width())
				icon.scale = Vector2.ONE * (44.0 / maxf(iw, 1.0)) # readable bare sprite
				icon.position = Vector2(0, -26)
		if kids.size() > 7 and kids[7] is Label:
			var label := kids[7] as Label
			# de-overlap: stagger by earlier drops within 110px
			var near := 0
			for j in range(i):
				var other: Dictionary = td_drops[j]
				if (other["pos"] as Vector2).distance_to(drop["pos"]) < 110.0:
					near += 1
			var rare: bool = String(drop.get("rarity", "")) in ["rare", "epic", "legendary"]
			label.size = Vector2(170, 44) # tight (was 220x52)
			label.position = Vector2(-85, (-68.0 if rare else -58.0) - float(mini(near, 3)) * 20.0)
			label.add_theme_font_size_override("font_size", 15)
			drop["fx_label_y"] = label.position.y


func _fx_tick() -> void:
	if not fx_done:
		_fx_once()
	var delta := minf(get_process_delta_time(), 0.05)
	# --- 2. stale messages: flush on region / tower / boss transitions ---
	var vt_key := "%s:%d" % [str(vt_active), vt_floor]
	var boss_now: bool = boss_bar.visible if boss_bar else false
	if game_started and (region != fx_prev_region or vt_key != fx_prev_vt or (boss_now and not fx_prev_boss)):
		_fx_flush_toasts(hud_status != null and hud_status.text != fx_prev_status)
	fx_prev_region = region; fx_prev_vt = vt_key; fx_prev_boss = boss_now
	fx_prev_status = hud_status.text if hud_status else ""
	# bottom-center single owner (verify _sf_ arbiter, close gaps):
	# service/pause/title own the screen; toast+prompt never stack there.
	if (service_open or paused or not game_started) and hud_status:
		hud_status.visible = false
		if ui_subtitle_scrim: ui_subtitle_scrim.visible = false
		if prompt_label: prompt_label.visible = false
	# --- 3. dialogue: expiry advances queue; sustained movement dismisses ---
	if dialogue_box and dialogue_box.visible:
		if fx_dlg_current == "" and dialogue_label:
			fx_dlg_current = dialogue_label.text # Rasif direct-set path
		fx_dlg_age += delta
		var moving: bool = hero_moving or (stick_active and stick_vector.length() > 0.45)
		fx_move_t = fx_move_t + delta if moving else 0.0
		if fx_dlg_age > 1.2 and fx_move_t > 0.6:
			_fx_dismiss_dialogue()
	elif not fx_dlg_queue.is_empty() and game_started and not service_open:
		_fx_dismiss_dialogue() # timer expiry hid box: show next in sequence
	else:
		fx_dlg_current = ""; fx_dlg_age = 0.0; fx_move_t = 0.0
	# --- 4. loot presentation ---
	_fx_loot_tidy()
	# --- 6. drawer auto-collapse in combat/boss, reopen when safe ---
	fx_scan_t -= delta
	if fx_scan_t <= 0.0:
		fx_scan_t = 0.25
		fx_in_combat = boss_now
		if not fx_in_combat and game_started:
			for m in monsters:
				if m.get("alive", false) and String(m.get("state", "")) in ["chase", "telegraph", "dash", "strafe"] and progression.player_pos.distance_to(m["pos"]) < 300.0:
					fx_in_combat = true
					break
	if fx_in_combat and ui_drawer_open:
		ui_drawer_open = false
		fx_drawer_auto = true
		fx_safe_t = 0.0
		if ui_drawer_toggle: ui_drawer_toggle.text = "أدوات"
	elif fx_drawer_auto and not fx_in_combat:
		fx_safe_t += delta
		if fx_safe_t > 2.5:
			ui_drawer_open = false # P1-4: calm HUD stays closed; player reopens أدوات
			fx_drawer_auto = false
			if ui_drawer_toggle: ui_drawer_toggle.text = "أدوات"
	# interact padlock state from prompt (tower task line is not a target)
	var prompt_txt := prompt_label.text if prompt_label else ""
	fx_interact_locked = not prompt_txt.contains("تفاعل")
	if fx_lock and is_instance_valid(fx_lock):
		fx_lock.visible = fx_interact_locked and game_started
	if touch_buttons.has("interact"):
		var ib := touch_buttons["interact"] as Button
		if is_instance_valid(ib) and not ib.is_pressed():
			ib.modulate.a = 0.48 if fx_interact_locked else 0.95
	# joystick contrast (idle was 0.60 over bright ground)
	if ctl_stick_base_rect and is_instance_valid(ctl_stick_base_rect):
		ctl_stick_base_rect.modulate = Color(1.12, 1.12, 1.12, 1.0 if stick_active else 0.88)
	if stick_knob_poly and is_instance_valid(stick_knob_poly):
		stick_knob_poly.modulate.a = 1.0
	if fx_stick_backing and is_instance_valid(fx_stick_backing):
		fx_stick_backing.position = stick_base - Vector2(74, 74)
		fx_stick_backing.visible = game_started and ctl_stick_base_rect != null and ctl_stick_base_rect.visible
	# --- 7. forest fog: z above entities, alpha floor, tighter wrap ---
	if vf3_done and not vf3_fog.is_empty():
		var reg := _mx_region_at(progression.player_pos)
		var target := _fx_fog_target(reg)
		if vf3_fog_alpha < target:
			vf3_fog_alpha = minf(target, vf3_fog_alpha + delta * 0.25) # reach visible fast
		for f_v in vf3_fog:
			if f_v and is_instance_valid(f_v):
				var f := f_v as Sprite2D
				f.z_index = 3950 # above entity depth band (<=3900), below labels/HUD
				f.visible = game_started
				var off: Vector2 = f.get_meta("off")
				off.x = wrapf(off.x, -700.0, 700.0)
				off.y = clampf(off.y, -320.0, 320.0)
				f.set_meta("off", off)
				if f.modulate.a < target * 0.85:
					f.modulate.a = target * 0.85



# _fxw_ boss death sequence + icon wiring (fix-remaining integration)
func _fx_boss_death_seq(spr: Sprite2D, file: String) -> void:
	if not is_instance_valid(spr): return
	spr.texture = _tex("res://assets/sprites/%s_death_1_v01.png" % file)
	get_tree().create_timer(0.35).timeout.connect(func() -> void:
		if is_instance_valid(spr): spr.texture = _tex("res://assets/sprites/%s_death_2_v01.png" % file))
	get_tree().create_timer(0.75).timeout.connect(func() -> void:
		if is_instance_valid(spr): spr.texture = _tex("res://assets/sprites/%s_death_3_v01.png" % file))
