extends SceneTree
## D3: English story translation. Arabic is default/source of truth; every
## *_ar story field in narrative/quests/jinn JSON has an *_en twin, and the
## language toggle switches boss/NPC/item/journal/quest/ending text.
## Run: godot --headless --path game -s res://tests/audit_english_story_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)


func _has_arabic(text: String) -> bool:
	for i in text.length():
		var c := text.unicode_at(i)
		if c >= 0x600 and c <= 0x6FF:
			return true
	return false


func _audit_fields(value, path: String, stats: Dictionary) -> void:
	if value is Dictionary:
		for k in value.keys():
			var key := String(k)
			if key.ends_with("_ar") and value[k] is String:
				stats["ar"] = int(stats["ar"]) + 1
				var en_key := key.substr(0, key.length() - 3) + "_en"
				var en := String(value.get(en_key, ""))
				if en.strip_edges() == "" or _has_arabic(en):
					stats["bad"] = int(stats["bad"]) + 1
					printerr("FAIL: D3 missing/Arabic EN at ", path, "/", en_key)
				else:
					stats["en"] = int(stats["en"]) + 1
				for ph in ["{hero}", "{count}", "{total}", "{order}", "%s"]:
					if String(value[k]).count(ph) != en.count(ph):
						stats["bad"] = int(stats["bad"]) + 1
						printerr("FAIL: D3 placeholder ", ph, " at ", path, "/", key)
			_audit_fields(value[k], path + "/" + key, stats)
	elif value is Array:
		for i in value.size():
			_audit_fields(value[i], path + "[%d]" % i, stats)


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var total := {"ar": 0, "en": 0, "bad": 0}
	for path in ["res://data/narrative_data.json", "res://data/quests.json", "res://data/jinn_world.json"]:
		var data = JSON.parse_string(FileAccess.get_file_as_string(path))
		check(data is Dictionary and not data.is_empty(), "D3 parses " + path)
		var stats := {"ar": 0, "en": 0, "bad": 0}
		_audit_fields(data, path, stats)
		print("D3 ", path, " ar=", stats["ar"], " en=", stats["en"], " bad=", stats["bad"])
		check(int(stats["bad"]) == 0 and int(stats["ar"]) == int(stats["en"]) and int(stats["ar"]) > 0,
			"D3 full EN coverage " + path)
		total["ar"] = int(total["ar"]) + int(stats["ar"])
		total["en"] = int(total["en"]) + int(stats["en"])
	print("D3 TOTAL ar=", total["ar"], " en=", total["en"])
	# Root copies byte-identical to canonical game copies.
	for name in ["narrative_data.json", "quests.json"]:
		var root_text := FileAccess.get_file_as_string("res://../" + name)
		check(root_text != "" and root_text == FileAccess.get_file_as_string("res://data/" + name),
			"D3 root copy identical " + name)

	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "D3 boot ready")
	main.start_new_game()
	main.progression.hero_name = "Hero"

	# Arabic default: boss line, item lore, tree, journal stay Arabic.
	main.settings["language"] = "ar"
	check(_has_arabic(main._boss_line("bridge", "intro_ar")), "D3 ar default boss line Arabic")
	check(_has_arabic(main._item_description("mat_cold_iron_ore")), "D3 ar default item lore Arabic")
	check(main._tree_text("title_ar") == "شجرة الرماد الخالد", "D3 ar default tree title Arabic")
	check(main._journal_text("title_ar") == "دفتر الذكريات", "D3 ar default journal title Arabic")
	check(_has_arabic(main.rasif_line()), "D3 ar default NPC line Arabic")

	# English toggle: same accessors return English, no Arabic script.
	main.settings["language"] = "en"
	var boss_en: String = main._boss_line("bridge", "intro_ar")
	check(boss_en.contains("Bridge Keeper") and not _has_arabic(boss_en), "D3 en boss line: " + boss_en)
	for key in main.BM_DEFS:
		for field in ["intro_ar", "defeat_ar", "phase_ar", "weakness_bark_ar"]:
			var line: String = main._boss_line(key, field)
			if line == "" or _has_arabic(line):
				check(false, "D3 en boss %s %s" % [key, field])
	check(true, "D3 en all boss lines checked")
	var item_en: String = main._item_description("mat_cold_iron_ore")
	check(item_en != "" and not _has_arabic(item_en), "D3 en item lore")
	check(not _has_arabic(main._item_source("mat_cold_iron_ore")), "D3 en item source")
	check(main._item_name("mat_cold_iron_ore") == "Cold Iron Ore", "D3 en item name")
	check(main._tree_text("title_ar") == "Tree of Eternal Ash", "D3 en tree title")
	check(main._journal_text("title_ar") == "Memory Journal", "D3 en journal title")
	var rasif_en: String = main.rasif_line()
	check(rasif_en.begins_with("Rasif:") and not _has_arabic(rasif_en), "D3 en NPC line: " + rasif_en)
	var bark_en: String = main._jinn_bark()
	check(bark_en != "" and not _has_arabic(bark_en), "D3 en NPC bark")
	var quest_en: String = main._qst_quest_text(main._qst_def("main_01_awakening"))
	check(quest_en.contains("A Smith Without Memory") and not _has_arabic(quest_en), "D3 en quest text")
	check(main._qst_ui("title_ar") == "Quest and Memory Journal", "D3 en quest journal UI")
	var lore_en: String = main._locf(main._lair_lore("bridge"), "lore_ar")
	check(lore_en != "" and not _has_arabic(lore_en), "D3 en boss lore")
	check(main._lair_boss_name("bridge") == "Bridge Keeper", "D3 en lair boss name")
	check(main._seals_text(111).contains("Ember Ring"), "D3 en seal currency: " + main._seals_text(111))
	# Endings + chronicle in English (hero name is Latin here).
	main.progression.defeated_bosses = ["boss_bridge_keeper"]
	var snap: Dictionary = main._n06_snapshot()
	for kind in ["fallen", "steadfast", "resealed"]:
		var pages: Array = main._n06_ending_pages(kind, snap)
		check(pages.size() >= 3, "D3 en ending pages " + kind)
		for page in pages:
			check(not _has_arabic(String(page)), "D3 en ending page no Arabic " + kind)
	for line in main._n05_story_lines():
		check(not _has_arabic(String(line)), "D3 en chronicle line: " + String(line).substr(0, 40))
	# Whisper + side-story English data present.
	check(String(main.N02_LINES_EN.get("whisper_first_shard", "")).begins_with("Al-Hammas:"), "D3 en whisper line")
	var st: Dictionary = main._n04_story("valley")
	check(main._locf(st, "intro_ar").contains("cold iron"), "D3 en side-story intro")
	check(main._locf(st, "a_label") != "" and not _has_arabic(main._locf(st, "a_label")), "D3 en side-story label")

	# Back to Arabic: source of truth unchanged.
	main.settings["language"] = "ar"
	check(_has_arabic(main._boss_line("bridge", "intro_ar")), "D3 ar restored boss line Arabic")
	check(main._seals_text(7).contains("فلس"), "D3 ar seal currency Arabic")

	print("AUDIT_ENGLISH_STORY failures=", failures)
	quit(1 if failures > 0 else 0)
