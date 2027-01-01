extends SceneTree
var failures := 0
func check(c: bool, n: String) -> void:
	if c: print("PASS: ", n)
	else: failures += 1; printerr("FAIL: ", n)
func _btn_texts(main) -> Array:
	var out: Array = []
	for b in main.service_buttons:
		if is_instance_valid(b): out.append((b as Button).text)
	return out
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var main = load("res://main.tscn").instantiate(); root.add_child(main)
	for i in 900:
		if main.vrisk_boot_ready: break
		await process_frame
	main.start_new_game()
	for i in 30: await process_frame
	# Opening: skippable intro (button + Back path exists)
	check(main.intro_skip_btn != null and main.intro_skip_btn.text.contains("تخطي"), "A04 opening skip button")
	# Shards: one def + 2 pages for each of the 6 shards
	check(main.A04_SHARD_DEFS.size() == 6, "A04 six shard cutscenes")
	for sid in main.A04_SHARD_DEFS:
		var pages: Array = main._a04_shard_pages(String(sid))
		check(pages.size() == 2, "A04 %s two pages" % sid)
		check(String(pages[1]).contains("من ٦"), "A04 %s progress page" % sid)
	check(main._a04_shard_pages("shard_unknown").is_empty(), "A04 unknown shard no panel")
	# Gain a shard in play: panel opens, skip closes it, never repeats
	main.progression.seal_shards.append("shard_bridge")
	for i in 10: await process_frame
	check(main.service_open, "A04 shard panel opens")
	check(main.service_title.text == "شظية الجسر", "A04 shard panel title")
	check("تخطي »" in _btn_texts(main), "A04 shard skip button")
	check("إغلاق" in _btn_texts(main), "A04 shard close button")
	main._vs_close_service() # skip
	for i in 10: await process_frame
	check(not main.service_open, "A04 shard skipped closed")
	check(main.a04_pending_shards.is_empty(), "A04 shard not re-queued")
	# Queue: shard gained while a service panel is open waits, then shows
	main._vs_open_service("اختبار", "لوحة", [["رجوع", func() -> void: main._vs_close_service()]])
	main.progression.seal_shards.append("shard_darkness")
	for i in 10: await process_frame
	check(main.service_title.text == "اختبار", "A04 shard waits behind service")
	main._vs_close_service()
	for i in 10: await process_frame
	check(main.service_open and main.service_title.text == "شظية العُتْمَة", "A04 queued shard shows after")
	# Next page then finish
	main._a04_show_shard_page("shard_darkness", 1)
	check(main.service_body.text.contains("2 من ٦"), "A04 progress count 2")
	check(not ("تخطي »" in _btn_texts(main)), "A04 last page no skip needed")
	main._vs_close_service()
	# Endings: both + resealed paged, explicit skip on non-last pages
	var snap: Dictionary = main._n06_snapshot()
	for kind in ["fallen", "steadfast", "resealed"]:
		main._n06_show_ending(kind, snap)
		check(main.service_open, "A04 ending %s opens" % kind)
		check("تخطي »" in _btn_texts(main), "A04 ending %s skip button" % kind)
		check("التالي" in _btn_texts(main), "A04 ending %s next button" % kind)
		main._vs_close_service() # skip whole ending
		check(not main.service_open, "A04 ending %s skipped" % kind)
	print("AUDIT_A04 failures=", failures); quit(1 if failures else 0)
