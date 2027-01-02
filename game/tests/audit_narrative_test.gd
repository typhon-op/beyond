extends SceneTree
## P1-2: one narrative source (boss/item/tree/fragments/journal).
## Run: godot --headless --path game -s res://tests/audit_narrative_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)


func _all_game_src() -> String:
	# P3-5: game code split across main.gd + scripts/systems/*.gd
	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var dir := DirAccess.open("res://scripts/systems")
	if dir != null:
		for f in dir.get_files():
			if f.ends_with(".gd"):
				src += "\n" + FileAccess.get_file_as_string("res://scripts/systems/" + f)
	return src

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var f := FileAccess.open("res://data/narrative_data.json", FileAccess.READ)
	check(f != null, "p1-2 narrative json opens")
	var data: Dictionary = JSON.parse_string(f.get_as_text()) if f else {}
	check(data is Dictionary and not data.is_empty(), "p1-2 narrative json parses")
	var boss_lines: Array = data.get("boss_lines", [])
	var items: Array = data.get("item_descriptions", [])
	var fragments: Array = data.get("memory_fragments", [])
	check(boss_lines.size() == 18, "p1-2 json has 18 boss lines (%d)" % boss_lines.size())
	check(items.size() >= 148, "p1-2 json has 112 items + 30 weapons + 6 shards (%d)" % items.size())
	check(fragments.size() == 10, "p1-2 json has 10 memory fragments (%d)" % fragments.size())
	var tree: Dictionary = data.get("tree_choice_ui", {})
	for key in ["title_ar", "prompt_ar", "irreversibility_ar", "accept_ar", "refuse_ar", "confirm_title_ar", "confirm_body_ar", "confirm_ar", "back_ar", "locked_ar"]:
		check(String(tree.get(key, "")).strip_edges() != "", "p1-2 tree ui has " + key)
	# Root copy is generated from the canonical game copy: byte-identical.
	var root_f := FileAccess.open("res://../narrative_data.json", FileAccess.READ)
	if root_f:
		check(root_f.get_as_text() == FileAccess.get_file_as_string("res://data/narrative_data.json"), "p1-2 root narrative copy identical to canonical")

	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p1-2 boot ready")
	main.start_new_game()

	for method in ["_boss_line", "_item_description", "_item_source", "_tree_text", "_narrative_trigger", "_open_journal", "_journal_entries"]:
		check(main.has_method(method), "p1-2 runtime has " + method)
	if failures > 0 and not main.has_method("_boss_line"):
		print("AUDIT_NARRATIVE failures=", failures)
		quit(1)
		return

	# Every named boss: JSON intro/defeat/phase/weakness returned at runtime.
	var boss_ok := 0
	for key in main.BM_DEFS:
		var intro: String = main._boss_line(key, "intro_ar")
		var defeat: String = main._boss_line(key, "defeat_ar")
		var phase: String = main._boss_line(key, "phase_ar")
		var bark: String = main._boss_line(key, "weakness_bark_ar")
		if intro.contains("«") and defeat.contains("«") and phase != "" and bark != "":
			boss_ok += 1
		else:
			printerr("FAIL: p1-2 boss lines ", key)
	check(main.BM_DEFS.size() == 18, "p1-2 BM_DEFS has 18 bosses")
	check(boss_ok == 18, "p1-2 all 18 bosses return json lines (%d/18)" % boss_ok)

	# Every item + weapon: description and source returned at runtime.
	var item_ok := 0
	var item_total := 0
	for id in main.ITEM_AR:
		item_total += 1
		if main._item_description(id).strip_edges() != "" and main._item_source(id).strip_edges() != "":
			item_ok += 1
	for id in main.WEAPONS:
		item_total += 1
		if main._item_description(id).strip_edges() != "" and main._item_source(id).strip_edges() != "":
			item_ok += 1
	check(item_total == 247, "p1-2 item universe is 247 (%d)" % item_total) # v2.5 +5 seal/incense, +4 archer bows
	check(item_ok == item_total, "p1-2 all items/weapons return lore (%d/%d)" % [item_ok, item_total])
	for shard in ["shard_bridge", "shard_darkness", "shard_marsh", "shard_desert", "shard_heights", "shard_covenant"]:
		check(main._item_description(shard).strip_edges() != "", "p1-2 shard lore " + shard)

	var lore: Array = data.get("boss_lore", [])
	check(lore.size() == 18, "v2.3 boss_lore 18 packets")
	for e in lore:
		for field in ["title_ar", "inscription_ar", "lore_ar", "weakness_reason_ar", "loot_reason_ar", "tablet_ar"]:
			check(String(e.get(field, "")).strip_edges() != "", "v2.3 boss_lore %s %s" % [e.get("boss_id", "?"), field])
	# Tree UI text comes from JSON at runtime.
	check(main._tree_text("title_ar") == String(tree.get("title_ar", "")), "p1-2 tree title from json")
	main.progression.defeated_bosses.append("boss_almalik_alsabi")
	check(main._rc_open_tree() == "tree_choice", "p1-2 tree opens after seventh king")
	check(main.service_title.text == String(tree.get("title_ar", "")), "p1-2 tree service title is json")
	check(main.service_body.text.contains(String(tree.get("prompt_ar", "§"))), "p1-2 tree prompt is json")
	var btn_texts: Array = []
	for b in main.service_buttons:
		if is_instance_valid(b):
			btn_texts.append((b as Button).text)
	check(btn_texts.has(String(tree.get("accept_ar", ""))), "p1-2 tree accept button is json")
	check(btn_texts.has(String(tree.get("refuse_ar", ""))), "p1-2 tree refuse button is json")
	main._vs_close_service()

	# Fragments: 3 early triggers before first boss, all 10 before Tree.
	main.narrative.memory_fragments.clear()
	main.narrative.lore_flags.clear()
	for trigger in ["first_ore", "first_craft", "first_fish"]:
		main._narrative_trigger(trigger)
	check(main.narrative.memory_fragments.size() >= 3, "p1-2 >=3 fragments before first boss (%d)" % main.narrative.memory_fragments.size())
	check(main.memory_card.visible, "p1-2 fragment card shows")
	for trigger in ["first_npc_talk", "first_shard", "region_forest", "region_marsh", "region_desert", "region_heights", "region_ruins", "region_throne", "region_waste"]:
		main._narrative_trigger(trigger)
	check(main.narrative.memory_fragments.size() == 10, "p1-2 10 fragments before tree (%d)" % main.narrative.memory_fragments.size())
	# Idempotent: re-triggering adds nothing.
	main._narrative_trigger("first_ore")
	check(main.narrative.memory_fragments.size() == 10, "p1-2 fragment triggers idempotent")

	# Journal opens from pause, lists remembered fragments in order.
	main.toggle_pause(true)
	var journal_btn: Button = main.setting_controls.get("btn_journal", null)
	check(journal_btn != null and journal_btn.visible, "p1-2 journal button visible in pause")
	if journal_btn:
		journal_btn.pressed.emit()
	check(main.journal_panel != null and main.journal_panel.visible, "p1-2 journal opens from pause")
	var entries: Array = main._journal_entries()
	check(entries.size() == 10, "p1-2 journal lists 10 entries (%d)" % entries.size())
	var ordered := true
	for i in range(entries.size() - 1):
		if int(entries[i].get("order", 0)) > int(entries[i + 1].get("order", 0)):
			ordered = false
	check(ordered, "p1-2 journal entries in order")
	var journal_text := ""
	for n in main.journal_list.get_children():
		if n is Label:
			journal_text += (n as Label).text + "\n"
	check(journal_text.contains(String(entries[0].get("title_ar", "§"))), "p1-2 journal shows first fragment title")
	check(journal_text.contains(String(entries[9].get("title_ar", "§"))), "p1-2 journal shows last fragment title")
	main._close_journal()
	check(not main.journal_panel.visible, "p1-2 journal closes")
	main.toggle_pause(false)

	# Item lore is visible in inventory (equipped weapon description shown).
	main.progression.inventory[main.progression.equipped_weapon] = 1
	main._vs_open_inventory()
	var inv_text := ""
	for n in main.polish_inv_nodes:
		if is_instance_valid(n) and n is Label:
			inv_text += (n as Label).text + "\n"
	check(inv_text.contains(main._item_description(main.progression.equipped_weapon).substr(0, 24)), "p1-2 inventory shows equipped weapon lore")
	main._vs_close_service()

	# NPC dialogue JSON is the runtime source for hub services too, and
	# {hero} is substituted before the line reaches the dialogue label.
	main.progression.defeated_bosses.clear()
	main.progression.seal_shards.clear()
	main.progression.hero_name = "سيف الدين"
	if not ("npc_rasif_first_visit" in main.narrative.seen_dialogue):
		main.narrative.seen_dialogue.append("npc_rasif_first_visit")
	var rasif_repeat: String = main.rasif_line()
	check(rasif_repeat.contains("سيف الدين") and not rasif_repeat.contains("{hero}"), "p1-2 rasif repeat substitutes hero name")
	var npc_text := {}
	for entry in data.get("npc_dialogue", []):
		if String(entry.get("stage", "")) == "first_visit":
			npc_text[String(entry.get("npc_id", ""))] = String(entry.get("text_ar", ""))
	main._vs_open_qatir()
	check(main.service_body.text.contains(String(npc_text.get("qatir", "§"))), "p1-2 qatir service line from json")
	main._vs_close_service()
	main._vs_open_barbour()
	check(main.service_body.text.contains(String(npc_text.get("barbour", "§"))), "p1-2 barbour service line from json")
	main._vs_close_service()
	main._vs_open_shop()
	check(main.service_body.text.contains(String(npc_text.get("shuaa", "§"))), "p1-2 shuaa service line from json")
	main._vs_close_service()

	# Phase lines are spoken on phase change, not only stored: warden
	# runtime check (kings/tower covered by source wiring below).
	main.fx_dlg_current = ""
	main.fx_dlg_queue.clear()
	if main.dialogue_box:
		main.dialogue_box.visible = false
	var warden: Dictionary = main.fr_wardens.get("nebula", {})
	check(not warden.is_empty(), "p1-2 warden state exists for phase check")
	if not warden.is_empty():
		warden["alive"] = true
		warden["shield"] = 0
		warden["stagger"] = 0.0
		warden["phase"] = 1
		warden["hp"] = int(float(warden["max_hp"]) * 0.65)
		main._fr_damage_warden("nebula", 200.0, true)
		check(int(warden["phase"]) == 2, "p1-2 warden phase advances")
		check(main.dialogue_label.text.contains("ستسقط النجوم"), "p1-2 warden phase line spoken from json")

	# Hardcoded copies deleted: old boss/tree/fragment literals gone from main.gd.
	var src := _all_game_src()
	check(not src.contains("_vs_say(\"حارس الجسر: «قف"), "p1-2 bridge intro not hardcoded")
	check(not src.contains("_vs_say(\"نسّاج الظلّ: «أرى كل ما يختبئ"), "p1-2 nassaj intro not hardcoded")
	check(not src.contains("كُل من الثمرة، واجلس على العرش إلى الأبد. لن تعود إلى بيتك"), "p1-2 tree prompt not hardcoded")
	check(not src.contains("صوت مطرقة على حديد بارد. يداك تعرفان هذا الصوت"), "p1-2 fragment text not hardcoded")
	# Phase wiring: bridge + tower (named) and ra/rb/rc/warden (keyed).
	check(src.count("\"phase_ar\"") >= 7, "p1-2 phase lines wired for all boss groups (%d)" % src.count("\"phase_ar\""))

	print("AUDIT_NARRATIVE failures=", failures)
	quit(1 if failures > 0 else 0)
