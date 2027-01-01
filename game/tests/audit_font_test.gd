extends SceneTree
## P0-1: theme font must cover every character in visible string tables/templates.
## Run: godot --headless --path game -s res://tests/audit_font_test.gd

var failures := 0

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures += 1
		printerr("FAIL: ", name)

func _collect_strings(value, out: Array) -> void:
	if value is String:
		out.append(value)
	elif value is Dictionary:
		for k in value.keys():
			_collect_strings(k, out)
			_collect_strings(value[k], out)
	elif value is Array:
		for v in value:
			_collect_strings(v, out)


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
	check(not ProjectSettings.has_setting("gui/theme/default_font"), "font key is not gui/theme/default_font")
	var font_path := String(ProjectSettings.get_setting("gui/theme/custom_font", ""))
	check(font_path != "", "gui/theme/custom_font is set")
	var font: Font = load(font_path) if font_path != "" else null
	check(font != null, "theme custom font loads: " + font_path)
	if font == null:
		quit(1)
		return
	check(font is FontVariation, "theme font is FontVariation with fallback chain")
	if font is FontVariation:
		var fv := font as FontVariation
		check(fv.base_font != null, "FontVariation base_font (Noto Sans Arabic) set")
		check(fv.fallbacks.size() >= 1, "FontVariation has Latin fallback")

	var strings: Array = []
	# All constants from main script (ITEM_AR, MONSTER_TYPES name_ar, service titles, templates).
	var main_script: GDScript = load("res://scripts/systems/state_data.gd")
	_collect_strings(main_script.get_script_constant_map(), strings)
	# Every string literal in main.gd + systems/*.gd that contains Arabic or a symbol (visible UI templates).
	var src := _all_game_src()
	var re := RegEx.new()
	re.compile("\"((?:\\\\.|[^\"\\\\])*)\"")
	for m in re.search_all(src):
		var lit := m.get_string(1)
		var visible := false
		for i in lit.length():
			var c := lit.unicode_at(i)
			if c >= 0x600 and c <= 0x6FF:
				visible = true
				break
		if visible:
			strings.append(lit.c_unescape())
	# Narrative/quests/jinn JSON visible text (Arabic + D3 English twins).
	for json_path in ["res://data/narrative_data.json", "res://data/quests.json", "res://data/jinn_world.json"]:
		_collect_strings(JSON.parse_string(FileAccess.get_file_as_string(json_path)), strings)
	# Digits/Latin/punctuation used in HUD formats.
	strings.append("0123456789٠١٢٣٤٥٦٧٨٩%٪+/:()[]-–—.·×«»… TYPHON BEYOND THE VEIL")

	var missing := {}
	var checked_chars := 0
	for s in strings:
		for i in String(s).length():
			var c := String(s).unicode_at(i)
			if c <= 32:
				continue
			checked_chars += 1
			if not font.has_char(c):
				missing[c] = int(missing.get(c, 0)) + 1
	var missing_desc: Array = []
	for c in missing.keys():
		missing_desc.append("U+%04X %s x%d" % [c, char(c), missing[c]])
	check(missing.is_empty(), "has_char covers all %d visible chars (%d strings); missing: %s" % [checked_chars, strings.size(), ", ".join(missing_desc)])
	print("AUDIT_FONT strings=", strings.size(), " chars=", checked_chars, " missing=", missing.size(), " failures=", failures)
	quit(1 if failures > 0 else 0)
