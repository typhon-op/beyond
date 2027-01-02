extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	# A3: every music track 90s+ (all tracks 90s+), second section in tool
	for r in ["hub","valley","forest","marsh","desert","heights","ruins","throne","waste"]:
		var st: AudioStream = load("res://assets/audio/mus_%s_loop.ogg" % r)
		check(st != null and st.get_length() >= 90.0, "A3 explore 90s+ " + r + " " + str(snappedf(st.get_length(), 0.1)) if st else "A3 missing " + r)
	for r in ["valley","forest","marsh","desert","heights","ruins","throne","waste"]:
		var st: AudioStream = load("res://assets/audio/mus_boss_%s_loop.ogg" % r)
		check(st != null and st.get_length() >= 90.0, "A3 boss 90s+ " + r)
	var fb: AudioStream = load("res://assets/audio/mus_boss_loop.ogg")
	check(fb != null and fb.get_length() >= 90.0, "A3 boss fallback 90s+")
	var main = load("res://main.tscn").instantiate(); root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 30: await process_frame
	check(main.music_current >= 0, "A3 music player active")
	var player: AudioStreamPlayer = main.music_players[main.music_current]
	# exploration track does not loop; boss does
	check(player.stream is AudioStreamOggVorbis and not (player.stream as AudioStreamOggVorbis).loop, "A3 explore no loop (gap between plays)")
	# simulate track end -> quiet gap armed, still silent mid-gap, resumes after
	main.fx_in_combat = false; main.boss_active = false
	main.ra_boss_active = ""; main.rb_boss_active = ""; main.rc_boss_active = ""; main.fr_warden_active = ""
	if main.dialogue_box: main.dialogue_box.visible = false
	player.stop(); main.a3_gap_t = -1.0
	main._a4_music_tick(0.1)
	check(main.a3_gap_t > 9.0 and not player.playing, "A3 quiet gap armed")
	main._a4_music_tick(5.0)
	check(not player.playing, "A3 silent mid-gap")
	main._a4_music_tick(6.0)
	check(player.playing and main.a3_gap_t < 0.0, "A3 music resumes after gap")
	# combat during gap brings music back immediately
	player.stop(); main.a3_gap_t = 8.0; main.fx_in_combat = true
	main._a4_music_tick(0.1)
	check(player.playing and main.a3_gap_t < 0.0, "A3 combat ends gap")
	print("AUDIT_A3 failures=", failures); quit(1 if failures else 0)
