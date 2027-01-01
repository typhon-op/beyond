class_name NarrativeData
extends RefCounted
## Story state ONLY. May react to ProgressionData for dialogue choice;
## progression/combat/crafting/region access must NEVER read this.

var seen_dialogue: Array = []
var lore_flags: Dictionary = {}
var memory_fragments: Array = []
var npc_counters: Dictionary = {}
# P2-6 quest state (additive; old saves default empty):
# {active:{qid:{progress:[..],baseline:[..]}}, completed:[qid], tracked:qid}
var quest_state: Dictionary = {}
# N01 player memory (additive; old saves default empty). Story only:
# progression must never read this. whisper_heard is storage only for now
# (no whisper lines yet).
var memory: Dictionary = {
	"deaths": 0, "deaths_by_boss": {}, "boss_kill_class": {},
	"helped": [], "whisper_heard": [],
}

func mark_seen(dialogue_id: String) -> void:
	if dialogue_id not in seen_dialogue:
		seen_dialogue.append(dialogue_id)

# --- N01 memory recorders (called from existing death/kill/help points) ---
func record_death(boss_id: String = "") -> void:
	_ensure_memory()
	memory["deaths"] = int(memory["deaths"]) + 1
	if boss_id != "":
		var by_boss: Dictionary = memory["deaths_by_boss"]
		by_boss[boss_id] = int(by_boss.get(boss_id, 0)) + 1

func record_boss_kill(boss_id: String, cls: String) -> void:
	# First kill only: the class that first felled this boss is the memory;
	# echo re-kills do not rewrite it.
	_ensure_memory()
	if boss_id != "" and cls != "" and not (memory["boss_kill_class"] as Dictionary).has(boss_id):
		memory["boss_kill_class"][boss_id] = cls

func record_helped(who_id: String) -> void:
	_ensure_memory()
	if who_id != "" and who_id not in memory["helped"]:
		memory["helped"].append(who_id)

func _ensure_memory() -> void:
	memory = _sanitize_memory(memory)

static func _sanitize_memory(raw: Variant) -> Dictionary:
	var out := {"deaths": 0, "deaths_by_boss": {}, "boss_kill_class": {},
		"helped": [], "whisper_heard": []}
	if not (raw is Dictionary):
		return out
	out["deaths"] = maxi(0, int(raw.get("deaths", 0))) if raw.get("deaths") is float or raw.get("deaths") is int else 0
	if raw.get("deaths_by_boss") is Dictionary:
		for k in raw["deaths_by_boss"]:
			var v: Variant = raw["deaths_by_boss"][k]
			if String(k) != "" and (v is int or v is float) and int(v) > 0:
				out["deaths_by_boss"][String(k)] = int(v)
	if raw.get("boss_kill_class") is Dictionary:
		for k in raw["boss_kill_class"]:
			var v: Variant = raw["boss_kill_class"][k]
			if String(k) != "" and v is String and String(v) != "":
				out["boss_kill_class"][String(k)] = String(v)
	for field in ["helped", "whisper_heard"]:
		if raw.get(field) is Array:
			for v in raw[field]:
				if v is String and String(v) != "" and String(v) not in out[field]:
					out[field].append(String(v))
	return out

func to_dict() -> Dictionary:
	_ensure_memory()
	return {
		"seen_dialogue": seen_dialogue, "lore_flags": lore_flags,
		"memory_fragments": memory_fragments, "npc_counters": npc_counters,
		"quest_state": quest_state, "memory": memory.duplicate(true),
	}

func from_dict(d: Dictionary) -> void:
	seen_dialogue = d.get("seen_dialogue", []) if d.get("seen_dialogue") is Array else []
	lore_flags = d.get("lore_flags", {}) if d.get("lore_flags") is Dictionary else {}
	memory_fragments = d.get("memory_fragments", []) if d.get("memory_fragments") is Array else []
	npc_counters = d.get("npc_counters", {}) if d.get("npc_counters") is Dictionary else {}
	quest_state = d.get("quest_state", {}) if d.get("quest_state") is Dictionary else {}
	memory = _sanitize_memory(d.get("memory", {}))
