extends SceneTree
# Set bonuses must be real (2027-01-02 audit): every SET_DEFS promise maps to
# a SET_EFFECTS entry, and wearing 2/4 pieces moves the actual stat APIs that
# combat/movement/XP hooks read. Text-only bonuses fail here.
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()

func _equip_set(pd, set_id: String, pieces: int) -> void:
	# One piece per slot: some sets have two armors/trinkets, and equipping
	# both would overwrite the slot instead of raising the set count.
	var done := 0
	var slots := {}
	for id in pd.GEAR_DEF:
		if done >= pieces: break
		if pd.gear_set(id) == set_id and not slots.has(pd.gear_slot(id)):
			slots[pd.gear_slot(id)] = true
			pd.add_item(id, 1)
			pd.equip_gear(id)
			done += 1

func _run() -> void:
	var PD = load("res://scripts/progression_data.gd")
	# Baseline: nothing worn = no bonus anywhere.
	var pd = PD.new()
	check(pd.set_damage_mult() == 1.0 and pd.set_taken_mult() == 1.0 and pd.set_speed_mult() == 1.0, "SET baseline mults 1.0")
	check(pd.set_hp_bonus() == 0 and pd.set_xp_bonus() == 0.0, "SET baseline hp/xp 0")
	check(pd.SET_EFFECTS.size() == pd.SET_DEFS.size(), "SET every set has effects")
	# Every set: 2pc and 4pc each carry a real effect, and the worn APIs move.
	for set_id in pd.SET_DEFS:
		check(pd.SET_EFFECTS.has(set_id), "SET %s effects exist" % set_id)
		check(not pd.SET_EFFECTS[set_id]["2"].is_empty(), "SET %s 2pc effect" % set_id)
		check(not pd.SET_EFFECTS[set_id]["4"].is_empty(), "SET %s 4pc effect" % set_id)
		check(String(pd.SET_DEFS[set_id]["bonus2_ar"]) != "" and String(pd.SET_DEFS[set_id]["bonus4_ar"]) != "", "SET %s bonus text" % set_id)
		var p2 = PD.new()
		_equip_set(p2, set_id, 2)
		var moved2: bool = p2.set_damage_mult() > 1.0 or p2.set_taken_mult() < 1.0 or p2.set_speed_mult() > 1.0 or p2.set_hp_bonus() > 0 or p2.set_xp_bonus() > 0.0 or p2.set_effect("dodge_cd") > 0.0 or p2.set_effect("magic") > 0.0
		check(p2.set_count(set_id) == 2 and moved2, "SET %s 2pc moves a stat" % set_id)
		check(p2.set_defence_bonus() == 3, "SET %s 2pc +3 defence" % set_id)
		var p4 = PD.new()
		_equip_set(p4, set_id, 4)
		var total := 0.0
		for key in ["dmg", "taken", "speed", "dodge_cd", "magic", "xp"]:
			total += p4.set_effect(key)
		check(p4.set_count(set_id) == 4 and (total > 0.0 or p4.set_hp_bonus() > 0), "SET %s 4pc cumulative effect" % set_id)
		check(p4.set_defence_bonus() == 6, "SET %s 4pc +6 defence" % set_id)
	# Spot-check exact promised values through the real stat APIs.
	var v = PD.new(); _equip_set(v, "valley", 4)
	check(absf(v.set_damage_mult() - 1.20) < 0.001, "SET valley 4pc damage +20%")
	var m = PD.new(); _equip_set(m, "marsh", 4)
	check(absf(m.set_taken_mult() - 0.90) < 0.001 and m.set_hp_bonus() == 20, "SET marsh taken -10% hp +20")
	check(m.max_hp() == PD.new().max_hp() + 20, "SET marsh max_hp includes bonus")
	var t = PD.new(); _equip_set(t, "throne", 4)
	check(absf(t.set_xp_bonus() - 0.10) < 0.001, "SET throne 4pc xp +10% kept")
	var n = PD.new(); _equip_set(n, "nebula", 2)
	check(n.dodge_cooldown_mult() < PD.new().dodge_cooldown_mult(), "SET nebula dodge cooldown down")
	var r = PD.new(); _equip_set(r, "ruins", 2)
	check(r.magic_damage_mult() > PD.new().magic_damage_mult(), "SET ruins magic up")
	var d = PD.new(); _equip_set(d, "reed", 2)
	check(absf(d.set_speed_mult() - 1.12) < 0.001, "SET reed speed +12%")
	# Unequipping removes the bonus (derived, never saved).
	v.unequip_gear("armor"); v.unequip_gear("helm")
	check(v.set_count("valley") == 2 and absf(v.set_damage_mult() - 1.10) < 0.001, "SET bonus drops with pieces")
	print("SET BONUSES DONE failures=", failures)
	quit(1 if failures > 0 else 0)
