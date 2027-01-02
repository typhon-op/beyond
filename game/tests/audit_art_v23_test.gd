extends SceneTree

var failures := 0
func check(cond: bool, name: String) -> void:
	if cond: print("PASS: ", name)
	else: failures += 1; printerr("FAIL: ", name)
func _init() -> void: _run.call_deferred()
func _boot():
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	main.game_started = true
	main.title_panel.visible = false
	return main

func _run() -> void:
	var main = await _boot()
	for pid in main.P2_PETS:
		for frame in ["idle", "move_1", "move_2", "attack"]:
			var path := "res://assets/sprites/btv_pet_%s_%s_v04.png" % [String(pid).replace("pet_", ""), frame]
			check(ResourceLoader.exists(path), "art pet frame " + path)
	for wid in main.WEAPONS:
		var held_path := "res://assets/sprites/btv_held_%s_v04.png" % String(wid).replace("wpn_", "")
		# Bow tiers share the tinted darkwood held pose until dedicated art lands.
		var bow_fallback := String(wid).ends_with("_bow") and ResourceLoader.exists("res://assets/sprites/btv_held_darkwood_bow_v04.png")
		check(ResourceLoader.exists(held_path) or bow_fallback, "art held weapon " + wid)
	for fam in ["foundry", "cave_forest", "cave_marsh", "ruin_desert", "ruin", "ruin_void", "cave_ash", "cave_east", "ruin_white", "ruin_drowned"]:
		check(ResourceLoader.exists("res://assets/sprites/btv_prop_lair_door_%s_v04.png" % fam), "art lair door " + fam)
		check(ResourceLoader.exists("res://assets/sprites/btv_tile_lair_%s_v04.png" % fam), "art lair tile " + fam)
	for look in ["ash_smith", "marsh", "desert", "frost", "archive", "void"]:
		for layer in ["armor", "helm"]:
			check(ResourceLoader.exists("res://assets/sprites/btv_hero_%s_%s_idle_down_v04.png" % [layer, look]), "art hero layer " + layer + " " + look)
	main.progression.add_item("armor_void", 1); main.progression.equip_gear("armor_void")
	main.progression.add_item("crown_void", 1); main.progression.equip_gear("crown_void")
	main.progression.equipped_weapon = "wpn_storm_sword" # hammers are drawn in the hero frames
	main._apply_hero_look()
	var mat := main.hero.material as ShaderMaterial
	check(mat != null and mat.get_shader_parameter("armor_on") == 1.0 and mat.get_shader_parameter("accent_on") == 1.0 and main.hero_weapon_spr.visible, "art hero look changes on equip")

	print("DONE failures=", failures)
	quit(1 if failures > 0 else 0)
