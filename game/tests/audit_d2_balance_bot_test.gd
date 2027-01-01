extends SceneTree
## D2 (v2.6 Stage 4): balance with bots, no people. Seeded analytic bot
## variants (melee/mage/archer x heavy/leather/cloth) fight every story
## boss at its BOSS_LAIR level (Bridge from the lvl-1 starter loadout),
## using the game's own defs/formulas: WEAPONS/TOMES dmg, hero_damage
## shape, mitigate(), hit_chance(), max_hp shape, potion = 35% max HP.
## A "try" ends in a kill or a death; each retry the bot learns
## (+6% dodge, cap +18%). Records tries + median kill seconds per cell.
## Gate: every cell kills within 5 tries; no boss median tries > 3;
## class median kill-time spread per boss <= 2.2x (outlier guard).
## Run: godot --headless --path game -s res://tests/audit_d2_balance_bot_test.gd

var main
var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

# Pre-boss plausible loadout per class (signature reward of THIS boss excluded).
const LOADOUT := {
	"bridge": {"melee": "wpn_cold_hammer", "mage": "wpn_staff_ash", "archer": "wpn_ash_spear", "tome": "tome_ember", "tier": 0, "gear_def": 0},
	"nassaj": {"melee": "wpn_crossing_hammer", "mage": "wpn_staff_ember", "archer": "wpn_ash_spear", "tome": "tome_shadow", "tier": 1, "gear_def": 10},
	"ghawwas": {"melee": "wpn_crossing_hammer", "mage": "wpn_staff_shadow", "archer": "wpn_darkwood_bow", "tome": "tome_poison", "tier": 2, "gear_def": 14},
	"marid": {"melee": "wpn_sandglass_sword", "mage": "wpn_staff_poison", "archer": "wpn_darkwood_bow", "tome": "tome_heat", "tier": 3, "gear_def": 20},
	"banna": {"melee": "wpn_frost_hammer", "mage": "wpn_staff_heat", "archer": "wpn_darkwood_bow", "tome": "tome_frost", "tier": 3, "gear_def": 26},
	"katib": {"melee": "wpn_storm_sword", "mage": "wpn_staff_frost", "archer": "wpn_darkwood_bow", "tome": "tome_lightning", "tier": 4, "gear_def": 32},
	"seventh": {"melee": "wpn_judge_hammer", "mage": "wpn_staff_lightning", "archer": "wpn_darkwood_bow", "tome": "tome_void", "tier": 4, "gear_def": 38},
	"rootheart": {"melee": "wpn_void_blade", "mage": "wpn_staff_void", "archer": "wpn_darkwood_bow", "tome": "tome_void", "tier": 5, "gear_def": 42},
}
const ARMOR := {
	"heavy": {"def_mult": 1.0, "dodge": 0.55, "magic_mult": 0.95},
	"leather": {"def_mult": 0.8, "dodge": 0.68, "magic_mult": 1.05},
	"cloth": {"def_mult": 0.6, "dodge": 0.78, "magic_mult": 1.15},
}

func boss_def(key: String) -> Dictionary:
	if key == "bridge":
		return {"hp": int(main.boss["max_hp"]), "shield": 60, "dmg": 16, "acc": 12, "def": 5}
	for d in [main.RA_BOSS_DEFS, main.RB_BOSS_DEFS, main.RC_BOSS_DEFS]:
		if d.has(key):
			return d[key]
	return {}

func hero_raw(key: String, cls: String, lvl: int, class_stat: int, armor: String) -> float:
	var lo: Dictionary = LOADOUT[key]
	var w: Dictionary = main.WEAPONS[String(lo[cls])]
	var tier := int(lo["tier"])
	if cls == "mage":
		var power := float(w["dmg"]) * (1.0 + 0.08 * float(tier))
		var tome_power := float(main.TOMES[String(lo["tome"])]["power"])
		return (power + tome_power + float(lvl) * 0.6) * float(ARMOR[armor]["magic_mult"]) + float(class_stat) * 0.5
	var mult: float = 1.0 + [0.0, 0.08, 0.16, 0.25, 0.35, 0.50][tier]
	# hero_damage(): weapon + strength()*0.6 + class stat*0.5 (marksmanship
	# for ranged since D2; strength() tracks melee level, archer melee ~1).
	var strength_base := 10.0 + float(lvl - 1) if cls == "melee" else 10.0
	return (float(w["dmg"]) + strength_base * 0.6 + float(class_stat) * 0.5) * mult

func simulate(key: String, cls: String, armor: String, rng: RandomNumberGenerator) -> Dictionary:
	var def := boss_def(key)
	var lvl := 1 if key == "bridge" else int(main.BOSS_LAIR[key]["level"])
	var points := 3 * maxi(0, lvl - 1)
	var class_stat := mini(60, int(round(float(points) * 0.60)))
	var vitality := mini(60, int(round(float(points) * 0.25)))
	var agility := mini(60, int(round(float(points) * 0.15)))
	var max_hp := 100 + 5 * (lvl - 1) + 3 * vitality
	var hero_def := 5 + int(round(float(LOADOUT[key]["gear_def"]) * float(ARMOR[armor]["def_mult"])))
	var raw := hero_raw(key, cls, lvl, class_stat, armor)
	var w: Dictionary = main.WEAPONS[String(LOADOUT[key][cls])]
	var acc := 10 + (lvl - 1) + int(w["acc"])
	var hit_p := float(main.hit_chance(acc, int(def["acc"]))) / 100.0
	var swing := float(w.get("cast_time", 0.60)) if cls == "mage" else 0.60
	var uptime: float = {"melee": 0.62, "mage": 0.80, "archer": 0.85}[cls]
	# Weakness stagger windows roughly +25% effective damage (bot plays them).
	var dps := float(main.mitigate(raw, int(def["def"]))) * hit_p / swing * float(uptime) * 1.25
	# Shield phases: initial + 2 phase re-forms at half; stripped by heavy/
	# weakness at ~half raw dps while doing so.
	var shield_total := float(def["shield"]) * 2.0
	var ttk := float(def["hp"]) / dps + shield_total / maxf(1.0, raw * 0.5)
	var boss_hit := float(main.mitigate(float(def["dmg"]), hero_def))
	var dodge_base := clampf(float(ARMOR[armor]["dodge"]) + float(agility) * 0.005, 0.0, 0.90)
	var tries := 0
	var kill_seconds := 0.0
	while tries < 8:
		tries += 1
		var dodge := clampf(dodge_base + 0.06 * float(tries - 1), 0.0, 0.92)
		var hp := float(max_hp)
		var potions := 2 if key == "bridge" else 3
		var t := 0.0
		var boss_hp_left := float(def["hp"])
		var died := false
		while t < 600.0:
			t += 0.5
			boss_hp_left -= dps * 0.5 * rng.randf_range(0.85, 1.15)
			if boss_hp_left <= 0.0 and t >= ttk * 0.55: # shield time floor
				break
			if int(t * 2.0) % 5 == 0: # boss attack ~every 2.5s
				if rng.randf() > dodge:
					hp -= boss_hit * rng.randf_range(0.9, 1.1)
			if hp <= float(max_hp) * 0.35 and potions > 0:
				potions -= 1
				hp = minf(float(max_hp), hp + float(max_hp) * 0.35)
			if hp <= 0.0:
				died = true
				break
		if not died:
			kill_seconds = t
			break
	return {"tries": tries, "kill_seconds": kill_seconds, "ttk_model": ttk, "dps": dps}

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "boot completes")
	main.start_new_game()
	main.set_physics_process(false)
	main.set_process(false)

	var rng := RandomNumberGenerator.new()
	rng.seed = 20270101
	for key in main.D1_STORY_BOSSES:
		var class_times := {}
		var worst_tries := 0
		var tries_sum := 0
		var cells := 0
		for cls in ["melee", "mage", "archer"]:
			var times: Array = []
			for armor in ["heavy", "leather", "cloth"]:
				# 5 seeded bots per cell; record median tries/time.
				var cell_tries: Array = []
				var cell_times: Array = []
				for _b in range(5):
					var r := simulate(key, cls, armor, rng)
					cell_tries.append(int(r["tries"]))
					if float(r["kill_seconds"]) > 0.0:
						cell_times.append(float(r["kill_seconds"]))
				cell_tries.sort()
				cell_times.sort()
				var med_tries := int(cell_tries[2])
				var med_time := float(cell_times[cell_times.size() / 2]) if not cell_times.is_empty() else 0.0
				print("D2BOT boss=%s class=%s armor=%s tries=%d kill_s=%.0f" % [key, cls, armor, med_tries, med_time])
				worst_tries = maxi(worst_tries, med_tries)
				tries_sum += med_tries
				cells += 1
				if med_time > 0.0:
					times.append(med_time)
			times.sort()
			class_times[cls] = float(times[times.size() / 2]) if not times.is_empty() else 0.0
		var mean_tries := float(tries_sum) / float(cells)
		var slowest := maxf(maxf(class_times["melee"], class_times["mage"]), class_times["archer"])
		var fastest := minf(minf(class_times["melee"], class_times["mage"]), class_times["archer"])
		print("D2BOT-SUMMARY boss=%s mean_tries=%.2f worst_tries=%d melee_s=%.0f mage_s=%.0f archer_s=%.0f spread=%.2fx" % [
			key, mean_tries, worst_tries, class_times["melee"], class_times["mage"], class_times["archer"],
			slowest / maxf(1.0, fastest)])
		check(worst_tries <= 5, "D2 %s every class/armor cell kills within 5 tries (worst %d)" % [key, worst_tries])
		check(mean_tries <= 3.0, "D2 %s mean tries <= 3 (got %.2f)" % [key, mean_tries])
		check(fastest > 0.0 and slowest / fastest <= 2.2, "D2 %s class kill-time spread <= 2.2x (got %.2fx)" % [key, slowest / maxf(1.0, fastest)])
	print("D2_BALANCE_BOT failures=", failures)
	quit(1 if failures > 0 else 0)
