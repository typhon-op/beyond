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

func mark_seen(dialogue_id: String) -> void:
	if dialogue_id not in seen_dialogue:
		seen_dialogue.append(dialogue_id)

func to_dict() -> Dictionary:
	return {
		"seen_dialogue": seen_dialogue, "lore_flags": lore_flags,
		"memory_fragments": memory_fragments, "npc_counters": npc_counters,
		"quest_state": quest_state,
	}

func from_dict(d: Dictionary) -> void:
	seen_dialogue = d.get("seen_dialogue", []) if d.get("seen_dialogue") is Array else []
	lore_flags = d.get("lore_flags", {}) if d.get("lore_flags") is Dictionary else {}
	memory_fragments = d.get("memory_fragments", []) if d.get("memory_fragments") is Array else []
	npc_counters = d.get("npc_counters", {}) if d.get("npc_counters") is Dictionary else {}
	quest_state = d.get("quest_state", {}) if d.get("quest_state") is Dictionary else {}
