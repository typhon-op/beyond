extends SceneTree
## A03 enemy animation audit: every enemy idle/move/warning/attack/hit/death
## frame wiring. Run: godot --headless --path game -s res://tests/audit_a03_anim_test.gd
## Known art gap (A02): only 3/30 regular mobs have attack_v04; dash falls
## back to telegraph, recover to idle for the rest. Printed, not failed.
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func tex_has(spr: Sprite2D, frag: String) -> bool:
	return spr != null and spr.texture != null and frag in spr.texture.resource_path
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main = load("res://main.tscn").instantiate(); root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 30: await process_frame
	main.dodge_timer = 5.0 # strikes below must not move/kill the hero

	# --- asset matrix: 30 mobs + 18 bosses (bridge, 7 story, 2 tower, 8 wardens)
	var alias := {"crawler": "jamra_zahifa", "dancer": "raqis_aldukhan", "blower": "nafikh_aljamr"}
	var attack_mobs := 0
	for type_id in main.MONSTER_TYPES:
		var f: String = alias.get(type_id, type_id)
		for fr in ["idle", "move_1", "move_2", "telegraph", "hurt", "death"]:
			check(ResourceLoader.exists("res://assets/sprites/btv_mon_%s_%s_v04.png" % [f, fr]), "A03 mob frame %s %s" % [f, fr])
		if ResourceLoader.exists("res://assets/sprites/btv_mon_%s_attack_v04.png" % f): attack_mobs += 1
	print("A03 mob attack_v04 coverage: ", attack_mobs, "/", main.MONSTER_TYPES.size(), " (gap = A02 art)")
	for base in ["btv_boss_haris_aljisr", "btv_boss_nassaj_alzill", "btv_boss_alghawwas", "btv_boss_almarid",
			"btv_boss_albanna", "btv_boss_katib_alahd", "btv_boss_almalik_alsabi", "btv_boss_qalb_aljidhr",
			"btv_boss_almutakabbir", "btv_boss_qabid_alramad", "btv_boss_warden_nebula", "btv_boss_warden_salt",
			"btv_boss_warden_reed", "btv_boss_warden_anvil", "btv_boss_warden_canyon", "btv_boss_warden_balcony",
			"btv_boss_warden_drowned", "btv_boss_warden_waste_deep"]:
		for fr in ["idle", "move_1", "move_2", "telegraph", "attack", "hurt", "death_1", "death_2", "death_3"]:
			check(ResourceLoader.exists("res://assets/sprites/%s_%s_v04.png" % [base, fr]), "A03 boss frame %s %s" % [base, fr])

	# --- regular mob wiring via _sync_monster
	var m: Dictionary = {}
	for cand in main.monsters:
		if String(cand["type"]) == "crawler": m = cand; break
	check(not m.is_empty(), "A03 crawler spawned")
	m["alive"] = true; m["flash"] = 0.0; m["state"] = "idle"; m["anim_moved_msec"] = -10000
	m["prev_pos"] = m["pos"]; main._sync_monster(m)
	check(tex_has(m["poly"], "_idle_"), "A03 mob stationary idle")
	m["pos"] = (m["pos"] as Vector2) + Vector2(6, 0); main._sync_monster(m) # AI moves in idle state
	check(tex_has(m["poly"], "_move_"), "A03 mob moving (idle state) shows move")
	m["state"] = "strafe"; m["anim_moved_msec"] = -10000; m["prev_pos"] = m["pos"]; main._sync_monster(m)
	check(tex_has(m["poly"], "_move_"), "A03 mob strafe shows move")
	m["state"] = "telegraph"; main._sync_monster(m)
	check(tex_has(m["poly"], "_telegraph_"), "A03 mob warning telegraph")
	m["state"] = "dash"; main._sync_monster(m)
	check(tex_has(m["poly"], "_telegraph_") or tex_has(m["poly"], "_attack_"), "A03 mob dash strike frame (attack or fallback)")
	m["flash"] = 0.12; main._sync_monster(m)
	check(tex_has(m["poly"], "_hurt_"), "A03 mob hit hurt")
	m["flash"] = 0.0; m["alive"] = false; m["anim_death_msec"] = Time.get_ticks_msec() - 800; main._sync_monster(m)
	check(tex_has(m["poly"], "_death_3_"), "A03 mob death sequence reaches death_3")
	m["alive"] = true; m["state"] = "idle"; main._sync_monster(m)
	# mob with painted attack frame
	main._add_monster("haris_alarchive", main.progression.player_pos + Vector2(200, 0))
	var am: Dictionary = main.monsters[main.monsters.size() - 1]
	am["flash"] = 0.0; am["state"] = "dash"; main._sync_monster(am)
	check(tex_has(am["poly"], "_attack_"), "A03 mob dash attack where painted")
	am["state"] = "recover"; main._sync_monster(am)
	check(tex_has(am["poly"], "_attack_"), "A03 mob recover attack where painted")

	# --- story bosses RA/RB/RC: idle, warning, attack, hit
	var cds := {"sweep": 9.0, "fan": 9.0, "snare": 9.0, "dive": 9.0, "rain": 9.0, "slam": 9.0, "mirage": 9.0, "decree": 9.0, "summon": 9.0}
	main.ra_boss_active = "nassaj"
	var ra: Dictionary = main.ra_bosses["nassaj"]
	ra["alive"] = true; ra["stagger"] = 0.0; ra["flash"] = 0.0; ra["phase"] = 1; ra["cooldowns"] = cds.duplicate()
	ra["state"] = "idle"; main.progression.player_pos = ra["pos"] + Vector2(50, 0); main._ra_boss_update("nassaj", 0.016)
	check(tex_has(ra["spr"], "_idle_"), "A03 RA boss stationary idle")
	ra["state"] = "tele_sweep"; ra["timer"] = 0.5; main._ra_boss_update("nassaj", 0.016)
	check(tex_has(ra["spr"], "_telegraph_"), "A03 RA boss warning telegraph")
	ra["timer"] = 0.0; main._ra_boss_update("nassaj", 0.016)
	check(tex_has(ra["spr"], "_attack_") and String(ra["state"]) == "recover", "A03 RA boss attack on strike")
	ra["flash"] = 0.12; main._ra_boss_update("nassaj", 0.016)
	check(tex_has(ra["spr"], "_hurt_"), "A03 RA boss hit hurt")
	main.ra_boss_active = ""; main.rb_boss_active = "marid"
	var rb: Dictionary = main.rb_bosses["marid"]
	rb["alive"] = true; rb["stagger"] = 0.0; rb["flash"] = 0.0; rb["phase"] = 1; rb["cooldowns"] = cds.duplicate()
	rb["state"] = "idle"; main.progression.player_pos = rb["pos"] + Vector2(50, 0); main._rb_boss_update("marid", 0.016)
	check(tex_has(rb["spr"], "_idle_"), "A03 RB boss stationary idle")
	rb["state"] = "tele_fan"; rb["timer"] = 0.0; main._rb_boss_update("marid", 0.016)
	check(tex_has(rb["spr"], "_attack_"), "A03 RB boss attack on strike")
	rb["state"] = "rain"; rb["timer"] = 1.0; rb["rain_left"] = 2; rb["flash"] = 0.0; main._rb_boss_update("marid", 0.016)
	check(tex_has(rb["spr"], "_attack_"), "A03 RB boss rain channel frame")
	main.rb_boss_active = ""; main.rc_boss_active = "katib"
	var rc: Dictionary = main.rc_bosses["katib"]
	rc["alive"] = true; rc["stagger"] = 0.0; rc["flash"] = 0.0; rc["phase"] = 1; rc["cooldowns"] = cds.duplicate(); rc["channel_timer"] = 99.0
	rc["state"] = "idle"; main.progression.player_pos = rc["pos"] + Vector2(50, 0); main._rc_boss_update("katib", 0.016)
	check(tex_has(rc["spr"], "_idle_"), "A03 RC boss stationary idle")
	rc["state"] = "tele_decree"; rc["timer"] = 0.0; rc["decree_pos"] = main.progression.player_pos + Vector2(400, 0); main._rc_boss_update("katib", 0.016)
	check(tex_has(rc["spr"], "_attack_"), "A03 RC boss decree attack")
	rc["flash"] = 0.12; main._rc_boss_update("katib", 0.016)
	check(tex_has(rc["spr"], "_hurt_"), "A03 RC boss hit hurt")

	main.rc_boss_active = ""
	# --- bridge keeper: charge attack + hit
	var bb: Dictionary = main.boss
	bb["alive"] = true; bb["stagger"] = 0.0; bb["flash"] = 0.0; bb["phase"] = 1; bb["cooldowns"] = cds.duplicate()
	bb["pos"] = Vector2(2150, 450); bb["state"] = "charge"; bb["timer"] = 1.0; bb["charge_dir"] = Vector2.RIGHT; bb["charge_hit"] = true
	main.progression.player_pos = Vector2(2000, 450); main._vs_boss_update(0.016)
	check(tex_has(bb["spr"], "_attack_"), "A03 bridge charge attack")
	bb["state"] = "recover"; bb["timer"] = 1.0; bb["flash"] = 0.12; main._vs_boss_update(0.016)
	check(tex_has(bb["spr"], "_hurt_"), "A03 bridge hit hurt")

	# --- wardens: warning, signature/recover attack, hit, death
	var wk := "nebula"
	var wb: Dictionary = main.fr_wardens.get(wk, {})
	check(not wb.is_empty(), "A03 warden spawned")
	if not wb.is_empty():
		wb["alive"] = true; wb["flash"] = 0.0; wb["state"] = "telegraph"; main._p17_sync_warden(wk)
		check(tex_has(wb["spr"], "_telegraph_"), "A03 warden warning telegraph")
		wb["state"] = "recover"; main._p17_sync_warden(wk)
		check(tex_has(wb["spr"], "_attack_"), "A03 warden melee strike attack (recover)")
		wb["state"] = "signature"; main._p17_sync_warden(wk)
		check(tex_has(wb["spr"], "_attack_"), "A03 warden signature attack")
		wb["flash"] = 0.15; main._p17_sync_warden(wk)
		check(tex_has(wb["spr"], "_hurt_"), "A03 warden hit hurt")
		wb["flash"] = 0.0; wb["alive"] = false; main._p17_sync_warden(wk)
		check(tex_has(wb["spr"], "_death_1_"), "A03 warden death frame")

	# --- tower boss: warning -> attack, hit
	main.vt_floor = 3
	main._p2_vt_boss("test", "btv_boss_almutakabbir_idle_v01", 1000, 0, 10, 5)
	var vt: Dictionary = main.vt_boss
	main.progression.player_pos = vt["pos"] + Vector2(60, 0)
	vt["telegraph"] = 0.5; vt["cooldown"] = 9.0; vt["flash"] = 0.0; vt["stagger"] = 0.0; vt["exposed"] = 0.0
	main._p2_vt_boss_ai(0.016)
	check(tex_has(vt["spr"], "_telegraph_"), "A03 tower boss warning telegraph")
	vt["telegraph"] = 0.01; main._p2_vt_boss_ai(0.05); main._p2_vt_boss_ai(0.016)
	check(tex_has(vt["spr"], "_attack_"), "A03 tower boss attack on strike")
	vt["flash"] = 0.12; main._p2_vt_boss_ai(0.016)
	check(tex_has(vt["spr"], "_hurt_"), "A03 tower boss hit hurt")

	# --- boss death sequence starts at death_1 (RA/RB/RC/bridge/warden/tower callers)
	main._fx_boss_death_seq(ra["spr"], "btv_boss_nassaj_alzill")
	check(tex_has(ra["spr"], "_death_1_"), "A03 boss death sequence death_1")
	print("AUDIT_A03 failures=", failures); quit(1 if failures else 0)
