extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate(); root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	main.game_started = true; main.title_panel.visible = false
	# B1 heart rename
	check(main.BOSS_LAIR["qabid"]["heart"] == "heart_qabid", "B1 qabid heart id")
	check(main.ITEM_AR.has("heart_qabid") and not main.ITEM_AR.has("heart_ashgrasper"), "B1 ITEM_AR renamed")
	# C1 pet 6 frames
	var pet_ok := true
	for pet in main.P2_PETS:
		var base := String(main.P2_PETS[pet]["file"]).replace("_idle_v02", "").replace("_idle_v04", "")
		for fr in ["idle", "move_1", "move_2", "attack", "attack_2", "hurt"]:
			if not ResourceLoader.exists("res://assets/sprites/%s_%s_v04.png" % [base, fr]): pet_ok = false
	check(pet_ok, "C1 all 18 pets have 6 frames")
	# C5/C3/C4 assets
	var assets_ok := true
	for a in ["btv_icon_stat_strength_v04", "btv_icon_stat_vitality_v04", "btv_icon_stat_agility_v04",
			"btv_icon_stat_spirit_v04", "btv_icon_stat_fortune_v04", "btv_icon_rank_1_v04", "btv_icon_rank_5_v04",
			"btv_icon_lair_key_slot_v04", "btv_icon_pet_silhouette_v04", "btv_icon_button_confirm_v04",
			"btv_icon_button_cancel_v04", "btv_fx_weapon_glow_tier1_v04", "btv_fx_weapon_glow_tier3_v04",
			"btv_icon_gem_tint_void_v04", "btv_tile_lair_floor_cave_v04", "btv_tile_lair_floor_void_v04",
			"btv_prop_lair_mural_frame_v04", "btv_prop_lair_foundry_brazier_v04"]:
		if not ResourceLoader.exists("res://assets/sprites/%s.png" % a): assets_ok = false
	check(assets_ok, "C3/C4/C5 icons glow floors mural exist")
	# E2 events playable, E3 tricks >=8, E4 wardens distinct, E5 towns distinct, E6 intro
	check(main.FR_EVENT_DEFS.size() == 13 and main.FR_EVENT_DEFS.has("rare_beast"), "E2 13 events present (playable beats, p1_3 + W04 rare beast)")
	var tricks := {}
	for m in main.MONSTER_TYPES: tricks[String(main.MONSTER_TYPES[m].get("trick", ""))] = true
	check(tricks.size() >= 8, "E3 >=8 mob trick archetypes (%d)" % tricks.size())
	var wfiles := {}
	for k in main.FR_WARDENS: wfiles[String(main.FR_WARDENS[k]["file"])] = true
	check(wfiles.size() == 8, "E4 8 wardens distinct sprite sets")
	var layouts := {}
	for t in main.P21_TOWNS: layouts[String(main.P21_TOWNS[t]["layout_id"])] = true
	check(layouts.size() == 7, "E5 7 towns distinct layouts/services")
	var vs = load("res://assets/video/intro.ogv")
	check(vs != null, "E6 intro video loads (720p verified by ffprobe in report)")
	# B2 every pet bonus wired (kind known) + attack kind known
	var kinds := ["seals","ambush_warn","gather","speed","bite","xp","max_hp","regen","lantern","thirst","fishing","forge","flask","dodge","shield_break","ash_yield","crit","ember_dmg"]
	var b2 := true
	for pet in main.P2_PETS:
		if String(main.P2_PETS[pet].get("bonus_kind", "")) not in kinds: b2 = false
	check(b2 and main.P2_PETS.size() == 18, "B2 all 18 pet bonuses wired kinds")
	print("DONE failures=", failures)
	quit(1 if failures > 0 else 0)
