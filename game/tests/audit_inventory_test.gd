extends SceneTree
## P1-1: real inventory (detail/filters/sort/compare/gear slots/defence).
## Run: godot --headless --path game -s res://tests/audit_inventory_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	# --- Gear slots / defence (pure progression, no scene needed) ---
	var p := ProgressionData.new()
	check(p.defence() == 5, "p1-1 starter defence is base 5")
	p.add_item("armor_bridge_ash", 1)
	p.add_item("armor_void", 1)
	check(p.equipped_armor == "armor_bridge_ash", "p1-1 first armor auto-equips into empty slot")
	check(p.defence() == 11, "p1-1 defence counts equipped armor only, not collection (%d)" % p.defence())
	check(p.equip_gear("armor_void"), "p1-1 equip armor B")
	check(p.defence() == 35, "p1-1 equipping B replaces A defence (%d)" % p.defence())
	check(p.equip_gear("armor_bridge_ash") and p.defence() == 11, "p1-1 re-equip A restores A defence")
	p.upgrades["armor_void"] = 3
	p.equip_gear("armor_void")
	check(p.defence() == 38, "p1-1 upgrade tier adds to equipped piece only (%d)" % p.defence())
	p.add_item("helm_veil", 1)
	p.add_item("crown_void", 1)
	check(p.equipped_helm == "helm_veil" and p.defence() == 42, "p1-1 helm slot independent (%d)" % p.defence())
	p.equip_gear("crown_void")
	check(p.defence() == 53, "p1-1 crown replaces helm in slot + throne 2pc set bonus (%d)" % p.defence())
	p.add_item("armor_marsh_boots", 1)
	p.add_item("boots_spikes", 1)
	check(p.equipped_boots == "armor_marsh_boots", "p1-1 boots slot auto-equips first pair")
	p.equip_gear("boots_spikes")
	check(p.equipped_boots == "boots_spikes" and p.is_equipped("boots_spikes") and not p.is_equipped("armor_marsh_boots"), "p1-1 boots are a choice, not both")
	p.add_item("armor_balcony", 1)
	check(p.gear_defence("armor_balcony") > 0, "p1-1 warden balcony armor is not a dead reward")
	check(not p.equip_gear("mat_cold_iron_ore"), "p1-1 materials cannot equip")
	check(not p.equip_gear("armor_archive"), "p1-1 unowned gear cannot equip")
	p.unequip_gear("armor")
	check(p.equipped_armor == "" and p.defence() == 5 + 12 + 3, "p1-1 unequip armor drops its defence (%d)" % p.defence())

	# --- Save migration: old save (no equipped_* keys) auto-equips best ---
	var old := ProgressionData.new()
	old.from_dict({"inventory": {"wpn_cold_hammer": 1, "armor_bridge_ash": 1, "armor_void": 1,
		"helm_veil": 1, "crown_void": 1, "armor_marsh_boots": 1, "boots_spikes": 1,
		"lantern_brass": 1, "bundle_mage": 2}})
	check(old.equipped_armor == "armor_void", "p1-1 old save auto-equips best armor")
	check(old.equipped_helm == "crown_void", "p1-1 old save auto-equips best helm")
	check(old.equipped_boots != "", "p1-1 old save auto-equips boots")
	check(old.count("bundle_mage") == 2, "p1-1 bundle_mage persists (inventory default exists)")
	var round_trip := ProgressionData.new()
	round_trip.from_dict(old.to_dict())
	check(round_trip.equipped_armor == "armor_void" and round_trip.defence() == old.defence(), "p1-1 gear slots round-trip save/load")
	var explicit := ProgressionData.new()
	explicit.from_dict({"inventory": {"wpn_cold_hammer": 1, "armor_void": 1},
		"equipped_armor": "", "equipped_helm": "", "equipped_boots": "", "equipped_trinket": ""})
	check(explicit.equipped_armor == "" and explicit.defence() == 5, "p1-1 explicit unequipped slot stays unequipped")
	var corrupt := ProgressionData.new()
	corrupt.from_dict({"inventory": {"wpn_cold_hammer": 1, "armor_void": 1},
		"equipped_armor": "helm_veil", "equipped_helm": "bogus", "equipped_boots": "armor_void", "equipped_trinket": "mat_salt"})
	check(corrupt.equipped_armor == "" and corrupt.equipped_helm == "" and corrupt.equipped_boots == "" and corrupt.equipped_trinket == "", "p1-1 corrupt gear slots sanitized")

	# --- Scene: registry, detail, filters, sort, compare, actions ---
	var scene: PackedScene = load("res://main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p1-1 boot ready")
	main.start_new_game()
	await process_frame

	var all_ids: Array = main._inv_all_ids()
	check(all_ids.size() >= 150, "p1-1 registry covers items+weapons+tools (%d)" % all_ids.size())
	var detail_ok := 0
	for id in all_ids:
		var name_ar: String = main._inv_name(id)
		var desc: String = main._inv_description(id)
		var source: String = main._inv_source(id)
		var icon: String = main._polish_item_icon(id)
		if name_ar.strip_edges() != "" and name_ar != id and desc.strip_edges() != "" and source.strip_edges() != "" and FileAccess.file_exists(icon):
			detail_ok += 1
		else:
			printerr("FAIL: p1-1 registry gap ", id, " name=", name_ar, " icon=", icon)
	check(detail_ok == all_ids.size(), "p1-1 every id has Arabic name/lore/source/icon (%d/%d)" % [detail_ok, all_ids.size()])
	for tool_id in ["tool_simple_pickaxe", "tool_simple_axe", "tool_fishing_rod", "tool_copper_rod", "tool_iron_pickaxe", "tool_iron_axe", "map_valley", "key_rusty"]:
		check(tool_id in all_ids, "p1-1 previously invisible id in registry: " + tool_id)

	# Give a >42-entry bag: old grid silently truncated at 42.
	for id in all_ids:
		main.progression.inventory[id] = maxi(1, main.progression.count(id))
	main.progression.seal_shards = ["shard_bridge"]
	main._vs_open_inventory()
	await process_frame
	check(main.service_open, "p1-1 inventory opens")
	var entries: Array = main._inv_entries("all", "power")
	check(entries.size() > 42, "p1-1 bag shows >42 entries, no truncation (%d)" % entries.size())
	check(main.inv_grid_buttons.size() == entries.size(), "p1-1 every entry is a tappable cell (%d)" % main.inv_grid_buttons.size())
	var filter_total := 0
	for f in ["weapons", "gear", "consumables", "materials", "special"]:
		var fe: Array = main._inv_entries(f, "power")
		filter_total += fe.size()
		check(fe.size() > 0, "p1-1 filter non-empty: " + f)
		for e in fe:
			if main._inv_category(String(e[0])) != f:
				check(false, "p1-1 filter purity %s contains %s" % [f, e[0]])
				break
	check(filter_total == entries.size(), "p1-1 filters partition the bag (%d == %d)" % [filter_total, entries.size()])

	# Sort: power descending within weapons; name sort stable; count sort.
	var wpn_entries: Array = main._inv_entries("weapons", "power")
	var sorted := true
	for i in range(1, wpn_entries.size()):
		if main._inv_power(String(wpn_entries[i][0])) > main._inv_power(String(wpn_entries[i - 1][0])):
			# equipped weapon is pinned first regardless of power
			if i > 1 or String(wpn_entries[0][0]) != main.progression.equipped_weapon:
				sorted = false
	check(sorted, "p1-1 power sort descending (equipped pinned)")
	main.progression.inventory["mat_salt"] = 99
	var by_count: Array = main._inv_entries("materials", "count")
	check(String(by_count[0][0]) == "mat_salt", "p1-1 count sort puts biggest stack first")

	# Detail pane: select walks every id, text carries name/stats/lore/source/compare.
	var select_ok := 0
	for id in all_ids:
		main._inv_select(id)
		var text: String = main.inv_detail_label.text
		if text.contains(main._inv_name(id)) and text.contains(main._inv_description(id).left(12)) and text.contains(main._inv_source(id).left(8)):
			select_ok += 1
	check(select_ok == all_ids.size(), "p1-1 detail pane opens for every id (%d/%d)" % [select_ok, all_ids.size()])

	# Compare: stronger weapon reads as better, weaker as worse (words, not color only).
	main.progression.equipped_weapon = "wpn_cold_hammer"
	check(main._inv_compare_text("wpn_void_blade").contains("أقوى"), "p1-1 compare stronger weapon")
	main.progression.equipped_weapon = "wpn_void_blade"
	check(main._inv_compare_text("wpn_cold_hammer").contains("أضعف"), "p1-1 compare weaker weapon")
	main.progression.equipped_weapon = "wpn_cold_hammer"
	main.progression.equip_gear("armor_bridge_ash")
	check(main._inv_compare_text("armor_void").contains("أقوى"), "p1-1 compare stronger armor")

	# Actions: equip weapon/gear/tome, use consumable.
	check(main._inv_action("wpn_cold_sword") and main.progression.equipped_weapon == "wpn_cold_sword", "p1-1 action equips weapon")
	check(main._inv_action("armor_void") and main.progression.equipped_armor == "armor_void", "p1-1 action equips armor")
	check(main._inv_action("tome_frost") and main.progression.equipped_tome == "tome_frost", "p1-1 action loads tome")
	main.progression.hero_hp = 10
	var potions_before: int = main.progression.count("item_potion")
	check(main._inv_action("item_potion") and main.progression.count("item_potion") == potions_before - 1 and main.progression.hero_hp > 10, "p1-1 action uses potion")
	check(not main._inv_action("mat_cold_iron_ore"), "p1-1 material has no use action")

	# Gear-slot column reflects equipped set.
	main._inv_refresh()
	await process_frame
	check(main.inv_slot_labels.size() >= 6, "p1-1 gear slot column present (%d)" % main.inv_slot_labels.size())
	var slot_text := ""
	for l in main.inv_slot_labels:
		slot_text += (l as Label).text + " "
	check(slot_text.contains("درع الفراغ"), "p1-1 slot column shows equipped armor")

	main._vs_close_service()
	await process_frame
	check(main.polish_inv_nodes.is_empty() and main.inv_grid_buttons.is_empty(), "p1-1 inventory nodes cleared on close")

	print("AUDIT_INVENTORY failures=", failures)
	quit(1 if failures > 0 else 0)
