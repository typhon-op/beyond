extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main = load("res://main.tscn").instantiate(); root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 30: await process_frame
	# inventory: explore music + ambience per region, shared boss loop
	for r in ["hub", "valley", "forest", "marsh", "desert", "heights", "ruins", "throne", "waste"]:
		check(ResourceLoader.exists("res://assets/audio/mus_%s_loop.ogg" % r), "A05 music " + r)
		check(ResourceLoader.exists("res://assets/audio/amb_%s_loop.ogg" % r), "A05 ambience " + r)
	check(ResourceLoader.exists("res://assets/audio/mus_boss_loop.ogg"), "A05 boss music")
	# every loaded sfx id resolves to a non-empty stream (no silent aliases)
	for id in main.sfx_streams:
		var s = main.sfx_streams[id]
		check(s != null and s.get_length() > 0.03, "A05 sfx stream " + id)
	for e in ["ash", "ember", "shadow", "poison", "heat", "frost", "lightning", "void"]:
		check(main.sfx_streams.has("cast_" + e) and main.sfx_streams.has("nova_" + e), "A05 cast/nova " + e)
	for r in ["forest", "marsh", "desert", "heights", "ruins", "throne", "waste"]:
		check(main.sfx_streams.has("boss_intro_" + r) and main.sfx_streams.has("boss_defeat_" + r), "A05 boss sting " + r)
	check(main.sfx_streams.has("boss_roar"), "A05 boss_roar resolves (was missing-file fallback)")
	if main.sfx_streams.has("boss_roar"):
		var rl: float = main.sfx_streams["boss_roar"].get_length()
		check(rl > 0.5 and rl < 1.5, "A05 boss_roar length")
	# per-region boss pitch variant + explore reset
	main._set_ambience("throne", true)
	main._set_music("boss")
	check(absf(main.music_players[main.music_current].pitch_scale - 1.0) < 0.001, "D1 unique boss theme pitch 1.0")
	for r in ["valley","forest","marsh","desert","heights","ruins","throne","waste"]:
		check(ResourceLoader.exists("res://assets/audio/mus_boss_" + r + "_loop.ogg"), "D1 boss theme " + r)
	main._set_music("valley")
	check(absf(main.music_players[main.music_current].pitch_scale - 1.0) < 0.001, "A05 explore pitch reset")
	# region walk mid-boss keeps boss music; instant teleport resets
	main._set_music("boss")
	main._set_ambience("forest")
	check(main.music_region == "boss", "A05 region walk keeps boss music")
	main._set_ambience("hub", true)
	check(main.music_region == "hub", "A05 instant ambience resets music")
	# warden-kill safety net: boss music + no active boss -> region loop
	main._set_music("boss")
	main.fr_warden_active = ""; main.ra_boss_active = ""; main.rb_boss_active = ""
	main.rc_boss_active = ""; main.boss_active = false; main.hero_dead = false
	main._fr_warden_physics(0.016)
	check(main.music_region != "boss", "A05 orphan boss music restored")
	print("AUDIT_A05 failures=", failures); quit(1 if failures else 0)
