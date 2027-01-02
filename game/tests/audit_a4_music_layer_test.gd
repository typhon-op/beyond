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
	var idx := AudioServer.get_bus_index("Music")
	check(idx >= 0, "A4 music bus exists")
	# explore neutral
	main.fx_in_combat = false; main.boss_active = false
	main.ra_boss_active = ""; main.rb_boss_active = ""; main.rc_boss_active = ""; main.fr_warden_active = ""
	if main.dialogue_box: main.dialogue_box.visible = false
	main.a4_music_offset_db = 0.0; main._a4_music_tick(1.0); main._apply_settings()
	var explore_db: float = AudioServer.get_bus_volume_db(idx)
	check(main.a4_music_state == "explore" and absf(main.a4_music_offset_db) < 0.01, "A4 explore neutral")
	# combat lifts +3
	main.fx_in_combat = true
	main._a4_music_tick(1.0)
	check(main.a4_music_state == "combat", "A4 combat state")
	check(absf(AudioServer.get_bus_volume_db(idx) - (explore_db + 3.0)) < 0.05, "A4 combat +3dB")
	# dialogue ducks -6 and wins over combat
	if main.dialogue_box: main.dialogue_box.visible = true
	main._a4_music_tick(2.0)
	check(main.a4_music_state == "dialogue", "A4 dialogue state wins")
	check(absf(AudioServer.get_bus_volume_db(idx) - (explore_db - 6.0)) < 0.05, "A4 dialogue -6dB")
	# fade is gradual, not a jump
	if main.dialogue_box: main.dialogue_box.visible = false
	main.fx_in_combat = false
	main._a4_music_tick(0.1)
	check(main.a4_music_offset_db > -6.0 and main.a4_music_offset_db < 0.0, "A4 fade gradual")
	main._a4_music_tick(2.0)
	check(absf(AudioServer.get_bus_volume_db(idx) - explore_db) < 0.05, "A4 returns to explore")
	# sliders still work under layering: music slider moves bus, sfx independent
	main.settings["music"] = 0.4; main._apply_settings()
	var quieter: float = AudioServer.get_bus_volume_db(idx)
	check(quieter < explore_db - 3.0, "A4 music slider works")
	var sfx_idx := AudioServer.get_bus_index("SFX")
	var sfx_before: float = AudioServer.get_bus_volume_db(sfx_idx)
	main.settings["sfx"] = 0.3; main._apply_settings()
	check(AudioServer.get_bus_volume_db(sfx_idx) < sfx_before - 3.0, "A4 sfx slider independent")
	check(absf(AudioServer.get_bus_volume_db(idx) - quieter) < 0.05, "A4 sfx slider leaves music")
	print("AUDIT_A4 failures=", failures); quit(1 if failures else 0)
