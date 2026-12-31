extends SceneTree
## The hero must not carry two hammers.
var failures := 0

func _check(ok: bool, what: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + what)
	if not ok: failures += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	await process_frame
	for spec in [["wpn_cold_hammer", false], ["wpn_builder_hammer", false], ["wpn_heartroot_maul", false], ["wpn_storm_sword", true]]:
		main.progression.equipped_weapon = spec[0]
		main._apply_hero_look()
		_check(main.hero_weapon_spr.visible == spec[1], "%s held sprite visible=%s" % [spec[0], spec[1]])
	print("AUDIT_HERO_WEAPON failures=%d" % failures)
	quit(1 if failures else 0)
