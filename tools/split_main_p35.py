#!/usr/bin/env python3
"""P3-5: split game/scripts/main.gd into system files via an inheritance chain.

Why a chain: 738 functions share 542 member vars; GDScript has no partial
classes and a base script cannot call derived-only functions (parse error).
So functions are layered by dependency: each system file extends the previous
one, callees always in the same or an earlier file. Behaviour is unchanged;
this is a file-organisation step, not composition. True composition (systems
as nodes with signals) remains future work.

Usage: python3 tools/split_main_p35.py [--apply]
Without --apply it only prints the layer assignment summary.
"""
import re
import sys
from collections import Counter

ROOT = "game/scripts"
SRC = f"{ROOT}/main.gd"

# Layer order = inheritance order. (filename, title)
LAYERS = [
    ("state_data.gd", "all const/var declarations (shared state)"),
    ("core_util.gd", "audio, textures, labels, style, narrative/item lookup"),
    ("world_regions.gd", "regions, chunks, tiles, world building"),
    ("mobs_bosses.gd", "monster/boss spawn, sync, mechanisms, signatures"),
    ("combat_player.gd", "hero combat, staff/tomes, fight animation, combo"),
    ("hud_dialogue.gd", "HUD refresh, dialogue/say, gain popups, region banner"),
    ("economy_inventory.gd", "inventory, board, tools, events, save core"),
    ("towns_dungeons_tower.gd", "towns, dungeons, tower, pets/mounts, enchant"),
    ("services_ui.gd", "NPC services, menus, map, name entry, intro, TYPHON logo"),
    ("quests_replay.gd", "quest engine, collection/boss logs, replay goals"),
    ("save_title_flow.gd", "load/start/continue/pause/back flow"),
]
MAIN_LAYER = len(LAYERS)  # main.gd itself: lifecycle only

PREFIX_LAYER = {
    # 1 core util
    "_style": 1, "_panel": 1, "_make": 1, "_hud": 1, "_depth": 1,
    "_circle": 1, "_checkbox": 1, "_touch": 1, "_ctl": 1, "_set": 1,
    "_ensure": 1, "_setup": 1, "_duck": 1, "_release": 1, "_proj": 1,
    "_canonical": 1, "_load": 1, "_narrative": 1, "_npc": 1, "_item": 1,
    "_weapon": 1, "_tome": 1, "_fps": 1, "_p07": 1, "_apply": 1,
    # 2 world / regions
    "_mx": 2, "_ra": 2, "_rb": 2, "_rc": 2, "_fr": 2, "_td": 2,
    "_fxc": 2, "_vf2": 2, "_vf3": 2, "_vfq": 2, "_vr": 2, "_lt": 2,
    "_hubfix": 2, "_build": 2, "_resolve": 2, "_obstacles": 2,
    # 3 mobs / bosses
    "_add": 3, "_sync": 3, "_monster": 3, "_strike": 3, "_kill": 3,
    "_boss": 3, "_bm": 3, "_p23": 3, "_p17": 3, "_nearest": 3,
    # 4 combat / player
    "_cf": 4, "_fa": 4, "_idea": 4, "_st": 4, "_p05": 4, "_gain": 4,
    # 5 hud / dialogue
    "_fx": 5, "_show": 5, "_hide": 5, "_update": 5,
    # 6 economy / inventory
    "_inv": 6, "_polish": 6, "_p24": 6, "_p25": 6, "_p13": 6,
    "_vrisk": 6, "_read": 6,
    # 7 towns / dungeons / tower
    "_p21": 7, "_p22": 7, "_p2": 7,
    # 8 services / ui
    "_vs": 8, "_map": 8, "_ui": 8, "_mo": 8, "_p14": 8, "_sc2": 8,
    "_shot": 8, "_pol2": 8, "_journal": 8, "_open": 8, "_close": 8,
    "_collect": 8, "_sf": 8, "_qp": 8, "_name": 8, "_intro": 8,
    "_tf": 8, "_minimap": 8,
    # 9 quests / replay
    "_qst": 9, "_p27": 9, "_fragment": 9, "_maybe": 9, "_tree": 9,
    # 10 save / title flow
    "_reset": 10, "_handle": 10, "_save": 10, "_clear": 10,
}

FUNC_LAYER = {
    "_ready": MAIN_LAYER, "_process": MAIN_LAYER,
    "_physics_process": MAIN_LAYER, "_unhandled_input": MAIN_LAYER,
    "_notification": MAIN_LAYER,
    "play_sfx": 1, "_stream": 1, "rasif_line": 1, "_rect": 1,
    "_tex": 1, "_label": 1, "_popup": 1, "_floater": 1,
    "_polish_tex_evict": 1, "_polish_tex_budget": 1,
    "_sprite": 2, "_obstacles": 2,
    "weapon": 4, "hero_damage": 4, "hit_chance": 4, "mitigate": 4,
    "try_attack": 4, "try_dodge": 4, "try_heavy": 4,
    "damage_hero": 4, "_die": 4, "swap_weapon": 4, "use_potion": 4,
    "_p2_socket_dmg": 4, "_p2_socket_def": 4,
    "_update_hud": 5, "_update_prompt": 5, "_update_minimap": 5,
    "_update_monster": 3, "_vs_say": 5, "_boss_say": 5,
    "_gain_xp": 6, "_gain_meter": 5, "_gain_ore": 6,
    "save_game": 6, "autosave": 6,
    "nearest_node": 6, "strike_node": 6, "craft_sword": 6,
    "craft_at_anvil": 6, "interact": 8,
    "_qst_event": 6, "_qst_def": 6, "_qst_ensure_state": 6,
    "_qst_load": 6, "_qst_maybe_complete": 6, "_qst_state": 6,
    "_qst_all": 6,
    "load_game": 10, "start_new_game": 10, "continue_game": 10,
    "toggle_pause": 10,
    # hub callees: leaf-ish primitives many systems call; keep them low
    "_ui_ground_add": 2, "_vs_prop": 2,
    "_apply_damage": 4, "_apply_buildup": 4,
    "_vs_open_service": 5, "_vs_close_service": 5,
    "_polish_clear_inventory": 5,
    "_qst_ui": 6, "_qst_tracked_id": 6, "_qst_tracker_text": 6,
    "_p27_boss_killed": 6, "_p27_fight_end": 6,
    "_p27_daily_refresh": 6, "_p27_daily_progress": 6,
    "_narrative_trigger": 6, "_fragment_entries": 6,
    "_journal_text": 6, "_journal_entries": 6,
    "_p24_on_boss_defeated": 6,
    "_qst_maybe_complete": 6, "_p27_note": 6, "_p27_today": 6,
    "_p2_on_kill": 6, "_st_monster_tome_drop": 6,
    "_td_convert_gains": 6, "_vs_boss_reset": 3,
    "_p22_cleanup": 4, "_p22_free_interior": 4, "_p2_on_death": 4,
    "_qst_current_objective": 6, "_p27_tower_reward_scale": 6,
    "_qst_progress": 6, "_qst_open_journal": 8,
    "_p27_tower_cleared": 7,
}


def pref(name):
    m = re.match(r"(_[a-z]+[0-9]*)_", name)
    return m.group(1) if m else "(core)"


def parse(text):
    lines = text.split("\n")
    # top-level blocks: a block starts at a non-indented, non-comment line;
    # preceding comment/blank lines attach to the following block.
    starts = []
    for i, l in enumerate(lines):
        if (l and l[0] not in " \t" and not l.startswith("#")
                and not l.startswith(("}", "]", ")"))):
            starts.append(i)
    blocks = []  # (kind, name, text)
    prev_end = 0
    for idx, a in enumerate(starts):
        b = starts[idx + 1] if idx + 1 < len(starts) else len(lines)
        # trailing comment/blank lines belong to next block: walk back
        end = b
        if idx + 1 < len(starts):
            while end > a + 1 and (lines[end - 1].strip() == ""
                                   or lines[end - 1].startswith("#")):
                end -= 1
        head = lines[a]
        if head.startswith("func "):
            kind, name = "func", head.split("(")[0][5:].strip()
        elif head.startswith(("var ", "const ", "@")):
            kind, name = "decl", head
        elif head.startswith("extends"):
            kind, name = "extends", head
        else:
            kind, name = "other", head
        blocks.append([kind, name, lines[prev_end:end]])
        prev_end = end
    if prev_end < len(lines):
        blocks.append(["tail", "", lines[prev_end:]])
    return blocks


def main():
    text = open(SRC).read()
    blocks = parse(text)
    funcs = {b[1]: b for b in blocks if b[0] == "func"}
    assert len(funcs) == sum(1 for b in blocks if b[0] == "func"), "dup funcs"
    sizes = {n: len(b[2]) for n, b in funcs.items()}

    edges = {n: set() for n in funcs}
    for n, b in funcs.items():
        body = "\n".join(b[2])
        for m in re.finditer(r'"(_[a-z0-9_]+)"', body):
            if m.group(1) in funcs and m.group(1) != n:
                edges[n].add(m.group(1))
        body2 = re.sub(r'"(?:[^"\\]|\\.)*"', '""', body)
        # also strip comments to avoid false calls in prose
        body2 = re.sub(r"(?m)^(\s*)#.*$", r"\1", body2)
        for m in re.finditer(r"(?<![\w.])([a-z_][a-z0-9_]*)\s*\(", body2):
            t = m.group(1)
            if t in funcs and t != n:
                edges[n].add(t)

    def semantic(n):
        if n in FUNC_LAYER:
            return FUNC_LAYER[n]
        return PREFIX_LAYER.get(pref(n), 8)

    layer = {n: semantic(n) for n in funcs}
    for _ in range(100):
        changed = False
        for n in funcs:
            want = max([layer[n]] + [layer[c] for c in edges[n]])
            if want != layer[n]:
                layer[n] = want
                changed = True
        if not changed:
            break
    # verify: no callee in a later layer than caller
    bad = [(n, c) for n in funcs for c in edges[n] if layer[c] > layer[n]]
    assert not bad, bad[:10]

    decl_lines = sum(len(b[2]) for b in blocks if b[0] == "decl")
    print(f"decls -> layer0: {decl_lines} lines")
    for i, (fn, title) in enumerate(LAYERS):
        ns = [n for n in funcs if layer[n] == i]
        if i == 0:
            print(f"{i} {fn}: {decl_lines} decl lines")
        else:
            print(f"{i} {fn}: {len(ns)} funcs {sum(sizes[n] for n in ns)} lines")
    ns = [n for n in funcs if layer[n] == MAIN_LAYER]
    print(f"main.gd: {len(ns)} funcs {sum(sizes[n] for n in ns)} lines {sorted(ns)}")
    print("moved from semantic layer:",
          sum(1 for n in funcs if layer[n] != semantic(n)))

    # integrity: every original line (except the old extends) is in exactly
    # one written block; nothing dropped or duplicated by the split.
    from collections import Counter as _C
    orig = _C(l for l in text.split("\n") if l.strip()
              and not l.startswith("extends Node2D"))
    kept = _C()
    for b in blocks:
        if b[0] in ("decl", "func"):
            kept.update(l for l in b[2] if l.strip())
    assert orig == kept, (list((orig - kept).items())[:5],
                          list((kept - orig).items())[:5])
    print("integrity: all", sum(orig.values()), "non-blank lines preserved")

    if "--apply" not in sys.argv:
        return

    import os
    os.makedirs(f"{ROOT}/systems", exist_ok=True)
    header = (
        "## Beyond the Veil — {title}.\n"
        "## P3-5 module split: part of one inheritance chain "
        "(state_data -> ... -> save_title_flow -> main.gd).\n"
        "## Shared state lives in state_data.gd; callees are always in this "
        "or an earlier file.\n"
    )
    for i, (fn, title) in enumerate(LAYERS):
        if i == 0:
            extends = "extends Node2D\n"
            body_blocks = [b for b in blocks if b[0] == "decl"]
        else:
            extends = f'extends "res://scripts/systems/{LAYERS[i-1][0]}"\n'
            body_blocks = [b for b in blocks
                           if b[0] == "func" and layer[b[1]] == i]
        out = [extends, header.format(title=title), "\n"]
        for b in body_blocks:
            out.extend(b[2])
            out.append("")
        path = f"{ROOT}/systems/{fn}"
        open(path, "w").write("\n".join(out).rstrip() + "\n")
        print("wrote", path)

    main_blocks = [b for b in blocks
                   if b[0] == "func" and layer[b[1]] == MAIN_LAYER]
    out = [
        f'extends "res://scripts/systems/{LAYERS[-1][0]}"',
        "## Beyond the Veil (ما وراء الحِجاب) — main lifecycle only.",
        "## P3-5 module split: systems live in scripts/systems/ as one",
        "## inheritance chain (state_data -> core_util -> world_regions ->",
        "## mobs_bosses -> combat_player -> hud_dialogue ->",
        "## economy_inventory -> towns_dungeons_tower -> services_ui ->",
        "## quests_replay -> save_title_flow -> main). Shared state is in",
        "## state_data.gd. Controls: WASD/arrows, hold Space/J attack,",
        "## Shift/K dodge, L heavy, E interact, C craft, Q swap, Esc pause,",
        "## F5 save, F9 load. Touch: thumbstick + buttons.",
        "",
    ]
    for b in main_blocks:
        out.extend(b[2])
        out.append("")
    open(SRC, "w").write("\n".join(out).rstrip() + "\n")
    print("wrote", SRC)


if __name__ == "__main__":
    main()
