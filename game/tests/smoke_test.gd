extends SceneTree
## Headless smoke test: godot --headless --path game -s res://tests/smoke_test.gd
## Cycle 1.5: combat/meter/status/monsters/nodes/recipe/XP/memory/death/save.

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _boot_i in range(900):
		if main.vrisk_boot_ready: break
		await process_frame
	check(main.vrisk_boot_ready and main.vrisk_boot_layer == null, "vrisk staged boot loading completes")
	check(main.title_panel.visible and not main.game_started, "title screen shows first")
	check(main.lt_active and main.lt_dim.visible and main.lt_backing.visible, "lt live title dim+backing over world")
	check(main.fr_title_art == null or not main.fr_title_art.visible, "lt key art hidden, live world behind title")
	check(main.lt_particles != null and main.lt_particles.emitting, "lt ember particles emitting on title")
	check(main.camera.zoom.x < 1.5 and main.camera.position.distance_to(main.lt_cam_center) <= 210.0, "lt camera pans hub at wider zoom")
	check(main.hud_controls.size() > 10 and main.hud_controls.all(func(c): return not c.visible), "HUD/touch hidden on title")
	check(main.seam_overlays >= 12, "hub/valley seam blend overlays present")
	check(main.continue_btn != null, "continue button exists")
	# Soufiane v0.7: settings from title = pure settings (no save/load/quit), mute checkbox visible
	main.toggle_pause(true, true)
	check(main.settings_only and main.pause_panel.visible, "title settings opens settings-only")
	check(not main.setting_controls["btn_حفظ"].visible and not main.setting_controls["btn_تحميل"].visible and not main.setting_controls["btn_خروج"].visible, "title settings hides save/load/quit")
	check(main.setting_controls["mute"].visible and main.setting_controls["mute"].has_theme_icon_override("unchecked"), "mute checkbox visible with icon")
	check(main.setting_controls["btn_متابعة"].visible and main.setting_controls["btn_متابعة"].text == "رجوع", "title settings back button")
	check(main.setting_controls["fps_label"].visible and main.setting_controls["fps_label"].text == "معدل الإطارات", "fps Arabic label visible in settings")
	check(main.setting_controls["fps_30"].visible and main.setting_controls["fps_60"].visible and main.setting_controls["fps_30"].text.contains("30") and main.setting_controls["fps_60"].text.contains("60"), "fps 30/60 choices visible in settings")
	main.setting_controls["fps_30"].button_pressed = true
	var fps_saved = JSON.parse_string(FileAccess.open(main.SETTINGS_PATH, FileAccess.READ).get_as_text())
	check(int(main.settings["fps_cap"]) == 30 and Engine.max_fps == 30 and main.setting_controls["fps_30"].button_pressed and not main.setting_controls["fps_60"].button_pressed, "fps 30 selected and applied to Engine.max_fps")
	check(int(fps_saved.get("fps_cap", 0)) == 30, "fps 30 saved in settings")
	main.setting_controls["fps_60"].button_pressed = true
	fps_saved = JSON.parse_string(FileAccess.open(main.SETTINGS_PATH, FileAccess.READ).get_as_text())
	check(int(main.settings["fps_cap"]) == 60 and Engine.max_fps == 60 and main.setting_controls["fps_60"].button_pressed and not main.setting_controls["fps_30"].button_pressed, "fps 60 selected and applied to Engine.max_fps")
	check(int(fps_saved.get("fps_cap", 0)) == 60, "fps 60 saved in settings")
	main.settings["fps_cap"] = 0; main._apply_settings(); main._fps_refresh_buttons()
	check(int(main.settings["fps_cap"]) == 60 and Engine.max_fps == 60 and main.setting_controls["fps_60"].button_pressed, "fps legacy unlimited normalizes to 60")
	main._save_settings()
	main.toggle_pause(false)
	check(main.title_panel.visible and not main.game_started, "title settings returns to title")
	main.start_new_game()
	check(main.progression.player_pos == Vector2(400, 680), "spawn in open hub plaza outdoors")
	check(main.minimap_cells.size() == 216 and main.minimap_hero.visible and main.minimap_cells[0].visible, "minimap region tint cells + hero dot visible")
	check(main.hud_inv.get_theme_font_size("font_size") >= 16 and main.hud_status.get_theme_font_size("font_size") >= 20, "HUD text larger")
	check(main.game_started and not main.title_panel.visible, "new game starts from title")
	check(not main.lt_active and not main.lt_dim.visible and main.camera.zoom.x == 1.5, "lt live title off in game, camera restored")
	check(main.touch_buttons["attack"].visible and (main.touch_buttons["dodge"].get_meta("ctl_label") as Label).text == "تفادي", "touch HUD visible in game, dodge label fixed")
	for bk in ["attack", "swap", "dodge", "heavy"]:
		var bb: Button = main.touch_buttons[bk]
		var bvis: Vector2 = bb.get_meta("ui_visible_size") if bb.has_meta("ui_visible_size") else bb.size
		var bcen := bb.position + bb.size * 0.5
		check(bcen.x + bvis.x * 0.5 <= 1544.0 and bcen.y + bvis.y * 0.5 <= 844.0, "safe margin " + bk)
	check(main.hud_region_bg != null and main.hud_hp_text.layout_direction == Control.LAYOUT_DIRECTION_LTR, "region backing + LTR HP numbers")
	check(main.camera != null and main.camera.zoom.x > 1.0, "camera follow with zoom")
	check(main.icon_labels.size() == 5, "HUD inventory icons present")
	check(main.music_region == "hub" and main.music_current >= 0, "hub music playing")
	for path in ["res://assets/sprites/btv_decal_ember_patch_v01.png","res://assets/sprites/btv_fx_ember_projectile_v01.png","res://assets/sprites/btv_prop_ash_pile_v01.png","res://assets/sprites/btv_ui_thumbstick_base_v01.png","res://assets/sprites/btv_launcher_icon_192_v01.png","res://assets/sprites/btv_char_hero_walk_down_4_v01.png","res://assets/sprites/btv_char_hero_attack_up_v01.png","res://assets/audio/mus_hub_loop.ogg","res://assets/audio/mus_valley_loop.ogg"]:
		check(ResourceLoader.exists(path), "asset exists " + path.get_file())
	main.settings["music"] = 0.5; main.settings["vibration"] = false
	main._apply_settings(); main._save_settings()
	var saved_settings = JSON.parse_string(FileAccess.open(main.SETTINGS_PATH, FileAccess.READ).get_as_text())
	check(float(saved_settings["music"]) == 0.5 and saved_settings["vibration"] == false, "settings persisted (slider+vibration)")
	main.settings["vibration"] = true; main._save_settings()
	check(main.autosave() and FileAccess.file_exists(main.SAVE_PATH), "autosave writes save")
	# collision: hero pushed out of flame obstacle
	main.progression.player_pos = main.flame_pos + Vector2(5, 0)
	main._resolve_collision()
	check(main.progression.player_pos.distance_to(main.flame_pos) >= 33.0, "collision pushes hero out of flame")
	# prompt contextual, no keyboard hints
	main.progression.player_pos = main.anvil_pos + Vector2(50, 0)
	main._update_prompt()
	check(main.prompt_label.text.contains("السندان") and not main.prompt_label.text.contains("(C)"), "context prompt touch-friendly")
	# first-sword ore guarantee: two iron nodes >= 3 ore
	main.progression.inventory["mat_cold_iron_ore"] = 0
	main.progression.inventory["wpn_cold_sword"] = 0
	for ni in range(2):
		var nd = main.nodes[ni]
		nd["depleted"] = false; nd["strikes_left"] = 3
		for i in range(3): main.strike_node(nd)
	check(main.progression.count("mat_cold_iron_ore") >= 3, "first two iron nodes guarantee >=3 ore")
	# memory card is a non-blocking toast (story follows player, never gates)
	main.memory_card.visible = true
	main.memory_timer = 0.01
	main._process(0.02)
	check(not main.memory_card.visible, "memory card auto-dismisses, never modal")
	# potion
	main.progression.hero_hp = 50
	check(main.use_potion() and main.progression.hero_hp == 50 + int(round(main.progression.max_hp() * 0.35)), "potion heals 35%")
	main.rng.seed = 42
	main.force_hit = true
	check(main.narrative_json.has("npc_dialogue"), "narrative_data.json loaded")
	check(main.audio_ready and main.sfx_streams.size() >= 25, "VS SFX streams loaded")
	check(main.sfx_pool.size() >= 8, "SFX pool >=8 players")
	check(AudioServer.get_bus_index("SFX") >= 0 and AudioServer.get_bus_index("Ambience") >= 0 and AudioServer.get_bus_index("UI") >= 0 and AudioServer.get_bus_index("Music") >= 0, "audio buses SFX/Ambience/UI/Music")
	check(main.amb_region == "hub" and main.amb_current >= 0, "hub ambience playing")
	main.play_sfx("ui_click")
	main._set_ambience("valley")
	check(main.amb_region == "valley", "ambience crossfade to valley")
	main._set_ambience("hub", true)
	check(main.monsters.size() >= 8, "8 monsters (4 crawler/3 dancer/1 blower)")
	check(main.nodes.size() >= 8, "8 nodes (3 iron/1 rich/4 trees)")
	check(main.progression.max_hp() == 100 and main.HERO_SPEED == 155.0, "hero HP100 speed155 playtest traversal")
	check(main.SWING_TIME == 0.60, "swing 0.60s")
	check(main.hit_chance(10, 6) == 83 and main.hit_chance(0, 100) == 50, "hit chance formula+clamp")
	check(main.mitigate(14.0, 2) == 13, "mitigation formula")
	check(ProgressionData.xp_to_next(1) == 40 and ProgressionData.xp_to_next(2) == 80, "XP curve")
	# dialogue + repeat line
	var line: String = main.rasif_line()
	check(line.contains("رائحة طين"), "rasif first-visit line")
	check(main.rasif_line().contains("النار الزرقاء"), "rasif repeat line")
	# mining: 3 strikes depletes, memory fragment fires on first ore
	var iron = main.nodes[0]
	main.progression.player_pos = iron["pos"]
	for i in range(3):
		main.strike_node(iron)
	check(iron["depleted"], "iron node depletes after 3 strikes")
	check(main.progression.count("mat_cold_iron_ore") >= 1, "mining yields ore")
	check("memory_fragment_01_anvil" in main.narrative.memory_fragments, "memory fragment triggered")
	check(main.progression.skill_xp["mining"] >= 10, "mining XP awarded")
	# give exact recipe, craft at anvil logic
	main.progression.inventory["mat_cold_iron_ore"] = 3
	main.progression.inventory["mat_ash_wood"] = 1
	check(main.craft_sword(), "craft cold iron sword (3 ore+1 wood)")
	check(main.progression.count("wpn_cold_sword") == 1, "sword in inventory")
	check(main.progression.equipped_weapon == "wpn_cold_sword", "sword auto-equipped")
	check(main.progression.skill_xp["smithing"] == 25, "smithing XP 25")
	check(not main.craft_sword(), "craft fails without materials")
	# combat vs crawler: arc, meter gain, bleed buildup, kill, drops, XP
	var crawler = main.monsters[0]
	main.progression.player_pos = crawler["pos"] + Vector2(-30, 0)
	main.hero_facing = Vector2.RIGHT
	var hp_before: int = crawler["hp"]
	main.attack_timer = 0.0
	check(main.try_attack(), "hold-attack hits in arc")
	check(int(crawler["hp"]) < hp_before, "crawler took damage")
	check(main.meter >= 8.0, "meter +8 on landed hit")
	# arc rejection: face away
	main.hero_facing = Vector2.LEFT
	main.attack_timer = 0.0
	check(not main.try_attack(), "attack misses outside 110deg arc")
	main.hero_facing = Vector2.RIGHT
	for i in range(12):
		main.attack_timer = 0.0
		main.try_attack()
		if not crawler["alive"]:
			break
	check(not crawler["alive"], "crawler dies")
	check(main.td_drops.size() >= 1, "crawler loot falls as world drop")
	main._td_flush_drops(0.0)
	check(main.progression.count("seal_fals") >= 1, "crawler drops seals")
	check(main.progression.skill_xp["melee"] >= 12, "melee XP on kill")
	# blunt stun: hammer, 4 hits = 100 buildup
	main.progression.equipped_weapon = "wpn_cold_hammer"
	var dancer = main.monsters[4]
	main.progression.player_pos = dancer["pos"] + Vector2(-30, 0)
	for i in range(4):
		main.attack_timer = 0.0
		main.try_attack()
	check(float(dancer["stun"]) > 0.0 or not dancer["alive"], "blunt stun triggers at 100 buildup")
	# blower shield: normal hits absorbed, heavy strips
	var blower = main.monsters[7]
	main.progression.player_pos = blower["pos"] + Vector2(-30, 0)
	var bhp: int = blower["hp"]
	main.attack_timer = 0.0
	main.try_attack()
	check(int(blower["hp"]) == bhp and int(blower["shield"]) == 30, "elemental shield absorbs normal hits")
	check(not main.try_heavy(), "heavy blocked below 100 meter")
	main.meter = 100.0
	check(main.try_heavy(), "heavy fires at 100 meter")
	main.heavy_windup = 0.0
	main._physics_process(0.01)
	check(int(blower["shield"]) == 0, "heavy strips elemental shield")
	check(int(blower["hp"]) < bhp, "heavy damages blower")
	check(main.meter == 0.0, "heavy consumes meter")
	# dodge i-frames
	main.dodge_cooldown = 0.0
	check(main.try_dodge(), "dodge starts")
	var hero_hp_before: int = main.progression.hero_hp
	check(not main.damage_hero(50, 99), "dodge i-frames negate damage")
	check(main.progression.hero_hp == hero_hp_before, "hero HP unchanged in dodge")
	main.dodge_timer = 0.0
	check(main.damage_hero(6, 8), "telegraphed strike damages hero")
	# death -> ash pile + respawn at flame
	main.progression.inventory["seal_fals"] = 20
	main.progression.hero_hp = 1
	main.damage_hero(50, 99)
	check(main.progression.ash_pile_seals == 10, "death drops half seals as ash pile")
	check(main.progression.hero_hp == main.progression.max_hp(), "respawn full HP at blue flame")
	main.progression.player_pos = main.progression.ash_pile_pos
	check(main.interact() == "ash_pile", "ash pile recovered")
	check(main.progression.count("seal_fals") == 20, "seals restored")
	# XP level-up
	var mining_before: int = main.progression.skill_level("mining")
	var gained: int = main.progression.add_xp("mining", ProgressionData.xp_to_next(mining_before))
	check(gained >= 1 and main.progression.skill_level("mining") > mining_before, "skill level-up from XP curve")
	# pause/settings real controls
	main._input(_key_event("pause_game"))
	check(main.paused and main.pause_panel.visible, "pause/settings panel opens")
	check(main.setting_controls.has("master") and main.setting_controls.has("vibration"), "settings sliders+toggles exist")
	var sl: HSlider = main.setting_controls["master"]
	var sll: Label = main.setting_controls["master_label"]
	check(sll.position.x >= sl.position.x + sl.size.x + 24.0, "settings label clear of slider track")
	var exit_btn: Button = main.setting_controls["btn_خروج"]
	check(exit_btn.position.y + exit_btn.size.y <= main.pause_panel.position.y + main.pause_panel.size.y - 12.0, "exit button inside pause panel")
	main._input(_key_event("pause_game"))
	check(not main.paused, "pause closes")
	# save/load separation; meter not saved
	main.meter = 77.0
	var test_path := "user://smoke_save.json"
	check(main.save_game(test_path), "save_game writes JSON")
	var f := FileAccess.open(test_path, FileAccess.READ)
	var parsed = JSON.parse_string(f.get_as_text())
	check(parsed is Dictionary and parsed.has("progression") and parsed.has("narrative"), "separate progression/narrative keys")
	check(not parsed["progression"].has("seen_dialogue"), "progression has no narrative state")
	check(not parsed["progression"].has("meter"), "meter runtime-only, not saved")
	main.progression.inventory["mat_cold_iron_ore"] = 99
	check(main.load_game(test_path), "load_game reads JSON")
	check(main.progression.count("mat_cold_iron_ore") != 99, "load restores inventory")
	check(main.meter == 0.0, "meter resets on load")
	# corrupt main save -> backup restore
	main.save_game(main.SAVE_PATH)
	main.progression.inventory["mat_cold_iron_ore"] = 7
	main.save_game(main.SAVE_PATH)
	var bad := FileAccess.open(main.SAVE_PATH, FileAccess.WRITE)
	bad.store_string("{corrupt"); bad.close()
	check(main.load_game(main.SAVE_PATH), "corrupt save falls back to backup")

	# ===== VERTICAL SLICE =====
	check(main.monsters.size() >= 10, "VS extra valley monsters")
	check(main.boss.get("alive", false) and int(main.boss["hp"]) == 1050, "boss haris aljisr HP1050 P0-4 starter tune")
	check(main.boss["anchors"].size() == 4, "boss 4 chain anchors")
	# bank deposit/withdraw
	main.progression.inventory["mat_cold_iron_ore"] = 5
	main._vs_bank_deposit()
	check(main.progression.count("mat_cold_iron_ore") == 0 and int(main.progression.bank.get("mat_cold_iron_ore",0)) == 5, "bank deposit")
	main._vs_bank_withdraw()
	check(main.progression.count("mat_cold_iron_ore") == 5, "bank withdraw")
	# board generate/accept/claim gather
	main._vs_board_generate()
	check(main.progression.board.size() == 6, "board 6 regional tasks P2-4")
	main.progression.board[1]["state"] = "accepted"
	main.progression.inventory[String(main.progression.board[1]["target"])] = 99
	var din_before: int = main.progression.count("seal_fals")
	main._vs_board_action(1)
	check(main.progression.board.size() == 5 and main.progression.count("seal_fals") > din_before, "board gather claim pays")
	# shop buy/sell
	main.progression.inventory["seal_fals"] = 500
	check(main._vs_buy("tome_ember", 10) and main.progression.count("tome_ember") >= 1, "shop buy tome")
	main.progression.inventory["mat_warm_ash"] = 3
	check(main._vs_sell_all() > 0, "shop sell materials")
	# qatir upgrade + smelt
	main.progression.inventory["mat_cold_iron_ore"] = 10
	main.progression.inventory["seal_fals"] = 500
	check(main._vs_upgrade_weapon() and int(main.progression.upgrades.get(main.progression.equipped_weapon,0)) == 1, "qatir upgrade +1")
	check(main._vs_smelt() and main.progression.count("mat_cold_iron_bar") >= 1, "smelt bar")
	# fishing cast/bite/catch + cooking
	main.progression.player_pos = main.pool_pos
	check(main.interact() == "fishing_cast", "fishing cast at pool")
	main.fishing_state = "bite"
	var caught: String = main.interact()
	check(caught.begins_with("caught_"), "fishing catch on bite")
	main.progression.inventory["fish_ash"] = 1
	main.progression.inventory["fish_smoke"] = 0
	main.progression.inventory["food_ash_fish"] = 0
	main.progression.player_pos = main.flame_pos + Vector2(50, 0)
	check(main.interact() == "flame_menu" and main.service_open and main.progression.count("fish_ash") == 1, "p0-6 flame menu instead of auto-cook")
	for fb in main.service_buttons:
		if is_instance_valid(fb) and (fb as Button).text.contains("اطبخ"): (fb as Button).pressed.emit()
	await process_frame
	check(main.progression.count("food_ash_fish") >= 1 and not main.service_open, "cooking at flame via menu")
	# shrine rest/travel/respec
	main.progression.hero_hp = 10
	main._vs_rest_shrine("valley")
	check(main.progression.hero_hp == main.progression.max_hp() and "valley" in main.progression.lit_shrines, "shrine rest heals+lights")
	main._vs_travel("hub")
	check(main.progression.player_pos.x < 800.0, "shrine fast travel hub")
	# skills/perks/hotbar/inventory/minimap UI
	main.progression.add_xp("melee", 3000)
	check(main.progression.skill_level("melee") >= 5 and main.progression.perk_points("melee") >= 1, "perk point at melee 5")
	main._vs_open_skills()
	check(main.service_open, "skills panel opens")
	main._vs_close_service()
	main._vs_open_inventory()
	check(main.service_open, "inventory panel opens")
	check(main.service_body.text.contains("\u2066") and main.service_body.text.contains("\u2069"), "inventory counts bidi-isolated")
	main._vs_close_service()
	check(main.hotbar_buttons.size() == 4 and main.minimap_bg != null, "hotbar 4 + minimap present")
	main.progression.hero_hp = 50
	main.progression.inventory["food_ash_fish"] = 1
	main._vs_use_hotbar(1)
	check(main.progression.hero_hp == 80, "hotbar food heals 30")
	# NPC service panels
	main.progression.player_pos = main.qatir_pos + Vector2(50, 0)
	check(main.interact() == "qatir" and main.service_open, "qatir service opens")
	main._vs_close_service()
	main.progression.player_pos = main.shuaa_pos + Vector2(50, 0)
	check(main.interact() == "shop" and main.service_open, "shuaa shop opens")
	main._vs_close_service()
	# BOSS fight: trigger, shield, anchor weakness, phases, loot, echo
	main._vs_boss_reset()
	main.progression.player_pos = Vector2(2100, 450)
	main._vs_physics(0.016)
	check(main.boss_active, "boss triggers on deck")
	var boss_hp0: int = main.boss["hp"]
	main._vs_damage_boss(20, false)
	check(int(main.boss["hp"]) == boss_hp0, "boss shield absorbs normal")
	var anchor = main.boss["anchors"][0]
	main._vs_break_anchor(anchor)
	check(float(main.boss["stagger"]) > 0.0 and int(main.boss["shield"]) == 0, "anchor break stagger+shield strip")
	main._vs_damage_boss(20, true)
	check(int(main.boss["hp"]) < boss_hp0, "weakness window damage x2")
	main.boss["stagger"] = 0.0
	main.boss["hp"] = int(float(main.boss["max_hp"]) * 0.57) # phase 2 band (P0-4 max_hp 1050)
	main._vs_damage_boss(10, true)
	check(int(main.boss["phase"]) == 2, "boss phase 2 at 66%")
	main.boss["hp"] = 5
	main._vs_damage_boss(999, true)
	check(not main.boss["alive"] and "shard_bridge" in main.progression.seal_shards, "boss death shard loot")
	check(main.progression.count("wpn_crossing_hammer") >= 1, "crossing hammer loot")
	check("armor_bridge_ash" in main.progression.recipes, "armor recipe unlock")
	# echo after shrine rest
	main._vs_rest_shrine("hub")
	check(main.boss.get("echo", false) and int(main.boss["hp"]) == 893, "echo boss respawns HP893 P0-4 starter tune")
	# save v3 fields roundtrip + old-save migration defaults
	main.save_game("user://smoke_vs.json")
	var parsed_vs = JSON.parse_string(FileAccess.open("user://smoke_vs.json", FileAccess.READ).get_as_text())
	check(int(parsed_vs["version"]) == 11 and parsed_vs["progression"].has("bank") and parsed_vs["progression"].has("board"), "save v10 VS fields")
	var legacy = ProgressionData.new()
	legacy.from_dict({"inventory": {"iron_ore": 3}, "skill_xp": {"melee": 10}})
	check(legacy.count("mat_cold_iron_ore") == 3 and legacy.bank.is_empty() and legacy.skill_xp.has("fishing"), "old save migration defaults")

	# --- REGION A forest+marsh ---
	check(main._ra_region_at(Vector2(400,-100)) == "forest" and main._ra_region_at(Vector2(400,1000)) == "marsh", "RA region detection")
	var ra_mons := 0
	for m in main.monsters:
		if String(m["type"]) in ["ayn_alzill","nasij_saghir","difdaa_alatma","haris_alsitar","ghatis_saghir","saratan_alnuhas","sayyad_alqasab","wahsh_altin"]: ra_mons += 1
	check(ra_mons >= 16, "RA monsters spawned %d" % ra_mons)
	var ra_nodes := 0
	for n in main.nodes:
		if String(n["type"]) in ["node_darkwood","node_poison_herb","node_salted_copper","node_reed"]: ra_nodes += 1
	check(ra_nodes >= 14, "RA nodes spawned %d" % ra_nodes)
	# hazards: mud slow, boots negate
	main.progression.player_pos = Vector2(500, 1200)
	check(main._ra_speed_mult() < 1.0, "mud slows hero")
	main.progression.inventory["armor_marsh_boots"] = 1
	main.progression.equip_gear("armor_marsh_boots") # P1-1: boots effect needs equipped pair
	check(main._ra_speed_mult() >= 1.0, "marsh boots negate mud")
	main.progression.unequip_gear("boots")
	main.progression.inventory["armor_marsh_boots"] = 0
	# recipes forest/marsh
	main.progression.inventory["mat_darkwood"] = 4; main.progression.inventory["mat_shadow_silk"] = 2
	check(main._ra_craft_forest() and main.progression.count("wpn_darkwood_bow") >= 1, "craft darkwood bow")
	main.progression.inventory["mat_reed"] = 4
	check(main._ra_craft_marsh() and main.progression.count("armor_marsh_boots") >= 1, "craft marsh boots")
	# boss nassaj trigger + brazier weakness
	main._ra_boss_reset_all()
	main.progression.player_pos = Vector2(2000, -450)
	main._ra_physics(0.016)
	check(main.ra_boss_active == "nassaj", "nassaj triggers in arena")
	var nhp: int = main.ra_bosses["nassaj"]["hp"]
	main._ra_damage_boss(20, false)
	check(int(main.ra_bosses["nassaj"]["hp"]) == nhp, "nassaj shield absorbs")
	for b in main.ra_braziers: b["lit"] = true
	main._ra_blind_nassaj()
	check(float(main.ra_bosses["nassaj"]["stagger"]) > 0.0 and int(main.ra_bosses["nassaj"]["shield"]) == 0, "braziers blind nassaj")
	main.ra_bosses["nassaj"]["hp"] = 5
	main._ra_damage_boss(999, true)
	check("shard_darkness" in main.progression.seal_shards, "nassaj shard loot")
	# boss ghawwas bait weakness + loot
	main._ra_boss_reset_all()
	main.progression.player_pos = Vector2(2000, 1350)
	main._ra_physics(0.016)
	check(main.ra_boss_active == "ghawwas", "ghawwas triggers in arena")
	main.progression.inventory["fish_copper"] = 1
	check(main._ra_throw_bait() == "bait" and float(main.ra_bosses["ghawwas"]["stagger"]) > 0.0, "bait surfaces ghawwas")
	main.ra_bosses["ghawwas"]["hp"] = 5
	main._ra_damage_boss(999, true)
	check("shard_marsh" in main.progression.seal_shards and main.progression.count("wpn_diver_spear") >= 1, "ghawwas shard+spear loot")
	# echo after shrine rest + save v4 fields
	main._ra_open_shrine("forest")
	main._vs_close_service()
	check(main.ra_bosses["nassaj"].get("echo", false), "nassaj echo after shrine rest")
	main.save_game("user://smoke_ra.json")
	var parsed_ra = JSON.parse_string(FileAccess.open("user://smoke_ra.json", FileAccess.READ).get_as_text())
	check(int(parsed_ra["version"]) == 11 and parsed_ra["progression"].has("ra_echo_ready"), "save v10 RA fields")

	# --- REGION B desert+heights ---
	check(main._rb_region_at(Vector2(-400,450)) == "desert" and main._rb_region_at(Vector2(1200,-1350)) == "heights", "RB region detection")
	check(main._rb_region_at(Vector2(400,-100)) == "forest" and main._rb_region_at(Vector2(400,450)) == "hub", "RB preserves RA/hub regions")
	var rb_mons := 0
	for m in main.monsters:
		if String(m["type"]) in ["sand_crawler","shade_thief","heat_blower","bone_camel","frost_wolf","foundry_guard","ice_sculptor","iron_bear"]: rb_mons += 1
	check(rb_mons >= 16, "RB monsters spawned %d" % rb_mons)
	var rb_nodes := 0
	for n in main.nodes:
		if String(n["type"]) in ["node_sandglass","node_desert_palm","node_salt_sahd","node_frost_iron","node_frost_pine","node_ice_crystal"]: rb_nodes += 1
	check(rb_nodes >= 18, "RB nodes spawned %d" % rb_nodes)
	main.progression.player_pos = Vector2(-800, 900)
	check(main._rb_speed_mult() < 1.0, "quicksand slows hero")
	main.progression.player_pos = Vector2(-950, 200)
	check(main._rb_in_shade(main.progression.player_pos), "shade pool detected")
	main.rb_thirst = 50.0
	main._rb_physics(0.6)
	check(main.rb_thirst < 50.0, "shade reduces thirst")
	main.progression.player_pos = Vector2(1000, -1300)
	check(main._rb_on_ice(main.progression.player_pos), "ice zone detected")
	var slide: Vector2 = main._rb_move_velocity(Vector2(140,0), 0.016)
	check(slide.x < 140.0, "ice slide momentum")
	main.progression.inventory["boots_spikes"] = 1
	main.progression.equip_gear("boots_spikes") # P1-1: boots effect needs equipped pair
	check(main._rb_move_velocity(Vector2(140,0), 0.016).x == 140.0, "spike boots negate slide")
	main.progression.unequip_gear("boots")
	main.progression.inventory["boots_spikes"] = 0
	main.progression.inventory["mat_sandglass"] = 5; main.progression.inventory["mat_palm_wood"] = 2
	main.progression.inventory["armor_shade_cloth"] = 1; main.progression.inventory["item_water_flask_big"] = 1
	check(main._rb_craft_desert() and main.progression.count("wpn_sandglass_sword") >= 1, "craft sandglass sword")
	main.progression.inventory["mat_frost_iron"] = 5; main.progression.inventory["mat_frost_wood"] = 2
	check(main._rb_craft_heights() and main.progression.count("wpn_frost_hammer") >= 1, "craft frost hammer")
	# boss marid trigger + well weakness
	main._rb_boss_reset_all()
	main.progression.player_pos = Vector2(-800, 450)
	main._rb_physics(0.016)
	check(main.rb_boss_active == "marid", "marid triggers in arena")
	var mhp: int = main.rb_bosses["marid"]["hp"]
	main._rb_damage_boss(20, false)
	check(int(main.rb_bosses["marid"]["hp"]) == mhp, "marid shield absorbs")
	main.progression.inventory["item_water_flask"] = 1
	check(main._rb_use_well() == "well_burst" and float(main.rb_bosses["marid"]["stagger"]) > 0.0 and int(main.rb_bosses["marid"]["shield"]) == 0, "well water staggers marid")
	main.rb_bosses["marid"]["hp"] = 5
	main._rb_damage_boss(9999, true)
	check("shard_desert" in main.progression.seal_shards and main.progression.count("wpn_mirage_spear") >= 1, "marid shard+spear loot")
	# boss banna trigger + hands weakness
	main._rb_boss_reset_all()
	main.progression.player_pos = Vector2(2050, -1350)
	main._rb_physics(0.016)
	check(main.rb_boss_active == "banna", "banna triggers in arena")
	main.rb_bosses["banna"]["hands_stuck"] = 3.0
	main.meter = 100.0
	main._rb_heavy_boss()
	check(float(main.rb_bosses["banna"]["stagger"]) >= 4.0 and int(main.rb_bosses["banna"]["shield"]) == 0, "heavy on stuck hands staggers banna")
	main.rb_bosses["banna"]["hp"] = 5
	main._rb_damage_boss(9999, true)
	check("shard_heights" in main.progression.seal_shards and main.progression.count("wpn_builder_hammer") >= 1, "banna shard+hammer loot")
	check(main.progression.seal_shards.size() >= 5, "five shards collected %d" % main.progression.seal_shards.size())
	main._rb_open_shrine("desert")
	main._vs_close_service()
	check(main.rb_bosses["marid"].get("echo", false), "marid echo after shrine rest")
	main.save_game("user://smoke_rb.json")
	var parsed_rb = JSON.parse_string(FileAccess.open("user://smoke_rb.json", FileAccess.READ).get_as_text())
	check(int(parsed_rb["version"]) == 11 and parsed_rb["progression"].has("rb_echo_ready"), "save v10 RB fields")
	var legacy_rb = ProgressionData.new()
	legacy_rb.from_dict({"inventory": {"mat_cold_iron_ore": 2}})
	check(legacy_rb.rb_echo_ready.is_empty() and legacy_rb.count("item_water_flask") == 1, "RB old-save migration defaults")

	# --- Region C + endgame ---
	check(main._rc_region_at(Vector2(-1800, 900)) == "ruins", "RC ruins region")
	check(main._rc_region_at(Vector2(-1800, -1350)) == "throne", "RC throne region")
	check(main._rc_region_at(Vector2(-2700, 0)) == "waste", "RC waste region")
	check(main._rc_xp_mult("shahid_alhibr") == 5.5 and main._rc_xp_mult("zill_al_arsh") == 6.4, "balance XP multipliers")
	# potion 35%
	main.progression.hero_hp = 10
	main.progression.inventory["item_potion"] = 2
	var hp_before_rc: int = main.progression.hero_hp
	check(main.use_potion() and main.progression.hero_hp - hp_before_rc == int(round(main.progression.max_hp() * 0.35)), "potion heals 35% max")
	# katib trigger + channel weakness (desk destroy)
	main._rc_boss_reset_all()
	main.progression.player_pos = Vector2(-1800, 900)
	main._rc_physics(0.016)
	check(main.rc_boss_active == "katib", "katib triggers in arena")
	check(int(main.rc_bosses["katib"]["max_hp"]) == 5000, "katib HP balance 5000 (D2 bot outlier fix)")
	var khp: int = main.rc_bosses["katib"]["hp"]
	main._rc_damage_boss(20, false)
	check(int(main.rc_bosses["katib"]["hp"]) == khp, "katib shield absorbs")
	main.rc_bosses["katib"]["state"] = "channel"
	main.rc_desks[0]["hp"] = 1
	main.progression.player_pos = main.rc_desks[0]["pos"]
	main.force_hit = true
	check(main._rc_attack_boss(main.weapon()) and float(main.rc_bosses["katib"]["stagger"]) >= 3.5, "desk destroy staggers katib")
	main.rc_bosses["katib"]["hp"] = 5
	main._rc_damage_boss(99999, true)
	check("shard_covenant" in main.progression.seal_shards and main.progression.count("wpn_storm_pen") >= 1, "katib shard+pen loot")
	# seventh locked <3 shards, unlock >=3 (already have many) + seal weakness
	main._rc_boss_reset_all()
	var saved_shards: Array = main.progression.seal_shards.duplicate()
	main.progression.seal_shards = ["shard_bridge"]
	main.progression.player_pos = Vector2(-1800, -1350)
	main._rc_physics(0.016)
	check(main.rc_boss_active != "seventh", "seventh locked under 3 shards")
	main.progression.seal_shards = saved_shards
	main.progression.player_pos = Vector2(-1800, -1350)
	main._rc_physics(0.016)
	check(main.rc_boss_active == "seventh", "seventh unlocks any-3 shards")
	check(int(main.rc_bosses["seventh"]["max_hp"]) == 6500, "seventh HP balance 6500")
	main.progression.player_pos = main.rc_seal_pos
	main.meter = 100.0
	main._rc_heavy_boss()
	check(float(main.rc_bosses["seventh"]["stagger"]) >= 4.0 and int(main.rc_bosses["seventh"]["shield"]) == 0, "seal heavy staggers seventh")
	main.rc_bosses["seventh"]["hp"] = 5
	main._rc_damage_boss(99999, true)
	check(main.progression.count("crown_void") >= 1 and "item_seal_nail" in main.progression.recipes, "seventh crown+recipe loot")
	# tree refuse -> steadfast + waste; forge nail; rootheart braziers; reseal
	check(main._rc_tree_choice(false) == "steadfast" and main.progression.second_map_unlocked and main.progression.first_choice_title == "الثابت", "tree refuse steadfast")
	main.progression.inventory["mat_void_iron"] = 3
	main.progression.inventory["mat_cold_iron_bar"] = 2
	check(main._rc_forge_seal_nail() and main.progression.count("item_seal_nail") >= 1, "forge seal nail")
	main._rc_boss_reset_all()
	main.progression.player_pos = Vector2(-2700, 650)
	main._rc_physics(0.016)
	check(main.rc_boss_active == "rootheart", "rootheart triggers in waste")
	for b in main.rc_braziers:
		main.progression.player_pos = b["pos"]
		main._rc_interact()
	check(float(main.rc_bosses["rootheart"].get("exposed", 0.0)) > 0.0, "3 braziers expose rootheart")
	main.rc_bosses["rootheart"]["hp"] = 5
	main._rc_damage_boss(99999, true)
	main.progression.player_pos = Vector2(-2700, 650)
	check(main._rc_interact() == "resealed" and main.progression.resealed, "reseal ending")
	main._vs_close_service()
	# tree eat -> fallen rebirth reset + mark
	main.progression.defeated_bosses.append("boss_almalik_alsabi")
	var cycle_before: int = main.progression.rebirth_cycle
	check(main._rc_tree_choice(true) == "fallen" and main.progression.rebirth_cycle == cycle_before + 1 and main.progression.seal_shards.is_empty(), "tree eat fallen rebirth reset")
	check(main.progression.first_choice_title == "الثابت", "first title permanent")
	# save v6
	main.save_game("user://smoke_rc.json")
	var parsed_rc = JSON.parse_string(FileAccess.open("user://smoke_rc.json", FileAccess.READ).get_as_text())
	check(int(parsed_rc["version"]) == 11 and parsed_rc["progression"].has("rc_echo_ready") and parsed_rc["progression"].has("first_choice_title"), "save v10 RC fields")
	check(FileAccess.file_exists("user://save_before_tree.json"), "pre-tree backup save exists")
	var legacy_rc = ProgressionData.new()
	legacy_rc.from_dict({"inventory": {"mat_cold_iron_ore": 2}})
	check(legacy_rc.rc_echo_ready.is_empty() and legacy_rc.first_choice_title == "" and not legacy_rc.resealed, "RC old-save migration defaults")
	# final-push hardening
	var hard = ProgressionData.new()
	hard.from_dict({"equipped_weapon": "wpn_bogus", "hero_hp": -50, "skill_xp": {"melee": 999999999, "bogus": 5}, "inventory": {"mat_cold_iron_ore": -9, "unknown_item": 7, "wpn_cold_hammer": 0}, "player_pos": [99999, -99999], "endgame_path": "HACK", "rebirth_cycle": 500, "last_shrine": "nowhere", "upgrades": {"wpn_cold_hammer": 99}})
	check(hard.equipped_weapon == "wpn_cold_hammer" and hard.count("wpn_cold_hammer") >= 1, "unknown weapon fallback")
	check(hard.hero_hp >= 1 and hard.hero_hp <= hard.max_hp(), "hp clamped")
	check(hard.skill_level("melee") == 60 and hard.xp_progress("melee") == Vector2i(0, 0), "skill cap 60")
	check(hard.count("mat_cold_iron_ore") == 0 and not hard.inventory.has("unknown_item"), "inventory clamped/unknown dropped")
	check(hard.player_pos.x <= 9580.0 and hard.player_pos.y >= -5380.0 and hard.endgame_path == "NONE" and hard.rebirth_cycle == 99 and hard.last_shrine == "hub", "pos/path/cycle/shrine clamped")
	check(int(hard.upgrades["wpn_cold_hammer"]) == 10, "upgrade tier clamped +10 S01")
	main.progression.equipped_weapon = "wpn_bogus"
	check(main.weapon()["name_ar"] != "" and main.progression.equipped_weapon == "wpn_cold_hammer", "weapon() sanitizes corrupt id")
	main.progression.lit_shrines = ["hub", "forest", "marsh", "desert", "heights", "ruins", "throne", "waste"]
	main.progression.player_pos = main.rb_shrine_desert + Vector2(10, 0)
	main._die()
	check(main.progression.last_shrine == "desert" and main.progression.player_pos.distance_to(main.rb_shrine_desert) < 120.0, "death respawn nearest lit shrine")
	var mm: Vector2 = main._minimap_map(Vector2(2250, 450))
	check(mm.x > 100.0 and mm.x <= 240.0 and mm.y >= 176.0 and mm.y <= 360.0, "minimap map in bounds")
	main.progression.endgame_path = "FALLEN"; main.progression.second_map_unlocked = false
	check(not main._rc_waste_allowed(Vector2(-2700, 650)), "waste gate blocks fallen")
	main.progression.endgame_path = "STEADFAST"
	check(main._rc_waste_allowed(Vector2(-2700, 650)), "waste gate allows steadfast")

	# ===== v1.1 MAP EXPANSION + STAFF SYSTEM =====
	check(main.WORLD == Rect2(-8400, -5400, 18000, 10800), "final world full sectors")
	check(main._mx_region_at(Vector2(4300, 450)) == "valley" and main._mx_region_at(Vector2(4200, -700)) == "forest", "mx east regions")
	check(main._mx_region_at(Vector2(-600, 2300)) == "desert" and main._mx_region_at(Vector2(1200, -2500)) == "heights", "mx south/north regions")
	check(main._mx_region_at(Vector2(-1800, 2300)) == "ruins" and main._mx_region_at(Vector2(-1800, -2300)) == "throne", "mx ruins/balcony regions")
	check(main._mx_region_at(Vector2(-3900, -800)) == "waste" and main._mx_region_at(Vector2(400, 680)) == "hub", "mx waste deep + hub preserved")
	check(main.mx_tile_count > 11000, "mx tile specs registered %d" % main.mx_tile_count)
	main.progression.player_pos = Vector2(400, 680)
	main._mx_chunk_manager(true)
	var active_hub: int = main._mx_active_tile_count()
	check(active_hub > 0 and active_hub < main.mx_tile_count / 2, "chunk culling active %d of %d" % [active_hub, main.mx_tile_count])
	main.progression.player_pos = Vector2(4300, 450)
	main._mx_chunk_manager(true)
	check(main._mx_active_tile_count() > 0 and main._mx_active_tile_count() < main.mx_tile_count / 2, "chunk culling far east")
	check(main.monsters.size() >= 150, "mx monsters appended total %d" % main.monsters.size())
	check(main.nodes.size() >= 90, "mx nodes appended total %d" % main.nodes.size())
	check(main.MX_SHRINES.size() == 8 and main.mx_minimap_shrines.size() == 41, "mx 8 shrines + minimap dots")
	check(not main._mx_travel("mx_valley_east"), "mx travel locked unlit shrine")
	main.progression.lit_shrines.append("mx_valley_east")
	check(main._mx_travel("mx_valley_east") and main.progression.player_pos.x > 4000.0, "mx travel lit shrine")
	# secret one-time
	main.progression.inventory["seal_fals"] = 0
	main.progression.player_pos = Vector2(-900, 2600)
	check(main.interact() == "mx_secret_mx_secret_desert_caravan" and main.progression.count("seal_fals") == 400, "mx secret loot")
	check(main._mx_claim_secret("mx_secret_desert_caravan") == "" and main.progression.count("seal_fals") == 400, "mx secret one-time")
	# discovery
	main.progression.player_pos = Vector2(3200, -450)
	main.mx_discover_timer = 1.0
	main._mx_physics(0.016)
	check("mx_web_cathedral" in main.progression.mx_discovered, "mx sub-area discovery")
	# minimap 2x toggle cycle
	main.minimap_visible = true; main.mx_minimap_scale = 1.0
	main._vs_toggle_minimap()
	check(main.mx_minimap_scale == 2.0 and main.minimap_bg.size.x == 352.0, "minimap 2x panel")
	main._vs_toggle_minimap()
	check(not main.minimap_visible, "minimap hides")
	main._vs_toggle_minimap()
	check(main.minimap_visible and main.mx_minimap_scale == 1.0, "minimap back to 1x")
	# --- staff system ---
	main.progression.skill_xp["magic"] = 0
	main.progression.inventory["wpn_staff_ember"] = 1
	main.progression.inventory["wpn_staff_shadow"] = 1
	main.progression.inventory["wpn_staff_ash"] = 1
	main.progression.inventory["wpn_staff_void"] = 1
	main.progression.inventory["tome_ember"] = 10
	main.progression.inventory["tome_ash"] = 5
	main.progression.inventory["tome_void"] = 5
	main.progression.equipped_weapon = "wpn_staff_ember"
	main.progression.equipped_tome = "tome_ember"
	check(main._st_match_mult() == 1.20, "staff match x1.2")
	main.progression.equipped_weapon = "wpn_staff_shadow"
	check(main._st_match_mult() == 0.90, "staff mismatch x0.9")
	main.progression.equipped_weapon = "wpn_staff_ash"
	check(main._st_match_mult() == 1.10, "ash staff match-lite x1.1")
	check(main._st_element_mult("ember", "shadow") == 1.25 and main._st_element_mult("ember", "heat") == 0.75, "element strong/weak")
	check(main._st_element_mult("ember", "shadow", true) == 1.15 and main._st_element_mult("void", "void", true) == 0.85, "element boss cap/floor")
	main.progression.equipped_weapon = "wpn_staff_void"
	main.progression.equipped_tome = "tome_void"
	check(main._st_soft_req_mult("tome_void") == 0.6 and main._st_save_chance("tome_void") == 0.0, "soft level req x0.6 no save")
	check(main._st_save_chance("tome_ember") <= 0.60, "save chance capped 60")
	# cast consumes tome (soft req = no save roll)
	main.progression.player_pos = Vector2(400, 680)
	main.hero_facing = Vector2.RIGHT
	main.attack_timer = 0.0
	main.force_save = false
	var void_before: int = main.progression.count("tome_void")
	check(main.try_attack() and main.progression.count("tome_void") == void_before - 1, "cast burns 1 tome")
	check(main.projectiles.any(func(pp): return bool(pp.get("friendly", false))), "cast spawns friendly projectile")
	main.projectiles = main.projectiles.filter(func(pp): return not bool(pp.get("friendly", false)))
	# force_save: no consume
	main.force_save = true
	main.attack_timer = 0.0
	check(main.try_attack() and main.progression.count("tome_void") == void_before - 1, "force_save keeps tome")
	main.force_save = false
	main.projectiles = main.projectiles.filter(func(pp): return not bool(pp.get("friendly", false)))
	# projectile hit: damage + magic XP + meter
	main.progression.equipped_weapon = "wpn_staff_ember"
	main.progression.equipped_tome = "tome_ember"
	var target = main.monsters[0]
	target["alive"] = true; target["hp"] = 500; target["max_hp"] = 500; target["shield"] = 0
	target["pos"] = main.progression.player_pos + Vector2(120, 0)
	target["spawn"] = target["pos"]
	var magic_xp_before: int = main.progression.skill_xp["magic"]
	main.meter = 0.0
	main.attack_timer = 0.0
	main.force_hit = true
	check(main.try_attack(), "staff cast at target")
	for i in range(20):
		main._st_physics(0.05)
	check(int(target["hp"]) < 500, "projectile damages monster")
	check(main.progression.skill_xp["magic"] > magic_xp_before, "magic XP on cast hit")
	check(main.meter >= 6.0, "meter +6 cast hit")
	# status proc burn + freeze
	main._st_apply_element_monster(target, "ember", 100.0, 20.0)
	check(float(target["elem_status"].get("burn", 0.0)) > 0.0, "burn proc at 100 buildup")
	var hp_burn: int = target["hp"]
	main._st_status_tick(target, 1.1)
	check(int(target["hp"]) < hp_burn, "burn ticks damage")
	main._st_apply_element_monster(target, "frost", 100.0, 20.0)
	check(main._st_status_tick(target, 0.016) == 0.0, "freeze stops AI delta")
	target["elem_status"] = {}
	# auto-fallback when loaded tome empties
	main.progression.equipped_weapon = "wpn_staff_void"
	main.progression.equipped_tome = "tome_ember"
	main.progression.inventory["tome_ember"] = 1
	main.progression.inventory["tome_ash"] = 5
	main.attack_timer = 0.0
	main.try_attack()
	check(main.progression.equipped_tome == "tome_ash", "auto-fallback tome switch")
	main.projectiles = main.projectiles.filter(func(pp): return not bool(pp.get("friendly", false)))
	# bonk at 0 tomes
	for tid in main.TOMES:
		main.progression.inventory[tid] = 0
	target["alive"] = true; target["hp"] = 500; target["shield"] = 0
	target["pos"] = main.progression.player_pos + Vector2(30, 0)
	main.hero_facing = Vector2.RIGHT
	main.attack_timer = 0.0
	check(main.try_attack() and int(target["hp"]) < 500, "bonk fallback at 0 tomes")
	# nova burns 3
	main.progression.equipped_weapon = "wpn_staff_ember"
	main.progression.equipped_tome = "tome_ember"
	main.progression.inventory["tome_ember"] = 10
	target["alive"] = true; target["hp"] = 500; target["shield"] = 0
	target["pos"] = main.progression.player_pos + Vector2(60, 0)
	main.meter = 100.0
	check(main.try_heavy(), "nova heavy fires")
	main._release_heavy()
	check(main.progression.count("tome_ember") == 7 and main.meter == 0.0, "nova burns 3 tomes")
	check(int(target["hp"]) < 500, "nova damages")
	# hotbar cycle + picker
	main.progression.inventory["tome_ash"] = 3
	main.progression.equipped_tome = "tome_ember"
	check(main._st_cycle_tome() != "" and main.progression.equipped_tome != "tome_ember", "hotbar tome cycle")
	main._st_open_tome_picker()
	check(main.service_open, "tome picker opens")
	main._vs_close_service()
	# craft staff + bind tome yields
	main.progression.inventory["wpn_staff_ash"] = 0
	main.progression.inventory["mat_ash_wood"] = 3
	main.progression.inventory["mat_warm_ash"] = 4
	main.progression.inventory["mat_smoke_thread"] = 1
	check(main._st_craft_staff("ash") and main.progression.count("wpn_staff_ash") == 1, "craft ash staff")
	var ember_before: int = main.progression.count("tome_ember")
	check(main._st_bind_tome("ember") and main.progression.count("tome_ember") == ember_before + 5, "bind ember tomes yield 5")
	# shop bundle
	main.progression.inventory["seal_fals"] = 500
	main.progression.inventory["wpn_staff_ash"] = 0
	var ember2: int = main.progression.count("tome_ember")
	check(main._vs_buy("bundle_mage", 180) and main.progression.count("wpn_staff_ash") == 1 and main.progression.count("tome_ember") == ember2 + 10, "mage bundle shop")
	# boss loot tomes + root staff
	var ember3: int = main.progression.count("tome_ember")
	main._st_boss_loot("bridge", true)
	main._td_flush_drops(0.0) # boss loot falls as drops; collect
	check(main.progression.count("tome_ember") == ember3 + 20, "boss loot 20 tomes")
	main.progression.inventory["wpn_staff_root"] = 0
	main._st_boss_loot("rootheart", true)
	main._td_flush_drops(0.0)
	check(main.progression.count("wpn_staff_root") == 1, "rootheart drops root staff")
	# magic perk levels 5/15/30/45/60
	var mage = ProgressionData.new()
	mage.add_xp("magic", ProgressionData.xp_total_for_level(16))
	check(mage.skill_level("magic") >= 15 and mage.perk_points("magic") == 2, "magic perk points at 5+15")
	# save v7 + 1.0.1 (v6) migration + corrupt tome
	main.save_game("user://smoke_v11.json")
	var parsed_v11 = JSON.parse_string(FileAccess.open("user://smoke_v11.json", FileAccess.READ).get_as_text())
	check(int(parsed_v11["version"]) == 11 and parsed_v11["progression"].has("equipped_tome") and parsed_v11["progression"].has("mx_secret_loot"), "save v10 staff+mx fields")
	var legacy_v6 = ProgressionData.new()
	legacy_v6.from_dict({"inventory": {"wpn_cold_hammer": 1, "tome_ember": 3}, "equipped_weapon": "wpn_cold_hammer", "player_pos": [400, 680], "lit_shrines": ["hub", "forest"]})
	check(legacy_v6.equipped_tome == "tome_ember" and legacy_v6.mx_discovered.is_empty() and legacy_v6.mx_secret_loot.is_empty() and legacy_v6.count("wpn_staff_ash") == 0, "1.0.1 save migration defaults")
	var corrupt_tome = ProgressionData.new()
	corrupt_tome.from_dict({"equipped_tome": "tome_bogus", "mx_secret_loot": ["a", "a", ""], "lit_shrines": ["hub", "mx_valley_east", "nowhere"]})
	check(corrupt_tome.equipped_tome == "tome_ember" and corrupt_tome.mx_secret_loot.size() == 1 and "mx_valley_east" in corrupt_tome.lit_shrines, "corrupt tome/mx sanitized")

	# ---- v1.1 phase2: enchant risk / gems / sockets ----
	main.progression.inventory["seal_fals"] = 20000
	main.progression.inventory["mat_ember_heart"] = 2
	check(main._p2_carve_gem("gem_ember") and main.progression.count("gem_ember") >= 1, "p2 carve gem")
	main.progression.upgrades["wpn_cold_hammer"] = 0
	main.force_enchant = 1
	var gems_before: int = main.progression.count("gem_ember")
	check(main._p2_enchant_attempt("wpn_cold_hammer", "gem_ember", false) == "success" and int(main.progression.upgrades["wpn_cold_hammer"]) == 1 and main.progression.count("gem_ember") == gems_before - 1, "p2 enchant success +1 consumes gem")
	main.progression.inventory["gem_ember"] = 2
	main.force_enchant = 0
	check(main._p2_enchant_attempt("wpn_cold_hammer", "gem_ember", false) == "fail" and int(main.progression.upgrades["wpn_cold_hammer"]) == 1 and main.progression.count("gem_ember") == 1, "p2 enchant fail consumes gem tier kept")
	main.progression.upgrades["wpn_cold_hammer"] = 4
	check(main._p2_enchant_attempt("wpn_cold_hammer", "gem_ember", false) == "fail" and int(main.progression.upgrades["wpn_cold_hammer"]) == 3, "p2 enchant fail at +4 drops tier")
	main.progression.inventory["gem_ember"] = 1
	main.progression.inventory["item_enchant_protection"] = 1
	check(main._p2_enchant_attempt("wpn_cold_hammer", "gem_ember", true) == "fail" and main.progression.count("gem_ember") == 1 and main.progression.count("item_enchant_protection") == 0 and int(main.progression.upgrades["wpn_cold_hammer"]) == 3, "p2 protection saves gem+tier")
	main.force_enchant = -1
	check(main._p2_enchant_chance("wpn_cold_hammer") >= 5 and main._p2_enchant_chance("wpn_cold_hammer") <= 95, "p2 enchant chance shown range")
	main.progression.equipped_weapon = "wpn_cold_hammer"
	var dmg_before_socket: int = main.hero_damage()
	check(main._p2_socket_gem("wpn_cold_hammer", "gem_ember") and main.hero_damage() == dmg_before_socket + 3, "p2 socket gem +dmg")
	# ---- pets / mounts / cosmetics ----
	check(main._p2_tame_pet("pet_ash_pup") and main.progression.active_pet == "pet_ash_pup", "p2 tame pet")
	main.progression.inventory["item_pet_food"] = 1
	check(main._p2_feed_pet() and int(main.progression.pet_loyalty["pet_ash_pup"]) == 25, "p2 feed pet loyalty")
	check(main._p2_buy_mount("mount_ash_horse") and main._p2_toggle_mount() and main.p2_mounted and main._p2_speed_mult() > 1.5, "p2 mount speed")
	check(not main.try_attack(), "p2 mounted cannot attack")
	check(main._p2_toggle_mount() and not main.p2_mounted, "p2 dismount")
	check(main._p2_buy_cosmetic("cos_smith") and main.progression.equipped_cosmetic == "cos_smith", "p2 cosmetic equip")
	check(not main._p2_buy_cosmetic("cos_lantern_void"), "p2 tower lantern locked before clear")
	# ---- Veil Tower floors ----
	main.progression.hero_hp = main.progression.max_hp()
	check(main._p2_tower_enter() and main.vt_active and main.vt_floor == 1, "vt enter floor1")
	main._p2_damage_stone(main.vt_stones[0], 99999)
	check(main.vt_floor == 2, "vt floor1 stone -> floor2")
	for m in main.vt_monsters.duplicate():
		if m["alive"]:
			main._apply_damage(m, 99999)
	main._p2_physics(0.016)
	check(main.vt_floor == 3 and not main.vt_boss.is_empty(), "vt floor2 clear -> floor3 boss")
	main.progression.player_pos = main.vt_braziers[0]["pos"]
	check(main.interact() == "vt_brazier", "vt light brazier")
	main.progression.player_pos = main.vt_braziers[1]["pos"]
	main.interact()
	check(float(main.vt_boss["stagger"]) > 0.0 and int(main.vt_boss["shield"]) == 0, "vt floor3 braziers stagger weakness")
	main._p2_damage_vt_boss(99999, true)
	check(main.vt_floor == 4, "vt floor3 boss -> floor4")
	main._p2_damage_stone(main.vt_stones[0], 99999)
	check(main.vt_stones.size() == 8, "vt floor4 false stones spawn")
	var true_stone = null
	for st in main.vt_stones:
		if String(st["kind"]) == "false" and bool(st["true_stone"]):
			true_stone = st
	main._p2_damage_stone(true_stone, 99999)
	check(main.vt_floor == 5, "vt floor4 true stone -> floor5")
	for m in main.vt_monsters.duplicate():
		if m["alive"]:
			main._apply_damage(m, 99999)
	main._p2_physics(0.016)
	check(main.vt_keys == 3, "vt floor5 keys from kills")
	for i in range(3):
		main.progression.player_pos = main.vt_stones[i]["pos"]
		main.interact()
	check(main.vt_seals_done == 3, "vt floor5 seals placed")
	# jump to floor6 smith path
	main._p2_tower_floor(6)
	main._p2_damage_vt_boss(99999, true)
	check(main.vt_smith_present, "vt floor6 smith appears")
	main.progression.tower_smith_last_used = 0
	main.progression.upgrades["wpn_cold_hammer"] = 1
	var dinars_before: int = main.progression.count("seal_fals")
	check(main._p2_guaranteed_enchant("wpn_cold_hammer") == "success" and int(main.progression.upgrades["wpn_cold_hammer"]) == 2 and main.progression.count("seal_fals") == dinars_before - 1200, "vt guaranteed enchant seals only")
	check(main._p2_guaranteed_enchant("wpn_cold_hammer") == "used_run", "vt smith once per run")
	main.vt_smith_used_run = false
	check(main._p2_guaranteed_enchant("wpn_cold_hammer") == "cooldown", "vt smith 20min cooldown")
	main.progression.tower_smith_last_used = int(Time.get_unix_time_from_system()) + 99999
	check(main._p2_smith_cooldown_left() == 1200, "vt smith clock rollback safe")
	main.progression.tower_smith_last_used = 0
	main._p2_tower_floor(7)
	for st in main.vt_stones.duplicate():
		if String(st["kind"]) == "death" and st["alive"]:
			main._p2_damage_stone(st, 99999)
	var murder = null
	for st in main.vt_stones:
		if String(st["kind"]) == "murder" and st["alive"]:
			murder = st
	check(murder != null, "vt floor7 murder stone spawns")
	main.progression.tower_map_pity = 2
	main._p2_damage_stone(murder, 99999)
	check(main.vt_floor == 8 and main.progression.count("item_tower_map") >= 1, "vt floor7 pity true map -> floor8")
	for m in main.vt_monsters.duplicate():
		if m["alive"]:
			main._apply_damage(m, 99999)
	main._p2_physics(0.016)
	check(main.progression.count("item_tower_key") >= 1, "vt floor8 key drop")
	main.progression.player_pos = main.VT_CENTER
	check(main.interact() == "vt_monument" and main.vt_floor == 9, "vt floor8 monument -> floor9")
	main.vt_boss["channel"] = 5.0
	for b in main.vt_braziers.duplicate():
		main.progression.player_pos = b["pos"]
		main.interact()
	check(float(main.vt_boss["exposed"]) > 0.0, "vt floor9 braziers expose weakness")
	main._p2_damage_vt_boss(99999, true)
	check(not main.vt_active and main.progression.tower_clears >= 1 and main.progression.tower_title and main.progression.count("wpn_staff_tower") == 1, "vt clear title+staff")
	check(main._p2_buy_cosmetic("cos_lantern_void"), "p2 tower lantern unlocked after clear")
	# death in tower ends run
	main._p2_tower_enter()
	main.progression.hero_hp = 1
	main.force_hit = true
	main.damage_hero(9999, 99)
	main.force_hit = false
	check(not main.vt_active, "vt death ends run")
	# save v8 + v7 migration + corrupt p2 sanitize
	main.save_game("user://smoke_v12.json")
	var parsed_v12 = JSON.parse_string(FileAccess.open("user://smoke_v12.json", FileAccess.READ).get_as_text())
	check(int(parsed_v12["version"]) == 11 and parsed_v12["progression"].has("tower_clears") and parsed_v12["progression"].has("pets_owned") and parsed_v12["progression"].has("sockets"), "save v10 p2 fields")
	var legacy_v7 = ProgressionData.new()
	legacy_v7.from_dict({"inventory": {"wpn_cold_hammer": 1}, "equipped_weapon": "wpn_cold_hammer", "equipped_tome": "tome_ember", "lit_shrines": ["hub", "tower"]})
	check(legacy_v7.tower_clears == 0 and legacy_v7.pets_owned.is_empty() and legacy_v7.active_mount == "" and "tower" in legacy_v7.lit_shrines, "v7 save migration p2 defaults")
	var corrupt_p2 = ProgressionData.new()
	corrupt_p2.from_dict({"sockets": {"wpn_cold_hammer": "gem_bogus", "armor_void": "gem_void"}, "pets_owned": ["pet_bogus", "pet_ash_pup"], "active_pet": "pet_bogus", "mounts_owned": ["mount_bogus"], "active_mount": "mount_bogus", "tower_best_floor": 99})
	check(corrupt_p2.sockets.size() == 1 and corrupt_p2.pets_owned.size() == 1 and corrupt_p2.active_pet == "" and corrupt_p2.active_mount == "" and corrupt_p2.tower_best_floor == 9, "corrupt p2 sanitized")
	# --- Soufiane v1.1 fixes (dev3) ---
	check(absf(main.map_detail.size.x / main.map_detail.size.y - 18000.0 / 10800.0) < 0.02, "dev3 minimap aspect matches world (not stretched)")
	check(main.minimap_bg.position.y + main.minimap_bg.size.y <= main.inv_btn_ref.position.y, "dev3 minimap clear of inventory button")
	main._vs_toggle_minimap()
	check(main.mx_minimap_scale == 2.0 and main.minimap_bg.position.y + main.minimap_bg.size.y <= main.inv_btn_ref.position.y and main.skills_btn_ref.position.y + main.skills_btn_ref.size.y < 700.0, "dev3 enlarged minimap pushes buttons below, no overlap")
	main._vs_toggle_minimap(); main._vs_toggle_minimap()
	check(main.minimap_visible and main.mx_minimap_scale == 1.0, "dev3 minimap toggle back to 1x")
	check(main.minimap_tower != null and main.minimap_tower.visible, "dev3 tower marker on minimap")
	main.progression.player_pos = Vector2(2450, -2150)
	main._apply_depth()
	check(main.hero.visible and main.hero.z_index > 150, "dev3 hero visible above ground/darkness in north (depth band)")
	check(not main.camera.position_smoothing_enabled, "dev3 camera no smoothing lag (hero centered)")
	main._show_region("برج الحجاب")
	check(main.region_title_timer <= 1.7 and main.hud_region_bg.modulate.a == 1.0, "dev3 region panel fast fade, no lingering black")
	main._vs_open_service("اختبار", "نص", [])
	check(main.service_panel.visible and main.service_panel.modulate.a == 1.0, "dev3 service panel opens full alpha instantly")
	main._vs_close_service()
	main._p14_tick() # P1-4: potion bottom-center, other slots in drawer
	var hotbar_ok := true
	for hb in main.hotbar_buttons:
		if hb.position.y + hb.size.y > 856.0 or hb.position.x < 0.0 or hb.position.x + hb.size.x > 1100.0:
			hotbar_ok = false
	check(hotbar_ok and main.hotbar_buttons.size() == 4 and (main.hotbar_buttons[0] as Button).position.x > 500.0, "P1-4 potion bottom-center, drawer slots inside safe area")
	check(main.p2_tower_label != null and main.p2_tower_label.text.contains("برج الحجاب") and main.p2_tower_label.z_index >= 3900, "dev3 tower entrance labelled in world")
	main.progression.player_pos = main.P2_TOWER_DOOR + Vector2(0, 120)
	check(main._p2_prompt().contains("٩ طوابق"), "dev3 tower prompt reachable at door")
	check(main.interact() == "vt_enter" and main.vt_active, "dev3 tower door interact enters")
	main._p2_tower_exit(false)
	# Android Back: game -> pause -> resume; service -> close; title -> confirm (never exit)
	main._vs_close_service(); main.paused = false; main.pause_panel.visible = false
	if main.dialogue_box.visible:
		main._handle_back()
		check(not main.dialogue_box.visible and not main.paused, "dev3 Back dismisses dialogue layer first")
	main._handle_back()
	check(main.paused and main.pause_panel.visible and not main.exit_confirm_panel.visible, "dev3 Back in game pauses")
	main._handle_back()
	check(not main.paused, "dev3 Back in pause resumes")
	main._vs_open_service("اختبار", "نص", [])
	main._handle_back()
	check(not main.service_open and not main.paused, "dev3 Back closes service panel")
	main._show_title()
	main._handle_back()
	check(main.exit_confirm_panel.visible, "dev3 Back on title asks exit confirm")
	main._handle_back()
	check(not main.exit_confirm_panel.visible, "dev3 Back dismisses exit confirm")
	main._hide_title(); main.game_started = true; main._set_hud_visible(true)
	# Emulator Back fix: quit_on_go_back is separate from auto_accept_quit.
	# One press may arrive as notification + key; it must unwind one layer.
	check(not bool(ProjectSettings.get_setting("application/config/quit_on_go_back", true)), "back project quit_on_go_back=false")
	check(not main.get_tree().quit_on_go_back and not main.get_tree().auto_accept_quit, "back runtime quit_on_go_back/auto_accept_quit disabled")
	var back_key := InputEventKey.new(); back_key.pressed = true; back_key.keycode = KEY_BACK; back_key.physical_keycode = KEY_BACK
	main.tf_playing = false; main._show_title(); main.toggle_pause(true, true)
	main.back_last_source = ""; main.back_last_msec = -100000
	main._notification(main.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(not main.paused and main.title_panel.visible and not main.exit_confirm_panel.visible, "back title settings notification returns to title, no exit")
	main._input(back_key)
	check(not main.paused and main.title_panel.visible and not main.exit_confirm_panel.visible, "back duplicate key after notification ignored")
	main.back_last_source = ""; main.back_last_msec = -100000
	main._input(back_key)
	check(main.exit_confirm_panel.visible, "back title key asks exit confirm, never instant exit")
	main._notification(main.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(main.exit_confirm_panel.visible, "back duplicate notification after key ignored")
	main.back_last_source = ""; main.back_last_msec = -100000
	main._notification(main.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(not main.exit_confirm_panel.visible and main.title_panel.visible, "back dismisses exit confirm to title")
	main._hide_title(); main.game_started = true; main._set_hud_visible(true)
	main.back_last_source = ""; main.back_last_msec = -100000
	main._notification(main.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(main.paused and main.pause_panel.visible and not main.exit_confirm_panel.visible, "back hub notification pauses, no exit")
	main._input(back_key)
	check(main.paused and main.pause_panel.visible, "back hub duplicate key ignored, pause stays")
	main.back_last_source = ""; main.back_last_msec = -100000
	main._input(back_key)
	check(not main.paused and not main.pause_panel.visible, "back hub key resumes from pause")

	# --- Final release push: East/events/day-night/touch/graphics/stability ---
	check(main._mx_region_at(Vector2(7000,-3600)) == "nebula" and main._mx_region_at(Vector2(7000,0)) == "salt" and main._mx_region_at(Vector2(7000,3600)) == "reed", "fr East region lookup")
	check(main._mx_region_name("nebula") == "غابة السديم" and main._mx_region_name("salt") == "سهول الملح والشرارة" and main._mx_region_name("reed") == "بحر القصب", "fr East Arabic names")
	check(main.FR_SHRINES.size() == 23 and main._mx_all_shrines().has("mx2_nebula_town") and main._mx_all_shrines().has("mx2_reed_deep"), "fr 23 mx2 shrines in travel set")
	check(main.fr_title_art != null and FileAccess.file_exists("res://assets/ui/title_key_art.webp"), "fr premium title key art integrated")
	main.progression.player_pos = Vector2(5800, -3000); main._fr_discovery()
	check("mx2_nebula_lanterns" in main.progression.mx2_discovered, "fr East sub-area discovery")
	main.progression.player_pos = Vector2(7250, -4250)
	var mirror_before: int = main.progression.count("mat_mirror_crystal")
	check(main._fr_prompt().contains("يلمع") and main.interact().begins_with("fr_secret") and main.progression.count("mat_mirror_crystal") >= mirror_before + 4, "fr East secret claim loot")
	check(not main.interact().begins_with("fr_secret"), "fr secret one-time")
	main.progression.day_time = 12.0; main._fr_update_schedules(); main.progression.player_pos = main._fr_npc_pos("lantern_town", 0)
	check(main.interact().begins_with("fr_town") and main.service_open, "fr town NPC service opens")
	main._vs_close_service()
	main.progression.player_pos = Vector2(7600, -4800)
	check(main.interact() == "fr_dungeon_mirror_cave" and main.fr_dungeon_active == "mirror_cave", "fr dungeon enter")
	# P2-2: waves -> mini-boss -> chest -> unlocked exit.
	var _lay: Dictionary = main._p22_layout("mirror_cave")
	main.progression.player_pos = _lay["gate_pos"]
	check(main.interact() == "fr_dungeon_locked" and main.fr_dungeon_active == "mirror_cave", "fr dungeon exit locked before mini-boss")
	main._vs_close_service()
	for _w in range(3):
		for m in main.fr_dungeon_monsters.duplicate():
			if m["alive"]: main._kill_monster(m)
		main._fr_physics(0.016)
	check(not main.fr_dungeon_miniboss.is_empty() and bool(main.fr_dungeon_miniboss.get("alive", false)), "fr dungeon mini-boss after waves")
	main._kill_monster(main.fr_dungeon_miniboss)
	main._fr_physics(0.016)
	check(main.fr_dungeon_exit_unlocked, "fr dungeon exit unlocks after mini-boss")
	main.progression.player_pos = _lay["chest_pos"]
	check(main.interact() == "fr_dungeon_chest", "fr dungeon chest opens")
	check(int(main.progression.mx2_dungeon_clears.get("mirror_cave", 0)) == 1 and main.progression.count("mat_mirror_crystal") >= mirror_before + 9, "fr dungeon clear reward")
	main.progression.player_pos = _lay["gate_pos"]
	check(main.interact() == "fr_dungeon_exit" and main.fr_dungeon_active == "", "fr dungeon exit")
	main.progression.add_item("item_water_flask", 1)
	main.progression.add_item("seal_fals", 500)
	for wid in ["nebula", "salt", "reed", "anvil", "canyon", "balcony", "drowned", "waste_deep"]:
		var w = main.fr_wardens[wid]
		main.fr_warden_active = wid
		for o in main.fr_weak_objects[wid]:
			main.progression.player_pos = o["pos"]
			main.interact()
		check(float(w["stagger"]) > 0.0 and int(w["shield"]) == 0, "fr warden weakness stagger " + wid)
		w["hp"] = 1; w["stagger"] = 3.0
		main.progression.player_pos = Vector2(w["pos"]) + Vector2(0, 40)
		main.hero_facing = Vector2.UP
		main.force_hit = true # kill blow must land (accuracy rng flake)
		main._fr_attack_warden(main.WEAPONS[main.progression.equipped_weapon])
		main.force_hit = false
		check(not w["alive"] and String(main.FR_WARDENS[wid]["id"]) in main.progression.defeated_bosses, "fr warden kill loot " + wid)
	check(main.progression.count("armor_nebula_cloak") >= 1 and main.progression.count("wpn_anvil_hammer") >= 1 and main.progression.count("armor_balcony") >= 1 and main.progression.count("wpn_tide_hammer") >= 1, "fr warden unique loot all sectors")
	main.progression.player_pos = Vector2(6200, -3400)
	check(main.interact() == "fr_shrine_mx2_nebula_town" and bool(main.progression.mx2_warden_echo_ready.get("nebula", false)), "fr shrine rest+echo refresh")
	main._vs_close_service()
	main.progression.player_pos = Vector2(400, 680); main.paused = false; main.service_open = false; main.game_started = true
	main.fr_event = {}
	check(main._fr_spawn_event("caravan") and main.fr_event_marker.visible, "fr event spawns with marker")
	main.progression.player_pos = main.fr_event["pos"]
	check(main.interact() == "fr_event_caravan" and main.service_open, "fr event interact opens choices")
	main._fr_event_reward(100, "", 0, "test_caravan")
	check(main.fr_event.is_empty() and int(main.progression.ev_seen.get("caravan", 0)) >= 1 and int(main.progression.ev_cooldowns.get("caravan", 0)) > 0 and bool(main.progression.ev_flags.get("test_caravan", false)), "fr event resolve+cooldown+flag")
	main.progression.ev_cooldowns["veil_meteor"] = int(Time.get_unix_time_from_system()) + 999999
	check(main._fr_event_cooldown_left("veil_meteor") <= int(main.FR_EVENT_DEFS["veil_meteor"]["cooldown"]), "fr event clock-rollback safe")
	main.progression.day_time = 0.0; main._fr_update_daynight(0.0)
	check(main._fr_is_night() and main._fr_phase_ar() == "غسق عميق" and main.fr_day_overlay.color.a > 0.2, "v2.5 deep dusk overlay+phase")
	main.progression.day_time = 12.0; main._fr_update_daynight(0.0)
	# L3 lightened curve: grey-dawn floor is 0.10 (was 0.16); still never
	# daylight -- phase stays dusk and overlay never lifts to 0.
	check(not main._fr_is_night() and main._fr_phase_ar() == "غسق" and main.fr_day_overlay.color.a >= 0.09 and main.fr_day_overlay.color.a <= 0.105, "v2.5 perpetual dusk never daylight (L3 grey dawn 0.10)")
	main.settings["quality"] = "low"; main.settings["fps_cap"] = 30; main.settings["damage_numbers"] = false
	main.settings["screen_shake"] = false; main.settings["text_scale"] = 1.25
	main._fr_apply_graphics()
	check(main.fr_chunk_radius == 900.0 and Engine.max_fps == 30, "fr graphics quality+fps apply")
	main._save_settings()
	var set_parsed = JSON.parse_string(FileAccess.open(main.SETTINGS_PATH, FileAccess.READ).get_as_text())
	check(String(set_parsed.get("quality", "")) == "low" and not FileAccess.file_exists(main.SETTINGS_PATH + ".tmp"), "fr settings atomic persist")
	main.settings["quality"] = "high"; main.settings["fps_cap"] = 60; main.settings["damage_numbers"] = true
	main.settings["screen_shake"] = true; main.settings["text_scale"] = 1.0; main._fr_apply_graphics(); main._save_settings()
	main._fr_touch_preset("one_hand_right")
	check(String(main.settings.get("touch_preset", "")) == "one_hand_right" and not (main.settings.get("touch_layout", {}) as Dictionary).is_empty(), "fr touch preset stored")
	main._fr_touch_preset("default")
	check((main.settings.get("touch_layout", {}) as Dictionary).is_empty(), "fr touch default resets")
	main._fr_open_touch_settings()
	check(main.service_open, "fr touch settings panel")
	main._vs_close_service()
	check(main.touch_buttons.has("mount") and main.touch_buttons.has("pet") and main.touch_buttons.has("tome"), "fr mount/pet/tome buttons")
	main.progression.player_pos = Vector2(7000, 0)
	main._fr_refresh_active(true)
	check(main.fr_active_monsters.size() < main.monsters.size(), "fr active monster set subset")
	main._fr_chunk_manager(true)
	for i in range(30): main._fr_process_spawn_queue()
	check(main._fr_active_tile_count() > 0, "fr procedural outer tiles active")
	main.fr_depth_static_done = true
	main._apply_depth()
	check(main.hero.visible, "fr static depth keeps hero")
	main.save_game("user://smoke_fr.json")
	var parsed_fr = JSON.parse_string(FileAccess.open("user://smoke_fr.json", FileAccess.READ).get_as_text())
	check(int(parsed_fr["version"]) == 11 and parsed_fr["progression"].has("mx2_discovered") and parsed_fr["progression"].has("ev_cooldowns") and parsed_fr["progression"].has("day_time") and parsed_fr.has("checksum"), "fr save v10 fields+checksum")
	check(not main._read_save("user://smoke_fr.json").is_empty(), "fr checksum verifies after round-trip")
	var legacy_v8 = ProgressionData.new()
	legacy_v8.from_dict({"inventory": {"wpn_cold_hammer": 1}, "equipped_weapon": "wpn_cold_hammer", "lit_shrines": ["hub", "mx2_salt_town"]})
	check(legacy_v8.mx2_discovered.is_empty() and legacy_v8.day_time == 17.6 and "mx2_salt_town" in legacy_v8.lit_shrines, "fr v8 migration defaults+East shrine")
	var corrupt_fr = ProgressionData.new()
	corrupt_fr.from_dict({"mx2_discovered": ["bogus", "mx2_nebula_lanterns", "mx2_nebula_lanterns"], "mx2_dungeon_clears": {"bogus": 5, "salt_mine": 999999}, "ev_cooldowns": {"bogus": 1, "caravan": -5}, "day_time": 99.0})
	check(corrupt_fr.mx2_discovered.size() == 1 and not corrupt_fr.mx2_dungeon_clears.has("bogus") and int(corrupt_fr.ev_cooldowns.get("caravan", -1)) == 0 and corrupt_fr.day_time <= 24.0, "fr corrupt v9 sanitized")
	var future = FileAccess.open("user://smoke_future.json", FileAccess.WRITE)
	future.store_string(JSON.stringify({"version": 99, "progression": {}, "narrative": {}})); future.close()
	check(main._read_save("user://smoke_future.json").is_empty(), "fr future save rejected")
	# --- Continuation: N/S/W sectors + living world + remaining events + premium sprites ---
	check(main.WORLD == Rect2(-8400, -5400, 18000, 10800), "fr2 world 18000x10800 bigger than CoA scale")
	check(main._mx_region_at(Vector2(0,-4000)) == "anvil" and main._mx_region_at(Vector2(0,4000)) == "canyon" and main._mx_region_at(Vector2(-6000,-4000)) == "balcony" and main._mx_region_at(Vector2(-6000,4000)) == "drowned" and main._mx_region_at(Vector2(-6000,0)) == "waste", "fr2 N/S/W region lookup")
	check(main.FR_TOWNS.size() == 7 and main.FR_DUNGEONS.size() == 8 and main.FR_WARDENS.size() == 8 and main.FR_SUBAREAS.size() == 24 and main.FR_SECRETS.size() == 24, "fr2 towns/dungeons/wardens/subareas/secrets totals")
	check(main._mx_all_shrines().has("mx2_anvil_town") and main._mx_all_shrines().has("mx2_balcony_edge") and main._mx_all_shrines().has("mx2_waste_deep2"), "fr2 west/north shrines travel")
	main.progression.player_pos = Vector2(-5200, -3600); main._fr_discovery()
	check("mx2_balcony_paths" in main.progression.mx2_discovered, "fr2 balcony discovery")
	main.progression.day_time = 12.0
	var npc_day = main._fr_npc_pos("mine_village", 0)
	main.progression.day_time = 22.0
	check(main._fr_npc_pos("mine_village", 0) != npc_day, "fr2 NPC schedule moves night")
	main.progression.day_time = 12.0; main._fr_update_schedules()
	main._fr_rep(5, 0, "kind")
	check(main.progression.lw_mercy >= 5 and main._fr_price(100) < 100 and main._fr_rumor_ar().contains("يرحم"), "fr2 reputation mercy price+rumor")
	main.progression.ev_flags["traveler_healed"] = true
	main.progression.player_pos = main._fr_npc_pos("well_town", 0)
	var dinars_before_fr2: int = main.progression.count("seal_fals")
	check(main.interact().begins_with("fr_town") and main.progression.count("seal_fals") >= dinars_before_fr2 + 300 and int(main.progression.lw_npc_memory.get("well_town:0", 0)) >= 1, "fr2 payback stranger + npc memory")
	main._vs_close_service()
	check(main.FR_EVENT_DEFS.size() == 13 and main.FR_EVENT_DEFS.has("rare_beast"), "fr2 13 global events incl W04 rare beast")
	for evid in ["honor_duel", "treasure_guardian", "monster_migration", "lost_pet", "weather_surge", "secret_seller"]:
		main.fr_event = {}; main.progression.ev_cooldowns.erase(evid)
		check(main._fr_spawn_event(evid), "fr2 event spawns " + evid)
		main.progression.player_pos = main.fr_event["pos"]
		check(main.interact() == "fr_event_" + evid and main.service_open, "fr2 event choices " + evid)
		main._fr_event_reward(10, "", 0, "test_" + evid); main._vs_close_service()
	check(main.hero.texture.resource_path.contains("_v05"), "fr2 hero painted v05 in-world sprite")
	check(main.fr_wardens["anvil"]["spr"].texture.resource_path.contains("_v03"), "fr2 warden premium v03 sprite")
	var legacy_v9 = ProgressionData.new()
	legacy_v9.from_dict({"inventory": {"wpn_cold_hammer": 1}, "equipped_weapon": "wpn_cold_hammer", "lit_shrines": ["mx2_anvil_town", "mx2_waste_deep2"]})
	check(legacy_v9.lw_mercy == 0 and legacy_v9.lw_rumors.is_empty() and "mx2_anvil_town" in legacy_v9.lit_shrines, "fr2 v9 migration living defaults")
	var corrupt_lw = ProgressionData.new()
	corrupt_lw.from_dict({"lw_mercy": 9999, "lw_awe": -9999, "lw_rumors": {"bogus": 5, "kind": 2}, "ev_cooldowns": {"honor_duel": 5, "bogus": 1}})
	check(corrupt_lw.lw_mercy == 100 and corrupt_lw.lw_awe == -100 and not corrupt_lw.lw_rumors.has("bogus") and int(corrupt_lw.ev_cooldowns.get("honor_duel", 0)) == 5, "fr2 corrupt living sanitized")
	check(main._tex("res://assets/sprites/btv_boss_haris_aljisr_idle_v01.png").resource_path.contains("_v04"), "premium boss v04 frame routed")
	check(main._tex("res://assets/sprites/btv_tile_ash_ground_a_v01.png").resource_path.contains("_v04"), "premium tile v04 routed")
	check(main._tex("res://assets/sprites/btv_vfx_nova_ring_v01.png").resource_path.contains("_v04"), "premium vfx v04 routed")
	check(main.dialogue_portrait != null and main.dialogue_portrait.texture.resource_path.contains("portrait_rasif"), "premium dialogue portrait")
	check(int(main.FR_WARDENS["nebula"]["hp"]) == 3120 and int(main.FR_WARDENS["salt"]["hp"]) == 4080, "premium balance warden tuning")
	check(main._tex("res://assets/sprites/btv_npc_rasif_idle_v01.png").resource_path.contains("_v04"), "blockers npc v04 in-world routed")
	check(main._tex("res://assets/sprites/btv_mon_frost_wolf_idle_v01.png").resource_path.contains("_v04"), "blockers mob v04 in-world routed")
	check(main._tex("res://assets/sprites/btv_mon_zill_al_arsh_idle_v02.png").resource_path.contains("_v04"), "blockers derived mob v04 routed")
	check(main._tex("res://assets/sprites/btv_pet_ash_pup_idle_v02.png").resource_path.contains("_v04"), "blockers pet v04 routed")
	check(main._tex("res://assets/sprites/btv_mount_iron_wolf_idle_v02.png").resource_path.contains("_v04"), "blockers mount v04 routed")
	check(main.hud_weapon_icon != null and main.hud_weapon_icon.texture.resource_path.contains("btv_wpn_"), "blockers weapon icon HUD wired")
	check(FileAccess.file_exists(main._weapon_icon_path("wpn_staff_void")) and FileAccess.file_exists(main._tome_icon_path("tome_lightning")), "blockers weapon/tome icon paths exist")
	check(main.boss_portrait != null and main._boss_portrait_path("حارس الجسر").contains("portrait_boss_haris_aljisr") and main._boss_portrait_path("حارس السديم — صدى").contains("portrait_boss_warden_nebula"), "blockers boss portrait bar mapping")
	# --- Polish pass: inventory icons / iron_bear / texture budget / ceremony ---
	check(int(main.MONSTER_TYPES["iron_bear"]["hp"]) == 820 and int(main.MONSTER_TYPES["iron_bear"]["def"]) == 25, "polish iron_bear tuned elite not sponge")
	check(FileAccess.file_exists(main._polish_item_icon("mat_frost_iron")) and FileAccess.file_exists(main._polish_item_icon("armor_void")) and FileAccess.file_exists(main._polish_item_icon("fish_veil")) and main._polish_item_icon("wpn_staff_void").contains("btv_wpn_"), "polish inventory icon mapping exists")
	main.game_started = true; main.service_open = false
	main.progression.add_item("mat_frost_iron", 3); main.progression.add_item("item_potion", 2)
	main._vs_open_inventory()
	check(main.service_open and main.polish_inv_nodes.size() >= 6 and not main.service_body.visible, "polish inventory icon grid replaces text")
	check(main.inv_grid_buttons.size() > 0 and main.inv_detail_label != null and main.inv_detail_label.text != "", "p1-1 inventory detail pane + tappable grid")
	check(main._inv_entries("weapons", "power").size() > 0 and main._inv_compare_text("wpn_void_blade") != "", "p1-1 inventory filters + compare")
	main._vs_close_service()
	check(main.polish_inv_nodes.is_empty(), "polish inventory grid cleared on close")
	check(main.texture_cache_bytes > 0 and main.texture_cache_bytes <= main._polish_tex_budget() + 4 * 1024 * 1024, "polish texture cache within byte budget")
	main.settings["quality"] = "low"
	check(main._polish_tex_budget() == 48 * 1024 * 1024, "polish texture budget low tier 48MB")
	main.settings["quality"] = "high"; main._fr_apply_graphics()
	main.boss_name_label.text = "حارس الجسر"; main.boss_bar.visible = true; main.boss_bar.size.x = 576.0
	main._polish_ceremony_tick()
	check(main.polish_boss_seen == "حارس الجسر" and not main.polish_ceremony.is_empty() and (main.polish_ceremony["band"] as CanvasItem).visible, "polish boss intro ceremony shows")
	main.boss_bar.size.x = 180.0; main._polish_ceremony_tick()
	check(main.polish_phase_seen == 3, "polish boss phase ceremony tracked")
	main.boss_bar.size.x = 0.0; main._polish_ceremony_tick()
	main.boss_bar.visible = false; main._polish_ceremony_tick()
	check(main.polish_boss_seen == "" and (main.polish_ceremony["title"] as Label).text.contains("سقط"), "polish boss defeat ceremony shows")
	# --- Playtest bug fixes ---
	main.p2_mounted = false; main.paused = false; main.heavy_windup = -1.0
	main.progression.equipped_weapon = "wpn_cold_sword"
	main.progression.player_pos = Vector2(400, 680); main.hero_facing = Vector2.RIGHT
	main.attack_timer = 0.0
	check(not main.try_attack() and main.attack_timer > 0.0 and main.attack_flash > 0.0, "playtest whiff swing cadence")
	main.shield_hint_shown = false; main.force_hit = true
	var pt_blower = main.monsters[7]
	pt_blower["alive"] = true; pt_blower["shield"] = 30; pt_blower["hp"] = 85
	main.progression.player_pos = pt_blower["pos"] + Vector2(-30, 0); main.hero_facing = Vector2.RIGHT
	main.attack_timer = 0.0; main.try_attack()
	check(main.shield_hint_shown and int(pt_blower["hp"]) == 85, "playtest blower shield hint teaches heavy")
	main.force_hit = false
	main.progression.hero_hp = 50
	main.progression.player_pos = Vector2(450, 430) # flame nearer than Rasif, both in range
	check(main.interact() == "flame_menu" and main.service_open, "playtest nearest interact flame menu over Rasif")
	for rb in main.service_buttons:
		if is_instance_valid(rb) and (rb as Button).text.contains("استرح"): (rb as Button).pressed.emit()
	await process_frame
	check(main.progression.hero_hp == main.progression.max_hp() and not main.service_open, "playtest flame menu rest heals")
	check(int(main.P2_MOUNTS["mount_ash_horse"]["cost"]) == 250, "playtest early mount cost 250")
	for pt_f in ["user://smoke_pt.json", main.SAVE_BACKUP_PATH, main.SAVE_BACKUP_PATH + "2"]:
		if FileAccess.file_exists(pt_f): DirAccess.remove_absolute(ProjectSettings.globalize_path(pt_f))
	check(main.save_game("user://smoke_pt.json") and FileAccess.file_exists(main.SAVE_BACKUP_PATH), "playtest first save seeds backup")
	var bad_pt := FileAccess.open("user://smoke_pt.json", FileAccess.WRITE); bad_pt.store_string("{corrupt"); bad_pt.close()
	check(main.load_game("user://smoke_pt.json"), "playtest corrupt first save falls back to seeded backup")
	var bak_txt := FileAccess.open(main.SAVE_BACKUP_PATH, FileAccess.READ).get_as_text()
	var bak2 := FileAccess.open(main.SAVE_BACKUP_PATH + "2", FileAccess.WRITE); bak2.store_string(bak_txt); bak2.close()
	var bad_bak := FileAccess.open(main.SAVE_BACKUP_PATH, FileAccess.WRITE); bad_bak.store_string("{corrupt"); bad_bak.close()
	check(main.load_game("user://smoke_pt.json"), "playtest backup2 fallback readable")
	main.monsters[0]["alive"] = false; main.monsters[0]["hp"] = 0
	main.nodes[0]["depleted"] = true; main.boss["alive"] = false
	main.start_new_game()
	check(main.monsters[0]["alive"] and int(main.monsters[0]["hp"]) == int(main.MONSTER_TYPES[main.monsters[0]["type"]]["hp"]) and not main.nodes[0]["depleted"] and main.boss["alive"] and int(main.boss["hp"]) == 1050, "playtest new game resets world state")
	main.progression.player_pos = Vector2(400, 680)
	# --- Tiles & Drops pass (Lucas: tiles basic, drops display item) ---
	var td_p1: String = main._td_tile_path("res://assets/sprites/btv_tile_ash_ground_a_v01.png", Vector2(128, 192))
	check(td_p1.contains("_v05.png") and FileAccess.file_exists(td_p1), "td tile routes to painted v05 variant")
	check(main._td_tile_path("res://assets/sprites/btv_tile_ash_ground_a_v01.png", Vector2(128, 192)) == td_p1, "td tile variant deterministic by position")
	var td_variants := {}
	for td_i in range(64):
		td_variants[main._td_tile_path("res://assets/sprites/btv_tile_sand_a_v01.png", Vector2(td_i * 64, (td_i % 8) * 64))] = true
	check(td_variants.size() >= 5, "td biome uses many variants not checker %d" % td_variants.size())
	check(main._td_tile_path("res://assets/sprites/btv_tile_snow_a_v01.png", Vector2(0, 0)).contains("btv_tile_ice_"), "td snow alias to painted ice")
	check(main.td_detail_count > 500, "td detail overlay scatter density %d" % main.td_detail_count)
	check(main.td_transition_count > 0, "td biome transition blends %d" % main.td_transition_count)
	check(FileAccess.file_exists("res://assets/sprites/btv_tile_detail_tuft_glow_v05.png"), "td detail overlay asset exists")
	main._td_clear_drops()
	var td_drop: Dictionary = main._td_spawn_drop("mat_ember_heart", 2, main.progression.player_pos + Vector2(300, 0))
	check(String(td_drop["rarity"]) == "rare" and (td_drop["root"] as Node).get_child_count() >= 6, "td drop shows beam+frame+icon+label")
	var td_label_ok := false
	for td_c in (td_drop["root"] as Node).get_children():
		if td_c is Label and (td_c as Label).text.contains("قلب جمرة"):
			td_label_ok = true
	check(td_label_ok, "td drop label shows Arabic item name")
	check(main._td_item_rarity("wpn_staff_void") == "legendary" and main._td_item_rarity("seal_fals") == "common", "td rarity tiers")
	var td_before_n: int = main.progression.count("mat_ember_heart")
	main._td_collect(td_drop)
	check(main.progression.count("mat_ember_heart") == td_before_n + 2 and main.td_drops.is_empty(), "td drop pickup grants item")
	var td_snap: Dictionary = main.progression.inventory.duplicate()
	main.progression.add_item("mat_warm_ash", 3); main.progression.add_item("seal_fals", 7)
	var td_ash0: int = main.progression.count("mat_warm_ash")
	check(main._td_convert_gains(td_snap, main.progression.player_pos + Vector2(400, 0)) == 2 and main.progression.count("mat_warm_ash") == td_ash0 - 3 and main.td_drops.size() == 2, "td gains convert to world drops")
	main._td_flush_drops(0.0)
	check(main.td_drops.is_empty() and main.progression.count("mat_warm_ash") == td_ash0, "td save flush grants pending drops")
	# --- Premium control layout (Lucas: control layout basic) ---
	main.settings["touch_layout"] = {}; main.settings["touch_scale"] = 1.0; main.settings["touch_opacity"] = 1.0; main._fr_apply_touch_layout()
	main.start_new_game()
	check(not main.service_panel.visible and not main.service_title.visible and not main.service_open, "ctl service panel hidden at start")
	check(not main.boss_bar.visible and not main.boss_bar_bg.visible and not main.boss_name_label.visible and not main.ctl_boss_frame.visible, "ctl boss bar hidden outside boss")
	main._set_hud_visible(true)
	check(not main.service_panel.visible and not main.boss_bar.visible, "ctl hud show does not leak service/boss")
	var ctl_atk: Button = main.touch_buttons["attack"]
	check(ctl_atk.size.x >= 140.0 and ctl_atk.has_meta("ctl_icon") and (ctl_atk.get_meta("ctl_label") as Label).text == "هجوم", "ctl attack ornate icon button")
	var ctl_safe := true
	for ctl_id in ["attack", "dodge", "heavy", "interact", "potion", "swap", "tome", "pet", "mount", "pause", "save"]:
		var ctl_b: Button = main.touch_buttons[ctl_id]
		if ctl_b.position.x < 20.0 or ctl_b.position.y < 20.0 or ctl_b.position.x + ctl_b.size.x > 1580.0 or ctl_b.position.y + ctl_b.size.y > 880.0:
			ctl_safe = false
	check(ctl_safe, "ctl all touch buttons inside safe area")
	var ctl_overlap := false
	var ctl_ids := ["attack", "dodge", "heavy", "interact"] # ui cleanup: potion deduped, swap moved to weapon
	for ctl_i in range(ctl_ids.size()):
		for ctl_j in range(ctl_i + 1, ctl_ids.size()):
			var ctl_a: Button = main.touch_buttons[ctl_ids[ctl_i]]
			var ctl_c: Button = main.touch_buttons[ctl_ids[ctl_j]]
			var av: Vector2 = ctl_a.get_meta("ui_visible_size")
			var cv: Vector2 = ctl_c.get_meta("ui_visible_size")
			if Rect2(ctl_a.position + ctl_a.size * 0.5 - av * 0.5, av).intersects(Rect2(ctl_c.position + ctl_c.size * 0.5 - cv * 0.5, cv)):
				ctl_overlap = true
	check(not ctl_overlap, "ctl action cluster no overlaps")
	check(main.ctl_stick_base_rect.size.x <= 140.0 and main.ctl_stick_base_rect.get_child_count() >= 2 and main.stick_knob_poly.size.x == 60.0, "mo compact clean joystick")
	check(main.ctl_hud_backing.size.y <= 172.0 and not main.ctl_heart.visible and main.hud_status.position.y > 640.0, "ctl hud decluttered card + toast status")
	check(main.hotbar_buttons.size() == 4 and (main.hotbar_buttons[0] as Button).position.x > 500.0 and (main.hotbar_buttons[3] as Button).position.x + 100.0 < 1160.0, "ctl hotbar jewel slots clear of cluster")
	# --- Screenshot cycle 2: painted props / minimap / skills icons / ember ---
	for sc2_f in ["btv_prop_merchant_stall_v04", "btv_prop_forge_v04", "btv_prop_anvil_v04",
			"btv_tile_bridge_plank_a_v04", "btv_prop_bridge_rail_v04", "btv_prop_bridge_gate_v04",
			"btv_prop_chain_anchor_v04"]:
		check(FileAccess.file_exists("res://assets/sprites/%s.png" % sc2_f), "sc2 painted prop %s" % sc2_f)
	var sc2_stall: Sprite2D = main._sprite("res://assets/sprites/btv_prop_merchant_stall_v01.png", Vector2(400, 780), 2.0)
	check(sc2_stall.texture.resource_path.contains("_v04") and absf(sc2_stall.scale.x - 0.5) < 0.01, "sc2 stall routes painted v04 same footprint")
	sc2_stall.queue_free()
	check(main.sc2_minimap_overlay != null and main.sc2_minimap_frame != null and main.minimap_hero.rotation_degrees == 45.0, "sc2 minimap premium overlay/frame/diamond")
	check(FileAccess.file_exists("res://assets/ui/minimap_parchment_sc2.png"), "sc2 minimap parchment asset")
	for sc2_sk in main.SKILL_AR:
		check(FileAccess.file_exists("res://assets/sprites/btv_icon_skill_%s_v04.png" % sc2_sk), "sc2 skill icon %s" % sc2_sk)
	main._vs_open_skills()
	main._sc2_tick()
	check(main.sc2_skills_shown and main.sc2_skill_nodes.size() >= 45 and not main.service_body.visible, "sc2 skills icon cards replace text list")
	main._vs_close_service()
	main._sc2_tick()
	check(not main.sc2_skills_shown, "sc2 skills cards clear on close")
	var sc2_ember_tex: Texture2D = load("res://assets/sprites/btv_tile_ember_rock_a_v05.png")
	var sc2_ember := sc2_ember_tex.get_image() # imported resource: export-safe, no Image.load_from_file warning
	var sc2_chroma := 0.0
	for sc2_y in range(0, 128, 8):
		for sc2_x in range(0, 128, 8):
			var sc2_c := sc2_ember.get_pixel(sc2_x, sc2_y)
			sc2_chroma += maxf(sc2_c.r, maxf(sc2_c.g, sc2_c.b)) - minf(sc2_c.r, minf(sc2_c.g, sc2_c.b))
	check(sc2_chroma / 256.0 < 0.12, "sc2 ember ground desaturated chroma %.3f" % (sc2_chroma / 256.0))

	# --- UI/HUD/touch/world cleanup (Lucas exact spec) ---
	main._set_hud_visible(true); main.ui_drawer_open = false; main._ui_tick(); main._p14_tick()
	check(not (main.touch_buttons["potion"] as Button).visible and ((main.hotbar_buttons[0] as Button).get_meta("ui_label") as Label).text == "جرعة", "ui potion deduped to hotbar only")
	check(not main.inv_btn_ref.visible and not (main.touch_buttons["mount"] as Button).visible, "P1-4 calm HUD drawer closed by default")
	main.ui_drawer_open = true; main._ui_tick(); main._p14_tick()
	var ui_drawer_ok := true
	for ui_id in ["mount", "pet"]:
		var ui_b: Button = main.touch_buttons[ui_id]
		if ui_b.position.x + ui_b.size.x > 300.0 or not ui_b.visible:
			ui_drawer_ok = false
	check(ui_drawer_ok and (main.hotbar_buttons[2] as Button).visible and main.ui_drawer_panel != null and main.ui_drawer_toggle != null, "P1-4 mount/pet/book in left drawer")
	main.ui_drawer_open = false; main._ui_tick(); main._p14_tick()
	check(not (main.touch_buttons["mount"] as Button).visible and not main.ui_drawer_panel.visible, "ui drawer collapses")
	main.ui_drawer_open = true; main._ui_tick(); main._p14_tick()
	var ui_atk: Button = main.touch_buttons["attack"]
	check(absf(ui_atk.size.x / (ui_atk.get_meta("ui_visible_size") as Vector2).x - 1.12) < 0.01 and absf(ui_atk.modulate.a - 0.72) < 0.01, "mo combat hitbox +12% idle opacity 0.72")
	check(absf(main.ctl_stick_base_rect.modulate.a - 0.60) < 0.01, "ui joystick idle opacity 0.60")
	var ui_swap: Button = main.touch_buttons["swap"]
	check(ui_swap.visible and ui_swap.position.x < 300.0 and main.ui_drawer_panel.get_global_rect().encloses(ui_swap.get_global_rect()), "P1-4 swap in drawer")
	var ui_hb2: Button = main.hotbar_buttons[2]
	check(ui_hb2.size.y == 56.0 and ((ui_hb2.get_meta("ui_label") as Label).text).begins_with("كتاب"), "P1-4 drawer كتاب cell unclipped")
	var ui_pad: float = main.skills_btn_ref.position.x - (main.inv_btn_ref.position.x + 84.0)
	check(ui_pad == 6.0, "P1-4 drawer grid consistent padding")
	check(main.ui_clock_pill != null and main.fr_clock_label.position.y + 30.0 <= main.minimap_bg.position.y, "ui clock pill above minimap no overlap")
	var ui_card_sb := main.ctl_hud_backing.get_theme_stylebox("panel") as StyleBoxFlat
	check(main.ctl_hud_backing.size.y <= 134.0 and absf(ui_card_sb.bg_color.a - 0.75) < 0.01, "mo slim status card opacity 0.75")
	var ui_scrim_sb := main.ui_subtitle_scrim.get_theme_stylebox("panel") as StyleBoxFlat
	check(absf(ui_scrim_sb.bg_color.a - 0.70) < 0.01 and main.ui_subtitle_scrim.position.y + 48.0 <= (main.hotbar_buttons[0] as Button).position.y, "ui subtitle scrim above hotbar")
	check(main.y_sort_enabled and main.ui_ground_layer != null and main.ui_ground_layer.z_index == -1 and main.ui_ground_layer.get_child_count() > 0, "ui y-sort + ground layer z-1")
	check(main.ui_shadow_count > 50 and main.fr_hero_shadow.color.a <= 0.32, "ui contact shadows props/npc/forge/stalls + hero")
	main.fr_shake_timer = 0.0; main._ui_tick()
	check(main.camera.offset == Vector2(70, 45), "ui camera safe-area offset")
	# --- minimap polish (_map_) ---
	main._set_hud_visible(true); main._map_tick()
	var map_sb := main.minimap_bg.get_theme_stylebox("panel") as StyleBoxFlat
	check(main.map_header != null and main.minimap_label.text == "الخريطة" and main.minimap_label.position.y >= main.minimap_bg.position.y and main.minimap_label.position.y < main.minimap_bg.position.y + 36.0, "map الخريطة docked in header inside frame")
	check(map_sb.border_color == Color("#B08D57") and map_sb.corner_radius_top_left >= 12, "map bronze/gold rounded frame")
	check(main.map_detail != null and main.map_detail.texture != null and main.map_detail.size == Vector2(168, 101), "map silhouette/road/water detail layer")
	main.hero_facing = Vector2.DOWN; main._map_tick()
	check(main.map_arrow != null and main.map_arrow.visible and absf(main.map_arrow.rotation - PI) < 0.01 and not main.minimap_hero.visible, "map directional arrow replaces square")
	main.hero_facing = Vector2.RIGHT; main._map_tick()
	check(absf(main.map_arrow.rotation - PI / 2.0) < 0.01, "map arrow rotates with facing")
	var map_kinds := {}
	for m in main.map_markers: map_kinds[m["kind"]] = true
	check(map_kinds.has("forge") and map_kinds.has("stall") and map_kinds.has("npc") and map_kinds.has("quest") and main.map_quest_marker != null, "map color icons forge/stalls/npc/quest")
	check(main.map_tap_btn != null and main.map_tap_btn.size == main.minimap_bg.size, "map tap target covers minimap")
	main._map_open_full()
	check(main.map_full_open and main.map_full.visible and main.map_full_arrow != null, "map tap opens fullscreen world map")
	main._map_close_full()
	check(not main.map_full_open and not main.map_full.visible, "map fullscreen closes")
	# --- Qatir 3/4 top-down perspective (_qp_) ---
	main._qp_tick()
	check(main.qp_wrapper != null and main.qp_wrapper.y_sort_enabled and main.qp_wrapper.position == main.qatir_pos, "qp wrapper y-sort origin at feet")
	check(main.qp_sprite != null and main.qp_sprite.texture.resource_path.ends_with("btv_npc_qatir_idle_v05.png") and main.qp_sprite.position == Vector2(-32, -80) and main.qp_sprite.scale == Vector2(0.5, 0.5), "qp v05 top-down sprite feet grounded")
	check(main.qp_sprite.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "qp linear filtering matches illustrated world")
	check(main.qp_shadow != null and absf(main.qp_shadow.modulate.a - 0.35) < 0.01 and main.qp_shadow.position.y <= 4.0, "qp contact shadow alpha 0.35 under feet")
	# --- quick polish (_pol2_): status VBox / badge / radar / drawer ---
	main._set_hud_visible(true); main._ui_tick()
	await process_frame
	await process_frame
	check(main.pol2_status_vbox != null and main.pol2_status_vbox.get_theme_constant("separation") == 6 and main.hud_inv.get_parent() == main.pol2_status_vbox and main.pol2_resource_row.get_parent() == main.pol2_status_vbox, "pol2 status VBox separation 6")
	check(main.pol2_resource_row.get_child_count() == 5 and main.hud_inv.position.y + main.hud_inv.size.y + 6.0 <= main.pol2_resource_row.position.y + 0.5, "pol2 stats line clear of resource row")
	var pol2_hb: Button = main.hotbar_buttons[2]
	check(((pol2_hb.get_meta("ui_label") as Label).text) == "كتاب" and main.pol2_tome_badge_label != null and main.pol2_tome_badge_label.text.begins_with("×"), "pol2 كتاب count in corner badge")
	check(main.pol2_radar_removed == 1, "pol2 top-center radar circle removed")
	var pol2_drawer_ok := true
	for pol2_id in ["mount", "pet", "tome"]:
		var pol2_b: Button = main.touch_buttons[pol2_id]
		if pol2_b.modulate.r < 1.3 or (pol2_b.get_meta("ctl_icon") as TextureRect).modulate.r < 1.5 or (pol2_b.get_meta("ctl_label") as Label).get_theme_color("font_color") != Color("#FFF8E6"):
			pol2_drawer_ok = false
	check(pol2_drawer_ok, "pol2 أدوات drawer icons/labels brightened")
	# --- VF2-study hub atmosphere (_vf2_) ---
	main._vf2_tick()
	check(main.vf2_done and main.vf2_stalls_muted >= 5, "vf2 muted weathered stalls swapped")
	check(main.vf2_houses == 3 and main.vf2_clutter >= 15, "vf2 timber houses + clutter props")
	check(main.vf2_wash >= 9 and main.vf2_light_pools.size() >= 5, "vf2 ground wash + warm light pools")
	# --- VF3 world dressing (_vf3_) ---
	main._vf3_tick()
	check(main.vf3_done and main.vf3_paths >= 8, "vf3 worn paths laid")
	check(main.vf3_braziers >= 18, "vf3 region shrine braziers")
	check(main.vf3_panels >= 4 and main.vf3_fog.size() == 6, "vf3 stone-bronze panels + region fog")
	# --- agent brainstorm best set (_idea_) ---
	main._idea_tick()
	check(main.idea_done and main.idea_grade != null and main.idea_vignette.size() == 4, "idea region grade + low-hp vignette")
	check(main.idea_pips != null and main.idea_pips.text.begins_with("شظايا:") and main.idea_motes.size() == 16, "idea shard pips + ember motes")
	check(main.idea_bonus_label != null and main.idea_bonus_label.text.begins_with("بركة المنطقة"), "idea rotating regional bonus label")
	main.idea_combo = 0; main._idea_on_hit(false, false); main._idea_on_hit(true, false)
	check(main.idea_combo == 2 and Engine.time_scale < 1.0, "idea combo + crit hit-stop")
	Engine.time_scale = 1.0; main.idea_slow_until = 0
	main.idea_kills_since_pity = 24; var idea_dinars0: int = main.progression.count("seal_fals"); main._idea_on_kill()
	check(main.idea_kills_since_pity == 0 and main.progression.count("seal_fals") == idea_dinars0 + 25, "idea ashen luck pity at 25 kills")
	main.dodge_cooldown = 0.5; main.try_dodge()
	check(main.idea_dodge_buffer > 0.0, "idea dodge input buffering")
	main.dodge_cooldown = 0.0; main.idea_dodge_buffer = 0.0
	main.dodge_timer = 0.2; main.idea_perfect_done = false; main._idea_perfect_dodge()
	check(main.idea_perfect_done and Engine.time_scale < 1.0, "idea perfect dodge slow-mo")
	Engine.time_scale = 1.0; main.idea_slow_until = 0; main.dodge_timer = 0.0
	# --- visual polish pass (2026-12-29) ---
	check(main.hero.modulate.r > 1.05 and main.fr_hero_shadow.color.a <= 0.32, "vp hero visibility + grounded shadow")
	check(main.idea_pips.position.x >= 1046.0 and main.idea_pips.position.x < 1200.0 and main.hud_meter_text.size.y <= 48.0 and main.hud_meter_text.get_theme_font_size("font_size") >= 27, "vp/L1 HUD pips/meter readable, clear of card overlap")
	check(main.vf2_wash >= 24, "vp hub wash extended with east fade")
	# --- VF quality match: complete NPCs, top-down mobs, vegetation, HUD ---
	check(main.vfq_done and main.vfq_veg >= 300, "vfq dense vegetation/rock/moss scatter")
	check(main.hero.scale.x > 0.55 and main.hero.scale.x < 0.72, "vfq hero complete-body world scale (fa squash range)")
	main._vfq_tick()
	var hero_bottom: float = main.hero.position.y + main.hero.region_rect.size.y * main.hero.scale.y
	check(main.hero.region_enabled and absf(hero_bottom - main.progression.player_pos.y) < 1.0 and absf(main.fr_hero_shadow.position.y - (main.progression.player_pos.y + 2.0)) < 0.1 and main.fr_hero_shadow.z_index == main.hero.z_index - 1, "hero grounded: boot sole + contact shadow at feet, y-sort")
	var vfq_npc_ok := false
	for entry in main.prop_sprites:
		var spr = entry["spr"]
		if spr and spr.texture and "btv_npc_" in spr.texture.resource_path and absf(spr.scale.x - 0.62) < 0.01:
			vfq_npc_ok = true
	check(vfq_npc_ok, "vfq NPC scale/feet/shadow applied")
	check(main.touch_buttons["attack"].size.x >= 140.0 and main.touch_buttons["attack"].size.x > main.touch_buttons["dodge"].size.x, "mo attack dominant in combat hierarchy")
	check(main.vr_done and main.vr_seam >= 60, "vr terrain seam crossfade widened")
	check(main.hud_meter_text.get_theme_font_size("font_size") >= 18 and not main.pol2_status_vbox.visible, "vr/L1 status card slim, stats on hero screen, no text overlap")
	check(main.vr_props >= 20, "vr env props unified grade")
	# --- master visual overhaul + mobile HUD redesign (_mo_) ---
	main._mo_tick()
	check(main.mo_done and main.mo_seam >= 100, "mo seam crossfade + HUD redesign applied")
	check(main.ctl_stick_base_rect.size.x <= 140.0 and main.touch_buttons["dodge"].size.x < main.touch_buttons["attack"].size.x, "mo compact joystick + combat hierarchy")
	var mo_overlap := false
	for mo_a in ["attack", "dodge", "heavy", "interact"]:
		for mo_b in ["attack", "dodge", "heavy", "interact"]:
			if mo_a < mo_b:
				var ra: Rect2 = (main.touch_buttons[mo_a] as Button).get_global_rect()
				var rb: Rect2 = (main.touch_buttons[mo_b] as Button).get_global_rect()
				if ra.intersects(rb): mo_overlap = true
	check(not mo_overlap, "mo combat buttons do not overlap")
	check(main.ctl_hud_backing.size.x <= 560.0 and main.MAP_FRAME_SIZE.x <= 180.0, "mo slim status card + compact minimap")
	# --- fight animations (_fa_): combo/heavy/dodge/hurt/death grounded ---
	main.hero_facing = Vector2.RIGHT; main.fa_combo = 0; main.fa_combo_window = 0.0
	main._fa_start_attack(); check(main.fa_state == "attack" and main.fa_combo == 1, "fa combo hit 1 starts")
	main.fa_t = 0.12; main._fa_tick()
	check(main.fa_arc != null and main.fa_arc.visible, "fa weapon arc sweeps in facing direction")
	check(absf((main.hero.position.y + main.FA_FEET * main.hero.scale.y / main.VFQ_CHAR_SCALE) - main.progression.player_pos.y) < 2.0, "fa feet grounded during strike lunge")
	main._fa_start_attack(); check(main.fa_combo == 2, "fa combo chains to backhand hit 2")
	main._fa_start_attack(); check(main.fa_combo == 3, "fa combo finisher hit 3")
	main._fa_start_heavy_windup(); check(main.fa_state == "heavy_windup", "fa heavy windup lean")
	main._fa_release_heavy(); main.fa_t = 0.05; main._fa_tick()
	check(main.fa_state == "heavy" and main.fa_arc.visible, "fa heavy slam arc")
	Engine.time_scale = 1.0; main.idea_slow_until = 0
	main.dodge_dir = Vector2.LEFT; main._fa_start_dodge(); main.fa_t = 0.05; main._fa_tick()
	check(main.fa_state == "dodge" and main.hero.rotation < 0.0, "fa dodge lean into direction")
	main._fa_start_hurt(); check(main.fa_state == "hurt", "fa hurt recoil state")
	main.fa_t = 1.0; main._fa_tick(); check(main.fa_state == "", "fa animation recovers to idle")
	main._fa_start_death(main.progression.player_pos)
	check(main.fa_death != null and main.fa_death.visible, "fa death frames play at death spot")
	var pf_ok := true
	for pf_dir in ["down", "up", "left", "right"]:
		for pf_act in ["idle", "idle_2", "walk_1", "walk_2", "walk_3", "walk_4", "atk1_windup", "atk1_strike", "atk2_strike", "atk3_strike", "heavy_windup", "heavy_slam", "dodge", "hurt", "death_1", "death_2"]:
			if not ResourceLoader.exists("res://assets/sprites/btv_char_hero_%s_%s_v05.png" % [pf_act, pf_dir]): pf_ok = false
	check(pf_ok, "pf painted v05 cycles 64 frames 4 directions")
	main.hero_facing = Vector2.LEFT; main.fa_combo = 0; main.fa_combo_window = 0.0
	main._fa_start_attack(); main.fa_t = 0.12; main._fa_tick()
	check(main.hero.texture != null and "atk1_strike_left_v05" in main.hero.texture.resource_path, "pf painted strike frame directional")
	# --- sprite forge audit upgrade (_sf_) ---
	check(ResourceLoader.exists(main._tome_icon_path("tome_ash")) and ResourceLoader.exists(main._tome_icon_path("tome_void")), "sf all tomes painted v04")
	check(main._weapon_icon_path("wpn_void_blade").contains("void_blade"), "sf distinct weapon variants")
	main._vs_say("قَطِير: اختبار")
	main._sf_tick()
	check(main.dialogue_portrait.texture != null and "qatir" in main.dialogue_portrait.texture.resource_path, "sf speaker portrait follows dialogue")
	check(not main.hud_status.visible, "sf bottom-center single owner dialogue wins")
	main.dialogue_box.visible = false
	# --- town houses/collision (_fxc_) ---
	main._fxc_ensure()
	main._p21_ensure()
	check(main.fxc_houses == 17 and main.fxc_doorsteps == 38, "fxc 3 hub + 14 town houses + P2-1 building doorsteps")
	check(main.p21_buildings == 21 and main.p21_service_props == 21 and main.p21_guards.size() == 14, "p2-1 towns 5 buildings/services/2 guards each")
	check(main.P21_TOWNS.size() == 7 and main.FR_TOWNS["balcony_outpost"]["npcs"].size() == 4, "p2-1 seven rebuilt towns, balcony 4 NPCs")
	check(main.fxc_stalls >= 50 and main.fxc_rects.size() >= 75, "fxc all stalls + props have footprints")
	# player pushed out of hub house, town house, hub stall, town stall
	for fxc_p in [Vector2(120, 278), Vector2(6200 - 320, -3600 - 222), Vector2(632 + 32, 792 + 26), Vector2(6600 + 190 + 32, 300 + 26)]:
		main.progression.player_pos = fxc_p
		main._resolve_collision()
		check(not main._fxc_blocked(main.progression.player_pos, 11.0), "fxc player resolved out of footprint " + str(fxc_p))
	# mob resolved out of a stall footprint (same resolver as _update_monster hook)
	var fxc_mob_pos: Vector2 = main._fxc_resolve(Vector2(6600 + 222, 326), 16.0)
	check(not main._fxc_blocked(fxc_mob_pos, 15.0), "fxc mob resolved out of town stall")
	# spawn/paths/doors/services never trapped
	var fxc_clear := true
	for fxc_q in [Vector2(400, 680), main.flame_pos, main.anvil_pos, main.bank_pos, main.board_pos, main.npc_pos, main.qatir_pos, main.barbour_pos, main.shuaa_pos, Vector2(400, 860), Vector2(400, 792), Vector2(400, 872), Vector2(260, 278), Vector2(540, 278)]:
		if main._fxc_blocked(fxc_q, 0.0): fxc_clear = false
	check(fxc_clear, "fxc spawn/services/market path/fence gate/house gaps clear")
	# every town centre + every NPC schedule spot (day/dusk/night) clear
	var fxc_town_clear := true
	var fxc_saved_time: float = main.progression.day_time
	for fxc_tid in main.FR_TOWNS:
		if main._fxc_blocked(main.FR_TOWNS[fxc_tid]["pos"], 0.0): fxc_town_clear = false
		for fxc_h in [10.0, 17.5, 22.0]:
			main.progression.day_time = fxc_h
			for fxc_i in range(main.FR_TOWNS[fxc_tid]["npcs"].size()):
				if main._fxc_blocked(main._fr_npc_pos(fxc_tid, fxc_i), 0.0): fxc_town_clear = false
	main.progression.day_time = fxc_saved_time
	check(fxc_town_clear, "fxc town centres + NPC schedules clear of houses/stalls")
	var p21_unsafe := 0
	for p21_m in main.monsters:
		if main._p21_in_safe_zone(p21_m["spawn"]): p21_unsafe += 1
	check(p21_unsafe == 0 and main.p21_safe_relocated > 0, "p2-1 no hostile spawns in town safe zones")
	# no harvest node or mob spawn left inside a footprint
	var fxc_scatter_clear := true
	for fxc_n in main.nodes:
		if main._fxc_blocked(fxc_n["pos"], 0.0): fxc_scatter_clear = false
	for fxc_m in main.monsters:
		if main._fxc_blocked(fxc_m["spawn"], 0.0): fxc_scatter_clear = false
	check(fxc_scatter_clear, "fxc nodes/mob spawns nudged out of footprints")
	main.progression.player_pos = Vector2(400, 680)
	# --- fix-remaining A (_fx_) ---
	main._fx_tick()
	var fx_screen := Rect2(0, 0, 1600, 900)
	var fx_frame: Rect2 = main.ctl_boss_frame.get_global_rect()
	var fx_card: Rect2 = main.ctl_hud_backing.get_global_rect()
	check(fx_screen.encloses(fx_frame) and fx_frame.position.y >= 12.0 and not fx_frame.intersects(fx_card), "fx boss frame inside 1600x900, margin, clear of status card")
	check(main.boss_bar_bg.size.x >= 580.0 and main.boss_bar.position.x + 576.0 <= main.boss_bar_bg.position.x + main.boss_bar_bg.size.x, "fx boss bar full width fits bg (no overflow/clamp underfill)")
	check(not main.hud_region_bg.get_global_rect().intersects(fx_frame) and fx_screen.encloses(main.hud_region_bg.get_global_rect()), "fx region title clear of boss frame")
	var fx_qb_ok := true
	for fx_hb in main.hotbar_buttons:
		var fx_r: Rect2 = (fx_hb as Button).get_global_rect()
		if not fx_screen.encloses(fx_r): fx_qb_ok = false
	var fx_potion_r: Rect2 = (main.hotbar_buttons[0] as Button).get_global_rect()
	if fx_potion_r.position.y < 790.0 or fx_potion_r.end.y > 856.0: fx_qb_ok = false
	check(fx_qb_ok, "P1-4 potion inside frame bottom margin, drawer slots in frame")
	main._h03_tick() # real order: _fx_tick then _h03/_l1 (V1 sizes) wins
	await create_timer(0.3).timeout # anim8 dialogue slide-in (0.18s) settles; geometry is at-rest
	check(not main.dialogue_box.get_global_rect().intersects(main.prompt_label.get_global_rect()) and not main.prompt_label.get_global_rect().intersects(main.ui_subtitle_scrim.get_global_rect()) and not main.ui_subtitle_scrim.get_global_rect().intersects((main.hotbar_buttons[0] as Button).get_global_rect()), "fx bottom-center stack disjoint dialogue/prompt/subtitle/quickbar")
	# stale messages: transition flush keeps transition's own toast
	main.hud_status.text = "رسالة قديمة"; main._fx_tick()
	main.region = "valley"; main._fx_tick()
	check(main.hud_status.text == "", "fx stale toast flushed on region transition")
	main.hud_status.text = "الطابق ١: مهمة"; main.vt_active = true; main.vt_floor = 1; main._fx_tick()
	check(main.hud_status.text != "", "fx tower transition keeps its own task toast")
	main.vt_active = false; main.vt_floor = 0; main.region = "hub"; main._fx_tick()
	# dialogue sequential + dismiss
	main.dialogue_box.visible = false; main.fx_dlg_queue.clear(); main.fx_dlg_current = ""
	main._vs_say("حارس الجسر: أولى"); main._vs_say("حارس الجسر: ثانية")
	check(main.dialogue_label.text.contains("أولى") and main.fx_dlg_queue.size() == 1, "fx boss bark queued sequential, no overwrite")
	main._fx_dismiss_dialogue()
	check(main.dialogue_label.text.contains("ثانية") and main.fx_dlg_queue.is_empty(), "fx dismiss advances to queued line")
	main.fx_dlg_age = 2.0; main.hero_moving = true; main.fx_move_t = 1.0; main._fx_tick()
	check(not main.dialogue_box.visible, "fx sustained movement dismisses dialogue")
	main.hero_moving = false
	# loot: weapon bare sprite, toned beam, tight staggered labels
	main._td_clear_drops()
	var fx_drop_w: Dictionary = main._td_spawn_drop("wpn_storm_sword", 1, Vector2(1330, 560))
	var fx_drop_g: Dictionary = main._td_spawn_drop("gem_ember", 3, Vector2(1340, 565))
	main._fx_tick()
	var fx_kids: Array = (fx_drop_w["root"] as Node2D).get_children()
	var fx_beam_h := 0.0
	for fx_pt in (fx_kids[0] as Polygon2D).polygon: fx_beam_h = maxf(fx_beam_h, -fx_pt.y)
	check(fx_beam_h <= 30.0 and (fx_kids[0] as Polygon2D).color.a <= 0.05, "fx loot beam height/alpha toned")
	check(not (fx_kids[4] as CanvasItem).visible and not (fx_kids[5] as CanvasItem).visible and (fx_kids[6] as Sprite2D).visible, "fx weapon drop transparent sprite, no square card")
	check((fx_kids[7] as Label).size.x <= 170.0 and float(fx_drop_g.get("fx_label_y", 0.0)) < float(fx_drop_w.get("fx_label_y", 0.0)), "fx loot labels tight + de-overlapped stagger")
	main._td_clear_drops()
	# tower readability
	check(main.fx_tower_rim.size() == 4 and main.fx_tower_floor != null and main.fx_tower_floor.z_index < 0, "fx tower rim + floor tint present")
	check(main.fx_tower_bottom_shifted >= 10, "fx tower bottom orbs lifted clear of quick bar")
	# controls: drawer auto-collapse/reopen, padlock, parity, hitboxes, stick
	main.ui_drawer_open = true; main.boss_bar.visible = true; main.fx_scan_t = 0.0; main._fx_tick()
	check(not main.ui_drawer_open and main.fx_drawer_auto, "fx drawer auto-collapses on boss")
	main.boss_bar.visible = false; main.fx_scan_t = 0.0; main._fx_tick()
	main.fx_safe_t = 3.0; main._fx_tick()
	check(not main.ui_drawer_open, "P1-4 drawer stays closed when safe (calm HUD)")
	main.prompt_label.text = ""; main._fx_tick()
	check(main.fx_interact_locked and main.fx_lock.visible, "fx interact padlock when nothing to interact")
	main.prompt_label.text = "تفاعل: مقام"; main._fx_tick()
	check(not main.fx_interact_locked and not main.fx_lock.visible, "fx interact unlocks with prompt target")
	var fx_heavy: Button = main.touch_buttons["heavy"]
	check((fx_heavy.get_meta("ctl_label") as Label).text == "ضربة الحديد" and fx_heavy.tooltip_text == "ضربة الحديد" and (fx_heavy.get_meta("ctl_label") as Label).get_theme_font_size("font_size") >= 16, "fx ضربة الحديد label parity")
	var fx_hit_ok := true
	for fx_id in main.touch_buttons:
		if fx_id == "potion": continue
		var fx_b: Button = main.touch_buttons[fx_id]
		if fx_b.size.x < 48.0 or fx_b.size.y < 48.0: fx_hit_ok = false
	for fx_hb2 in main.hotbar_buttons:
		if (fx_hb2 as Button).size.x < 48.0 or (fx_hb2 as Button).size.y < 48.0: fx_hit_ok = false
	check(fx_hit_ok, "fx all touch hitboxes >=48")
	check(main.fx_stick_backing != null and main.ctl_stick_base_rect.modulate.a >= 0.85, "fx joystick contrast backing + idle alpha")
	# forest fog
	main._vf3_tick(); main._fx_tick()
	var fx_fog_ok: bool = main._fx_fog_target("forest") >= 0.26 and main.vf3_fog.size() == 6
	for fx_f in main.vf3_fog:
		if (fx_f as Sprite2D).z_index != 3950: fx_fog_ok = false
	check(fx_fog_ok, "fx forest fog z-order above entities + visible alpha target")
	# shot-cycle sequence freed-object guard (menus/boss/service churn)
	main._vs_open_inventory(); main._vs_close_service()
	main._vs_open_skills(); main._vs_close_service()
	main.toggle_pause(true); main.toggle_pause(false)
	check(main.service_buttons.is_empty() and is_instance_valid(main), "fx shot-cycle menu churn no freed refs")
	# --- hub screenshot fixes (_hubfix_) ---
	main.progression.player_pos = Vector2(400, 680)
	main.prompt_label.text = ""
	main._fx_tick(); main._hubfix_tick()
	var hf_atk: TextureRect = (main.touch_buttons["attack"] as Button).get_meta("ctl_icon")
	check(hf_atk.modulate.r > 1.4 and hf_atk.offset_right - hf_atk.offset_left >= 64.0, "hubfix هجوم icon large + bright")
	var hf_heavy: TextureRect = (main.touch_buttons["heavy"] as Button).get_meta("ctl_icon")
	check(hf_heavy.texture.resource_path == main._weapon_icon_path(main.progression.equipped_weapon), "hubfix ضربة الحديد icon = equipped weapon")
	check(not main.hud_weapon_icon.visible, "hubfix floating icon below تبديل removed")
	check(not main.fx_lock.visible, "hubfix no padlock on تفاعل in safe hub")
	check(not (main.touch_buttons["tome"] as Button).visible, "hubfix duplicate كتاب removed from أدوات drawer")
	check(main.pol2_tome_badge.position.x >= 60.0 and (main.progression.count(main.progression.equipped_tome) > 0 or not main.pol2_tome_badge.visible), "hubfix كتاب badge clear of icon, hidden at x0")
	check(main.hubfix_bonus_pill != null and main.hubfix_bonus_pill.visible == main.idea_bonus_label.visible, "hubfix بركة المنطقة dark pill behind label")
	check(main.hubfix_stalls >= 8 and main.hubfix_shadows >= 10 and main.hubfix_seam >= 20, "hubfix stalls varied %d shadows %d seam %d" % [main.hubfix_stalls, main.hubfix_shadows, main.hubfix_seam])
	var hf_mob: Dictionary = main.monsters[0]
	hf_mob["alive"] = true; hf_mob["pos"] = Vector2(400, 680); hf_mob["spawn"] = Vector2(-500, 250)
	main._hubfix_tick()
	check(hf_mob["pos"] == Vector2(400, 680) and hf_mob["spawn"] == Vector2(-500, 250), "P0-2 hub guard leaves foreign-region mob + spawn untouched (leash returns it)")
	hf_mob["spawn"] = Vector2(400, 680)
	main._hubfix_tick()
	check((hf_mob["pos"] as Vector2).x >= main.HUB_X and hf_mob["spawn"] == Vector2(400, 680), "P0-2 hub guard clamps hub-spawn mob to hub edge, spawn untouched")
	# awakening one-shot: New Game shows + saves seen; Continue never reshows
	main.start_new_game()
	check(main.hud_status.text.contains(main.progression.hero_name) and "awakening_hub" in main.narrative.seen_dialogue, "fx awakening one-shot on New Game, narrative-seen saved")
	main.continue_game()
	check(main.hud_status.text != main.FX_AWAKENING, "fx awakening not reshown on Continue")
	# --- Arabic character naming (_name_): strict Arabic letters only ---
	check(bool(main._name_validate("سيف الدين")[0]) and String(main._name_validate("سيف الدين")[1]) == "سيف الدين", "name Arabic name accepted")
	check(bool(main._name_validate("")[0]) and String(main._name_validate("")[1]) == main.NAME_DEFAULT, "name empty -> default smith name")
	check(not bool(main._name_validate("Lucas")[0]) and String(main._name_validate("Lucas")[2]).contains("العربية فقط"), "name Latin rejected with Arabic message")
	check(not bool(main._name_validate("سيف123")[0]) and not bool(main._name_validate("سيف١٢٣")[0]), "name digits (Latin+Arabic-Indic) rejected")
	check(not bool(main._name_validate("سيف!")[0]) and not bool(main._name_validate("سيف، الدين")[0]) and not bool(main._name_validate("aسيف")[0]), "name symbols/mixed rejected")
	check(not bool(main._name_validate("س")[0]) and bool(main._name_validate("حَدّاد الرماد")[0]), "name too-short rejected, diacritics accepted")
	main._show_title()
	main._name_open(false)
	check(main.name_panel.visible and main.name_edit.visible and main.name_edit.alignment == HORIZONTAL_ALIGNMENT_RIGHT, "name entry panel opens, RTL right-aligned")
	check(main.name_edit.virtual_keyboard_enabled, "name Android virtual keyboard enabled")
	main.name_edit.text = ""; main.name_edit.grab_focus()
	for cp in [0x0644, 0x064A, 0x062B]: # ل ي ث
		var type_key := InputEventKey.new(); type_key.pressed = true; type_key.unicode = cp
		root.push_input(type_key)
	await process_frame
	check(main.name_edit.text == "ليث" and not main.name_confirm_btn.disabled, "name Arabic keyboard typing inserts + validates")
	var erase_key := InputEventKey.new(); erase_key.pressed = true; erase_key.keycode = KEY_BACKSPACE; erase_key.physical_keycode = KEY_BACKSPACE
	root.push_input(erase_key)
	await process_frame
	check(main.name_edit.text == "لي", "name Backspace edits text (not Android Back)")
	main.name_edit.text = "Hero7"; main._name_refresh()
	check(main.name_confirm_btn.disabled and main.name_error.visible and main.name_error.text.contains("العربية فقط"), "name invalid entry disables confirm + Arabic error")
	main.name_edit.text = "ليث الرماد"; main._name_refresh()
	check(not main.name_confirm_btn.disabled, "name valid entry enables confirm")
	main._name_confirm()
	check(main.intro_playing and main.intro_player.visible and main.intro_skip_btn.visible, "intro cinematic plays after name entry, skippable")
	check(main.intro_player.stream != null, "intro video stream loads (Theora)")
	check(main.INTRO_SUBS.size() == 9 and "الشظية لي" in String(main.INTRO_SUBS[1][1]) and "الملك السابع" in String(main.INTRO_SUBS[7][1]) and not ("{hero}" in str(main.INTRO_SUBS)) and not ("اللاعب" in str(main.INTRO_SUBS)), "intro shards story, no hero/player mention")
	main._intro_tick()
	check(main.intro_sub.text != "", "intro Arabic subtitle shows")
	main._intro_finish()
	check(main.game_started and not main.name_panel.visible and main.progression.hero_name == "ليث الرماد", "name confirm + intro skip starts new game with chosen name")
	main._show_title(); main._intro_tick()
	check(main.intro_replay_btn.visible, "intro replay button on title")
	main._intro_play("ليث الرماد", "")
	check(main.intro_playing, "intro replay plays from title")
	main._intro_finish()
	check(not main.intro_playing and main.intro_pending_name == "", "intro replay finish returns without starting game")
	main.start_new_game("ليث الرماد")
	main._name_tick()
	check(main.name_hud_label.visible and main.name_hud_label.text == "ليث الرماد", "name HUD pill shows hero name")
	main._vs_say("رَاسِف: «أهلًا يا {hero}»")
	check(main.dialogue_label.text.contains("ليث الرماد") and not main.dialogue_label.text.contains("{hero}"), "name NPC dialogue substitutes {hero}")
	check(main.save_game(main.SAVE_PATH, true), "name save writes")
	main.progression.hero_name = "اسم مؤقت"
	check(main.load_game(main.SAVE_PATH) and main.progression.hero_name == "ليث الرماد", "name save/load roundtrip")
	var name_old := ProgressionData.new()
	name_old.from_dict({"level": 3})
	check(name_old.hero_name == main.NAME_DEFAULT, "name old save migrates to default smith name")
	main.toggle_pause(true); main._name_tick()
	check(main.name_rename_btn.visible, "name rename button in pause settings")
	main._name_open(true)
	check(main.name_edit.text == "ليث الرماد", "name rename prefilled with current name")
	main.name_edit.text = "قمر الدين"; main._name_confirm()
	check(main.progression.hero_name == "قمر الدين" and not main.name_panel.visible, "name rename applies + autosaves")
	main.toggle_pause(false)
	# --- unique boss mechanisms (_bm_) ---
	check(main.BM_DEFS.size() == 18, "bm 18 bosses/wardens/tower unique mechanisms")
	var bm_mechs := {}
	for bm_k in main.BM_DEFS: bm_mechs[main.BM_DEFS[bm_k]["mech"]] = true
	check(bm_mechs.size() == 18, "bm every mechanism name unique")
	main.bm_past_pos = [Vector2(400,680), Vector2(500,680), Vector2(600,680), Vector2(700,680)]
	for bm_k2 in main.BM_DEFS:
		main._bm_clear(); main.bm_step = 0
		main._bm_spawn(bm_k2, main.progression.player_pos + Vector2(200, 0))
		check(main.bm_zones.size() >= 3, "bm spawn telegraphs %s (%d zones)" % [bm_k2, main.bm_zones.size()])
	main._bm_clear()
	check(main.bm_zones.is_empty(), "bm zones clear cleanly")
	# --- P1-7 art identity: distinct wardens/mobs/portraits/signatures ---
	var p17_files := {"bridge": "btv_boss_haris_aljisr", "nassaj": "btv_boss_nassaj_alzill", "ghawwas": "btv_boss_alghawwas", "marid": "btv_boss_almarid", "banna": "btv_boss_albanna", "katib": "btv_boss_katib_alahd", "seventh": "btv_boss_almalik_alsabi", "rootheart": "btv_boss_qalb_aljidhr", "proud": "btv_boss_almutakabbir", "qabid": "btv_boss_qabid_alramad"}
	for p17_k in main.FR_WARDENS: p17_files[p17_k] = String(main.FR_WARDENS[p17_k]["file"])
	var p17_unique := {}; var p17_portraits := {}
	for p17_k2 in main.BM_DEFS:
		p17_unique[String(p17_files[p17_k2])] = true
		p17_portraits[main._boss_portrait_path(String(main.BM_DEFS[p17_k2]["name"]))] = true
		check(ResourceLoader.exists("res://assets/sprites/%s_idle_v04.png" % String(p17_files[p17_k2])), "p1-7 boss sprite " + p17_k2)
	check(p17_unique.size() == 18, "p1-7 18 distinct boss sprite files")
	check(p17_portraits.size() == 18, "p1-7 18 distinct boss portraits")
	var p17_mob_files := {}
	for p17_m in main.monsters: p17_mob_files[String(p17_m["file"])] = true
	check(p17_mob_files.size() >= 20, "p1-7 spawned mobs use distinct sprite files")
	check(main.has_method("_p17_warden_signature") and main.has_method("_p17_sync_warden"), "p1-7 warden signature/frame sync present")
	# --- TYPHON fire logo (_tf_) ---
	main._show_title(); main._tf_play(); main.tf_start_ms = Time.get_ticks_msec() - 900; main._tf_tick()
	check(main.tf_playing and main.tf_logo.visible and main.tf_logo.texture != null, "tf TYPHON logo animation plays, TYPHON-only texture")
	check(main.tf_fire.emitting and main.tf_fire.amount >= 80, "tf dragon throws fire particles")
	main._tf_skip()
	check(not main.tf_playing and not main.tf_logo.visible and not main.tf_fire.emitting, "tf skippable, hides cleanly")

	# --- verification risks (_vrisk_): overwrite/future/atomic/fresh/Back ---
	main.start_new_game("ليث الرماد")
	check(main.save_game(main.SAVE_PATH, true), "vrisk baseline save for overwrite warning")
	main._show_title(); main._vrisk_new_game_pressed()
	check(main.vrisk_warn_panel.visible and main.vrisk_warn_label.text.contains("حفظ سابق"), "vrisk New Game overwrite warning shows")
	main._handle_back()
	check(not main.vrisk_warn_panel.visible and not main.name_panel.visible, "vrisk Back cancels overwrite warning")
	main._vrisk_new_game_pressed(); main.vrisk_warn_yes.pressed.emit()
	check(main.name_panel.visible and main.vrisk_overwrite_confirmed, "vrisk overwrite confirm proceeds to Arabic name entry")
	main._name_close(); main.vrisk_overwrite_confirmed = false
	var vrisk_future_path := "user://vrisk_future.json"
	var vrisk_future := {"version": 999, "progression": {"hero_name": "قمر الدين"}, "narrative": {}}
	var vrisk_ff := FileAccess.open(vrisk_future_path, FileAccess.WRITE)
	vrisk_ff.store_string(JSON.stringify(vrisk_future)); vrisk_ff.close()
	check(main._read_save(vrisk_future_path).is_empty(), "vrisk future save rejected on load")
	check(not main.save_game(vrisk_future_path, true) and main._vrisk_save_version(vrisk_future_path) == 999, "vrisk future save not overwritten without confirmation")
	check(main._vrisk_save_version("user://save_future_v999.json") == 999, "vrisk future save archived separately")
	main.vrisk_overwrite_confirmed = true
	check(main.save_game(vrisk_future_path, true) and main._vrisk_save_version(vrisk_future_path) == main.SAVE_VERSION and main._vrisk_save_version("user://save_future_v999.json") == 999, "vrisk confirmed overwrite keeps future archive")
	main.progression.inventory["mat_cold_iron_ore"] = 11
	check(main.save_game(main.SAVE_PATH, true), "vrisk atomic save first")
	main.progression.inventory["mat_cold_iron_ore"] = 12
	check(main.save_game(main.SAVE_PATH, true) and not main._read_save(main.SAVE_BACKUP_PATH).is_empty(), "vrisk atomic backup valid after rotation")
	check(not FileAccess.file_exists(main.SAVE_PATH + ".tmp") and not FileAccess.file_exists(main.SAVE_PATH + ".old"), "vrisk atomic save leaves no tmp/old files")
	main.progression.lw_mercy = 99
	main.narrative.seen_dialogue.append("vrisk_stale_marker")
	check(main.load_game(main.SAVE_PATH) and main.progression.lw_mercy != 99 and not ("vrisk_stale_marker" in main.narrative.seen_dialogue), "vrisk load uses fresh progression/narrative objects")
	main.start_new_game("ليث الرماد")
	main._fx_dismiss_dialogue(); main.fx_dlg_queue.clear(); main.fx_dlg_current = ""; main.paused = false; main._vs_close_service()
	main._map_open_full(); main._handle_back()
	check(not main.map_full_open and not main.paused, "vrisk Back closes full map before pause")
	main._vs_say("رَاسِف: «اختبار الرجوع»"); main._handle_back()
	check(not main.dialogue_box.visible and not main.paused, "vrisk Back dismisses dialogue before pause")
	main.ui_drawer_open = true; main._handle_back()
	check(main.paused and main.pause_panel.visible, "vrisk Back in game still pauses (drawer is HUD, not modal)")
	main._handle_back()
	print("SMOKE TEST DONE failures=", failures)
	quit(1 if failures > 0 else 0)

func _key_event(action: String) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	return e
