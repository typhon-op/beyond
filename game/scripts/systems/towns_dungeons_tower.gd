extends "res://scripts/systems/economy_inventory.gd"

## Beyond the Veil — towns, dungeons, tower, pets/mounts, enchant.
## P3-5 module split: part of one inheritance chain (state_data -> ... -> save_title_flow -> main.gd).
## Shared state lives in state_data.gd; callees are always in this or an earlier file.




func _p23_trigger_trick(m: Dictionary) -> bool:
	# Fire this mob's trick through the same strike path the AI uses after
	# its telegraph (charger dash, kiter projectile, summon, split, ...).
	m["trick_fired"] = true
	if _p23_trick(m) == "shielded" and int(m["shield"]) <= 0:
		m["shield"] = int(MONSTER_TYPES[m["type"]]["shield"])
	var to_hero: Vector2 = progression.player_pos - m["pos"]
	_monster_strike(m, to_hero.length(), to_hero)
	return true


func damage_hero(raw_dmg: int, acc: int) -> bool:
	if hero_dead:
		return false
	if dodge_timer > 0.0:
		_idea_perfect_dodge() # gameplay/sound: perfect dodge slow-mo + cue
		return false
	var dodge_bonus := int(round(float(progression.stat_value("agility")) * 0.5 + _pet_bonus("dodge") * 100.0 + (2.0 if progression.equipped_armor == "armor_nebula_cloak" else 0.0)))
	if not force_hit and rng.randi_range(1, 100) > hit_chance(acc, 6 + dodge_bonus):
		_floater("أخطأك", progression.player_pos)
		return false
	if progression.equipped_armor == "armor_balcony" and sig_block_ready:
		sig_block_ready = false
		_floater("صدّ درع الشرفة الضربة!", progression.player_pos, Color("#6FC7E8"))
		return false
	var dmg := mitigate(float(raw_dmg) * progression.set_taken_mult() * (0.5 if String(settings.get("difficulty","normal")) == "story" else 1.0) * (1.0 + 0.35 * progression.rebirth_cycle), int((progression.defence() + _p2_socket_def()) * (0.9 if progression.endgame_path == "FALLEN" else 1.0)))
	progression.hero_hp -= dmg
	play_sfx("hero_hurt", true)
	if progression.equipped_weapon == "wpn_mirror_kingslayer": sig_stored_damage = int(round(float(dmg) * 0.10))
	hurt_flash = 0.25
	_fa_start_hurt()
	fr_shake_timer = 0.25 if bool(settings.get("screen_shake", true)) else 0.0 # K08 off switch
	if bool(settings.get("vibration", true)):
		Input.vibrate_handheld(60)
	_gain_meter(12.0)
	_floater("-%d" % dmg, progression.player_pos, Color("#C0392B"))
	_update_hud()
	if progression.hero_hp <= 0:
		_die()
	return true


func _n01_active_boss_id() -> String:
	# N01: which boss (if any) the player fell before; story memory only.
	if boss_active and boss.get("alive", false): return "boss_bridge_keeper"
	if ra_boss_active != "" and ra_bosses.get(ra_boss_active, {}).get("alive", false): return String(RA_BOSS_DEFS[ra_boss_active]["id"])
	if rb_boss_active != "" and rb_bosses.get(rb_boss_active, {}).get("alive", false): return String(RB_BOSS_DEFS[rb_boss_active]["id"])
	if rc_boss_active != "" and rc_bosses.get(rc_boss_active, {}).get("alive", false): return String(RC_BOSS_DEFS[rc_boss_active]["id"])
	if fr_warden_active != "" and fr_wardens.get(fr_warden_active, {}).get("alive", false): return String(FR_WARDENS[fr_warden_active]["id"])
	if vt_active and vt_boss.get("alive", false) and vt_floor == 6: return "boss_proud"
	if vt_active and vt_boss.get("alive", false) and vt_floor == 9: return "boss_qabid"
	return ""


func _die() -> void:
	play_sfx("hero_death")
	narrative.record_death(_n01_active_boss_id()) # N01, before boss resets below
	_fa_start_death(progression.player_pos)
	hero_dead = true
	var dropped := progression.count("seal_fals") / 2
	progression.add_item("seal_fals", -dropped)
	progression.ash_pile_seals += dropped
	progression.ash_pile_pos = progression.player_pos
	ash_pile_poly.position = progression.ash_pile_pos - Vector2(32, 28)
	ash_pile_poly.visible = progression.ash_pile_seals > 0
	meter = 0.0
	_p2_on_death()
	_vs_boss_reset()
	_ra_boss_reset_all()
	_rb_boss_reset_all()
	_rc_boss_reset_all()
	var shrines := {"hub": flame_pos, "valley": shrine_valley_pos, "forest": ra_shrine_forest, "marsh": ra_shrine_marsh, "desert": rb_shrine_desert, "heights": rb_shrine_heights, "ruins": rc_shrine_ruins, "throne": rc_shrine_throne, "waste": rc_shrine_waste}
	for mx_id in MX_SHRINES:
		shrines[mx_id] = MX_SHRINES[mx_id]["pos"]
	for fr_id in FR_SHRINES:
		shrines[fr_id] = FR_SHRINES[fr_id]["pos"]
	var death_pos := progression.player_pos
	var best := "hub"
	var best_d := 1e18
	for sh in shrines:
		if sh == "hub" or sh in progression.lit_shrines:
			var d := death_pos.distance_squared_to(shrines[sh])
			if d < best_d:
				best_d = d; best = sh
	progression.last_shrine = best
	progression.player_pos = shrines[best] + Vector2(60, 30)
	progression.hero_hp = progression.max_hp()
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos; camera.reset_smoothing()
	hero_dead = false
	region = String(_mx_all_shrines().get(best, {}).get("region", best))
	_fr_reset_wardens()
	_p22_cleanup() # P2-2 death never soft-locks a dungeon
	_lair_cleanup() # v2.3 death keeps opened lair, resets session
	_update_hud("سقطتَ... واستيقظت عند أقرب مقام. رمادك يحمل %s." % ProgressionData.format_seals_ar(progression.ash_pile_seals))
	_show_region(_mx_shrine_name(best))
	_fr_chunk_manager(true)
	_set_ambience(region)


func strike_node(n: Dictionary) -> String:
	if n.is_empty() or n["depleted"]:
		return ""
	var _nt: Dictionary = NODE_TYPES[n["type"]]
	var _tier := int(_nt.get("tier", 1))
	if not progression.can_gather(String(_nt["skill"]), _tier):
		var _fam := progression.tool_family_for_skill(String(_nt["skill"]))
		_update_hud("تحتاج %s (درجة %d) لجمع %s." % [progression.tool_name_ar(_fam, _tier), _tier, _nt["name_ar"]])
		play_sfx("ui_click")
		return "tool_tier"
	play_sfx("mine" if String(NODE_TYPES[n["type"]]["skill"]) == "mining" else "chop", true)
	n["strikes_left"] = int(n["strikes_left"]) - 1
	(n["poly"] as Sprite2D).position.x += rng.randf_range(-2, 2)
	if int(n["strikes_left"]) > 0:
		_update_hud("%s... %d ضربات باقية" % [NODE_TYPES[n["type"]]["name_ar"], int(n["strikes_left"])])
		return "strike"
	var t: Dictionary = NODE_TYPES[n["type"]]
	var amount := rng.randi_range(int(t["yield_min"]), int(t["yield_max"])) + _p2_gather_bonus() + (1 if (_p25_perk(String(t["skill"]), "a") or _p25_perk(String(t["skill"]), "c")) and rng.randf() < 0.25 else 0)
	if String(t["yield_id"]) == "mat_cold_iron_ore" and progression.count("wpn_cold_sword") == 0:
		# guarantee: first two iron nodes always yield >=3 ore total (first sword)
		amount = maxi(amount, mini(2, 3 - progression.count("mat_cold_iron_ore")))
	if String(t["yield_id"]) in ["mat_warm_ash", "mat_waste_ash", "mat_ash_wood"] and _pet_bonus("ash_yield") > 0.0 and rng.randf() < _pet_bonus("ash_yield"):
		amount += 1
		_floater("خنفساء الرماد وجدت رمادًا إضافيًا!", progression.player_pos, Color("#D8D2C4"))
	if String(t["yield_id"]) == "mat_cold_iron_ore":
		_gain_ore(amount)
	else:
		progression.add_item(String(t["yield_id"]), amount)
	_p27_daily_progress("gather", "", amount) # P2-7 daily
	_qst_event("gather", String(t["yield_id"]), amount) # P2-6 quest gather
	n["depleted"] = true
	n["respawn"] = float(t["respawn"])
	(n["poly"] as Sprite2D).modulate.a = 0.3
	play_sfx("pickup")
	_gain_xp(String(t["skill"]), int(t["xp"]))
	_update_hud("+%d %s" % [amount, _item_name(t["yield_id"])])
	return "depleted"


# ---------- monster AI (telegraphed, no contact damage) ----------
func _update_monster(m: Dictionary, delta: float) -> void:
	var t: Dictionary = MONSTER_TYPES[m["type"]]
	# v1.1 perf: AI sleeps beyond 900px (map-expansion.md)
	if m["alive"] and progression.player_pos.distance_to(m["pos"]) > 900.0 and int(m.get("poison_stacks", 0)) == 0:
		(m["poly"] as Sprite2D).visible = false
		(m["bar"] as Polygon2D).visible = false
		(m["bar_bg"] as Polygon2D).visible = false
		return
	if m["alive"]:
		delta = _st_status_tick(m, delta)
		if delta <= 0.0:
			_sync_monster(m)
			return
	if not m["alive"]:
		m["respawn"] = float(m["respawn"]) - delta
		if float(m["respawn"]) <= 0.0 and not m.get("summoned", false) and progression.player_pos.distance_to(m["spawn"]) > 320.0:
			m["hp"] = int(float(t["hp"]) * float(m.get("hp_mult", 1.0))); m["shield"] = int(t["shield"]); m["pos"] = m["spawn"]
			m["alive"] = true; m["state"] = "idle"
			m["buildup"] = {"blunt": 0.0, "slashing": 0.0, "piercing": 0.0}
			m["poison_stacks"] = 0
		_sync_monster(m)
		return
	m["summon_cd"] = maxf(0.0, float(m.get("summon_cd", 0.0)) - delta)
	m["flash"] = maxf(0.0, float(m["flash"]) - delta)
	m["cooldown"] = maxf(0.0, float(m["cooldown"]) - delta)
	m["stun_immune"] = maxf(0.0, float(m["stun_immune"]) - delta)
	m["buildup_idle"] = float(m["buildup_idle"]) + delta
	if float(m["buildup_idle"]) > 3.0:
		for k in m["buildup"]:
			m["buildup"][k] = maxf(0.0, float(m["buildup"][k]) - 5.0 * delta)
	if int(m["poison_stacks"]) > 0:
		m["poison_timer"] = float(m["poison_timer"]) - delta
		m["poison_tick"] = float(m["poison_tick"]) + delta
		if float(m["poison_tick"]) >= 1.0:
			m["poison_tick"] = 0.0
			_apply_damage(m, maxi(1, int(round(maxf(1.5 * int(m["poison_stacks"]), float(m.get("poison_tick_dmg", 0.0)))))))
			if not m["alive"]:
				return
		if float(m["poison_timer"]) <= 0.0:
			m["poison_stacks"] = 0
	if float(m["stun"]) > 0.0 or float(m["stagger"]) > 0.0:
		m["stun"] = maxf(0.0, float(m["stun"]) - delta)
		m["stagger"] = maxf(0.0, float(m["stagger"]) - delta)
		_sync_monster(m)
		return
	var to_hero: Vector2 = progression.player_pos - m["pos"]
	var dist := to_hero.length()
	var in_hub := (progression.player_pos.x < HUB_X and progression.player_pos.y >= 0.0 and progression.player_pos.y < 900.0) or _p21_in_safe_zone(progression.player_pos) or _p21_in_safe_zone(m["pos"]) or _f2_in_safe_zone(progression.player_pos) or _f2_in_safe_zone(m["pos"]) # F2 start/shrine safe zone
	if dist > float(t["aggro"]) * (1.2 if progression.endgame_path == "FALLEN" else 1.0) * (1.15 if _fr_is_night() else 1.0) or in_hub or m["pos"].distance_to(m["spawn"]) > 420.0:
		if m["pos"].distance_to(m["spawn"]) > 8.0:
			m["pos"] = m["pos"].move_toward(m["spawn"], float(t["speed"]) * delta)
		else:
			m["hp"] = int(t["hp"]) # leash reset heals
		m["state"] = "idle"
		_sync_monster(m)
		return
	m["timer"] = float(m["timer"]) - delta
	match String(m["state"]):
		"idle", "chase":
			match String(m["type"]):
				"crawler":
					if dist > 36.0:
						m["pos"] = m["pos"].move_toward(progression.player_pos, float(t["speed"]) * delta)
					elif float(m["cooldown"]) <= 0.0:
						_p23_try_telegraph(m, 0.50)
				"dancer":
					if dist > 90.0:
						m["pos"] = m["pos"].move_toward(progression.player_pos, float(t["speed"]) * delta)
					elif float(m["cooldown"]) <= 0.0:
						m["state"] = "strafe"; m["timer"] = 1.0
						m["strafe_dir"] = 1.0 if rng.randf() < 0.5 else -1.0
				"ayn_alzill", "nasij_saghir", "difdaa_alatma", "haris_alsitar", "ghatis_saghir", "saratan_alnuhas", "sayyad_alqasab", "wahsh_altin", "sand_crawler", "shade_thief", "heat_blower", "bone_camel", "frost_wolf", "foundry_guard", "ice_sculptor", "iron_bear", "shahid_alhibr", "kalb_alahd", "thuban_albarq", "haris_alarchive", "qadi_ghariq", "zill_al_arsh", "haris_alfaragh", "hamsa_saghira", "jidhr_jai", "ramad_mashi", "haris_albawwar":
					# RA/RB generic: ranged types keep distance, melee chase
					if _p23_trick(m) in P23_RANGED_TRICKS: # P2-3 kiter/poisoner/volley keep distance
						if dist < 150.0:
							m["pos"] = m["pos"].move_toward(progression.player_pos, -float(t["speed"]) * delta)
						elif dist > 210.0:
							m["pos"] = m["pos"].move_toward(progression.player_pos, float(t["speed"]) * delta)
						if float(m["cooldown"]) <= 0.0 and dist < 300.0:
							_p23_try_telegraph(m, 0.55)
					elif dist > 42.0:
						m["pos"] = m["pos"].move_toward(progression.player_pos, float(t["speed"]) * delta)
					elif float(m["cooldown"]) <= 0.0:
						_p23_try_telegraph(m, 0.5)
				"blower":
					if dist < 140.0:
						m["pos"] = m["pos"].move_toward(progression.player_pos, -float(t["speed"]) * delta)
					elif dist > 180.0:
						m["pos"] = m["pos"].move_toward(progression.player_pos, float(t["speed"]) * delta)
					if float(m["cooldown"]) <= 0.0:
						_p23_try_telegraph(m, 0.55 if dist <= 60.0 else 0.60)
		"strafe":
			var side := to_hero.normalized().orthogonal() * float(m["strafe_dir"])
			m["pos"] += side * float(t["speed"]) * delta
			if float(m["timer"]) <= 0.0:
				_p23_try_telegraph(m, 0.55) # K03 >=0.5s warning
				m["dash_dir"] = to_hero.normalized()
		"telegraph":
			if float(m["timer"]) <= 0.0:
				_monster_strike(m, dist, to_hero)
		"dash":
			m["pos"] += m["dash_dir"] * 380.0 * delta
			if not m.get("dash_hit", false) and dist < 34.0:
				m["dash_hit"] = true
				damage_hero(int(t["dmg"]), int(t["acc"]))
			if float(m["timer"]) <= 0.0:
				m["state"] = "recover"; m["timer"] = 0.8
		"recover":
			if float(m["timer"]) <= 0.0:
				m["state"] = "chase"
	if m["alive"]:
		m["pos"] = _fxc_resolve(m["pos"], 16.0) # _fxc_ hook: mobs respect houses/stalls
	_sync_monster(m)


func _monster_strike(m: Dictionary, dist: float, to_hero: Vector2) -> void:
	var t: Dictionary = MONSTER_TYPES[m["type"]]
	if float(m.get("elem_status", {}).get("blind", 0.0)) > 0.0 and rng.randf() < 0.40:
		_floater("أعمى! أخطأك", m["pos"], Color("#6A4A8C"))
		m["cooldown"] = 1.8; m["state"] = "recover"; m["timer"] = 0.8
		return
	match String(m["type"]):
		"crawler":
			if dist <= 52.0:
				damage_hero(int(t["dmg"]), int(t["acc"]))
			m["cooldown"] = 1.4; m["state"] = "chase"
		"dancer":
			m["dash_dir"] = to_hero.normalized()
			m["dash_hit"] = false
			m["state"] = "dash"; m["timer"] = 0.32; m["cooldown"] = 2.2
		"ayn_alzill", "nasij_saghir", "difdaa_alatma", "haris_alsitar", "ghatis_saghir", "saratan_alnuhas", "sayyad_alqasab", "wahsh_altin":
			_ra_monster_strike(m, dist, to_hero)
		"sand_crawler", "shade_thief", "heat_blower", "bone_camel", "frost_wolf", "foundry_guard", "ice_sculptor", "iron_bear":
			_rb_monster_strike(m, dist, to_hero)
		"shahid_alhibr", "kalb_alahd", "thuban_albarq", "haris_alarchive", "qadi_ghariq", "zill_al_arsh", "haris_alfaragh", "hamsa_saghira", "jidhr_jai", "ramad_mashi", "haris_albawwar":
			_rc_monster_strike(m, dist, to_hero)
		"blower":
			if dist <= 60.0:
				if dist <= 76.0:
					damage_hero(int(t["dmg"]), int(t["acc"]))
			else:
				projectiles.append({"pos": m["pos"] + Vector2(0, -30),
					"vel": to_hero.normalized() * 220.0,
					"poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", m["pos"] + Vector2(-16, -46), 1.0, 3950),
					"dmg": int(t["dmg"]), "acc": int(t["acc"]), "life": 3.0})
			m["cooldown"] = 2.6; m["state"] = "chase"


func _ra_monster_strike(m: Dictionary, dist: float, to_hero: Vector2) -> void:
	var t: Dictionary = MONSTER_TYPES[m["type"]]
	var typ := String(m["type"])
	if typ in ["ayn_alzill", "difdaa_alatma", "sayyad_alqasab"]:
		# telegraphed projectile; frog/spear poison
		projectiles.append({"pos": m["pos"] + Vector2(0, -30), "vel": to_hero.normalized() * 240.0,
			"poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", m["pos"], 1.0, 3950),
			"dmg": int(t["dmg"]), "acc": int(t["acc"]), "life": 3.0, "poison": _p23_trick(m) == "poisoner"})
		m["cooldown"] = 2.4
	elif typ == "ghatis_saghir":
		# ambush lunge (ripple telegraph was state)
		m["pos"] = m["pos"].move_toward(progression.player_pos, 120.0)
		if dist <= 90.0: damage_hero(int(t["dmg"]), int(t["acc"]))
		m["cooldown"] = 2.2
	elif typ == "wahsh_altin":
		if dist <= 110.0:
			damage_hero(int(t["dmg"]), int(t["acc"]))
			progression.player_pos = progression.player_pos.move_toward(m["pos"], 50.0) # vortex pull
		m["cooldown"] = 2.8
		if int(m["hp"]) < int(t["hp"]) / 2 and not m.get("split", false):
			m["split"] = true
			_add_monster("ghatis_saghir", m["pos"] + Vector2(70, 40))
			_floater("انقسم وحش الطين!", m["pos"], Color("#B87333"))
	else:
		_p23_maybe_summon(m, "ayn_alzill") # nasij_saghir summoner trick
		if dist <= 64.0:
			if damage_hero(int(t["dmg"]), int(t["acc"])) and _p23_trick(m) in ["summoner", "poisoner"]:
				ra_hero_poison = 5.0
			if _p23_trick(m) == "summoner": ra_hero_slow = 2.0
			if _p23_trick(m) == "charger":
				progression.player_pos += (progression.player_pos - m["pos"]).normalized() * 36.0
		m["cooldown"] = 1.8
	m["state"] = "recover"; m["timer"] = 0.8


func _ra_interact() -> String:
	var pos := progression.player_pos
	if pos.distance_to(ra_shrine_forest) <= 80.0:
		_ra_open_shrine("forest"); return "ra_shrine_forest"
	if pos.distance_to(ra_shrine_marsh) <= 80.0:
		_ra_open_shrine("marsh"); return "ra_shrine_marsh"
	for b in ra_braziers:
		if not b["lit"] and pos.distance_to(b["pos"]) <= 80.0:
			b["lit"] = true
			(b["spr"] as Sprite2D).modulate = Color.WHITE
			play_sfx("shrine_rest")
			var lit := 0
			for bb in ra_braziers: lit += 1 if bb["lit"] else 0
			_update_hud("أشعلتَ موقدًا (%d/٤)." % lit)
			if lit >= 4 and ra_boss_active == "nassaj":
				_ra_blind_nassaj()
			return "brazier_lit"
	for b in ra_bells:
		if pos.distance_to(b["pos"]) <= 80.0:
			play_sfx("boss_intro")
			if ra_boss_active == "ghawwas" and float(ra_bosses["ghawwas"]["stagger"]) <= 0.0:
				ra_bosses["ghawwas"]["stagger"] = 2.0
				_floater("صوت الجرس يصعق الغوّاص!", ra_bosses["ghawwas"]["pos"], Color("#6FC7E8"))
			_update_hud("رنّ جرس النحاس فوق الماء.")
			return "bell"
	for pool in ra_bait_pools:
		if pos.distance_to(pool) <= 90.0:
			return _ra_throw_bait()
	return ""


func _ra_open_shrine(which: String) -> void:
	# rest like VS shrine + echo refresh + travel + region crafting
	if not (which in progression.lit_shrines):
		progression.lit_shrines.append(which)
	progression.last_shrine = which
	progression.hero_hp = progression.max_hp()
	ra_hero_poison = 0.0
	for key in RA_BOSS_DEFS:
		if String(RA_BOSS_DEFS[key]["id"]) in progression.defeated_bosses:
			progression.ra_echo_ready[key] = true
			_ra_boss_reset(key)
	play_sfx("shrine_rest")
	var title := "مقام غابة العُتْمَة" if which == "forest" else "مقام سَبْخَة النُّحاس"
	var lore := "«في الغابة، من يختبئ يُملَك. ومن يقف في النور... لا يراه الملك.»" if which == "forest" else "«السبخة لا تسرق. السبخة تحتفظ.»"
	var actions: Array = [
		["سفر إلى عَتَبَة الرَّماد", func() -> void: _ra_travel("hub")],
		["سفر إلى مقام الغابة", func() -> void: _ra_travel("forest")],
		["سفر إلى مقام السبخة", func() -> void: _ra_travel("marsh")],
		["سفر إلى مقام الصحراء", func() -> void: _rb_travel("desert")],
		["سفر إلى مقام المرتفعات", func() -> void: _rb_travel("heights")],
	]
	if which == "forest":
		actions.append(["صنع: ترياق / كتاب سمّ / قوس / عباءة / فانوس+", func() -> void: _ra_craft_forest(); _ra_open_shrine(which)])
	else:
		actions.append(["صنع: حذاء سبخة / درع نحاس / سمك مملّح", func() -> void: _ra_craft_marsh(); _ra_open_shrine(which)])
	actions.append(["عصا وكتب (سحر)", func() -> void: _st_open_craft(which)])
	actions.append(["سفر إلى مقام بعيد...", func() -> void: _mx_travel_menu(0)])
	_vs_open_service(title, lore + "\nالشظايا: %d/٦ · صحتك كاملة." % progression.seal_shards.size(), actions)
	autosave()


func _ra_physics(delta: float) -> void:
	ra_hero_slow = maxf(0.0, ra_hero_slow - delta)
	# darkness overlay in forest (lantern shrinks it)
	if ra_dark_overlay:
		var dark_reg := _mx_region_at(progression.player_pos)
		var in_forest := dark_reg in ["forest", "nebula"] or (progression.player_pos.x >= 240.0 and progression.player_pos.x < 2400.0 and progression.player_pos.y >= -900.0 and progression.player_pos.y < 0.0)
		var alpha := 0.0
		if in_forest:
			alpha = 0.18 if lantern_on and progression.count("lantern_brass_up") > 0 else (0.30 if lantern_on else 0.48)
			if narrative.lore_flags.get("w02_forest_lit", false): alpha *= 0.6
		ra_dark_overlay.color.a = alpha
		ra_dark_overlay.position = progression.player_pos - Vector2(1200, 700)
	# hazards tick
	ra_hazard_tick += delta
	if ra_hazard_tick >= 0.5:
		ra_hazard_tick = 0.0
		if ra_hero_poison > 0.0:
			ra_hero_poison -= 0.5
			if progression.count("item_antidote") > 0 and ra_hero_poison > 4.0:
				progression.add_item("item_antidote", -1)
				ra_hero_poison = 0.0
				_floater("الترياق أوقف السمّ", progression.player_pos, Color("#7FB069"))
			else:
				progression.hero_hp -= 2
				_floater("-2 سمّ", progression.player_pos, Color("#7FB069"))
				_update_hud()
				if progression.hero_hp <= 0: _die()
		for pool in ra_poison_pools:
			if pool.has_point(progression.player_pos) and dodge_timer <= 0.0:
				ra_hero_poison = maxf(ra_hero_poison, 3.0)
	# boss triggers / retreat reset / update
	for key in RA_BOSS_DEFS:
		var b: Dictionary = ra_bosses[key]
		var arena: Rect2 = RA_BOSS_DEFS[key]["arena"]
		if b.get("alive", false) and ra_boss_active == "" and arena.has_point(progression.player_pos):
			_ra_boss_start(key)
		if ra_boss_active == key and b.get("alive", false):
			if not arena.grow(160.0).has_point(progression.player_pos):
				_ra_boss_reset(key)
				ra_boss_active = ""
				boss_bar.visible = false; boss_bar_bg.visible = false; boss_name_label.visible = false
				_update_hud("تراجعتَ. عاد الملك إلى محكمته.")
				return
			_ra_boss_update(key, delta)
			boss_bar.size.x = 576.0 * clampf(float(b["hp"]) / float(b["max_hp"]), 0.0, 1.0)
			boss_bar.color = Color("#6FC7E8") if int(b["shield"]) > 0 else Color("#C0392B")


func _b02_nassaj_snare(b: Dictionary) -> void:
	# B02 delayed attack: thread circle locks hero pos, snaps after 1.1s.
	b["state"] = "tele_snare"; b["timer"] = 1.1
	b["snare_pos"] = progression.player_pos
	_cf_telegraph_decal(770001, progression.player_pos, 85.0, Color(0.55, 0.30, 0.85, 0.42))
	_floater("خيطٌ يُنسج تحت قدميك...", progression.player_pos + Vector2(0, -56), Color("#B48CE8"))


func _ra_boss_update(key: String, delta: float) -> void:
	var b: Dictionary = ra_bosses[key]
	var def: Dictionary = RA_BOSS_DEFS[key]
	var cds: Dictionary = b["cooldowns"]
	for k in cds: cds[k] = maxf(0.0, float(cds[k]) - delta)
	b["flash"] = maxf(0.0, float(b["flash"]) - delta)
	var spr := b["spr"] as Sprite2D
	spr.position = b["pos"] - Vector2(64, 128)
	spr.z_index = _depth_z(b["pos"].y)
	spr.modulate = Color(2, 2, 2) if float(b["flash"]) > 0.0 else (Color(0.75, 0.85, 1.0, 0.8) if b["echo"] else Color.WHITE)
	if float(b["stagger"]) > 0.0:
		b["stagger"] = float(b["stagger"]) - delta
		return
	b["timer"] = float(b["timer"]) - delta
	var dist := progression.player_pos.distance_to(b["pos"])
	var phase := int(b["phase"])
	var arena: Rect2 = def["arena"]
	# ghawwas whirlpool pull P2+
	if key == "ghawwas" and phase >= 2 and dist < 260.0 and dodge_timer <= 0.0:
		progression.player_pos = progression.player_pos.move_toward(b["pos"], 42.0 * delta)
	match String(b["state"]):
		"idle", "chase":
			spr.texture = _tex("res://assets/sprites/%s_move_%d_v01.png" % [def["file"], 1 if int(Time.get_ticks_msec()/280)%2==0 else 2]) if dist > 95.0 else _tex("res://assets/sprites/%s_idle_v01.png" % def["file"]) # A03 idle when stationary
			# nassaj P3 lights-out: hunts by sound; still/slow hero breaks tracking
			var hero_loud: bool = hero_moving and not _ra_in_light(progression.player_pos)
			if key == "nassaj" and phase == 3 and not hero_loud:
				pass # cannot find you
			elif dist > 95.0:
				b["pos"] = b["pos"].move_toward(progression.player_pos, float(def["speed"]) * (1.25 if phase == 3 else 1.0) * delta)
				b["pos"].x = clampf(b["pos"].x, arena.position.x + 40, arena.position.x + arena.size.x - 40)
				b["pos"].y = clampf(b["pos"].y, arena.position.y + 40, arena.position.y + arena.size.y - 40)
			if dist < 105.0 and _ra_boss_cd(b, "sweep", 2.6):
				b["state"] = "tele_sweep"; b["timer"] = 0.6
			elif key == "nassaj" and phase >= 2 and dist > 130.0 and _ra_boss_cd(b, "snare", 9.0):
				_b02_nassaj_snare(b)
			elif key == "ghawwas" and phase >= 1 and dist > 180.0 and _ra_boss_cd(b, "dive", 8.0):
				b["state"] = "tele_dive"; b["timer"] = 0.9
				b["dive_target"] = progression.player_pos # B02: locked, dodgeable
				_cf_telegraph_decal(770002, progression.player_pos, 110.0, Color(0.20, 0.55, 0.75, 0.42))
				_floater("تموّج في الماء...", progression.player_pos, Color("#6FC7E8"))
			elif dist > 150.0 and _ra_boss_cd(b, "fan", 5.5):
				b["state"] = "tele_fan"; b["timer"] = 0.65
			elif phase == 3 and _ra_boss_cd(b, "rain", 11.0):
				b["state"] = "rain"; b["timer"] = 0.1; b["rain_left"] = 7
		"tele_snare":
			spr.texture = _tex("res://assets/sprites/%s_telegraph_v01.png" % def["file"])
			if float(b["timer"]) <= 0.0:
				# delayed thread snaps shut where the hero stood at cast time
				if progression.player_pos.distance_to(b.get("snare_pos", Vector2.ZERO)) <= 85.0 and dodge_timer <= 0.0:
					if damage_hero(int(def["dmg"]) - 2, int(def["acc"])):
						ra_hero_poison = 4.0
					ra_hero_slow = maxf(ra_hero_slow, 1.6)
					_floater("خيط الظلّ يشدّك!", progression.player_pos + Vector2(0, -56), Color("#B48CE8"))
				b["state"] = "recover"; b["timer"] = 1.2 # punish opening
		"tele_sweep", "tele_fan", "tele_dive":
			spr.texture = _tex("res://assets/sprites/%s_telegraph_v01.png" % def["file"])
			if float(b["timer"]) <= 0.0:
				spr.texture = _tex("res://assets/sprites/%s_attack_v01.png" % def["file"]) # A03 strike frame (v04 via _tex)
				match String(b["state"]):
					"tele_sweep":
						if dist <= 115.0:
							if damage_hero(int(def["dmg"]), int(def["acc"])) and key == "nassaj":
								ra_hero_poison = 4.0
							progression.player_pos += (progression.player_pos - b["pos"]).normalized() * 44.0
						b["state"] = "recover"; b["timer"] = 0.9
					"tele_fan":
						var base: Vector2 = (progression.player_pos - b["pos"]).normalized()
						for ang in [-0.4, -0.2, 0.0, 0.2, 0.4]:
							_ra_boss_projectile(b, base.rotated(ang), 230.0, int(def["dmg"]) - 4, key == "nassaj")
						if key == "nassaj": ra_hero_slow = maxf(ra_hero_slow, 0.0) # web shot visual only unless hit
						b["state"] = "recover"; b["timer"] = 0.9
					"tele_dive":
						b["pos"] = b.get("dive_target", progression.player_pos) + Vector2(60, 0) # B02 locked target
						if progression.player_pos.distance_to(b["pos"]) <= 110.0:
							damage_hero(int(def["dmg"]) + 4, int(def["acc"]))
						b["state"] = "recover"; b["timer"] = 1.1 # punish window
		"rain":
			spr.texture = _tex("res://assets/sprites/%s_attack_v01.png" % def["file"]) # A03 channel frame
			if float(b["timer"]) <= 0.0 and int(b.get("rain_left", 0)) > 0:
				b["rain_left"] = int(b["rain_left"]) - 1
				b["timer"] = 0.38
				var target := progression.player_pos + Vector2(rng.randf_range(-110, 110), rng.randf_range(-80, 80))
				projectiles.append({"pos": target + Vector2(0, -240), "vel": Vector2(0, 320),
					"poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", target, 1.0, 3950),
					"dmg": int(def["dmg"]) - 6, "acc": 99, "life": 0.8, "poison": key == "nassaj"})
			if int(b.get("rain_left", 0)) <= 0:
				b["state"] = "recover"; b["timer"] = 0.9
		"recover":
			if float(b["timer"]) <= 0.0:
				b["state"] = "chase"
	if float(b["flash"]) > 0.0: spr.texture = _tex("res://assets/sprites/%s_hurt_v01.png" % def["file"]) # A03 hit frame over flash tint
	_apply_orientation(spr, b) # 4-orientation idle/move swap


func _rb_monster_strike(m: Dictionary, dist: float, to_hero: Vector2) -> void:
	var t: Dictionary = MONSTER_TYPES[m["type"]]
	var typ := String(m["type"])
	if typ in ["heat_blower", "ice_sculptor"]:
		for ang in ([0.0] if typ == "heat_blower" else [-0.3, 0.0, 0.3]):
			projectiles.append({"pos": m["pos"] + Vector2(0, -30), "vel": to_hero.normalized().rotated(ang) * 240.0,
				"poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", m["pos"], 1.0, 3950),
				"dmg": int(t["dmg"]), "acc": int(t["acc"]), "life": 3.0, "poison": false})
		m["cooldown"] = 2.6
	elif typ == "shade_thief":
		# teleport between shade pools, then dash strike; no teleport in open sun
		if _rb_in_shade(m["pos"]) and not rb_shade_zones.is_empty():
			var z: Rect2 = rb_shade_zones[rng.randi_range(0, rb_shade_zones.size() - 1)]
			m["pos"] = z.position + z.size / 2.0
		m["dash_dir"] = to_hero.normalized(); m["dash_hit"] = false
		m["state"] = "dash"; m["timer"] = 0.32; m["cooldown"] = 2.4
		_sync_monster(m)
		return
	elif typ == "sand_crawler":
		m["pos"] = m["pos"].move_toward(progression.player_pos, 90.0)
		if dist <= 80.0: damage_hero(int(t["dmg"]), int(t["acc"]))
		m["cooldown"] = 2.0
	elif typ in ["bone_camel", "iron_bear"]:
		m["dash_dir"] = to_hero.normalized(); m["dash_hit"] = false
		m["state"] = "dash"; m["timer"] = 0.45; m["cooldown"] = 3.0
		_sync_monster(m)
		return
	else:
		if dist <= 72.0:
			damage_hero(int(t["dmg"]), int(t["acc"]))
			progression.player_pos += (progression.player_pos - m["pos"]).normalized() * 36.0
		m["cooldown"] = 2.0
	m["state"] = "recover"; m["timer"] = 0.9


func _rb_open_shrine(which: String) -> void:
	if not (which in progression.lit_shrines):
		progression.lit_shrines.append(which)
	progression.last_shrine = which
	progression.hero_hp = progression.max_hp()
	rb_thirst = 0.0; rb_frost = 0.0
	for key in RB_BOSS_DEFS:
		if String(RB_BOSS_DEFS[key]["id"]) in progression.defeated_bosses:
			progression.rb_echo_ready[key] = true
			_rb_boss_reset(key)
	play_sfx("shrine_rest")
	var title := "مقام صحراء الصَّهْد" if which == "desert" else "مقام مرتفعات الحديد"
	var lore := "«هنا يُشترى الظلّ بالماء.»" if which == "desert" else "«ما بُني هنا لا يموت.»"
	var actions: Array = [
		["سفر إلى عَتَبَة الرَّماد", func() -> void: _rb_travel("hub")],
		["سفر إلى مقام الغابة", func() -> void: _ra_travel("forest")],
		["سفر إلى مقام السبخة", func() -> void: _ra_travel("marsh")],
		["سفر إلى مقام الصحراء", func() -> void: _rb_travel("desert")],
		["سفر إلى مقام المرتفعات", func() -> void: _rb_travel("heights")],
	]
	if which == "desert":
		actions.append(["صنع: قارورة كبيرة / درع ظلّ / سيف زجاج / عدسة", func() -> void: _rb_craft_desert(); _rb_open_shrine(which)])
	else:
		actions.append(["صنع: مطرقة صقيع / عباءة فرو / حذاء مسامير / حساء", func() -> void: _rb_craft_heights(); _rb_open_shrine(which)])
	actions.append(["عصا وكتب (سحر)", func() -> void: _st_open_craft(which)])
	actions.append(["سفر إلى مقام بعيد...", func() -> void: _mx_travel_menu(0)])
	_vs_open_service(title, lore + "\nالشظايا: %d/٦ · صحتك كاملة." % progression.seal_shards.size(), actions)
	autosave()


func _rb_physics(delta: float) -> void:
	rb_hazard_tick += delta
	var reg := _mx_region_at(progression.player_pos)
	if rb_hazard_tick >= 0.5:
		rb_hazard_tick = 0.0
		if reg == "desert":
			var rate := -6.0 if _rb_in_shade(progression.player_pos) else 2.0
			if progression.count("armor_shade_cloth") > 0: rate *= 0.6
			rb_thirst = clampf(rb_thirst + rate * 0.5 * (1.0 - _pet_bonus("thirst")), 0.0, 100.0)
			if rb_thirst >= 100.0:
				progression.hero_hp -= 1
				_floater("-1 عطش", progression.player_pos, Color("#D9B380"))
				_update_hud()
				if progression.hero_hp <= 0: _die()
		else:
			rb_thirst = maxf(0.0, rb_thirst - 3.0)
		if reg == "heights":
			var rate2 := -6.0 if _rb_near_vent(progression.player_pos) else 1.5
			if progression.count("armor_frost_fur") > 0: rate2 *= 0.4
			rb_frost = clampf(rb_frost + rate2 * 0.5, 0.0, 100.0)
			if rb_frost >= 100.0:
				progression.hero_hp -= 1
				_floater("-1 صقيع", progression.player_pos, Color("#CFE3EC"))
				_update_hud()
				if progression.hero_hp <= 0: _die()
		else:
			rb_frost = maxf(0.0, rb_frost - 3.0)
		# foundry guards heal near vents (weakness: pull away)
		for m in monsters:
			if m["alive"] and String(m["type"]) == "foundry_guard" and _rb_near_vent(m["pos"]):
				m["hp"] = mini(int(MONSTER_TYPES["foundry_guard"]["hp"]), int(m["hp"]) + 4)
	# sandstorm / wind gusts telegraphed push
	rb_gust_timer -= delta
	if rb_gust_timer <= 0.0:
		rb_gust_timer = rng.randf_range(9.0, 14.0)
		if reg in ["desert", "heights"] and dodge_timer <= 0.0:
			progression.player_pos += Vector2(rng.randf_range(-70, 70), rng.randf_range(-30, 30))
			_floater("هبّة ريح!", progression.player_pos, Color("#D9B380"))
	for key in RB_BOSS_DEFS:
		var b: Dictionary = rb_bosses[key]
		var arena: Rect2 = RB_BOSS_DEFS[key]["arena"]
		if b.get("alive", false) and rb_boss_active == "" and arena.has_point(progression.player_pos):
			_rb_boss_start(key)
		if rb_boss_active == key and b.get("alive", false):
			if not arena.grow(180.0).has_point(progression.player_pos):
				_rb_boss_reset(key)
				rb_boss_active = ""
				boss_bar.visible = false; boss_bar_bg.visible = false; boss_name_label.visible = false
				_update_hud("تراجعتَ. عاد الملك إلى محكمته.")
				return
			_rb_boss_update(key, delta)
			boss_bar.size.x = 576.0 * clampf(float(b["hp"]) / float(b["max_hp"]), 0.0, 1.0)
			boss_bar.color = Color("#6FC7E8") if int(b["shield"]) > 0 else Color("#C0392B")


func _rb_boss_update(key: String, delta: float) -> void:
	var b: Dictionary = rb_bosses[key]
	var def: Dictionary = RB_BOSS_DEFS[key]
	var cds: Dictionary = b["cooldowns"]
	for k in cds: cds[k] = maxf(0.0, float(cds[k]) - delta)
	b["flash"] = maxf(0.0, float(b["flash"]) - delta)
	b["hands_stuck"] = maxf(0.0, float(b.get("hands_stuck", 0.0)) - delta)
	var spr := b["spr"] as Sprite2D
	spr.position = b["pos"] - Vector2(64, 128)
	spr.z_index = _depth_z(b["pos"].y)
	spr.modulate = Color(2, 2, 2) if float(b["flash"]) > 0.0 else (Color(0.75, 0.85, 1.0, 0.8) if b["echo"] else Color.WHITE)
	if float(b["stagger"]) > 0.0:
		b["stagger"] = float(b["stagger"]) - delta
		return
	b["timer"] = float(b["timer"]) - delta
	var dist := progression.player_pos.distance_to(b["pos"])
	var phase := int(b["phase"])
	var arena: Rect2 = def["arena"]
	# marid thirst drain channel: hero outside shade gains thirst, boss heals
	if key == "marid" and phase >= 2 and dist < 340.0 and not _rb_in_shade(progression.player_pos):
		rb_thirst = clampf(rb_thirst + 7.0 * delta * (1.0 - _pet_bonus("thirst")), 0.0, 100.0)
	match String(b["state"]):
		"idle", "chase":
			spr.texture = _tex("res://assets/sprites/%s_move_%d_v01.png" % [def["file"], 1 if int(Time.get_ticks_msec()/280)%2==0 else 2]) if dist > 105.0 else _tex("res://assets/sprites/%s_idle_v01.png" % def["file"]) # A03
			if dist > 105.0:
				b["pos"] = b["pos"].move_toward(progression.player_pos, float(def["speed"]) * (1.25 if phase == 3 else 1.0) * delta)
				b["pos"].x = clampf(b["pos"].x, arena.position.x + 40, arena.position.x + arena.size.x - 40)
				b["pos"].y = clampf(b["pos"].y, arena.position.y + 40, arena.position.y + arena.size.y - 40)
			if key == "marid" and phase >= 2 and dist > 140.0 and _rb_boss_cd(b, "mirage", 9.0):
				# B02 marid unique delayed attack: mirage fist locks hero pos 1.2s
				b["state"] = "tele_mirage"; b["timer"] = 1.2; b["mirage_pos"] = progression.player_pos
				_cf_telegraph_decal(770003, progression.player_pos, 95.0, Color(0.95, 0.55, 0.20, 0.42))
				_floater("سرابٌ يرفع قبضة...", progression.player_pos + Vector2(0, -56), Color("#F2B544"))
			elif key == "banna" and dist < 150.0 and _rb_boss_cd(b, "slam", 7.0):
				b["state"] = "tele_slam"; b["timer"] = 0.8
				_floater("يداه ترتفعان...", b["pos"], Color("#B9C4CC"))
			elif dist < 115.0 and _rb_boss_cd(b, "sweep", 2.8):
				b["state"] = "tele_sweep"; b["timer"] = 0.6
			elif dist > 160.0 and _rb_boss_cd(b, "fan", 5.5):
				b["state"] = "tele_fan"; b["timer"] = 0.65
			elif phase == 3 and _rb_boss_cd(b, "rain", 11.0):
				b["state"] = "rain"; b["timer"] = 0.1; b["rain_left"] = 8
		"tele_sweep", "tele_fan", "tele_slam", "tele_mirage":
			spr.texture = _tex("res://assets/sprites/%s_telegraph_v01.png" % def["file"])
			if float(b["timer"]) <= 0.0:
				spr.texture = _tex("res://assets/sprites/%s_attack_v01.png" % def["file"]) # A03
				match String(b["state"]):
					"tele_sweep":
						if dist <= 125.0:
							damage_hero(int(def["dmg"]), int(def["acc"]))
							progression.player_pos += (progression.player_pos - b["pos"]).normalized() * 48.0
						b["state"] = "recover"; b["timer"] = 0.9
					"tele_fan":
						var base: Vector2 = (progression.player_pos - b["pos"]).normalized()
						for ang in [-0.4, -0.2, 0.0, 0.2, 0.4]:
							_rb_boss_projectile(b, base.rotated(ang), 240.0, int(def["dmg"]) - 6)
						b["state"] = "recover"; b["timer"] = 0.9
					"tele_mirage":
						if progression.player_pos.distance_to(b.get("mirage_pos", Vector2.ZERO)) <= 95.0 and dodge_timer <= 0.0 and not _rb_in_shade(progression.player_pos):
							damage_hero(int(def["dmg"]) + 2, int(def["acc"]))
							rb_thirst = clampf(rb_thirst + 18.0, 0.0, 100.0)
						b["state"] = "recover"; b["timer"] = 1.3 # punish opening
					"tele_slam":
						spr.texture = _tex("res://assets/sprites/%s_attack_v01.png" % def["file"])
						if dist <= 140.0 and dodge_timer <= 0.0:
							damage_hero(int(def["dmg"]) + 8, int(def["acc"]))
						# weakness: hands stuck in ground 3s
						b["hands_stuck"] = 3.0
						_floater("علقت يداه! اضرب اليد!", b["pos"], Color("#6FC7E8"))
						b["state"] = "recover"; b["timer"] = 3.0
		"rain":
			spr.texture = _tex("res://assets/sprites/%s_attack_v01.png" % def["file"]) # A03
			if float(b["timer"]) <= 0.0 and int(b.get("rain_left", 0)) > 0:
				b["rain_left"] = int(b["rain_left"]) - 1
				b["timer"] = 0.38
				var target := progression.player_pos + Vector2(rng.randf_range(-120, 120), rng.randf_range(-85, 85))
				projectiles.append({"pos": target + Vector2(0, -240), "vel": Vector2(0, 330),
					"poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", target, 1.0, 3950),
					"dmg": int(def["dmg"]) - 8, "acc": 99, "life": 0.8, "poison": false})
			if int(b.get("rain_left", 0)) <= 0:
				b["state"] = "recover"; b["timer"] = 0.9
		"recover":
			if float(b["timer"]) <= 0.0:
				b["state"] = "chase"
	if float(b["flash"]) > 0.0: spr.texture = _tex("res://assets/sprites/%s_hurt_v01.png" % def["file"]) # A03
	_apply_orientation(spr, b) # 4-orientation idle/move swap


func _rc_monster_strike(m: Dictionary, dist: float, to_hero: Vector2) -> void:
	var t: Dictionary = MONSTER_TYPES[m["type"]]
	var typ := String(m["type"])
	if typ in ["shahid_alhibr", "thuban_albarq", "hamsa_saghira", "qadi_ghariq"]:
		var n := 3 if typ == "qadi_ghariq" else 1
		for i in range(n):
			var ang := -0.3 + 0.3 * i if n > 1 else 0.0
			projectiles.append({"pos": m["pos"] + Vector2(0, -30), "vel": to_hero.normalized().rotated(ang) * 260.0,
				"poly": _proj_sprite("res://assets/sprites/btv_vfx_lightning_1_v01.png" if typ in ["thuban_albarq", "qadi_ghariq"] else "res://assets/sprites/btv_fx_ember_projectile_v01.png", m["pos"], 1.0, 3950),
				"dmg": int(t["dmg"]), "acc": int(t["acc"]), "life": 3.0, "poison": typ == "shahid_alhibr"})
		if typ == "hamsa_saghira":
			rc_fear = clampf(rc_fear + 34.0, 0.0, 100.0)
			_floater("همس... خوف %d%%" % int(rc_fear), progression.player_pos, Color("#8C7AB8"))
		m["cooldown"] = 2.6
	elif typ in ["kalb_alahd", "zill_al_arsh", "jidhr_jai"]:
		if _p23_trick(m) == "splitter" and int(m["hp"]) < int(t["hp"]) / 2 and not m.get("split", false):
			m["split"] = true
			_add_monster("ramad_mashi", m["pos"] + Vector2(70, 40))
			_floater("انقسم الجذر الجائع!", m["pos"], Color("#5E7A4A"))
		m["dash_dir"] = to_hero.normalized(); m["dash_hit"] = false
		m["state"] = "dash"; m["timer"] = 0.38; m["cooldown"] = 2.4
		_sync_monster(m)
		return
	else:
		_p23_maybe_summon(m, "hamsa_saghira") # haris_alfaragh summoner trick
		if dist <= 86.0:
			damage_hero(int(t["dmg"]), int(t["acc"]))
			progression.player_pos += (progression.player_pos - m["pos"]).normalized() * 40.0
			if typ == "haris_alfaragh":
				meter = maxf(0.0, meter - 20.0)
		m["cooldown"] = 2.2
	m["state"] = "recover"; m["timer"] = 0.9


func _rc_open_shrine(which: String) -> void:
	if not (which in progression.lit_shrines):
		progression.lit_shrines.append(which)
	progression.last_shrine = which
	progression.hero_hp = progression.max_hp()
	rc_fear = 0.0
	for key in RC_BOSS_DEFS:
		if String(RC_BOSS_DEFS[key]["id"]) in progression.defeated_bosses:
			progression.rc_echo_ready[key] = true
			_rc_boss_reset(key)
	play_sfx("shrine_rest")
	var titles := {"ruins": "مقام أطلال المدينة الغارقة", "throne": "مقام عرش الحِجاب", "waste": "مقام أرض البوار"}
	var lore := {"ruins": "«المكتوب مُلزِم. لكن من يكتب لا يدافع.»", "throne": "«الباب محروس، والحارس وحيد.»", "waste": "«هنا تسقط الوعود المكسورة.»"}
	var actions: Array = [
		["سفر إلى عَتَبَة الرَّماد", func() -> void: _rc_travel("hub")],
		["سفر إلى مقام الأطلال", func() -> void: _rc_travel("ruins")],
		["سفر إلى مقام العرش", func() -> void: _rc_travel("throne")],
		["سفر إلى مقام البوار", func() -> void: _rc_travel("waste")],
		["صنع عند هذا المقام", func() -> void: _rc_craft(which); _rc_open_shrine(which)],
		["عصا وكتب (سحر)", func() -> void: _st_open_craft(which)],
		["سفر إلى مقام بعيد...", func() -> void: _mx_travel_menu(0)],
	]
	_vs_open_service(titles[which], lore[which] + "\nالشظايا: %d/٦ · صحتك كاملة." % progression.seal_shards.size(), actions)
	autosave()


func _rc_physics(delta: float) -> void:
	rc_tree_msg_cd = maxf(0.0, rc_tree_msg_cd - delta)
	rc_fear = maxf(0.0, rc_fear - 2.0 * delta)
	for b in rc_braziers:
		if b["lit"]:
			b["timer"] = float(b["timer"]) - delta
			if float(b["timer"]) <= 0.0:
				b["lit"] = false
				(b["spr"] as Sprite2D).modulate = Color(0.45, 0.45, 0.5)
	var reg := _mx_region_at(progression.player_pos)
	# lightning storm in ruins
	if reg == "ruins":
		rc_storm_timer -= delta
		if rc_storm_timer <= 0.0:
			rc_storm_timer = 6.0 if (rc_boss_active == "katib" and int(rc_bosses["katib"]["phase"]) == 3) else 9.0
			for i in range(rng.randi_range(3, 5)):
				var target := progression.player_pos + Vector2(rng.randf_range(-260, 260), rng.randf_range(-200, 200))
				for rod in rc_rods:
					if target.distance_to(rod) < 96.0:
						target = rod
				var poly := Polygon2D.new()
				poly.polygon = _circle_points(52.0)
				poly.position = target
				poly.color = Color(0.95, 0.89, 0.54, 0.35)
				poly.z_index = -40
				add_child(poly)
				rc_strikes.append({"pos": target, "timer": 1.1, "poly": poly, "kind": "lightning"})
	# void rifts in throne
	if reg == "throne":
		rc_rift_timer -= delta
		if rc_rift_timer <= 0.0:
			rc_rift_timer = 7.0
			var target2 := progression.player_pos + Vector2(rng.randf_range(-220, 220), rng.randf_range(-170, 170))
			var poly2 := Polygon2D.new()
			poly2.polygon = _circle_points(56.0)
			poly2.position = target2
			poly2.color = Color(0.42, 0.29, 0.55, 0.4)
			poly2.z_index = -40
			add_child(poly2)
			rc_strikes.append({"pos": target2, "timer": 1.2, "poly": poly2, "kind": "void"})
	var dead: Array = []
	for st in rc_strikes:
		st["timer"] = float(st["timer"]) - delta
		if float(st["timer"]) <= 0.0:
			dead.append(st)
			var radius := 52.0
			if String(st["kind"]) == "lightning" and _rc_in_water(progression.player_pos):
				radius = 78.0
			if progression.player_pos.distance_to(st["pos"]) <= radius and dodge_timer <= 0.0:
				if String(st["kind"]) == "lightning":
					var resist := 0.65 if progression.count("armor_archive") > 0 else 1.0
					damage_hero(int(26 * resist), 99)
					_floater("برق!", progression.player_pos, Color("#F2E28A"))
				else:
					damage_hero(30, 99)
					meter = maxf(0.0, meter - 20.0)
					_floater("تمزّق فراغ!", progression.player_pos, Color("#8C7AB8"))
	for st in dead:
		(st["poly"] as Polygon2D).queue_free()
		rc_strikes.erase(st)
	# waste ash storm outside shelters
	rc_hazard_tick += delta
	if rc_hazard_tick >= 0.5:
		rc_hazard_tick = 0.0
		if reg == "waste":
			var sheltered := progression.player_pos.distance_to(rc_shrine_waste) < 200.0 or progression.player_pos.distance_to(rc_tree_pos) < 220.0 or progression.player_pos.distance_to(Vector2(-2700, 650)) < 260.0 or _mx_sheltered(progression.player_pos)
			if not sheltered and dodge_timer <= 0.0:
				progression.hero_hp -= 1
				_floater("-1 عاصفة رماد", progression.player_pos, Color("#8A8D93"))
				_update_hud()
				if progression.hero_hp <= 0: _die()
	for key in RC_BOSS_DEFS:
		var b: Dictionary = rc_bosses[key]
		var arena: Rect2 = RC_BOSS_DEFS[key]["arena"]
		if b.get("alive", false) and rc_boss_active == "" and arena.has_point(progression.player_pos):
			if key == "seventh" and progression.seal_shards.size() < 3 and not b["echo"]:
				progression.player_pos.y = arena.position.y + arena.size.y + 30.0
				if rc_tree_msg_cd <= 0.0:
					rc_tree_msg_cd = 4.0
					_update_hud("باب العرش مغلق: اجمع أي ٣ شظايا ختم أولًا. معك %d." % progression.seal_shards.size())
			elif key == "rootheart" and not progression.second_map_unlocked and progression.endgame_path == "NONE" and not b["echo"]:
				if rc_tree_msg_cd <= 0.0:
					rc_tree_msg_cd = 4.0
					_update_hud("قلب الجذر نائم. ارفض الثمرة أولًا.")
			else:
				_rc_boss_start(key)
		if rc_boss_active == key and b.get("alive", false):
			if not arena.grow(200.0).has_point(progression.player_pos):
				_rc_boss_reset(key)
				rc_boss_active = ""
				boss_bar.visible = false; boss_bar_bg.visible = false; boss_name_label.visible = false
				_update_hud("تراجعتَ. عاد الملك إلى محكمته.")
				return
			_rc_boss_update(key, delta)
			boss_bar.size.x = 576.0 * clampf(float(b["hp"]) / float(b["max_hp"]), 0.0, 1.0)
			boss_bar.color = Color("#6FC7E8") if int(b["shield"]) > 0 else Color("#C0392B")


func _rc_boss_update(key: String, delta: float) -> void:
	var b: Dictionary = rc_bosses[key]
	var def: Dictionary = RC_BOSS_DEFS[key]
	var cds: Dictionary = b["cooldowns"]
	for k in cds: cds[k] = maxf(0.0, float(cds[k]) - delta)
	b["flash"] = maxf(0.0, float(b["flash"]) - delta)
	b["exposed"] = maxf(0.0, float(b.get("exposed", 0.0)) - delta)
	var spr := b["spr"] as Sprite2D
	spr.position = b["pos"] - Vector2(64, 128)
	spr.z_index = _depth_z(b["pos"].y)
	spr.modulate = Color(2, 2, 2) if float(b["flash"]) > 0.0 else (Color(0.75, 0.85, 1.0, 0.8) if b["echo"] else Color.WHITE)
	if float(b["stagger"]) > 0.0:
		b["stagger"] = float(b["stagger"]) - delta
		return
	b["timer"] = float(b["timer"]) - delta
	var dist := progression.player_pos.distance_to(b["pos"])
	var phase := int(b["phase"])
	var arena: Rect2 = def["arena"]
	# katib must write: channel weakness cycle
	if key == "katib" and String(b["state"]) != "channel":
		b["channel_timer"] = float(b["channel_timer"]) - delta
		if float(b["channel_timer"]) <= 0.0:
			var alive_desks: Array = rc_desks.filter(func(d): return d["alive"])
			if not alive_desks.is_empty():
				b["pos"] = alive_desks[rng.randi_range(0, alive_desks.size() - 1)]["pos"] + Vector2(0, -40)
				b["state"] = "channel"; b["timer"] = 4.0; b["shield"] = 0
				_floater("يكتب عقدًا... درعه ساقط!", b["pos"], Color("#F2E28A"))
				_vs_say("جرس الأرشيف يقرع. كاتب العهد لا يستطيع التوقّف.", "npc_blip_low")
			b["channel_timer"] = 25.0
	match String(b["state"]):
		"channel":
			spr.texture = _tex("res://assets/sprites/%s_telegraph_v01.png" % def["file"])
			if float(b["timer"]) <= 0.0:
				b["state"] = "recover"; b["timer"] = 0.8
				b["shield"] = int(b["shield"]) + 80
				_floater("اكتمل العقد!", b["pos"], Color("#F2E28A"))
		"idle", "chase":
			spr.texture = _tex("res://assets/sprites/%s_move_%d_v01.png" % [def["file"], 1 if int(Time.get_ticks_msec()/280)%2==0 else 2]) if dist > 110.0 else _tex("res://assets/sprites/%s_idle_v01.png" % def["file"]) # A03
			if dist > 110.0:
				b["pos"] = b["pos"].move_toward(progression.player_pos, float(def["speed"]) * (1.25 if phase == 3 else 1.0) * delta)
				b["pos"].x = clampf(b["pos"].x, arena.position.x + 40, arena.position.x + arena.size.x - 40)
				b["pos"].y = clampf(b["pos"].y, arena.position.y + 40, arena.position.y + arena.size.y - 40)
			if key == "seventh" and phase >= 2 and dist > 150.0 and _rc_boss_cd(b, "decree", 10.0):
				# B02 seventh delayed decree: locked void circle 1.4s, then falls
				b["state"] = "tele_decree"; b["timer"] = 1.4; b["decree_pos"] = progression.player_pos
				_cf_telegraph_decal(770004, progression.player_pos, 105.0, Color(0.45, 0.25, 0.75, 0.42))
				_floater("مرسومٌ يهبط...", progression.player_pos + Vector2(0, -56), Color("#B48CE8"))
			elif phase >= 2 and _rc_boss_cd(b, "summon", 16.0):
				_rc_boss_summon(key, phase)
				b["state"] = "recover"; b["timer"] = 0.8
			elif dist < 120.0 and _rc_boss_cd(b, "sweep", 2.8):
				b["state"] = "tele_sweep"; b["timer"] = 0.65
			elif dist > 170.0 and _rc_boss_cd(b, "fan", 5.0):
				b["state"] = "tele_fan"; b["timer"] = 0.7
			elif phase == 3 and _rc_boss_cd(b, "rain", 11.0):
				b["state"] = "rain"; b["timer"] = 0.1; b["rain_left"] = 9
		"tele_decree":
			spr.texture = _tex("res://assets/sprites/%s_telegraph_v01.png" % def["file"])
			if float(b["timer"]) <= 0.0:
				spr.texture = _tex("res://assets/sprites/%s_attack_v01.png" % def["file"]) # A03
				if progression.player_pos.distance_to(b.get("decree_pos", Vector2.ZERO)) <= 105.0 and dodge_timer <= 0.0:
					damage_hero(int(def["dmg"]) + 4, int(def["acc"]))
					meter = 0.0
				b["state"] = "recover"; b["timer"] = 1.4 # punish opening
		"tele_sweep", "tele_fan":
			spr.texture = _tex("res://assets/sprites/%s_telegraph_v01.png" % def["file"])
			if float(b["timer"]) <= 0.0:
				spr.texture = _tex("res://assets/sprites/%s_attack_v01.png" % def["file"])
				if String(b["state"]) == "tele_sweep":
					if dist <= 135.0:
						damage_hero(int(def["dmg"]), int(def["acc"]))
						progression.player_pos += (progression.player_pos - b["pos"]).normalized() * 52.0
						if key == "seventh":
							meter = 0.0
							_floater("سرق يدك! فرغ مقياس الحديد", progression.player_pos, Color("#8C7AB8"))
				else:
					var base: Vector2 = (progression.player_pos - b["pos"]).normalized()
					for ang in [-0.4, -0.2, 0.0, 0.2, 0.4]:
						_rc_boss_projectile(b, base.rotated(ang), 255.0, int(def["dmg"]) - 8)
				b["state"] = "recover"; b["timer"] = 0.95
		"rain":
			spr.texture = _tex("res://assets/sprites/%s_attack_v01.png" % def["file"]) # A03
			if float(b["timer"]) <= 0.0 and int(b.get("rain_left", 0)) > 0:
				b["rain_left"] = int(b["rain_left"]) - 1
				b["timer"] = 0.36
				var target := progression.player_pos + Vector2(rng.randf_range(-130, 130), rng.randf_range(-90, 90))
				projectiles.append({"pos": target + Vector2(0, -240), "vel": Vector2(0, 340),
					"poly": _proj_sprite("res://assets/sprites/btv_vfx_lightning_1_v01.png" if key == "katib" else "res://assets/sprites/btv_vfx_void_1_v01.png", target, 1.0, 3950),
					"dmg": int(def["dmg"]) - 10, "acc": 99, "life": 0.8, "poison": false})
			if int(b.get("rain_left", 0)) <= 0:
				b["state"] = "recover"; b["timer"] = 0.95
		"recover":
			if float(b["timer"]) <= 0.0:
				b["state"] = "chase"
	if float(b["flash"]) > 0.0: spr.texture = _tex("res://assets/sprites/%s_hurt_v01.png" % def["file"]) # A03
	_apply_orientation(spr, b) # 4-orientation idle/move swap


func _mx_travel_menu(page: int) -> void:
	var all := _mx_all_shrines()
	var ids: Array = all.keys()
	var per := 6
	var pages := maxi(1, int(ceil(float(ids.size()) / float(per))))
	page = clampi(page, 0, pages - 1)
	var acts: Array = []
	for id in ids.slice(page * per, mini(ids.size(), (page + 1) * per)):
		var sid := String(id)
		var lit := sid == "hub" or sid in progression.lit_shrines
		acts.append(["%s%s" % [all[sid]["name_ar"], "" if lit else " (لم يُشعل)"], func() -> void: _mx_travel(sid)])
	if page + 1 < pages:
		acts.append(["المزيد من المقامات...", func() -> void: _mx_travel_menu(page + 1)])
	if page > 0:
		acts.append(["رجوع", func() -> void: _mx_travel_menu(page - 1)])
	_vs_open_service("السفر بين المقامات", "المقامات المشعلة زرقاء على الخريطة. صفحة %d/%d" % [page + 1, pages], acts)


func _mx_travel(id: String) -> bool:
	var all := _mx_all_shrines()
	if not all.has(id):
		return false
	if id != "hub" and not (id in progression.lit_shrines):
		_update_hud("هذا المقام لم يُشعل بعد.")
		return false
	if String(all[id]["region"]) == "waste" and not _rc_waste_allowed(all[id]["pos"]):
		_update_hud("أرض البوار لا تملك إلا من رفض الثمرة.")
		return false
	_vs_close_service()
	if vt_active:
		_p2_tower_exit(false)
	progression.player_pos = all[id]["pos"] + Vector2(70, 30)
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos
	camera.reset_smoothing()
	region = String(all[id]["region"])
	rb_thirst = 0.0
	rb_frost = 0.0
	_set_ambience(region, true)
	_show_region(_mx_shrine_name(id))
	_fr_chunk_manager(true)
	autosave()
	return true


func _p2_build_world() -> void:
	_vs_prop("btv_prop_merchant_stall_v01", P2_STABLE + Vector2(-90, -30))
	_vs_prop("btv_mx_prop_signpost_v01", P2_STABLE + Vector2(80, 0))
	_vs_prop("btv_mon_jamra_zahifa_idle_v01", P2_STABLE + Vector2(-40, 30), 1.0)
	# tower exterior + shrine outside (heights north-east outer band)
	# reachable: worn path heights shrine -> tower shrine -> door, labelled, cleared
	_mx_path_line(rb_shrine_heights, P2_TOWER_SHRINE)
	_mx_path_line(P2_TOWER_SHRINE, P2_TOWER_DOOR + Vector2(0, 90))
	for m in monsters:
		if m["pos"].distance_to(P2_TOWER_DOOR) < 170.0 or m["pos"].distance_to(P2_TOWER_SHRINE) < 150.0:
			m["pos"] += Vector2(260, 180); m["spawn"] = m["pos"]
	for n in nodes:
		if n["pos"].distance_to(P2_TOWER_DOOR) < 150.0 or n["pos"].distance_to(P2_TOWER_SHRINE) < 130.0:
			n["pos"] += Vector2(-260, 180)
			(n["poly"] as Sprite2D).position += Vector2(-260, 180)
	_mx_landmark("btv_mx_prop_toll_tower_v01", P2_TOWER_DOOR + Vector2(0, -60), 5.0)
	p2_tower_label = _label("برج الحجاب\n٩ طوابق · تسحير مضمون في الطابق السادس", P2_TOWER_DOOR + Vector2(-200, -300), 30, Color("#F2B544"))
	p2_tower_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p2_tower_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	p2_tower_label.add_theme_constant_override("outline_size", 8)
	p2_tower_shrine_label = _label("مقام برج الحجاب", P2_TOWER_SHRINE + Vector2(-200, -150), 24, Color("#6FC7E8"))
	p2_tower_shrine_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p2_tower_shrine_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	p2_tower_shrine_label.add_theme_constant_override("outline_size", 8)
	_vs_prop("btv_prop_blue_flame_brazier_v01", P2_TOWER_DOOR + Vector2(-80, 40))
	_vs_prop("btv_prop_blue_flame_brazier_v01", P2_TOWER_DOOR + Vector2(80, 40))
	_vs_prop("btv_prop_flame_shrine_v01", P2_TOWER_SHRINE)
	_vs_prop("btv_mx_prop_signpost_v01", P2_TOWER_SHRINE + Vector2(70, 20))
	# tower arena dressing (one room reused per floor, walls = clamp)
	for i in range(10):
		_vs_prop("btv_prop_blue_flame_brazier_v01", VT_ARENA.position + Vector2(60.0 + float(i) * 80.0, 40))
		_vs_prop("btv_prop_blue_flame_brazier_v01", VT_ARENA.position + Vector2(60.0 + float(i) * 80.0, VT_ARENA.size.y - 20.0))
	_vs_prop("btv_mx_prop_veil_crack_giant_v01", VT_CENTER + Vector2(330, -260), 3.0)
	p2_pet_spr = _sprite("res://assets/sprites/btv_mon_jamra_zahifa_idle_v01.png", progression.player_pos, 1.0)
	p2_pet_spr.visible = false
	p2_mount_spr = _sprite("res://assets/sprites/btv_mon_bone_camel_idle_v01.png", progression.player_pos, 2.0)
	p2_mount_spr.visible = false
	_p2_apply_cosmetic()


func _p2_enchant_chance(item_id: String) -> int:
	var tier := clampi(int(progression.upgrades.get(item_id, 0)), 0, 5)
	if tier >= 5:
		return 0
	var base: int = [90, 75, 60, 45, 30][tier]
	return clampi(base + int(float(progression.skill_level("carving")) * 0.5), 5, 95)


func _p2_item_name(item_id: String) -> String:
	if WEAPONS.has(item_id):
		return String(WEAPONS[item_id]["name_ar"])
	return String(_item_name(item_id))


func _p2_enchant_attempt(item_id: String, gem_id: String, use_protection: bool) -> String:
	# Field enchantment: shown chance, fail consumes gem (protection saves it);
	# fail at tier>=4 also drops 1 tier unless protected (highest-tier gamble).
	var tier := clampi(int(progression.upgrades.get(item_id, 0)), 0, 5)
	if tier >= 5:
		_update_hud("%s في أعلى تسحير (+٥)." % _p2_item_name(item_id))
		return "maxed"
	if progression.count(gem_id) <= 0:
		_update_hud("لا جوهرة. انحت واحدة أولًا.")
		return "no_gem"
	if use_protection and progression.count("item_enchant_protection") <= 0:
		_update_hud("لا حجر حماية.")
		return "no_protection"
	var chance := _p2_enchant_chance(item_id)
	var success := rng.randi_range(1, 100) <= chance
	if force_enchant >= 0:
		success = force_enchant == 1
	_gain_xp("carving", 20 + tier * 10)
	if success:
		progression.add_item(gem_id, -1)
		progression.upgrades[item_id] = tier + 1
		play_sfx("craft")
		_popup("نجح التسحير! %s +%d" % [_p2_item_name(item_id), tier + 1])
		_update_hud("نجح التسحير (كان %d٪): %s +%d" % [chance, _p2_item_name(item_id), tier + 1])
		autosave()
		return "success"
	# fail path
	if use_protection:
		progression.add_item("item_enchant_protection", -1)
		_update_hud("فشل التسحير (%d٪) — حجر الحماية أنقذ الجوهرة والدرجة." % chance)
	else:
		progression.add_item(gem_id, -1)
		if tier >= 4:
			progression.upgrades[item_id] = tier - 1
			_update_hud("فشل التسحير (%d٪)! ضاعت الجوهرة ونزلت الدرجة إلى +%d." % [chance, tier - 1])
		else:
			_update_hud("فشل التسحير (%d٪). ضاعت الجوهرة، الدرجة كما هي." % chance)
	play_sfx("tome_empty")
	autosave()
	return "fail"


func _p2_carve_gem(gem_id: String) -> bool:
	var g: Dictionary = P2_GEMS[gem_id]
	if progression.count(String(g["mat"])) < int(g["mat_n"]):
		_update_hud("تحتاج %s ×%d لنحت %s." % [_item_name(String(g["mat"])), int(g["mat_n"]), String(g["name_ar"])])
		return false
	progression.add_item(String(g["mat"]), -int(g["mat_n"]))
	progression.add_item(gem_id, 1)
	play_sfx("craft")
	_gain_xp("carving", 30)
	_update_hud("نحتَّ %s!" % String(g["name_ar"]))
	autosave()
	return true


func _p2_socket_gem(item_id: String, gem_id: String) -> bool:
	if progression.count(gem_id) <= 0 or progression.count(item_id) <= 0:
		return false
	var old := String(progression.sockets.get(item_id, ""))
	if old != "":
		progression.add_item(old, 1) # old gem returned, never destroyed
	progression.add_item(gem_id, -1)
	progression.sockets[item_id] = gem_id
	play_sfx("craft")
	_gain_xp("carving", 15)
	_update_hud("ركّبتَ %s في %s." % [String(P2_GEMS[gem_id]["name_ar"]), _p2_item_name(item_id)])
	autosave()
	return true


func _p2_best_armor() -> String:
	for item_id in ["armor_void", "armor_archive", "armor_frost_iron", "armor_marid", "armor_shade_cloth", "armor_salted_copper", "armor_shadow_cloak", "armor_bridge_ash"]:
		if progression.count(item_id) > 0:
			return item_id
	return ""


func _p2_open_enchant() -> void:
	var w := progression.equipped_weapon
	var tier := int(progression.upgrades.get(w, 0))
	var chance := _p2_enchant_chance(w)
	var acts: Array = []
	for gem_id in P2_GEMS:
		var gid := String(gem_id)
		if progression.count(gid) > 0:
			acts.append(["سحّر %s بـ%s (نجاح %d٪)" % [_p2_item_name(w), String(P2_GEMS[gid]["name_ar"]), chance],
				func() -> void: _p2_enchant_attempt(w, gid, false); _p2_open_enchant()])
	if progression.count("item_enchant_protection") > 0:
		for gem_id in P2_GEMS:
			var gid2 := String(gem_id)
			if progression.count(gid2) > 0:
				acts.append(["سحّر بحماية + %s (نجاح %d٪)" % [String(P2_GEMS[gid2]["name_ar"]), chance],
					func() -> void: _p2_enchant_attempt(w, gid2, true); _p2_open_enchant()])
				break
	acts.append(["تسحير جديد للسلاح (عادي ٧٥٪/نادر ٢٠٪/أسطوري ٥٪)", func() -> void: _s02_offer(w)])
	acts.append(["انحت جوهرة...", func() -> void: _p2_open_carve()])
	acts.append(["ركّب جوهرة في السلاح/الدرع...", func() -> void: _p2_open_socket()])
	acts.append(["اشترِ حجر حماية (٥٠٠ فلس)", func() -> void:
		if progression.count("seal_fals") >= 500:
			progression.add_item("seal_fals", -500)
			progression.add_item("item_enchant_protection", 1)
			play_sfx("merchant_coin")
		else:
			_update_hud("أختامك لا تكفي.")
		_p2_open_enchant()])
	_vs_open_service("النحت والتسحير — مخاطرة", "سلاحك: %s (+%d) · نحت: %d · حماية: %d\nالفشل يستهلك الجوهرة؛ عند +٤ قد تنزل درجة. برج الحجاب فيه تسحير مضمون." % [
		_p2_item_name(w), tier, progression.skill_level("carving"), progression.count("item_enchant_protection")], acts)


func _s02_offer(item_id: String) -> void:
	var old: Dictionary = progression.enchantments.get(item_id, {})
	var new_e: Dictionary = progression.roll_enchant(rng)
	_vs_open_service("تسحير جديد — اختر", "القديم: %s\nالجديد: %s" % [progression.enchant_text_ar(old), progression.enchant_text_ar(new_e)], [
		["استبدل بالجديد", func() -> void: progression.apply_enchant(item_id, new_e); autosave(); _p2_open_enchant()],
		["احتفظ بالقديم", func() -> void: _p2_open_enchant()]])

func _p2_open_carve() -> void:
	var acts: Array = []
	for gem_id in P2_GEMS:
		var gid := String(gem_id)
		var g: Dictionary = P2_GEMS[gid]
		acts.append(["انحت %s (%s ×%d، عندك %d)" % [String(g["name_ar"]), _item_name(String(g["mat"])), int(g["mat_n"]), progression.count(String(g["mat"]))],
			func() -> void: _p2_carve_gem(gid); _p2_open_carve()])
	acts.append(["رجوع", func() -> void: _p2_open_enchant()])
	_vs_open_service("نحت الجواهر", "النحت يرفع فرصة نجاح التسحير.", acts)


func _p2_open_socket() -> void:
	var acts: Array = []
	var armor := _p2_best_armor()
	for gem_id in P2_GEMS:
		var gid := String(gem_id)
		if progression.count(gid) > 0:
			acts.append(["%s في سلاحك (+ضرر %d)" % [String(P2_GEMS[gid]["name_ar"]), int(P2_GEMS[gid]["dmg"])],
				func() -> void: _p2_socket_gem(progression.equipped_weapon, gid); _p2_open_socket()])
			if armor != "":
				acts.append(["%s في %s (+دفاع %d)" % [String(P2_GEMS[gid]["name_ar"]), _p2_item_name(armor), int(P2_GEMS[gid]["def"])],
					func() -> void: _p2_socket_gem(armor, gid); _p2_open_socket()])
	acts.append(["رجوع", func() -> void: _p2_open_enchant()])
	_vs_open_service("تركيب الجواهر", "جوهرة واحدة لكل قطعة؛ القديمة تعود إليك.", acts)


# ---------- pets / mounts / cosmetics ----------
func _p2_pet_level(pet_id: String) -> int:
	return clampi(1 + int(progression.pet_loyalty.get(pet_id, 0)) / 100, 1, 5)


func _p2_tame_pet(pet_id: String) -> bool:
	if pet_id in progression.pets_owned:
		progression.active_pet = pet_id
		_p2_refresh_companions()
		_update_hud("رفيقك الآن: %s" % String(P2_PETS[pet_id]["name_ar"]))
		autosave()
		return true
	var cost := int(P2_PETS[pet_id]["cost"])
	if cost <= 0:
		_update_hud("%s رفيق زعيم نادر؛ لا يُباع في الإسطبل." % String(P2_PETS[pet_id]["name_ar"]))
		return false
	if progression.count("seal_fals") < cost:
		_update_hud("ترويض %s يحتاج %d فلس." % [String(P2_PETS[pet_id]["name_ar"]), cost])
		return false
	progression.add_item("seal_fals", -cost)
	progression.pets_owned.append(pet_id)
	_p27_note("pet", pet_id) # P2-7 collection
	progression.pet_loyalty[pet_id] = 0
	progression.active_pet = pet_id
	play_sfx("pickup")
	_popup("رفيق جديد: %s!" % String(P2_PETS[pet_id]["name_ar"]))
	_p2_refresh_companions()
	autosave()
	return true


func _p2_feed_pet() -> bool:
	if progression.active_pet == "" or progression.count("item_pet_food") <= 0:
		_update_hud("لا رفيق نشط أو لا طعام رفيق (اصنعه من سمك + خشب رماد).")
		return false
	progression.add_item("item_pet_food", -1)
	var pet := progression.active_pet
	progression.pet_loyalty[pet] = clampi(int(progression.pet_loyalty.get(pet, 0)) + 25, 0, 500)
	play_sfx("pickup")
	_update_hud("أطعمتَ %s. الولاء %d (مستوى %d)." % [String(P2_PETS[pet]["name_ar"]), int(progression.pet_loyalty[pet]), _p2_pet_level(pet)])
	autosave()
	return true


func _p2_buy_mount(mount_id: String) -> bool:
	if mount_id in progression.mounts_owned:
		progression.active_mount = mount_id
		_update_hud("مطيّتك: %s. اضغط R للركوب." % String(P2_MOUNTS[mount_id]["name_ar"]))
		autosave()
		return true
	var cost := int(P2_MOUNTS[mount_id]["cost"])
	if progression.count("seal_fals") < cost:
		_update_hud("سرج %s يحتاج %d فلس." % [String(P2_MOUNTS[mount_id]["name_ar"]), cost])
		return false
	progression.add_item("seal_fals", -cost)
	progression.mounts_owned.append(mount_id)
	progression.active_mount = mount_id
	play_sfx("merchant_coin")
	_popup("مطيّة جديدة: %s! اضغط R" % String(P2_MOUNTS[mount_id]["name_ar"]))
	autosave()
	return true


func _p2_toggle_mount() -> bool:
	if p2_mounted:
		p2_mounted = false
		_p2_refresh_companions()
		_update_hud("نزلتَ عن مطيّتك.")
		return true
	if progression.active_mount == "" or not (progression.active_mount in progression.mounts_owned):
		_update_hud("لا مطيّة. زر إسطبل الرماد جنوب الساحة.")
		return false
	if vt_active:
		_update_hud("لا ركوب داخل البرج.")
		return false
	p2_mounted = true
	p2_mount_stamina = maxf(p2_mount_stamina, 30.0)
	_p2_refresh_companions()
	_update_hud("ركبتَ %s. انزل للقتال والجمع." % String(P2_MOUNTS[progression.active_mount]["name_ar"]))
	return true


func _p2_speed_mult() -> float:
	var mult := 1.0 + float(progression.enchant_bonus("speed")) / 100.0
	if progression.active_pet == "pet_sahd_falcon":
		mult *= 1.05
	if p2_mounted and progression.active_mount != "":
		var m: Dictionary = P2_MOUNTS[progression.active_mount]
		mult *= float(m["speed"])
		if String(m["region"]) != "" and String(m["region"]) == region:
			mult *= 1.15
	return mult


func _p2_gather_bonus() -> int:
	if rng.randf() < float(progression.enchant_bonus("loot"))/100.0: return 1
	if progression.active_pet == "pet_copper_crab" and rng.randf() < 0.25 + 0.05 * float(_p2_pet_level("pet_copper_crab")):
		_floater("السرطان وجد زيادة!", progression.player_pos, Color("#9FE8C8"))
		return 1
	return 0


func _p2_refresh_companions() -> void:
	if p2_pet_spr:
		var pet := progression.active_pet
		p2_pet_spr.visible = pet != "" and P2_PETS.has(pet)
		if p2_pet_spr.visible:
			p2_pet_spr.texture = _tex("res://assets/sprites/%s.png" % String(P2_PETS[pet]["file"]))
			p2_pet_spr.modulate = P2_PETS[pet].get("tint", Color.WHITE)
	if p2_mount_spr:
		p2_mount_spr.visible = p2_mounted and progression.active_mount != ""
		if p2_mount_spr.visible:
			p2_mount_spr.texture = _tex("res://assets/sprites/%s.png" % String(P2_MOUNTS[progression.active_mount]["file"]))


func _p2_apply_cosmetic() -> void:
	if hero:
		var cos_id := progression.equipped_cosmetic
		hero.modulate = P2_COSMETICS[cos_id].get("tint", Color(1.10, 1.06, 1.0)) if P2_COSMETICS.has(cos_id) else Color(1.10, 1.06, 1.0) # hero visibility default
	if lantern_light and progression.lantern_color != "":
		lantern_light.color = Color(progression.lantern_color)


func _p2_buy_cosmetic(cos_id: String) -> bool:
	var c: Dictionary = P2_COSMETICS[cos_id]
	if not (cos_id in progression.cosmetics_owned):
		if cos_id == "cos_lantern_void" and progression.tower_clears <= 0:
			_update_hud("فانوس الفراغ جائزة إتمام برج الحجاب.")
			return false
		if cos_id == "cos_title_tower" and not progression.tower_title:
			_update_hud("لقب صاعد البرج يُنال في قمّة البرج.")
			return false
		if cos_id == "cos_title_kings" and progression.defeated_bosses.size() < 3:
			_update_hud("لقب قاهر الملوك يحتاج هزيمة ٣ ملوك.")
			return false
		var cost := int(c["cost"])
		if progression.count("seal_fals") < cost:
			_update_hud("يحتاج %d فلس." % cost)
			return false
		progression.add_item("seal_fals", -cost)
		progression.cosmetics_owned.append(cos_id)
	match String(c["kind"]):
		"outfit":
			progression.equipped_cosmetic = cos_id
		"lantern":
			progression.lantern_color = String(c["color"])
		"title":
			progression.equipped_title = String(c["title"])
	play_sfx("merchant_coin")
	_p2_apply_cosmetic()
	_update_hud("جهّزتَ: %s" % String(c["name_ar"]))
	autosave()
	return true


func _p2_open_companions() -> void:
	var acts: Array = [
		["الرفقاء (ترويض/تفعيل)...", func() -> void: _p2_open_pets()],
		["المطايا (سرج/تفعيل)...", func() -> void: _p2_open_mounts()],
		["الأزياء والألقاب والفوانيس...", func() -> void: _p2_open_cosmetics()],
		["أطعم الرفيق (طعام: %d)" % progression.count("item_pet_food"), func() -> void: _p2_feed_pet(); _p2_open_companions()],
		["اصنع طعام رفيق (سمكة رماد + خشب رماد)", func() -> void:
			if progression.count("fish_ash") > 0 and progression.count("mat_ash_wood") > 0:
				progression.add_item("fish_ash", -1)
				progression.add_item("mat_ash_wood", -1)
				progression.add_item("item_pet_food", 2)
				_gain_xp("cooking", 10)
				play_sfx("craft")
			else:
				_update_hud("تحتاج سمكة رماد وخشب رماد.")
			_p2_open_companions()],
		["اركب / انزل", func() -> void: _p2_toggle_mount(); _vs_close_service()],
	]
	var pet_txt := "لا رفيق" if progression.active_pet == "" else "%s مستوى %d" % [String(P2_PETS[progression.active_pet]["name_ar"]), _p2_pet_level(progression.active_pet)]
	var mount_txt := "لا مطيّة" if progression.active_mount == "" else String(P2_MOUNTS[progression.active_mount]["name_ar"])
	_vs_open_service("إسطبل الرماد — الرفقاء والمطايا", "رفقاء الزعماء لا يُباعون هنا. رفيقك: %s · مطيّتك: %s · أختامك: %s" % [pet_txt, mount_txt, ProgressionData.format_seals_ar(progression.seal_total())], acts)


func _p2_open_pets() -> void:
	var acts: Array = []
	for pet_id in P2_PETS:
		var pid := String(pet_id)
		var owned: bool = pid in progression.pets_owned
		acts.append(["%s%s — %s%s" % [String(P2_PETS[pid]["name_ar"]), " (نشط)" if progression.active_pet == pid else "", String(P2_PETS[pid]["role_ar"]), "" if owned else " (%d فلس)" % int(P2_PETS[pid]["cost"])],
			func() -> void: _p2_tame_pet(pid); _p2_open_pets()])
	acts.append(["رجوع", func() -> void: _p2_open_companions()])
	_vs_open_service("الرفقاء", "الرفيق يتبعك، يعضّ، ولا يموت. أطعمه ليرتفع ولاؤه.", acts)


func _p2_open_mounts() -> void:
	var acts: Array = []
	for mount_id in P2_MOUNTS:
		var mid := String(mount_id)
		var owned: bool = mid in progression.mounts_owned
		acts.append(["%s%s%s" % [String(P2_MOUNTS[mid]["name_ar"]), " (نشط)" if progression.active_mount == mid else "", "" if owned else " — سرج %d فلس" % int(P2_MOUNTS[mid]["cost"])],
			func() -> void: _p2_buy_mount(mid); _p2_open_mounts()])
	acts.append(["رجوع", func() -> void: _p2_open_companions()])
	_vs_open_service("المطايا", "اضغط R للركوب. السرعة أعلى في أرض المطيّة. انزل للقتال والجمع.", acts)


func _p2_open_cosmetics() -> void:
	var acts: Array = []
	for cos_id in P2_COSMETICS:
		var cid := String(cos_id)
		var owned: bool = cid in progression.cosmetics_owned
		acts.append(["%s%s" % [String(P2_COSMETICS[cid]["name_ar"]), "" if owned else " — %d فلس" % int(P2_COSMETICS[cid]["cost"])],
			func() -> void: _p2_buy_cosmetic(cid); _p2_open_cosmetics()])
	acts.append(["رجوع", func() -> void: _p2_open_companions()])
	_vs_open_service("الأزياء والألقاب", "مظهر فقط — لا قوة تُشترى.", acts)


func _p2_prompt() -> String:
	var pos := progression.player_pos
	if vt_active:
		if vt_smith_present and pos.distance_to(VT_CENTER + Vector2(0, 180)) <= 90.0:
			return "تفاعل: الحدّاد الصامت — تسحير مضمون"
		for b in vt_braziers:
			if not b["lit"] and pos.distance_to(b["pos"]) <= 80.0:
				return "تفاعل: أشعل الموقد"
		if pos.distance_to(VT_ARENA.position + Vector2(70, VT_ARENA.size.y - 70.0)) <= 80.0:
			return "تفاعل: بوّابة الخروج (ينتهي الصعود، تحتفظ بالغنائم)"
		return "برج الحجاب — الطابق %d: %s" % [vt_floor, _p2_floor_task_ar()]
	if pos.distance_to(P2_TOWER_DOOR) <= 130.0:
		return "تفاعل: بُرْج الحِجاب — ٩ طوابق (يُنصح بقتال/سحر ٢٥+)"
	if pos.distance_to(P2_TOWER_SHRINE) <= 110.0:
		return "تفاعل: مقام برج الحجاب — راحة وسفر"
	if pos.distance_to(P2_STABLE) <= 90.0:
		return "تفاعل: إسطبل الرماد — رفقاء ومطايا وأزياء"
	return ""


func _p2_floor_task_ar() -> String:
	match vt_floor:
		1: return "حطّم حجر الصلابة"
		2: return "طهّر القاعة الصامتة"
		3: return "اهزم حارس الطابق (حطّم موقديه)"
		4: return "ابحث عن الحجر الحقيقي بين الكاذبة (يهمس)"
		5: return "اجمع المفاتيح الحجرية وضعها في الأختام (%d/٥)" % vt_seals_done
		6: return "اهزم الملك المتكبّر أخيرًا" if not vt_smith_present else "الحدّاد الصامت ينتظر"
		7: return "حطّم أحجار الموت ثم حجر القتل"
		8: return "اعثر على مفتاح الختم الحقيقي"
		9: return "قابض الرماد — أشعل المواقد أثناء قناته"
	return ""


func _p2_tower_cleanup_floor() -> void:
	for m in vt_monsters:
		if is_instance_valid(m.get("poly")):
			(m["poly"] as Sprite2D).queue_free()
		if is_instance_valid(m.get("bar")):
			(m["bar"] as Polygon2D).queue_free()
		if is_instance_valid(m.get("bar_bg")):
			(m["bar_bg"] as Polygon2D).queue_free()
		monsters.erase(m)
	vt_monsters.clear()
	for st in vt_stones:
		if is_instance_valid(st.get("spr")):
			(st["spr"] as Sprite2D).queue_free()
	vt_stones.clear()
	for b in vt_braziers:
		if is_instance_valid(b.get("spr")):
			(b["spr"] as Sprite2D).queue_free()
	vt_braziers.clear()
	if not vt_boss.is_empty() and is_instance_valid(vt_boss.get("spr")):
		(vt_boss["spr"] as Sprite2D).queue_free()
	vt_boss = {}
	vt_smith_present = false
	if vt_smith_spr and is_instance_valid(vt_smith_spr):
		vt_smith_spr.queue_free()
		vt_smith_spr = null
	if boss_bar:
		boss_bar.visible = false
		boss_bar_bg.visible = false
		boss_name_label.visible = false


func _p2_tower_exit(cleared: bool) -> void:
	_p2_tower_cleanup_floor()
	vt_active = false
	vt_floor = 0
	progression.player_pos = P2_TOWER_DOOR + Vector2(0, 90)
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos
	camera.reset_smoothing()
	region = "heights"
	_set_ambience("heights", true)
	_fr_chunk_manager(true)
	if not cleared:
		_update_hud("غادرتَ البرج. الغنائم معك، والحدّاد ينتظر صعودًا جديدًا.")
	autosave()


func _p2_on_death() -> void:
	if vt_active:
		# ash pile stays at floor entrance: die() sets it at death pos; move to door
		_p2_tower_cleanup_floor()
		vt_active = false
		vt_floor = 0


func _p2_clamp_arena() -> void:
	if vt_active:
		progression.player_pos.x = clampf(progression.player_pos.x, VT_ARENA.position.x + 30.0, VT_ARENA.position.x + VT_ARENA.size.x - 30.0)
		progression.player_pos.y = clampf(progression.player_pos.y, VT_ARENA.position.y + 50.0, VT_ARENA.position.y + VT_ARENA.size.y - 30.0)


func _p2_vt_stone(pos: Vector2, hp: int, kind: String, true_stone := false) -> Dictionary:
	var spr := _sprite("res://assets/sprites/btv_prop_chain_anchor_v01.png", pos - Vector2(32, 64), 2.5)
	if true_stone:
		spr.modulate = Color(1.25, 1.15, 0.9) # shimmer hint: discoverable, not marked
	var st := {"pos": pos, "hp": hp, "max_hp": hp, "alive": true, "kind": kind, "true_stone": true_stone, "spr": spr}
	vt_stones.append(st)
	return st


func _p2_vt_brazier(pos: Vector2) -> void:
	var spr := _sprite("res://assets/sprites/btv_prop_blue_flame_brazier_v01.png", pos - Vector2(32, 96), 2.0)
	spr.modulate = Color(0.45, 0.45, 0.55)
	vt_braziers.append({"pos": pos, "lit": false, "spr": spr})


func _p2_vt_boss(name_ar: String, file: String, hp: int, shield: int, dmg: int, def: int) -> void:
	var cycle_mult := 1.0 + 0.6 * float(progression.rebirth_cycle)
	var spr := _sprite("res://assets/sprites/%s.png" % file, VT_CENTER + Vector2(164, -192), 3.0) # P1-7 feet anchor
	vt_boss = {"name_ar": name_ar, "pos": VT_CENTER + Vector2(260, 0), "hp": int(round(float(hp) * cycle_mult)),
		"max_hp": int(round(float(hp) * cycle_mult)), "shield": shield, "alive": true, "dmg": dmg, "def": def,
		"phase": 1, "stagger": 0.0, "exposed": 0.0, "cooldown": 2.0, "channel": 0.0, "channel_cd": 12.0,
		"telegraph": 0.0, "flash": 0.0, "spr": spr, "summoned": {}, "file": file.replace("_idle_v01", ""), "prev_pos": VT_CENTER + Vector2(260, 0), "face_left": true}
	boss_bar.visible = true
	boss_bar_bg.visible = true
	boss_name_label.visible = true
	boss_name_label.text = name_ar
	play_sfx("boss_intro")
	_set_music("boss")


func _p2_floor_reward(f: int) -> void:
	var seals := int(round(100.0 * f * _p27_tower_reward_scale())) # P2-7 modifier
	_p27_daily_progress("tower", "")
	progression.add_item("seal_fals", seals)
	_gain_xp("melee", 80 * f)
	match f:
		3:
			progression.add_item("tome_ember", 10)
			progression.add_item("tome_shadow", 5)
		5:
			progression.add_item("gem_ember", 1)
			progression.add_item("gem_frost", 1)
		7:
			progression.add_item("gem_storm", 1)
			progression.add_item("gem_void", 1)
	_popup("أتممتَ الطابق %d! +%d فلس" % [f, seals])
	play_sfx("board_complete")


func _p2_tower_clear() -> void:
	_p27_tower_cleared() # P2-7 modifier clear record
	var first := progression.tower_clears == 0
	progression.tower_clears += 1
	progression.tower_title = true
	if not ("cos_title_tower" in progression.cosmetics_owned):
		progression.cosmetics_owned.append("cos_title_tower")
	if not ("cos_lantern_void" in progression.cosmetics_owned):
		progression.cosmetics_owned.append("cos_lantern_void")
	if not ("tower" in progression.lit_shrines):
		progression.lit_shrines.append("tower")
	var mins := float(Time.get_ticks_msec() - vt_start_msec) / 60000.0
	var seals := 5000 if first else 4250
	if mins < 25.0:
		seals += 1000
		_popup("صندوق السرعة! أتممتَ في أقل من ٢٥ دقيقة.")
	progression.add_item("seal_fals", seals)
	if progression.count("wpn_staff_tower") == 0:
		progression.add_item("wpn_staff_tower", 1)
		_popup("عصا البرج! رماد وفراغ في يد واحدة.")
	else:
		progression.add_item("gem_void", 2)
		progression.add_item("item_enchant_protection", 1)
		_popup("صندوق البرج: جوهرتا فراغ وحجر حماية.")
	_gain_xp("melee", 1000)
	_gain_xp("magic", 1000)
	play_sfx("shard_pickup")
	_p2_tower_exit(true)
	_update_hud("قمّة البرج! لقب «صاعد البرج» وفانوس الفراغ و%d فلس." % seals)
	_show_region("صاعد البرج")


func _p2_check_braziers() -> void:
	var lit := 0
	for b in vt_braziers:
		if b["lit"]:
			lit += 1
	if vt_floor == 3 and lit >= 2 and not vt_boss.is_empty() and vt_boss.get("alive", false):
		vt_boss["stagger"] = 4.0
		vt_boss["shield"] = 0
		_popup("انكسرت حماية حارس الطابق! اضرب الآن ×٢")
	if vt_floor == 9 and lit >= 3 and not vt_boss.is_empty() and vt_boss.get("alive", false) and float(vt_boss["channel"]) > 0.0:
		vt_boss["channel"] = 0.0
		vt_boss["exposed"] = 4.0
		vt_boss["shield"] = 0
		_popup("قابض الرماد مكشوف! ×٢.٥")


# ---------- guaranteed enchant smith (Lucas rule) ----------
func _p2_smith_cost(tier: int) -> int:
	return [500, 1200, 3000, 7500, 0][clampi(tier, 0, 4)]


func _p2_smith_cooldown_left() -> int:
	var now := int(Time.get_unix_time_from_system())
	var elapsed := now - progression.tower_smith_last_used
	if elapsed < 0:
		return 1200 # clock rollback: charge stays used
	return maxi(0, 1200 - elapsed)


func _p2_guaranteed_enchant(item_id: String) -> String:
	if vt_smith_used_run:
		_update_hud("الحدّاد الصامت استُخدم في هذا الصعود.")
		return "used_run"
	if _p2_smith_cooldown_left() > 0 and progression.tower_smith_last_used > 0:
		_update_hud("مطرقة الحدّاد تبرد. باقي %d دقيقة." % int(ceil(float(_p2_smith_cooldown_left()) / 60.0)))
		return "cooldown"
	var tier := clampi(int(progression.upgrades.get(item_id, 0)), 0, 5)
	if tier >= 5:
		# max-tier fallback: gem bundle, no wasted run
		vt_smith_used_run = true
		progression.tower_smith_last_used = int(Time.get_unix_time_from_system())
		progression.add_item("gem_void", 1)
		progression.add_item("gem_storm", 1)
		_popup("كل شيء في القمّة. الحدّاد يعطيك جوهرتين بدلًا من ذلك.")
		autosave()
		return "gem_bundle"
	var cost := _p2_smith_cost(tier)
	if progression.count("seal_fals") < cost:
		_update_hud("التسحير المضمون يحتاج %d فلس (أختام فقط، بلا مواد)." % cost)
		return "no_dinars"
	progression.add_item("seal_fals", -cost)
	progression.upgrades[item_id] = tier + 1
	vt_smith_used_run = true
	progression.tower_smith_last_used = int(Time.get_unix_time_from_system())
	play_sfx("craft")
	_popup("تسحير مضمون! %s +%d" % [_p2_item_name(item_id), tier + 1])
	autosave()
	return "success"


func _p2_vt_boss_ai(delta: float) -> void:
	var b := vt_boss
	b["flash"] = maxf(0.0, float(b["flash"]) - delta)
	b["stagger"] = maxf(0.0, float(b["stagger"]) - delta)
	b["exposed"] = maxf(0.0, float(b["exposed"]) - delta)
	b["cooldown"] = maxf(0.0, float(b["cooldown"]) - delta)
	var spr := b["spr"] as Sprite2D
	# 4-orientation: tower bosses face their travel direction.
	var _vt_orient := _track_orientation(b)
	var _vt_frame := "idle"
	if float(b["flash"]) > 0.0: _vt_frame = "hurt"
	elif Time.get_ticks_msec() - int(b.get("anim_atk_msec", -10000)) < 380: _vt_frame = "attack" # A03 strike frame
	elif float(b.get("telegraph", 0.0)) > 0.0: _vt_frame = "telegraph"
	elif (b["pos"] as Vector2).distance_to(progression.player_pos) > 90.0: _vt_frame = "move_2" if int(Time.get_ticks_msec() / 300) % 2 == 0 else "move_1"
	var _vt_path := _dir_frame_path(String(b.get("file", "btv_boss_haris_aljisr")), _vt_frame, _vt_orient)
	if ResourceLoader.exists(_vt_path): spr.texture = _tex(_vt_path)
	spr.flip_h = _vt_orient == "left" and not ("_%s_v04.png" % _vt_orient in _vt_path)
	spr.position = (b["pos"] as Vector2) - Vector2(96, 192)
	spr.z_index = _depth_z((b["pos"] as Vector2).y)
	spr.modulate = Color(2, 2, 2) if float(b["flash"]) > 0.0 else Color.WHITE
	if float(b["stagger"]) > 0.0 or float(b["exposed"]) > 0.0:
		return
	# floor 9 channel: braziers reset, light all 3 to expose
	if vt_floor == 9:
		b["channel_cd"] = float(b["channel_cd"]) - delta
		if float(b["channel"]) > 0.0:
			b["channel"] = float(b["channel"]) - delta
			if float(b["channel"]) <= 0.0:
				_popup("اكتملت قناة قابض الرماد!")
				damage_hero(int(b["dmg"]) * 2, 30)
			return
		if float(b["channel_cd"]) <= 0.0:
			b["channel_cd"] = 16.0
			b["channel"] = 7.0
			for br in vt_braziers:
				br["lit"] = false
				(br["spr"] as Sprite2D).modulate = Color(0.45, 0.45, 0.55)
			_popup("قابض الرماد يقنّت! أشعل المواقد الثلاثة!")
			play_sfx("boss_intro_waste")
			return
	# floor 6 stillness-in-light weakness
	if vt_floor == 6:
		if progression.player_pos.distance_to(vt_light_circle) <= 90.0 and not hero_moving:
			vt_still_timer += delta
			if vt_still_timer >= 2.0:
				vt_still_timer = 0.0
				b["stagger"] = 4.0
				b["shield"] = 0
				_popup("سكونك في النور أعمى الملك المتكبّر! اضرب ×٢")
				return
		else:
			vt_still_timer = 0.0
	# movement + attacks
	var to_hero: Vector2 = progression.player_pos - (b["pos"] as Vector2)
	var dist := to_hero.length()
	if dist > 90.0:
		b["pos"] = (b["pos"] as Vector2).move_toward(progression.player_pos, (55.0 + 12.0 * float(b["phase"])) * delta)
	if float(b["telegraph"]) > 0.0:
		b["telegraph"] = float(b["telegraph"]) - delta
		spr.modulate = Color(1.6, 0.8, 0.8)
		if float(b["telegraph"]) <= 0.0:
			b["anim_atk_msec"] = Time.get_ticks_msec() # A03
			if dist <= 130.0: damage_hero(int(b["dmg"]), 26)
		return
	if float(b["cooldown"]) <= 0.0:
		if dist <= 120.0:
			b["telegraph"] = 0.6
			b["cooldown"] = 2.2
			_floater("!", b["pos"], Color("#C0392B"))
		elif int(b["phase"]) >= 2 and dist <= 460.0:
			b["anim_atk_msec"] = Time.get_ticks_msec() # A03 volley cast frame (no warning: reported gap)
			b["cooldown"] = 3.0
			var base_ang := to_hero.angle()
			for i in range(-1, 2):
				var dir := Vector2.from_angle(base_ang + float(i) * 0.28)
				projectiles.append({"pos": (b["pos"] as Vector2) + Vector2(0, -50), "vel": dir * 300.0,
					"poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", b["pos"], 1.0, 3950),
					"dmg": int(round(float(b["dmg"]) * 0.7)), "acc": 26, "life": 3.0, "poison": false})
			play_sfx("cast_void", true)


func _fr_nearest_candidate(pos: Vector2) -> Dictionary:
	# P0-6b/c: nearest interactable wins. A shrine must not shadow a town
	# NPC standing nearer, and a secret cache must not shadow a dungeon
	# door (or vice versa when standing on the cache itself).
	var candidates: Array = []
	for id in FR_SECRETS:
		var d: float = pos.distance_to(FR_SECRETS[id]["pos"])
		if not (id in progression.mx2_secret_loot) and d <= 80.0:
			candidates.append({"kind": "secret", "id": id, "dist": d, "prio": 3})
	for id in FR_SHRINES:
		var d: float = pos.distance_to(FR_SHRINES[id]["pos"])
		if d <= 80.0:
			candidates.append({"kind": "shrine", "id": id, "dist": d, "prio": 2})
	for did in FR_DUNGEONS:
		var d: float = pos.distance_to(FR_DUNGEONS[did]["pos"])
		if d <= 100.0 and fr_dungeon_active == "":
			candidates.append({"kind": "dungeon", "id": did, "dist": d, "prio": 0})
	if fr_dungeon_active != "":
		var _lay := _p22_layout(fr_dungeon_active)
		var _gd: float = pos.distance_to(_lay["gate_pos"])
		if _gd <= 110.0:
			candidates.append({"kind": "dungeon_gate", "id": fr_dungeon_active, "dist": _gd, "prio": 0})
		var _cd: float = pos.distance_to(_lay["chest_pos"])
		if _cd <= 110.0:
			candidates.append({"kind": "dungeon_chest", "id": fr_dungeon_active, "dist": _cd, "prio": 0})
	for key in BOSS_LAIR:
		if key in ["proud", "qabid"]: continue
		var dd: float = pos.distance_to(_lair_door_pos(key))
		if dd <= 110.0 and lair_session.is_empty():
			candidates.append({"kind": "lair_door", "id": key, "dist": dd, "prio": 0})
	if not lair_session.is_empty():
		var lay: Dictionary = lair_session["layout"]
		for pair in [["lair_mural", lay["mural"]], ["lair_tool", lay["tool"]], ["lair_side", lay["side_chest"]], ["lair_exit", lay["entry"]], ["lair_portal", lay["portal"]]]:
			var pd: float = pos.distance_to(pair[1])
			if pd <= 110.0:
				candidates.append({"kind": pair[0], "id": String(lair_session["key"]), "dist": pd, "prio": 0})
		if lair_tool_ready != "" and (lay["arena"] as Rect2).has_point(pos):
			candidates.append({"kind": "lair_use_tool", "id": lair_tool_ready, "dist": 1.0, "prio": 0})
	for tid in FR_TOWNS:
		var town: Dictionary = FR_TOWNS[tid]
		for i in range(town["npcs"].size()):
			var d: float = pos.distance_to(_fr_npc_pos(tid, i))
			if d <= 80.0:
				candidates.append({"kind": "town", "id": tid, "idx": i, "dist": d, "prio": 1})
		for service in ["well", "forge", "board"]:
			var sd: float = pos.distance_to(_p21_service_pos(String(tid), service))
			if sd <= 90.0:
				candidates.append({"kind": "p21_service", "id": tid, "service": service, "dist": sd, "prio": 1})
	for g in p21_guards:
		var gd: float = pos.distance_to(g["pos"])
		if gd <= 85.0:
			candidates.append({"kind": "p21_guard", "id": g["tid"], "idx": int(g["idx"]), "dist": gd, "prio": 1})
	# P2-1: a physical town fixture wins over a patrolling guard passing it;
	# guards remain interactable when no fixture/NPC/shrine is in range.
	var p21_services := candidates.filter(func(c): return String(c["kind"]) == "p21_service")
	var p21_close_guards := candidates.filter(func(c): return String(c["kind"]) == "p21_guard" and float(c["dist"]) <= 20.0)
	if not p21_close_guards.is_empty() and p21_services.filter(func(c): return float(c["dist"]) <= 20.0).is_empty():
		candidates = p21_close_guards
	elif not p21_services.is_empty():
		candidates = p21_services
	var best: Dictionary = {}
	for c in candidates:
		if best.is_empty() or float(c["dist"]) < float(best["dist"]) - 0.001 or (absf(float(c["dist"]) - float(best["dist"])) <= 0.001 and int(c["prio"]) < int(best["prio"])):
			best = c
	return best


func _fr_prompt() -> String:
	var pos = progression.player_pos
	if not fr_event.is_empty() and pos.distance_to(fr_event["pos"]) <= 110.0:
		return "تفاعل: %s" % FR_EVENT_DEFS[fr_event["id"]]["name_ar"]
	for key in fr_weak_objects:
		if fr_warden_active == key:
			for o in fr_weak_objects[key]:
				if not o["lit"] and pos.distance_to(o["pos"]) <= 90.0:
					return "تفاعل: %s" % FR_WARDENS[key]["weak_ar"]
	var c := _fr_nearest_candidate(pos)
	if c.is_empty():
		return ""
	match String(c["kind"]):
		"secret":
			return "شيء يلمع… تفاعل: افتح %s" % FR_SECRETS[c["id"]]["name_ar"]
		"shrine":
			return "تفاعل: %s — راحة وسفر" % FR_SHRINES[c["id"]]["name_ar"]
		"dungeon":
			return "تفاعل: ادخل %s" % FR_DUNGEONS[c["id"]]["name_ar"]
		"dungeon_gate":
			return "تفاعل: اخرج من %s" % FR_DUNGEONS[c["id"]]["name_ar"] if fr_dungeon_exit_unlocked else "البوابة مقفلة — تفاعل: هروب طارئ"
		"dungeon_chest":
			return "تفاعل: افتح صندوق الكنز" if fr_dungeon_exit_unlocked and not fr_dungeon_chest_claimed else "صندوق مختوم"
		"town":
			return "تفاعل: تحدّث مع %s" % FR_TOWNS[c["id"]]["npcs"][int(c["idx"])][0]
		"p21_service":
			return "تفاعل: %s" % P21_SERVICE_AR[c["service"]]
		"p21_guard":
			return "تفاعل: حارس %s" % FR_TOWNS[c["id"]]["name_ar"]
		"lair_door":
			return "تفاعل: باب وكر %s · مستوى %d" % [BOSS_LAIR[c["id"]]["name_ar"], int(BOSS_LAIR[c["id"]]["level"])]
		"lair_mural": return "تفاعل: اقرأ الجدارية"
		"lair_tool": return "تفاعل: أداة الضعف"
		"lair_portal": return "تفاعل: ادخل صالة الزعيم"
		"lair_side": return "تفاعل: الغرفة الجانبية"
		"lair_exit": return "تفاعل: اخرج من الوكر"
		"lair_use_tool": return "تفاعل: استعمل أداة الضعف"
	return ""


func _fr_dungeon_enter(did: String) -> void:
	_qst_event("enter", did, 1) # P2-6 quest enter
	_p22_enter(did) # P2-2


func _fr_dungeon_exit() -> void:
	_p22_exit() # P2-2: only called when unlocked


# ================= G4 WARDEN ARENA RULES (_g4_) =================
# Improvement plan Stage 4 G4: each of the 8 wardens gets ONE persistent
# arena rule that changes what the player does, on top of the shared AI,
# the BM zone pattern and the once-per-phase signature. Rules are fair:
# always visible (ground polygon), hinted once per fight, dodge avoids the
# slow, and none of them gates progress or replaces the weakness objects.
const G4_WARDEN_RULES := {
	"nebula": {"mech_ar": "ظلمة السديم", "hint_ar": "الظلمة تبطئك — ابقَ داخل قرص نور النجوم المتحرّك", "hint_en": "Darkness slows you — stay inside the moving starlight disc"},
	"salt": {"mech_ar": "قشرة الملح", "hint_ar": "قشرة الملح تتكوّن عليك — تفادَ لتكسرها قبل أن تبطئك", "hint_en": "Salt crust forms on you — dodge to crack it before it slows you"},
	"reed": {"mech_ar": "فيضان القصب", "hint_ar": "عمود الماء يتنقّل — اخرج من العمود المغمور حتى لا تبطأ", "hint_en": "The flooded column moves — leave it or the water slows you"},
	"anvil": {"mech_ar": "حرارة المسبك", "hint_ar": "حرارة المسبك تشتدّ قرب الحدّاد — اضرب وابتعد لتبرد", "hint_en": "Forge heat builds near the Smith — strike, then step out to cool"},
	"canyon": {"mech_ar": "أثر الحبر", "hint_ar": "حبرك يبقى خلفك — لا تعبر أثرك القديم حتى لا تبطأ", "hint_en": "Your ink trail remains — do not cross your old trail or you slow"},
	"balcony": {"mech_ar": "جاذبية الشرفة", "hint_ar": "الشرفة تسحبك شمالًا — احتمِ قرب المقاعد الباردة", "hint_en": "The balcony pulls you north — shelter by the cold seats"},
	"drowned": {"mech_ar": "مدّ القاضي", "hint_ar": "خطّ المدّ يتحرّك — ابقَ فوق الماء حتى لا تبطأ", "hint_en": "The tide line moves — stay above the water or you slow"},
	"waste_deep": {"mech_ar": "جذور متكاثرة", "hint_ar": "الجذور تنبت حيث تقف وتتراكم — غيّر مكانك باستمرار", "hint_en": "Roots grow where you stand and pile up — keep relocating"},
}

func _g4_clear(key: String) -> void:
	var b: Dictionary = fr_wardens.get(key, {})
	if b.is_empty():
		return
	for poly in b.get("g4_polys", []):
		if is_instance_valid(poly):
			(poly as Polygon2D).queue_free()
	b["g4_polys"] = []
	b["g4_state"] = ""

func _g4_disc_pts(center: Vector2, radius: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(28):
		var a := TAU * float(i) / 28.0
		pts.append(center + Vector2(cos(a), sin(a) * 0.72) * radius)
	return pts

func _g4_rect_pts(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, rect.position + Vector2(rect.size.x, 0), rect.position + rect.size, rect.position + Vector2(0, rect.size.y)])

func _g4_set_polys(b: Dictionary, shapes: Array, color: Color) -> void:
	var polys: Array = b.get("g4_polys", [])
	while polys.size() > shapes.size():
		var extra = polys.pop_back()
		if is_instance_valid(extra):
			(extra as Polygon2D).queue_free()
	while polys.size() < shapes.size():
		var poly := Polygon2D.new()
		poly.z_index = 3890 # under BM telegraph zones (3900), over ground
		add_child(poly)
		polys.append(poly)
	for i in range(shapes.size()):
		var poly := polys[i] as Polygon2D
		poly.polygon = shapes[i]
		poly.color = color
		poly.visible = true
	b["g4_polys"] = polys

func _g4_slow() -> void:
	if dodge_timer <= 0.0:
		ra_hero_slow = maxf(ra_hero_slow, 0.25)

func _g4_warden_tick(key: String, delta: float) -> void:
	var b: Dictionary = fr_wardens.get(key, {})
	if b.is_empty() or not b.get("alive", false) or fr_warden_active != key or hero_dead:
		_g4_clear(key)
		return
	var def: Dictionary = FR_WARDENS[key]
	var arena: Rect2 = def["arena"]
	var p := progression.player_pos
	var phase := int(b.get("phase", 1))
	var pace := 1.0 + 0.15 * float(phase - 1) # later phases press a little harder
	if not bool(b.get("g4_seen", false)):
		b["g4_seen"] = true
		b["g4_t"] = 0.0
		b["g4_meter"] = -1.5 if key == "salt" else 0.0 # salt first-cycle grace
		b["g4_trail"] = []
		b["g4_patches"] = []
		_popup("%s — %s: %s" % [def["name_ar"], G4_WARDEN_RULES[key]["mech_ar"], _tr(String(G4_WARDEN_RULES[key]["hint_ar"]), String(G4_WARDEN_RULES[key]["hint_en"]))])
	if float(b.get("stagger", 0.0)) > 0.0:
		b["g4_state"] = "punish_window" # clean punish window: rule pauses
		return
	b["g4_t"] = float(b.get("g4_t", 0.0)) + delta * pace
	var t := float(b["g4_t"])
	b["g4_state"] = "safe"
	match key:
		"nebula": # moving safe ground in darkness; lit mirrors are safe pools
			var center := arena.get_center() + Vector2(cos(t * 0.45) * 130.0, sin(t * 0.45) * 105.0)
			var shapes0: Array = [_g4_disc_pts(center, 140.0)]
			var in_light := p.distance_to(center) <= 140.0
			for o in fr_weak_objects.get(key, []):
				if o["lit"]:
					shapes0.append(_g4_disc_pts(o["pos"], 95.0))
					if p.distance_to(o["pos"]) <= 95.0:
						in_light = true
			_g4_set_polys(b, shapes0, Color(0.85, 0.88, 1.0, 0.20))
			b["g4_safe_pos"] = center
			if not in_light and t > 2.0: # 2s entry grace to read the hint
				b["g4_state"] = "dark_slow"
				_g4_slow()
		"salt": # crust builds until the hero dodges
			var threshold: float = [4.0, 3.7, 3.4][phase - 1]
			if dodge_timer > 0.0:
				b["g4_meter"] = minf(float(b.get("g4_meter", 0.0)), 0.0)
			else:
				b["g4_meter"] = minf(float(b.get("g4_meter", 0.0)) + delta, threshold)
			var meter := float(b["g4_meter"])
			var crust_col := Color(0.92, 0.62, 0.20, 0.30) if meter >= threshold * 0.75 else Color(0.96, 0.93, 0.82, 0.10 + 0.05 * maxf(meter, 0.0))
			_g4_set_polys(b, [_g4_disc_pts(p, 38.0 + maxf(meter, 0.0) * 11.0)], crust_col)
			if meter >= threshold:
				b["g4_state"] = "crust"
				_g4_slow()
		"reed": # one flooded column cycles across the arena
			var col_w := arena.size.x / 5.0
			var safe_col: int = [2, 3, 4, 3, 2, 1, 0, 1][int(t / 4.0) % 8] # ping-pong, adjacent only
			var rects: Array = []
			for ci in range(5):
				if ci != safe_col:
					rects.append(_g4_rect_pts(Rect2(arena.position.x + ci * col_w, arena.position.y, col_w, arena.size.y)))
			_g4_set_polys(b, rects, Color(0.10, 0.55, 0.50, 0.20))
			b["g4_safe_col"] = safe_col
			if int((p.x - arena.position.x) / col_w) != safe_col:
				b["g4_state"] = "flooded"
				_g4_slow()
		"anvil": # forge heat: hit-and-run
			var near := p.distance_to(b["pos"]) <= 180.0 and String(b.get("state", "idle")) not in ["signature", "recover"]
			b["g4_meter"] = clampf(float(b.get("g4_meter", 0.0)) + (delta if near else -delta * 3.0), 0.0, 10.0)
			var heat := float(b["g4_meter"])
			_g4_set_polys(b, [_g4_disc_pts(b["pos"], 180.0)], Color(0.98, 0.45, 0.12, 0.05 + 0.025 * heat))
			b["g4_state"] = "heat" if near else "cooling"
			if heat >= 10.0:
				b["g4_meter"] = 0.0
				b["g4_state"] = "burn"
				_floater(_tr("احترقتَ بحرارة المسبك!", "Forge heat burns you!"), p, Color("#E67E22"))
				progression.hero_hp -= mitigate(16.0, int(progression.defence())) # environmental: no dodge/acc roll
				_update_hud()
				if progression.hero_hp <= 0:
					_die()
				else: # eject makes hit-and-run self-enforcing
					var away := (p - (b["pos"] as Vector2)).normalized()
					if away == Vector2.ZERO: away = Vector2.DOWN
					progression.player_pos = Vector2(clampf(p.x + away.x * 90.0, arena.position.x + 30.0, arena.position.x + arena.size.x - 30.0), clampf(p.y + away.y * 90.0, arena.position.y + 30.0, arena.position.y + arena.size.y - 30.0))
		"canyon": # ink trail: do not cross your own old path
			var trail: Array = b.get("g4_trail", [])
			b["g4_meter"] = float(b.get("g4_meter", 0.0)) + delta
			if float(b["g4_meter"]) >= 0.4 and (trail.is_empty() or p.distance_to(trail[trail.size() - 1]["pos"]) > 48.0):
				b["g4_meter"] = 0.0
				trail.append({"pos": p, "age": 0.0})
				while trail.size() > 24:
					trail.pop_front()
			var shapes: Array = []
			var kept: Array = []
			for mark in trail:
				mark["age"] = float(mark["age"]) + delta
				if float(mark["age"]) > 12.0:
					continue
				kept.append(mark)
				if float(mark["age"]) > 2.5:
					shapes.append(_g4_disc_pts(mark["pos"], 26.0))
					if p.distance_to(mark["pos"]) <= 26.0 and dodge_timer <= 0.0 and float(b.get("g4_icd", 0.0)) <= 0.0:
						b["g4_state"] = "ink_slow"
						b["g4_icd"] = 2.5
						_g4_slow()
						mark["age"] = 99.0 # crossing consumes/smears the ink open
			b["g4_icd"] = maxf(0.0, float(b.get("g4_icd", 0.0)) - delta)
			b["g4_trail"] = kept
			_g4_set_polys(b, shapes, Color(0.20, 0.35, 0.85, 0.26))
		"balcony": # north pull unless sheltered by a cold seat
			var sheltered := false
			var shapes2: Array = []
			for o in fr_weak_objects.get(key, []):
				if o["lit"]:
					continue # broken seat = lost cover (tradeoff)
				shapes2.append(_g4_disc_pts(o["pos"], 90.0))
				if p.distance_to(o["pos"]) <= 90.0:
					sheltered = true
			_g4_set_polys(b, shapes2, Color(0.75, 0.85, 0.98, 0.16))
			if sheltered:
				b["g4_state"] = "sheltered"
			else:
				b["g4_state"] = "pulled"
				if dodge_timer <= 0.0:
					progression.player_pos.y = clampf(p.y - (30.0 * delta if t > 2.0 else 0.0), arena.position.y + 30.0, arena.position.y + arena.size.y - 30.0)
		"drowned": # rising tide line sweeps the arena
			var tide_y := arena.get_center().y + sin(t * 0.45) * 125.0
			var rect2 := Rect2(arena.position.x, tide_y, arena.size.x, arena.position.y + arena.size.y - tide_y)
			_g4_set_polys(b, [_g4_rect_pts(rect2)], Color(0.15, 0.45, 0.95, 0.22))
			b["g4_tide_y"] = tide_y
			if p.y > tide_y:
				b["g4_state"] = "tide_slow"
				_g4_slow()
		"waste_deep": # root patches grow where the hero stood and accumulate
			var patches: Array = b.get("g4_patches", [])
			b["g4_meter"] = float(b.get("g4_meter", 0.0)) + delta * pace
			if float(b["g4_meter"]) >= (2.5 if patches.is_empty() else 5.0):
				b["g4_meter"] = 0.0
				if patches.size() >= 5:
					patches.clear() # wither together, clean breather before regrowth
					_floater(_tr("ذبلت الجذور القديمة", "The old roots wither"), p, Color("#8BC34A"))
				else:
					patches.append({"pos": p, "age": 0.0})
			var shapes3: Array = []
			for patch in patches:
				patch["age"] = float(patch["age"]) + delta
				shapes3.append(_g4_disc_pts(patch["pos"], 68.0))
				var rel: Vector2 = p - (patch["pos"] as Vector2)
				if float(patch["age"]) > 0.8 and (rel.x * rel.x) / (68.0 * 68.0) + (rel.y * rel.y) / (49.0 * 49.0) <= 1.0:
					b["g4_state"] = "root_slow"
					_g4_slow()
			b["g4_patches"] = patches
			_g4_set_polys(b, shapes3, Color(0.45, 0.30, 0.12, 0.28))

func _fr_warden_physics(delta: float) -> void:
	# A05 audio safety net: warden kill clears fr_warden_active in economy
	# code with no music restore; if boss music plays but no boss is active
	# anywhere, sting + return to the region loop. Other boss deaths
	# already restore music themselves, so this stays a no-op for them.
	if music_region == "boss" and not hero_dead and fr_warden_active == "" and ra_boss_active == "" and rb_boss_active == "" and rc_boss_active == "" and not boss_active and not vt_boss.get("alive", false):
		var parent := _fr_parent_region(amb_region)
		if parent in ["forest", "marsh", "desert", "heights", "ruins", "throne", "waste"]:
			play_sfx("boss_defeat_" + parent)
		_set_music(region if region != "" else "valley")
	for key in FR_WARDENS:
		var b: Dictionary = fr_wardens.get(key, {})
		if b.is_empty():
			continue
		for o in fr_weak_objects.get(key, []):
			if o["lit"]:
				o["timer"] = float(o["timer"]) - delta
				if float(o["timer"]) <= 0.0:
					o["lit"] = false
					(o["spr"] as Sprite2D).modulate = Color.WHITE
		if not b.get("alive", false):
			_g4_clear(key) # G4 arena rule visuals end with the warden
			continue
		var def: Dictionary = FR_WARDENS[key]
		var arena: Rect2 = def["arena"]
		b["flash"] = maxf(0.0, float(b["flash"]) - delta)
		_p17_sync_warden(key) # P1-7 own frames/facing/feet anchor
		if fr_warden_active == "" and arena.has_point(progression.player_pos):
			fr_warden_active = key
			boss_bar_bg.visible = true; boss_bar.visible = true; boss_name_label.visible = true
			boss_name_label.text = "%s%s · مستوى %d · %s" % [def["name_ar"], " — صدى" if b["echo"] else "", int(BOSS_LAIR[key]["echo_level"] if b["echo"] else BOSS_LAIR[key]["level"]), _rank_text(int(BOSS_LAIR[key]["rank"]))]
			_boss_say(key, "intro_ar")
			_boss_splash(key, bool(b["echo"]))
			_popup("%s — %s" % [def["name_ar"], def["weak_ar"]])
			play_sfx("boss_intro_" + _fr_parent_region(key))
			_set_music("boss") # A05: wardens had intro sting but explore music
		if fr_warden_active != key:
			_g4_clear(key)
			continue
		if not arena.grow(180.0).has_point(progression.player_pos):
			fr_warden_active = ""
			boss_bar.visible = false; boss_bar_bg.visible = false; boss_name_label.visible = false
			_fr_reset_wardens()
			_set_music(region if region != "" else "valley") # A05: end boss music on retreat
			_update_hud("تراجعتَ. عاد الحارس إلى أرضه.")
			continue
		boss_bar.size.x = 576.0 * clampf(float(b["hp"]) / float(maxi(1, int(b["max_hp"]))), 0.0, 1.0)
		boss_bar.color = Color("#6FC7E8") if int(b["shield"]) > 0 else Color("#C0392B")
		_g4_warden_tick(key, delta) # G4: one persistent arena rule per warden
		# P1-7 signature attack: exactly once in each phase, telegraphed.
		if String(b["state"]) != "signature" and float(b["stagger"]) <= 0.0:
			b["sig_timer"] = maxf(0.0, float(b.get("sig_timer", 1.4)) - delta)
			if float(b["sig_timer"]) <= 0.0 and not (b.get("sig_done", {}) as Dictionary).has(int(b["phase"])):
				_p17_warden_signature(key, int(b["phase"]))
		if float(b["stagger"]) > 0.0:
			b["stagger"] = float(b["stagger"]) - delta
			continue
		b["cooldown"] = maxf(0.0, float(b["cooldown"]) - delta)
		b["timer"] = float(b["timer"]) - delta
		var dist = progression.player_pos.distance_to(b["pos"])
		if String(b["state"]) == "signature":
			if float(b["timer"]) <= 0.0:
				b["state"] = "recover"; b["timer"] = 0.55
			continue
		if String(b["state"]) == "telegraph":
			if float(b["timer"]) <= 0.0:
				if dist <= 135.0:
					damage_hero(int(def["dmg"]), int(def["acc"]))
					progression.player_pos += (progression.player_pos - b["pos"]).normalized() * 46.0
				b["state"] = "recover"; b["timer"] = 0.9
			continue
		if String(b["state"]) == "recover":
			if float(b["timer"]) <= 0.0:
				b["state"] = "idle"
			continue
		if dist > 105.0:
			b["pos"] = b["pos"].move_toward(progression.player_pos, float(def["speed"]) * (1.25 if int(b["phase"]) == 3 else 1.0) * delta)
			b["pos"].x = clampf(b["pos"].x, arena.position.x + 40, arena.position.x + arena.size.x - 40)
			b["pos"].y = clampf(b["pos"].y, arena.position.y + 40, arena.position.y + arena.size.y - 40)
		if float(b["cooldown"]) <= 0.0:
			if dist <= 125.0:
				b["state"] = "telegraph"; b["timer"] = 0.6; b["cooldown"] = 2.6
				_floater("!", b["pos"], Color("#C0392B"))
			elif dist <= 460.0:
				b["cooldown"] = 4.5 if int(b["phase"]) < 3 else 3.2
				var base: Vector2 = (progression.player_pos - b["pos"]).normalized()
				for ang in [-0.32, 0.0, 0.32]:
					projectiles.append({"pos": b["pos"] + Vector2(0, -50), "vel": base.rotated(ang) * 250.0,
						"poly": _proj_sprite("res://assets/sprites/btv_fx_ember_projectile_v01.png", b["pos"], 1.0, 3950),
						"dmg": int(def["dmg"]) - 6, "acc": int(def["acc"]), "life": 3.5, "poison": key == "nebula"})


func _p13_event_tick(delta: float) -> void:
	if fr_event.is_empty():
		return
	var obj: Dictionary = fr_event.get("objective", {})
	if obj.is_empty():
		return
	var kind := String(obj["kind"])
	var player: Vector2 = progression.player_pos
	if float(obj["time_left"]) > 0.0:
		obj["time_left"] = float(obj["time_left"]) - delta
		if float(obj["time_left"]) <= 0.0:
			_p13_fail("انتهى وقت الحدث: %s" % FR_EVENT_DEFS[fr_event["id"]]["name_ar"])
			return
	# Companion follows the hero (escort / pet follow).
	if obj.has("companion_pos"):
		var cp: Vector2 = obj["companion_pos"]
		if cp.distance_to(player) > 90.0:
			cp = cp.move_toward(player, 150.0 * delta)
			obj["companion_pos"] = cp
		var spr = fr_event.get("companion")
		if spr != null and is_instance_valid(spr):
			(spr as Sprite2D).position = cp - Vector2(32, 80)
			(spr as Sprite2D).z_index = _depth_z(cp.y)
	match kind:
		"kill":
			var alive := 0
			for m in fr_event["monsters"]:
				if m["alive"]: alive += 1
			if alive == 0:
				if int(obj.get("waves_left", 0)) > 0:
					obj["waves_left"] = int(obj["waves_left"]) - 1
					fr_event["monsters"].clear()
					_p13_spawn_wave(int(obj.get("wave_size", 3)))
					_update_hud("موجة أخرى تقترب!")
				else:
					_p13_complete()
		"cache":
			var alive2 := 0
			for m in fr_event["monsters"]:
				if m["alive"]: alive2 += 1
			if alive2 == 0 and int(obj["phase"]) == 1:
				obj["phase"] = 2
				obj["target"] = fr_event["pos"]
				_update_hud("سقط الحارس! افتح الصندوق عند العلامة.")
			elif int(obj["phase"]) == 2 and player.distance_to(obj["target"]) <= float(obj["radius"]):
				_p13_complete()
		"travel", "hazard":
			if kind == "hazard":
				obj["hazard_tick"] = float(obj["hazard_tick"]) - delta
				if float(obj["hazard_tick"]) <= 0.0:
					obj["hazard_tick"] = 4.0
					var idx := _p13_region_index(String(fr_event.get("region", "valley")))
					damage_hero(4 + idx * 2, 30)
					_floater("العاصفة تنهشك!", player, Color("#E8C86A"))
			if player.distance_to(obj["target"]) <= float(obj["radius"]):
				_p13_complete()
		"escort", "follow":
			var cp2: Vector2 = obj.get("companion_pos", player)
			if player.distance_to(obj["target"]) <= float(obj["radius"]) and cp2.distance_to(obj["target"]) <= 300.0:
				_p13_complete()
		"zone":
			if player.distance_to(obj["target"]) <= float(obj["radius"]):
				obj["progress"] = float(obj["progress"]) + delta
				obj["hazard_tick"] = float(obj["hazard_tick"]) - delta
				if float(obj["hazard_tick"]) <= 0.0:
					obj["hazard_tick"] = 5.0
					var idx2 := _p13_region_index(String(fr_event.get("region", "valley")))
					damage_hero(3 + idx2 * 2, 30)
				if float(obj["progress"]) >= float(obj["duration"]):
					_p13_complete()
			else:
				obj["progress"] = maxf(0.0, float(obj["progress"]) - delta * 0.5)


func _fr_event_physics(delta: float) -> void:
	if fr_event.is_empty():
		fr_event_timer -= delta
		if fr_event_timer <= 0.0:
			fr_event_timer = rng.randf_range(45.0, 90.0)
			fr_event_pity += 1
			if fr_event_pity >= 3 or rng.randf() < 0.55:
				if _fr_spawn_event():
					fr_event_pity = 0
		return
	fr_event["timer"] = float(fr_event["timer"]) - delta
	if float(fr_event["timer"]) <= 0.0:
		_update_hud("انتهى الحدث: %s" % FR_EVENT_DEFS[fr_event["id"]]["name_ar"])
		_fr_end_event(false)
		return
	_p13_event_tick(delta)  # P1-3: kill/travel/zone/escort/follow/hazard/cache objectives


func _fr_physics(delta: float) -> void:
	_fr_process_spawn_queue()
	fr_active_timer += delta
	if fr_active_timer >= 0.25:
		fr_active_timer = 0.0
		_fr_refresh_active()
	# Node respawn at 1Hz (stability phase0).
	fr_node_tick += delta
	if fr_node_tick >= 1.0:
		var tick = fr_node_tick
		fr_node_tick = 0.0
		for n in nodes:
			if n["depleted"]:
				n["respawn"] = float(n["respawn"]) - tick
				if float(n["respawn"]) <= 0.0:
					n["depleted"] = false
					n["strikes_left"] = int(NODE_TYPES[n["type"]]["strikes"])
					(n["poly"] as Sprite2D).modulate.a = 1.0
	_fr_update_daynight(delta)
	_fr_event_physics(delta)
	_fr_warden_physics(delta)
	# Friendly magic vs wardens.
	if fr_warden_active != "":
		for p in projectiles:
			if bool(p.get("friendly", false)) and not bool(p.get("fr_hit", false)):
				var b: Dictionary = fr_wardens[fr_warden_active]
				if b.get("alive", false) and p["pos"].distance_to(b["pos"]) <= 52.0:
					p["fr_hit"] = true
					p["life"] = 0.0
					_fr_damage_warden(fr_warden_active, float(p.get("raw", 10.0)))
	_p22_tick(delta) # P2-2 waves/traps/mini-boss/chest/locked exit
	# East hazards: salt thirst-lite + reed slow (parent lessons, softer).
	fr_hazard_tick += delta
	if fr_hazard_tick >= 0.5:
		fr_hazard_tick = 0.0
		var reg = _mx_region_at(progression.player_pos)
		if reg == "salt" and not _rb_in_shade(progression.player_pos):
			rb_thirst = clampf(rb_thirst + 0.7 * (1.0 - _pet_bonus("thirst")), 0.0, 100.0)
	# Discovery popups (East sub-areas).
	fr_discover_timer += delta
	if fr_discover_timer >= 0.5:
		fr_discover_timer = 0.0
		_fr_discovery()
		_fr_update_schedules()
		for id in fr_secret_sprites:
			(fr_secret_sprites[id] as Sprite2D).visible = not (id in progression.mx2_secret_loot) and progression.player_pos.distance_squared_to(FR_SECRETS[id]["pos"]) <= 1700.0 * 1700.0
	# Screen shake (graphics setting) + stuck detector.
	if fr_shake_timer > 0.0:
		fr_shake_timer = maxf(0.0, fr_shake_timer - delta)
		if camera and bool(settings.get("screen_shake", true)):
			camera.offset = Vector2(70, 45) + Vector2(rng.randf_range(-7, 7), rng.randf_range(-5, 5)) * (fr_shake_timer / 0.25) # safe-area base + shake
			if fr_shake_timer <= 0.0:
				camera.offset = Vector2(70, 45)
	if hero_moving:
		if progression.player_pos.distance_squared_to(fr_last_safe_pos) < 4.0:
			fr_stuck_timer += delta
			if fr_stuck_timer >= 3.0:
				fr_stuck_timer = 0.0
				progression.player_pos = fr_last_safe_pos + Vector2(0, 70)
				_update_hud("وجدتَ ممرًا بين الصخور.")
		else:
			fr_stuck_timer = 0.0
			if int(Engine.get_physics_frames()) % 30 == 0:
				fr_last_safe_pos = progression.player_pos
	if fr_hero_shadow:
		fr_hero_shadow.position = progression.player_pos + Vector2(0, 2) # grounded under baked base, not detached
		fr_hero_shadow.z_index = _depth_z(progression.player_pos.y) - 1
		fr_hero_shadow.visible = bool(settings.get("shadows", true))


func _p27_tower_cleared() -> void:
	if p27_tower_mod != "" and not (p27_tower_mod in progression.tower_mods_done):
		progression.tower_mods_done.append(p27_tower_mod)
		_popup("معدِّل البرج أُتمّ: %s" % String(P27_TOWER_MODS[p27_tower_mod]["name_ar"]))
	p27_tower_mod = ""


func _p21_town_at(pos: Vector2, radius := P21_SAFE_RADIUS) -> String:
	for tid in FR_TOWNS:
		if pos.distance_to(FR_TOWNS[tid]["pos"]) <= radius:
			return String(tid)
	return ""


func _p21_in_safe_zone(pos: Vector2) -> bool:
	return _p21_town_at(pos) != ""


const F2_SAFE_RADIUS := 360.0
var f2_shrine_positions: Array = [] # cached once; shrine positions are fixed
func _f2_in_safe_zone(pos: Vector2) -> bool:
	# F2: idle hero at start / any shrine must take no enemy damage.
	# Perf: called twice per active monster per physics frame. The old body
	# rebuilt the 41-entry _mx_all_shrines() dict on every loop iteration
	# (~0.88ms/call -> boss-fight physics avg 18ms). Cache positions once.
	if f2_shrine_positions.is_empty():
		f2_shrine_positions.append(Vector2(400, 680))
		var all := _mx_all_shrines()
		for id in all:
			f2_shrine_positions.append(all[id]["pos"])
	var r2 := F2_SAFE_RADIUS * F2_SAFE_RADIUS
	for sp in f2_shrine_positions:
		if pos.distance_squared_to(sp) <= r2:
			return true
	return false


func _p21_service_pos(tid: String, service: String) -> Vector2:
	return FR_TOWNS[tid]["pos"] + P21_TOWNS[tid]["services"][service]


func _p21_guard_pos(tid: String, idx: int, t: float) -> Vector2:
	# Perimeter patrol inside the safe radius, clear of fixtures/buildings.
	var c: Vector2 = FR_TOWNS[tid]["pos"]
	var angle := t * 0.075 + float(idx) * PI + float(abs(hash(tid)) % 628) / 100.0
	return c + Vector2(cos(angle), sin(angle) * 0.72) * 500.0


func _p21_ensure() -> void:
	if p21_done or prop_sprites.is_empty():
		return
	_fxc_ensure()
	p21_done = true
	for tid in FR_TOWNS:
		var town: Dictionary = FR_TOWNS[tid]
		var def: Dictionary = P21_TOWNS[tid]
		var c: Vector2 = town["pos"]
		# Three authored buildings join the two existing north houses = 5.
		for i in range(P21_BUILDING_KINDS.size()):
			var base: Vector2 = c + def["buildings"][i]
			var path := "res://assets/sprites/btv_prop_town_%s_%s_v05.png" % [tid, P21_BUILDING_KINDS[i]]
			_vf2_prop(path, base, 0.80)
			fxc_rects.append(_fxc_house_rect(base))
			_fxc_doorstep(base)
			_label(P21_BUILDING_AR[i], base + Vector2(-200, -218), 16, Color("#D8C9A3"))
			p21_buildings += 1
		# Physical services. The shrine prop already exists at c+(0,-200);
		# well/forge/board are new reachable town fixtures with labels.
		var service_files := {"well": "btv_prop_well_v05", "forge": "btv_prop_forge_v04", "board": "btv_prop_board_of_whispers_v01"}
		var service_scales := {"well": 0.92, "forge": 0.72, "board": 2.15}
		for service in ["well", "forge", "board"]:
			var pos := _p21_service_pos(String(tid), service)
			_vf2_prop("res://assets/sprites/%s.png" % service_files[service], pos, float(service_scales[service]))
			_label(P21_SERVICE_AR[service], pos + Vector2(-200, -132), 16, Color("#F2D492"))
			fxc_rects.append(Rect2(pos.x - 34, pos.y - 24, 68, 26))
			p21_service_props += 1
		# Regional prop set: six authored accents, no shared town signature.
		var prop_offsets := [Vector2(-330, -285), Vector2(330, -285), Vector2(-345, 285), Vector2(345, 285), Vector2(-120, -305), Vector2(150, 315)]
		for i in range(def["props"].size()):
			var file := String(def["props"][i])
			var sc := 0.72
			if "tree" in file or "palm" in file or "pine" in file:
				sc = 0.58
			elif "pool" in file:
				sc = 0.85
			elif "post" in file or "brazier" in file:
				sc = 0.95
			_vf2_prop("res://assets/sprites/%s.png" % file, c + prop_offsets[i], sc)
		# Two named-role guards patrol the safe-zone diagonals.
		for i in range(2):
			var gp := _p21_guard_pos(String(tid), i, 0.0)
			var gspr := _vf2_prop("res://assets/sprites/btv_npc_town_%s_guard_%d_idle_v04.png" % [tid, i], gp, VFQ_CHAR_SCALE)
			var glab := _label("حارس %s" % town["name_ar"], gp + Vector2(-200, -145), 16, Color("#FFE9B0"))
			p21_guards.append({"tid": String(tid), "idx": i, "pos": gp, "spr": gspr, "label": glab})
	# Safe-zone spawn rule: hostile scatter centred on towns is pushed just
	# outside the town radius; bosses/dungeon monsters are not in this array
	# at build time and are never relocated by this pass.
	for m in monsters:
		var tid := _p21_town_at(m["spawn"])
		if tid == "":
			continue
		var c: Vector2 = FR_TOWNS[tid]["pos"]
		var dir: Vector2 = (m["spawn"] - c)
		if dir.length() < 1.0:
			dir = Vector2.RIGHT.rotated(float(abs(hash(String(m["type"]))) % 628) / 100.0)
		var outside := c + dir.normalized() * (P21_SAFE_RADIUS + 90.0)
		m["spawn"] = outside
		m["pos"] = outside
		m["state"] = "idle"
		p21_safe_relocated += 1
	# Nothing harvestable sits inside the new building/service footprints.
	for n in nodes:
		for r in fxc_rects:
			if (r as Rect2).grow(6.0).has_point(n["pos"]):
				var dy: float = (r as Rect2).position.y + (r as Rect2).size.y + 34.0 - (n["pos"] as Vector2).y
				n["pos"] = (n["pos"] as Vector2) + Vector2(0, dy)
				(n["poly"] as Sprite2D).position += Vector2(0, dy)
				break


func _p21_tick() -> void:
	_p21_ensure()
	if p21_guards.is_empty():
		return
	var t := Time.get_ticks_msec() / 1000.0
	for g in p21_guards:
		var pos := _p21_guard_pos(String(g["tid"]), int(g["idx"]), t)
		var spr := g["spr"] as Sprite2D
		if spr and is_instance_valid(spr):
			_npc_orient(spr, pos - (g["pos"] as Vector2)) # 4-orientation patrol
			spr.position = pos - Vector2(64, 192) * VFQ_CHAR_SCALE
			spr.z_index = _depth_z(pos.y)
			_vfq_shadow("p21_guard_%s_%d" % [g["tid"], int(g["idx"])], pos, 30.0, spr.z_index - 1)
		if is_instance_valid(g.get("label")):
			(g["label"] as Label).position = pos + Vector2(-200, -145)
		g["pos"] = pos


func _p21_open_guard(tid: String, idx: int) -> String:
	var town: Dictionary = FR_TOWNS[tid]
	var def: Dictionary = P21_TOWNS[tid]
	_vs_open_service("حارس %s" % town["name_ar"], "«البلدة آمنة داخل دائرة الحراسة. الوحوش لا تتقدّم هنا، والبئر والمسبك واللوح والمقام في خدمتك. خدمتنا الخاصة: %s.»" % def["service_ar"], [
		["أين الخدمة الخاصة؟", func() -> void: _update_hud("تحدّث مع أيّ من أهل %s: %s." % [town["name_ar"], def["service_ar"]]); _p21_open_guard(tid, idx)],
	])
	return "p21_guard_" + tid


func _p21_rotating_stock() -> Array:
	var date := Time.get_date_dict_from_system()
	var seed := int(date.get("year", 2026)) * 372 + int(date.get("month", 1)) * 31 + int(date.get("day", 1))
	var pool := [["mat_salt_brine", 45], ["food_ash_date", 25], ["tome_heat", 55], ["mat_sandglass", 70], ["item_potion", 35], ["mat_palm_wood", 40], ["gem_mirage", 260], ["mat_salt", 30]]
	var out: Array = []
	for i in range(3):
		out.append(pool[(seed + i * 3) % pool.size()])
	return out


func _p22_layout(did: String) -> Dictionary:
	var d: Dictionary = FR_DUNGEONS[did]
	var def: Dictionary = P22_DEFS[did]
	var arena: Rect2 = d["arena"]
	var v := int(def["variant"])
	var family := String(def["family"])
	var gap1 : float = [0.30, 0.62, 0.45][v] # fraction of height, first partition gap
	var gap2 : float = [0.68, 0.34, 0.55][v]
	var gap_h := 190.0
	var walls: Array = []
	# Perimeter (west wall split around the gate).
	var gate_y := arena.position.y + arena.size.y * 0.5
	walls.append(Rect2(arena.position.x, arena.position.y, arena.size.x, 36))
	walls.append(Rect2(arena.position.x, arena.position.y + arena.size.y - 36, arena.size.x, 36))
	walls.append(Rect2(arena.position.x + arena.size.x - 36, arena.position.y, 36, arena.size.y))
	walls.append(Rect2(arena.position.x, arena.position.y, 36, gate_y - 95 - arena.position.y))
	walls.append(Rect2(arena.position.x, gate_y + 95, 36, arena.position.y + arena.size.y - gate_y - 95))
	# Two room partitions with offset gaps = a real path west -> east.
	for i in range(2):
		var px := arena.position.x + arena.size.x * (0.38 if i == 0 else 0.68)
		var gy : float = arena.position.y + arena.size.y * (gap1 if i == 0 else gap2)
		var thick := 44.0 if family == "cave" else 34.0
		walls.append(Rect2(px, arena.position.y + 36, thick, gy - gap_h * 0.5 - arena.position.y - 36))
		walls.append(Rect2(px, gy + gap_h * 0.5, thick, arena.position.y + arena.size.y - 36 - gy - gap_h * 0.5))
	# Family stubs / cover blocks, variant-shifted so no layout repeats.
	var stub_y: float = arena.position.y + arena.size.y * [0.22, 0.74, 0.5][v]
	walls.append(Rect2(arena.position.x + 180 + v * 60, stub_y, 150, 34))
	walls.append(Rect2(arena.position.x + arena.size.x - 330 - v * 40, arena.position.y + arena.size.y - stub_y + arena.position.y - 120, 150, 34))
	if family != "cave":
		walls.append(Rect2(arena.position.x + arena.size.x * 0.53, arena.position.y + arena.size.y * [0.18, 0.7, 0.42][v], 54, 54))
	var traps: Array = []
	for i in range(3):
		var tx: float = arena.position.x + arena.size.x * [0.24, 0.53, 0.82][i]
		var ty: float = arena.position.y + arena.size.y * [[0.5, 0.34, 0.62], [0.38, 0.66, 0.4], [0.64, 0.46, 0.3]][v][i]
		traps.append({"rect": Rect2(tx - 55, ty - 40, 110, 80), "name_ar": String(def["trap_ar"]), "phase": float(i) * 1.1, "state": "idle", "hit_done": false, "poly": null})
	var mons: Array = d["monsters"]
	return {
		"family": family, "variant": v,
		"signature": "%s-%s-%d-%.2f-%.2f" % [did, family, v, gap1, gap2],
		"walls": walls, "traps": traps,
		"waves": [[mons[0], mons[1]], [mons[2], mons[3]], [mons[4], mons[5]]],
		"miniboss": {"id": "miniboss_" + did, "type": String(def["miniboss_type"]), "name_ar": String(def["miniboss_name"])},
		"gate_pos": Vector2(arena.position.x + 90, gate_y),
		"spawn_pos": Vector2(arena.position.x + 150, gate_y),
		"chest_pos": Vector2(arena.position.x + arena.size.x - 150, arena.position.y + arena.size.y * [0.5, 0.3, 0.68][v]),
		"miniboss_pos": Vector2(arena.position.x + arena.size.x - 300, arena.position.y + arena.size.y * 0.5),
	}


func _p22_rect_poly(parent: Node, rect: Rect2, color: Color, z: int) -> Polygon2D:
	var p := Polygon2D.new()
	p.polygon = PackedVector2Array([rect.position, rect.position + Vector2(rect.size.x, 0), rect.position + rect.size, rect.position + Vector2(0, rect.size.y)])
	p.color = color
	p.z_index = z
	parent.add_child(p)
	return p


func _p22_build_interior(did: String, lay: Dictionary) -> void:
	_p22_free_interior()
	var arena: Rect2 = FR_DUNGEONS[did]["arena"]
	fr_dungeon_interior = Node2D.new()
	fr_dungeon_interior.name = "DungeonInterior_" + did
	add_child(fr_dungeon_interior)
	var family := String(lay["family"])
	var floor_c: Color = {"cave": Color(0.10, 0.09, 0.12, 0.96), "ruin": Color(0.12, 0.11, 0.10, 0.96), "foundry": Color(0.14, 0.09, 0.07, 0.96)}[family]
	_p22_rect_poly(fr_dungeon_interior, arena, floor_c, -40)
	# Painted interior floor tiles (family identity), darkened under the walls.
	var floor_tile: String = {"cave": "btv_tile_ember_rock_v01", "ruin": "btv_tile_ruined_stone_v01", "foundry": "btv_tile_forge_floor_v01"}[family]
	for tx in range(int(arena.position.x), int(arena.position.x + arena.size.x), 64):
		for ty in range(int(arena.position.y), int(arena.position.y + arena.size.y), 64):
			var ft := _sprite("res://assets/sprites/%s.png" % floor_tile, Vector2(tx, ty), 2.0, -38)
			ft.modulate = Color(0.62, 0.60, 0.66)
			if ft.get_parent() != fr_dungeon_interior:
				ft.reparent(fr_dungeon_interior)
	# Worn path west gate -> chest.
	var path_y := (lay["gate_pos"] as Vector2).y
	_p22_rect_poly(fr_dungeon_interior, Rect2(arena.position.x + 40, path_y - 55, arena.size.x - 80, 110), Color(1, 1, 1, 0.05), -39)
	var wall_c: Color = {"cave": Color("#3A3444"), "ruin": Color("#4A4238"), "foundry": Color("#4A3226")}[family]
	var trim_c: Color = {"cave": Color("#6A5A8C"), "ruin": Color("#C47F42"), "foundry": Color("#E86A2C")}[family]
	for w in lay["walls"]:
		var wr: Rect2 = w
		_p22_rect_poly(fr_dungeon_interior, wr, wall_c, _depth_z(wr.position.y + wr.size.y))
		_p22_rect_poly(fr_dungeon_interior, Rect2(wr.position, Vector2(wr.size.x, 7)), trim_c, _depth_z(wr.position.y + wr.size.y) + 1)
	# Family props: rocks / pillars / forge vents along the rooms.
	var prop: String = {"cave": "btv_prop_veg_rock_v05", "ruin": "btv_prop_archive_pillar_v01", "foundry": "btv_prop_forge_vent_v01"}[family]
	for i in range(10):
		var pp := arena.position + Vector2(140.0 + float(i) * 112.0, 96.0 if i % 2 == 0 else arena.size.y - 80.0)
		var spr := _sprite("res://assets/sprites/%s.png" % prop, pp - Vector2(48, 96), 0.75 if family == "cave" else 2.0)
		spr.z_index = _depth_z(pp.y)
		fr_dungeon_interior.add_child(spr) if spr.get_parent() == null else spr.reparent(fr_dungeon_interior)
	for t in lay["traps"]:
		t["poly"] = _p22_rect_poly(fr_dungeon_interior, t["rect"], Color(0.85, 0.25, 0.15, 0.16), -30)
		var tl := _label(String(t["name_ar"]), (t["rect"] as Rect2).position + Vector2(-145, -34), 16, Color("#E8A33D"), fr_dungeon_interior)
		tl.z_index = 3900
	for bp in [(lay["gate_pos"] as Vector2) + Vector2(30, -120), (lay["gate_pos"] as Vector2) + Vector2(30, 120), (lay["chest_pos"] as Vector2) + Vector2(-90, -70), (lay["chest_pos"] as Vector2) + Vector2(90, -70)]:
		var br := _sprite("res://assets/sprites/btv_prop_brazier_v05.png", bp - Vector2(32, 64), 0.6)
		br.z_index = _depth_z(bp.y)
		if br.get_parent() != fr_dungeon_interior:
			br.reparent(fr_dungeon_interior)
	fr_dungeon_gate_spr = _sprite("res://assets/sprites/btv_prop_bridge_gate_v01.png", (lay["gate_pos"] as Vector2) - Vector2(64, 110), 2.2)
	fr_dungeon_gate_spr.z_index = _depth_z((lay["gate_pos"] as Vector2).y)
	if fr_dungeon_gate_spr.get_parent() != fr_dungeon_interior:
		fr_dungeon_gate_spr.reparent(fr_dungeon_interior)
	var gl := _label("البوابة مقفلة", (lay["gate_pos"] as Vector2) + Vector2(-200, -165), 20, Color("#E86A2C"), fr_dungeon_interior)
	gl.name = "DungeonGateLabel"
	fr_dungeon_chest_spr = _sprite("res://assets/sprites/btv_prop_bank_chest_v01.png", (lay["chest_pos"] as Vector2) - Vector2(48, 72), 2.4)
	fr_dungeon_chest_spr.z_index = _depth_z((lay["chest_pos"] as Vector2).y)
	fr_dungeon_chest_spr.modulate = Color(0.55, 0.55, 0.6)
	if fr_dungeon_chest_spr.get_parent() != fr_dungeon_interior:
		fr_dungeon_chest_spr.reparent(fr_dungeon_interior)
	_label("صندوق الكنز", (lay["chest_pos"] as Vector2) + Vector2(-200, -120), 20, Color("#F2B544"), fr_dungeon_interior)


func _p22_spawn_wave(did: String, lay: Dictionary) -> void:
	var arena: Rect2 = FR_DUNGEONS[did]["arena"]
	var wave: Array = lay["waves"][fr_dungeon_wave - 1]
	for i in range(wave.size()):
		var p := arena.position + Vector2(arena.size.x * (0.30 + 0.22 * float(fr_dungeon_wave - 1)), arena.size.y * (0.32 + 0.36 * float(i)))
		_add_monster(String(wave[i]), p)
		var m: Dictionary = monsters[monsters.size() - 1]
		m["fr_dungeon"] = did
		m["dungeon_wave"] = fr_dungeon_wave
		fr_dungeon_monsters.append(m)
	_popup("%s — الموجة %d من %d" % [FR_DUNGEONS[did]["name_ar"], fr_dungeon_wave, (lay["waves"] as Array).size()])


func _p22_spawn_miniboss(did: String, lay: Dictionary) -> void:
	var mb: Dictionary = lay["miniboss"]
	_add_monster(String(mb["type"]), lay["miniboss_pos"])
	var m: Dictionary = monsters[monsters.size() - 1]
	m["fr_dungeon"] = did
	m["miniboss"] = true
	m["elite"] = true
	m["miniboss_id"] = String(mb["id"])
	m["name_ar"] = String(mb["name_ar"])
	m["hp"] = int(m["hp"]) * 3
	m["max_hp"] = m["hp"]
	m["shield"] = int(m["shield"]) + 60
	(m["poly"] as Sprite2D).scale *= 1.35
	(m["poly"] as Sprite2D).modulate = Color(1.25, 1.05, 0.8)
	fr_dungeon_miniboss = m
	fr_dungeon_monsters.append(m)
	_popup("الزعيم الصغير: %s! اقتله لتفتح البوابة والصندوق." % String(mb["name_ar"]))
	play_sfx("boss_roar") # A05: procedural stream registered in core_util (was missing-file fallback)


func _p22_enter(did: String) -> void:
	_p22_cleanup()
	var lay := _p22_layout(did)
	fr_dungeon_active = did
	fr_dungeon_wave = 1
	fr_dungeon_walls = lay["walls"]
	fr_dungeon_traps = lay["traps"]
	_p22_build_interior(did, lay)
	progression.player_pos = lay["spawn_pos"]
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos
	_p22_spawn_wave(did, lay)
	_fr_refresh_spatial(); _fr_refresh_active(true)
	_show_region(String(FR_DUNGEONS[did]["name_ar"]))
	_update_hud("البوابة مقفلة خلفك. اهزم الموجات ثم الزعيم الصغير، أو اهرب طارئًا من البوابة.")
	autosave()


func _p22_exit() -> void:
	if fr_dungeon_active == "":
		return
	var d: Dictionary = FR_DUNGEONS[fr_dungeon_active]
	_p22_cleanup()
	progression.player_pos = d["pos"] + Vector2(0, 130)
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos
	_update_hud("خرجتَ من %s." % d["name_ar"])
	autosave()


func _p22_chest() -> String:
	if fr_dungeon_chest_claimed:
		_update_hud("الصندوق فارغ الآن.")
		return "fr_dungeon_chest_open"
	if not fr_dungeon_exit_unlocked:
		_update_hud("الصندوق مختوم حتى يسقط الزعيم الصغير.")
		return "fr_dungeon_chest_locked"
	var did: String = fr_dungeon_active
	var clears := int(progression.mx2_dungeon_clears.get(did, 0))
	progression.mx2_dungeon_clears[did] = clears + 1
	var scale_f := 1.0 if clears == 0 else 0.85
	var parts: Array = []
	for item in FR_DUNGEONS[did]["reward"]:
		var n := maxi(1, int(round(float(FR_DUNGEONS[did]["reward"][item]) * scale_f)))
		progression.add_item(item, n)
		parts.append("%s ×%d" % [_item_name(item), n])
	fr_dungeon_chest_claimed = true
	var _dungeon_key: String = {"mirror_cave": "nassaj", "salt_mine": "salt", "diver_grotto": "reed", "foundry_heart": "anvil", "contract_cellar": "canyon", "seat_vault": "balcony", "tide_archive": "drowned", "root_cave": "waste_deep"}.get(did, "")
	if _dungeon_key != "" and not (_dungeon_key in progression.lair_opened) and progression.count(String(BOSS_LAIR[_dungeon_key]["key"])) == 0:
		progression.add_item(String(BOSS_LAIR[_dungeon_key]["key"]), 1)
		parts.append(_item_name(String(BOSS_LAIR[_dungeon_key]["key"])))
	if fr_dungeon_chest_spr and is_instance_valid(fr_dungeon_chest_spr):
		fr_dungeon_chest_spr.modulate = Color(1.3, 1.15, 0.7)
	_popup("فتحتَ صندوق %s!" % FR_DUNGEONS[did]["name_ar"])
	_update_hud("غنيمة الصندوق: " + "، ".join(parts))
	play_sfx("shard_pickup")
	autosave()
	return "fr_dungeon_chest"


func _p22_resolve_walls() -> void:
	if fr_dungeon_active == "":
		return
	progression.player_pos = _p22_push_out(progression.player_pos, 16.0)


func _p22_push_out(pos: Vector2, radius: float) -> Vector2:
	for w in fr_dungeon_walls:
		var wr: Rect2 = w
		var grown := wr.grow(radius)
		if grown.has_point(pos):
			var left := pos.x - grown.position.x
			var right := grown.position.x + grown.size.x - pos.x
			var top := pos.y - grown.position.y
			var bottom := grown.position.y + grown.size.y - pos.y
			var m := minf(minf(left, right), minf(top, bottom))
			if m == left: pos.x = grown.position.x - 0.5
			elif m == right: pos.x = grown.position.x + grown.size.x + 0.5
			elif m == top: pos.y = grown.position.y - 0.5
			else: pos.y = grown.position.y + grown.size.y + 0.5
	return pos


func _p22_clamp_player() -> void:
	if fr_dungeon_active == "":
		return
	var arena: Rect2 = FR_DUNGEONS[fr_dungeon_active]["arena"]
	progression.player_pos = progression.player_pos.clamp(arena.position + Vector2(30, 50), arena.position + arena.size - Vector2(30, 30))
	_p22_resolve_walls()


func _p22_tick(delta: float) -> void:
	if fr_dungeon_active == "":
		return
	var did: String = fr_dungeon_active
	var lay := _p22_layout(did)
	_p22_clamp_player()
	# Traps: idle -> telegraph -> strike -> idle. Dodge i-frames respected
	# through damage_hero; standing in the zone during strike hurts once.
	for t in fr_dungeon_traps:
		t["phase"] = float(t["phase"]) + delta
		var cyc := fmod(float(t["phase"]), 3.2)
		var state := "idle" if cyc < 1.6 else ("warn" if cyc < 2.4 else "strike")
		if state != String(t["state"]):
			t["state"] = state
			if state == "strike":
				t["hit_done"] = false
		var poly = t.get("poly")
		if poly and is_instance_valid(poly):
			(poly as Polygon2D).color = Color(0.85, 0.25, 0.15, 0.16) if state == "idle" else (Color(1.0, 0.65, 0.15, 0.42) if state == "warn" else Color(1.0, 0.2, 0.1, 0.62))
		if state == "strike" and not bool(t["hit_done"]) and (t["rect"] as Rect2).has_point(progression.player_pos):
			t["hit_done"] = true
			_update_hud("أصابك فخّ %s!" % String(t["name_ar"]))
			damage_hero(14, 60)
			if fr_dungeon_active == "":
				return # died: _die cleaned the run up
	# Dungeon monsters never respawn and never leave the interior.
	var arena: Rect2 = FR_DUNGEONS[did]["arena"]
	var alive := 0
	for m in fr_dungeon_monsters:
		if m["alive"]:
			alive += 1
			m["pos"] = (m["pos"] as Vector2).clamp(arena.position + Vector2(50, 60), arena.position + arena.size - Vector2(50, 40))
			m["pos"] = _p22_push_out(m["pos"], 20.0)
		else:
			m["respawn"] = 99999.0
	if alive > 0:
		return
	if fr_dungeon_wave < (lay["waves"] as Array).size():
		fr_dungeon_wave += 1
		_p22_spawn_wave(did, lay)
	elif fr_dungeon_miniboss.is_empty():
		_p22_spawn_miniboss(did, lay)
	elif not fr_dungeon_exit_unlocked:
		fr_dungeon_exit_unlocked = true
		if fr_dungeon_chest_spr and is_instance_valid(fr_dungeon_chest_spr):
			fr_dungeon_chest_spr.modulate = Color(1.2, 1.1, 0.75)
		if fr_dungeon_interior and is_instance_valid(fr_dungeon_interior):
			var gl = fr_dungeon_interior.get_node_or_null("DungeonGateLabel") as Label
			if gl:
				gl.text = "البوابة مفتوحة"
				gl.add_theme_color_override("font_color", Color("#7FB069"))
		_popup("سقط الزعيم الصغير! البوابة والصندوق مفتوحان.")
		play_sfx("shard_pickup")
		autosave()
