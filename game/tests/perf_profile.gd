extends SceneTree
## P3-4 desktop performance profile (headless, CPU sim only — no GPU draw cost).
## Run isolated: HOME=/tmp/btv-perf-home godot --headless --path game -s res://tests/perf_profile.gd
## Measures: boot wall time + stage offsets, frame CPU ms (physics+process) avg/p50/p95/max
## for hub idle, 30-mob fight, boss fight; node/object counts; pool created vs reused;
## texture-cache bytes; static memory. Device numbers still required for P3 gate.

const DT := 1.0 / 60.0
var main

func _stats(name: String, samples: Array) -> void:
	samples.sort()
	var n := samples.size()
	var sum := 0.0
	for v in samples: sum += float(v)
	print("PERF ", name, " frames=", n,
		" avg_ms=", snappedf(sum / maxf(1.0, float(n)), 0.001),
		" p50_ms=", snappedf(float(samples[n / 2]), 0.001),
		" p95_ms=", snappedf(float(samples[mini(n - 1, int(n * 0.95))]), 0.001),
		" max_ms=", snappedf(float(samples[n - 1]), 0.001))

var phys_ms := 0.0
var proc_ms := 0.0
func _frame() -> float:
	var t0 := Time.get_ticks_usec()
	main._physics_process(DT)
	var t1 := Time.get_ticks_usec()
	main._process(DT)
	var t2 := Time.get_ticks_usec()
	phys_ms += float(t1 - t0) / 1000.0
	proc_ms += float(t2 - t1) / 1000.0
	return float(t2 - t0) / 1000.0

func _run_frames(name: String, count: int, refill_hp: bool) -> void:
	var samples: Array = []
	var peak_proj := 0
	var peak_float := 0
	for i in range(count):
		if refill_hp and i % 30 == 0:
			main.progression.hero_hp = main.progression.max_hp()
		if main.memory_card and main.memory_card.visible:
			main.memory_card.visible = false
			main.memory_label.visible = false
		if main.service_open:
			main._vs_close_service()
		samples.append(_frame())
		peak_proj = maxi(peak_proj, main.projectiles.size())
		peak_float = maxi(peak_float, main.floaters.size())
	_stats(name, samples)
	print("PERF ", name, " split_avg physics_ms=", snappedf(phys_ms / count, 0.001), " process_ms=", snappedf(proc_ms / count, 0.001))
	phys_ms = 0.0; proc_ms = 0.0
	print("PERF ", name, " peak_projectiles=", peak_proj, " peak_floaters=", peak_float,
		" pool_created=", main.perf_pool_created, " pool_reused=", main.perf_pool_reused,
		" proj_pool_free=", main.proj_sprite_pool.size(), " floater_pool_free=", main.floater_pool.size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var t_boot := Time.get_ticks_msec()
	var scene: PackedScene = load("res://main.tscn")
	main = scene.instantiate()
	root.add_child(main)
	for _i in range(3600):
		if main.vrisk_boot_ready: break
		await process_frame
	print("PERF boot_wall_ms=", Time.get_ticks_msec() - t_boot,
		" boot_ready=", main.vrisk_boot_ready, " stages_ms=", main.boot_stage_ms)
	print("PERF boot nodes=", main.get_child_count(),
		" objects=", Performance.get_monitor(Performance.OBJECT_COUNT),
		" static_mem_mb=", snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1),
		" tex_cache_entries=", main.texture_cache.size(),
		" tex_cache_mb=", snappedf(float(main.texture_cache_bytes) / 1048576.0, 0.1),
		" monsters=", main.monsters.size(), " nodes_world=", main.nodes.size())
	main.rng.seed = 12345
	main.start_new_game()
	# Hub idle at spawn.
	_run_frames("hub_idle", 600, false)
	# 30-mob fight: ring 30 existing monsters around hero in the valley.
	var hero: Vector2 = Vector2(1500, 450)
	main.progression.player_pos = hero
	var placed := 0
	for m in main.monsters:
		if placed >= 30: break
		if not m.get("alive", false): continue
		var a := TAU * float(placed) / 30.0
		m["pos"] = hero + Vector2(cos(a), sin(a)) * (140.0 + float(placed % 5) * 40.0)
		m["spawn"] = m["pos"]
		m["hp"] = 100000
		m["max_hp"] = 100000
		placed += 1
	print("PERF 30mob placed=", placed)
	main.touch_attack = true
	_run_frames("mob30_fight", 600, true)
	main.touch_attack = false
	# Boss fight: walk onto bridge deck triggers حارس الجسر.
	main.progression.player_pos = Vector2(2045, 450)
	for _i in range(30):
		_frame()
	print("PERF boss active=", main.boss_active, " boss_hp=", int(main.boss.get("hp", 0)))
	main.progression.player_pos = (main.boss["pos"] as Vector2) + Vector2(-120, 0)
	main.touch_attack = true
	_run_frames("boss_fight", 600, true)
	main.touch_attack = false
	print("PERF final objects=", Performance.get_monitor(Performance.OBJECT_COUNT),
		" static_mem_mb=", snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1),
		" tex_cache_mb=", snappedf(float(main.texture_cache_bytes) / 1048576.0, 0.1),
		" pool_created=", main.perf_pool_created, " pool_reused=", main.perf_pool_reused)

	# Per-tick breakdown of the _sync_boss_portrait dispatcher (25 module ticks).
	var ticks := ["_polish_ceremony_tick","_shot_tick","_ui_tick","_map_tick","_qp_tick","_vf2_tick","_vf3_tick","_idea_tick","_vfq_tick","_vr_tick","_mo_tick","_fa_tick","_sf_tick","_fx_tick","_hubfix_tick","_p14_tick","_qst_tick","_p24_tick","_lt_tick","_name_tick","_intro_tick","_tf_tick","_fxc_tick","_p21_tick"]
	for tn in ticks:
		var tt0 := Time.get_ticks_usec()
		for _i in range(300):
			main.call(tn)
		print("PERF tick ", tn, " avg_ms=", snappedf(float(Time.get_ticks_usec() - tt0) / 300000.0, 0.001))
	var ct0 := Time.get_ticks_usec()
	for _i in range(300):
		main._cf_tick(DT)
	print("PERF tick _cf_tick avg_ms=", snappedf(float(Time.get_ticks_usec() - ct0) / 300000.0, 0.001))

	for fn in ["_fr_refresh_active", "_update_minimap", "_update_hud", "_mx_chunk_manager"]:
		var ft0 := Time.get_ticks_usec()
		for _i in range(100):
			main.call(fn)
		print("PERF fn ", fn, " avg_ms=", snappedf(float(Time.get_ticks_usec() - ft0) / 100000.0, 0.001))
	var gt0 := Time.get_ticks_usec()
	for _i in range(20):
		main._fr_chunk_manager(true)
	print("PERF fn _fr_chunk_manager(force) avg_ms=", snappedf(float(Time.get_ticks_usec() - gt0) / 20000.0, 0.001))
	print("PERF DONE")
	quit(0)
