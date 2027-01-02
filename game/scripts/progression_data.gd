class_name ProgressionData
extends RefCounted
## Gameplay state ONLY. Nothing here may read NarrativeData (zero story gates).

var level: int = 1
var hero_name: String = "حَدّاد الرماد" # player-named smith (additive v10; Arabic letters only, validated in main _name_)
var skill_xp: Dictionary = {"melee": 0, "magic": 0, "mining": 0, "woodcutting": 0, "fishing": 0, "smithing": 0, "carving": 0, "cooking": 0, "spellbinding": 0}
var inventory: Dictionary = {
	"mat_cold_iron_ore": 0, "mat_ash_wood": 0, "mat_warm_ash": 0,
	"mat_smoke_thread": 0, "mat_ember_heart": 0, "seal_fals": 0, "seal_dirham": 0, "ember_ring": 0, "mat_incense": 0, "food_incense_cake": 0, "covenant_tablet": 0,
	"wpn_cold_hammer": 1, "wpn_cold_sword": 0, "wpn_ash_spear": 0,
	"tool_simple_pickaxe": 1, "tool_simple_axe": 1, "item_potion": 2,
	"mat_ember_iron": 0, "mat_cold_iron_bar": 0, "chain_cold": 0,
	"wpn_crossing_hammer": 0, "armor_bridge_ash": 0, "helm_bridge_keeper": 0,
	"lantern_brass": 0, "tome_ember": 0, "fish_ash": 0, "fish_smoke": 0,
	"fish_memory": 0, "food_ash_fish": 0, "food_smoke_fish": 0, "scrap_copper": 0,
	"tool_fishing_rod": 0,
	# Region A items
	"mat_darkwood": 0, "mat_poison_herb": 0, "mat_shadow_silk": 0, "mat_glowcap": 0,
	"item_antidote": 0, "tome_poison": 0, "armor_shadow_cloak": 0, "helm_veil": 0,
	"lantern_brass_up": 0, "wpn_darkwood_bow": 0, "wpn_reed_bow": 0, "wpn_sandglass_bow": 0, "wpn_frost_bow": 0, "wpn_void_bow": 0, "ammo_arrow": 0, "mat_salted_copper": 0, "mat_reed": 0,
	"fish_copper": 0, "mat_salt": 0, "mat_mud_pearl": 0, "armor_marsh_boots": 0,
	"armor_salted_copper": 0, "helm_diver_mask": 0, "food_salt_cure": 0, "wpn_diver_spear": 0, "tool_copper_rod": 0, "tool_iron_pickaxe": 0,
	"tool_iron_axe": 0, "map_valley": 0, "key_rusty": 0,
	# Region B items
	"mat_sandglass": 0, "mat_palm_wood": 0, "mat_sand_hide": 0, "mat_shade_cloth": 0,
	"mat_heat_heart": 0, "food_ash_date": 0, "food_stuffed_date": 0, "item_water_flask": 1,
	"item_water_flask_big": 0, "armor_shade_cloth": 0, "armor_marid": 0, "helm_marid": 0,
	"item_mirage_lens": 0, "wpn_shadow_dagger": 0, "wpn_sandglass_sword": 0, "wpn_mirage_spear": 0,
	"mat_frost_iron": 0, "mat_frost_wood": 0, "mat_ice_crystal": 0, "mat_frost_fur": 0,
	"mat_iron_fang": 0, "mat_foundry_heart": 0, "mat_cold_chisel": 0, "armor_frost_fur": 0,
	"armor_frost_iron": 0, "helm_builder": 0, "boots_spikes": 0, "food_frost_soup": 0,
	"fish_mirage": 0, "fish_ice": 0, "wpn_frost_hammer": 0, "wpn_builder_hammer": 0,
	# Region C + endgame items
	"mat_storm_ore": 0, "mat_drowned_wood": 0, "mat_ink_covenant": 0, "mat_contract_page": 0,
	"mat_sealed_hide": 0, "mat_lightning_scale": 0, "item_archive_key": 0, "armor_archive": 0,
	"helm_katib": 0, "tome_lightning": 0, "fish_lightning": 0, "food_lightning_fish": 0,
	"wpn_storm_sword": 0, "wpn_storm_pen": 0, "wpn_judge_hammer": 0, "wpn_void_blade": 0,
	"mat_void_iron": 0, "mat_void_wood": 0, "mat_void_thread": 0, "mat_whisper_page": 0,
	"crown_void": 0, "item_seal_nail": 0, "mat_waste_ash": 0, "mat_root_heart": 0,
	"armor_void": 0, "fish_veil": 0, "food_veil_fish": 0,
	# v1.1 staff system: staves (weapons) + tome fuel (save v7 defaults)
	"wpn_staff_ash": 0, "wpn_staff_ember": 0, "wpn_staff_shadow": 0, "wpn_staff_poison": 0,
	"wpn_staff_heat": 0, "wpn_staff_frost": 0, "wpn_staff_lightning": 0, "wpn_staff_void": 0,
	"wpn_staff_root": 0,
	"tome_ash": 0, "tome_shadow": 0, "tome_heat": 0, "tome_frost": 0, "tome_void": 0,
	# v1.1 phase2: gems / enchant protection / pet food / tower staff (save v8)
	"gem_ember": 0, "gem_shadow": 0, "gem_copper": 0, "gem_mirage": 0,
	"gem_frost": 0, "gem_storm": 0, "gem_void": 0,
	"item_enchant_protection": 0, "item_pet_food": 0, "wpn_staff_tower": 0,
	# final push East (save v9)
	"mat_mirror_crystal": 0, "mat_salt_brine": 0, "mat_reed_silk": 0,
	"armor_nebula_cloak": 0, "boots_bridge_ash": 0, "trinket_anchor_chip": 0, "boots_shadow_silk": 0, "trinket_mud_pearl": 0, "boots_sand_hide": 0, "trinket_foundry_heart": 0, "boots_drowned_wood": 0, "trinket_contract_seal": 0, "boots_void_thread": 0, "trinket_whisper_page": 0, "armor_rootheart": 0, "helm_rootheart": 0, "boots_waste_ash": 0, "trinket_root_small_heart": 0, "helm_nebula_lantern": 0, "boots_mirror_crystal": 0, "trinket_lantern_moth": 0, "armor_salt_crust": 0, "helm_salt_crown": 0, "boots_salt_brine": 0, "trinket_spark_vent": 0, "armor_reed_silk": 0, "helm_reed_bell": 0, "boots_reed_silk": 0, "trinket_bell_clapper": 0, "armor_anvil_iron": 0, "helm_anvil": 0, "boots_anvil_chain": 0, "trinket_chain_link": 0, "armor_canyon_cloth": 0, "helm_well_scribe": 0, "boots_canyon_hide": 0, "trinket_well_token": 0, "helm_balcony_seat": 0, "boots_balcony": 0, "trinket_veil_cat_bell": 0, "armor_tide_archive": 0, "helm_tide_judge": 0, "boots_tide_ink": 0, "trinket_tide_rod": 0, "wpn_salt_sword": 0, "wpn_reed_spear": 0,
	"item_tower_key": 0, "item_tower_map": 0,
	# warden loot (must persist through from_dict defaults filter)
	"wpn_anvil_hammer": 0, "wpn_tide_hammer": 0, "wpn_well_quill": 0,
	"armor_balcony": 0, "mat_tide_ink": 0, "mat_root_small_heart": 0,
	"bundle_mage": 0, # P1-1: was in ITEM_AR but dropped on reload (no default)
	# P2-5 tool tiers (additive defaults; old saves gain 0, starter hammer/pot 1)
	"tool_void_pickaxe": 0, "tool_void_axe": 0, "tool_void_rod": 0,
	"tool_simple_hammer": 1, "tool_iron_hammer": 0, "tool_void_hammer": 0,
	"tool_simple_pot": 1, "tool_iron_pot": 0, "tool_void_pot": 0,
	# v2.3 boss lairs: signature weapons, hearts, lair keys (save v11)
	"wpn_heartroot_maul": 0, "wpn_ruinroot_scythe": 0, "wpn_mirror_kingslayer": 0, "wpn_ashgrip_greatsword": 0,
	"heart_bridge": 0, "heart_nassaj": 0, "heart_ghawwas": 0, "heart_marid": 0, "heart_banna": 0, "heart_katib": 0,
	"heart_seventh": 0, "heart_rootheart": 0, "heart_nebula": 0, "heart_salt": 0, "heart_reed": 0, "heart_anvil": 0,
	"heart_canyon": 0, "heart_balcony": 0, "heart_drowned": 0, "heart_waste_deep": 0, "heart_proud": 0, "heart_qabid": 0,
	"key_lair_valley": 0, "key_lair_forest": 0, "key_lair_marsh": 0, "key_lair_desert": 0, "key_lair_heights": 0,
	"key_lair_ruins": 0, "key_lair_throne": 0, "key_lair_waste": 0, "key_lair_nebula": 0, "key_lair_salt": 0,
	"key_lair_reed": 0, "key_lair_anvil": 0, "key_lair_canyon": 0, "key_lair_balcony": 0, "key_lair_drowned": 0, "key_lair_waste_deep": 0,
}
var equipped_weapon: String = "wpn_cold_hammer"
var equipped_tome: String = "tome_ember" # v1.1 loaded tome fuel (save v7)
# P1-1 gear slots: armor is a choice, not a passive collection. One piece per
# slot counts toward defence(); old saves auto-equip best owned (from_dict).
var equipped_armor: String = ""
var equipped_helm: String = ""
var equipped_boots: String = ""
var equipped_trinket: String = ""
const GEAR_DEF := {
	"armor_bridge_ash": {"set": "valley", "look": "ash_smith", "slot": "armor", "defence": 6},
	"armor_shadow_cloak": {"set": "forest", "look": "ash_smith", "slot": "armor", "defence": 5},
	"armor_salted_copper": {"set": "marsh", "look": "ash_smith", "slot": "armor", "defence": 10},
	"armor_shade_cloth": {"set": "desert", "look": "desert", "slot": "armor", "defence": 12},
	"armor_marid": {"set": "desert", "look": "desert", "slot": "armor", "defence": 16},
	"armor_frost_fur": {"set": "heights", "look": "frost", "slot": "armor", "defence": 14},
	"armor_frost_iron": {"set": "heights", "look": "frost", "slot": "armor", "defence": 20},
	"armor_archive": {"set": "ruins", "look": "archive", "slot": "armor", "defence": 24},
	"armor_void": {"set": "throne", "look": "void", "slot": "armor", "defence": 30},
	"armor_nebula_cloak": {"set": "nebula", "look": "void", "slot": "armor", "defence": 18},
	"armor_balcony": {"set": "balcony", "look": "archive", "slot": "armor", "defence": 22},
	"helm_bridge_keeper": {"set": "valley", "look": "ash_smith", "slot": "helm", "defence": 4},
	"helm_veil": {"set": "forest", "look": "ash_smith", "slot": "helm", "defence": 4},
	"helm_diver_mask": {"set": "marsh", "look": "marsh", "slot": "helm", "defence": 5},
	"helm_marid": {"set": "desert", "look": "desert", "slot": "helm", "defence": 6},
	"helm_builder": {"set": "heights", "look": "frost", "slot": "helm", "defence": 8},
	"helm_katib": {"set": "ruins", "look": "archive", "slot": "helm", "defence": 10},
	"crown_void": {"set": "throne", "look": "void", "slot": "helm", "defence": 12},
	"armor_marsh_boots": {"set": "marsh", "slot": "boots", "defence": 3},
	"boots_spikes": {"set": "heights", "slot": "boots", "defence": 3},
	"lantern_brass": {"set": "forest", "slot": "trinket", "defence": 2},
	"lantern_brass_up": {"set": "forest", "slot": "trinket", "defence": 4},
	"item_mirage_lens": {"set": "desert", "slot": "trinket", "defence": 3},
	"boots_bridge_ash": {"set": "valley", "slot": "boots", "defence": 3},
	"trinket_anchor_chip": {"set": "valley", "slot": "trinket", "defence": 2},
	"boots_shadow_silk": {"set": "forest", "slot": "boots", "defence": 3},
	"trinket_mud_pearl": {"set": "marsh", "slot": "trinket", "defence": 3},
	"boots_sand_hide": {"set": "desert", "slot": "boots", "defence": 4},
	"trinket_foundry_heart": {"set": "heights", "slot": "trinket", "defence": 4},
	"boots_drowned_wood": {"set": "ruins", "slot": "boots", "defence": 5},
	"trinket_contract_seal": {"set": "ruins", "slot": "trinket", "defence": 5},
	"boots_void_thread": {"set": "throne", "slot": "boots", "defence": 6},
	"trinket_whisper_page": {"set": "throne", "slot": "trinket", "defence": 6},
	"armor_rootheart": {"set": "waste", "slot": "armor", "defence": 28},
	"helm_rootheart": {"set": "waste", "slot": "helm", "defence": 11},
	"boots_waste_ash": {"set": "waste", "slot": "boots", "defence": 6},
	"trinket_root_small_heart": {"set": "waste", "slot": "trinket", "defence": 6},
	"helm_nebula_lantern": {"set": "nebula", "slot": "helm", "defence": 7},
	"boots_mirror_crystal": {"set": "nebula", "slot": "boots", "defence": 4},
	"trinket_lantern_moth": {"set": "nebula", "slot": "trinket", "defence": 4},
	"armor_salt_crust": {"set": "salt", "slot": "armor", "defence": 17},
	"helm_salt_crown": {"set": "salt", "slot": "helm", "defence": 7},
	"boots_salt_brine": {"set": "salt", "slot": "boots", "defence": 4},
	"trinket_spark_vent": {"set": "salt", "slot": "trinket", "defence": 4},
	"armor_reed_silk": {"set": "reed", "slot": "armor", "defence": 15},
	"helm_reed_bell": {"set": "reed", "slot": "helm", "defence": 6},
	"boots_reed_silk": {"set": "reed", "slot": "boots", "defence": 4},
	"trinket_bell_clapper": {"set": "reed", "slot": "trinket", "defence": 4},
	"armor_anvil_iron": {"set": "anvil", "slot": "armor", "defence": 22},
	"helm_anvil": {"set": "anvil", "slot": "helm", "defence": 9},
	"boots_anvil_chain": {"set": "anvil", "slot": "boots", "defence": 5},
	"trinket_chain_link": {"set": "anvil", "slot": "trinket", "defence": 5},
	"armor_canyon_cloth": {"set": "canyon", "slot": "armor", "defence": 18},
	"helm_well_scribe": {"set": "canyon", "slot": "helm", "defence": 8},
	"boots_canyon_hide": {"set": "canyon", "slot": "boots", "defence": 5},
	"trinket_well_token": {"set": "canyon", "slot": "trinket", "defence": 5},
	"helm_balcony_seat": {"set": "balcony", "slot": "helm", "defence": 9},
	"boots_balcony": {"set": "balcony", "slot": "boots", "defence": 5},
	"trinket_veil_cat_bell": {"set": "balcony", "slot": "trinket", "defence": 5},
	"armor_tide_archive": {"set": "drowned", "slot": "armor", "defence": 26},
	"helm_tide_judge": {"set": "drowned", "slot": "helm", "defence": 10},
	"boots_tide_ink": {"set": "drowned", "slot": "boots", "defence": 6},
	"trinket_tide_rod": {"set": "drowned", "slot": "trinket", "defence": 6},
}
const SET_DEFS := {
	"valley": {"name_ar": "طقم رماد الجسر", "bonus2_ar": "ضرر +١٠٪", "bonus4_ar": "ضرر +١٠٪ إضافية"},
	"forest": {"name_ar": "طقم ستار النسّاج", "bonus2_ar": "زمن انتظار التفادي −١٠٪", "bonus4_ar": "ضرر +١٥٪"},
	"marsh": {"name_ar": "طقم النحاس المملّح", "bonus2_ar": "ضرر القتال عليك −١٠٪", "bonus4_ar": "صحة قصوى +٢٠"},
	"desert": {"name_ar": "طقم ظلّ المارِد", "bonus2_ar": "سرعة حركة +٨٪", "bonus4_ar": "زمن انتظار التفادي −١٥٪"},
	"heights": {"name_ar": "طقم الحديد الصقيعي", "bonus2_ar": "ضرر القتال عليك −١٠٪", "bonus4_ar": "ضرر +١٠٪"},
	"ruins": {"name_ar": "طقم الأرشيف", "bonus2_ar": "ضرر سحر +١٥٪", "bonus4_ar": "ضرر +١٠٪"},
	"throne": {"name_ar": "طقم تاج الفراغ", "bonus2_ar": "ضرر القتال عليك −١٠٪", "bonus4_ar": "خبرة قتال +١٠٪"},
	"waste": {"name_ar": "طقم قلب الجذر", "bonus2_ar": "صحة قصوى +٢٥", "bonus4_ar": "ضرر القتال عليك −١٠٪"},
	"nebula": {"name_ar": "طقم فانوس السديم", "bonus2_ar": "زمن انتظار التفادي −١٥٪", "bonus4_ar": "سرعة حركة +٨٪"},
	"salt": {"name_ar": "طقم أمير الملح", "bonus2_ar": "صحة قصوى +١٥", "bonus4_ar": "ضرر +١٢٪"},
	"reed": {"name_ar": "طقم سيّدة القصب", "bonus2_ar": "سرعة حركة +١٢٪", "bonus4_ar": "صحة قصوى +١٥"},
	"anvil": {"name_ar": "طقم حدّاد القمم", "bonus2_ar": "ضرر +١٠٪", "bonus4_ar": "ضرر القتال عليك −١٢٪"},
	"canyon": {"name_ar": "طقم كاتب الآبار", "bonus2_ar": "خبرة قتال +١٠٪", "bonus4_ar": "ضرر سحر +١٥٪"},
	"balcony": {"name_ar": "طقم المقعد البارد", "bonus2_ar": "ضرر القتال عليك −١٢٪", "bonus4_ar": "صحة قصوى +٢٠"},
	"drowned": {"name_ar": "طقم قاضي المدّ", "bonus2_ar": "ضرر سحر +١٢٪", "bonus4_ar": "سرعة حركة +١٠٪"},
}
# Set bonuses are real (2027-01-02 audit fix): bonus2_ar/bonus4_ar above must
# match SET_EFFECTS exactly. Effects are cumulative: 4pc keeps the 2pc effect
# and adds its own, on top of set_defence_bonus (+3 at 2pc, +6 at 4pc).
# Keys: dmg / taken / speed / dodge_cd / magic / xp are fractions, hp is flat.
const SET_EFFECTS := {
	"valley": {"2": {"dmg": 0.10}, "4": {"dmg": 0.10}},
	"forest": {"2": {"dodge_cd": 0.10}, "4": {"dmg": 0.15}},
	"marsh": {"2": {"taken": 0.10}, "4": {"hp": 20}},
	"desert": {"2": {"speed": 0.08}, "4": {"dodge_cd": 0.15}},
	"heights": {"2": {"taken": 0.10}, "4": {"dmg": 0.10}},
	"ruins": {"2": {"magic": 0.15}, "4": {"dmg": 0.10}},
	"throne": {"2": {"taken": 0.10}, "4": {"xp": 0.10}},
	"waste": {"2": {"hp": 25}, "4": {"taken": 0.10}},
	"nebula": {"2": {"dodge_cd": 0.15}, "4": {"speed": 0.08}},
	"salt": {"2": {"hp": 15}, "4": {"dmg": 0.12}},
	"reed": {"2": {"speed": 0.12}, "4": {"hp": 15}},
	"anvil": {"2": {"dmg": 0.10}, "4": {"taken": 0.12}},
	"canyon": {"2": {"xp": 0.10}, "4": {"magic": 0.15}},
	"balcony": {"2": {"taken": 0.12}, "4": {"hp": 20}},
	"drowned": {"2": {"magic": 0.12}, "4": {"speed": 0.10}},
}
var hero_hp: int = 100
var ash_pile_seals: int = 0
var ash_pile_pos: Vector2 = Vector2.ZERO
var defeated_bosses: Array = []
var seal_shards: Array = []
var endgame_path: String = "NONE" # NONE / STEADFAST / FALLEN
var rebirth_cycle: int = 0
var second_map_unlocked: bool = false
const SPAWN_POS := Vector2(400, 680) # open hub plaza, outdoors, clear of props/buildings
var player_pos: Vector2 = SPAWN_POS
# Vertical Slice fields (v3 save; defaults = migration for old saves)
var bank: Dictionary = {}
var bank_slots: int = 60
var board: Array = [] # {kind,target,need,have,reward_seals,reward_xp,state}
var lit_shrines: Array = ["hub"]
var last_shrine: String = "hub"
var upgrades: Dictionary = {} # item_id -> tier 0..10 (S01)
var upgrade_fails: Dictionary = {} # S01 pity counter per item
var perks: Dictionary = {} # "skill:level" -> choice id
var recipes: Array = []
var hotbar: Array = ["item_potion", "food_ash_fish", "tome_ember", "lantern_brass"]
var boss_echo_ready: bool = false
var kills: Dictionary = {}
var ra_echo_ready: Dictionary = {} # region A boss echo flags (v4 save)
var rb_echo_ready: Dictionary = {} # region B boss echo flags (v5 save)
var rc_echo_ready: Dictionary = {} # region C boss echo flags (v6 save)
var first_choice_title: String = "" # الثابت / الساقط permanent
var resealed: bool = false
# v1.1 map expansion (save v7; default-empty = 1.0.1 migration)
var mx_discovered: Array = [] # sub-area ids visited
var mx_secret_loot: Array = [] # one-time secret ids claimed
# v1.1 phase2 (save v8; defaults = v7 migration): tower/enchant/pets/mounts/cosmetics
var sockets: Dictionary = {} # item_id -> gem_id (enchant tier itself = upgrades dict)
var enchantments: Dictionary = {} # S02 item_id -> {stat,rarity,value}
var tower_best_floor: int = 0
var tower_clears: int = 0
var tower_smith_last_used: int = 0 # unix seconds; guaranteed-enchant cooldown
var tower_title: bool = false
var tower_map_pity: int = 0
var pets_owned: Array = []
var active_pet: String = ""
var pet_loyalty: Dictionary = {} # pet_id -> 0..500
var mounts_owned: Array = []
var active_mount: String = ""
var cosmetics_owned: Array = []
var equipped_cosmetic: String = ""
var equipped_title: String = ""
var lantern_color: String = ""
# final push (save v9; defaults = v8 migration)
var mx2_discovered: Array = []
var mx2_secret_loot: Array = []
var mx2_dungeon_clears: Dictionary = {}
var mx2_warden_echo_ready: Dictionary = {}
var mx2_town_rep: Dictionary = {}
var ev_cooldowns: Dictionary = {}
var ev_seen: Dictionary = {}
var ev_flags: Dictionary = {}
var ev_puzzle_xp: Dictionary = {}
var day_time: float = 17.6 # v2.5 perpetual dusk: cycle stays in dusk band (see _fr_update_daynight)
# living world (save v10; defaults = v9 migration)
var lw_mercy: int = 0 # الرحمة -100..100
var lw_awe: int = 0 # الهيبة -100..100
var lw_rumors: Dictionary = {}
var lw_npc_memory: Dictionary = {}
# P2-7 replay goals (additive; defaults = old-save migration)
var col_seen: Dictionary = {} # "mob:<type>"/"fish:<id>"/"pet:<id>"/"bossdrop:<id>" -> count
var boss_log: Dictionary = {} # bm key -> {kills, best_sec, drops:[item_id]}
var tower_mods_done: Array = [] # tower modifier ids cleared at least once
var daily_date: String = "" # device date the daily goals belong to (YYYY-MM-DD)
var daily_goals: Array = [] # {id,kind,target,need,have,reward,claimed}
var daily_done_total: int = 0
var achievements_unlocked: Array = [] # R04 offline, monotonic
const ACHIEVEMENT_DEFS := [
 {"id":"ach_kills_1","kind":"kills","need":1,"name_ar":"أول سقوط"},{"id":"ach_kills_100","kind":"kills","need":100,"name_ar":"مئة سقوط"},{"id":"ach_kills_500","kind":"kills","need":500,"name_ar":"خمسمئة سقوط"},{"id":"ach_kills_1000","kind":"kills","need":1000,"name_ar":"ألف سقوط"},
 {"id":"ach_bosses_1","kind":"bosses","need":1,"name_ar":"سقوط أول حارس"},{"id":"ach_bosses_6","kind":"bosses","need":6,"name_ar":"ستة حراس"},{"id":"ach_bosses_12","kind":"bosses","need":12,"name_ar":"اثنا عشر حارسًا"},{"id":"ach_bosses_18","kind":"bosses","need":18,"name_ar":"كل الحراس والملوك"},
 {"id":"ach_quests_1","kind":"quests","need":1,"name_ar":"أول مهمة"},{"id":"ach_quests_10","kind":"quests","need":10,"name_ar":"عشر مهام"},{"id":"ach_quests_25","kind":"quests","need":25,"name_ar":"خمس وعشرون مهمة"},{"id":"ach_quests_50","kind":"quests","need":50,"name_ar":"خمسون مهمة"}]
# v2.3 save v11: hero stats, lairs, quest sync logs
var hero_stats: Dictionary = {"strength": 0, "marksmanship": 0, "spirit": 0, "vitality": 0, "agility": 0, "fortune": 0}
var stat_points: int = 0
var hero_level_seen: int = 1
var respec_count: int = 0
var lair_opened: Array = []
var lair_discovered: Array = []
var lair_side_looted: Array = []
var boss_lore_seen: Array = []
var pet_pity: Dictionary = {}
var lair_key_pity: Dictionary = {}
var visited_regions: Array = []
var crafted_once: Array = []
# W03 map fog/pins (additive; old saves seed from visited/lit)
var map_revealed: Array = [] # 36x24 cell indices revealed
var map_pins: Array = [] # [[x,y,color_idx],...] max 5
var w03_needs_seed: bool = false # transient old-save marker, not saved
const PET_IDS := ["pet_ash_pup", "pet_shadow_owl", "pet_copper_crab", "pet_sahd_falcon", "pet_frost_pup", "pet_ink_wisp", "pet_throne_hound", "pet_root_sprout", "pet_lantern_moth", "pet_salt_gecko", "pet_reed_heron", "pet_ember_fox", "pet_well_toad", "pet_veil_cat", "pet_storm_eel", "pet_ash_beetle", "pet_mirror_wisp", "pet_cinder_imp"]
const STAT_CAPS := {"strength": 60, "marksmanship": 60, "vitality": 60, "agility": 60, "spirit": 60, "fortune": 25}

const LEGACY_IDS := {"iron_ore": "mat_cold_iron_ore", "ash_wood": "mat_ash_wood",
	"cold_iron_sword": "wpn_cold_sword", "heart_ashgrasper": "heart_qabid",
	"copper_dinars": "seal_fals"} # v2.5 seal currency: 1 old dinar = 1 fals

func _id(item_id: String) -> String:
	return String(LEGACY_IDS.get(item_id, item_id))

# v2.5 seal currency (Lucas/Jinn guide): base unit fals (فلس الختم, dark
# copper, square hole). 10 fals = 1 seal-dirham (درهم الختم, burnt bronze),
# 10 seal-dirham = 1 ember ring (حلقة الجمر, black iron + copper band).
# Wallet is stored once as seal_fals; denominations are derived views, and
# granting/spending a denomination converts through the wallet (change-making).
const SEAL_VALUES := {"seal_fals": 1, "seal_dirham": 10, "ember_ring": 100}

func seal_total() -> int:
	return int(inventory.get("seal_fals", 0))

func seal_breakdown(amount: int = -1) -> Dictionary:
	var total := seal_total() if amount < 0 else maxi(0, amount)
	return {"ember_ring": total / 100, "seal_dirham": (total % 100) / 10, "seal_fals": total % 10, "total_fals": total}

static func format_seals_ar(amount: int) -> String:
	var total := maxi(0, amount)
	var rings := total / 100
	var dirhams := (total % 100) / 10
	var fals := total % 10
	var parts: Array = []
	if rings > 0: parts.append("%d حلقة جمر" % rings)
	if dirhams > 0: parts.append("%d درهم ختم" % dirhams)
	if fals > 0 or parts.is_empty(): parts.append("%d فلس ختم" % fals)
	return " و".join(parts)


static func format_seals_en(amount: int) -> String:
	var total := maxi(0, amount)
	var rings := total / 100
	var dirhams := (total % 100) / 10
	var fals := total % 10
	var parts: Array = []
	if rings > 0: parts.append("%d Ember Ring%s" % [rings, "s" if rings != 1 else ""])
	if dirhams > 0: parts.append("%d dirham%s of the Seal" % [dirhams, "s" if dirhams != 1 else ""])
	if fals > 0 or parts.is_empty(): parts.append("%d seal fals" % fals)
	return ", ".join(parts)

func add_item(item_id: String, amount: int = 1) -> void:
	var id := _id(item_id)
	if SEAL_VALUES.has(id):
		inventory["seal_fals"] = maxi(0, seal_total() + amount * int(SEAL_VALUES[id]))
		return
	inventory[id] = maxi(0, int(inventory.get(id, 0)) + amount)
	# P1-1: newly gained gear fills an empty slot (never replaces a choice).
	if amount > 0 and GEAR_DEF.has(id) and equipped_gear(gear_slot(id)) == "":
		equip_gear(id)

func count(item_id: String) -> int:
	var id := _id(item_id)
	if id == "ember_ring": return seal_total() / 100
	if id == "seal_dirham": return (seal_total() % 100) / 10
	return int(inventory.get(id, 0))

static func xp_to_next(lvl: int) -> int:
	# P1-6: balance-sim.md base curve only (Lv60 total 395,890). The old hidden
	# x1.12^(lvl-20) multiplier made Lv60 cost 11,251,525 (28x plan) while every
	# XP source was already tuned for the base curve. Removed; raw skill_xp in
	# old saves simply re-levels upward on load (see changelog migration note).
	return 40 + (lvl - 1) * 35 + (lvl - 1) * (lvl - 1) * 5

const SKILL_CAP := 60
static func xp_total_for_level(lvl: int) -> int:
	var total := 0
	for l in range(1, mini(lvl, SKILL_CAP)):
		total += xp_to_next(l)
	return total
func skill_level(skill: String) -> int:
	var xp := clampi(int(skill_xp.get(skill, 0)), 0, xp_total_for_level(SKILL_CAP))
	var lvl := 1
	while lvl < SKILL_CAP and xp >= xp_to_next(lvl):
		xp -= xp_to_next(lvl)
		lvl += 1
	return lvl

func xp_progress(skill: String) -> Vector2i: # (into level, needed)
	var xp := clampi(int(skill_xp.get(skill, 0)), 0, xp_total_for_level(SKILL_CAP))
	var lvl := 1
	while lvl < SKILL_CAP and xp >= xp_to_next(lvl):
		xp -= xp_to_next(lvl)
		lvl += 1
	if lvl >= SKILL_CAP:
		return Vector2i(0, 0)
	return Vector2i(xp, xp_to_next(lvl))

## Returns levels gained.
func add_xp(skill: String, amount: int) -> int:
	var before := skill_level(skill)
	if not skill_xp.has(skill):
		return 0
	skill_xp[skill] = clampi(int(skill_xp.get(skill, 0)) + maxi(0, amount), 0, xp_total_for_level(SKILL_CAP))
	return skill_level(skill) - before

func hero_level() -> int:
	return maxi(skill_level("melee"), skill_level("magic"))

func stat_value(stat: String) -> int:
	return clampi(int(hero_stats.get(stat, 0)), 0, int(STAT_CAPS.get(stat, 0)))

# Six classes, never locked: the stat holding the most points names the class
# on the hero screen; the wielded weapon family names the combat class
# (class_for_weapon). Both are derived from saved stats/gear, never saved.
const CLASS_STATS := {"strength": "محارب", "spirit": "ساحر", "marksmanship": "رامٍ", "agility": "مبارز", "fortune": "كاتب الختم", "vitality": "حارس السندان"}

func class_name_ar() -> String:
	var best := 0
	var names: Array = []
	for stat in CLASS_STATS:
		var v := stat_value(stat)
		if v > best:
			best = v
			names = [CLASS_STATS[stat]]
		elif v == best and v > 0:
			names.append(CLASS_STATS[stat])
	if names.is_empty():
		return "لم يُحدَّد بعد"
	return " و".join(names)

func sync_stat_points() -> int:
	var lvl := hero_level()
	if lvl > hero_level_seen:
		var gained := (lvl - hero_level_seen) * 3
		stat_points += gained
		hero_level_seen = lvl
		return gained
	return 0

func spend_stat(stat: String) -> bool:
	sync_stat_points()
	if stat_points <= 0 or not STAT_CAPS.has(stat) or stat_value(stat) >= int(STAT_CAPS[stat]):
		return false
	hero_stats[stat] = stat_value(stat) + 1
	stat_points -= 1
	if stat == "vitality":
		hero_hp = mini(max_hp(), hero_hp + 3)
	return true

func respec_stats() -> int:
	var refund := 0
	for k in STAT_CAPS:
		refund += stat_value(k)
		hero_stats[k] = 0
	stat_points += refund
	respec_count += 1
	hero_hp = mini(hero_hp, max_hp())
	return refund

func max_hp() -> int:
	# P1-6 highest combat skill; v2.3 +3/vitality, +15 throne hound. 0 points = v2.2.0.
	var hp := 100 + 5 * (hero_level() - 1) + 3 * stat_value("vitality")
	if active_pet == "pet_throne_hound":
		hp += 15
	return hp + enchant_bonus("health") + set_hp_bonus()

func accuracy(skill: String = "melee") -> int:
	# P1-6: per-skill accuracy. Staff paths pass "magic"; melee callers keep the
	# default, so magic levels never silently buff melee weapons (or vice versa).
	return 10 + (skill_level(skill) - 1)

func strength() -> int:
	return 10 + (skill_level("melee") - 1)

func gear_slot(item_id: String) -> String:
	return String(GEAR_DEF.get(item_id, {}).get("slot", ""))

func gear_defence(item_id: String) -> int:
	if not GEAR_DEF.has(item_id):
		return 0
	return int(GEAR_DEF[item_id]["defence"]) + int(upgrades.get(item_id, 0))

func equipped_gear(slot: String) -> String:
	match slot:
		"armor": return equipped_armor
		"helm": return equipped_helm
		"boots": return equipped_boots
		"trinket": return equipped_trinket
	return ""

func equip_gear(item_id: String) -> bool:
	var slot := gear_slot(item_id)
	if slot == "" or count(item_id) <= 0:
		return false
	match slot:
		"armor": equipped_armor = item_id
		"helm": equipped_helm = item_id
		"boots": equipped_boots = item_id
		"trinket": equipped_trinket = item_id
	return true

func unequip_gear(slot: String) -> void:
	match slot:
		"armor": equipped_armor = ""
		"helm": equipped_helm = ""
		"boots": equipped_boots = ""
		"trinket": equipped_trinket = ""

func is_equipped(item_id: String) -> bool:
	if item_id == equipped_weapon or item_id == equipped_tome:
		return true
	var slot := gear_slot(item_id)
	return slot != "" and equipped_gear(slot) == item_id

func auto_equip_best_gear() -> void:
	# Migration for pre-P1-1 saves: nobody loads naked. Best defence per slot.
	for slot in ["armor", "helm", "boots", "trinket"]:
		var best := ""
		var best_def := -1
		for id in GEAR_DEF:
			if gear_slot(id) == slot and count(id) > 0 and gear_defence(id) > best_def:
				best = id
				best_def = gear_defence(id)
		if best != "":
			equip_gear(best)


func gear_set(item_id: String) -> String:
	return String(GEAR_DEF.get(item_id, {}).get("set", ""))

func set_count(set_id: String) -> int:
	var n := 0
	for slot in ["armor", "helm", "boots", "trinket"]:
		var id := equipped_gear(slot)
		if id != "" and count(id) > 0 and gear_set(id) == set_id:
			n += 1
	return n

func set_active(set_id: String, pieces: int) -> bool:
	return set_count(set_id) >= pieces

func set_defence_bonus() -> int:
	# S04: 2pc small (+3), 4pc play-changing (+6 total) per worn set.
	var b := 0
	for set_id in SET_DEFS:
		var n := set_count(set_id)
		if n >= 4: b += 6
		elif n >= 2: b += 3
	return b

func set_effect(key: String) -> float:
	# Sum of one SET_EFFECTS key over every worn set (2pc, plus 4pc at 4).
	var total := 0.0
	for set_id in SET_EFFECTS:
		var n := set_count(set_id)
		if n >= 2: total += float(SET_EFFECTS[set_id]["2"].get(key, 0.0))
		if n >= 4: total += float(SET_EFFECTS[set_id]["4"].get(key, 0.0))
	return total

func set_damage_mult() -> float: return 1.0 + set_effect("dmg")
func set_taken_mult() -> float: return maxf(0.5, 1.0 - set_effect("taken"))
func set_speed_mult() -> float: return 1.0 + set_effect("speed")
func set_xp_bonus() -> float: return set_effect("xp")
func set_hp_bonus() -> int: return int(set_effect("hp"))

func worn_sets_ar() -> String:
	var parts: Array = []
	for set_id in SET_DEFS:
		var n := set_count(set_id)
		if n > 0:
			var d: Dictionary = SET_DEFS[set_id]
			var line := "%s %d/4" % [String(d["name_ar"]), n]
			if n >= 2: line += " · دفاع +%d" % (6 if n >= 4 else 3)
			if n >= 2: line += " · قطعتان: " + String(d["bonus2_ar"])
			if n >= 4: line += " · أربع: " + String(d["bonus4_ar"])
			parts.append(line)
	return "\n".join(parts)

func defence() -> int:
	# P1-1: base + equipped armor/helm/boots/trinket only (was: sum of every
	# owned piece, 209 stacked). Single-slot veteran ~50; see changelog.
	var d := 5
	for slot in ["armor", "helm", "boots", "trinket"]:
		var id := equipped_gear(slot)
		if id != "" and count(id) > 0:
			d += gear_defence(id)
	return d + set_defence_bonus() + enchant_bonus("defence")

# ---------- S03 armor weights: heavy defence/slow dodge, cloth magic ----------
# Weight follows the worn armor piece only; nobody is locked out of any piece.
const WEIGHT_HEAVY := ["armor_salted_copper", "armor_marid", "armor_frost_iron", "armor_archive", "armor_void", "armor_balcony", "armor_rootheart", "armor_salt_crust", "armor_anvil_iron", "armor_tide_archive"]
const WEIGHT_CLOTH := ["armor_shadow_cloak", "armor_shade_cloth", "armor_nebula_cloak", "armor_reed_silk", "armor_canyon_cloth"]
const WEIGHT_AR := {"heavy": "ثقيل", "leather": "جلد", "cloth": "قماش", "none": "بلا درع"}
func armor_weight(item_id: String) -> String:
	if gear_slot(item_id) != "armor":
		return "none"
	if item_id in WEIGHT_HEAVY:
		return "heavy"
	if item_id in WEIGHT_CLOTH:
		return "cloth"
	return "leather"
func worn_weight() -> String:
	if equipped_armor == "" or count(equipped_armor) <= 0:
		return "none"
	return armor_weight(equipped_armor)
func dodge_cooldown_mult() -> float:
	return {"heavy": 1.25, "leather": 1.0, "cloth": 0.90, "none": 0.95}[worn_weight()] * maxf(0.5, 1.0 - set_effect("dodge_cd"))
func magic_damage_mult() -> float:
	return {"heavy": 0.95, "leather": 1.05, "cloth": 1.15, "none": 1.0}[worn_weight()] * (1.0 + set_effect("magic"))

# ---------- S05 classes follow the weapon; switching is free ----------
# Reference-improve slice A: 6 classes. The weapon family (plus worn armor
# weight for blunt) derives the class; nothing class-shaped is saved, so old
# saves remap safely and switching gear switches class. "stat" is the hero
# stat that scales weapon damage for the class (combat_player.hero_damage);
# fortune caps at 25, so it scales at double rate there.
const CLASS_DEFS := {
	"melee": {"name_ar": "محارب", "name_en": "Warrior", "stat": "strength", "dmg_mult": 1.0, "skills": [[5, "whirlwind", "دوّامة الحديد"], [15, "shield_break", "كسر الدرع"], [30, "leap", "وثبة الرماد"]]},
	"mage": {"name_ar": "ساحر", "name_en": "Mage", "stat": "spirit", "dmg_mult": 1.10, "skills": [[5, "burst", "انفجار الجمر"], [15, "frost_ring", "حلقة الصقيع"], [30, "blink", "ومضة الحجاب"]]},
	"archer": {"name_ar": "رامٍ", "name_en": "Archer", "stat": "marksmanship", "dmg_mult": 1.0, "skills": [[5, "triple_shot", "ثلاثة سهام"], [15, "trap", "فخّ الظلّ"], [30, "back_step", "خطوة الوراء"]]},
	"duelist": {"name_ar": "مبارز", "name_en": "Duelist", "stat": "agility", "dmg_mult": 1.05, "skills": [[5, "crescent_cut", "قطع الهلال"], [15, "riposte_step", "خطوة الردّ"], [30, "veil_dance", "رقصة الحجاب"]]},
	"seal_scribe": {"name_ar": "كاتب الختم", "name_en": "Seal Scribe", "stat": "fortune", "dmg_mult": 1.0, "skills": [[5, "seal_mark", "علامة الختم"], [15, "ink_snare", "شرك الحبر"], [30, "sealed_verdict", "الحكم المختوم"]]},
	"anvil_warden": {"name_ar": "حارس السندان", "name_en": "Anvil Warden", "stat": "vitality", "dmg_mult": 0.95, "skills": [[5, "anvil_slam", "ضربة السندان"], [15, "warden_guard", "حراسة السندان"], [30, "foundry_leap", "وثبة المسبك"]]},
}
const CLASS_PERKS := {
	"melee": {5: ["دوّامة أوسع", "دوّامة أسرع عودة"], 15: ["كسر يصعق", "كسر يعيد العدّاد"], 30: ["وثبة أبعد", "وثبة مؤذية"]},
	"mage": {5: ["انفجار أكبر", "انفجار أرخص كتابًا"], 15: ["حلقة تجمّد أطول", "حلقة أوسع"], 30: ["ومضة أبعد", "ومضة تترك جمرًا"]},
	"archer": {5: ["سهم رابع أحيانًا", "سهام أسرع"], 15: ["فخّان معًا", "فخّ يسمّم"], 30: ["خطوة أبعد", "خطوة تطلق سهمًا"]},
	"duelist": {5: ["هلال ينزف أعمق", "هلال أسرع عودة"], 15: ["ردّ أبعد", "ردّ ينزف"], 30: ["رقصة أوسع", "رقصة أسرع عودة"]},
	"seal_scribe": {5: ["علامة تسمّم أعمق", "علامة أبعد"], 15: ["شرك أطول", "شركان معًا"], 30: ["حكم أوسع", "حكم يعيد العدّاد"]},
	"anvil_warden": {5: ["ضربة تصعق أطول", "ضربة أوسع"], 15: ["حراسة أشفي", "حراسة أسرع عودة"], 30: ["وثبة أبعد", "وثبة تصعق"]},
}
# Per-skill cooldowns (seconds); was one flat 6s for every class skill.
const CLASS_SKILL_CD := {
	"whirlwind": 6.0, "shield_break": 10.0, "leap": 8.0,
	"burst": 6.0, "frost_ring": 9.0, "blink": 8.0,
	"triple_shot": 8.0, "trap": 9.0, "back_step": 7.0,
	"crescent_cut": 6.0, "riposte_step": 7.0, "veil_dance": 12.0,
	"seal_mark": 7.0, "ink_snare": 9.0, "sealed_verdict": 12.0,
	"anvil_slam": 7.0, "warden_guard": 14.0, "foundry_leap": 11.0,
}
func class_for_weapon(weapon_type: String, ranged: bool, weight: String = "") -> String:
	if weapon_type == "magic":
		return "mage"
	if ranged:
		return "archer"
	match weapon_type:
		"slashing":
			return "duelist"
		"piercing":
			return "seal_scribe"
		"blunt":
			# Blunt + heavy armor is the tank; blunt otherwise stays warrior.
			# Empty weight = read the worn armor (callers need not pass it).
			var w := weight if weight != "" else worn_weight()
			return "anvil_warden" if w == "heavy" else "melee"
	return "melee"
func class_skill_cooldown(skill: String) -> float:
	# Pet synergy: an active companion shortens every class-skill cooldown
	# by 1s (floor 2s). Derived from active_pet, so no save change.
	var cd := float(CLASS_SKILL_CD.get(skill, 6.0))
	if active_pet != "":
		cd -= 1.0
	return maxf(2.0, cd)
func class_skill_name_ar(cls: String, skill: String) -> String:
	for s in CLASS_DEFS.get(cls, {}).get("skills", []):
		if String(s[1]) == skill:
			return String(s[2])
	return ""
func class_skills(cls: String, lvl: int) -> Array:
	var out: Array = []
	for s in CLASS_DEFS.get(cls, {}).get("skills", []):
		if lvl >= int(s[0]):
			out.append(String(s[1]))
	return out
func class_perk_choices(cls: String, lvl: int) -> Array:
	return CLASS_PERKS.get(cls, {}).get(lvl, [])
func class_dps(cls: String, lvl: int) -> float:
	# S06 model: same gear tier per level, class multiplier from the plan table.
	return (10.0 + float(lvl) * 1.6) * float(CLASS_DEFS.get(cls, {}).get("dmg_mult", 1.0))
func class_kill_time(cls: String, lvl: int, target_hp: float) -> float:
	return target_hp / maxf(1.0, class_dps(cls, lvl))

# ---------- S02 enchantments ----------
const ENCHANT_STATS := ["damage","crit","health","defence","speed","loot"]
const ENCHANT_BASE := {"damage":2,"crit":2,"health":10,"defence":2,"speed":2,"loot":2}
const ENCHANT_AR := {"damage":"ضرر","crit":"نقد٪","health":"صحة","defence":"دفاع","speed":"سرعة٪","loot":"غنائم٪"}
const ENCHANT_RARITY_AR := {"common":"عادي","rare":"نادر","legendary":"أسطوري"}
func roll_enchant(r: RandomNumberGenerator) -> Dictionary:
	var roll := r.randi_range(1,100)
	var rarity := "common" if roll <= 75 else ("rare" if roll <= 95 else "legendary")
	var stat: String = ENCHANT_STATS[r.randi_range(0, ENCHANT_STATS.size()-1)]
	var mult := 1 if rarity=="common" else (2 if rarity=="rare" else 4)
	return {"stat":stat,"rarity":rarity,"value":int(ENCHANT_BASE[stat])*mult}
func enchant_text_ar(e: Dictionary) -> String:
	if e.is_empty(): return "لا تسحير"
	return "%s: +%d %s" % [ENCHANT_RARITY_AR.get(String(e.get("rarity","")),""), int(e.get("value",0)), ENCHANT_AR.get(String(e.get("stat","")),String(e.get("stat","")))]
func apply_enchant(item_id: String, e: Dictionary) -> void:
	enchantments[item_id] = e.duplicate()
func enchant_bonus(stat: String) -> int:
	var total := 0
	var worn := [equipped_weapon, equipped_armor, equipped_helm, equipped_boots, equipped_trinket]
	for item_id in worn:
		var e: Dictionary = enchantments.get(String(item_id), {})
		if String(e.get("stat","")) == stat: total += int(e.get("value",0))
	return total

# ---------- P2-5 tool tiers + skill cadence ----------
# Five tool families, three tiers each. Tier gates node level; speed divides
# strike_time (gather) and scales fishing/craft pace. Best owned tool counts;
# no equip step, so old saves and shop purchases work immediately.
const TOOL_DEFS := {
	"pickaxe": [
		{"tier": 1, "item": "tool_simple_pickaxe", "name_ar": "معول بسيط", "speed": 1.0},
		{"tier": 2, "item": "tool_iron_pickaxe", "name_ar": "معول حديدي", "speed": 1.35},
		{"tier": 3, "item": "tool_void_pickaxe", "name_ar": "معول الفراغ", "speed": 1.8}],
	"axe": [
		{"tier": 1, "item": "tool_simple_axe", "name_ar": "فأس بسيطة", "speed": 1.0},
		{"tier": 2, "item": "tool_iron_axe", "name_ar": "فأس حديدية", "speed": 1.35},
		{"tier": 3, "item": "tool_void_axe", "name_ar": "فأس الفراغ", "speed": 1.8}],
	"rod": [
		{"tier": 1, "item": "tool_fishing_rod", "name_ar": "صنّارة صيد", "speed": 1.0},
		{"tier": 2, "item": "tool_copper_rod", "name_ar": "صنّارة نحاسية", "speed": 1.4},
		{"tier": 3, "item": "tool_void_rod", "name_ar": "صنّارة الفراغ", "speed": 1.9}],
	"hammer": [
		{"tier": 1, "item": "tool_simple_hammer", "name_ar": "مطرقة بسيطة", "speed": 1.0},
		{"tier": 2, "item": "tool_iron_hammer", "name_ar": "مطرقة حديدية", "speed": 1.3},
		{"tier": 3, "item": "tool_void_hammer", "name_ar": "مطرقة الفراغ", "speed": 1.7}],
	"pot": [
		{"tier": 1, "item": "tool_simple_pot", "name_ar": "قدر بسيط", "speed": 1.0},
		{"tier": 2, "item": "tool_iron_pot", "name_ar": "قدر حديدي", "speed": 1.3},
		{"tier": 3, "item": "tool_void_pot", "name_ar": "قدر الفراغ", "speed": 1.7}],
}
const TOOL_SKILL_FAMILY := {"mining": "pickaxe", "woodcutting": "axe",
	"fishing": "rod", "smithing": "hammer", "carving": "hammer", "cooking": "pot"}

func tool_family_for_skill(skill: String) -> String:
	return String(TOOL_SKILL_FAMILY.get(skill, ""))

func best_tool_tier(family: String) -> int:
	var best := 0
	for d in TOOL_DEFS.get(family, []):
		if count(String(d["item"])) > 0:
			best = maxi(best, int(d["tier"]))
	return best

func tool_speed_mult(family: String) -> float:
	var tier := best_tool_tier(family)
	if tier <= 0:
		return 1.0
	return float(TOOL_DEFS[family][tier - 1]["speed"])

func can_gather(skill: String, node_tier: int) -> bool:
	var family := tool_family_for_skill(skill)
	if family == "":
		return true
	return best_tool_tier(family) >= node_tier

func tool_name_ar(family: String, tier: int) -> String:
	if not TOOL_DEFS.has(family) or tier < 1 or tier > 3:
		return ""
	return String(TOOL_DEFS[family][tier - 1]["name_ar"])

# One visible unlock every 5 levels per skill (5..60): perk tier, node tier,
# recipe or tool access, shown on the skills screen as the next unlock.
const SKILL_UNLOCK_TITLES := {
	"melee": ["مزية القتال الأولى", "ضربة حديد أثقل", "وصفة سلاح المنطقة", "مزية النزيف والصعقة", "تفادٍ أسرع", "وصفة سلاح النخبة", "مزية الضربة القاضية", "ثبات أمام الزعماء", "وصفة سلاح الفراغ", "مزية كسر الدرع", "هيبة المقاتل", "مزية سيد القتال"],
	"magic": ["مزية الجمر الأعمق", "كتاب ظلّ أقوى", "وصفة عصا العنصر", "مزية اللهب السريع", "كتاب صهد", "وصفة عصا الصقيع", "مزية الحالة العميقة", "كتاب برق", "وصفة عصا الفراغ", "مزية انفجار العنصر", "كتاب فراغ", "مزية سيد العناصر"],
	"mining": ["مزية عين الصخر", "عقد من الدرجة الثانية", "وصفة سبائك المنطقة", "معول حديدي أسرع", "خام صقيعي", "وصفة درع المنطقة", "مزية الضربة السريعة", "عقد من الدرجة الثالثة", "خام عاصفة وفراغ", "معول فراغ أسرع", "رماد البوار", "مزية سيد المناجم"],
	"woodcutting": ["مزية الفأس الخفيفة", "أشجار من الدرجة الثانية", "وصفة قوس خشب الظلّ", "فأس حديدية أسرع", "صنوبر صقيعي", "وصفة درع المنطقة", "مزية الحطّاب", "أشجار من الدرجة الثالثة", "خشب غارق وعدم", "فأس فراغ أسرع", "حرير قصب نادر", "مزية سيد الغابة"],
	"fishing": ["مزية صبر الماء", "سمك دخان أكثر", "وصفة طعام سمك", "صنّارة نحاسية أسرع", "سمك نحاس وسراب", "وصفة سمك مملّح", "مزية اليد الخفيفة", "سمك جليد وبرق", "سمك الحجاب", "صنّارة فراغ أسرع", "سمكة الذكرى أقرب", "مزية سيد البرك"],
	"smithing": ["مزية الاقتصاد", "ترقية سلاح +٢", "وصفة درع الجسر", "مطرقة حديدية أسرع", "سبائك منطقة الصقيع", "وصفة درع الصقيع", "مزية الحافة الحادة", "ترقية سلاح +٤", "وصفة نصل الفراغ", "مطرقة فراغ أسرع", "مسمار الختم", "مزية سيد الحدّادين"],
	"carving": ["مزية اليد الدقيقة", "أعشاب وفطر مضيء", "وصفة ترياق", "مطرقة نحت أسرع", "بلّورات جليد", "وصفة عدسة سراب", "مزية عين الخشب", "بلّور مرايا", "مواد فراغ دقيقة", "مطرقة فراغ للنحت", "خيط فراغ", "مزية سيد النحت"],
	"cooking": ["مزية النار الهادئة", "سمك مشوي أقوى", "وصفة تمر محشو", "قدر حديدي أسرع", "حساء صقيعي", "وصفة سمك مملّح", "مزية الطبّاخ السريع", "سمك برق مشوي", "طعام الحجاب", "قدر فراغ أسرع", "جرعة رماد البوار", "مزية سيد المطبخ"],
	"spellbinding": ["مزية النسج المحكم", "كتب ظلّ", "وصفة كتاب سمّ", "خيط رفيع: مواد أقل", "كتب صهد", "وصفة كتاب صقيع", "مزية صفحات كثيرة", "كتب برق", "وصفة كتاب فراغ", "نسج فراغ محكم", "صفحة همس", "مزية سيد النسج"],
}
const SKILL_UNLOCK_KINDS := ["perk", "node", "recipe", "tool", "node", "recipe", "perk", "node", "recipe", "tool", "node", "perk"]
const SKILL_UNLOCK_DESC := {
	"perk": "اختر مزية جديدة من شاشة المهارات عند بلوغ هذا المستوى.",
	"node": "عقد جمع أو مواد جديدة تصبح في متناولك بهذه المهارة.",
	"recipe": "وصفة صنع جديدة تفتح في هذه المهارة.",
	"tool": "أداة أعلى درجة تصبح متاحة: جمع أسرع وعقد أعلى درجة.",
}
const SKILL_UNLOCKS := SKILL_UNLOCK_TITLES

func skill_unlock(skill: String, lvl: int) -> Dictionary:
	if lvl < 5 or lvl > SKILL_CAP or lvl % 5 != 0 or not SKILL_UNLOCK_TITLES.has(skill):
		return {}
	var i := lvl / 5 - 1
	var kind: String = SKILL_UNLOCK_KINDS[i]
	return {"skill": skill, "level": lvl, "kind": kind,
		"title_ar": String(SKILL_UNLOCK_TITLES[skill][i]),
		"desc_ar": String(SKILL_UNLOCK_DESC[kind])}

func next_skill_unlock(skill: String) -> Dictionary:
	var lvl := skill_level(skill)
	for step in range(5, SKILL_CAP + 1, 5):
		if lvl < step:
			return skill_unlock(skill, step)
	return skill_unlock(skill, SKILL_CAP)

func perk_points(skill: String) -> int:
	var pts := 0
	var levels: Array = [5, 15, 30, 45, 60] if skill == "magic" else [5, 10, 15, 20, 25, 30, 40, 50, 60]
	for lvl in levels:
		if skill_level(skill) >= lvl and not perks.has("%s:%d" % [skill, lvl]):
			pts += 1
	return pts

func to_dict() -> Dictionary:
	return {
		"level": level, "hero_name": hero_name, "skill_xp": skill_xp, "inventory": inventory,
		"equipped_weapon": equipped_weapon, "hero_hp": hero_hp,
		"equipped_armor": equipped_armor, "equipped_helm": equipped_helm,
		"equipped_boots": equipped_boots, "equipped_trinket": equipped_trinket,
		"ash_pile_seals": ash_pile_seals,
		"ash_pile_pos": [ash_pile_pos.x, ash_pile_pos.y],
		"defeated_bosses": defeated_bosses, "seal_shards": seal_shards,
		"endgame_path": endgame_path, "rebirth_cycle": rebirth_cycle,
		"second_map_unlocked": second_map_unlocked,
		"player_pos": [player_pos.x, player_pos.y],
		"bank": bank, "bank_slots": bank_slots, "board": board,
		"lit_shrines": lit_shrines, "last_shrine": last_shrine,
		"upgrades": upgrades, "upgrade_fails": upgrade_fails, "perks": perks, "recipes": recipes,
		"hotbar": hotbar, "boss_echo_ready": boss_echo_ready, "kills": kills, "ra_echo_ready": ra_echo_ready, "rb_echo_ready": rb_echo_ready, "rc_echo_ready": rc_echo_ready,
		"first_choice_title": first_choice_title, "resealed": resealed,
		"equipped_tome": equipped_tome, "mx_discovered": mx_discovered,
		"mx_secret_loot": mx_secret_loot,
		"sockets": sockets, "enchantments": enchantments, "tower_best_floor": tower_best_floor,
		"tower_clears": tower_clears, "tower_smith_last_used": tower_smith_last_used,
		"tower_title": tower_title, "tower_map_pity": tower_map_pity,
		"pets_owned": pets_owned, "active_pet": active_pet, "pet_loyalty": pet_loyalty,
		"mounts_owned": mounts_owned, "active_mount": active_mount,
		"cosmetics_owned": cosmetics_owned, "equipped_cosmetic": equipped_cosmetic,
		"equipped_title": equipped_title, "lantern_color": lantern_color,
		"mx2_discovered": mx2_discovered, "mx2_secret_loot": mx2_secret_loot,
		"mx2_dungeon_clears": mx2_dungeon_clears, "mx2_warden_echo_ready": mx2_warden_echo_ready,
		"mx2_town_rep": mx2_town_rep, "ev_cooldowns": ev_cooldowns, "ev_seen": ev_seen,
		"ev_flags": ev_flags, "ev_puzzle_xp": ev_puzzle_xp, "day_time": day_time,
		"lw_mercy": lw_mercy, "lw_awe": lw_awe, "lw_rumors": lw_rumors, "lw_npc_memory": lw_npc_memory,
		"col_seen": col_seen, "boss_log": boss_log, "tower_mods_done": tower_mods_done,
		"daily_date": daily_date, "daily_goals": daily_goals, "daily_done_total": daily_done_total,
		"hero_stats": hero_stats, "stat_points": stat_points, "hero_level_seen": hero_level_seen, "respec_count": respec_count,
		"lair_opened": lair_opened, "lair_discovered": lair_discovered, "lair_side_looted": lair_side_looted,
		"boss_lore_seen": boss_lore_seen, "pet_pity": pet_pity, "lair_key_pity": lair_key_pity,
		"visited_regions": visited_regions, "crafted_once": crafted_once,
		"map_revealed": map_revealed, "map_pins": map_pins, "achievements_unlocked": achievements_unlocked,
	}

func from_dict(d: Dictionary) -> void:
	level = clampi(int(d.get("level", 1)), 1, SKILL_CAP)
	hero_name = String(d.get("hero_name", "حَدّاد الرماد")).strip_edges().left(24) # additive; old saves -> default smith name
	if hero_name == "":
		hero_name = "حَدّاد الرماد"
	if d.get("skill_xp") is Dictionary:
		for k in d["skill_xp"]:
			if skill_xp.has(String(k)):
				skill_xp[String(k)] = clampi(int(d["skill_xp"][k]), 0, xp_total_for_level(SKILL_CAP))
	var inv: Dictionary = d.get("inventory", {}) if d.get("inventory") is Dictionary else {}
	for k in inv:
		var id := _id(String(k))
		if SEAL_VALUES.has(id) and id != "seal_fals":
			inventory["seal_fals"] = clampi(seal_total() + int(inv[k]) * int(SEAL_VALUES[id]), 0, 999999)
		elif inventory.has(id):
			inventory[id] = clampi(int(inventory.get(id, 0)) + int(inv[k]), 0, 999999)
	if count("wpn_cold_hammer") <= 0:
		inventory["wpn_cold_hammer"] = 1
	if count("wpn_darkwood_bow") > 0 and not inv.has("ammo_arrow"): # K07 old saves keep bow + starter arrows
		inventory["ammo_arrow"] = 20
	equipped_weapon = String(d.get("equipped_weapon", "wpn_cold_hammer"))
	if not equipped_weapon.begins_with("wpn_") or count(equipped_weapon) <= 0:
		equipped_weapon = "wpn_cold_hammer"
	# P1-1 gear migration: no equipped_* keys (old save) -> auto-equip best
	# owned per slot. Keys present -> validate slot/ownership, respect "".
	if d.has("equipped_armor") or d.has("equipped_helm") or d.has("equipped_boots") or d.has("equipped_trinket"):
		for slot in ["armor", "helm", "boots", "trinket"]:
			var gid := String(d.get("equipped_" + slot, ""))
			if gid != "" and gear_slot(gid) == slot and count(gid) > 0:
				equip_gear(gid)
			else:
				unequip_gear(slot)
	else:
		auto_equip_best_gear()
	# P1-6 migration: a hero saved at full OLD max HP (melee-only formula) loads
	# at full NEW max HP instead of e.g. 100/395 for a mage; hurt stays hurt.
	var saved_hp := int(d.get("hero_hp", max_hp()))
	var old_max_hp := 100 + 5 * (skill_level("melee") - 1)
	hero_hp = max_hp() if saved_hp >= old_max_hp else clampi(saved_hp, 1, max_hp())
	ash_pile_seals = clampi(int(d.get("ash_pile_seals", d.get("ash_pile_dinars", 0))), 0, 999999) # v2.5 migration
	var ap: Array = d.get("ash_pile_pos", [0, 0]) if d.get("ash_pile_pos") is Array else [0, 0]
	ash_pile_pos = Vector2(clampf(float(ap[0]) if ap.size() > 0 else 0.0, -8380.0, 9580.0), clampf(float(ap[1]) if ap.size() > 1 else 0.0, -5380.0, 5380.0))
	defeated_bosses = d.get("defeated_bosses", []) if d.get("defeated_bosses") is Array else []
	seal_shards = d.get("seal_shards", []) if d.get("seal_shards") is Array else []
	endgame_path = String(d.get("endgame_path", "NONE"))
	if endgame_path not in ["NONE", "STEADFAST", "FALLEN"]:
		endgame_path = "NONE"
	rebirth_cycle = clampi(int(d.get("rebirth_cycle", 0)), 0, 99)
	second_map_unlocked = bool(d.get("second_map_unlocked", false)) or endgame_path == "STEADFAST"
	var p: Array = d.get("player_pos", [SPAWN_POS.x, SPAWN_POS.y]) if d.get("player_pos") is Array else [SPAWN_POS.x, SPAWN_POS.y]
	player_pos = Vector2(clampf(float(p[0]) if p.size() > 0 else SPAWN_POS.x, -8380.0, 9580.0), clampf(float(p[1]) if p.size() > 1 else SPAWN_POS.y, -5380.0, 5380.0))
	if player_pos == Vector2(320, 360): # migrate pre-1.0.1 spawn hidden behind hub props
		player_pos = SPAWN_POS
	bank = {}
	if d.get("bank") is Dictionary:
		for k in d["bank"]:
			if inventory.has(_id(String(k))):
				bank[_id(String(k))] = clampi(int(bank.get(_id(String(k)), 0)) + int(d["bank"][k]), 0, 999999)
	bank_slots = clampi(int(d.get("bank_slots", 60)), 60, 120)
	board = d.get("board", []) if d.get("board") is Array else []
	for task in board: # v2.5: reward_dinars -> reward_seals (1:1 fals)
		if task is Dictionary and task.has("reward_dinars") and not task.has("reward_seals"):
			task["reward_seals"] = int(task["reward_dinars"])
			task.erase("reward_dinars")
	var valid_shrines := ["hub", "valley", "forest", "marsh", "desert", "heights", "ruins", "throne", "waste", "mx_valley_east", "mx_forest_east", "mx_marsh_south", "mx_desert_south", "mx_heights_north", "mx_ruins_south", "mx_throne_north", "mx_waste_deep", "tower", "mx2_nebula_west", "mx2_nebula_town", "mx2_nebula_deep", "mx2_salt_west", "mx2_salt_town", "mx2_salt_east", "mx2_reed_west", "mx2_reed_town", "mx2_reed_deep", "mx2_anvil_west", "mx2_anvil_town", "mx2_anvil_east", "mx2_canyon_west", "mx2_canyon_town", "mx2_canyon_east", "mx2_balcony_east", "mx2_balcony_outpost", "mx2_balcony_edge", "mx2_drowned_east", "mx2_drowned_town", "mx2_drowned_deep", "mx2_waste_mid", "mx2_waste_deep2"]
	lit_shrines = ["hub"]
	if d.get("lit_shrines") is Array:
		for sh in d["lit_shrines"]:
			if String(sh) in valid_shrines and not (String(sh) in lit_shrines):
				lit_shrines.append(String(sh))
	last_shrine = String(d.get("last_shrine", "hub"))
	if last_shrine not in valid_shrines:
		last_shrine = "hub"
	upgrades = {}
	if d.get("upgrades") is Dictionary:
		for k in d["upgrades"]:
			upgrades[String(k)] = clampi(int(d["upgrades"][k]), 0, 10)
	upgrade_fails = d.get("upgrade_fails", {}) if d.get("upgrade_fails") is Dictionary else {}
	perks = d.get("perks", {}) if d.get("perks") is Dictionary else {}
	recipes = d.get("recipes", []) if d.get("recipes") is Array else []
	hotbar = d.get("hotbar", hotbar) if d.get("hotbar") is Array else hotbar
	boss_echo_ready = bool(d.get("boss_echo_ready", false))
	kills = {}
	if d.get("kills") is Dictionary:
		for k in d["kills"]:
			kills[String(k)] = clampi(int(d["kills"][k]), 0, 999999)
	ra_echo_ready = d.get("ra_echo_ready", {}) if d.get("ra_echo_ready") is Dictionary else {}
	rb_echo_ready = d.get("rb_echo_ready", {}) if d.get("rb_echo_ready") is Dictionary else {}
	rc_echo_ready = d.get("rc_echo_ready", {}) if d.get("rc_echo_ready") is Dictionary else {}
	first_choice_title = String(d.get("first_choice_title", ""))
	resealed = bool(d.get("resealed", false))
	# v7 migration: unknown/corrupt tome -> tome_ember; mx lists sanitized strings
	equipped_tome = String(d.get("equipped_tome", "tome_ember"))
	if equipped_tome not in ["tome_ash", "tome_ember", "tome_shadow", "tome_poison", "tome_heat", "tome_frost", "tome_lightning", "tome_void"]:
		equipped_tome = "tome_ember"
	mx_discovered = []
	if d.get("mx_discovered") is Array:
		for v in d["mx_discovered"]:
			if String(v) != "" and not (String(v) in mx_discovered):
				mx_discovered.append(String(v))
	mx_secret_loot = []
	if d.get("mx_secret_loot") is Array:
		for v in d["mx_secret_loot"]:
			if String(v) != "" and not (String(v) in mx_secret_loot):
				mx_secret_loot.append(String(v))
	# v8 migration/sanitize: tower, sockets, pets, mounts, cosmetics (unknown ids dropped)
	sockets = {}
	if d.get("sockets") is Dictionary:
		for k in d["sockets"]:
			var gem := String(d["sockets"][k])
			if gem in ["gem_ember", "gem_shadow", "gem_copper", "gem_mirage", "gem_frost", "gem_storm", "gem_void"]:
				sockets[String(k)] = gem
	enchantments = {}
	if d.get("enchantments") is Dictionary:
		for k in d["enchantments"]:
			var e: Dictionary = d["enchantments"][k] if d["enchantments"][k] is Dictionary else {}
			if String(e.get("stat","")) in ENCHANT_STATS and String(e.get("rarity","")) in ["common","rare","legendary"]:
				enchantments[String(k)] = {"stat": String(e["stat"]), "rarity": String(e["rarity"]), "value": clampi(int(e.get("value",0)),0,40)}
	tower_best_floor = clampi(int(d.get("tower_best_floor", 0)), 0, 9)
	tower_clears = clampi(int(d.get("tower_clears", 0)), 0, 99999)
	tower_smith_last_used = maxi(0, int(d.get("tower_smith_last_used", 0)))
	tower_title = bool(d.get("tower_title", false))
	tower_map_pity = clampi(int(d.get("tower_map_pity", 0)), 0, 2)
	pets_owned = []
	if d.get("pets_owned") is Array:
		for v in d["pets_owned"]:
			if String(v) in PET_IDS and not (String(v) in pets_owned):
				pets_owned.append(String(v))
	active_pet = String(d.get("active_pet", ""))
	if active_pet not in pets_owned:
		active_pet = ""
	pet_loyalty = {}
	if d.get("pet_loyalty") is Dictionary:
		for k in d["pet_loyalty"]:
			if String(k) in pets_owned:
				pet_loyalty[String(k)] = clampi(int(d["pet_loyalty"][k]), 0, 500)
	mounts_owned = []
	if d.get("mounts_owned") is Array:
		for v in d["mounts_owned"]:
			if String(v) in ["mount_ash_horse", "mount_bone_camel", "mount_iron_wolf", "mount_marsh_frog"] and not (String(v) in mounts_owned):
				mounts_owned.append(String(v))
	active_mount = String(d.get("active_mount", ""))
	if active_mount not in mounts_owned:
		active_mount = ""
	cosmetics_owned = []
	if d.get("cosmetics_owned") is Array:
		for v in d["cosmetics_owned"]:
			if String(v) != "" and not (String(v) in cosmetics_owned):
				cosmetics_owned.append(String(v))
	equipped_cosmetic = String(d.get("equipped_cosmetic", ""))
	if equipped_cosmetic not in cosmetics_owned:
		equipped_cosmetic = ""
	equipped_title = String(d.get("equipped_title", ""))
	lantern_color = String(d.get("lantern_color", ""))
	# v9 migration/sanitize: East, events, day/night (unknown ids dropped/clamped)
	mx2_discovered = []
	if d.get("mx2_discovered") is Array:
		for v in d["mx2_discovered"]:
			if String(v).begins_with("mx2_") and not (String(v) in mx2_discovered):
				mx2_discovered.append(String(v))
	mx2_secret_loot = []
	if d.get("mx2_secret_loot") is Array:
		for v in d["mx2_secret_loot"]:
			if String(v).begins_with("mx2_secret_") and not (String(v) in mx2_secret_loot):
				mx2_secret_loot.append(String(v))
	mx2_dungeon_clears = {}
	if d.get("mx2_dungeon_clears") is Dictionary:
		for k in d["mx2_dungeon_clears"]:
			if String(k) in ["mirror_cave", "salt_mine", "diver_grotto", "foundry_heart", "contract_cellar", "seat_vault", "tide_archive", "root_cave"]:
				mx2_dungeon_clears[String(k)] = clampi(int(d["mx2_dungeon_clears"][k]), 0, 99999)
	mx2_warden_echo_ready = {}
	if d.get("mx2_warden_echo_ready") is Dictionary:
		for k in d["mx2_warden_echo_ready"]:
			if String(k) in ["nebula", "salt", "reed", "anvil", "canyon", "balcony", "drowned", "waste_deep"]:
				mx2_warden_echo_ready[String(k)] = bool(d["mx2_warden_echo_ready"][k])
	mx2_town_rep = {}
	if d.get("mx2_town_rep") is Dictionary:
		for k in d["mx2_town_rep"]:
			if String(k) in ["lantern_town", "salt_market", "reed_port", "mine_village", "well_town", "balcony_outpost", "tide_town"]:
				mx2_town_rep[String(k)] = clampi(int(d["mx2_town_rep"][k]), 0, 99999)
	ev_cooldowns = {}
	if d.get("ev_cooldowns") is Dictionary:
		for k in d["ev_cooldowns"]:
			if String(k) in ["whisper_ambush", "caravan", "veil_meteor", "wounded_traveler", "veil_tear", "puzzle_shrine", "honor_duel", "treasure_guardian", "monster_migration", "lost_pet", "weather_surge", "secret_seller"]:
				ev_cooldowns[String(k)] = maxi(0, int(d["ev_cooldowns"][k]))
	ev_seen = {}
	if d.get("ev_seen") is Dictionary:
		for k in d["ev_seen"]:
			if String(k) in ["whisper_ambush", "caravan", "veil_meteor", "wounded_traveler", "veil_tear", "puzzle_shrine", "honor_duel", "treasure_guardian", "monster_migration", "lost_pet", "weather_surge", "secret_seller"]:
				ev_seen[String(k)] = clampi(int(d["ev_seen"][k]), 0, 99999)
	ev_flags = {}
	if d.get("ev_flags") is Dictionary:
		for k in d["ev_flags"]:
			if String(k) != "":
				ev_flags[String(k)] = bool(d["ev_flags"][k])
	ev_puzzle_xp = {}
	if d.get("ev_puzzle_xp") is Dictionary:
		for k in d["ev_puzzle_xp"]:
			ev_puzzle_xp[String(k)] = clampi(int(d["ev_puzzle_xp"][k]), 0, 3)
	day_time = clampf(float(d.get("day_time", 17.6)), 0.0, 23.999) # v2.5 perpetual dusk default
	lw_mercy = clampi(int(d.get("lw_mercy", 0)), -100, 100)
	lw_awe = clampi(int(d.get("lw_awe", 0)), -100, 100)
	lw_rumors = {}
	if d.get("lw_rumors") is Dictionary:
		for k in d["lw_rumors"]:
			if String(k) in ["kind", "robbed", "feared", "whispered"]:
				lw_rumors[String(k)] = clampi(int(d["lw_rumors"][k]), 0, 99999)
	lw_npc_memory = {}
	if d.get("lw_npc_memory") is Dictionary:
		for k in d["lw_npc_memory"]:
			if String(k) != "":
				lw_npc_memory[String(k)] = clampi(int(d["lw_npc_memory"][k]), 0, 99999)
	# P2-7 replay goals sanitize (unknown/corrupt entries dropped)
	col_seen = {}
	if d.get("col_seen") is Dictionary:
		for k in d["col_seen"]:
			var ck := String(k)
			if ck.begins_with("mob:") or ck.begins_with("fish:") or ck.begins_with("pet:") or ck.begins_with("bossdrop:"):
				col_seen[ck] = clampi(int(d["col_seen"][k]), 0, 999999)
	boss_log = {}
	if d.get("boss_log") is Dictionary:
		for k in d["boss_log"]:
			var entry: Dictionary = d["boss_log"][k] if d["boss_log"][k] is Dictionary else {}
			var drops: Array = []
			if entry.get("drops") is Array:
				for v in entry["drops"]:
					if String(v) != "" and not (String(v) in drops):
						drops.append(String(v))
			boss_log[String(k)] = {"kills": clampi(int(entry.get("kills", 0)), 0, 99999),
				"best_sec": clampf(float(entry.get("best_sec", 0.0)), 0.0, 86400.0), "drops": drops}
	achievements_unlocked = []
	if d.get("achievements_unlocked") is Array:
		var _valid := {}
		for _def in ACHIEVEMENT_DEFS: _valid[String(_def["id"])] = true
		for v in d["achievements_unlocked"]:
			if _valid.has(String(v)) and not (String(v) in achievements_unlocked): achievements_unlocked.append(String(v))
	tower_mods_done = []
	if d.get("tower_mods_done") is Array:
		for v in d["tower_mods_done"]:
			if String(v) != "" and not (String(v) in tower_mods_done):
				tower_mods_done.append(String(v))
	daily_date = String(d.get("daily_date", "")).left(10)
	daily_goals = []
	if d.get("daily_goals") is Array:
		for g in d["daily_goals"]:
			if g is Dictionary and String(g.get("id", "")) != "":
				daily_goals.append({"id": String(g["id"]), "kind": String(g.get("kind", "")),
					"target": String(g.get("target", "")), "need": clampi(int(g.get("need", 1)), 1, 9999),
					"have": clampi(int(g.get("have", 0)), 0, 9999),
					"reward": clampi(int(g.get("reward", 0)), 0, 99999),
					"claimed": bool(g.get("claimed", false)), "text_ar": String(g.get("text_ar", ""))})
	daily_done_total = clampi(int(d.get("daily_done_total", 0)), 0, 99999)
	# v11 sanitize/migrate
	hero_stats = {"strength": 0, "marksmanship": 0, "spirit": 0, "vitality": 0, "agility": 0, "fortune": 0}
	if d.get("hero_stats") is Dictionary:
		for k in STAT_CAPS:
			hero_stats[k] = clampi(int(d["hero_stats"].get(k, 0)), 0, int(STAT_CAPS[k]))
	var spent := 0
	for k in STAT_CAPS: spent += int(hero_stats[k])
	if d.has("stat_points"):
		stat_points = clampi(int(d.get("stat_points", 0)), 0, 999)
		hero_level_seen = clampi(int(d.get("hero_level_seen", hero_level())), 1, SKILL_CAP)
	else:
		# v10 -> v11: grant points for current hero level, minus already spent
		stat_points = maxi(0, (hero_level() - 1) * 3 - spent)
		hero_level_seen = hero_level()
	respec_count = clampi(int(d.get("respec_count", 0)), 0, 99999)
	for field in ["lair_opened", "lair_discovered", "lair_side_looted", "boss_lore_seen", "visited_regions", "crafted_once"]:
		var arr: Array = []
		if d.get(field) is Array:
			for v in d[field]:
				if String(v) != "" and not (String(v) in arr): arr.append(String(v))
		set(field, arr)
	# W03 fog/pins load; missing key on a progressed save = seed, don't lose map
	map_revealed = []
	if d.get("map_revealed") is Array:
		for v in d["map_revealed"]:
			var idx := clampi(int(v), 0, 36 * 24 - 1)
			if not (idx in map_revealed): map_revealed.append(idx)
	elif not visited_regions.is_empty() or lit_shrines.size() > 1:
		w03_needs_seed = true
	map_pins = []
	if d.get("map_pins") is Array:
		for v in d["map_pins"]:
			if v is Array and v.size() >= 2 and map_pins.size() < 5:
				map_pins.append([clampf(float(v[0]), -8400.0, 9600.0), clampf(float(v[1]), -5400.0, 5400.0), clampi(int(v[2]) if v.size() > 2 else 0, 0, 2)])
	pet_pity = {}
	if d.get("pet_pity") is Dictionary:
		for k in d["pet_pity"]: pet_pity[String(k)] = clampi(int(d["pet_pity"][k]), 0, 99999)
	lair_key_pity = {}
	if d.get("lair_key_pity") is Dictionary:
		for k in d["lair_key_pity"]: lair_key_pity[String(k)] = clampi(int(d["lair_key_pity"][k]), 0, 99999)
	hero_hp = clampi(hero_hp, 1, max_hp())
	# --- VS migration (appended fields; called from from_dict tail via _vs_from) ---
