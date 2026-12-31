extends SceneTree
## P2-5: tool tiers gate/speed, unlock every 5 levels, 3 perk choices.
## Run: godot --headless --path game -s res://tests/audit_p2_5_test.gd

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
	var p = ProgressionData.new()
	# Tool families: pickaxe/axe/rod/hammer/pot, tiers 1..3, speed rises.
	for family in ["pickaxe", "axe", "rod", "hammer", "pot"]:
		check(p.TOOL_DEFS.has(family), "p2-5 tool family %s" % family)
		var tiers: Array = p.TOOL_DEFS.get(family, [])
		check(tiers.size() == 3, "p2-5 %s has 3 tiers" % family)
		var last_speed := 0.0
		for i in range(tiers.size()):
			var d: Dictionary = tiers[i]
			check(int(d.get("tier", 0)) == i + 1, "p2-5 %s tier %d numbered" % [family, i + 1])
			check(String(d.get("name_ar", "")) != "", "p2-5 %s tier %d Arabic name" % [family, i + 1])
			check(p.inventory.has(String(d.get("item", ""))), "p2-5 %s tier %d item in inventory defaults" % [family, i + 1])
			check(float(d.get("speed", 0.0)) > last_speed, "p2-5 %s tier %d faster" % [family, i + 1])
			last_speed = float(d.get("speed", 0.0))
	# Tier-1 tool cannot gather tier-3 node; tier-3 can. Speed scales.
	check(p.best_tool_tier("pickaxe") == 1, "p2-5 starter pickaxe tier 1")
	check(not p.can_gather("mining", 3), "p2-5 tier-1 pickaxe cannot gather tier-3 node")
	check(p.can_gather("mining", 1), "p2-5 tier-1 pickaxe gathers tier-1 node")
	var speed1: float = p.tool_speed_mult("pickaxe")
	p.add_item("tool_void_pickaxe", 1)
	check(p.best_tool_tier("pickaxe") == 3, "p2-5 void pickaxe tier 3")
	check(p.can_gather("mining", 3), "p2-5 tier-3 pickaxe gathers tier-3 node")
	check(p.tool_speed_mult("pickaxe") > speed1, "p2-5 better tool gathers faster")
	check(p.tool_family_for_skill("woodcutting") == "axe", "p2-5 woodcutting uses axe")
	check(p.tool_family_for_skill("fishing") == "rod", "p2-5 fishing uses rod")
	check(p.tool_family_for_skill("smithing") == "hammer", "p2-5 smithing uses hammer")
	check(p.tool_family_for_skill("cooking") == "pot", "p2-5 cooking uses pot")
	# Save round-trip keeps new tools.
	var p2 = ProgressionData.new()
	p2.from_dict(p.to_dict())
	check(p2.count("tool_void_pickaxe") == 1, "p2-5 new tool survives save round-trip")

	# Unlock cadence: every skill, every 5 levels 5..60, visible Arabic entry.
	for skill in p.SKILL_UNLOCKS:
		for lvl in range(5, 61, 5):
			var u: Dictionary = p.skill_unlock(skill, lvl)
			check(not u.is_empty(), "p2-5 unlock %s lvl %d exists" % [skill, lvl])
			check(String(u.get("title_ar", "")) != "" and String(u.get("desc_ar", "")) != "",
				"p2-5 unlock %s lvl %d has Arabic title+desc" % [skill, lvl])
			check(String(u.get("kind", "")) in ["recipe", "node", "tool", "perk"],
				"p2-5 unlock %s lvl %d kind valid" % [skill, lvl])
	check(p.SKILL_UNLOCKS.size() == 9, "p2-5 unlock table covers 9 skills")
	var fresh = ProgressionData.new()
	var nxt: Dictionary = fresh.next_skill_unlock("mining")
	check(int(nxt.get("level", 0)) == 5, "p2-5 next unlock at level 5 for fresh skill")

	# Main scene integration: node tiers, gate in strike_node, perk UI 3 choices.
	var scene: PackedScene = load("res://main.tscn")
	check(scene != null, "p2-5 main scene loads")
	var main = scene.instantiate()
	root.add_child(main)
	for _i in range(900):
		if main.vrisk_boot_ready:
			break
		await process_frame
	check(main.vrisk_boot_ready, "p2-5 boot ready")
	main.start_new_game()
	for type_id in main.NODE_TYPES:
		var t: int = int(main.NODE_TYPES[type_id].get("tier", 0))
		check(t >= 1 and t <= 3, "p2-5 node %s tier 1..3" % type_id)
	# Tier-3 node refuses tier-1 tool without consuming strikes.
	var node3 := {}
	for n in main.nodes:
		if int(main.NODE_TYPES[n["type"]].get("tier", 1)) == 3:
			node3 = n
			break
	check(not node3.is_empty(), "p2-5 world has tier-3 node")
	if not node3.is_empty():
		var before: int = int(node3["strikes_left"])
		var res: String = main.strike_node(node3)
		check(res == "tool_tier", "p2-5 strike tier-3 node with tier-1 tool blocked (got %s)" % res)
		check(int(node3["strikes_left"]) == before, "p2-5 blocked strike consumes no strike")
		# Grant tier-3 tool for its skill family: strike now lands.
		var fam: String = main.progression.tool_family_for_skill(String(main.NODE_TYPES[node3["type"]]["skill"]))
		main.progression.add_item(String(main.progression.TOOL_DEFS[fam][2]["item"]), 1)
		res = main.strike_node(node3)
		check(res in ["strike", "depleted"], "p2-5 tier-3 tool strikes tier-3 node (got %s)" % res)
	# Perks: 3 choices with descriptions for every skill (magic per level too).
	for skill in main.PERK_CHOICES:
		check(main.PERK_CHOICES[skill].size() == 3, "p2-5 perk %s has 3 choices" % skill)
		for c in main.PERK_CHOICES[skill]:
			check(String(c).contains(":"), "p2-5 perk %s choice has description" % skill)
	for lvl in main.ST_PERK_CHOICES:
		check(main.ST_PERK_CHOICES[lvl].size() == 3, "p2-5 magic perk lvl %d has 3 choices" % lvl)
	# Perk chooser UI shows 3 options + close, choosing c stores "c".
	main.progression.skill_xp["mining"] = ProgressionData.xp_total_for_level(5)
	main._vs_choose_perk("mining")
	check(main.service_buttons.size() == 4, "p2-5 perk chooser 3 choices + close (%d)" % main.service_buttons.size())
	if main.service_buttons.size() >= 3:
		(main.service_buttons[2] as Button).pressed.emit()
		await process_frame
		check(String(main.progression.perks.get("mining:5", "")) == "c", "p2-5 third perk choice stored as c")
	# Skills screen shows next unlock (visible cadence).
	main._vs_close_service()
	main._vs_open_skills()
	check(main.service_body.text.contains("فتح"), "p2-5 skills screen shows next unlock")
	main._vs_close_service()

	print("AUDIT_P2_5 failures=", failures)
	quit(1 if failures > 0 else 0)
