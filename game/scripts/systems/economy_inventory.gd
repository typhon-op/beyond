extends "res://scripts/systems/lair_system.gd"

## Beyond the Veil — inventory, board, tools, events, save core.
## P3-5 module split: part of one inheritance chain (state_data -> ... -> save_title_flow -> main.gd).
## Shared state lives in state_data.gd; callees are always in this or an earlier file.




func _journal_text(key: String) -> String:
	var ui: Dictionary = narrative_json.get("journal_ui", {})
	return _locf(ui, key)


func _fragment_entries() -> Array:
	var entries: Array = []
	for entry in narrative_json.get("memory_fragments", []):
		if entry is Dictionary:
			entries.append(entry)
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("order", 0)) < int(b.get("order", 0)))
	return entries


func _journal_entries() -> Array:
	var remembered: Array = []
	for entry in _fragment_entries():
		if String(entry.get("id", "")) in narrative.memory_fragments:
			remembered.append(entry)
	return remembered


func _narrative_trigger(trigger: String) -> bool:
	for entry in _fragment_entries():
		var trig = entry.get("trigger", {})
		var trig_type := String(trig.get("value", trig.get("type", ""))) if trig is Dictionary else String(trig)
		if trig_type != trigger:
			continue
		var fid := String(entry.get("id", ""))
		if fid == "" or fid in narrative.memory_fragments:
			return false
		narrative.memory_fragments.append(fid)
		narrative.lore_flags[fid + "_seen"] = true
		if memory_card and memory_label:
			memory_label.text = _locf(entry, "title_ar") + "\n\n" + _locf(entry, "text_ar") + "\n\n" + _journal_text("close_hint_ar")
			memory_card.visible = true
			memory_label.visible = true
			memory_timer = 7.0
		return true
	return false


func _gain_xp(skill: String, amount: int) -> void:
	if skill in ["smithing", "cooking"]:
		var _fam := progression.tool_family_for_skill(skill)
		var _mult := 1.0 + 0.15 * float(maxi(0, progression.best_tool_tier(_fam) - 1))
		if _p25_perk(skill, "c"):
			_mult += 0.10
		amount = int(round(float(amount) * _mult))
	if skill in ["melee", "magic"]:
		var xp_mult := 1.0 + _pet_bonus("xp") + (0.10 if progression.equipped_helm == "crown_void" else 0.0) + progression.set_xp_bonus()
		amount = int(round(float(amount) * xp_mult))
	var gained := progression.add_xp(skill, amount)
	var stat_gained := progression.sync_stat_points()
	if stat_gained > 0:
		_popup("نقاط خصائص جديدة: +%d — افتح شاشة البطل" % stat_gained)
	_popup("+%d خبرة %s" % [amount, SKILL_AR[skill]])
	if gained > 0:
		_popup("ارتفع مستوى %s إلى %d!" % [SKILL_AR[skill], progression.skill_level(skill)]); play_sfx("level_up")
		if skill == "melee":
			progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + 5 * gained)
	_update_hud()


func _strike_monster(m: Dictionary, mult: float, guaranteed: bool) -> bool:
	m["last_hit_magic"] = false
	var w := weapon()
	var t: Dictionary = MONSTER_TYPES[m["type"]]
	var weak := _p23_weakness(m, String(w["type"]))
	var acc := progression.accuracy() + int(w["acc"]) + int(weak["acc_bonus"])
	if not guaranteed and not force_hit and rng.randi_range(1, 100) > hit_chance(acc, int(t["eva"])):
		_floater("أخطأت", m["pos"])
		return false
	var crit_chance := 5 + (10 if String(w["type"]) == "piercing" else 0) + int(round(_pet_bonus("crit") * 100.0)) + progression.enchant_bonus("crit")
	var crit := rng.randi_range(1, 100) <= crit_chance
	var raw := float(hero_damage()) * mult * rng.randf_range(0.9, 1.1)
	if crit:
		raw *= 1.6
	raw *= float(weak["raw_mult"]) # P2-3 weakness data
	if String(w.get("element", "")) == "ember" or progression.equipped_weapon in ["wpn_ashgrip_greatsword", "wpn_anvil_hammer"]:
		raw *= 1.0 + _pet_bonus("ember_dmg") # cinder imp
	var _def := int(weak["def"]) if int(weak["def"]) >= 0 else int(t["def"])
	var dmg := mitigate(raw, _def)
	play_sfx("hit", true)
	if int(m["shield"]) > 0 and not guaranteed:
		_sig_on_hit(m, dmg) # D1 shield-strip signatures (diver/builder/crossing)
		if String(w["type"]) == "blunt" and cf_combo_step >= 3: # K06 blunt finisher breaks shields (chip 35%); normal hits absorbed
			m["shield"] = maxi(0, int(m["shield"]) - maxi(1, int(round(float(dmg) * 0.35))))
			if int(m["shield"]) <= 0:
				_floater("كُسر الدرع!", m["pos"], Color("#F2B544")); _k08_feedback("break")
		if _pet_bonus("shield_break") > 0.0:
			m["shield"] = maxi(0, int(m["shield"]) - maxi(1, int(round(float(dmg) * _pet_bonus("shield_break") * 10.0))))
		_floater("%d (درع)" % dmg, m["pos"], Color("#8A8D93"))
		if not shield_hint_shown: # playtest: shield is a knowledge gate; teach it
			shield_hint_shown = true
			_floater("درع عنصري!", m["pos"] + Vector2(0, -40), Color("#6FC7E8"))
			_update_hud("درع عنصري يمتصّ الضربات. املأ العداد ثم اضرب «ضربة الحديد» لتحطيمه.")
		return true # landed (meter gain) but shield absorbs
	_apply_damage(m, dmg, crit)
	if m["alive"]: _sig_on_hit(m, dmg)
	_apply_buildup(m, String(w["type"]), float(w["buildup"]))
	return true


# ---------- S05 class skill (follows weapon; highest unlocked; per-skill cd) ----------
func try_class_skill() -> bool:
	if hero_dead or paused or class_skill_cd > 0.0:
		return false
	var cls := hero_class()
	var lvl := progression.skill_level("magic" if cls == "mage" else "melee")
	var skills: Array = progression.class_skills(cls, lvl)
	if skills.is_empty():
		_popup("مهارة الفئة عند المستوى ٥")
		return false
	var skill := String(skills[skills.size() - 1])
	class_skill_cd = progression.class_skill_cooldown(skill) # per-skill; pet synergy -1s inside
	var dmg := maxi(1, int(round(float(hero_damage()) * 1.5)))
	# Alive monsters nearest-first, for single/few-target skills.
	var near: Array = monsters.filter(func(m): return m["alive"])
	near.sort_custom(func(a, b): return progression.player_pos.distance_squared_to(a["pos"]) < progression.player_pos.distance_squared_to(b["pos"]))
	match skill:
		"whirlwind", "burst", "frost_ring":
			for m in monsters:
				if m["alive"] and progression.player_pos.distance_to(m["pos"]) <= 150.0:
					_apply_damage(m, dmg)
		"crescent_cut", "anvil_slam":
			# AoE cut/slam feeding the weapon-family buildup (bleed/stun).
			var btype := "slashing" if skill == "crescent_cut" else "blunt"
			for m in monsters:
				if m["alive"] and progression.player_pos.distance_to(m["pos"]) <= 140.0:
					_apply_damage(m, dmg)
					_apply_buildup(m, btype, 60.0)
		"veil_dance":
			for m in monsters:
				if m["alive"] and progression.player_pos.distance_to(m["pos"]) <= 180.0:
					_apply_damage(m, int(round(float(dmg) * 1.33)))
					_apply_buildup(m, "slashing", 60.0)
		"shield_break", "sealed_verdict":
			for m in monsters:
				if m["alive"] and progression.player_pos.distance_to(m["pos"]) <= 150.0:
					m["shield"] = 0
					_apply_damage(m, dmg)
		"leap", "blink", "back_step":
			var dir := hero_facing if skill != "back_step" else -hero_facing
			progression.player_pos += dir * 180.0
		"riposte_step", "foundry_leap":
			# Dash, then strike around the landing point.
			progression.player_pos += hero_facing * (180.0 if skill == "riposte_step" else 160.0)
			for m in monsters:
				if m["alive"] and progression.player_pos.distance_to(m["pos"]) <= (120.0 if skill == "riposte_step" else 150.0):
					_apply_damage(m, dmg)
					if skill == "foundry_leap":
						_apply_buildup(m, "blunt", 60.0)
		"triple_shot":
			# Three arrows, three distinct targets when they exist (was: one).
			var hits := 0
			for m in near:
				if hits >= 3:
					break
				if progression.player_pos.distance_to(m["pos"]) <= 340.0:
					_apply_damage(m, dmg)
					hits += 1
		"seal_mark":
			if not near.is_empty() and progression.player_pos.distance_to(near[0]["pos"]) <= 340.0:
				_apply_damage(near[0], dmg)
				_apply_buildup(near[0], "piercing", 100.0) # mark: poison stack
		"trap", "ink_snare":
			var reach := 200.0 if skill == "trap" else 220.0
			if not near.is_empty() and progression.player_pos.distance_to(near[0]["pos"]) <= reach:
				near[0]["stun"] = maxf(float(near[0].get("stun", 0.0)), 2.0)
				_apply_damage(near[0], dmg)
		"warden_guard":
			# Tank stance: mend 10% of max HP (longest cooldown, 14s).
			var heal := maxi(1, int(round(float(progression.max_hp()) * 0.10)))
			progression.hero_hp = mini(progression.max_hp(), progression.hero_hp + heal)
			_floater("+%d" % heal, progression.player_pos, Color("#7FB069"))
			_update_hud()
	play_sfx("heavy")
	_popup(String(progression.CLASS_DEFS[cls]["name_ar"]) + ": " + progression.class_skill_name_ar(cls, skill) + "!")
	return true

# ---------- S06 balance print (before/after targets, data only) ----------
func _s06_balance_lines() -> Array:
	var lines: Array = []
	lines.append("S06 normal enemy hits: crawler hp45 / starter dmg14 = 3.2 hits, dancer hp60 = 4.3 (target 3-6); before hp30/48 = 2.1/3.4")
	lines.append("S06 hero survives: fresh hp100 / mitigated blower dmg13 vs def5 = %d = %.1f hits (target 6-10)" % [mitigate(13.0, 5), 100.0 / float(mitigate(13.0, 5))])
	lines.append("S06 boss: Bridge Keeper hp1050, bot 50.7s, new-player target 120-240s (V04)")
	for lvl in [1, 15, 30, 45, 60]:
		lines.append("S06 lvl %d kill1000hp melee=%.1fs mage=%.1fs archer=%.1fs duelist=%.1fs seal_scribe=%.1fs anvil_warden=%.1fs" % [lvl, progression.class_kill_time("melee", lvl, 1000.0), progression.class_kill_time("mage", lvl, 1000.0), progression.class_kill_time("archer", lvl, 1000.0), progression.class_kill_time("duelist", lvl, 1000.0), progression.class_kill_time("seal_scribe", lvl, 1000.0), progression.class_kill_time("anvil_warden", lvl, 1000.0)])
	lines.append("S06 level: worst kills/level <=15 (balance_sim), upgrades beatable at +5, potions shrine-refilled")
	return lines



func _apply_damage(m: Dictionary, dmg: int, crit := false) -> void:
	_idea_on_hit(crit, int(m["hp"]) - dmg <= 0) # combo + hit-stop + pitch ladder
	m["hp"] = int(m["hp"]) - dmg
	m["flash"] = 0.12
	_floater(("%d!" % dmg) if crit else str(dmg), m["pos"], Color("#F2B544") if crit else Color("#D8D2C4"))
	if int(m["hp"]) <= 0 and m["alive"]:
		_kill_monster(m)
	_sync_monster(m)


func _apply_buildup(m: Dictionary, type: String, amount: float) -> void:
	if not m["alive"]:
		return
	m["buildup_idle"] = 0.0
	var b: Dictionary = m["buildup"]
	b[type] = float(b[type]) + amount
	if float(b[type]) < 100.0:
		return
	b[type] = float(b[type]) - 100.0 # preserve overflow buildup
	match type:
		"blunt":
			if float(m["stun_immune"]) <= 0.0:
				m["stun"] = 1.2
				m["stun_immune"] = 5.2
				m["state"] = "idle"
				_floater("صعقة!", m["pos"], Color("#B9C4CC"))
		"slashing":
			var burst := mini(30, int(round(0.08 * float(MONSTER_TYPES[m["type"]]["hp"]))))
			_floater("نزيف %d" % burst, m["pos"], Color("#C0392B"))
			_apply_damage(m, burst)
		"piercing":
			m["poison_stacks"] = mini(5, int(m["poison_stacks"]) + 1)
			m["poison_timer"] = 6.0
			_floater("سمّ ×%d" % int(m["poison_stacks"]), m["pos"], Color("#5E9E4E"))


func _kill_monster(m: Dictionary) -> void:
	_idea_on_kill() # Ashen Luck pity timer
	var td_before: Dictionary = progression.inventory.duplicate()
	play_sfx("monster_death")
	play_sfx("pickup")
	m["alive"] = false
	_lair_maybe_key_drop(m)
	if bool(m.get("miniboss", false)):
		var _starters := ["pet_ash_pup", "pet_shadow_owl", "pet_copper_crab", "pet_sahd_falcon", "pet_frost_pup"]
		var _sp := String(_starters[abs(hash(String(m.get("miniboss_id", "")))) % _starters.size()])
		if not (_sp in progression.pets_owned) and rng.randf() < 0.15:
			progression.pets_owned.append(_sp)
			_popup("رفيق من الزعيم الصغير: %s!" % String(P2_PETS[_sp]["name_ar"]))
	m["respawn"] = float(MONSTER_TYPES[m["type"]]["respawn"])
	_gain_meter(6.0)
	var seals := 0
	match String(m["type"]):
		"crawler":
			seals = rng.randi_range(1, 3)
			if rng.randf() < 0.70: progression.add_item("mat_warm_ash", 1)
		"dancer":
			seals = rng.randi_range(3, 6)
			if rng.randf() < 0.50: progression.add_item("mat_smoke_thread", 1)
			if rng.randf() < 0.40: progression.add_item("mat_warm_ash", 1)
		"ayn_alzill":
			seals = rng.randi_range(6, 12)
			if rng.randf() < 0.5: progression.add_item("mat_shadow_silk", 1)
			if rng.randf() < 0.4: progression.add_item("mat_glowcap", 1)
		"nasij_saghir":
			seals = rng.randi_range(8, 15)
			if rng.randf() < 0.7: progression.add_item("mat_shadow_silk", 1)
		"difdaa_alatma":
			seals = rng.randi_range(8, 16)
			if rng.randf() < 0.6: progression.add_item("mat_poison_herb", 1)
		"haris_alsitar":
			seals = rng.randi_range(25, 45)
			progression.add_item("mat_shadow_silk", 2)
		"ghatis_saghir":
			seals = rng.randi_range(12, 22)
			if rng.randf() < 0.5: progression.add_item("fish_copper", 1)
		"saratan_alnuhas":
			seals = rng.randi_range(15, 28)
			if rng.randf() < 0.7: progression.add_item("mat_salted_copper", 1)
			if rng.randf() < 0.15: progression.add_item("mat_mud_pearl", 1)
		"sayyad_alqasab":
			seals = rng.randi_range(15, 30)
			if rng.randf() < 0.6: progression.add_item("mat_reed", 2)
		"wahsh_altin":
			seals = rng.randi_range(40, 70)
			progression.add_item("mat_mud_pearl", 1)
			progression.add_item("mat_salt", 2)
		"sand_crawler":
			seals = rng.randi_range(18, 30)
			if rng.randf() < 0.7: progression.add_item("mat_sand_hide", 1)
		"shade_thief":
			seals = rng.randi_range(25, 45)
			progression.add_item("mat_shade_cloth", 1)
			if rng.randf() < 0.08 and progression.count("wpn_shadow_dagger") == 0: progression.add_item("wpn_shadow_dagger", 1)
		"heat_blower":
			seals = rng.randi_range(30, 55)
			if rng.randf() < 0.6: progression.add_item("mat_heat_heart", 1)
			if rng.randf() < 0.6: progression.add_item("mat_sandglass", 1)
		"bone_camel":
			seals = rng.randi_range(90, 150)
			progression.add_item("mat_sand_hide", 3)
		"frost_wolf":
			seals = rng.randi_range(35, 60)
			if rng.randf() < 0.7: progression.add_item("mat_frost_fur", 1)
			if rng.randf() < 0.3: progression.add_item("mat_iron_fang", 1)
		"foundry_guard":
			seals = rng.randi_range(55, 90)
			if rng.randf() < 0.6: progression.add_item("mat_foundry_heart", 1)
			progression.add_item("mat_frost_iron", 1)
		"ice_sculptor":
			seals = rng.randi_range(45, 80)
			if rng.randf() < 0.7: progression.add_item("mat_ice_crystal", 1)
			if rng.randf() < 0.2: progression.add_item("mat_cold_chisel", 1)
		"iron_bear":
			seals = rng.randi_range(140, 220)
			progression.add_item("mat_frost_fur", 3)
		"blower":
			seals = rng.randi_range(8, 14)
			if rng.randf() < 0.25: progression.add_item("mat_ember_heart", 1)
			if rng.randf() < 0.60: _gain_ore(1)
	match String(m["type"]):
		"shahid_alhibr":
			seals = rng.randi_range(70, 110)
			if rng.randf() < 0.4: progression.add_item("mat_ink_covenant", 1)
			if rng.randf() < 0.5: progression.add_item("mat_contract_page", 1)
		"kalb_alahd":
			seals = rng.randi_range(80, 130)
			if rng.randf() < 0.35: progression.add_item("mat_sealed_hide", 1)
		"thuban_albarq":
			seals = rng.randi_range(90, 140)
			if rng.randf() < 0.3: progression.add_item("mat_lightning_scale", 1)
			if rng.randf() < 0.08: progression.add_item("mat_storm_ore", 1)
		"haris_alarchive":
			seals = rng.randi_range(180, 260); progression.add_item("item_archive_key", 1)
		"qadi_ghariq":
			seals = rng.randi_range(500, 700)
			if progression.count("wpn_judge_hammer") == 0: progression.add_item("wpn_judge_hammer", 1)
			else: progression.add_item("seal_fals", 600)
		"zill_al_arsh":
			seals = rng.randi_range(140, 210)
			if rng.randf() < 0.6: progression.add_item("mat_void_thread", 1)
		"haris_alfaragh":
			seals = rng.randi_range(220, 320)
			if rng.randf() < 0.25: progression.add_item("mat_void_iron", 1)
		"hamsa_saghira":
			seals = rng.randi_range(130, 200)
			if rng.randf() < 0.5: progression.add_item("mat_whisper_page", 1)
		"jidhr_jai":
			seals = rng.randi_range(240, 360); progression.add_item("mat_root_heart", 1)
		"ramad_mashi":
			seals = rng.randi_range(200, 300); progression.add_item("mat_waste_ash", 2)
		"haris_albawwar":
			seals = rng.randi_range(450, 650); progression.add_item("mat_root_heart", 2)
	_st_monster_tome_drop(m)
	seals += _p2_on_kill(m, seals)
	progression.add_item("seal_fals", seals)
	progression.kills[m["type"]] = int(progression.kills.get(m["type"], 0)) + 1
	_p27_note("mob", String(m["type"])) # P2-7 collection + daily hunt
	_p27_daily_progress("hunt", String(m["type"]))
	_p24_board_progress("hunt", String(m["type"]), 1) # P2-4 regional hunt
	_qst_event("kill", String(m["type"]), 1) # P2-6 quest kill
	_r04_check() # R04
	if bool(m.get("elite", false)):
		_p24_board_progress("elite", String(m["type"]), 1) # P0-6a: spawned elite only
	if String(m["type"]) == "blower" and rng.randf() < 0.10:
		progression.add_item("chain_cold", 1)
		_popup("وجدتَ سلسلة باردة!")
	_gain_xp("magic" if bool(m.get("last_hit_magic", false)) else "melee", int(round(int(MONSTER_TYPES[m["type"]]["xp"]) * _rc_xp_mult(String(m["type"])) * (1.0 + 0.5 * progression.rebirth_cycle))))
	_update_hud("سقط %s. +%d فلوس الختم" % [MONSTER_TYPES[m["type"]]["name_ar"], seals])
	autosave()
	_td_convert_gains(td_before, m["pos"]) # loot falls in world: icon+name+rarity beam
	_sync_monster(m)


# ---------- gathering / crafting / story ----------
func _gain_ore(amount: int) -> void:
	progression.add_item("mat_cold_iron_ore", amount)
	_narrative_trigger("first_ore")


func nearest_node() -> Dictionary:
	var best: Dictionary = {}
	var best_d := INTERACT_RANGE
	for n in nodes:
		if n["depleted"]:
			continue
		var d: float = progression.player_pos.distance_to(n["pos"])
		if d < best_d:
			best_d = d
			best = n
	return best


func _p25_perk(skill: String, choice: String) -> bool:
	for k in progression.perks:
		if String(k).begins_with(skill + ":") and String(progression.perks[k]) == choice:
			return true
	return false


func _p25_gather_time(n: Dictionary) -> float:
	var t: Dictionary = NODE_TYPES[n["type"]]
	var family := progression.tool_family_for_skill(String(t["skill"]))
	var speed := progression.tool_speed_mult(family)
	if _p25_perk(String(t["skill"]), "b") or _p25_perk(String(t["skill"]), "c"):
		speed *= 1.15 # speed / balanced perk
	return float(t["strike_time"]) / speed


func craft_sword() -> bool:
	if progression.count("mat_cold_iron_ore") < int(RECIPE["mat_cold_iron_ore"]) or progression.count("mat_ash_wood") < int(RECIPE["mat_ash_wood"]):
		play_sfx("ui_click")
		_update_hud("تحتاج ٣ خام حديد بارد و١ خشب رماد عند السندان.")
		return false
	progression.add_item("mat_cold_iron_ore", -int(RECIPE["mat_cold_iron_ore"]))
	progression.add_item("mat_ash_wood", -int(RECIPE["mat_ash_wood"]))
	progression.add_item(String(RECIPE["output"]), 1)
	progression.equipped_weapon = String(RECIPE["output"])
	play_sfx("craft")
	_gain_xp("smithing", int(RECIPE["xp"]))
	_update_hud("صنعتَ سيف الحديد البارد!")
	_narrative_trigger("first_craft")
	_qst_event("craft", "wpn_cold_sword", 1) # P2-6 quest craft
	_p27_daily_progress("craft", "") # P2-7 daily
	_p05_show_heavy_tutorial() # P0-5: teach heavy before the first shield mob
	autosave()
	return true


# ---------- save / load (atomic-ish + backup, versioned, separated) ----------
func _vrisk_write_atomic(path: String, text: String) -> bool:
	var tmp_path := path + ".tmp"
	var old_path := path + ".old"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.flush()
	var write_err := f.get_error()
	var written := f.get_length()
	f.close()
	# R06 low storage: a partial tmp must never be renamed over a valid save.
	if write_err != OK or written != text.to_utf8_buffer().size():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
		return false
	var tmp_abs := ProjectSettings.globalize_path(tmp_path)
	var path_abs := ProjectSettings.globalize_path(path)
	var old_abs := ProjectSettings.globalize_path(old_path)
	if FileAccess.file_exists(old_path):
		DirAccess.remove_absolute(old_abs)
	var had_old := FileAccess.file_exists(path)
	if had_old and DirAccess.rename_absolute(path_abs, old_abs) != OK:
		DirAccess.remove_absolute(tmp_abs)
		return false
	if DirAccess.rename_absolute(tmp_abs, path_abs) != OK:
		if had_old:
			DirAccess.rename_absolute(old_abs, path_abs) # rollback
		return false
	if had_old:
		DirAccess.remove_absolute(old_abs)
	return true


func _vrisk_copy_atomic(src: String, dst: String) -> bool:
	if not FileAccess.file_exists(src):
		return false
	var f := FileAccess.open(src, FileAccess.READ)
	if f == null:
		return false
	return _vrisk_write_atomic(dst, f.get_as_text())


func _vrisk_save_version(path: String) -> int:
	if not FileAccess.file_exists(path):
		return -1
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return -1
	var vrisk_json := JSON.new()
	if vrisk_json.parse(f.get_as_text()) != OK:
		return -1
	var parsed = vrisk_json.data
	if not (parsed is Dictionary) or not (parsed.get("progression") is Dictionary) or not (parsed.get("narrative") is Dictionary):
		return -1
	var v = parsed.get("version", -1)
	if v is int:
		return int(v)
	if v is float and is_equal_approx(float(v), roundf(float(v))):
		return int(v)
	return -1


func _vrisk_future_save_path() -> String:
	for path in [SAVE_PATH, SAVE_BACKUP_PATH, SAVE_BACKUP_PATH + "2"]:
		if _vrisk_save_version(path) > SAVE_VERSION:
			return path
	return ""


func _vrisk_preserve_future(path: String) -> bool:
	var version := _vrisk_save_version(path)
	if version <= SAVE_VERSION:
		return true
	var archive := "user://save_future_v%d.json" % version
	if FileAccess.file_exists(archive) and _vrisk_save_version(archive) == version:
		return true
	return _vrisk_copy_atomic(path, archive)


func _vrisk_has_any_save() -> bool:
	return not _read_save(SAVE_PATH).is_empty() or not _read_save(SAVE_PATH + ".old").is_empty() \
		or not _read_save(SAVE_BACKUP_PATH).is_empty() \
		or not _read_save(SAVE_BACKUP_PATH + "2").is_empty() or _vrisk_future_save_path() != ""


func save_game(path := SAVE_PATH, silent := false) -> bool:
	_td_flush_drops(25.0 if silent else 0.0) # drops grant before save: loot never lost (autosave only aged drops)
	# A newer-version save is never silently destroyed by this build.
	if _vrisk_save_version(path) > SAVE_VERSION:
		if not _vrisk_preserve_future(path):
			return false
		if not vrisk_overwrite_confirmed:
			if not silent:
				_update_hud("حفظ أحدث محمي؛ لن يُستبدل دون تأكيد.")
			return false
		vrisk_overwrite_confirmed = false
	var data := {"version": SAVE_VERSION, "progression": progression.to_dict(), "narrative": narrative.to_dict()}
	data["checksum"] = _canonical_json(data).sha256_text()
	var text := JSON.stringify(data)
	# Rotate only a valid current save; corrupt/future data must not poison backups.
	if path == SAVE_PATH and not _read_save(path).is_empty():
		if not _read_save(SAVE_BACKUP_PATH).is_empty():
			_vrisk_copy_atomic(SAVE_BACKUP_PATH, SAVE_BACKUP_PATH + "2")
		_vrisk_copy_atomic(path, SAVE_BACKUP_PATH)
	if not _vrisk_write_atomic(path, text):
		_update_hud("تعذّر الحفظ؛ تحقّق من مساحة التخزين. حفظك السابق محفوظ.")
		return false
	if _read_save(SAVE_BACKUP_PATH).is_empty():
		_vrisk_write_atomic(SAVE_BACKUP_PATH, text) # first save: seed a valid backup
	if not silent:
		play_sfx("ui_click")
		_update_hud("حُفظت اللعبة.")
	return true


func _read_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var save_json := JSON.new()
	if save_json.parse(f.get_as_text()) != OK:
		return {}
	var parsed = save_json.data
	if parsed is Dictionary and parsed.get("progression") is Dictionary and parsed.get("narrative") is Dictionary:
		var version := _vrisk_save_version(path)
		if version < 1 or version > SAVE_VERSION:
			return {} # invalid/future save: caller falls back; file itself is preserved
		if parsed.has("checksum"):
			var body := {"version": parsed.get("version"), "progression": parsed["progression"], "narrative": parsed["narrative"]}
			if _canonical_json(body).sha256_text() != String(parsed["checksum"]):
				return {}
		return parsed
	return {}


func autosave() -> bool:
	if not game_started:
		return false
	return save_game(SAVE_PATH, true)


func _build_exit_confirm(layer: CanvasLayer) -> void:
	exit_confirm_panel = _make_panel(layer, Vector2(500, 300), Vector2(600, 280))
	exit_confirm_panel.visible = false
	var t := _hud_label(layer, Vector2(540, 330), Vector2(520, 90), 30, Color("#F2B544"))
	t.text = "الخروج من اللعبة؟\nسيُحفظ تقدّمك تلقائيًا."
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; t.visible = false
	var yes := _style_btn(Button.new(), 24); yes.text = "نعم، خروج"
	yes.position = Vector2(820, 460); yes.size = Vector2(220, 64); yes.visible = false
	yes.pressed.connect(func() -> void: autosave(); get_tree().quit())
	layer.add_child(yes)
	var no := _style_btn(Button.new(), 24); no.text = "إلغاء"
	no.position = Vector2(560, 460); no.size = Vector2(220, 64); no.visible = false
	no.pressed.connect(func() -> void: _hide_exit_confirm())
	layer.add_child(no)
	exit_confirm_controls = [t, yes, no]


func craft_at_anvil() -> String:
	if progression.count("wpn_cold_sword") == 0:
		return "crafted" if craft_sword() else ""
	if progression.count("wpn_ash_spear") == 0:
		if progression.count("mat_cold_iron_ore") >= 1 and progression.count("mat_ash_wood") >= 2:
			progression.add_item("mat_cold_iron_ore", -1)
			progression.add_item("mat_ash_wood", -2)
			progression.add_item("wpn_ash_spear", 1)
			progression.equipped_weapon = "wpn_ash_spear"
			play_sfx("craft")
			_gain_xp("smithing", 20)
			_update_hud("صنعتَ رمح خشب الرماد!")
			_narrative_trigger("first_craft")
			autosave()
			return "crafted_spear"
		_update_hud("لصنع الرمح: ١ خام و٢ خشب رماد.")
		return ""
	if progression.count("wpn_cold_sword") > 1:
		progression.add_item("wpn_cold_sword", -1)
		progression.add_item("mat_cold_iron_ore", 2)
		play_sfx("craft")
		_update_hud("فككتَ سيفًا زائدًا. +٢ خام.")
		autosave()
		return "dismantled"
	_update_hud("لا شيء لصنعه الآن.")
	return ""


func _ra_travel(which: String) -> void:
	if not (which in progression.lit_shrines):
		_update_hud("هذا المقام لم يُشعل بعد."); return
	_vs_close_service()
	var dest := flame_pos
	if which == "forest": dest = ra_shrine_forest
	elif which == "marsh": dest = ra_shrine_marsh
	elif which == "valley": dest = shrine_valley_pos
	progression.player_pos = dest + Vector2(70, 30)
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos; camera.reset_smoothing()
	region = which
	_set_ambience(which, true)
	_show_region(_rb_region_name(which))
	autosave()


func _ra_craft_forest() -> bool:
	# priority chain, one craft per press
	if progression.count("lantern_brass") > 0 and progression.count("lantern_brass_up") == 0 and progression.count("mat_glowcap") >= 2 and progression.count("scrap_copper") >= 1:
		progression.add_item("mat_glowcap", -2); progression.add_item("scrap_copper", -1)
		progression.add_item("lantern_brass_up", 1); _gain_xp("carving", 40)
		_update_hud("طوّرتَ الفانوس! نور أوسع في العتمة."); play_sfx("craft"); autosave(); return true
	if progression.count("wpn_darkwood_bow") == 0 and progression.count("mat_darkwood") >= 4 and progression.count("mat_shadow_silk") >= 2:
		progression.add_item("mat_darkwood", -4); progression.add_item("mat_shadow_silk", -2)
		progression.add_item("wpn_darkwood_bow", 1); progression.add_item("ammo_arrow", 20); progression.equipped_weapon = "wpn_darkwood_bow"
		_gain_xp("carving", 80); _update_hud("صنعتَ قوس خشب الظلّ!"); play_sfx("craft"); autosave(); return true
	if progression.count("armor_shadow_cloak") == 0 and progression.count("mat_shadow_silk") >= 5:
		progression.add_item("mat_shadow_silk", -5); progression.add_item("armor_shadow_cloak", 1)
		_gain_xp("spellbinding", 70); _update_hud("نسجتَ عباءة النسّاج!"); play_sfx("craft"); autosave(); return true
	if progression.count("mat_poison_herb") >= 2 and progression.count("mat_reed") >= 1:
		progression.add_item("mat_poison_herb", -2); progression.add_item("mat_reed", -1)
		progression.add_item("tome_poison", 3 + _st_bind_yield_bonus()); _gain_xp("spellbinding", 50)
		_update_hud("نسجتَ ٣ كتب سمّ."); play_sfx("craft"); autosave(); return true
	if progression.count("mat_poison_herb") >= 1 and progression.count("food_ash_fish") >= 1:
		progression.add_item("mat_poison_herb", -1); progression.add_item("food_ash_fish", -1)
		progression.add_item("item_antidote", 2); _gain_xp("cooking", 30)
		_update_hud("صنعتَ ترياقين."); play_sfx("craft"); autosave(); return true
	if progression.count("mat_ash_wood") >= 1 and progression.count("mat_cold_iron_ore") >= 1:
		progression.add_item("mat_ash_wood", -1); progression.add_item("mat_cold_iron_ore", -1)
		progression.add_item("ammo_arrow", 10); _gain_xp("carving", 30)
		_update_hud("صنعتَ ١٠ سهام ظلّ."); play_sfx("craft"); autosave(); return true
	_update_hud("مواد ناقصة: فطر/نحاس، خشب ظلّ+حرير، عشب سمّ، أو خشب رماد+حديد للسهام.")
	return false


func _ra_craft_marsh() -> bool:
	if progression.count("armor_marsh_boots") == 0 and progression.count("mat_reed") >= 4:
		progression.add_item("mat_reed", -4); progression.add_item("armor_marsh_boots", 1)
		_gain_xp("carving", 60); _update_hud("صنعتَ حذاء السبخة! لا بطء في الطين."); play_sfx("craft"); autosave(); return true
	if progression.count("armor_salted_copper") == 0 and progression.count("mat_salted_copper") >= 6 and progression.count("mat_salt") >= 2:
		progression.add_item("mat_salted_copper", -6); progression.add_item("mat_salt", -2)
		progression.add_item("armor_salted_copper", 1); _gain_xp("smithing", 100)
		_update_hud("صنعتَ درع النحاس المملّح!"); play_sfx("craft"); autosave(); return true
	if progression.count("wpn_reed_bow") == 0 and progression.count("mat_reed") >= 5 and progression.count("mat_salted_copper") >= 2:
		progression.add_item("mat_reed", -5); progression.add_item("mat_salted_copper", -2)
		progression.add_item("wpn_reed_bow", 1); progression.add_item("ammo_arrow", 20); progression.equipped_weapon = "wpn_reed_bow"
		_gain_xp("carving", 110); _update_hud("صنعتَ قوس القصب المملّح!"); play_sfx("craft"); autosave(); return true
	if progression.count("fish_copper") >= 1 and progression.count("mat_salt") >= 1:
		progression.add_item("fish_copper", -1); progression.add_item("mat_salt", -1)
		progression.add_item("food_salt_cure", 1); _qst_event("craft", "food_salt_cure", 1); _gain_xp("cooking", 45)
		_update_hud("ملّحتَ سمك النحاس. مقاومة سمّ."); play_sfx("craft"); autosave(); return true
	_update_hud("مواد ناقصة: قصب×٤، نحاس مملّح×٦+ملح×٢، أو سمك+ملح.")
	return false


func _ra_attack_boss(w: Dictionary) -> bool:
	if ra_boss_active == "":
		return false
	var b: Dictionary = ra_bosses[ra_boss_active]
	if not b.get("alive", false):
		return false
	if progression.player_pos.distance_to(b["pos"]) <= float(w["reach"]) + 40.0:
		var acc := progression.accuracy() + int(w["acc"])
		# weakness: nassaj cannot see hero standing in light -> guaranteed hit
		var guaranteed: bool = ra_boss_active == "nassaj" and _ra_in_light(progression.player_pos)
		if guaranteed or force_hit or rng.randi_range(1, 100) <= hit_chance(acc, 12):
			return _ra_damage_boss(hero_damage(), guaranteed)
		_floater("أخطأت", b["pos"])
	return false


func _ra_heavy_boss() -> void:
	if ra_boss_active == "":
		return
	var b: Dictionary = ra_bosses[ra_boss_active]
	if b.get("alive", false) and progression.player_pos.distance_to(b["pos"]) <= 120.0:
		if int(b["shield"]) > 0:
			b["shield"] = 0
			_floater("انكسر الدرع!", b["pos"], Color("#6FC7E8"))
		b["stagger"] = maxf(float(b["stagger"]), 1.0)
		_ra_damage_boss(int(hero_damage() * 2.5), true)


func _ra_damage_boss(dmg: int, guaranteed: bool) -> bool:
	var b: Dictionary = ra_bosses[ra_boss_active]
	var def: Dictionary = RA_BOSS_DEFS[ra_boss_active]
	if int(b["shield"]) > 0 and not guaranteed:
		_sig_on_hit(b, dmg, true) # D1 shield-strip signatures work on bosses
		_floater("%d (درع)" % dmg, b["pos"], Color("#8A8D93"))
		play_sfx("hit", true)
		return true
	var mult := 2.0 if float(b["stagger"]) > 0.0 else 1.0
	var final := mitigate(float(dmg) * mult, int(def["def"]))
	b["hp"] = int(b["hp"]) - final
	if int(b["hp"]) > 0: _sig_on_hit(b, final, true)
	b["flash"] = 0.12
	play_sfx("hit", true)
	_floater(str(final), b["pos"], Color("#F2B544") if mult > 1.0 else Color("#D8D2C4"))
	var frac := float(b["hp"]) / float(b["max_hp"])
	var new_phase := 1 if frac > 0.66 else (2 if frac > 0.33 else 3)
	if new_phase > int(b["phase"]) and int(b["hp"]) > 0:
		b["phase"] = new_phase
		b["shield"] = int(b["shield"]) + 40
		_popup("ازداد غضب %s!" % def["name_ar"])
		_ra_boss_summon(ra_boss_active, new_phase)
	if int(b["hp"]) <= 0:
		_ra_boss_die(ra_boss_active)
	return true


func _ra_boss_die(key: String) -> void:
	narrative.record_boss_kill(String(RA_BOSS_DEFS[key]["id"]), hero_class()) # N01
	_qst_event("kill", "boss:" + key, 1) # P2-6 boss quest
	_p24_on_boss_defeated(String(RA_BOSS_DEFS[key]["id"])) # P2-4 boss echo task
	call_deferred("_p27_fight_end", key) # P2-7 boss log
	play_sfx("boss_defeat_forest" if key == "nassaj" else "boss_defeat_marsh")
	var b: Dictionary = ra_bosses[key]
	var def: Dictionary = RA_BOSS_DEFS[key]
	b["alive"] = false
	ra_boss_active = ""
	boss_bar.visible = false; boss_bar_bg.visible = false; boss_name_label.visible = false
	_fx_boss_death_seq(b["spr"], String(def["file"])) # A03 death_1->2->3, was grey tint only
	play_sfx("monster_death")
	_set_music("forest" if key == "nassaj" else "marsh")
	var first := not (String(def["id"]) in progression.defeated_bosses)
	if first:
		progression.defeated_bosses.append(String(def["id"]))
		if not (String(def["shard"]) in progression.seal_shards):
			progression.seal_shards.append(String(def["shard"]))
			play_sfx("shard_pickup")
		progression.add_item("seal_fals", int(def["seals"]))
		_gain_combat_xp(int(def["xp"]))
		if key == "nassaj":
			progression.add_item("armor_shadow_cloak", 1)
			if not ("wpn_darkwood_bow" in progression.recipes): progression.recipes.append("wpn_darkwood_bow")
			_boss_say("nassaj", "defeat_ar", "حصلتَ على شظية العتمة وعباءة النسّاج!")
		else:
			progression.add_item("wpn_diver_spear", 1)
			if not ("armor_salted_copper" in progression.recipes): progression.recipes.append("armor_salted_copper")
			_boss_say("ghawwas", "defeat_ar", "حصلتَ على شظية السبخة ورمح الغوّاص!")
	else:
		progression.ra_echo_ready[key] = false
		progression.add_item("seal_fals", 200 if key == "nassaj" else 300)
		if key == "nassaj":
			progression.add_item("mat_shadow_silk", 3)
			if rng.randf() < 0.10:
				if progression.count("helm_veil") == 0:
					progression.add_item("helm_veil", 1); _popup("خوذة الستار!")
				else:
					progression.add_item("seal_fals", 250)
		else:
			progression.add_item("mat_mud_pearl", rng.randi_range(1, 2))
			if rng.randf() < 0.10:
				if progression.count("helm_diver_mask") == 0:
					progression.add_item("helm_diver_mask", 1); _popup("قناع الغوّاص!")
				else:
					progression.add_item("seal_fals", 350)
		_gain_combat_xp(500)
		_update_hud("سقط صدى الملك. غنائم وأختام.")
	_st_boss_loot(key, first)
	autosave()


func _rb_travel(which: String) -> void:
	if not (which in progression.lit_shrines):
		_update_hud("هذا المقام لم يُشعل بعد."); return
	_vs_close_service()
	var dest := flame_pos
	if which == "desert": dest = rb_shrine_desert
	elif which == "heights": dest = rb_shrine_heights
	elif which == "valley": dest = shrine_valley_pos
	progression.player_pos = dest + Vector2(70, 30)
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos; camera.reset_smoothing()
	region = which
	rb_thirst = 0.0; rb_frost = 0.0
	_set_ambience(which, true)
	_show_region(_rb_region_name(which))
	autosave()


func _rb_craft_desert() -> bool:
	if progression.count("item_water_flask_big") == 0 and progression.count("mat_sandglass") >= 3 and progression.count("mat_sand_hide") >= 1:
		progression.add_item("mat_sandglass", -3); progression.add_item("mat_sand_hide", -1)
		progression.add_item("item_water_flask_big", 1); _gain_xp("carving", 60)
		_update_hud("صنعتَ قارورة ماء كبيرة!"); play_sfx("craft"); autosave(); return true
	if progression.count("armor_shade_cloth") == 0 and progression.count("mat_shade_cloth") >= 4:
		progression.add_item("mat_shade_cloth", -4); progression.add_item("armor_shade_cloth", 1)
		_gain_xp("spellbinding", 80); _update_hud("صنعتَ درع قماش الظلّ! حرارة أقل."); play_sfx("craft"); autosave(); return true
	if progression.count("wpn_sandglass_sword") == 0 and progression.count("mat_sandglass") >= 5 and progression.count("mat_palm_wood") >= 2:
		progression.add_item("mat_sandglass", -5); progression.add_item("mat_palm_wood", -2)
		progression.add_item("wpn_sandglass_sword", 1); progression.equipped_weapon = "wpn_sandglass_sword"
		_gain_xp("smithing", 120); _update_hud("صنعتَ سيف زجاج رملي!"); play_sfx("craft"); autosave(); return true
	if progression.count("wpn_sandglass_bow") == 0 and progression.count("mat_palm_wood") >= 4 and progression.count("mat_sandglass") >= 3:
		progression.add_item("mat_palm_wood", -4); progression.add_item("mat_sandglass", -3)
		progression.add_item("wpn_sandglass_bow", 1); progression.add_item("ammo_arrow", 20); progression.equipped_weapon = "wpn_sandglass_bow"
		_gain_xp("carving", 160); _update_hud("صنعتَ قوس زجاج الرمل!"); play_sfx("craft"); autosave(); return true
	if progression.count("item_mirage_lens") == 0 and progression.count("mat_sandglass") >= 2:
		progression.add_item("mat_sandglass", -2); progression.add_item("item_mirage_lens", 1)
		_gain_xp("carving", 50); _update_hud("صنعتَ عدسة سراب! السراب يلمع أخضر، والماء الحقيقي أزرق."); play_sfx("craft"); autosave(); return true
	if progression.count("food_ash_date") >= 1:
		progression.add_item("food_ash_date", -1); progression.add_item("food_stuffed_date", 1); _qst_event("craft", "food_stuffed_date", 1)
		_gain_xp("cooking", 40); _update_hud("حشوتَ تمر الرماد."); play_sfx("craft"); autosave(); return true
	_update_hud("مواد ناقصة: زجاج رملي، جلد رملي، قماش ظلّ، أو تمر.")
	return false


func _rb_craft_heights() -> bool:
	if progression.count("wpn_frost_hammer") == 0 and progression.count("mat_frost_iron") >= 5 and progression.count("mat_frost_wood") >= 2:
		progression.add_item("mat_frost_iron", -5); progression.add_item("mat_frost_wood", -2)
		progression.add_item("wpn_frost_hammer", 1); progression.equipped_weapon = "wpn_frost_hammer"
		_gain_xp("smithing", 160); _update_hud("صنعتَ مطرقة حديد صقيعي!"); play_sfx("craft"); autosave(); return true
	if progression.count("armor_frost_fur") == 0 and progression.count("mat_frost_fur") >= 5:
		progression.add_item("mat_frost_fur", -5); progression.add_item("armor_frost_fur", 1)
		_gain_xp("carving", 110); _update_hud("صنعتَ عباءة فرو الصقيع! برد أقل بكثير."); play_sfx("craft"); autosave(); return true
	if progression.count("boots_spikes") == 0 and progression.count("mat_frost_iron") >= 2 and progression.count("mat_iron_fang") >= 2:
		progression.add_item("mat_frost_iron", -2); progression.add_item("mat_iron_fang", -2)
		progression.add_item("boots_spikes", 1); _gain_xp("smithing", 90)
		_update_hud("صنعتَ حذاء المسامير! لا انزلاق على الجليد."); play_sfx("craft"); autosave(); return true
	if progression.count("armor_frost_iron") == 0 and progression.count("mat_frost_iron") >= 8 and progression.count("mat_ice_crystal") >= 2:
		progression.add_item("mat_frost_iron", -8); progression.add_item("mat_ice_crystal", -2)
		progression.add_item("armor_frost_iron", 1); _gain_xp("smithing", 200)
		_update_hud("صنعتَ درع حديد صقيعي!"); play_sfx("craft"); autosave(); return true
	if progression.count("wpn_frost_bow") == 0 and progression.count("mat_frost_wood") >= 4 and progression.count("mat_ice_crystal") >= 2:
		progression.add_item("mat_frost_wood", -4); progression.add_item("mat_ice_crystal", -2)
		progression.add_item("wpn_frost_bow", 1); progression.add_item("ammo_arrow", 20); progression.equipped_weapon = "wpn_frost_bow"
		_gain_xp("carving", 220); _update_hud("صنعتَ قوس الصقيع الحديدي!"); play_sfx("craft"); autosave(); return true
	if progression.count("fish_ice") >= 1:
		progression.add_item("fish_ice", -1); progression.add_item("food_frost_soup", 1)
		_gain_xp("cooking", 60); _update_hud("طبختَ حساء صقيعيًا. مقاومة برد."); play_sfx("craft"); autosave(); return true
	_update_hud("مواد ناقصة: حديد صقيعي، فرو، أنياب، أو سمك جليدي.")
	return false


func _rb_attack_boss(w: Dictionary) -> bool:
	if rb_boss_active == "":
		return false
	var b: Dictionary = rb_bosses[rb_boss_active]
	if not b.get("alive", false):
		return false
	if progression.player_pos.distance_to(b["pos"]) <= float(w["reach"]) + 48.0:
		var acc := progression.accuracy() + int(w["acc"])
		# weakness: banna hands stuck = guaranteed x2 window handled in damage
		var guaranteed: bool = rb_boss_active == "banna" and float(b.get("hands_stuck", 0.0)) > 0.0
		if guaranteed or force_hit or rng.randi_range(1, 100) <= hit_chance(acc, 14):
			return _rb_damage_boss(hero_damage(), guaranteed)
		_floater("أخطأت", b["pos"])
	return false


func _rb_heavy_boss() -> void:
	if rb_boss_active == "":
		return
	var b: Dictionary = rb_bosses[rb_boss_active]
	if b.get("alive", false) and progression.player_pos.distance_to(b["pos"]) <= 130.0:
		if rb_boss_active == "banna" and float(b.get("hands_stuck", 0.0)) > 0.0:
			b["hands_stuck"] = 0.0
			b["stagger"] = 4.0
			b["shield"] = 0
			_floater("انكسرت مفاصل يديه! اضربه!", b["pos"], Color("#6FC7E8"))
			_boss_say("banna", "weakness_bark_ar")
		elif int(b["shield"]) > 0:
			b["shield"] = 0
			_floater("انكسر الدرع!", b["pos"], Color("#6FC7E8"))
		b["stagger"] = maxf(float(b["stagger"]), 1.0)
		_rb_damage_boss(int(hero_damage() * 2.5), true)


func _rb_damage_boss(dmg: int, guaranteed: bool) -> bool:
	var b: Dictionary = rb_bosses[rb_boss_active]
	var def: Dictionary = RB_BOSS_DEFS[rb_boss_active]
	if int(b["shield"]) > 0 and not guaranteed:
		_sig_on_hit(b, dmg, true) # D1 shield-strip signatures work on bosses
		_floater("%d (درع)" % dmg, b["pos"], Color("#8A8D93"))
		play_sfx("hit", true)
		return true
	var mult := 2.0 if float(b["stagger"]) > 0.0 or float(b.get("hands_stuck", 0.0)) > 0.0 else 1.0
	var final := mitigate(float(dmg) * mult, int(def["def"]))
	b["hp"] = int(b["hp"]) - final
	if int(b["hp"]) > 0: _sig_on_hit(b, final, true)
	b["flash"] = 0.12
	play_sfx("hit", true)
	_floater(str(final), b["pos"], Color("#F2B544") if mult > 1.0 else Color("#D8D2C4"))
	var frac := float(b["hp"]) / float(b["max_hp"])
	var new_phase := 1 if frac > 0.66 else (2 if frac > 0.33 else 3)
	if new_phase > int(b["phase"]) and int(b["hp"]) > 0:
		b["phase"] = new_phase
		# weakness: marid shield does not re-form while hero stands in shade
		if not (rb_boss_active == "marid" and _rb_in_shade(progression.player_pos)):
			b["shield"] = int(b["shield"]) + (75 if rb_boss_active == "marid" else 100)
		else:
			_floater("الظلّ يمنع درعه من العودة!", b["pos"], Color("#6FC7E8"))
		_popup("ازداد غضب %s!" % def["name_ar"])
		_rb_boss_summon(rb_boss_active, new_phase)
	if int(b["hp"]) <= 0:
		_rb_boss_die(rb_boss_active)
	return true


func _rb_boss_die(key: String) -> void:
	narrative.record_boss_kill(String(RB_BOSS_DEFS[key]["id"]), hero_class()) # N01
	_qst_event("kill", "boss:" + key, 1) # P2-6 boss quest
	_p24_on_boss_defeated(String(RB_BOSS_DEFS[key]["id"])) # P2-4 boss echo task
	call_deferred("_p27_fight_end", key) # P2-7 boss log
	play_sfx("boss_defeat_desert" if key == "marid" else "boss_defeat_heights")
	var b: Dictionary = rb_bosses[key]
	var def: Dictionary = RB_BOSS_DEFS[key]
	b["alive"] = false
	rb_boss_active = ""
	boss_bar.visible = false; boss_bar_bg.visible = false; boss_name_label.visible = false
	_fx_boss_death_seq(b["spr"], String(def["file"])) # A03 death_1->2->3, was grey tint only
	play_sfx("monster_death")
	_set_music(String(def["region"]))
	var first := not (String(def["id"]) in progression.defeated_bosses)
	if first:
		progression.defeated_bosses.append(String(def["id"]))
		if not (String(def["shard"]) in progression.seal_shards):
			progression.seal_shards.append(String(def["shard"]))
			play_sfx("shard_pickup")
		progression.add_item("seal_fals", int(def["seals"]))
		_gain_combat_xp(int(def["xp"]))
		if key == "marid":
			progression.add_item("wpn_mirage_spear", 1)
			if not ("armor_marid" in progression.recipes): progression.recipes.append("armor_marid")
			_boss_say("marid", "defeat_ar", "حصلتَ على شظية الصهد ورمح السراب!")
		else:
			progression.add_item("wpn_builder_hammer", 1)
			if not ("armor_frost_iron" in progression.recipes): progression.recipes.append("armor_frost_iron")
			_boss_say("banna", "defeat_ar", "حصلتَ على شظية البنّاء ومطرقة البنّاء!")
	else:
		progression.rb_echo_ready[key] = false
		progression.add_item("seal_fals", 500 if key == "marid" else 700)
		if key == "marid":
			progression.add_item("mat_heat_heart", 2)
			if rng.randf() < 0.10:
				if progression.count("helm_marid") == 0:
					progression.add_item("helm_marid", 1); _popup("خوذة المارِد!")
				else:
					progression.add_item("seal_fals", 500)
		else:
			progression.add_item("mat_foundry_heart", 2)
			if rng.randf() < 0.10:
				if progression.count("helm_builder") == 0:
					progression.add_item("helm_builder", 1); _popup("خوذة البنّاء!")
				else:
					progression.add_item("seal_fals", 700)
		_gain_combat_xp(int(def["xp"] * 0.6))
		_update_hud("سقط صدى الملك. غنائم وأختام.")
	_st_boss_loot(key, first)
	autosave()


func _rc_travel(which: String) -> void:
	if which != "hub" and not (which in progression.lit_shrines):
		_update_hud("هذا المقام لم يُشعل بعد."); return
	_vs_close_service()
	var dest := flame_pos
	if which == "ruins": dest = rc_shrine_ruins
	elif which == "throne": dest = rc_shrine_throne
	elif which == "waste": dest = rc_shrine_waste
	progression.player_pos = dest + Vector2(70, 30)
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos; camera.reset_smoothing()
	region = which
	_set_ambience(which, true)
	_show_region(_rc_region_name(which))
	autosave()


func _rc_craft(which: String) -> bool:
	if which == "ruins":
		if progression.count("wpn_storm_sword") == 0 and progression.count("mat_storm_ore") >= 5 and progression.count("mat_drowned_wood") >= 2:
			progression.add_item("mat_storm_ore", -5); progression.add_item("mat_drowned_wood", -2)
			progression.add_item("wpn_storm_sword", 1); progression.equipped_weapon = "wpn_storm_sword"
			_gain_xp("smithing", 300); _update_hud("صنعتَ سيف العاصفة!"); play_sfx("craft"); autosave(); return true
		if progression.count("armor_archive") == 0 and progression.count("mat_storm_ore") >= 4 and progression.count("mat_sealed_hide") >= 3:
			progression.add_item("mat_storm_ore", -4); progression.add_item("mat_sealed_hide", -3)
			progression.add_item("armor_archive", 1); _gain_xp("smithing", 280)
			_update_hud("صنعتَ درع الأرشيف! مقاومة برق."); play_sfx("craft"); autosave(); return true
		if progression.count("mat_ink_covenant") >= 2:
			progression.add_item("mat_ink_covenant", -2); progression.add_item("tome_lightning", 3 + _st_bind_yield_bonus())
			_gain_xp("spellbinding", 140); _update_hud("نسجتَ ٣ كتب برق!"); play_sfx("craft"); autosave(); return true
	elif which == "throne":
		if progression.count("wpn_void_blade") == 0 and progression.count("mat_void_iron") >= 5 and progression.count("mat_void_wood") >= 2:
			progression.add_item("mat_void_iron", -5); progression.add_item("mat_void_wood", -2)
			progression.add_item("wpn_void_blade", 1); progression.equipped_weapon = "wpn_void_blade"
			_gain_xp("smithing", 450); _update_hud("صنعتَ نصل الفراغ!"); play_sfx("craft"); autosave(); return true
		if progression.count("wpn_void_bow") == 0 and progression.count("mat_void_wood") >= 4 and progression.count("mat_void_thread") >= 2:
			progression.add_item("mat_void_wood", -4); progression.add_item("mat_void_thread", -2)
			progression.add_item("wpn_void_bow", 1); progression.add_item("ammo_arrow", 20); progression.equipped_weapon = "wpn_void_bow"
			_gain_xp("carving", 420); _update_hud("صنعتَ قوس الفراغ!"); play_sfx("craft"); autosave(); return true
		if progression.count("armor_void") == 0 and progression.count("mat_void_iron") >= 6 and progression.count("mat_void_thread") >= 3:
			progression.add_item("mat_void_iron", -6); progression.add_item("mat_void_thread", -3)
			progression.add_item("armor_void", 1); _gain_xp("smithing", 420)
			_update_hud("صنعتَ درع الفراغ!"); play_sfx("craft"); autosave(); return true
	else:
		if progression.count("mat_waste_ash") >= 3:
			progression.add_item("mat_waste_ash", -3); progression.add_item("item_potion", 1)
			_gain_xp("cooking", 150); _update_hud("صنعتَ جرعة من رماد البوار."); play_sfx("craft"); autosave(); return true
	_update_hud("مواد ناقصة لهذا الصنع.")
	return false


func _rc_forge_seal_nail() -> bool:
	if progression.count("item_seal_nail") > 0:
		_update_hud("مسمار الختم معك. ادفعه في قلب الجذر."); return true
	if not ("boss_almalik_alsabi" in progression.defeated_bosses):
		_update_hud("وصفة مسمار الختم تُفتح بعد الملك السابع."); return false
	if progression.count("mat_void_iron") >= 3 and progression.count("mat_cold_iron_bar") >= 2:
		progression.add_item("mat_void_iron", -3); progression.add_item("mat_cold_iron_bar", -2)
		progression.add_item("item_seal_nail", 1)
		_gain_xp("smithing", 600); play_sfx("craft")
		_vs_say("صُنع مسمار الختم من أسماء ملوك وحديد بارد.", "npc_blip_low")
		autosave(); return true
	_update_hud("تحتاج ٣ حديد فراغ و٢ سبيكة حديد بارد.")
	return false


const BOSS_NAME_AR := {
	"boss_bridge_keeper": "حارس الجسر", "boss_nassaj_alzill": "نسّاج الظلّ",
	"boss_alghawwas": "الغوّاص", "boss_almarid": "المارِد", "boss_albanna": "البنّاء",
	"boss_katib_alahd": "كاتب العهد", "boss_almalik_alsabi": "الملك السابع",
	"boss_qalb_aljidhr": "قلب الجذر", "boss_almalik_almutakabbir": "الملك المتكبّر",
	"boss_qabid_alramad": "قابض الرماد",
	"warden_nebula": "حارس السديم", "warden_salt": "أمير الملح", "warden_reed": "سيّدة القصب",
	"warden_anvil": "حدّاد القمم", "warden_canyon": "كاتب الآبار", "warden_balcony": "حارس الشرفة",
	"warden_drowned": "قاضي المدّ", "warden_waste_deep": "جذر البوار",
}
const BOSS_NAME_EN := {
	"boss_bridge_keeper": "Bridge Keeper", "boss_nassaj_alzill": "Shadow Weaver",
	"boss_alghawwas": "The Diver", "boss_almarid": "The Marid", "boss_albanna": "The Builder",
	"boss_katib_alahd": "Scribe of the Covenant", "boss_almalik_alsabi": "The Seventh King",
	"boss_qalb_aljidhr": "Rootheart", "boss_almalik_almutakabbir": "The Proud King",
	"boss_qabid_alramad": "Grasper of Ash",
	"warden_nebula": "Nebula Warden", "warden_salt": "Prince of Salt", "warden_reed": "Lady of the Reeds",
	"warden_anvil": "Smith of the Peaks", "warden_canyon": "Scribe of the Wells", "warden_balcony": "Balcony Warden",
	"warden_drowned": "Judge of the Tide", "warden_waste_deep": "Root of Ruin",
}
func _boss_name_ar(bid: String) -> String:
	return String(BOSS_NAME_AR.get(bid, ""))


func _boss_name_loc(bid: String) -> String:
	return String(BOSS_NAME_EN.get(bid, "")) if _lang() == "en" else _boss_name_ar(bid)


func _title_loc(title: String) -> String:
	# Stored first-choice titles are Arabic save data; display-localize only.
	return {"الساقط": "The Fallen", "الثابت": "The Steadfast"}.get(title, title) if _lang() == "en" else title

# ---- N06 ending scenes built from the player's choices ----
# Snapshot BEFORE NG+ clears bosses/shards; paged service panels,
# skippable via the always-present close button; purely presentational.
func _n06_snapshot() -> Dictionary:
	var classes: Dictionary = {}
	for bid in narrative.memory.get("boss_kill_class", {}):
		var c := String(narrative.memory["boss_kill_class"][bid])
		classes[c] = int(classes.get(c, 0)) + 1
	var dom := ""
	var dom_n := 0
	for c in classes:
		if int(classes[c]) > dom_n:
			dom_n = int(classes[c]); dom = String(c)
	var max_fell := 0
	for bid in narrative.memory.get("deaths_by_boss", {}):
		max_fell = maxi(max_fell, int(narrative.memory["deaths_by_boss"][bid]))
	return {
		"bosses": progression.defeated_bosses.duplicate(),
		"shards": progression.seal_shards.size(),
		"deaths": int(narrative.memory.get("deaths", 0)), "max_fell": max_fell,
		"mercy": progression.lw_mercy, "helped": (narrative.memory.get("helped", []) as Array).size(),
		"dominant_class": dom, "title": progression.first_choice_title,
		"cycle": progression.rebirth_cycle, "hero": progression.hero_name,
		"wahaj": "taught" if narrative.lore_flags.get("n04_wahaj_taught", false) else ("refused" if narrative.lore_flags.get("n04_wahaj_refused", false) else ""),
		"thread": "returned" if narrative.lore_flags.get("n04_thread_returned", false) else ("traded" if narrative.lore_flags.get("n04_thread_traded", false) else ""),
		"n04_done": _n06_n04_done(),
	}

func _n06_n04_done() -> int:
	var n := 0
	for id in ["valley", "forest", "marsh", "desert", "heights", "ruins", "throne"]:
		if int(narrative.lore_flags.get("n04_%s_step" % id, 0)) >= 3: n += 1
	if narrative.lore_flags.get("n04_wahaj_done", false) and int(narrative.lore_flags.get("n04_valley_step", 0)) < 3: n += 1
	if narrative.lore_flags.get("n04_thread_done", false) and int(narrative.lore_flags.get("n04_forest_step", 0)) < 3: n += 1
	return n

func _n06_ending_pages(kind: String, snap: Dictionary) -> Array:
	var pages: Array = []
	var bosses: Array = snap["bosses"]
	var road := _tr("مشيتَ في أرض المَارِج بلا طريق مفروض، يا %s.", "You walked Ard al-Marij with no road imposed on you, %s.") % snap["hero"]
	if not bosses.is_empty():
		road += _tr("\nأول من سقط بيدك: %s.", "\nThe first to fall by your hand: %s.") % _boss_name_loc(String(bosses[0]))
		if bosses.size() > 1:
			road += _tr("\nوآخرهم: %s. الترتيب كان اختيارك، والقصة تبعتك.", "\nAnd the last of them: %s. The order was your choice, and the story followed you.") % _boss_name_loc(String(bosses[bosses.size() - 1]))
	pages.append(road)
	var hand := ""
	var dom := String(snap["dominant_class"])
	if dom != "" and progression.CLASS_DEFS.has(dom):
		hand += _tr("يدك التي حسمت أكثر المعارك: يد %s.\n", "The hand that settled most of your battles: the %s hand.\n") % _locf(progression.CLASS_DEFS[dom], "name_ar")
	if int(snap["deaths"]) == 0:
		hand += _tr("لم تسقط قطّ في الطريق كله.", "You never fell on the whole road.")
	elif int(snap["max_fell"]) >= 3:
		hand += _tr("وقعتَ وقمتَ %d مرّات، وخصم واحد أخذ منك أكثر من غيره، ثم سقط.", "You fell and rose %d times, and one foe took more from you than any other, then fell.") % int(snap["deaths"])
	else:
		hand += _tr("سقطتَ وقمتَ %d مرّات، والرماد حفظ مالك كل مرة.", "You fell and rose %d times, and the ash kept your money every time.") % int(snap["deaths"])
	pages.append(hand)
	var people := ""
	if int(snap["mercy"]) >= 20:
		people += _tr("اسمك يمشي قبلك طيّبًا في المجالس.\n", "Your name walks before you, kindly, in the gatherings.\n")
	elif int(snap["mercy"]) <= -20:
		people += _tr("الأبواب تُغلق حين تقترب، والأسعار تثقل عليك.\n", "Doors close when you approach, and prices weigh on you.\n")
	if String(snap["wahaj"]) == "taught":
		people += _tr("وَهَج يطرق الحديد البارد الآن ولا يحترق.\n", "Wahaj hammers cold iron now and does not burn.\n")
	elif String(snap["wahaj"]) == "refused":
		people += _tr("وَهَج ما زال يعدّ قرعات السلاسل، ويحترم بابًا لم يُفتح.\n", "Wahaj still counts the chains\u2019 clinks, and respects a door that was not opened.\n")
	if String(snap["thread"]) == "returned":
		people += _tr("وفي الغابة طفل ينادي أمه باسمها.", "And in the forest a child calls his mother by her name.")
	elif String(snap["thread"]) == "traded":
		people += _tr("وفي الغابة غصن فارغ ينتظر جرسًا لن يأتي.", "And in the forest an empty branch waits for a bell that will not come.")
	if int(snap.get("n04_done", 0)) > 0:
		people += _tr("\nأتممتَ %d من حكايات أهل المناطق، فصارت تُروى بعدك.", "\nYou completed %d of the region folk\u2019s stories, and they are told after you now.") % int(snap["n04_done"])
	if people == "":
		people = _tr("مررتَ بالناس خفيفًا، فلم يترك مرورك أثرًا يُروى.", "You passed by people lightly, and your passing left no tale to tell.")
	pages.append(people.strip_edges())
	match kind:
		"fallen":
			var close := _tr("أكلتَ من شجرة الرماد الخالد، وعلامة الثمرة على يدك.", "You ate of the Tree of Eternal Ash, and the fruit\u2019s mark is on your hand.")
			close += _tr("\nلقبك الأول: الساقط.", "\nYour first title: The Fallen.") if String(snap["title"]) == "" else _tr("\nلقبك الأول يبقى: %s.", "\nYour first title remains: %s.") % _title_loc(String(snap["title"]))
			close += _tr("\nاستيقظتَ في عَتَبَة الرَّماد، والدورة %d بدأت. العالم نسي، والهمّاس لم ينسَ.", "\nYou woke in Atabat al-Ramad, and cycle %d began. The world forgot; al-Hammas did not.") % (int(snap["cycle"]) + 1)
			pages.append(close)
		"steadfast":
			pages.append(_tr("رفضتَ الثمرة.\nأرض البوار لا تملك من رفضها، يا %s.\nاصنع مسمار الختم، وأغلق الحِجاب من الداخل.", "You refused the fruit.\nThe Land of Ruin does not own whoever refuses it, %s.\nForge the Seal Nail, and close the Veil from within.") % snap["hero"])
		"resealed":
			var close2 := _tr("دفعتَ مسمار الختم في قلب الجذر، فانغلق الحِجاب من الداخل.", "You drove the Seal Nail into the root\u2019s heart, and the Veil closed from within.")
			close2 += _tr("\nمشيتَ نحو بيتك وذاكرتك كاملة، يا %s.", "\nYou walked toward your home with your memory whole, %s.") % snap["hero"]
			if String(snap["title"]) != "":
				close2 += _tr("\nالنهاية: إغلاق الحِجاب — %s.", "\nEnding: Closing the Veil — %s.") % _title_loc(String(snap["title"]))
			close2 += _tr("\nشكرًا للعب ما وراء الحِجاب.", "\nThank you for playing Beyond the Veil.")
			pages.append(close2)
	return pages

func _n06_show_ending(kind: String, snap: Dictionary) -> void:
	var titles := {"fallen": _tr("النهاية: الساقط", "Ending: The Fallen"), "steadfast": _tr("الثابت", "The Steadfast"), "resealed": _tr("إغلاق الحِجاب", "Closing the Veil")}
	_n06_show_page(String(titles.get(kind, _tr("النهاية", "Ending"))), _n06_ending_pages(kind, snap), 0)

func _n06_show_page(title: String, pages: Array, idx: int) -> void:
	if idx >= pages.size():
		_vs_close_service()
		return
	var last := idx >= pages.size() - 1
	var acts: Array = [[_tr("متابعة اللعب", "Keep Playing") if last else _tr("التالي", "Next"), func() -> void: _n06_show_page(title, pages, idx + 1)]]
	if not last:
		acts.append([_tr("تخطي »", "Skip »"), func() -> void: _vs_close_service()]) # A04: skip whole ending
	_vs_open_service(title, String(pages[idx]), acts)

func _rc_tree_choice(eat: bool) -> String:
	_vs_close_service()
	var snap := _n06_snapshot() # N06: before NG+ clears bosses/shards
	save_game("user://save_before_tree.json", true)
	if eat:
		progression.endgame_path = "FALLEN"
		if progression.first_choice_title == "":
			progression.first_choice_title = "الساقط"
		progression.rebirth_cycle += 1
		progression.defeated_bosses.clear()
		progression.seal_shards.clear()
		progression.boss_echo_ready = false
		progression.ra_echo_ready.clear(); progression.rb_echo_ready.clear(); progression.rc_echo_ready.clear()
		progression.player_pos = flame_pos + Vector2(60, 30)
		region = "hub"; _set_ambience("hub", true)
		_vs_boss_reset(); _ra_boss_reset_all(); _rb_boss_reset_all(); _rc_boss_reset_all()
		_show_region("عَتَبَة الرَّماد")
	else:
		progression.endgame_path = "STEADFAST"
		if progression.first_choice_title == "":
			progression.first_choice_title = "الثابت"
		progression.second_map_unlocked = true
		progression.player_pos = rc_shrine_waste + Vector2(70, 30)
		region = "waste"; _set_ambience("waste", true)
		_show_region("أرض البوار")
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos; camera.reset_smoothing()
	autosave()
	_n06_show_ending("fallen" if eat else "steadfast", snap)
	return "fallen" if eat else "steadfast"


func _rc_reseal() -> String:
	var snap := _n06_snapshot()
	progression.add_item("item_seal_nail", -1)
	progression.resealed = true
	progression.player_pos = flame_pos + Vector2(60, 30)
	region = "hub"; _set_ambience("hub", true)
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos; camera.reset_smoothing()
	_n06_show_ending("resealed", snap)
	play_sfx("shard_pickup")
	autosave()
	return "resealed"


func _rc_attack_boss(w: Dictionary) -> bool:
	if rc_boss_active == "":
		return false
	var b: Dictionary = rc_bosses[rc_boss_active]
	if not b.get("alive", false):
		return false
	# weakness props first
	if rc_boss_active == "katib":
		for d in rc_desks:
			if d["alive"] and progression.player_pos.distance_to(d["pos"]) <= float(w["reach"]) + 36.0:
				d["hp"] = int(d["hp"]) - hero_damage()
				_floater("مكتب %d" % maxi(0, int(d["hp"])), d["pos"], Color("#D8D2C4"))
				if int(d["hp"]) <= 0:
					d["alive"] = false
					(d["spr"] as Sprite2D).modulate = Color(0.35, 0.35, 0.4, 0.7)
					if String(b["state"]) == "channel":
						b["stagger"] = 3.5; b["stagger_mult"] = 2.0; b["shield"] = 0; b["state"] = "recover"; b["timer"] = 3.5
						_boss_say("katib", "weakness_bark_ar")
				return true
	if rc_boss_active == "seventh":
		for sd in rc_seats:
			if sd["alive"] and progression.player_pos.distance_to(sd["pos"]) <= float(w["reach"]) + 36.0:
				sd["hp"] = int(sd["hp"]) - hero_damage()
				_floater("مقعد بارد %d" % maxi(0, int(sd["hp"])), sd["pos"], Color("#6FC7E8"))
				if int(sd["hp"]) <= 0:
					sd["alive"] = false
					(sd["spr"] as Sprite2D).modulate = Color(0.35, 0.4, 0.5, 0.7)
					var broken := 0
					for s2 in rc_seats: if not s2["alive"]: broken += 1
					if broken >= 2:
						b["stagger"] = 4.0; b["stagger_mult"] = 2.2; b["shield"] = 0
						_boss_say("seventh", "weakness_bark_ar")
				return true
	if progression.player_pos.distance_to(b["pos"]) <= float(w["reach"]) + 52.0:
		var acc := progression.accuracy() + int(w["acc"])
		var guaranteed: bool = float(b["stagger"]) > 0.0 or String(b["state"]) == "channel" or float(b.get("exposed", 0.0)) > 0.0
		if guaranteed or force_hit or rng.randi_range(1, 100) <= hit_chance(acc, 14):
			return _rc_damage_boss(hero_damage(), guaranteed)
		_floater("أخطأت", b["pos"])
	return false


func _rc_heavy_boss() -> void:
	if rc_boss_active == "":
		return
	var b: Dictionary = rc_bosses[rc_boss_active]
	if not b.get("alive", false):
		return
	if rc_boss_active == "seventh" and progression.player_pos.distance_to(rc_seal_pos) <= 150.0:
		b["stagger"] = 4.0; b["stagger_mult"] = 2.2; b["shield"] = 0
		_floater("ختم العرش يتشقّق!", rc_seal_pos, Color("#6FC7E8"))
		_boss_say("seventh", "weakness_bark_ar")
		_rc_damage_boss(int(hero_damage() * 2.5), true)
		return
	if rc_boss_active == "katib" and String(b["state"]) == "channel" and progression.player_pos.distance_to(b["pos"]) <= 160.0:
		b["stagger"] = 3.5; b["stagger_mult"] = 2.0; b["shield"] = 0; b["state"] = "recover"; b["timer"] = 3.5
		_boss_say("katib", "weakness_bark_ar")
	if progression.player_pos.distance_to(b["pos"]) <= 140.0:
		if int(b["shield"]) > 0 and float(b["stagger"]) <= 0.0:
			b["shield"] = 0
			_floater("انكسر الدرع!", b["pos"], Color("#6FC7E8"))
		b["stagger"] = maxf(float(b["stagger"]), 1.0)
		_rc_damage_boss(int(hero_damage() * 2.5), true)


func _rc_damage_boss(dmg: int, guaranteed: bool) -> bool:
	var b: Dictionary = rc_bosses[rc_boss_active]
	var def: Dictionary = RC_BOSS_DEFS[rc_boss_active]
	if int(b["shield"]) > 0 and not guaranteed:
		_sig_on_hit(b, dmg, true) # D1 shield-strip signatures work on bosses
		_floater("%d (درع)" % dmg, b["pos"], Color("#8A8D93"))
		play_sfx("hit", true)
		return true
	var mult := 1.0
	if float(b["stagger"]) > 0.0: mult = float(b.get("stagger_mult", 2.0))
	elif String(b["state"]) == "channel": mult = 2.0
	elif float(b.get("exposed", 0.0)) > 0.0: mult = 2.5
	var final := mitigate(float(dmg) * mult, int(def["def"]))
	b["hp"] = int(b["hp"]) - final
	if int(b["hp"]) > 0: _sig_on_hit(b, final, true)
	b["flash"] = 0.12
	play_sfx("hit", true)
	_floater(str(final), b["pos"], Color("#F2B544") if mult > 1.0 else Color("#D8D2C4"))
	var frac := float(b["hp"]) / float(b["max_hp"])
	var new_phase := 1 if frac > 0.66 else (2 if frac > 0.33 else 3)
	if new_phase > int(b["phase"]) and int(b["hp"]) > 0:
		b["phase"] = new_phase
		b["shield"] = int(b["shield"]) + int(def["shield"]) / 2
		b["channel_timer"] = 0.5
		_popup("ازداد غضب %s!" % def["name_ar"])
		_rc_boss_summon(rc_boss_active, new_phase)
	if int(b["hp"]) <= 0:
		_rc_boss_die(rc_boss_active)
	return true


func _rc_boss_die(key: String) -> void:
	narrative.record_boss_kill(String(RC_BOSS_DEFS[key]["id"]), hero_class()) # N01
	_qst_event("kill", "boss:" + key, 1) # P2-6 boss quest
	_p24_on_boss_defeated(String(RC_BOSS_DEFS[key]["id"])) # P2-4 boss echo task
	call_deferred("_p27_fight_end", key) # P2-7 boss log
	play_sfx("boss_defeat_" + String(RC_BOSS_DEFS[key]["region"]))
	var b: Dictionary = rc_bosses[key]
	var def: Dictionary = RC_BOSS_DEFS[key]
	b["alive"] = false
	rc_boss_active = ""
	boss_bar.visible = false; boss_bar_bg.visible = false; boss_name_label.visible = false
	_fx_boss_death_seq(b["spr"], String(def["file"]))
	play_sfx("monster_death")
	_set_music(String(def["region"]))
	var first := not (String(def["id"]) in progression.defeated_bosses)
	if first:
		progression.defeated_bosses.append(String(def["id"]))
		if String(def["shard"]) != "" and not (String(def["shard"]) in progression.seal_shards):
			progression.seal_shards.append(String(def["shard"]))
			play_sfx("shard_pickup")
		progression.add_item("seal_fals", int(def["seals"]))
		_gain_combat_xp(int(def["xp"]))
		if key == "katib":
			progression.add_item("wpn_storm_pen", 1)
			if not ("armor_archive" in progression.recipes): progression.recipes.append("armor_archive")
			_boss_say("katib", "defeat_ar", "حصلتَ على شظية العهد وقلم العاصفة!")
		elif key == "seventh":
			progression.add_item("crown_void", 1)
			if not ("item_seal_nail" in progression.recipes): progression.recipes.append("item_seal_nail")
			_boss_say("seventh", "defeat_ar", "العرش فارغ. الشجرة تنتظر في أرض البوار.")
		else:
			progression.add_item("mat_root_heart", 3)
			_boss_say("rootheart", "defeat_ar", "ادفع مسمار الختم فيه إن كان معك.")
	else:
		progression.rc_echo_ready[key] = false
		progression.add_item("seal_fals", int(def["seals"] * 0.4))
		_gain_combat_xp(int(def["xp"] * 0.6))
		if key == "katib":
			progression.add_item("mat_storm_ore", rng.randi_range(3, 4))
			if rng.randf() < 0.08:
				if progression.count("helm_katib") == 0: progression.add_item("helm_katib", 1); _popup("خوذة الكاتب!")
				else: progression.add_item("seal_fals", 800)
		elif key == "seventh":
			progression.add_item("mat_void_iron", rng.randi_range(3, 5))
		else:
			progression.add_item("mat_root_heart", 2)
		_update_hud("سقط صدى الملك. غنائم وأختام.")
	_st_boss_loot(key, first)
	autosave()


func _loot_line(loot: Dictionary) -> String:
	# S07: all loot in one line.
	var parts: Array = []
	for item in loot:
		parts.append("%s ×%d" % [_item_name(item), int(loot[item])])
	return "، ".join(parts)


func _mx_claim_secret(id: String) -> String:
	if id in progression.mx_secret_loot:
		return ""
	progression.mx_secret_loot.append(id)
	var loot: Dictionary = MX_SECRETS[id]["loot"]
	var parts: Array = []
	for item in loot:
		progression.add_item(item, int(loot[item]))
		parts.append("%s ×%d" % [_item_name(item), int(loot[item])])
	if mx_secret_sprites.has(id):
		(mx_secret_sprites[id] as Sprite2D).visible = false
	play_sfx("shard_pickup")
	_update_hud("وجدتَ %s: %s" % [MX_SECRETS[id]["name_ar"], "، ".join(parts)])
	autosave()
	return "mx_secret_" + id


func _mx_region_craft(reg: String) -> bool:
	match reg:
		"forest": return _ra_craft_forest()
		"marsh": return _ra_craft_marsh()
		"desert": return _rb_craft_desert()
		"heights": return _rb_craft_heights()
		"ruins", "throne", "waste": return _rc_craft(reg)
		_: return craft_at_anvil() != ""


func _mx_physics(delta: float) -> void:
	mx_chunk_timer += delta
	if mx_chunk_timer >= 0.25:
		mx_chunk_timer = 0.0
		_fr_chunk_manager() # boundary-triggered inside; no full scan
	mx_discover_timer += delta
	if mx_discover_timer >= 0.5:
		mx_discover_timer = 0.0
		for sub in MX_SUBAREAS:
			if not (String(sub[0]) in progression.mx_discovered) and progression.player_pos.distance_to(sub[2]) <= float(sub[3]):
				progression.mx_discovered.append(String(sub[0]))
				_popup("اكتشفتَ: %s" % sub[1])
				play_sfx("region_title")
				autosave()
		for id in mx_secret_sprites:
			(mx_secret_sprites[id] as Sprite2D).visible = not (id in progression.mx_secret_loot) and progression.player_pos.distance_to(MX_SECRETS[id]["pos"]) <= 1700.0


func _st_cycle_tome() -> String:
	var owned: Array = []
	for id in TOMES:
		if progression.count(id) > 0:
			owned.append(id)
	if owned.is_empty():
		# quick-bind tier 1-2 fuel (early-game convenience)
		for elem in ["ash", "ember"]:
			if _st_bind_tome(elem, true):
				return "bind_" + elem
		play_sfx("tome_empty")
		_update_hud("لا كتب. اشترِ من شُعَاع أو انسج عند مقام: ٢ رماد دافئ + خشب/خيط.")
		return "no_tomes"
	var i := owned.find(progression.equipped_tome)
	progression.equipped_tome = owned[(i + 1) % owned.size()]
	play_sfx("ui_click")
	_update_hud("الكتاب المحمّل: %s ×%d%s" % [_item_name(progression.equipped_tome), progression.count(progression.equipped_tome), " — مطابق +٢٠٪" if _st_match_mult() > 1.0 else ""])
	return "cycle_" + progression.equipped_tome


func _bow_try_shoot() -> bool: # K07 real bow: arrow ammo, locked-target aim
	var w := weapon()
	if progression.count("ammo_arrow") <= 0:
		_update_hud("لا سهام. اشترِها من شُعَاع أو اصنعها عند قطير: خشب رماد + حديد بارد.")
		play_sfx("tome_empty")
		attack_timer = 0.45
		return false
	var range_px := float(w.get("range", 340.0))
	if not _cf_lock_alive() or progression.player_pos.distance_to(_cf_lock_pos()) > range_px + 60.0:
		_cf_acquire_lock(range_px, 30.0, 80.0)
	var dir := hero_facing
	if _cf_lock_alive():
		dir = (_cf_lock_pos() - progression.player_pos).normalized()
		hero_facing = dir
	progression.add_item("ammo_arrow", -1)
	var spr := _proj_sprite(_cf_element_texture("poison"), progression.player_pos + dir * 30.0 - Vector2(16, 16), 1.2, 3950)
	projectiles.append({"pos": progression.player_pos + dir * 30.0, "vel": dir * 640.0, "poly": spr,
		"dmg": 0, "acc": 0, "life": range_px / 640.0, "friendly": true, "bow": true, "element": "poison",
		"raw": float(hero_damage()), "buildup": float(w.get("buildup", 25)), "tome_id": "", "checked": {}})
	attack_timer = 0.55 / (1.0 + float(progression.stat_value("agility")) * 0.0025)
	attack_flash = 0.25
	play_sfx("swing", true)
	_fa_start_attack()
	_update_hud("سهام: %d" % progression.count("ammo_arrow"))
	return true


func _st_try_cast() -> bool:
	if not _st_ensure_tome():
		return _st_bonk()
	var tome_id := progression.equipped_tome
	var w := weapon()
	var range_px := float(w.get("range", 320.0))
	# P1-5 soft lock: tapped/locked enemy wins; else nearest in 30deg cone.
	if not _cf_lock_alive() or progression.player_pos.distance_to(_cf_lock_pos()) > range_px + 60.0:
		_cf_acquire_lock(range_px, 30.0, 80.0)
	var dir := hero_facing
	if _cf_lock_alive():
		dir = (_cf_lock_pos() - progression.player_pos).normalized()
		hero_facing = dir
	var elem := _st_status_element(tome_id)
	var buildup := float(w.get("buildup", 0))
	if _st_is_match(tome_id):
		buildup *= 1.5
	elif _st_match_mult(tome_id) < 1.0 or String(TOMES[tome_id]["element"]) == "ash":
		buildup *= 0.75
	if _st_perk(30, "a"):
		buildup *= 1.4
	var spr := _proj_sprite(_cf_element_texture(elem), progression.player_pos + dir * 30.0 - Vector2(16, 16), 1.5, 3950)
	projectiles.append({"pos": progression.player_pos + dir * 30.0, "vel": dir * 520.0, "poly": spr,
		"dmg": 0, "acc": 0, "life": range_px / 520.0, "friendly": true, "element": elem,
		"raw": _st_cast_raw(tome_id), "buildup": buildup, "tome_id": tome_id, "checked": {}})
	attack_timer = _st_cast_time()
	st_cast_root = _st_cast_time() * 0.6
	attack_flash = 0.25
	play_sfx("cast_" + elem, true)
	_st_consume_tome(tome_id)
	_update_hud()
	return true


func _st_bonk() -> bool:
	# staff with no fuel: weak melee, never a dead weapon
	_update_hud("لا كتب — العصا وحدها لا تكفي. انسج أو اشترِ.")
	play_sfx("tome_empty")
	attack_timer = 0.6
	attack_flash = 0.25
	var hit_any := false
	for m in monsters:
		if not m["alive"]:
			continue
		var to: Vector2 = m["pos"] - progression.player_pos
		if to.length() <= 62.0 and (to.length() <= 6.0 or rad_to_deg(absf(hero_facing.angle_to(to.normalized()))) <= ATTACK_ARC_DEG / 2.0):
			m["last_hit_magic"] = true
			var dmg := mitigate((float(weapon()["dmg"]) * 0.5 + progression.strength() * 0.6) * rng.randf_range(0.9, 1.1), int(MONSTER_TYPES[m["type"]]["def"]))
			if int(m["shield"]) <= 0:
				_apply_damage(m, dmg)
				_apply_buildup(m, "blunt", 10.0)
			hit_any = true
	return hit_any


func _st_hit_monster(m: Dictionary, raw: float, elem: String, buildup: float, tome_id: String, guaranteed := false, meter_gain := 6.0) -> bool:
	var t: Dictionary = MONSTER_TYPES[m["type"]]
	var acc := int(weapon().get("acc", 0)) + progression.accuracy("magic") # P1-6: magic accuracy parity
	if not guaranteed and not force_hit and rng.randi_range(1, 100) > hit_chance(acc, int(t["eva"])):
		_floater("أخطأت", m["pos"])
		return false
	m["last_hit_magic"] = true
	var crit_chance := 5 + (10 if String(TOMES.get(tome_id, TOMES["tome_ember"])["element"]) == "ash" else 0)
	var crit := rng.randi_range(1, 100) <= crit_chance
	var dmg_f := raw * _st_element_mult(elem, String(m.get("element", "ash"))) * 50.0 / (50.0 + float(t["def"]) * 0.7) * rng.randf_range(0.9, 1.1)
	if crit:
		dmg_f *= 1.5
	var dmg := maxi(1, int(round(dmg_f)))
	if elem == "void" and int(m["shield"]) > 0:
		var strip := maxi(1, int(round(float(m["shield"]) * 0.08)))
		m["shield"] = maxi(0, int(m["shield"]) - strip)
		_floater("محو الدرع -%d" % strip, m["pos"], Color("#8C7AB8"))
	play_sfx("hit", true)
	var was_alive: bool = m["alive"]
	if int(m["shield"]) > 0 and not guaranteed:
		_floater("%d (درع)" % dmg, m["pos"], Color("#8A8D93"))
	else:
		_apply_damage(m, dmg, crit)
		_st_apply_element_monster(m, elem, buildup * (2.0 if crit else 1.0), float(dmg))
	_gain_meter(meter_gain)
	if tome_id != "":
		var xp := int(TOMES[tome_id]["xp"])
		if was_alive and not m["alive"]:
			xp = int(round(float(xp) * 1.5))
		_gain_xp("magic", xp)
	return true


func _st_apply_element_monster(m: Dictionary, elem: String, buildup: float, hit_dmg: float) -> void:
	if elem == "ash" or not m["alive"]:
		return
	m["elem_idle"] = 0.0
	var b: Dictionary = m.get("elem_buildup", {})
	b[elem] = float(b.get(elem, 0.0)) + buildup
	m["elem_buildup"] = b
	if float(b[elem]) < 100.0:
		return
	b[elem] = 0.0
	var st: Dictionary = m.get("elem_status", {})
	var dur_mult := 1.25 if _st_perk(30, "a") else 1.0
	match elem:
		"ember":
			st["burn"] = 3.0 * dur_mult
			st["burn_dmg"] = hit_dmg * 0.15
			st["burn_tick"] = 0.0
			_floater("حرق!", m["pos"], Color("#E86A2C"))
		"shadow":
			st["blind"] = 3.0 * dur_mult
			_floater("عمى!", m["pos"], Color("#6A4A8C"))
		"poison":
			m["poison_stacks"] = mini(5, int(m["poison_stacks"]) + 1)
			m["poison_timer"] = 6.0 * dur_mult
			m["poison_tick_dmg"] = hit_dmg * 0.08 * float(m["poison_stacks"])
			_floater("سمّ ×%d" % int(m["poison_stacks"]), m["pos"], Color("#7FB069"))
		"heat":
			st["exhaust"] = 4.0 * dur_mult
			_floater("إنهاك!", m["pos"], Color("#F2B544"))
		"frost":
			st["freeze"] = 1.2 * dur_mult
			_floater("تجمّد!", m["pos"], Color("#5E8CA8"))
		"lightning":
			st["shock"] = 0.4
			m["stun"] = maxf(float(m["stun"]), 0.4)
			_floater("صعقة!", m["pos"], Color("#F2E28A"))
			var chained := 0
			for other in monsters:
				if chained >= 2:
					break
				if other != m and other["alive"] and m["pos"].distance_to(other["pos"]) <= 160.0:
					other["last_hit_magic"] = true
					_apply_damage(other, maxi(1, int(round(hit_dmg * 0.5))))
					_floater("برق متسلسل", other["pos"], Color("#F2E28A"))
					chained += 1
		"void":
			_floater("محو!", m["pos"], Color("#8C7AB8"))
	m["elem_status"] = st


func _st_status_tick(m: Dictionary, delta: float) -> float:
	# returns AI delta scaled by exhaust/chill; 0 while frozen
	var st: Dictionary = m.get("elem_status", {})
	m["elem_idle"] = float(m.get("elem_idle", 99.0)) + delta
	if float(m["elem_idle"]) > 3.0:
		var b: Dictionary = m.get("elem_buildup", {})
		for k in b:
			b[k] = maxf(0.0, float(b[k]) - 8.0 * delta)
		m["elem_buildup"] = b
	if float(st.get("burn", 0.0)) > 0.0:
		st["burn"] = float(st["burn"]) - delta
		st["burn_tick"] = float(st.get("burn_tick", 0.0)) + delta
		if float(st["burn_tick"]) >= 1.0:
			st["burn_tick"] = 0.0
			m["last_hit_magic"] = true
			_apply_damage(m, maxi(1, int(round(float(st.get("burn_dmg", 1.0))))))
			if not m["alive"]:
				m["elem_status"] = st
				return 0.0
	for k in ["blind", "exhaust", "freeze", "shock"]:
		if float(st.get(k, 0.0)) > 0.0:
			st[k] = float(st[k]) - delta
	m["elem_status"] = st
	if float(st.get("freeze", 0.0)) > 0.0:
		return 0.0
	var factor := 1.0
	if float(st.get("exhaust", 0.0)) > 0.0:
		factor *= 0.7
	if float(m.get("elem_buildup", {}).get("frost", 0.0)) >= 50.0:
		factor *= 0.6 # chill
	return delta * factor


func _st_monster_tome_drop(m: Dictionary) -> void:
	var caster_tomes := {"blower": "tome_ember", "ayn_alzill": "tome_shadow", "difdaa_alatma": "tome_poison",
		"heat_blower": "tome_heat", "ice_sculptor": "tome_frost", "shahid_alhibr": "tome_lightning", "hamsa_saghira": "tome_void"}
	var elites := {"haris_alsitar": "tome_shadow", "wahsh_altin": "tome_poison", "bone_camel": "tome_heat",
		"iron_bear": "tome_frost", "haris_alarchive": "tome_lightning", "haris_alfaragh": "tome_void", "haris_albawwar": "tome_void"}
	var typ := String(m["type"])
	if elites.has(typ):
		progression.add_item(elites[typ], 5)
		_popup("+٥ %s" % _item_name(elites[typ]))
	elif caster_tomes.has(typ) and rng.randf() < 0.25:
		var n := rng.randi_range(1, 3)
		progression.add_item(caster_tomes[typ], n)
		_popup("+%d %s" % [n, _item_name(caster_tomes[typ])])


func _st_boss_loot(key: String, first: bool) -> void:
	var td_before: Dictionary = progression.inventory.duplicate()
	var table := {
		"bridge": ["wpn_staff_ember", "tome_ember", 0.0, 0.10, 180],
		"nassaj": ["wpn_staff_shadow", "tome_shadow", 0.25, 0.10, 450],
		"ghawwas": ["wpn_staff_poison", "tome_poison", 0.0, 0.10, 700],
		"marid": ["wpn_staff_heat", "tome_heat", 0.25, 0.10, 900],
		"banna": ["wpn_staff_frost", "tome_frost", 0.0, 0.10, 1100],
		"katib": ["wpn_staff_lightning", "tome_lightning", 0.25, 0.10, 1500],
		"seventh": ["wpn_staff_void", "tome_void", 0.0, 0.10, 2000],
		"rootheart": ["wpn_staff_root", "tome_void", 1.0, 0.25, 2500],
	}
	if not table.has(key):
		_lair_boss_loot(key, first)
		return
	var row: Array = table[key]
	progression.add_item(row[1], 20 if first else 10)
	var chance := float(row[2]) if first else float(row[3])
	if rng.randf() < chance:
		if progression.count(row[0]) == 0:
			progression.add_item(row[0], 1)
			_popup("حصلتَ على %s!" % WEAPONS[row[0]]["name_ar"])
		else:
			progression.add_item("seal_fals", int(row[4]))
			_popup("عصا مكررة — تحوّلت إلى أختام.")
	_td_convert_gains(td_before, progression.player_pos + hero_facing * 130.0)
	_lair_boss_loot(key, first) # direct to inventory, after ground-drop conversion


func _st_bind_tome(elem: String, quiet := false) -> bool:
	if not ST_TOME_RECIPES.has(elem):
		return false
	var recipe: Dictionary = ST_TOME_RECIPES[elem]
	var cost := _st_recipe_cost(recipe["mats"])
	if not _st_pay(cost):
		if not quiet:
			_update_hud("مواد النسج ناقصة: %s" % _st_cost_text(cost))
		return false
	var amount := int(recipe["yield"]) + _st_bind_yield_bonus()
	progression.add_item(recipe["tome"], amount)
	_qst_event("craft", String(recipe["tome"]), 1)
	progression.equipped_tome = recipe["tome"]
	play_sfx("craft")
	_gain_xp("spellbinding", int(recipe["xp"]))
	_update_hud("نسجتَ %d × %s." % [amount, _item_name(recipe["tome"])])
	autosave()
	return true


func _st_craft_staff(elem: String) -> bool:
	if not ST_STAFF_RECIPES.has(elem):
		return false
	var recipe: Dictionary = ST_STAFF_RECIPES[elem]
	if progression.count(recipe["staff"]) > 0:
		_update_hud("عندك %s من قبل." % WEAPONS[recipe["staff"]]["name_ar"])
		return false
	var cost := _st_recipe_cost(recipe["mats"])
	if not _st_pay(cost):
		_update_hud("مواد العصا ناقصة: %s" % _st_cost_text(cost))
		return false
	progression.add_item(recipe["staff"], 1)
	progression.equipped_weapon = recipe["staff"]
	play_sfx("craft")
	_gain_xp("carving", int(recipe["xp"]))
	_update_hud("صنعتَ %s! حمّل كتاب %s واضغط هجومًا مطولًا." % [WEAPONS[recipe["staff"]]["name_ar"], ST_ELEMENT_AR[elem]])
	autosave()
	return true


func _st_open_craft(region_id: String) -> void:
	var elem := String(ST_REGION_ELEMENT.get(region_id, "ash"))
	var staff_recipe: Dictionary = ST_STAFF_RECIPES[elem]
	var tome_recipe: Dictionary = ST_TOME_RECIPES[elem]
	_vs_open_service("عصا وكتب — %s" % ST_ELEMENT_AR[elem],
		"العصا سلاح، والكتاب وقود: كل إلقاء يحرق كتابًا إلا إن حُفظت الصفحة.\nمطابقة العنصر: ضرر +٢٠٪ وحفظ أكثر.\nسحر: مستوى %d · كتبك: %d" % [progression.skill_level("magic"), _st_total_tomes()],
		[
			["صنع %s: %s" % [WEAPONS[staff_recipe["staff"]]["name_ar"], _st_cost_text(_st_recipe_cost(staff_recipe["mats"]))], func() -> void: _st_craft_staff(elem); _st_open_craft(region_id)],
			["نسج %s ×%d: %s" % [_item_name(tome_recipe["tome"]), int(tome_recipe["yield"]) + _st_bind_yield_bonus(), _st_cost_text(_st_recipe_cost(tome_recipe["mats"]))], func() -> void: _st_bind_tome(elem); _st_open_craft(region_id)],
			["نسج كتاب الرماد ×%d" % (5 + _st_bind_yield_bonus()), func() -> void: _st_bind_tome("ash"); _st_open_craft(region_id)],
			["نسج كتاب الجمر ×%d" % (5 + _st_bind_yield_bonus()), func() -> void: _st_bind_tome("ember"); _st_open_craft(region_id)],
			["اختر كتاب الوقود...", func() -> void: _vs_close_service(); _st_open_tome_picker()],
		])


func _p2_on_kill(m: Dictionary, seals: int) -> int:
	# returns bonus seals; gem drops + pet loyalty
	var bonus := 0
	if progression.active_pet == "pet_ash_pup":
		bonus = int(round(float(seals) * 0.10))
	if progression.active_pet != "":
		var pet := progression.active_pet
		progression.pet_loyalty[pet] = clampi(int(progression.pet_loyalty.get(pet, 0)) + 2, 0, 500)
	if rng.randf() < 0.08:
		var gem_by_elem := {"ember": "gem_ember", "shadow": "gem_shadow", "poison": "gem_copper", "heat": "gem_mirage", "frost": "gem_frost", "lightning": "gem_storm", "void": "gem_void", "ash": "gem_ember"}
		var gem := String(gem_by_elem.get(String(m.get("element", "ash")), "gem_ember"))
		progression.add_item(gem, 1)
		_popup("جوهرة: %s!" % String(P2_GEMS[gem]["name_ar"]))
	return bonus


func _fr_damage_warden(key: String, raw: float, guaranteed := false) -> bool:
	var b: Dictionary = fr_wardens.get(key, {})
	if b.is_empty() or not b.get("alive", false):
		return false
	var def: Dictionary = FR_WARDENS[key]
	if int(b["shield"]) > 0 and not guaranteed and float(b["stagger"]) <= 0.0:
		_floater("درع الحارس يصدّ الضربة — اكشف ضعفه", b["pos"], Color("#8A8D93"))
		return true
	var mult = 2.0 if float(b["stagger"]) > 0.0 else 1.0
	var dmg = mitigate(raw * mult, int(def["def"]))
	b["hp"] = int(b["hp"]) - dmg
	b["flash"] = 0.15
	_floater(str(dmg), b["pos"], Color("#F2B544"))
	_gain_meter(8.0)
	var frac = float(b["hp"]) / float(maxi(1, int(b["max_hp"])))
	var new_phase = 3 if frac <= 0.33 else (2 if frac <= 0.66 else 1)
	if new_phase > int(b["phase"]) and int(b["hp"]) > 0:
		_boss_say(key, "phase_ar")
	b["phase"] = new_phase
	if int(b["hp"]) <= 0:
		_fr_kill_warden(key)
	return true


func _fr_kill_warden(key: String) -> void:
	narrative.record_boss_kill(String(FR_WARDENS[key]["id"]), hero_class()) # N01
	_qst_event("kill", "boss:" + key, 1) # P2-6 boss quest
	_p24_on_boss_defeated(String(FR_WARDENS[key]["id"])) # P2-4 boss echo task
	call_deferred("_p27_fight_end", key) # P2-7 boss log
	var b: Dictionary = fr_wardens[key]
	var def: Dictionary = FR_WARDENS[key]
	b["alive"] = false
	_p17_sync_warden(key) # P1-7 death frame remains as the fallen warden
	_fx_boss_death_seq(b["spr"], String(def["file"])) # A03 death_1->2->3 (v04 via _tex)
	var first: bool = not (String(def["id"]) in progression.defeated_bosses)
	if first:
		progression.defeated_bosses.append(String(def["id"]))
	progression.mx2_warden_echo_ready[key] = false
	var seals = int(def["seals"]) if first else int(round(float(def["seals"]) * 0.85))
	progression.add_item("seal_fals", seals)
	_lair_boss_loot(key, first)
	_gain_combat_xp(int(def["xp"]) if first else int(round(float(def["xp"]) * 0.6)))
	play_sfx("shard_pickup")
	_boss_say(key, "defeat_ar", "+%s" % ProgressionData.format_seals_ar(seals))
	_popup("سقط %s! +%s" % [def["name_ar"], ProgressionData.format_seals_ar(seals)])
	fr_warden_active = ""
	boss_bar.visible = false; boss_bar_bg.visible = false; boss_name_label.visible = false
	autosave()


func _fr_attack_warden(w: Dictionary) -> bool:
	if fr_warden_active == "":
		return false
	var b: Dictionary = fr_wardens[fr_warden_active]
	if not b.get("alive", false):
		return false
	var to: Vector2 = b["pos"] - progression.player_pos
	if to.length() > float(w["reach"]) + 42.0:
		return false
	if to.length() > 6.0 and rad_to_deg(absf(hero_facing.angle_to(to.normalized()))) > ATTACK_ARC_DEG / 2.0:
		return false
	if not force_hit and rng.randi_range(1, 100) > hit_chance(progression.accuracy() + int(w["acc"]), 18):
		_floater("أخطأت", b["pos"])
		return true
	return _fr_damage_warden(fr_warden_active, float(hero_damage()) * rng.randf_range(0.9, 1.1))


func _fr_heavy_warden() -> void:
	if fr_warden_active == "":
		return
	var b: Dictionary = fr_wardens[fr_warden_active]
	if b.get("alive", false) and progression.player_pos.distance_to(b["pos"]) <= 110.0:
		b["shield"] = 0
		b["stagger"] = maxf(float(b["stagger"]), 1.0)
		_fr_damage_warden(fr_warden_active, float(hero_damage()) * 2.5, true)


func _fr_end_event(completed: bool) -> void:
	if fr_event.is_empty():
		return
	var id = String(fr_event["id"])
	var companion = fr_event.get("companion")
	if companion != null and is_instance_valid(companion):
		(companion as Node).queue_free()
	progression.ev_cooldowns[id] = int(Time.get_unix_time_from_system()) + int(FR_EVENT_DEFS[id]["cooldown"])
	fr_event = {}
	fr_event_timer = rng.randf_range(45.0, 90.0)
	if fr_event_banner: fr_event_banner.visible = false
	if fr_event_marker: fr_event_marker.visible = false
	if completed:
		autosave()


func _fr_event_reward(seals: int, item := "", amount := 0, flag := "") -> void:
	if flag in ["traveler_healed", "traveler_carried", "caravan_escorted", "pet_rescued", "guardian_offer"]:
		_fr_rep(2, 0, "kind"); narrative.record_helped(flag) # N01
	elif flag in ["caravan_robbed", "guardian_fight", "duel_won"]: _fr_rep(-1, 2, "robbed" if flag == "caravan_robbed" else "feared")
	elif flag in ["ambush_listened", "meteor_listened", "secret_bought"]: _fr_rep(0, 1, "whispered")
	# P1-3: scale by region index; downgrade void/storm-tier items in starter regions.
	if not fr_event.is_empty():
		var p13_idx := _p13_region_index(String(fr_event.get("region", "valley")))
		seals = _p13_scaled_seals(seals, p13_idx) if seals > 0 else seals
		if item != "":
			item = _p13_reward_item(item, p13_idx)
	progression.add_item("seal_fals", seals)
	if item != "":
		progression.add_item(item, amount)
	if flag != "":
		progression.ev_flags[flag] = true
	_update_hud("انتهى الحدث: +%d فلسًا%s" % [seals, (" و" + _item_name(item)) if item != "" else ""])
	_vs_close_service()
	_fr_end_event(true)


func _p13_region_index(region: String) -> int:
	match region:
		"hub", "valley": return 0
		"forest": return 1
		"marsh", "reed": return 2
		"desert", "salt": return 3
		"heights", "anvil": return 4
		"ruins", "drowned", "canyon": return 5
		"throne", "balcony", "nebula": return 6
		"waste": return 7
	return 0


func _p13_scaled_seals(base: int, idx: int) -> int:
	# Starter cap: base table max is 140, under ~10 minutes of starter mob income.
	return mini(750, int(round(float(base) * (1.0 + 0.6 * float(idx)))))


func _p13_reward_item(item: String, idx: int) -> String:
	# Block void/storm-tier (and other late) items in starter regions: downgrade, never grant.
	if item in ["gem_void", "mat_void_iron", "mat_void_wood"] and idx < 5: return "mat_warm_ash"
	if item == "mat_void_thread" and idx < 5: return "mat_smoke_thread"
	if item == "tome_void" and idx < 5: return "tome_ember"
	if item in ["gem_storm", "mat_storm_ore", "mat_lightning_scale"] and idx < 4: return "gem_ember"
	if item == "gem_shadow" and idx < 2: return "mat_smoke_thread"
	if item == "mat_mirror_crystal" and idx < 1: return "mat_warm_ash"
	return item


func _p13_pool(idx: int) -> Array:
	match idx:
		0: return ["crawler", "dancer", "blower"]
		1: return ["ayn_alzill", "nasij_saghir", "difdaa_alatma"]
		2: return ["ghatis_saghir", "saratan_alnuhas", "sayyad_alqasab"]
		3: return ["sand_crawler", "shade_thief", "heat_blower"]
		4: return ["frost_wolf", "foundry_guard", "ice_sculptor"]
		5: return ["shahid_alhibr", "kalb_alahd", "thuban_albarq"]
		6: return ["zill_al_arsh", "hamsa_saghira", "haris_alfaragh"]
		_: return ["ramad_mashi", "jidhr_jai", "haris_albawwar"]


func _p13_spawn_wave(count: int, elite_last := false) -> void:
	var idx := _p13_region_index(String(fr_event.get("region", "valley")))
	var pool := _p13_pool(idx)
	var center: Vector2 = fr_event["pos"]
	for i in range(count):
		var type_id := String(pool[i % pool.size()])
		if elite_last and i == count - 1:
			type_id = String(pool[pool.size() - 1])
		var ang := TAU * float(i) / float(maxi(1, count))
		_add_monster(type_id, center + Vector2(cos(ang), sin(ang)) * 110.0)
		var m: Dictionary = monsters[monsters.size() - 1]
		m["event_id"] = String(fr_event["id"])
		if elite_last and i == count - 1:
			m["elite"] = true
			m["hp"] = int(round(float(m["hp"]) * 2.2))
			m["max_hp"] = m["hp"]
			_floater("خصم نخبة!", m["pos"], Color("#E8C86A"))
		fr_event["monsters"].append(m)
	_fr_refresh_active(true)


func _p13_target(dist: float) -> Vector2:
	var ang := rng.randf() * TAU
	var pos: Vector2 = fr_event["pos"] + Vector2(cos(ang), sin(ang)) * dist
	pos.x = clampf(pos.x, WORLD.position.x + 80.0, WORLD.position.x + WORLD.size.x - 80.0)
	pos.y = clampf(pos.y, WORLD.position.y + 80.0, WORLD.position.y + WORLD.size.y - 80.0)
	return pos


func _p13_start(kind: String, label: String, opts := {}) -> void:
	var row: Array = P13_REWARD_TABLE[String(fr_event["id"])]
	var obj := {"kind": kind, "label": label, "target": fr_event["pos"], "radius": 90.0,
		"time_left": 0.0, "duration": 0.0, "progress": 0.0, "phase": 1, "hazard_tick": 0.0,
		"reward_seals": int(opts.get("seals", row[0])), "reward_item": String(opts.get("item", row[1])),
		"reward_amount": int(opts.get("amount", row[2])), "reward_flag": String(opts.get("flag", row[3]))}
	for k in opts:
		if k not in ["seals", "item", "amount", "flag"]:
			obj[k] = opts[k]
	fr_event["objective"] = obj
	fr_event["started"] = true
	fr_event["timer"] = maxf(float(fr_event["timer"]), float(obj["time_left"]) + 60.0)
	if fr_event_banner:
		fr_event_banner.text = "هدف الحدث: %s" % label
		fr_event_banner.visible = true
	if fr_event_marker:
		fr_event_marker.text = "حدث: %s" % label
		fr_event_marker.visible = true
	_vs_close_service()
	_update_hud(label)


func _p13_companion(sprite_path: String, scale2 := 1.4) -> void:
	var spr := _sprite(sprite_path, fr_event["pos"] - Vector2(32, 80), scale2, 3900)
	fr_event["companion"] = spr
	fr_event["objective"]["companion_pos"] = fr_event["pos"]


func _p13_complete() -> void:
	var obj: Dictionary = fr_event.get("objective", {})
	if obj.is_empty():
		return
	_fr_event_reward(int(obj["reward_seals"]), String(obj["reward_item"]), int(obj["reward_amount"]), String(obj["reward_flag"]))


func _p13_fail(msg: String) -> void:
	_update_hud(msg)
	_fr_end_event(false)


func _fr_open_event() -> void:
	if fr_event.is_empty():
		return
	var id = String(fr_event["id"])
	var def: Dictionary = FR_EVENT_DEFS[id]
	var acts: Array = []
	match id:
		"whisper_ambush":
			acts = [
				["قاتل الكمين (موجتان)", func() -> void:
					_p13_start("kill", "اكسر الكمين: موجتان من الظلال!", {"waves_left": 1, "wave_size": 3})
					_p13_spawn_wave(3)],
				["ادفع ١٥٠ فلسًا واعبر الطريق", func() -> void:
					if progression.count("seal_fals") >= 150:
						progression.add_item("seal_fals", -150)
						_p13_start("travel", "اعبر إلى العلامة قبل أن يغيّروا رأيهم.", {"target": _p13_target(650.0), "time_left": 90.0, "seals": 0, "item": "mat_warm_ash", "amount": 2, "flag": "ambush_paid"})
					else:
						_update_hud("أختامك لا تكفي.")],
				["أصغِ إلى الهمس في الدائرة", func() -> void:
					_p13_start("zone", "ابقَ في دائرة الهمس وأصغِ.", {"duration": 12.0, "time_left": 60.0, "seals": 50, "item": "mat_whisper_page", "amount": 1, "flag": "ambush_listened"})],
			]
		"caravan":
			acts = [
				["رافقهم إلى الطريق (مرافقة مؤقّتة)", func() -> void:
					_p13_start("escort", "رافق القافلة إلى العلامة في الوقت.", {"target": _p13_target(800.0), "time_left": 120.0})
					_p13_companion("res://assets/sprites/btv_mount_bone_camel_idle_v04.png", 1.2)
					_p13_spawn_wave(2)],
				["تاجر ثم رافقهم مسافة قصيرة", func() -> void:
					_p13_start("escort", "رافق القافلة مسافة قصيرة.", {"target": _p13_target(450.0), "time_left": 90.0, "seals": 70, "item": "item_potion", "amount": 2, "flag": "caravan_traded"})
					_p13_companion("res://assets/sprites/btv_mount_bone_camel_idle_v04.png", 1.2)],
				["اسلبهم (قاتل الحرّاس، سمعة سيئة)", func() -> void:
					_p13_start("kill", "حرّاس القافلة يقاتلون!", {"seals": 140, "item": "", "amount": 0, "flag": "caravan_robbed"})
					_p13_spawn_wave(3, true)],
			]
		"veil_meteor":
			acts = [
				["عدّن قلب الشهاب (ابقَ في الحفرة)", func() -> void:
					_p13_start("zone", "عدّن في حفرة الشهاب واحذر حرارتها.", {"duration": 14.0, "time_left": 75.0, "radius": 110.0})
					_p13_spawn_wave(2)],
				["أطفئه ثم اجمع بقاياه", func() -> void:
					_p13_start("zone", "أطفئ الشهاب بالبقاء قرب حفرته.", {"duration": 10.0, "time_left": 60.0, "radius": 130.0, "seals": 90, "item": "gem_ember", "amount": 1, "flag": "meteor_quenched"})],
				["أصغِ إلى طنينه في الدائرة", func() -> void:
					_p13_start("zone", "أصغِ إلى طنين الشهاب.", {"duration": 10.0, "time_left": 60.0, "seals": 50, "item": "tome_void", "amount": 1, "flag": "meteor_listened"})],
			]
		"wounded_traveler":
			acts = [
				["احمله نحو أقرب مقام (مرافقة)", func() -> void:
					_p13_start("escort", "أوصل المسافر الجريح إلى العلامة.", {"target": _p13_target(700.0), "time_left": 120.0})
					_p13_companion("res://assets/sprites/btv_npc_barbur_idle_v04.png")],
				["عالجه بجرعة ثم رافقه", func() -> void:
					if progression.count("item_potion") > 0:
						progression.add_item("item_potion", -1)
						_p13_start("escort", "المسافر يمشي معك إلى العلامة.", {"target": _p13_target(500.0), "time_left": 90.0, "seals": 110, "flag": "traveler_healed"})
						_p13_companion("res://assets/sprites/btv_npc_barbur_idle_v04.png")
					else:
						_update_hud("لا جرعة معك.")],
				["اتركه وامضِ", func() -> void: _vs_close_service(); _fr_end_event(false)],
			]
		"veil_tear":
			acts = [
				["اختم التمزّق (اصمد في الدائرة)", func() -> void:
					_p13_start("zone", "اصمد عند التمزّق حتى ينختم.", {"duration": 16.0, "time_left": 75.0, "radius": 120.0})
					_p13_spawn_wave(3)],
				["غذّه بكتاب وقود واصمد", func() -> void:
					if progression.count(progression.equipped_tome) > 0:
						progression.add_item(progression.equipped_tome, -1)
						meter = 100.0
						_p13_start("zone", "التمزّق يلتهم الوقود… اصمد.", {"duration": 10.0, "time_left": 60.0, "seals": 70, "item": "", "amount": 0, "flag": "tear_fed"})
					else:
						_update_hud("لا كتاب وقود معك.")],
				["ابتعد عنه", func() -> void: _vs_close_service(); _fr_end_event(false)],
			]
		"puzzle_shrine":
			acts = [
				["الهمس (قف في دائرة المزار)", func() -> void:
					var reg = String(fr_event.get("region", "hub"))
					if int(progression.ev_puzzle_xp.get(reg, 0)) < 3:
						progression.ev_puzzle_xp[reg] = int(progression.ev_puzzle_xp.get(reg, 0)) + 1
						_gain_xp("magic", 120)
					_p13_start("zone", "المزار يختبرك: ابقَ في الدائرة.", {"duration": 10.0, "time_left": 60.0})
					_p13_spawn_wave(2)],
				["الريح", func() -> void:
					_p13_start("kill", "إجابة خاطئة! المزار يستدعي حرّاسه.", {"seals": 40, "item": "", "amount": 0, "flag": "puzzle_wrong"})
					_p13_spawn_wave(2)],
				["الظلّ", func() -> void:
					_p13_start("kill", "إجابة خاطئة! المزار يستدعي حرّاسه.", {"seals": 40, "item": "", "amount": 0, "flag": "puzzle_wrong"})
					_p13_spawn_wave(2)],
			]
		"honor_duel":
			acts = [
				["بارزه بشرف (عدوّ حقيقي)", func() -> void:
					_p13_start("kill", "المبارزة بدأت! اهزم المبارز.")
					_p13_spawn_wave(1, true)],
				["راهن ١٠٠ فلس وبارزه", func() -> void:
					if progression.count("seal_fals") >= 100:
						progression.add_item("seal_fals", -100)
						_p13_start("kill", "الرهان قائم! اهزم المبارز.", {"seals": 200})
						_p13_spawn_wave(1, true)
					else:
						_update_hud("أختامك لا تكفي للرهان.")],
				["اعتذر وامضِ", func() -> void: _vs_close_service(); _fr_end_event(false)],
			]
		"treasure_guardian":
			acts = [
				["قاتل الحارس وافتح الصندوق", func() -> void:
					_p13_start("cache", "اهزم حارس الكنز ثم افتح الصندوق.")
					_p13_spawn_wave(1, true)],
				["قدّم له مواد وانتظر إذنه", func() -> void:
					_p13_start("zone", "انتظر قرب الحارس حتى يقبل العرض.", {"duration": 12.0, "time_left": 60.0, "seals": 90, "item": "mat_mirror_crystal", "amount": 2, "flag": "guardian_offer"})],
				["علّم المكان وعد إليه", func() -> void:
					_p13_start("travel", "علّم المكان عند العلامة وعد.", {"target": _p13_target(500.0), "time_left": 90.0, "seals": 30, "item": "", "amount": 0, "flag": "guardian_marked"})],
			]
		"monster_migration":
			acts = [
				["اصطد القطيع", func() -> void:
					_p13_start("kill", "اصطد قطيع الهجرة!", {"waves_left": 1, "wave_size": 3})
					_p13_spawn_wave(3)],
				["اتبعهم إلى السرّ", func() -> void:
					_p13_start("travel", "اتبع أثر القطيع إلى العلامة.", {"target": _p13_target(850.0), "time_left": 110.0, "seals": 90, "item": "gem_shadow", "amount": 1, "flag": "migration_followed"})],
				["دعهم يعبرون وراقب من بعيد", func() -> void:
					_p13_start("zone", "راقب عبور القطيع من الدائرة.", {"duration": 10.0, "time_left": 60.0, "radius": 160.0, "seals": 40, "item": "", "amount": 0, "flag": "migration_spared"})],
			]
		"lost_pet":
			acts = [
				["أنقذه وقُده إلى بيته", func() -> void:
					_p13_start("follow", "الجرو يتبعك: أوصله إلى العلامة.", {"target": _p13_target(700.0), "time_left": 120.0})
					_p13_companion("res://assets/sprites/btv_mount_iron_wolf_idle_v04.png", 0.9)
					_p13_spawn_wave(2)],
				["أطعمه ثم قُده", func() -> void:
					_p13_start("follow", "الجرو شبعان ويتبعك إلى العلامة.", {"target": _p13_target(500.0), "time_left": 90.0, "seals": 60, "flag": "pet_rescued"})
					_p13_companion("res://assets/sprites/btv_mount_iron_wolf_idle_v04.png", 0.9)],
				["اتركه", func() -> void: _vs_close_service(); _fr_end_event(false)],
			]
		"weather_surge":
			acts = [
				["اعبر العاصفة إلى العلامة", func() -> void:
					_p13_start("hazard", "اعبر العاصفة إلى العلامة قبل أن تشتدّ.", {"target": _p13_target(800.0), "time_left": 75.0})],
				["احتمِ في الدائرة وانتظر", func() -> void:
					_p13_start("zone", "احتمِ حتى تمرّ العاصفة.", {"duration": 14.0, "time_left": 60.0, "radius": 110.0, "seals": 50, "item": "item_potion", "amount": 1, "flag": "surge_sheltered"})],
			]
		"rare_beast":
			acts = [
				["اصطد الوحش النادر", func() -> void:
					_p13_start("kill", "الوحش النادر يقاتل بشراسة!")
					_p13_spawn_wave(1, true)],
				["اتبع أثره إلى عرينه", func() -> void:
					_p13_start("travel", "اتبع أثر الوحش النادر إلى العلامة.", {"target": _p13_target(800.0), "time_left": 110.0, "seals": 90, "item": "mat_warm_ash", "amount": 3, "flag": "rare_beast_tracked"})],
				["دعه يمضي وراقبه", func() -> void:
					_p13_start("zone", "راقب الوحش النادر من الدائرة.", {"duration": 10.0, "time_left": 60.0, "radius": 170.0, "seals": 50, "item": "", "amount": 0, "flag": "rare_beast_spared"})],
			]
		"secret_seller":
			acts = [
				["اتبع الإشاعة إلى العلامة", func() -> void:
					_p13_start("travel", "الإشاعة تقودك إلى العلامة.", {"target": _p13_target(700.0), "time_left": 110.0})],
				["اشترِ همسًا (١٠٠ فلس) واتبع أثره", func() -> void:
					if progression.count("seal_fals") >= 100:
						progression.add_item("seal_fals", -100)
						_p13_start("travel", "الهمس المشترى يقودك إلى العلامة.", {"target": _p13_target(600.0), "time_left": 100.0, "seals": 0, "amount": 2})
					else:
						_update_hud("أختامك لا تكفي.")],
				["ارفض", func() -> void: _vs_close_service(); _fr_end_event(false)],
			]
	acts.append(["تجاهل الحدث", func() -> void: _vs_close_service(); _fr_end_event(false)])
	_vs_open_service(String(def["name_ar"]), String(def["body"]), acts)


func _fr_travel_hub() -> bool:
	progression.player_pos = flame_pos + Vector2(60, 30)
	hero.position = progression.player_pos - Vector2(32, 96)
	camera.position = progression.player_pos
	region = "hub"
	_set_ambience("hub", true)
	_fr_chunk_manager(true)
	autosave()
	return true


func _fr_discovery() -> void:
	for sub in FR_SUBAREAS:
		if not (String(sub[0]) in progression.mx2_discovered) and progression.player_pos.distance_to(sub[2]) <= float(sub[3]):
			progression.mx2_discovered.append(String(sub[0]))
			_popup("اكتشفتَ: %s" % sub[1])
			play_sfx("region_title")
			autosave()


func _polish_item_icon(id: String) -> String:
	var _ip := "res://assets/sprites/btv_icon_item_%s_v04.png" % id
	if ResourceLoader.exists(_ip): return _ip
	if WEAPONS.has(id):
		return _weapon_icon_path(id)
	if id.begins_with("tome_"):
		return _tome_icon_path(id)
	var m := {"seal_fals": "seal_fals", "seal_dirham": "seal_dirham", "ember_ring": "ember_ring", "mat_incense": "incense", "food_incense_cake": "incense_cake", "covenant_tablet": "covenant_tablet", "item_potion": "potion", "item_antidote": "antidote",
		"mat_cold_iron_ore": "ore", "mat_ash_wood": "wood", "mat_darkwood": "darkwood",
		"mat_ember_heart": "shard", "mat_heat_heart": "heat_heart", "mat_foundry_heart": "foundry_heart",
		"mat_frost_iron": "frost_iron", "mat_frost_fur": "frost_fur", "mat_ice_crystal": "ice_crystal",
		"mat_glowcap": "glowcap", "mat_poison_herb": "poison_herb", "mat_shadow_silk": "shadow_silk",
		"mat_shade_cloth": "shade_cloth", "mat_salted_copper": "salted_copper", "mat_reed": "reed",
		"mat_mud_pearl": "mud_pearl", "mat_sandglass": "sandglass", "mat_storm_ore": "storm_ore",
		"mat_void_iron": "void_iron", "mat_ink_covenant": "contract_page", "mat_contract_page": "contract_page",
		"crown_void": "crown_void", "item_seal_nail": "seal_nail", "lantern_brass": "lantern",
		"lantern_brass_up": "lantern", "item_water_flask": "water_flask", "item_water_flask_big": "water_flask",
		"armor_marsh_boots": "marsh_boots", "boots_spikes": "marsh_boots", "boots_bridge_ash": "marsh_boots", "trinket_anchor_chip": "lantern", "boots_shadow_silk": "marsh_boots", "trinket_mud_pearl": "lantern", "boots_sand_hide": "marsh_boots", "trinket_foundry_heart": "lantern", "boots_drowned_wood": "marsh_boots", "trinket_contract_seal": "lantern", "boots_void_thread": "marsh_boots", "trinket_whisper_page": "lantern", "armor_rootheart": "shade_cloth", "helm_rootheart": "crown_void", "boots_waste_ash": "marsh_boots", "trinket_root_small_heart": "lantern", "helm_nebula_lantern": "crown_void", "boots_mirror_crystal": "marsh_boots", "trinket_lantern_moth": "lantern", "armor_salt_crust": "shade_cloth", "helm_salt_crown": "crown_void", "boots_salt_brine": "marsh_boots", "trinket_spark_vent": "lantern", "armor_reed_silk": "shade_cloth", "helm_reed_bell": "crown_void", "boots_reed_silk": "marsh_boots", "trinket_bell_clapper": "lantern", "armor_anvil_iron": "shade_cloth", "helm_anvil": "crown_void", "boots_anvil_chain": "marsh_boots", "trinket_chain_link": "lantern", "armor_canyon_cloth": "shade_cloth", "helm_well_scribe": "crown_void", "boots_canyon_hide": "marsh_boots", "trinket_well_token": "lantern", "helm_balcony_seat": "crown_void", "boots_balcony": "marsh_boots", "trinket_veil_cat_bell": "lantern", "armor_tide_archive": "shade_cloth", "helm_tide_judge": "crown_void", "boots_tide_ink": "marsh_boots", "trinket_tide_rod": "lantern",
		"gem_ember": "pristine_gem", "gem_shadow": "mythic_gem", "gem_copper": "pristine_gem",
		"gem_mirage": "pristine_gem", "gem_frost": "pristine_gem", "gem_storm": "mythic_gem",
		"gem_void": "mythic_gem", "item_enchant_protection": "shrine", "item_tower_key": "shard_covenant",
		"item_tower_map": "map", "item_archive_key": "shard_covenant", "bundle_mage": "lightning_tome"}
	var jm := {"seal_fals": "btv_jinn_fals", "seal_dirham": "btv_jinn_seal_dirham", "ember_ring": "btv_jinn_ember_ring", "mat_incense": "btv_jinn_incense_burner", "food_incense_cake": "btv_jinn_incense_stall", "covenant_tablet": "btv_jinn_covenant_tablet"}
	if jm.has(id):
		return "res://assets/sprites/%s.png" % String(jm[id])
	if m.has(id):
		return "res://assets/sprites/btv_icon_%s_v01.png" % String(m[id])
	if id.begins_with("fish_"):
		return "res://assets/sprites/btv_icon_fish_copper_v01.png" if "copper" in id else "res://assets/sprites/btv_icon_fish_raw_v01.png"
	if id.begins_with("food_"):
		return "res://assets/sprites/btv_icon_fish_cooked_v01.png"
	if id.begins_with("armor_") or id.begins_with("helm_"):
		return "res://assets/sprites/btv_icon_perk_defence_v01.png"
	if id.begins_with("mat_"):
		return "res://assets/sprites/btv_icon_ore_v01.png"
	return "res://assets/sprites/btv_icon_inventory_v01.png"


# ---------- P1-1 real inventory ----------
func _inv_all_ids() -> Array:
	var ids: Array = []
	for id in ITEM_AR:
		ids.append(id)
	for id in WEAPONS:
		ids.append(id)
	for id in INV_EXTRA_AR:
		ids.append(id)
	return ids


func _inv_name(id: String) -> String:
	if id == "seal_shards":
		return _tr("شظايا الختم", "Seal Shards")
	if WEAPONS.has(id):
		return String(_locf(WEAPONS[id], "name_ar"))
	if ITEM_AR.has(id):
		return String(_item_name(id))
	return String(INV_EXTRA_AR.get(id, id))


func _inv_slot(id: String) -> String:
	if WEAPONS.has(id):
		return "weapon"
	if TOMES.has(id):
		return "tome"
	return progression.gear_slot(id)


func _inv_category(id: String) -> String:
	if WEAPONS.has(id):
		return "weapons"
	if progression.gear_slot(id) != "":
		return "gear"
	if id.begins_with("food_") or id in ["item_potion", "item_antidote", "item_water_flask", "item_water_flask_big", "item_pet_food", "food_incense_cake"]:
		return "consumables"
	if id.begins_with("mat_") or id.begins_with("fish_") or id in ["scrap_copper", "chain_cold", "seal_fals", "seal_dirham", "ember_ring", "mat_incense"]:
		return "materials"
	return "special"


func _inv_power(id: String) -> int:
	if WEAPONS.has(id):
		return int(WEAPONS[id]["dmg"]) + int(progression.upgrades.get(id, 0)) * 2
	if TOMES.has(id):
		return int(TOMES[id]["power"])
	if progression.gear_slot(id) != "":
		return progression.gear_defence(id)
	return 0


func _inv_json_entry(id: String) -> Dictionary:
	# P1-2 lore lands in narrative_data.json; read it when present so the
	# detail pane upgrades automatically. Legacy JSON ids remapped here.
	var aliases := {"lantern_brass": "item_brass_lantern", "wpn_cold_hammer": "item_cold_iron_hammer",
		"fish_memory": "item_rare_fish_memory"}
	for e in narrative_json.get("item_descriptions", []):
		if e is Dictionary and String(e.get("id", "")) in [id, String(aliases.get(id, ""))]:
			return e
	return {}


func _inv_source(id: String) -> String:
	if has_method("_item_source"):
		var js: String = _item_source(id)
		if js.strip_edges() != "":
			return js
	var e := _inv_json_entry(id)
	if String(e.get("source_ar", "")).strip_edges() != "":
		return String(e["source_ar"])
	if id == "seal_shards":
		return "من ملوك الممالك الستّ، بأي ترتيب."
	if WEAPONS.has(id):
		return "يُصنع أو يُغنم في الممالك، ويُرقّى عند الحدّاد قَطِير."
	if progression.gear_slot(id) != "":
		return "غنيمة ملوك وحرّاس، أو صناعة حدّادين في المدن."
	if id.begins_with("tome_"):
		return "يُنسج من مواد المنطقة أو يُشترى من التجار."
	if id.begins_with("fish_"):
		return "يُصاد من مياه الممالك."
	if id.begins_with("food_"):
		return "يُطبخ عند اللهب الأزرق أو نيران المدن."
	if id.begins_with("gem_"):
		return "من برج الحِجاب وحرّاس الأقاليم."
	if id.begins_with("tool_"):
		return "أداة حرفة تُشترى أو تُصنع عند الحدّاد."
	if id.begins_with("mat_"):
		return "يُجمع من أرض الممالك ووحوشها."
	return "يُوجد في أرض المَارِج، بين الغنائم والتجار والأسرار."


func _inv_description(id: String) -> String:
	if has_method("_item_description"):
		var jd: String = _item_description(id)
		if jd.strip_edges() != "":
			return jd
	var e := _inv_json_entry(id)
	if String(e.get("description_ar", "")).strip_edges() != "":
		return String(e["description_ar"])
	var name_ar := _inv_name(id)
	if id == "seal_shards":
		return "قطع من الختم الذي كان يحرس الحِجاب. ثلاث منها تفتح باب العرش، وكل واحدة تحمل وعدًا كان فخًّا."
	if WEAPONS.has(id):
		var w: Dictionary = WEAPONS[id]
		var kind: String = {"blunt": "سلاح ثقيل يكسر الدروع ويُذهل", "slashing": "نصل يفتح جروحًا تنزف",
			"piercing": "سلاح دقيق يبحث عن الثغرات", "magic": "عصا تحمل نار الجنّ بلا دخان"}.get(String(w["type"]), "سلاح")
		return "%s. %s، صُنع ليُمسك بيد حدّاد في عالم لا يعرف الحديد البارد." % [name_ar, kind]
	match _inv_category(id):
		"gear":
			return "%s. عتاد يلبسه الحدّاد في خانة واحدة، فاختر ما يناسب الطريق لا ما يثقل الحقيبة." % name_ar
		"consumables":
			return "%s. زاد الطريق في أرض المَارِج؛ يُستهلك عند الحاجة ويُعوَّض من الصيد والطبخ والتجار." % name_ar
		"materials":
			return "%s. مادة خام من عالم الجنّ، تنتظر يد حدّاد تحوّلها إلى سلاح أو درع أو كتاب." % name_ar
		_:
			return "%s. شيء من أرض المَارِج يحمل أثر أصحابه، وينفع من يعرف متى يستعمله." % name_ar


func _inv_stats_text(id: String) -> String:
	var parts: Array = []
	if WEAPONS.has(id):
		var w: Dictionary = WEAPONS[id]
		parts.append("ضرر %d" % (int(w["dmg"]) + int(progression.upgrades.get(id, 0)) * 2))
		parts.append("دقة +%d" % int(w["acc"]))
		parts.append("مدى %d" % int(w["reach"]))
		if String(w["type"]) == "magic":
			parts.append("سحر مستوى %d" % int(w.get("magic_lv", 1)))
	elif TOMES.has(id):
		parts.append("قوة %d" % int(TOMES[id]["power"]))
		parts.append("سحر مستوى %d" % int(TOMES[id]["magic_lv"]))
	elif progression.gear_slot(id) != "":
		parts.append("دفاع +%d" % progression.gear_defence(id))
		parts.append("خانة: %s" % String(INV_SLOT_AR.get(_inv_slot(id), "")))
		if progression.gear_slot(id) == "armor":
			parts.append("وزن: %s" % String(progression.WEIGHT_AR[progression.armor_weight(id)]))
	var tier := int(progression.upgrades.get(id, 0))
	if tier > 0:
		parts.append("ترقية +%d" % tier)
	if id == "seal_shards":
		parts.append("معك %d من ستّ" % progression.seal_shards.size())
	elif progression.count(id) > 0:
		parts.append("العدد %d" % progression.count(id))
	return " · ".join(parts)


func _inv_compare_text(id: String) -> String:
	var slot := _inv_slot(id)
	if slot == "":
		return ""
	var current := ""
	if slot == "weapon":
		current = progression.equipped_weapon
	elif slot == "tome":
		current = progression.equipped_tome
	else:
		current = progression.equipped_gear(slot)
	if current == id:
		return "مجهّز الآن."
	if current == "":
		return "الخانة فارغة؛ تجهيزه مكسب صافٍ."
	var diff := _inv_power(id) - _inv_power(current)
	var unit := "ضرر" if slot == "weapon" else ("قوة" if slot == "tome" else "دفاع")
	var weight := ""
	if slot == "armor":
		weight = " · وزن %s (تفادٍ ×%.2f، سحر ×%.2f)" % [String(progression.WEIGHT_AR[progression.armor_weight(id)]), {"heavy": 1.25, "leather": 1.0, "cloth": 0.90}[progression.armor_weight(id)], {"heavy": 0.95, "leather": 1.05, "cloth": 1.15}[progression.armor_weight(id)]]
	if diff > 0:
		return "(+) أقوى من %s بمقدار %d %s.%s" % [_inv_name(current), diff, unit, weight]
	if diff < 0:
		return "(-) أضعف من %s بمقدار %d %s.%s" % [_inv_name(current), -diff, unit, weight]
	return "(=) مساوٍ لـ%s في %s؛ الفرق في الأثر الجانبي.%s" % [_inv_name(current), unit, weight]


func _inv_compare_color(id: String) -> Color:
	# S03 green/red comparison before equipping.
	var slot := _inv_slot(id)
	if slot == "":
		return Color("#D8D2C4")
	var current := progression.equipped_weapon if slot == "weapon" else (progression.equipped_tome if slot == "tome" else progression.equipped_gear(slot))
	if current == "" or current == id:
		return Color("#7FB069")
	var diff := _inv_power(id) - _inv_power(current)
	return Color("#7FB069") if diff > 0 else (Color("#C0392B") if diff < 0 else Color("#D8D2C4"))


func _inv_entries(filter_id: String, sort_id: String) -> Array:
	var entries: Array = [] # [id, count, equipped]
	for id in _inv_all_ids():
		if progression.count(id) > 0 and (filter_id == "all" or _inv_category(id) == filter_id):
			entries.append([id, progression.count(id), progression.is_equipped(id)])
	if progression.seal_shards.size() > 0 and filter_id in ["all", "special"]:
		entries.append(["seal_shards", progression.seal_shards.size(), false])
	match sort_id:
		"count":
			entries.sort_custom(func(a: Array, b: Array) -> bool:
				if bool(a[2]) != bool(b[2]): return bool(a[2])
				return int(a[1]) > int(b[1]))
		"name":
			entries.sort_custom(func(a: Array, b: Array) -> bool:
				if bool(a[2]) != bool(b[2]): return bool(a[2])
				return _inv_name(String(a[0])) < _inv_name(String(b[0])))
		_:
			entries.sort_custom(func(a: Array, b: Array) -> bool:
				if bool(a[2]) != bool(b[2]): return bool(a[2])
				if _inv_power(String(a[0])) != _inv_power(String(b[0])):
					return _inv_power(String(a[0])) > _inv_power(String(b[0]))
				return int(a[1]) > int(b[1]))
	return entries


func _inv_action_label(id: String) -> String:
	if progression.is_equipped(id) and _inv_slot(id) in ["armor", "helm", "boots", "trinket"]:
		return "انزع"
	if WEAPONS.has(id):
		return "جهّز السلاح"
	if TOMES.has(id):
		return "حمّل الكتاب"
	if progression.gear_slot(id) != "":
		return "البس"
	if _inv_category(id) == "consumables":
		return "استعمل"
	return ""


func _inv_detail_text(id: String) -> String:
	var lines: Array = [_inv_name(id)]
	var stats := _inv_stats_text(id)
	if stats != "":
		lines.append(stats)
	var compare := _inv_compare_text(id)
	if compare != "":
		lines.append(compare)
	lines.append(_inv_description(id))
	lines.append("المصدر: " + _inv_source(id))
	return "\n".join(lines)


func _inv_select(id: String) -> void:
	inv_selected = id
	if inv_detail_label:
		inv_detail_label.text = _inv_detail_text(id)
		inv_detail_label.add_theme_color_override("font_color", _inv_compare_color(id))
	if inv_detail_icon:
		var icon_path := "res://assets/sprites/btv_icon_shard_v01.png" if id == "seal_shards" else _polish_item_icon(id)
		inv_detail_icon.texture = _tex(icon_path)
	if inv_action_btn:
		var label := _inv_action_label(id)
		inv_action_btn.text = label
		inv_action_btn.visible = label != ""
		inv_action_btn.disabled = progression.count(id) <= 0


func _inv_add(node: Node) -> Node:
	hud_layer.add_child(node)
	polish_inv_nodes.append(node)
	return node


# ---- A04 cutscenes: one skippable panel per Seal Shard ----
# Opening intro already skippable (button + Back); endings above get an
# explicit skip. Shard panels queue so they never steal a service/boss
# panel, show once per shard id, and gate nothing.
const A04_SHARD_DEFS := {
	"shard_bridge": ["شظية الجسر", "سقط حارس الجسر، وبقيت الشظية دافئة كجمرٍ تحت الرماد.\nوعدُ الملك كان صادقًا، وكان هو الفخّ."],
	"shard_darkness": ["شظية العُتْمَة", "خيطٌ من ظلّ نسّاج الظلّ انقطع، والشظية تلمع بلا نور.\nالغابة تتنفّس من جديد، ولا تنسى من مرّ بها."],
	"shard_marsh": ["شظية السَّبْخَة", "من ماءٍ ثقيلٍ صعدت الشظية، عليها ملحٌ ونحاس.\nالغوّاص غاص أخيرًا بلا عهدٍ يشدّه إلى القاع."],
	"shard_desert": ["شظية الصَّهْد", "حرارة المارِد انطفأت، وبقيت الشظية باردة في يدك.\nالصحراء لا تعطي سرّها، لكنها تكفّ عن المطالبة به."],
	"shard_heights": ["شظية الحديد", "حجر البنّاء تصدّع، وخرجت الشظية من قلب الجدار.\nما بُني ليحبس صار الآن مفتاحًا في يد حدّاد."],
	"shard_covenant": ["شظية العهد", "حبر كاتب العهد جفّ، وانحلّ سطرٌ من العهد القديم.\nالشظية لا تتكلّم، لكن الحِجاب سمعها."],
}

func _a04_shard_pages(shard_id: String) -> Array:
	var def: Array = A04_SHARD_DEFS.get(shard_id, [])
	if def.is_empty():
		return []
	var n := progression.seal_shards.size()
	var prog := "الشظايا في يدك: %d من ٦." % n
	prog += "\nعرش الحِجاب مفتوح الآن." if n >= 3 else "\nأيّ ثلاثٍ تفتح عرش الحِجاب."
	return [String(def[1]), prog]

func _a04_show_shard_page(shard_id: String, idx: int) -> void:
	var pages := _a04_shard_pages(shard_id)
	if idx >= pages.size():
		_vs_close_service()
		return
	var last := idx >= pages.size() - 1
	var acts: Array = [["متابعة اللعب" if last else "التالي", func() -> void: _a04_show_shard_page(shard_id, idx + 1)]]
	if not last:
		acts.append(["تخطي »", func() -> void: _vs_close_service()])
	_vs_open_service(String(A04_SHARD_DEFS[shard_id][0]), String(pages[idx]), acts)

func _a04_queue_new_shards() -> void:
	for sid in progression.seal_shards:
		var id := String(sid)
		if A04_SHARD_DEFS.has(id) and not (id in a04_shard_seen_ids):
			a04_shard_seen_ids.append(id)
			a04_pending_shards.append(id)

func _a04_tick_pending() -> void:
	if a04_pending_shards.is_empty() or service_open or not game_started:
		return
	if boss_bar and boss_bar.visible:
		return # wait until the fight ceremony is over
	var id := String(a04_pending_shards.pop_front())
	_a04_show_shard_page(id, 0)

func _polish_ceremony_show(title: String, subtitle: String, portrait_name: String, gold: bool) -> void:
	if not hud_layer:
		return
	if polish_ceremony.is_empty():
		var top := ColorRect.new(); top.position = Vector2.ZERO; top.size = Vector2(1600, 64)
		top.color = Color(0, 0, 0, 0.88); hud_layer.add_child(top)
		var bottom := ColorRect.new(); bottom.position = Vector2(0, 836); bottom.size = Vector2(1600, 64)
		bottom.color = Color(0, 0, 0, 0.88); hud_layer.add_child(bottom)
		var band := Panel.new(); band.position = Vector2(350, 120); band.size = Vector2(900, 150)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.06, 0.08, 0.88); sb.border_color = Color("#C47F42")
		sb.set_border_width_all(2); sb.set_corner_radius_all(16)
		sb.shadow_color = Color(0, 0, 0, 0.7); sb.shadow_size = 14
		band.add_theme_stylebox_override("panel", sb); hud_layer.add_child(band)
		var portrait := TextureRect.new(); portrait.position = Vector2(1118, 132); portrait.size = Vector2(126, 126)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; hud_layer.add_child(portrait)
		var title_l := _hud_label(hud_layer, Vector2(390, 140), Vector2(710, 62), 46, Color("#F2B544"))
		title_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		title_l.add_theme_constant_override("outline_size", 8)
		var sub_l := _hud_label(hud_layer, Vector2(390, 206), Vector2(710, 44), 24, Color("#D8D2C4"))
		sub_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		polish_ceremony = {"top": top, "bottom": bottom, "band": band, "portrait": portrait,
			"title": title_l, "sub": sub_l, "until": 0.0}
	var c := polish_ceremony
	(c["title"] as Label).text = title
	(c["title"] as Label).add_theme_color_override("font_color", Color("#F2B544") if gold else Color("#FFFFFF"))
	(c["sub"] as Label).text = subtitle
	var p := _boss_portrait_path(portrait_name)
	(c["portrait"] as TextureRect).texture = _tex(p) if p != "" and ResourceLoader.exists(p) else null
	(c["portrait"] as TextureRect).visible = (c["portrait"] as TextureRect).texture != null
	c["until"] = Time.get_ticks_msec() + 2600
	for k in ["top", "bottom", "band", "portrait", "title", "sub"]:
		(c[k] as CanvasItem).visible = true
		(c[k] as CanvasItem).modulate.a = 1.0
		hud_layer.move_child(c[k], -1)


func _polish_ceremony_tick() -> void:
	# Central boss-ceremony detection: every king/warden/tower boss drives the
	# same boss bar, so intro/phase/defeat/shard ceremonies need no per-boss hooks.
	if not boss_bar or not boss_name_label:
		return
	if polish_shards_seen < 0 or not game_started:
		polish_shards_seen = progression.seal_shards.size()
		a04_shard_seen_ids = progression.seal_shards.duplicate() # loaded shards: no replay
	elif progression.seal_shards.size() > polish_shards_seen:
		polish_shards_seen = progression.seal_shards.size()
		_narrative_trigger("first_shard")
		_a04_queue_new_shards()
		_polish_ceremony_show("شظية ختم جديدة", "الشظايا: %d — ثلاث تفتح عرش الحِجاب" % polish_shards_seen, "", true)
		play_sfx("shard_pickup")
	elif progression.seal_shards.size() < polish_shards_seen: # new game / NG+ reset
		polish_shards_seen = progression.seal_shards.size()
		a04_shard_seen_ids = progression.seal_shards.duplicate()
		a04_pending_shards.clear()
	_a04_tick_pending()
	var showing := boss_bar.visible and boss_name_label.text != ""
	if showing and boss_name_label.text != polish_boss_seen:
		polish_boss_seen = boss_name_label.text
		polish_boss_frac = 1.0; polish_phase_seen = 1
		_polish_ceremony_show(polish_boss_seen, "اكتشف ضعفه… أو قاتله كما هو", polish_boss_seen, false)
	elif showing and polish_boss_seen != "":
		var frac := clampf(boss_bar.size.x / 576.0, 0.0, 1.0)
		polish_boss_frac = frac
		var phase := 3 if frac <= 0.34 else (2 if frac <= 0.67 else 1)
		if phase > polish_phase_seen and frac > 0.02:
			polish_phase_seen = phase
			_polish_ceremony_show(polish_boss_seen, "ازداد غضبه — مرحلة جديدة!", polish_boss_seen, false)
	elif not showing and polish_boss_seen != "":
		if polish_boss_frac <= 0.05:
			_polish_ceremony_show("سقط " + polish_boss_seen, "الرماد يتذكّر من عبر", polish_boss_seen, true)
		polish_boss_seen = ""; polish_boss_frac = 1.0; polish_phase_seen = 1
	if not polish_ceremony.is_empty():
		var left := float(polish_ceremony["until"]) - float(Time.get_ticks_msec())
		var a := clampf(left / 500.0, 0.0, 1.0)
		for k in ["top", "bottom", "band", "portrait", "title", "sub"]:
			(polish_ceremony[k] as CanvasItem).modulate.a = a
			(polish_ceremony[k] as CanvasItem).visible = left > 0.0


func _td_spawn_drop(item: String, count: int, pos: Vector2) -> Dictionary:
	var rarity := _td_item_rarity(item)
	var rcol: Color = TD_RARITY[rarity]["color"]
	var root := Node2D.new()
	root.position = pos
	root.z_index = _depth_z(pos.y) + 5
	add_child(root)
	# rarity beam: stacked translucent columns + ground glow ellipse
	var beam_h := 52.0 if rarity in ["epic", "legendary"] else (40.0 if rarity == "rare" else 26.0) # mo: slimmer beam
	for i in range(3):
		var w := 26.0 - float(i) * 7.0
		var col := Polygon2D.new()
		col.polygon = PackedVector2Array([Vector2(-w, 6), Vector2(w, 6), Vector2(w * 0.45, -beam_h), Vector2(-w * 0.45, -beam_h)])
		col.color = Color(rcol, 0.06 + float(i) * 0.07)
		root.add_child(col)
	var glow := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(20):
		var a := TAU * float(i) / 20.0
		pts.append(Vector2(cos(a) * 30.0, 6.0 + sin(a) * 11.0))
	glow.polygon = pts; glow.color = Color(rcol, 0.35)
	root.add_child(glow)
	# the actual item icon, framed by rarity
	var frame := Polygon2D.new()
	frame.polygon = PackedVector2Array([Vector2(-17, -40), Vector2(17, -40), Vector2(17, -6), Vector2(-17, -6)]) # mo
	frame.color = Color(0.05, 0.06, 0.08, 0.78)
	root.add_child(frame)
	var edge := Line2D.new()
	edge.points = PackedVector2Array([Vector2(-17, -40), Vector2(17, -40), Vector2(17, -6), Vector2(-17, -6), Vector2(-17, -40)]) # mo
	edge.width = 2.5; edge.default_color = rcol
	root.add_child(edge)
	var icon := Sprite2D.new()
	icon.texture = _tex(_polish_item_icon(item))
	icon.centered = true; icon.position = Vector2(0, -23) # mo
	var iw := float(icon.texture.get_width()) if icon.texture else 32.0
	icon.scale = Vector2.ONE * (28.0 / maxf(iw, 1.0)) # mo
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	root.add_child(icon)
	# Arabic name + count (+ rarity word for rare+), outlined, above the icon
	var label := Label.new()
	label.text = "%s ×%d" % [_td_item_name(item), count] if count > 1 else _td_item_name(item)
	if rarity in ["rare", "epic", "legendary"]:
		label.text += "\n" + String(TD_RARITY[rarity]["name_ar"])
	label.position = Vector2(-110, -86 if rarity in ["rare", "epic", "legendary"] else -66) # mo
	label.size = Vector2(220, 52)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.layout_direction = Control.LAYOUT_DIRECTION_LTR
	label.add_theme_font_size_override("font_size", 15) # mo
	label.add_theme_color_override("font_color", rcol)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	label.add_theme_constant_override("outline_size", 6)
	root.add_child(label)
	var drop := {"item": item, "count": count, "pos": pos, "root": root, "icon": icon,
		"rarity": rarity, "age": 0.0, "vel": Vector2.ZERO, "base_y": pos.y}
	td_drops.append(drop)
	return drop


func _td_convert_gains(before: Dictionary, pos: Vector2) -> int:
	# Everything just granted becomes a physical drop at pos (scatter ring).
	var made := 0
	var idx := 0
	for item in progression.inventory:
		var gained := int(progression.inventory[item]) - int(before.get(item, 0))
		if gained > 0:
			progression.add_item(String(item), -gained)
			var ang := TAU * float(idx) / 6.0 + 0.5
			var off := Vector2(cos(ang), sin(ang) * 0.6) * (26.0 + float(idx % 3) * 22.0) if idx > 0 else Vector2.ZERO
			_td_spawn_drop(String(item), gained, pos + off)
			made += 1; idx += 1
	return made


func _vrisk_boot_begin() -> void:
	boot_t0_msec = Time.get_ticks_msec() # P3-4 boot timing
	boot_stage_ms.clear()
	vrisk_boot_ready = false
	vrisk_boot_layer = CanvasLayer.new()
	vrisk_boot_layer.layer = 100
	add_child(vrisk_boot_layer)
	vrisk_boot_bg = ColorRect.new()
	vrisk_boot_bg.position = Vector2.ZERO; vrisk_boot_bg.size = Vector2(1600, 900)
	vrisk_boot_bg.color = Color(0.035, 0.03, 0.045, 1)
	vrisk_boot_layer.add_child(vrisk_boot_bg)
	vrisk_boot_label = Label.new()
	vrisk_boot_label.position = Vector2(400, 390); vrisk_boot_label.size = Vector2(800, 70)
	vrisk_boot_label.layout_direction = Control.LAYOUT_DIRECTION_LTR
	vrisk_boot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vrisk_boot_label.add_theme_font_size_override("font_size", 34)
	vrisk_boot_label.add_theme_color_override("font_color", Color("#F2D8A0"))
	vrisk_boot_label.text = "جارٍ فتح الحِجاب…"
	vrisk_boot_layer.add_child(vrisk_boot_label)
	vrisk_boot_bar_bg = ColorRect.new()
	vrisk_boot_bar_bg.position = Vector2(500, 485); vrisk_boot_bar_bg.size = Vector2(600, 18)
	vrisk_boot_bar_bg.color = Color(0.12, 0.12, 0.15, 1)
	vrisk_boot_layer.add_child(vrisk_boot_bar_bg)
	vrisk_boot_bar = ColorRect.new()
	vrisk_boot_bar.position = Vector2(502, 487); vrisk_boot_bar.size = Vector2(30, 14)
	vrisk_boot_bar.color = Color("#C47F42")
	vrisk_boot_layer.add_child(vrisk_boot_bar)


func _vrisk_boot_stage(text: String, frac: float) -> void:
	boot_stage_ms[text] = Time.get_ticks_msec() - boot_t0_msec # P3-4: stage start offset ms
	if vrisk_boot_label:
		vrisk_boot_label.text = "جارٍ فتح الحِجاب…\n" + text
	if vrisk_boot_bar:
		vrisk_boot_bar.size.x = 596.0 * clampf(frac, 0.0, 1.0)


func _vrisk_boot_finish() -> void:
	_vrisk_boot_stage("اكتمل التحميل", 1.0)
	print("[perf] boot total_ms=", Time.get_ticks_msec() - boot_t0_msec, " stages=", boot_stage_ms) # P3-4
	vrisk_boot_ready = true
	if vrisk_boot_layer:
		vrisk_boot_layer.queue_free()
		vrisk_boot_layer = null


func _vrisk_hide_overwrite_warning() -> void:
	for c in [vrisk_warn_dim, vrisk_warn_panel, vrisk_warn_label, vrisk_warn_yes, vrisk_warn_no]:
		if c:
			(c as Control).visible = false
	play_sfx("ui_click")


func _vrisk_tick() -> void:
	if vrisk_warn_panel and vrisk_warn_panel.visible:
		for c in [vrisk_warn_dim, vrisk_warn_panel, vrisk_warn_label, vrisk_warn_yes, vrisk_warn_no]:
			hud_layer.move_child(c, -1)


func _cf_skill_hit(m: Dictionary, mult: float, buildup_type: String, buildup_amount: float) -> void:
	if int(m["shield"]) > 0:
		m["shield"] = 0
		_floater("انكسر الدرع!", m["pos"], Color("#6FC7E8"))
	m["stagger"] = maxf(float(m.get("stagger", 0.0)), 1.0)
	m["state"] = "idle"
	_strike_monster(m, mult, true)
	if m["alive"]:
		_apply_buildup(m, buildup_type, buildup_amount)


func _p27_note(kind: String, id: String) -> void:
	if id == "":
		return
	var k := kind + ":" + id
	progression.col_seen[k] = int(progression.col_seen.get(k, 0)) + 1


func _p27_boss_killed(key: String, seconds: float, drops: Array) -> void:
	var entry: Dictionary = progression.boss_log.get(key, {"kills": 0, "best_sec": 0.0, "drops": []})
	entry["kills"] = int(entry.get("kills", 0)) + 1
	if seconds > 0.0 and (float(entry.get("best_sec", 0.0)) <= 0.0 or seconds < float(entry["best_sec"])):
		entry["best_sec"] = seconds
	var seen: Array = entry.get("drops", [])
	for d in drops:
		if String(d) != "" and not (String(d) in seen):
			seen.append(String(d))
		_p27_note("bossdrop", String(d))
	entry["drops"] = seen
	progression.boss_log[key] = entry
	_p27_daily_progress("boss", key, 1)
	if not _r04_check().is_empty(): autosave() # R04


func _r04_progress(kind: String) -> int:
	if kind == "kills":
		var n := 0
		for k in progression.kills: n += int(progression.kills[k])
		return n
	if kind == "bosses":
		var u := {}
		for b in progression.defeated_bosses: u[String(b)] = true
		return mini(18, maxi(progression.boss_log.size(), u.size()))
	var done: Array = narrative.quest_state.get("completed", []) if narrative.quest_state is Dictionary else []
	var u2 := {}
	for q in done: u2[String(q)] = true
	return u2.size()


func _r04_check(silent := false) -> Array:
	var fresh: Array = []
	for def in ProgressionData.ACHIEVEMENT_DEFS:
		if not (String(def["id"]) in progression.achievements_unlocked) and _r04_progress(String(def["kind"])) >= int(def["need"]):
			progression.achievements_unlocked.append(String(def["id"])); fresh.append(def)
	if not fresh.is_empty() and not silent:
		_popup("إنجاز جديد: %s" % String(fresh[0]["name_ar"])); play_sfx("board_complete")
	return fresh


func _p27_fight_end(key: String) -> void:
	# Called from each boss-death hook; drops seen = inventory gains in fight.
	var secs := 0.0
	if p27_fight_key == key and p27_fight_start_msec > 0:
		secs = float(Time.get_ticks_msec() - p27_fight_start_msec) / 1000.0
	var drops: Array = []
	for id in progression.inventory:
		if int(progression.inventory[id]) > int(p27_fight_inv.get(id, 0)) and String(id) != "seal_fals":
			drops.append(String(id))
	_p27_boss_killed(key, secs, drops)
	p27_fight_key = ""
	p27_fight_start_msec = 0
	p27_fight_inv = {}


func _p27_tower_reward_scale() -> float:
	if p27_tower_mod == "":
		return 1.0
	return float(P27_TOWER_MODS[p27_tower_mod].get("reward", 1.0))


# --- Daily goals (device date, offline, deterministic) ---
func _p27_today() -> String:
	var d := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(d["year"]), int(d["month"]), int(d["day"])]


func _p27_daily_refresh(date_str: String = "") -> void:
	var today := date_str if date_str != "" else _p27_today()
	if progression.daily_date == today and progression.daily_goals.size() == 3:
		return
	progression.daily_date = today
	progression.daily_goals = []
	var seed_val := 0
	for ch in today:
		seed_val = (seed_val * 31 + ch.unicode_at(0)) % 1000003
	var pool := P27_DAILY_POOL.duplicate()
	for i in range(3):
		seed_val = (seed_val * 1103515245 + 12345) % 2147483648
		var pick: Dictionary = pool[seed_val % pool.size()]
		pool.erase(pick)
		progression.daily_goals.append({"id": String(pick["id"]), "kind": String(pick["kind"]),
			"target": String(pick["target"]), "need": int(pick["need"]), "have": 0,
			"reward": int(pick["reward"]), "claimed": false, "text_ar": String(pick["text_ar"])})


func _p27_daily_progress(kind: String, target: String, amount: int = 1) -> void:
	_p27_daily_refresh()
	for g in progression.daily_goals:
		if bool(g.get("claimed", false)):
			continue
		if String(g["kind"]) != kind:
			continue
		if String(g["target"]) != "" and String(g["target"]) != target:
			continue
		g["have"] = mini(int(g["need"]), int(g["have"]) + amount)


func _p24_region_defs() -> Dictionary:
	return {
		"hub": {"band": 1, "anchor": Vector2(1180, 470), "mobs": ["crawler", "dancer"], "elite": "dancer", "gather": ["mat_cold_iron_ore", "mat_ash_wood"], "craft": "wpn_cold_sword", "dungeon": "mirror_cave", "boss_id": "boss_bridge_keeper", "boss_name_ar": "حارس الجسر", "boss_pos": Vector2(2250, 450)},
		"valley": {"band": 1, "anchor": Vector2(1400, 450), "mobs": ["crawler", "dancer", "blower"], "elite": "dancer", "gather": ["mat_cold_iron_ore", "mat_ash_wood"], "craft": "wpn_cold_sword", "dungeon": "mirror_cave", "boss_id": "boss_bridge_keeper", "boss_name_ar": "حارس الجسر", "boss_pos": Vector2(2250, 450)},
		"forest": {"band": 10, "anchor": Vector2(1200, -450), "mobs": ["ayn_alzill", "nasij_saghir", "difdaa_alatma"], "elite": "haris_alsitar", "gather": ["mat_darkwood", "mat_glowcap"], "craft": "lantern_brass_up", "dungeon": "mirror_cave", "boss_id": "boss_nassaj_alzill", "boss_name_ar": "نسّاج الظلّ", "boss_pos": Vector2(2000, -450)},
		"marsh": {"band": 20, "anchor": Vector2(1200, 1350), "mobs": ["ghatis_saghir", "saratan_alnuhas", "sayyad_alqasab"], "elite": "wahsh_altin", "gather": ["mat_salted_copper", "mat_reed"], "craft": "armor_salted_copper", "dungeon": "diver_grotto", "boss_id": "boss_alghawwas", "boss_name_ar": "الغوّاص", "boss_pos": Vector2(2000, 1350)},
		"desert": {"band": 30, "anchor": Vector2(-400, 900), "mobs": ["sand_crawler", "shade_thief", "heat_blower"], "elite": "bone_camel", "gather": ["mat_sandglass", "mat_salt"], "craft": "item_water_flask_big", "dungeon": "salt_mine", "boss_id": "boss_almarid", "boss_name_ar": "المارِد", "boss_pos": Vector2(-800, 450)},
		"heights": {"band": 40, "anchor": Vector2(1400, -1350), "mobs": ["frost_wolf", "foundry_guard", "ice_sculptor"], "elite": "iron_bear", "gather": ["mat_frost_iron", "mat_frost_wood"], "craft": "wpn_frost_hammer", "dungeon": "foundry_heart", "boss_id": "boss_albanna", "boss_name_ar": "البنّاء", "boss_pos": Vector2(2050, -1350)},
		"ruins": {"band": 50, "anchor": Vector2(-1800, 900), "mobs": ["shahid_alhibr", "kalb_alahd", "thuban_albarq"], "elite": "qadi_ghariq", "gather": ["mat_storm_ore", "mat_drowned_wood"], "craft": "wpn_storm_sword", "dungeon": "tide_archive", "boss_id": "boss_katib_alahd", "boss_name_ar": "كاتب العهد", "boss_pos": Vector2(-1800, 900)},
		"throne": {"band": 55, "anchor": Vector2(-1800, -900), "mobs": ["zill_al_arsh", "hamsa_saghira", "haris_alfaragh"], "elite": "haris_alfaragh", "gather": ["mat_void_iron", "mat_void_wood"], "craft": "armor_void", "dungeon": "seat_vault", "boss_id": "boss_almalik_alsabi", "boss_name_ar": "الملك السابع", "boss_pos": Vector2(-1800, -1350)},
		"waste": {"band": 58, "anchor": Vector2(-2700, 200), "mobs": ["jidhr_jai", "ramad_mashi", "haris_albawwar"], "elite": "haris_albawwar", "gather": ["mat_waste_ash", "mat_root_heart"], "craft": "item_potion", "dungeon": "root_cave", "boss_id": "boss_qalb_aljidhr", "boss_name_ar": "قلب الجذر", "boss_pos": Vector2(-2700, 650)},
		"nebula": {"band": 35, "anchor": Vector2(6200, -3600), "mobs": ["ayn_alzill", "nasij_saghir", "difdaa_alatma"], "elite": "haris_alsitar", "gather": ["mat_mirror_crystal", "mat_glowcap"], "craft": "lantern_brass_up", "dungeon": "mirror_cave", "boss_id": "warden_nebula", "boss_name_ar": "حارس السديم", "boss_pos": Vector2(8800, -3800)},
		"salt": {"band": 35, "anchor": Vector2(6600, 300), "mobs": ["sand_crawler", "shade_thief", "heat_blower"], "elite": "bone_camel", "gather": ["mat_salt", "mat_sandglass"], "craft": "food_salt_cure", "dungeon": "salt_mine", "boss_id": "warden_salt", "boss_name_ar": "أمير الملح", "boss_pos": Vector2(9000, 300)},
		"reed": {"band": 35, "anchor": Vector2(6400, 3600), "mobs": ["ghatis_saghir", "saratan_alnuhas", "sayyad_alqasab"], "elite": "wahsh_altin", "gather": ["mat_reed", "mat_reed_silk"], "craft": "armor_marsh_boots", "dungeon": "diver_grotto", "boss_id": "warden_reed", "boss_name_ar": "سيّدة القصب", "boss_pos": Vector2(9000, 4200)},
		"anvil": {"band": 45, "anchor": Vector2(-600, -3800), "mobs": ["frost_wolf", "foundry_guard", "ice_sculptor"], "elite": "iron_bear", "gather": ["mat_frost_iron", "mat_ice_crystal"], "craft": "wpn_frost_hammer", "dungeon": "foundry_heart", "boss_id": "warden_anvil", "boss_name_ar": "حدّاد القمم", "boss_pos": Vector2(3800, -4400)},
		"canyon": {"band": 45, "anchor": Vector2(200, 3800), "mobs": ["sand_crawler", "shahid_alhibr", "kalb_alahd"], "elite": "bone_camel", "gather": ["mat_sandglass", "mat_ink_covenant"], "craft": "tome_lightning", "dungeon": "contract_cellar", "boss_id": "warden_canyon", "boss_name_ar": "كاتب الآبار", "boss_pos": Vector2(3600, 4600)},
		"balcony": {"band": 55, "anchor": Vector2(-6000, -3800), "mobs": ["hamsa_saghira", "haris_alfaragh", "zill_al_arsh"], "elite": "haris_alfaragh", "gather": ["mat_void_iron", "mat_whisper_page"], "craft": "tome_void", "dungeon": "seat_vault", "boss_id": "warden_balcony", "boss_name_ar": "حارس الشرفة", "boss_pos": Vector2(-8000, -4400)},
		"drowned": {"band": 55, "anchor": Vector2(-6000, 3800), "mobs": ["shahid_alhibr", "thuban_albarq", "haris_alarchive"], "elite": "qadi_ghariq", "gather": ["mat_tide_ink", "mat_drowned_wood"], "craft": "armor_archive", "dungeon": "tide_archive", "boss_id": "warden_drowned", "boss_name_ar": "قاضي المدّ", "boss_pos": Vector2(-8000, 4400)},
	}


func _p24_player_level() -> int:
	return maxi(progression.skill_level("melee"), progression.skill_level("magic"))


func _p24_region_for_level(level: int) -> String:
	if level >= 50: return "ruins"
	if level >= 40: return "heights"
	if level >= 30: return "desert"
	if level >= 20: return "marsh"
	if level >= 10: return "forest"
	return "valley"


func _p24_item_name(item_id: String) -> String:
	if ITEM_AR.has(item_id):
		return String(_item_name(item_id))
	if WEAPONS.has(item_id):
		return String(WEAPONS[item_id]["name_ar"])
	return item_id


func _p24_task(region_id: String, def: Dictionary, kind: String, target: String, need: int, target_name: String, target_pos: Vector2, seals: int, xp: int) -> Dictionary:
	return {"kind": kind, "target": target, "need": need, "have": 0,
		"reward_seals": seals, "reward_xp": xp, "state": "offered",
		"region": region_id, "band": int(def["band"]),
		"target_name_ar": target_name, "target_pos": [target_pos.x, target_pos.y]}


func _p24_board_generate(region_id := "", level_override := -1) -> void:
	var defs := _p24_region_defs()
	var level := level_override if level_override > 0 else _p24_player_level()
	var rid := region_id if defs.has(region_id) else _p24_region_for_level(level)
	var def: Dictionary = defs[rid]
	var band := int(def["band"])
	var anchor: Vector2 = def["anchor"]
	var scale_dinars := 40 + band * 9
	progression.board.clear()
	var mobs: Array = def["mobs"]
	var hunt_target := String(mobs[rng.randi_range(0, mobs.size() - 1)])
	var hunt_need := rng.randi_range(4, 8)
	progression.board.append(_p24_task(rid, def, "hunt", hunt_target, hunt_need,
		String(MONSTER_TYPES[hunt_target]["name_ar"]), anchor,
		scale_dinars + rng.randi_range(0, 40), int(MONSTER_TYPES[hunt_target]["xp"] * hunt_need * 0.5)))
	var gathers: Array = def["gather"]
	var gather_target := String(gathers[rng.randi_range(0, gathers.size() - 1)])
	progression.board.append(_p24_task(rid, def, "gather", gather_target, rng.randi_range(3, 6),
		_p24_item_name(gather_target), anchor,
		scale_dinars + rng.randi_range(0, 30), 25 + band * 4))
	var craft_target := String(def["craft"])
	progression.board.append(_p24_task(rid, def, "craft", craft_target, 1,
		_p24_item_name(craft_target), anchor,
		scale_dinars + 50 + rng.randi_range(0, 40), 40 + band * 6))
	var elite_target := String(def["elite"])
	var elite_task := _p24_task(rid, def, "elite", elite_target, 1,
		String(MONSTER_TYPES[elite_target]["name_ar"]), anchor,
		100 + band * 14, 60 + band * 10)
	elite_task["reward_item"] = "mat_ember_iron" if rid in ["hub", "valley"] else gather_target
	elite_task["reward_item_count"] = 1
	progression.board.append(elite_task)
	var dungeon_id := String(def["dungeon"])
	var dungeon_pos: Vector2 = FR_DUNGEONS[dungeon_id]["pos"]
	progression.board.append(_p24_task(rid, def, "dungeon", dungeon_id, 1,
		String(FR_DUNGEONS[dungeon_id]["name_ar"]), dungeon_pos,
		scale_dinars + 120 + rng.randi_range(0, 60), 80 + band * 12))
	var _boss_key: String = {"boss_bridge_keeper": "bridge", "boss_nassaj_alzill": "nassaj", "boss_alghawwas": "ghawwas", "boss_almarid": "marid", "boss_albanna": "banna", "boss_katib_alahd": "katib", "boss_almalik_alsabi": "seventh", "boss_qalb_aljidhr": "rootheart", "warden_nebula": "nebula", "warden_salt": "salt", "warden_reed": "reed", "warden_anvil": "anvil", "warden_canyon": "canyon", "warden_balcony": "balcony", "warden_drowned": "drowned"}.get(String(def["boss_id"]), "")
	var _boss_task_pos: Vector2 = _lair_door_pos(_boss_key) if _boss_key != "" and (_boss_key in progression.lair_discovered or _boss_key in progression.lair_opened) else anchor
	progression.board.append(_p24_task(rid, def, "boss_echo", String(def["boss_id"]), 1,
		String(def["boss_name_ar"]), _boss_task_pos,
		scale_dinars + 180 + rng.randi_range(0, 80), 120 + band * 16))
	_p24_refresh_tracker()


func _p24_task_progress(task: Dictionary) -> int:
	var kind := String(task.get("kind", ""))
	if kind in ["gather", "bind"]:
		return mini(progression.count(String(task.get("target", ""))), int(task.get("need", 1)))
	if kind == "craft" and String(task.get("state", "")) == "accepted":
		var made := maxi(0, progression.count(String(task.get("target", ""))) - int(task.get("baseline", 0)))
		task["have"] = maxi(int(task.get("have", 0)), made)
	return mini(int(task.get("have", 0)), int(task.get("need", 1)))


func _p24_task_done(task: Dictionary) -> bool:
	return _p24_task_progress(task) >= int(task.get("need", 1))


func _p24_task_text(task: Dictionary) -> String:
	var kind := String(task.get("kind", ""))
	var target := String(task.get("target", ""))
	var name_ar := String(task.get("target_name_ar", ""))
	if name_ar == "":
		if kind in ["hunt", "elite"] and MONSTER_TYPES.has(target):
			name_ar = String(MONSTER_TYPES[target]["name_ar"])
		elif kind == "dungeon" and FR_DUNGEONS.has(target):
			name_ar = String(FR_DUNGEONS[target]["name_ar"])
		else:
			name_ar = _p24_item_name(target)
	var progress := "%d/%d" % [_p24_task_progress(task), int(task.get("need", 1))]
	var reward := int(task.get("reward_seals", 0))
	match kind:
		"hunt": return "اصطد %s: %s — %s" % [name_ar, progress, ProgressionData.format_seals_ar(reward)]
		"gather", "bind": return "سلّم %s: %s — %s" % [name_ar, progress, ProgressionData.format_seals_ar(reward)]
		"craft": return "اصنع %s: %s — %s" % [name_ar, progress, ProgressionData.format_seals_ar(reward)]
		"elite": return "اقتل النخبة %s: %s — %s" % [name_ar, progress, ProgressionData.format_seals_ar(reward)]
		"dungeon": return "طهّر %s: %s — %s" % [name_ar, progress, ProgressionData.format_seals_ar(reward)]
		"boss_echo": return "اهزم %s أو صداه: %s — %s" % [name_ar, progress, ProgressionData.format_seals_ar(reward)]
	return name_ar


func _p24_spawn_elite(task: Dictionary = {}) -> void:
	var target := String(task.get("target", "dancer"))
	if not MONSTER_TYPES.has(target):
		target = "dancer"
	var spawn_pos := Vector2(1150, 450) if target == "dancer" and String(task.get("region", "valley")) in ["", "hub", "valley"] else progression.player_pos + Vector2(300, 0)
	spawn_pos = spawn_pos.clamp(WORLD.position + Vector2(80, 80), WORLD.position + WORLD.size - Vector2(80, 80))
	if task.has("target_pos"):
		task["target_pos"] = [spawn_pos.x, spawn_pos.y]
	_add_monster(target, spawn_pos)
	var m: Dictionary = monsters[monsters.size() - 1]
	m["hp"] = int(round(float(MONSTER_TYPES[target]["hp"]) * 1.8))
	m["max_hp"] = m["hp"]
	m["elite"] = true
	(m["poly"] as Sprite2D).modulate = Color(1.4, 0.8, 0.6)
	_popup("ظهرت نخبة %s!" % String(MONSTER_TYPES[target]["name_ar"]))


func _p24_board_progress(kind: String, target: String, amount := 1) -> void:
	for task in progression.board:
		if String(task.get("state", "")) != "accepted":
			continue
		if String(task.get("kind", "")) == kind and String(task.get("target", "")) == target:
			task["have"] = int(task.get("have", 0)) + amount
	_p24_refresh_tracker()


func _p24_on_dungeon_clear(dungeon_id: String) -> void:
	_p24_board_progress("dungeon", dungeon_id, 1)


func _p24_on_boss_defeated(boss_id: String) -> void:
	_p24_board_progress("boss_echo", boss_id, 1)


func _p24_tracker_task() -> Dictionary:
	for task in progression.board:
		if String(task.get("state", "")) == "accepted":
			return task
	return {}


func _p24_task_pos(task: Dictionary) -> Vector2:
	var raw = task.get("target_pos", null)
	if raw is Vector2:
		return raw
	if raw is Array and raw.size() >= 2:
		return Vector2(float(raw[0]), float(raw[1]))
	return board_pos


func _p24_tracker_text() -> String:
	if _qst_tracked_id() != "": # P2-6 tracked story quest wins the HUD line
		return _qst_tracker_text()
	var task := _p24_tracker_task()
	if task.is_empty():
		if progression.board.is_empty():
			return "الهدف التالي: زر لوح الهمس لمهام منطقتك"
		return "الهدف التالي: اقبل مهمة من لوح الهمس"
	if _p24_task_done(task):
		return "الهدف التالي: استلم مكافأة «%s» من لوح الهمس" % _p24_task_text(task)
	return "الهدف التالي: " + _p24_task_text(task)


func _p24_setup_tracker() -> void:
	if p24_tracker_done or not hud_layer:
		return
	p24_tracker_done = true
	p24_tracker_panel = Panel.new()
	p24_tracker_panel.position = Vector2(1112, 228)
	p24_tracker_panel.size = Vector2(460, 38)
	p24_tracker_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.08, 0.10, 0.82)
	sb.border_color = Color(1.0, 0.36, 0.64, 0.65)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(12)
	p24_tracker_panel.add_theme_stylebox_override("panel", sb)
	hud_layer.add_child(p24_tracker_panel)
	p24_tracker_label = _hud_label(hud_layer, Vector2(1122, 233), Vector2(440, 28), 16, Color("#F2D8A0"))
	p24_tracker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	p24_tracker_label.layout_direction = Control.LAYOUT_DIRECTION_LTR
	p24_tracker_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p24_tracker_label.clip_text = true
	p24_tracker_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	p24_tracker_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	p24_tracker_label.add_theme_constant_override("outline_size", 5)


func _p24_refresh_tracker() -> void:
	# Craft progress is inventory-derived; refresh it before rendering text.
	for task in progression.board:
		if String(task.get("kind", "")) == "craft":
			_p24_task_progress(task)
	if not hud_layer:
		return
	_p24_setup_tracker()
	if p24_tracker_label and is_instance_valid(p24_tracker_label):
		p24_tracker_label.text = _p24_tracker_text()
	var show: bool = game_started and not paused and not service_open and not map_full_open and not (title_panel and title_panel.visible) and not (boss_bar and boss_bar.visible)
	if p24_tracker_panel and is_instance_valid(p24_tracker_panel):
		p24_tracker_panel.visible = show
	if p24_tracker_label and is_instance_valid(p24_tracker_label):
		p24_tracker_label.visible = show


func _p24_tick() -> void:
	_p24_refresh_tracker()


func _qst_load() -> bool:
	if qst_loaded:
		return true
	var f := FileAccess.open("res://data/quests.json", FileAccess.READ)
	if f == null:
		return false
	var parsed = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return false
	qst_data = parsed
	qst_by_id.clear()
	for q in qst_data.get("quests", []):
		if q is Dictionary and String(q.get("id", "")) != "":
			qst_by_id[String(q["id"])] = q
	qst_loaded = not qst_by_id.is_empty()
	return qst_loaded


func _qst_ui(key: String) -> String:
	_qst_load()
	var ui_text := _locf(qst_data.get("ui", {}) as Dictionary, key)
	return ui_text if ui_text != "" else key


func _qst_all() -> Array:
	_qst_load()
	return qst_data.get("quests", [])


func _qst_def(qid: String) -> Dictionary:
	_qst_load()
	return qst_by_id.get(qid, {})


func _qst_ensure_state() -> Dictionary:
	if not (narrative.quest_state is Dictionary):
		narrative.quest_state = {}
	if not (narrative.quest_state.get("active") is Dictionary):
		narrative.quest_state["active"] = {}
	if not (narrative.quest_state.get("completed") is Array):
		narrative.quest_state["completed"] = []
	if not (narrative.quest_state.get("tracked") is String):
		narrative.quest_state["tracked"] = ""
	return narrative.quest_state


func _qst_state(qid: String) -> String:
	var st := _qst_ensure_state()
	if qid in st["completed"]:
		return "completed"
	if (st["active"] as Dictionary).has(qid):
		return "active"
	var def := _qst_def(qid)
	if def.is_empty():
		return "missing"
	var prereq := String(def.get("prereq", ""))
	if prereq != "" and not (prereq in st["completed"]):
		return "locked"
	return "available"


func _qst_event(typ: String, target: String, amount := 1) -> int:
	# Single gameplay hook API. Returns quests advanced.
	_qst_load()
	var st := _qst_ensure_state()
	if typ == "craft" and not (target in progression.crafted_once):
		progression.crafted_once.append(target)
	var advanced := 0
	for qid in (st["active"] as Dictionary).keys().duplicate():
		var def := _qst_def(String(qid))
		var entry: Dictionary = (st["active"] as Dictionary).get(qid, {})
		var progress: Array = entry.get("progress", [])
		var changed := false
		var objectives: Array = def.get("objectives", [])
		for i in range(mini(progress.size(), objectives.size())):
			var obj: Dictionary = objectives[i]
			if String(obj.get("type", "")) != typ:
				continue
			var ot := String(obj.get("target", ""))
			var match_target := ot == target or (typ == "kill" and ot == "boss:any" and target in ["boss:bridge", "boss:nassaj", "boss:ghawwas", "boss:marid", "boss:banna", "boss:katib"])
			if not match_target:
				continue
			var before := int(progress[i])
			progress[i] = mini(before + amount, int(obj.get("need", 1)))
			if int(progress[i]) != before:
				changed = true
		if changed:
			entry["progress"] = progress
			advanced += 1
			_qst_maybe_complete(String(qid))
	if advanced > 0:
		_p24_refresh_tracker()
	return advanced


func _qst_maybe_complete(qid: String) -> bool:
	var st := _qst_ensure_state()
	if not (st["active"] as Dictionary).has(qid):
		return false
	var def := _qst_def(qid)
	var entry: Dictionary = (st["active"] as Dictionary)[qid]
	var progress: Array = entry.get("progress", [])
	var objectives: Array = def.get("objectives", [])
	for i in range(objectives.size()):
		var have: int = int(progress[i]) if i < progress.size() else 0
		if have < int(objectives[i].get("need", 1)):
			return false
	# Complete exactly once: leave active before granting anything.
	(st["active"] as Dictionary).erase(qid)
	if not (qid in st["completed"]):
		(st["completed"] as Array).append(qid)
	for obj in objectives:
		if String(obj.get("type", "")) == "gather" and bool(obj.get("consume", false)):
			progression.add_item(String(obj["target"]), -int(obj.get("need", 1)))
	var reward: Dictionary = def.get("reward", {})
	progression.add_item("seal_fals", int(reward.get("seals", 0)))
	if String(reward.get("item", "")) != "":
		progression.add_item(String(reward["item"]), int(reward.get("item_count", 1)))
	_gain_combat_xp(int(reward.get("xp", 0)))
	narrative.lore_flags["quest_done_" + qid] = true
	narrative.record_helped(String(def.get("npc", ""))) # N01
	if String(st.get("tracked", "")) == qid:
		st["tracked"] = "" # N05: never auto-track the next quest; player chooses
	_popup(_qst_ui("completed_msg_ar") % _locf(def, "title_ar"))
	_update_hud("%s — %s" % [_qst_ui("completed_msg_ar") % _locf(def, "title_ar"), _locf(reward, "text_ar")])
	play_sfx("board_complete")
	_p24_refresh_tracker()
	_r04_check() # R04
	autosave()
	return true


func _qst_progress(qid: String) -> Array:
	var st := _qst_ensure_state()
	var entry: Dictionary = (st["active"] as Dictionary).get(qid, {})
	return entry.get("progress", [])


func _qst_current_objective(qid: String) -> Dictionary:
	var def := _qst_def(qid)
	var progress: Array = _qst_progress(qid)
	var objectives: Array = def.get("objectives", [])
	for i in range(objectives.size()):
		var have: int = int(progress[i]) if i < progress.size() else 0
		if have < int(objectives[i].get("need", 1)):
			var out: Dictionary = objectives[i].duplicate()
			out["have"] = have
			return out
	return {}


func _qst_tracked_id() -> String:
	var qid := String(_qst_ensure_state().get("tracked", ""))
	return qid if _qst_state(qid) == "active" else ""


func _qst_tracker_text() -> String:
	var qid := _qst_tracked_id()
	if qid == "":
		return ""
	var def := _qst_def(qid)
	var obj: Dictionary = _qst_current_objective(qid)
	if obj.is_empty():
		return _qst_ui("tracker_ar") % [_locf(def, "title_ar"), _qst_ui("completed_ar")]
	return _qst_ui("tracker_ar") % [_locf(def, "title_ar"),
		"%s (%d/%d)" % [_locf(obj, "text_ar"), int(obj.get("have", 0)), int(obj.get("need", 1))]]
