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
	check(main.audio_ready, "A5 audio ready")
	# phase 1: no layer
	main.boss_active = true
	main.boss = {"alive": true, "phase": 1}
	main._a4_music_tick(1.0)
	check(main.a5_phase_layer_phase == 1, "A5 phase1 tracked")
	check(main.a5_phase_player == null or not main.a5_phase_player.playing, "A5 phase1 silent")
	# phase 2: layer fades in at -16 dB, pitch 1.0, on Music bus
	main.boss["phase"] = 2
	main._a4_music_tick(3.0)
	check(main.a5_phase_player != null and main.a5_phase_player.playing, "A5 phase2 layer playing")
	check(absf(main.a5_phase_player.volume_db - (-16.0)) < 0.05, "A5 phase2 volume -16")
	check(absf(main.a5_phase_player.pitch_scale - 1.0) < 0.01, "A5 phase2 pitch 1.0")
	check(main.a5_phase_player.bus == "Music", "A5 layer on Music bus (slider/duck apply)")
	var wav: AudioStreamWAV = main.a5_phase_player.stream
	check(wav != null and wav.loop_mode == AudioStreamWAV.LOOP_FORWARD and wav.loop_end > 0, "A5 layer loops")
	# phase 3: louder + faster
	main.boss["phase"] = 3
	main._a4_music_tick(3.0)
	check(absf(main.a5_phase_player.volume_db - (-11.0)) < 0.05, "A5 phase3 volume -11")
	check(main.a5_phase_player.pitch_scale > 1.1, "A5 phase3 pitch up")
	# fight over: layer fades out and stops
	main.boss_active = false
	main._a4_music_tick(3.0)
	check(not main.a5_phase_player.playing, "A5 layer stops after fight")
	check(main.a5_phase_layer_phase == 0, "A5 phase reset")
	print("AUDIT_A5 failures=", failures); quit(1 if failures else 0)
