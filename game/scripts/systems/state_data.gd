extends Node2D

## Beyond the Veil — all const/var declarations (shared state).
## P3-5 module split: part of one inheritance chain (state_data -> ... -> save_title_flow -> main.gd).
## Shared state lives in state_data.gd; callees are always in this or an earlier file.



## Beyond the Veil — Cycle 1 quality slice (Amine+designers+Nour)
## Hajar audit fixes: title/settings/autosave/camera/collision/touch/icons/music.
## Palette per cycle1-style.md; numbers per cycle1-design.md.
## Controls: WASD/arrows, hold Space/J attack, Shift/K dodge, L heavy (meter
## full), E interact/harvest (hold), C craft at anvil, Q swap weapon,
## Esc pause/settings, F5 save, F9 load. Touch: thumbstick + buttons.

const SAVE_PATH := "user://save.json"

const SETTINGS_PATH := "user://settings.json"

const AUTOSAVE_INTERVAL := 30.0

const SAVE_BACKUP_PATH := "user://save_backup.json"

const SAVE_VERSION := 11 # hero_name additive in v10 (old saves -> default smith name; no bump needed)

const WORLD := Rect2(-8400, -5400, 18000, 10800) # map-expansion-2 full; old coords unchanged

const HUB_X := 800.0

const HERO_SPEED := 155.0 # playtest: traversal vs 18000px world

const SWING_TIME := 0.60

const ATTACK_ARC_DEG := 110.0

const DODGE_TIME := 0.28

const DODGE_SPEED := 320.0

const DODGE_COOLDOWN := 0.90

const INTERACT_RANGE := 72.0

const RECIPE := {"mat_cold_iron_ore": 3, "mat_ash_wood": 1, "output": "wpn_cold_sword", "xp": 25}

const WEAPONS := {
	"wpn_cold_hammer": {"name_ar": "مطرقة الحديد البارد", "name_en": "Cold-Iron Hammer", "type": "blunt", "dmg": 8, "acc": 0, "reach": 44.0, "buildup": 25},
	"wpn_cold_sword": {"name_ar": "سيف الحديد البارد", "name_en": "Cold-Iron Sword", "type": "slashing", "dmg": 11, "acc": 2, "reach": 44.0, "buildup": 20},
	"wpn_ash_spear": {"name_ar": "رمح خشب الرماد", "name_en": "Ash-Wood Spear", "type": "piercing", "dmg": 9, "acc": 4, "reach": 56.0, "buildup": 15},
	"wpn_darkwood_bow": {"name_ar": "قوس خشب الظلّ", "name_en": "Shadow-Wood Bow", "type": "piercing", "dmg": 17, "acc": 6, "reach": 340.0, "buildup": 25, "ranged": true, "range": 340.0, "ammo": "ammo_arrow"},
	"wpn_reed_bow": {"name_ar": "قوس القصب المملّح", "name_en": "Salted Reed Bow", "type": "piercing", "dmg": 26, "acc": 8, "reach": 350.0, "buildup": 30, "ranged": true, "range": 350.0, "ammo": "ammo_arrow"},
	"wpn_sandglass_bow": {"name_ar": "قوس زجاج الرمل", "name_en": "Sandglass Bow", "type": "piercing", "dmg": 38, "acc": 10, "reach": 360.0, "buildup": 35, "ranged": true, "range": 360.0, "ammo": "ammo_arrow"},
	"wpn_frost_bow": {"name_ar": "قوس الصقيع الحديدي", "name_en": "Frost-Iron Bow", "type": "piercing", "dmg": 50, "acc": 12, "reach": 370.0, "buildup": 40, "ranged": true, "range": 370.0, "ammo": "ammo_arrow"},
	"wpn_void_bow": {"name_ar": "قوس الفراغ", "name_en": "Void Bow", "type": "piercing", "dmg": 62, "acc": 14, "reach": 380.0, "buildup": 50, "ranged": true, "range": 380.0, "ammo": "ammo_arrow"},
	"wpn_diver_spear": {"name_ar": "رمح الغوّاص", "name_en": "Diver's Spear", "type": "piercing", "dmg": 23, "acc": 7, "reach": 64.0, "buildup": 30},
	"wpn_crossing_hammer": {"name_ar": "مطرقة العبور", "name_en": "Crossing Hammer", "type": "blunt", "dmg": 15, "acc": 3, "reach": 48.0, "buildup": 35},
	"wpn_shadow_dagger": {"name_ar": "خنجر الظلّ", "name_en": "Shadow Dagger", "type": "piercing", "dmg": 26, "acc": 9, "reach": 46.0, "buildup": 35},
	"wpn_sandglass_sword": {"name_ar": "سيف زجاج رملي", "name_en": "Sandglass Sword", "type": "slashing", "dmg": 30, "acc": 6, "reach": 50.0, "buildup": 35},
	"wpn_mirage_spear": {"name_ar": "رمح السراب", "name_en": "Mirage Spear", "type": "piercing", "dmg": 36, "acc": 10, "reach": 68.0, "buildup": 40},
	"wpn_frost_hammer": {"name_ar": "مطرقة حديد صقيعي", "name_en": "Frost-Iron Hammer", "type": "blunt", "dmg": 38, "acc": 5, "reach": 52.0, "buildup": 45},
	"wpn_builder_hammer": {"name_ar": "مطرقة البنّاء", "name_en": "Builder's Hammer", "type": "blunt", "dmg": 46, "acc": 7, "reach": 56.0, "buildup": 55},
	"wpn_storm_sword": {"name_ar": "سيف العاصفة", "name_en": "Storm Sword", "type": "slashing", "dmg": 44, "acc": 8, "reach": 54.0, "buildup": 45},
	"wpn_storm_pen": {"name_ar": "قلم العاصفة", "name_en": "Storm Pen", "type": "piercing", "dmg": 48, "acc": 12, "reach": 62.0, "buildup": 50},
	"wpn_judge_hammer": {"name_ar": "مطرقة القاضي", "name_en": "Judge's Hammer", "type": "blunt", "dmg": 52, "acc": 6, "reach": 56.0, "buildup": 45},
	"wpn_void_blade": {"name_ar": "نصل الفراغ", "name_en": "Void Blade", "type": "slashing", "dmg": 56, "acc": 10, "reach": 58.0, "buildup": 55},
	# v1.1 staves: type magic, tomes are fuel (staff-system.md)
	"wpn_staff_ash": {"name_ar": "عصا الرماد", "name_en": "Ash Staff", "type": "magic", "dmg": 7, "acc": 2, "reach": 300.0, "buildup": 0, "element": "ash", "save_chance": 0.10, "cast_time": 0.90, "range": 300.0, "magic_lv": 1},
	"wpn_staff_ember": {"name_ar": "عصا الجمر", "name_en": "Ember Staff", "type": "magic", "dmg": 8, "acc": 3, "reach": 310.0, "buildup": 25, "element": "ember", "save_chance": 0.15, "cast_time": 0.90, "range": 310.0, "magic_lv": 5},
	"wpn_staff_shadow": {"name_ar": "عصا الظلّ", "name_en": "Shadow Staff", "type": "magic", "dmg": 12, "acc": 5, "reach": 320.0, "buildup": 30, "element": "shadow", "save_chance": 0.20, "cast_time": 0.85, "range": 320.0, "magic_lv": 12},
	"wpn_staff_poison": {"name_ar": "عصا السمّ", "name_en": "Poison Staff", "type": "magic", "dmg": 15, "acc": 5, "reach": 320.0, "buildup": 35, "element": "poison", "save_chance": 0.20, "cast_time": 0.85, "range": 320.0, "magic_lv": 20},
	"wpn_staff_heat": {"name_ar": "عصا الصهد", "name_en": "Heat Staff", "type": "magic", "dmg": 19, "acc": 6, "reach": 330.0, "buildup": 35, "element": "heat", "save_chance": 0.25, "cast_time": 0.80, "range": 330.0, "magic_lv": 30},
	"wpn_staff_frost": {"name_ar": "عصا الصقيع", "name_en": "Frost Staff", "type": "magic", "dmg": 23, "acc": 7, "reach": 330.0, "buildup": 40, "element": "frost", "save_chance": 0.25, "cast_time": 0.80, "range": 330.0, "magic_lv": 40},
	"wpn_staff_lightning": {"name_ar": "عصا البرق", "name_en": "Lightning Staff", "type": "magic", "dmg": 27, "acc": 9, "reach": 340.0, "buildup": 40, "element": "lightning", "save_chance": 0.30, "cast_time": 0.75, "range": 340.0, "magic_lv": 50},
	"wpn_staff_void": {"name_ar": "عصا الفراغ", "name_en": "Void Staff", "type": "magic", "dmg": 33, "acc": 11, "reach": 350.0, "buildup": 45, "element": "void", "save_chance": 0.35, "cast_time": 0.75, "range": 350.0, "magic_lv": 56},
	"wpn_staff_tower": {"name_ar": "عصا البرج", "name_en": "Tower Staff", "type": "magic", "dmg": 34, "acc": 11, "reach": 350.0, "buildup": 45, "element": "tower", "save_chance": 0.35, "cast_time": 0.72, "range": 350.0, "magic_lv": 50},
	"wpn_salt_sword": {"name_ar": "سيف الملح", "name_en": "Salt Sword", "type": "slashing", "dmg": 50, "acc": 9, "reach": 56.0, "buildup": 45},
	"wpn_reed_spear": {"name_ar": "رمح القصب", "name_en": "Reed Spear", "type": "piercing", "dmg": 52, "acc": 12, "reach": 68.0, "buildup": 45},
	"wpn_anvil_hammer": {"name_ar": "مطرقة السندان", "name_en": "Anvil Hammer", "type": "blunt", "dmg": 54, "acc": 8, "reach": 56.0, "buildup": 55},
	"wpn_well_quill": {"name_ar": "قلم الآبار", "name_en": "Well Quill", "type": "piercing", "dmg": 50, "acc": 14, "reach": 66.0, "buildup": 45},
	"wpn_tide_hammer": {"name_ar": "مطرقة المدّ", "name_en": "Tide Hammer", "type": "blunt", "dmg": 56, "acc": 9, "reach": 58.0, "buildup": 50},
	"wpn_heartroot_maul": {"name_ar": "هراوة قلب الجذر", "name_en": "Heartroot Maul", "type": "blunt", "dmg": 58, "acc": 8, "reach": 58.0, "buildup": 55, "signature": "rootheart"},
	"wpn_ruinroot_scythe": {"name_ar": "منجل جذر البوار", "name_en": "Waste-Root Scythe", "type": "slashing", "dmg": 60, "acc": 10, "reach": 62.0, "buildup": 50, "signature": "waste_deep"},
	"wpn_mirror_kingslayer": {"name_ar": "سيف المرآة القاتل", "name_en": "Mirror Kingslayer", "type": "slashing", "dmg": 62, "acc": 12, "reach": 58.0, "buildup": 50, "signature": "proud"},
	"wpn_ashgrip_greatsword": {"name_ar": "سيف قبضة الرماد العريض", "name_en": "Ashgrip Greatsword", "type": "slashing", "dmg": 64, "acc": 9, "reach": 64.0, "buildup": 55, "signature": "qabid"},
	"wpn_staff_root": {"name_ar": "عصا الجذر", "name_en": "Root Staff", "type": "magic", "dmg": 36, "acc": 12, "reach": 350.0, "buildup": 50, "element": "root", "save_chance": 0.40, "cast_time": 0.70, "range": 350.0, "magic_lv": 60},
}

const MONSTER_TYPES := {
	"crawler": {"name_ar": "عفريت الجمر", "hp": 45, "dmg": 6, "speed": 55.0, "acc": 8, "eva": 6, "def": 2, "aggro": 160.0, "respawn": 45.0, "xp": 12, "shield": 0, "color": Color("#E86A2C"), "size": Vector2(34, 30), "trick": "charger", "weak": {"weapon": "blunt", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثقيلة"}},
	"dancer": {"name_ar": "سِعلاة الدخان", "hp": 60, "dmg": 9, "speed": 85.0, "acc": 12, "eva": 11, "def": 4, "aggro": 200.0, "respawn": 60.0, "xp": 22, "shield": 0, "color": Color("#5A4A44"), "size": Vector2(30, 46), "trick": "ambusher", "weak": {"weapon": "slashing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات القاطعة"}},
	"blower": {"name_ar": "مارد الجمر", "hp": 85, "dmg": 13, "speed": 45.0, "acc": 11, "eva": 7, "def": 6, "aggro": 240.0, "respawn": 90.0, "xp": 45, "shield": 30, "color": Color("#7A2E22"), "size": Vector2(46, 54), "trick": "shielded", "weak": {"weapon": "blunt", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثقيلة"}},
	# RA forest Lv10-20 / marsh Lv20-30
	"ayn_alzill": {"name_ar": "غول الظلّ", "hp": 55, "dmg": 10, "speed": 95.0, "acc": 15, "eva": 14, "def": 4, "aggro": 260.0, "respawn": 60.0, "xp": 55, "shield": 0, "color": Color("#3B2E4F"), "size": Vector2(34, 40), "trick": "kiter", "weak": {"cond": "hero_in_light", "mult": 1.5, "hint_ar": "يضعف في ضوء المواقد"}},
	"nasij_saghir": {"name_ar": "ناسج صغير", "hp": 70, "dmg": 12, "speed": 70.0, "acc": 14, "eva": 10, "def": 6, "aggro": 230.0, "respawn": 70.0, "xp": 70, "shield": 0, "color": Color("#2E3B2E"), "size": Vector2(40, 36), "trick": "summoner", "weak": {"weapon": "slashing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات القاطعة"}},
	"difdaa_alatma": {"name_ar": "ضفدع العتمة", "hp": 85, "dmg": 14, "speed": 65.0, "acc": 14, "eva": 9, "def": 7, "aggro": 240.0, "respawn": 80.0, "xp": 85, "shield": 0, "color": Color("#3E5C3A"), "size": Vector2(42, 36), "trick": "poisoner", "weak": {"weapon": "piercing", "mult": 1.4, "hint_ar": "جلده الرخو تخترقه الضربات الثاقبة"}},
	"haris_alsitar": {"name_ar": "حارس الستار", "hp": 180, "dmg": 18, "speed": 100.0, "acc": 18, "eva": 15, "def": 10, "aggro": 300.0, "respawn": 180.0, "xp": 180, "shield": 40, "color": Color("#241E33"), "size": Vector2(36, 54), "trick": "shielded", "weak": {"weapon": "blunt", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثقيلة"}},
	"ghatis_saghir": {"name_ar": "غاطس صغير", "hp": 110, "dmg": 16, "speed": 85.0, "acc": 17, "eva": 12, "def": 8, "aggro": 260.0, "respawn": 70.0, "xp": 120, "shield": 0, "color": Color("#1F3A3D"), "size": Vector2(40, 40), "trick": "ambusher", "weak": {"cond": "telegraph", "mult": 1.5, "hint_ar": "اضربه حين يطفو قبل انقضاضه"}},
	"saratan_alnuhas": {"name_ar": "نسناس النحاس", "hp": 160, "dmg": 19, "speed": 48.0, "acc": 15, "eva": 6, "def": 16, "aggro": 230.0, "respawn": 90.0, "xp": 150, "shield": 0, "color": Color("#8A5A33"), "size": Vector2(52, 40), "trick": "charger", "weak": {"weapon": "blunt", "def": 4, "hint_ar": "درعه النحاسي يتشقق بالضربات الثقيلة"}},
	"sayyad_alqasab": {"name_ar": "صيّاد القصب", "hp": 130, "dmg": 18, "speed": 80.0, "acc": 19, "eva": 13, "def": 9, "aggro": 300.0, "respawn": 90.0, "xp": 160, "shield": 0, "color": Color("#5E7A4A"), "size": Vector2(34, 52), "trick": "kiter", "weak": {"weapon": "blunt", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثقيلة"}},
	"wahsh_altin": {"name_ar": "وحش الطين", "hp": 320, "dmg": 24, "speed": 52.0, "acc": 17, "eva": 7, "def": 14, "aggro": 300.0, "respawn": 240.0, "xp": 320, "shield": 60, "color": Color("#6B4A2F"), "size": Vector2(58, 58), "trick": "splitter", "weak": {"weapon": "slashing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات القاطعة"}},
	# RB desert Lv30-40 / heights Lv40-50
	"sand_crawler": {"name_ar": "زاحف الرمال", "hp": 180, "dmg": 22, "speed": 70.0, "acc": 20, "eva": 14, "def": 18, "aggro": 280.0, "respawn": 90.0, "xp": 95, "shield": 0, "color": Color("#D9B380"), "size": Vector2(48, 36), "trick": "ambusher", "weak": {"cond": "telegraph", "weapon": "blunt", "mult": 2.0, "hint_ar": "حطّم كومته بالضربات الثقيلة حين يظهر"}},
	"shade_thief": {"name_ar": "سارق الظلّ", "hp": 240, "dmg": 30, "speed": 115.0, "acc": 24, "eva": 26, "def": 22, "aggro": 320.0, "respawn": 120.0, "xp": 150, "shield": 0, "color": Color("#4A3A5E"), "size": Vector2(34, 52), "trick": "ambusher", "weak": {"cond": "hero_in_sun", "acc_bonus": 20, "hint_ar": "يُرى بوضوح خارج الظلّ"}},
	"heat_blower": {"name_ar": "نافخ الصهد", "hp": 320, "dmg": 28, "speed": 55.0, "acc": 22, "eva": 12, "def": 26, "aggro": 320.0, "respawn": 150.0, "xp": 220, "shield": 40, "color": Color("#C46A2C"), "size": Vector2(50, 58), "trick": "kiter", "weak": {"weapon": "slashing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات القاطعة"}},
	"bone_camel": {"name_ar": "جمل العظام", "hp": 900, "dmg": 36, "speed": 80.0, "acc": 23, "eva": 10, "def": 28, "aggro": 340.0, "respawn": 300.0, "xp": 600, "shield": 0, "color": Color("#EDE3C8"), "size": Vector2(72, 64), "trick": "charger", "weak": {"weapon": "piercing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثاقبة"}},
	"frost_wolf": {"name_ar": "ذئب الصقيع", "hp": 300, "dmg": 32, "speed": 125.0, "acc": 26, "eva": 24, "def": 28, "aggro": 340.0, "respawn": 120.0, "xp": 260, "shield": 0, "color": Color("#CFE3EC"), "size": Vector2(52, 42), "trick": "charger", "weak": {"weapon": "blunt", "mult": 1.3, "hint_ar": "عظامه الصقيعية تتحطم بالضربات الثقيلة"}},
	"foundry_guard": {"name_ar": "حارس المسبك", "hp": 520, "dmg": 38, "speed": 58.0, "acc": 25, "eva": 12, "def": 42, "aggro": 320.0, "respawn": 180.0, "xp": 380, "shield": 60, "color": Color("#3A4149"), "size": Vector2(54, 64), "trick": "shielded", "weak": {"cond": "away_from_vent", "def": 20, "hint_ar": "اسحبه بعيدًا عن فتحات الفرن"}},
	"ice_sculptor": {"name_ar": "نحّات الجليد", "hp": 420, "dmg": 34, "speed": 72.0, "acc": 27, "eva": 18, "def": 34, "aggro": 340.0, "respawn": 180.0, "xp": 340, "shield": 0, "color": Color("#5E8CA8"), "size": Vector2(42, 58), "trick": "kiter", "weak": {"weapon": "piercing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثاقبة"}},
	"iron_bear": {"name_ar": "دبّ الحديد", "hp": 820, "dmg": 46, "speed": 76.0, "acc": 26, "eva": 10, "def": 25, "aggro": 360.0, "respawn": 360.0, "xp": 900, "shield": 35, "color": Color("#4A4F57"), "size": Vector2(76, 70), "trick": "charger", "weak": {"weapon": "blunt", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثقيلة"}},
	# RC ruins Lv50-65 / throne Lv65+ / waste
	"shahid_alhibr": {"name_ar": "شاهد الحبر", "hp": 240, "dmg": 18, "speed": 90.0, "acc": 30, "eva": 14, "def": 10, "aggro": 340.0, "respawn": 90.0, "xp": 95, "shield": 0, "color": Color("#4A3A5E"), "size": Vector2(36, 52), "trick": "poisoner", "weak": {"weapon": "slashing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات القاطعة"}},
	"kalb_alahd": {"name_ar": "كلب العهد", "hp": 320, "dmg": 24, "speed": 115.0, "acc": 34, "eva": 10, "def": 12, "aggro": 340.0, "respawn": 90.0, "xp": 120, "shield": 0, "color": Color("#26313B"), "size": Vector2(52, 40), "trick": "charger", "weak": {"weapon": "piercing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثاقبة"}},
	"thuban_albarq": {"name_ar": "ثعبان البرق", "hp": 280, "dmg": 22, "speed": 105.0, "acc": 36, "eva": 18, "def": 8, "aggro": 340.0, "respawn": 90.0, "xp": 140, "shield": 0, "color": Color("#F2E28A"), "size": Vector2(48, 36), "trick": "kiter", "weak": {"weapon": "blunt", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثقيلة"}},
	"haris_alarchive": {"name_ar": "حارس الأرشيف", "hp": 520, "dmg": 30, "speed": 62.0, "acc": 38, "eva": 8, "def": 16, "aggro": 360.0, "respawn": 240.0, "xp": 260, "shield": 60, "color": Color("#1F4A4A"), "size": Vector2(54, 64), "trick": "shielded", "weak": {"weapon": "blunt", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثقيلة"}},
	"qadi_ghariq": {"name_ar": "القاضي الغارق", "hp": 900, "dmg": 38, "speed": 70.0, "acc": 40, "eva": 12, "def": 22, "aggro": 380.0, "respawn": 600.0, "xp": 800, "shield": 80, "color": Color("#26313B"), "size": Vector2(64, 72), "trick": "volley", "weak": {"weapon": "piercing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثاقبة"}},
	"zill_al_arsh": {"name_ar": "ظلّ العرش", "hp": 420, "dmg": 28, "speed": 100.0, "acc": 42, "eva": 20, "def": 18, "aggro": 360.0, "respawn": 120.0, "xp": 190, "shield": 0, "color": Color("#14161D"), "size": Vector2(36, 56), "trick": "ambusher", "weak": {"weapon": "blunt", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثقيلة"}},
	"haris_alfaragh": {"name_ar": "حارس الفراغ", "hp": 650, "dmg": 36, "speed": 66.0, "acc": 44, "eva": 12, "def": 26, "aggro": 380.0, "respawn": 240.0, "xp": 300, "shield": 120, "color": Color("#6A4A8C"), "size": Vector2(58, 68), "trick": "summoner", "weak": {"weapon": "slashing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات القاطعة"}},
	"hamsa_saghira": {"name_ar": "همسة صغيرة", "hp": 300, "dmg": 26, "speed": 95.0, "acc": 44, "eva": 22, "def": 14, "aggro": 360.0, "respawn": 120.0, "xp": 210, "shield": 0, "color": Color("#8C7AB8"), "size": Vector2(34, 48), "trick": "kiter", "weak": {"weapon": "piercing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثاقبة"}},
	"jidhr_jai": {"name_ar": "جذر جائع", "hp": 700, "dmg": 40, "speed": 72.0, "acc": 46, "eva": 10, "def": 28, "aggro": 380.0, "respawn": 240.0, "xp": 350, "shield": 0, "color": Color("#3A2E22"), "size": Vector2(64, 56), "trick": "splitter", "weak": {"weapon": "blunt", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثقيلة"}},
	"ramad_mashi": {"name_ar": "رماد ماشٍ", "hp": 550, "dmg": 36, "speed": 82.0, "acc": 44, "eva": 16, "def": 22, "aggro": 360.0, "respawn": 180.0, "xp": 300, "shield": 0, "color": Color("#8A8D93"), "size": Vector2(42, 58), "trick": "charger", "weak": {"weapon": "slashing", "mult": 1.25, "hint_ar": "يضعف أمام الضربات القاطعة"}},
	"haris_albawwar": {"name_ar": "حارس البوار", "hp": 1100, "dmg": 48, "speed": 74.0, "acc": 48, "eva": 14, "def": 34, "aggro": 400.0, "respawn": 420.0, "xp": 700, "shield": 100, "color": Color("#5A4A44"), "size": Vector2(68, 76), "trick": "shielded", "weak": {"weapon": "blunt", "mult": 1.25, "hint_ar": "يضعف أمام الضربات الثقيلة"}},
}

# F4 gathering grind: node XP scaled by region band; best node per gathering
# skill = 15-25 nodes/level at Lv59 (balance_sim_test asserts).
const NODE_TYPES := {
	"node_cold_iron": {"name_ar": "صخرة الحديد البارد", "skill": "mining", "strikes": 3, "strike_time": 1.2, "yield_id": "mat_cold_iron_ore", "yield_min": 1, "yield_max": 2, "xp": 20, "respawn": 60.0, "color": Color("#8A8D93"), "tier": 1},
	"node_cold_iron_rich": {"name_ar": "عرق حديد غني", "skill": "mining", "strikes": 4, "strike_time": 1.2, "yield_id": "mat_cold_iron_ore", "yield_min": 3, "yield_max": 4, "xp": 40, "respawn": 180.0, "color": Color("#B9C4CC"), "tier": 1},
	"node_ash_tree": {"name_ar": "شجرة رماد", "skill": "woodcutting", "strikes": 4, "strike_time": 1.0, "yield_id": "mat_ash_wood", "yield_min": 2, "yield_max": 3, "xp": 20, "respawn": 75.0, "color": Color("#4A4A4F"), "tier": 1},
	"node_darkwood": {"name_ar": "شجرة خشب الظلّ", "skill": "woodcutting", "strikes": 5, "strike_time": 1.1, "yield_id": "mat_darkwood", "yield_min": 2, "yield_max": 3, "xp": 60, "respawn": 120.0, "color": Color("#14201C"), "tier": 1},
	"node_poison_herb": {"name_ar": "عشب السمّ", "skill": "carving", "strikes": 3, "strike_time": 0.9, "yield_id": "mat_poison_herb", "yield_min": 1, "yield_max": 2, "xp": 60, "respawn": 100.0, "color": Color("#7FB069"), "tier": 1},
	"node_salted_copper": {"name_ar": "نحاس مملّح", "skill": "mining", "strikes": 5, "strike_time": 1.3, "yield_id": "mat_salted_copper", "yield_min": 2, "yield_max": 3, "xp": 140, "respawn": 150.0, "color": Color("#B87333"), "tier": 2},
	"node_reed": {"name_ar": "قصب السبخة", "skill": "woodcutting", "strikes": 3, "strike_time": 0.9, "yield_id": "mat_reed", "yield_min": 2, "yield_max": 4, "xp": 140, "respawn": 90.0, "color": Color("#5E7A4A"), "tier": 2},
	"node_sandglass": {"name_ar": "صخرة زجاج رملي", "skill": "mining", "strikes": 4, "strike_time": 1.2, "yield_id": "mat_sandglass", "yield_min": 2, "yield_max": 3, "xp": 220, "respawn": 150.0, "color": Color("#D9B380"), "tier": 2},
	"node_desert_palm": {"name_ar": "نخلة رماد صحراوية", "skill": "woodcutting", "strikes": 4, "strike_time": 1.1, "yield_id": "mat_palm_wood", "yield_min": 2, "yield_max": 3, "xp": 220, "respawn": 130.0, "color": Color("#A67C4E"), "tier": 2},
	"node_salt_sahd": {"name_ar": "ملح الصهد", "skill": "mining", "strikes": 3, "strike_time": 1.0, "yield_id": "mat_salt", "yield_min": 1, "yield_max": 3, "xp": 220, "respawn": 120.0, "color": Color("#EDE3C8"), "tier": 2},
	"node_frost_iron": {"name_ar": "عرق حديد صقيعي", "skill": "mining", "strikes": 5, "strike_time": 1.3, "yield_id": "mat_frost_iron", "yield_min": 2, "yield_max": 3, "xp": 450, "respawn": 180.0, "color": Color("#B9C4CC"), "tier": 3},
	"node_frost_pine": {"name_ar": "صنوبر صقيعي", "skill": "woodcutting", "strikes": 5, "strike_time": 1.2, "yield_id": "mat_frost_wood", "yield_min": 2, "yield_max": 3, "xp": 450, "respawn": 160.0, "color": Color("#CFE3EC"), "tier": 3},
	"node_ice_crystal": {"name_ar": "بلّورات جليد", "skill": "carving", "strikes": 4, "strike_time": 1.1, "yield_id": "mat_ice_crystal", "yield_min": 1, "yield_max": 2, "xp": 850, "respawn": 170.0, "color": Color("#5E8CA8"), "tier": 3},
	"node_storm_ore": {"name_ar": "خام العاصفة", "skill": "mining", "strikes": 4, "strike_time": 1.3, "yield_id": "mat_storm_ore", "yield_min": 2, "yield_max": 3, "xp": 650, "respawn": 240.0, "color": Color("#F2E28A"), "tier": 3},
	"node_drowned_wood": {"name_ar": "خشب غارق", "skill": "woodcutting", "strikes": 5, "strike_time": 1.2, "yield_id": "mat_drowned_wood", "yield_min": 2, "yield_max": 3, "xp": 650, "respawn": 200.0, "color": Color("#1F4A4A"), "tier": 3},
	"node_void_iron": {"name_ar": "حديد الفراغ", "skill": "mining", "strikes": 5, "strike_time": 1.4, "yield_id": "mat_void_iron", "yield_min": 2, "yield_max": 3, "xp": 850, "respawn": 300.0, "color": Color("#6A4A8C"), "tier": 3},
	"node_void_wood": {"name_ar": "خشب العدم", "skill": "woodcutting", "strikes": 5, "strike_time": 1.3, "yield_id": "mat_void_wood", "yield_min": 2, "yield_max": 3, "xp": 850, "respawn": 260.0, "color": Color("#14161D"), "tier": 3},
	"node_waste_ash": {"name_ar": "رماد البوار", "skill": "mining", "strikes": 4, "strike_time": 1.2, "yield_id": "mat_waste_ash", "yield_min": 2, "yield_max": 4, "xp": 950, "respawn": 240.0, "color": Color("#8A8D93"), "tier": 3},
	"node_mirror_crystal": {"name_ar": "بلّور المرايا", "skill": "carving", "strikes": 4, "strike_time": 1.1, "yield_id": "mat_mirror_crystal", "yield_min": 1, "yield_max": 2, "xp": 320, "respawn": 180.0, "color": Color("#9FE8C8"), "tier": 2},
	"node_reed_silk": {"name_ar": "حرير القصب", "skill": "woodcutting", "strikes": 3, "strike_time": 0.9, "yield_id": "mat_reed_silk", "yield_min": 2, "yield_max": 3, "xp": 280, "respawn": 120.0, "color": Color("#CFE3EC"), "tier": 2},
	"node_glowcap": {"name_ar": "فطر مضيء", "skill": "carving", "strikes": 3, "strike_time": 0.9, "yield_id": "mat_glowcap", "yield_min": 1, "yield_max": 3, "xp": 80, "respawn": 110.0, "color": Color("#9FE8C8"), "tier": 1},
}

const SKILL_AR := {"melee": "قتال", "magic": "سحر", "mining": "تعدين", "woodcutting": "قطع خشب", "fishing": "صيد", "smithing": "حدادة", "carving": "نحت", "cooking": "طبخ", "spellbinding": "نسج تعاويذ"}

const ITEM_AR := {"ammo_arrow": "سهام الظلّ", "mat_cold_iron_ore": "خام الحديد البارد", "mat_ash_wood": "خشب الرماد",
	"mat_warm_ash": "رماد دافئ", "mat_smoke_thread": "خيط دخان", "mat_ember_heart": "قلب جمرة",
	"seal_fals": "فلس الختم", "seal_dirham": "درهم الختم", "ember_ring": "حلقة الجمر", "mat_incense": "بخور اللبان", "food_incense_cake": "كعكة البخور", "covenant_tablet": "لوح العهد", "mat_ember_iron": "حديد الجمر",
	"mat_cold_iron_bar": "سبيكة حديد بارد", "chain_cold": "سلسلة باردة",
	"fish_ash": "سمكة رماد", "fish_smoke": "سمكة دخان", "fish_memory": "سمكة الذكرى",
	"food_ash_fish": "سمك رماد مشوي", "food_smoke_fish": "سمك دخان مشوي",
	"scrap_copper": "خردة نحاسية", "tome_ember": "كتاب الجمر", "lantern_brass": "فانوس نحاسي",
	"item_potion": "جرعة شفاء", "armor_bridge_ash": "درع رماد الجسر", "helm_bridge_keeper": "خوذة حارس الجسر",
	"mat_darkwood": "خشب الظلّ", "mat_poison_herb": "عشب السمّ", "mat_shadow_silk": "حرير العتمة",
	"mat_glowcap": "فطر مضيء", "item_antidote": "ترياق", "tome_poison": "كتاب السمّ",
	"armor_shadow_cloak": "عباءة النسّاج", "helm_veil": "خوذة الستار", "lantern_brass_up": "فانوس مطوّر",
	"mat_salted_copper": "نحاس مملّح", "mat_reed": "قصب السبخة", "fish_copper": "سمك النحاس",
	"mat_salt": "ملح أبيض", "mat_mud_pearl": "لؤلؤة الطين", "armor_marsh_boots": "حذاء السبخة",
	"armor_salted_copper": "درع النحاس المملّح", "helm_diver_mask": "قناع الغوّاص", "food_salt_cure": "سمك مملّح",
	"mat_sandglass": "زجاج رملي", "mat_palm_wood": "خشب نخل", "mat_sand_hide": "جلد رملي",
	"mat_shade_cloth": "قماش الظلّ", "mat_heat_heart": "قلب صهد", "food_ash_date": "تمر رماد",
	"food_stuffed_date": "تمر محشو", "item_water_flask": "قارورة ماء", "item_water_flask_big": "قارورة ماء كبيرة",
	"armor_shade_cloth": "درع قماش الظلّ", "armor_marid": "درع المارِد", "helm_marid": "خوذة المارِد",
	"item_mirage_lens": "عدسة سراب", "mat_frost_iron": "حديد صقيعي", "mat_frost_wood": "خشب صقيعي",
	"mat_ice_crystal": "بلّورة جليد", "mat_frost_fur": "فرو صقيع", "mat_iron_fang": "ناب حديدي",
	"mat_foundry_heart": "قلب مسبك", "mat_cold_chisel": "إزميل بارد", "armor_frost_fur": "عباءة فرو الصقيع",
	"armor_frost_iron": "درع حديد صقيعي", "helm_builder": "خوذة البنّاء", "boots_spikes": "حذاء المسامير",
	"food_frost_soup": "حساء صقيعي", "fish_mirage": "سمكة سراب", "fish_ice": "سمك جليدي",
	"mat_storm_ore": "خام العاصفة", "mat_drowned_wood": "خشب غارق", "mat_ink_covenant": "حبر عهد",
	"mat_contract_page": "صفحة عقد", "mat_sealed_hide": "جلد مختوم", "mat_lightning_scale": "قشرة برق",
	"item_archive_key": "مفتاح أرشيف", "armor_archive": "درع الأرشيف", "helm_katib": "خوذة الكاتب",
	"tome_lightning": "كتاب البرق", "fish_lightning": "سمكة البرق", "food_lightning_fish": "سمك برق مشوي",
	"mat_void_iron": "حديد الفراغ", "mat_void_wood": "خشب العدم", "mat_void_thread": "خيط فراغ",
	"mat_whisper_page": "صفحة همس", "crown_void": "تاج الفراغ البارد", "item_seal_nail": "مسمار الختم",
	"mat_waste_ash": "رماد البوار", "mat_root_heart": "قلب جذر", "armor_void": "درع الفراغ",
	"food_veil_fish": "سمك الحجاب", "fish_veil": "سمكة الحجاب",
	"tome_ash": "كتاب الرماد", "tome_shadow": "كتاب الظلّ", "tome_heat": "كتاب الصهد",
	"tome_frost": "كتاب الصقيع", "tome_void": "كتاب الفراغ", "bundle_mage": "حزمة الساحر",
	"gem_ember": "جوهرة الجمر", "gem_shadow": "جوهرة الظلّ", "gem_copper": "جوهرة النحاس",
	"gem_mirage": "جوهرة السراب", "gem_frost": "جوهرة الصقيع", "gem_storm": "جوهرة العاصفة",
	"gem_void": "جوهرة الفراغ", "item_enchant_protection": "حجر حماية التسحير",
	"item_pet_food": "طعام رفيق", "item_tower_key": "مفتاح الختم", "item_tower_map": "خريطة البرج",
	"mat_mirror_crystal": "بلّور المرايا", "mat_salt_brine": "محلول الملح", "mat_reed_silk": "حرير القصب", "armor_nebula_cloak": "عباءة السديم", "armor_balcony": "درع الشرفة", "mat_tide_ink": "حبر المدّ", "mat_root_small_heart": "قلب جذر صغير", "wpn_heartroot_maul": "هراوة قلب الجذر", "wpn_ruinroot_scythe": "منجل جذر البوار", "wpn_mirror_kingslayer": "سيف المرآة القاتل", "wpn_ashgrip_greatsword": "سيف قبضة الرماد العريض", "heart_bridge": "قلب مرساة الجسر", "heart_nassaj": "قلب خيط الظل", "heart_ghawwas": "قلب جرس الغوّاص", "heart_marid": "قلب بئر المارد", "heart_banna": "قلب سندان البنّاء", "heart_katib": "قلب حبر العهد", "heart_seventh": "قلب ختم العرش", "heart_rootheart": "قلب الجذر الأول", "heart_nebula": "قلب مصباح السديم", "heart_salt": "قلب ملح الأمير", "heart_reed": "قلب جرس القصب", "heart_anvil": "قلب حلقة السندان", "heart_canyon": "قلب دفتر الآبار", "heart_balcony": "قلب مقعد الشرفة", "heart_drowned": "قلب مدّ القاضي", "heart_waste_deep": "قلب جذر البوار", "heart_proud": "قلب مرآة الملك", "heart_qabid": "قلب قبضة الرماد", "key_lair_valley": "مفتاح وكر وادي الجمر", "key_lair_forest": "مفتاح وكر غابة العتمة", "key_lair_marsh": "مفتاح وكر سبخة النحاس", "key_lair_desert": "مفتاح وكر صحراء الصهد", "key_lair_heights": "مفتاح وكر مرتفعات الحديد", "key_lair_ruins": "مفتاح وكر أطلال المدينة الغارقة", "key_lair_throne": "مفتاح وكر عرش الحجاب", "key_lair_waste": "مفتاح وكر أرض البوار", "key_lair_nebula": "مفتاح وكر غابة السديم", "key_lair_salt": "مفتاح وكر سهول الملح والشرارة", "key_lair_reed": "مفتاح وكر بحر القصب", "key_lair_anvil": "مفتاح وكر جبال السندان", "key_lair_canyon": "مفتاح وكر أخاديد الآبار", "key_lair_balcony": "مفتاح وكر شرفة الحجاب البعيدة", "key_lair_drowned": "مفتاح وكر أطلال الغرق البعيدة", "key_lair_waste_deep": "مفتاح وكر أرض البوار العميقة", "pet_ink_wisp": "وميض الحبر", "pet_throne_hound": "كلب العرش", "pet_root_sprout": "برعم الجذر", "pet_lantern_moth": "فراشة الفانوس", "pet_salt_gecko": "وزغة الملح", "pet_reed_heron": "بلشون القصب", "pet_ember_fox": "ثعلب الجمر", "pet_well_toad": "علجوم البئر", "pet_veil_cat": "قط الحجاب", "pet_storm_eel": "ثعبان ماء العاصفة", "pet_ash_beetle": "خنفساء الرماد", "pet_mirror_wisp": "وميض المرآة", "pet_cinder_imp": "جمرِيّ صغير", "boots_bridge_ash": "حذاء رماد الجسر", "trinket_anchor_chip": "شظية مرساة", "boots_shadow_silk": "حذاء حرير الظلّ", "trinket_mud_pearl": "لؤلؤة الطين المعلّقة", "boots_sand_hide": "حذاء الجلد الرملي", "trinket_foundry_heart": "قلب المسبك المعلّق", "boots_drowned_wood": "حذاء الخشب الغارق", "trinket_contract_seal": "ختم العقد", "boots_void_thread": "حذاء خيط الفراغ", "trinket_whisper_page": "صفحة الهمس المعلّقة", "armor_rootheart": "درع قلب الجذر", "helm_rootheart": "خوذة قلب الجذر", "boots_waste_ash": "حذاء رماد البوار", "trinket_root_small_heart": "قلب الجذر الصغير", "helm_nebula_lantern": "خوذة فانوس السديم", "boots_mirror_crystal": "حذاء بلّور المرايا", "trinket_lantern_moth": "فراشة الفانوس المعلّقة", "armor_salt_crust": "درع قشرة الملح", "helm_salt_crown": "تاج الملح", "boots_salt_brine": "حذاء المحلول الملحي", "trinket_spark_vent": "فتحة الشرارة", "armor_reed_silk": "درع حرير القصب", "helm_reed_bell": "خوذة جرس القصب", "boots_reed_silk": "حذاء حرير القصب", "trinket_bell_clapper": "لسان الجرس", "armor_anvil_iron": "درع حديد السندان", "helm_anvil": "خوذة السندان", "boots_anvil_chain": "حذاء سلسلة السندان", "trinket_chain_link": "حلقة السلسلة", "armor_canyon_cloth": "درع قماش الأخاديد", "helm_well_scribe": "خوذة كاتب الآبار", "boots_canyon_hide": "حذاء جلد الأخاديد", "trinket_well_token": "علامة البئر", "helm_balcony_seat": "خوذة مقعد الشرفة", "boots_balcony": "حذاء الشرفة", "trinket_veil_cat_bell": "جرس قط الحجاب", "armor_tide_archive": "درع أرشيف المدّ", "helm_tide_judge": "خوذة قاضي المدّ", "boots_tide_ink": "حذاء حبر المدّ", "trinket_tide_rod": "قضيب المدّ"}


var progression := ProgressionData.new()

var narrative := NarrativeData.new()

var narrative_json: Dictionary = {}

# v2.5 Jinn world (Lucas guide): perpetual dusk, materials, incense, fauna
var jinn_data: Dictionary = {}
var jinn_done := false
var jinn_props := 0
var jinn_fauna: Array = [] # {kind,spr,pos,home,phase,speed}
var jinn_smoke: Array = [] # {spr,base,phase}
var jinn_ashfall: Array = [] # screen-space ash sprites in CanvasLayer
var jinn_flame_auras := 0
var jinn_bark_idx := 0

var journal_panel: Panel

var journal_title: Label

var journal_scroll: ScrollContainer

var journal_list: VBoxContainer

var journal_close_btn: Button

var rng := RandomNumberGenerator.new()

var force_hit := false # Hajar test hook

var force_save := false # v1.1 staff test hook: tome no-consume roll forced


var hero: Sprite2D

var hero_anim := 0.0

var hero_moving := false
var v06_step_timer := 0.0 # V06 footstep cadence
var v06_step_count := 0

var attack_flash := 0.0

var hero_facing := Vector2.RIGHT

var attack_timer := 0.0

var shield_hint_shown := false # playtest: teach shield->heavy once

var heavy_tutorial_shown := false # P0-5: heavy-vs-shield card taught before first shield mob

var heavy_tutorial_card: Panel

var heavy_tutorial_timer := 0.0

var v01_step := -1 # V01 first-ten-minutes: -1 off, 0..5 steps, 6 done
var v01_chip: Panel
var v01_label: Label
var v01_move_acc := 0.0
var v01_last_pos := Vector2.ZERO
var v01_step_t := 0.0

var dodge_timer := 0.0

var dodge_cooldown := 0.0

var dodge_dir := Vector2.RIGHT

var meter := 0.0 # runtime only, never saved

var meter_idle := 0.0

var heavy_windup := -1.0

var hero_dead := false

var paused := false

var region := "hub"

var region_title_timer := 0.0

var harvest_timer := 0.0

var craft_timer := -1.0

var patch_tick := 0.0


var monsters: Array = []

var nodes: Array = []

var projectiles: Array = []

var floaters: Array = []

# P3-4 pooling: projectile sprites + damage-number labels are reused, not created/freed per hit.
var proj_sprite_pool: Array = []

var floater_pool: Array = []

var perf_pool_created := 0

var perf_pool_reused := 0

var boot_t0_msec := 0

var boot_stage_ms: Dictionary = {}

var patches: Array = [Rect2(1050, 250, 120, 70), Rect2(1280, 620, 140, 80)]

var npc_pos := Vector2(500, 380)

var flame_pos := Vector2(400, 430)

var anvil_pos := Vector2(300, 560)

var ash_pile_poly: Sprite2D

var camera: Camera2D

var texture_cache: Dictionary = {}

var texture_cache_bytes := 0

var texture_cache_sizes: Dictionary = {}

var tex_resolve_cache: Dictionary = {} # R05: input path -> v04/v02-resolved path

var res_exists_cache: Dictionary = {} # R05: ResourceLoader.exists memo (assets immutable at runtime)

var stream_cache: Dictionary = {}

var prop_sprites: Array = []

var settings := {"master": 0.9, "music": 0.8, "sfx": 0.9, "ambience": 0.8, "mute": false, "vibration": true, "quality": "high", "particles": true, "shadows": true, "fps_cap": 60, "resolution_scale": 1.0, "screen_shake": true, "damage_numbers": true, "text_scale": 1.0, "touch_layout": {}, "touch_preset": "default", "touch_scale": 1.0, "touch_opacity": 1.0, "floating_stick": false, "difficulty": "normal", "pad_deadzone": 0.25, "language": "ar"}

var game_started := false

var title_panel: Panel

var continue_btn: Button

var prompt_label: Label

var dialogue_timer := 0.0

var autosave_timer := 0.0

var hurt_flash := 0.0

var icon_labels: Dictionary = {}

var setting_controls: Dictionary = {}

var music_players: Array = []

var music_current := -1

var music_region := ""


var hud_hp_bar: ColorRect

var hud_hp_text: Label

var hud_meter_bar: ColorRect

var hud_meter_text: Label

var hud_inv: Label

var hud_status: Label

var hud_region: Label

var dialogue_label: Label

var dialogue_box: Panel

var dialogue_portrait: TextureRect

var popup_label: Label

var popup_timer := 0.0

var pause_panel: Panel

var memory_card: Panel

var memory_label: Label

var memory_timer := 0.0 # P1 gate: fragment card is a timed toast, never a modal gate

var heavy_btn: Button

var hud_layer: CanvasLayer

var hud_controls: Array = []

var hud_region_bg: Panel

var touch_buttons: Dictionary = {}

var seam_overlays := 0

var stick_base := Vector2(120, 780)

var stick_active := false

var stick_touch_index := -1 # P0-3: -1 free, >=0 owning touch finger, -2 mouse

var stick_vector := Vector2.ZERO

var stick_knob_poly: TextureRect

var touch_attack := false

# --- Vertical Slice state ---
var qatir_pos := Vector2(240, 500)

var barbour_pos := Vector2(180, 250)

var shuaa_pos := Vector2(560, 620)

var bank_pos := Vector2(470, 520)

var board_pos := Vector2(560, 300)

var pool_pos := Vector2(150, 180)

var shrine_valley_pos := Vector2(1760, 450)

var service_panel: Panel

var service_title: Label

var service_body: Label

var service_buttons: Array = []

var service_open := false

var hold_btn: Button

var hold_time := 0.0

var hold_needed := 0.0

var hold_cb: Callable

var hold_label := ""

var fishing_state := "" # "" cast bite

var fishing_timer := 0.0

var boss: Dictionary = {}

var boss_active := false

var boss_bar_bg: ColorRect

var boss_bar: ColorRect

var boss_name_label: Label

var f3_lair_banner_bg: Panel

var f3_lair_banner: Label

var f3_lair_banner_key := ""

var boss_portrait: TextureRect

var boss_portrait_key := ""

var ctl_boss_frame: Panel

var ctl_hud_backing: Panel

var ctl_heart: TextureRect

var ctl_hp_bg: ColorRect

var ctl_meter_bg: ColorRect

var ctl_hero_portrait: TextureRect

var ctl_icon_row: Array = []

var ctl_stick_base_rect: TextureRect

var hud_weapon_icon: TextureRect

var minimap_bg: Panel

var minimap_hero: ColorRect

var minimap_hero_ring: ColorRect

var minimap_boss: ColorRect

var minimap_cells: Array = []

var minimap_label: Label

var minimap_tower: ColorRect

var inv_btn_ref: Button

var skills_btn_ref: Button

var exit_confirm_panel: Panel

var exit_confirm_controls: Array = []

var settings_only := false # true when settings opened from title (no save/load/quit)
var back_last_source := "" # emulator fix: one Android Back press can arrive as notification + key
var back_last_msec := -100000

var minimap_visible := true

var hotbar_buttons: Array = []

var fire_resist_timer := 0.0

var lantern_on := false

var lantern_light: PointLight2D

var touch_interact := false

# audio (Nour, cycle1-audio.md)
var sfx_streams: Dictionary = {}

var sfx_pool: Array = []

var sfx_pool_i := 0

var amb_players: Array = []
var water_player: AudioStreamPlayer = null
var water_timer := 0.0

var amb_current := -1

var amb_region := ""

var audio_ready := false


# ---------- P2-3 mobs: trick identity, weakness data, attacker cap ----------
const P23_MAX_MELEE_ATTACKERS := 3

const P23_RANGED_TRICKS := ["kiter", "poisoner", "volley"]


# ================= VERTICAL SLICE (Amine+Adam+Lina+Tariq) =================
const BOSS_DECK := Rect2(1920, 354, 448, 192)

const SHOP := [
	["item_potion", "جرعة شفاء", 25], ["lantern_brass", "فانوس نحاسي", 150],
	["tool_iron_pickaxe", "معول حديدي", 200], ["tool_iron_axe", "فأس حديدي", 200],
	["map_valley", "خريطة الوادي", 100], ["key_rusty", "مفتاح صدئ", 75],
	["tome_ember", "كتاب الجمر", 10], ["tool_copper_rod", "قصبة نحاسية", 250],
	["tool_void_pickaxe", "معول الفراغ", 900], ["tool_void_axe", "فأس الفراغ", 900],
	["tool_iron_hammer", "مطرقة حديدية", 250], ["tool_void_hammer", "مطرقة الفراغ", 900],
	["tool_iron_pot", "قدر حديدي", 200], ["tool_void_pot", "قدر الفراغ", 800],
	["tool_void_rod", "صنّارة الفراغ", 900],
	["wpn_staff_ash", "عصا الرماد", 120], ["tome_ash", "كتاب الرماد", 6],
	["ammo_arrow", "سهام الظلّ ×١٠", 30], ["bundle_mage", "حزمة الساحر: عصا + ١٠ كتب جمر", 180]]

const SELL_PRICES := {"mat_cold_iron_ore": 6, "mat_ash_wood": 4, "mat_warm_ash": 8,
	"mat_smoke_thread": 15, "mat_ember_iron": 60, "fish_ash": 8, "fish_smoke": 18,
	"fish_memory": 200, "scrap_copper": 20, "chain_cold": 30,
	"tome_ash": 2, "tome_ember": 4, "tome_shadow": 9, "tome_poison": 12,
	"tome_heat": 18, "tome_frost": 24, "tome_lightning": 34, "tome_void": 60}

const PERK_CHOICES := {
	"melee": ["يد ثقيلة: صعقة أقوى", "جرح عميق: نزيف أقوى", "ثبات: ضرر متوازن +٥٪"],
	"magic": ["جمر أعمق: ضرر سحر +١٠٪", "يد ثابتة: فرصة حفظ الكتاب +١٠٪", "توازن العناصر: ضرر وحفظ +٥٪"],
	"mining": ["عين الصخر: خام أكثر", "ضربة سريعة: تعدين أسرع", "يد الصخر: سرعة وغلة معًا"],
	"woodcutting": ["فأس خفيفة: قطع أسرع", "حطّاب: خشب أكثر", "يد الغابة: سرعة وخشب معًا"],
	"fishing": ["صبر الماء: نادر أكثر", "يد خفيفة: نافذة أوسع", "عين الماء: سرعة وندرة معًا"],
	"smithing": ["اقتصاد: استرداد مواد", "حافة حادة: صنع أقوى", "يد الحدّاد: خبرة صنع +١٠٪"],
	"carving": ["يد دقيقة: نحت أسرع", "عين الخشب: مواد أكثر", "يد النحّات: سرعة ومواد معًا"],
	"cooking": ["نار هادئة: طعام أقوى", "طبّاخ سريع: طبخ أسرع", "يد الطبّاخ: خبرة طبخ +١٠٪"],
	"spellbinding": ["نسج محكم: كتب أكثر", "خيط رفيع: مواد أقل", "يد النسّاج: كتب ومواد معًا"]}


# ================= REGION A: غابة العُتْمَة (north) + سَبْخَة النُّحاس (south) =================
# Modular _ra_ section; VS systems untouched except small hooks.
var ra_bosses: Dictionary = {}

var ra_boss_active := ""

var ra_braziers: Array = [] # {pos, lit, spr}

var ra_bells: Array = []

var ra_bait_pools: Array = [Vector2(1850, 1250), Vector2(2150, 1250), Vector2(2000, 1500)]

var ra_poison_pools: Array = [Rect2(500, -700, 180, 110), Rect2(1150, -350, 200, 120), Rect2(1600, -750, 170, 100)]

var ra_web_zones: Array = [Rect2(900, -650, 260, 160), Rect2(1750, -560, 500, 220)]

var ra_mud_zones: Array = [Rect2(300, 1050, 700, 500), Rect2(1200, 1150, 500, 450), Rect2(1750, 1180, 500, 340)]

var ra_shrine_forest := Vector2(400, -450)

var ra_shrine_marsh := Vector2(400, 1350)

var ra_dark_overlay: Polygon2D

var ra_hero_poison := 0.0

var ra_hero_slow := 0.0

var ra_hazard_tick := 0.0

const RA_BOSS_DEFS := {
	"nassaj": {"id": "boss_nassaj_alzill", "name_ar": "نسّاج الظلّ", "echo_ar": "صدى نسّاج الظلّ", "hp": 1600, "echo_hp": 1360, "shield": 100, "dmg": 20, "acc": 20, "def": 10, "speed": 75.0,
		"pos": Vector2(2000, -450), "arena": Rect2(1720, -720, 560, 540), "file": "btv_boss_nassaj_alzill", "shard": "shard_darkness", "seals": 450, "xp": 1200},
	"ghawwas": {"id": "boss_alghawwas", "name_ar": "الغوّاص", "echo_ar": "صدى الغوّاص", "hp": 2400, "echo_hp": 2040, "shield": 120, "dmg": 26, "acc": 21, "def": 12, "speed": 85.0,
		"pos": Vector2(2000, 1350), "arena": Rect2(1720, 1080, 560, 540), "file": "btv_boss_alghawwas", "shard": "shard_marsh", "seals": 700, "xp": 2200},
}


# ================= REGION B: صحراء الصَّهْد (west) + مرتفعات الحديد (north) =================
# Modular _rb_ section mirroring _ra_; existing indices/systems preserved.
var rb_bosses: Dictionary = {}

var rb_boss_active := ""

var rb_shrine_desert := Vector2(-400, 450)

var rb_shrine_heights := Vector2(1200, -1350)

var rb_well_pos := Vector2(-800, 450)

var rb_npc_desert := Vector2(-300, 620)

var rb_npc_heights := Vector2(1050, -1200)

var rb_shade_zones: Array = [Rect2(-1050, 150, 220, 180), Rect2(-650, 650, 240, 190), Rect2(-350, 200, 200, 170), Rect2(-980, 1080, 240, 200), Rect2(-500, 1400, 260, 200)]

var rb_quicksand: Array = [Rect2(-900, 850, 260, 150), Rect2(-450, 1050, 240, 140)]

var rb_mirage_pools: Array = [Vector2(-700, 300), Vector2(-250, 800), Vector2(-950, 1350)]

var rb_ice_zones: Array = [Rect2(300, -1750, 1900, 850)]

var rb_vents: Array = [Vector2(1850, -1550), Vector2(2250, -1550), Vector2(1850, -1150), Vector2(2250, -1150)]

var rb_thirst := 0.0

var rb_frost := 0.0

var rb_hazard_tick := 0.0

var rb_slide_vel := Vector2.ZERO

var rb_gust_timer := 8.0

const RB_BOSS_DEFS := {
	"marid": {"id": "boss_almarid", "name_ar": "المارِد", "echo_ar": "صدى المارِد", "hp": 3800, "echo_hp": 3230, "shield": 150, "dmg": 34, "acc": 24, "def": 30, "speed": 80.0,
		"pos": Vector2(-800, 450), "arena": Rect2(-1080, 180, 560, 540), "file": "btv_boss_almarid", "shard": "shard_desert", "seals": 1200, "xp": 4000, "region": "desert"},
	"banna": {"id": "boss_albanna", "name_ar": "البنّاء", "echo_ar": "صدى البنّاء", "hp": 4800, "echo_hp": 4080, "shield": 200, "dmg": 42, "acc": 26, "def": 38, "speed": 62.0,
		"pos": Vector2(2050, -1350), "arena": Rect2(1770, -1620, 560, 540), "file": "btv_boss_albanna", "shard": "shard_heights", "seals": 1800, "xp": 6000, "region": "heights"},
}


# ================= REGION C: أطلال المدينة الغارقة + عرش الحِجاب + أرض البوار =================
# Modular _rc_ section. Balance per balance-sim.md. Zero story gates except
# throne any-3-shards unlock (spec) and Tree choice after Seventh King.
var rc_bosses: Dictionary = {}

var rc_boss_active := ""

var rc_shrine_ruins := Vector2(-1400, 300)

var rc_shrine_throne := Vector2(-1400, -1050)

var rc_shrine_waste := Vector2(-2550, 0)

var rc_tree_pos := Vector2(-2700, -450)

var rc_root_forge := Vector2(-2600, 300)

var rc_seal_pos := Vector2(-1800, -1580)

var rc_water_zones: Array = [Rect2(-2350, 150, 700, 500), Rect2(-1900, 1100, 650, 550), Rect2(-1500, 500, 280, 400)]

var rc_ink_pools: Array = [Rect2(-2100, 750, 220, 140), Rect2(-1650, 1150, 220, 140)]

var rc_rods: Array = [Vector2(-2050, 700), Vector2(-1550, 700), Vector2(-2050, 1100), Vector2(-1550, 1100)]

var rc_desks: Array = []

var rc_seats: Array = []

var rc_braziers: Array = []

var rc_strikes: Array = [] # {pos,timer,poly}

var rc_storm_timer := 6.0

var rc_rift_timer := 5.0

var rc_fear := 0.0

var rc_hazard_tick := 0.0

var rc_tree_msg_cd := 0.0

const RC_BOSS_DEFS := {
	"katib": {"id": "boss_katib_alahd", "name_ar": "كاتب العهد", "echo_ar": "صدى كاتب العهد", "hp": 5000, "echo_hp": 4250, "shield": 160, "dmg": 34, "acc": 40, "def": 30, "speed": 55.0,
		"pos": Vector2(-1800, 900), "arena": Rect2(-2080, 630, 560, 540), "file": "btv_boss_katib_alahd", "shard": "shard_covenant", "seals": 1800, "xp": 8000, "region": "ruins"},
	"seventh": {"id": "boss_almalik_alsabi", "name_ar": "الملك السابع", "echo_ar": "صدى الملك السابع", "hp": 6500, "echo_hp": 5525, "shield": 240, "dmg": 42, "acc": 46, "def": 34, "speed": 70.0,
		"pos": Vector2(-1800, -1350), "arena": Rect2(-2080, -1620, 560, 540), "file": "btv_boss_almalik_alsabi", "shard": "", "seals": 3000, "xp": 12000, "region": "throne"},
	"rootheart": {"id": "boss_qalb_aljidhr", "name_ar": "قلب الجذر", "echo_ar": "صدى قلب الجذر", "hp": 5800, "echo_hp": 4930, "shield": 200, "dmg": 44, "acc": 48, "def": 32, "speed": 48.0,
		"pos": Vector2(-2700, 650), "arena": Rect2(-2980, 380, 560, 540), "file": "btv_boss_qalb_aljidhr", "shard": "", "seals": 3000, "xp": 12000, "region": "waste"},
}


# ================= MAP EXPANSION v1.1 (_mx_) =================
# 2.5x world, outer bands only; existing coordinates/bosses/shrines never move.
# Append-only build (index stability), save v7 mx_* defaults, chunk culling.
const MX_CHUNK := 512.0

const MX_CHUNK_RADIUS := 1400.0

const MX_SHRINES := {
	"mx_valley_east": {"pos": Vector2(4300, 450), "region": "valley", "name_ar": "مقام الضفة البعيدة", "lore": "«الجسر انتهى. الطريق لم ينتهِ.»"},
	"mx_forest_east": {"pos": Vector2(4500, -200), "region": "forest", "name_ar": "مقام قلب العتمة", "lore": "«هنا الظلّ أقدم من الشجر.»"},
	"mx_marsh_south": {"pos": Vector2(2000, 2400), "region": "marsh", "name_ar": "مقام مصبّ النحاس", "lore": "«الماء يحمل النحاس إلى حيث لا يعود.»"},
	"mx_desert_south": {"pos": Vector2(-300, 2500), "region": "desert", "name_ar": "مقام بحر الرمال", "lore": "«الرمل بحرٌ بلا ماء، والظلّ سفينة.»"},
	"mx_heights_north": {"pos": Vector2(1200, -2500), "region": "heights", "name_ar": "مقام قمم الحديد", "lore": "«الحديد هنا يصلّي للبرد.»"},
	"mx_ruins_south": {"pos": Vector2(-1400, 2400), "region": "ruins", "name_ar": "مقام الأرشيف الغارق", "lore": "«كل عقدٍ غرق، ما زال يُقرأ.»"},
	"mx_throne_north": {"pos": Vector2(-1300, -2000), "region": "throne", "name_ar": "مقام شرفة الحجاب", "lore": "«من الشرفة ترى العرش، ولا يراك.»"},
	"mx_waste_deep": {"pos": Vector2(-3200, 0), "region": "waste", "name_ar": "مقام قلب البوار", "lore": "«هنا سقطت الوعود، ولم تقم.»"},
}

const MX_SECRETS := {
	"mx_secret_hub_bank": {"pos": Vector2(180, 180), "name_ar": "مخبأ خلف البنك", "loot": {"seal_fals": 150}},
	"mx_secret_valley_cache": {"pos": Vector2(3900, 150), "name_ar": "مخبأ غارق في الجمر", "loot": {"mat_ember_iron": 3, "mat_cold_iron_ore": 6}},
	"mx_secret_forest_weaver": {"pos": Vector2(2800, -800), "name_ar": "مخبأ النسّاج", "loot": {"mat_shadow_silk": 10}},
	"mx_secret_marsh_pearl": {"pos": Vector2(3600, 2400), "name_ar": "سرير لؤلؤ الطين", "loot": {"mat_mud_pearl": 3}},
	"mx_secret_desert_caravan": {"pos": Vector2(-900, 2600), "name_ar": "قافلة مدفونة", "loot": {"seal_fals": 400, "mat_sandglass": 4}},
	"mx_secret_heights_builder": {"pos": Vector2(2200, -2600), "name_ar": "مخبأ البنّاء", "loot": {"mat_frost_iron": 6, "mat_foundry_heart": 1}},
	"mx_secret_ruins_vault": {"pos": Vector2(-2200, 2600), "name_ar": "خزنة العقد", "loot": {"tome_lightning": 5, "seal_fals": 500}},
	"mx_secret_throne_crown": {"pos": Vector2(-2300, -2600), "name_ar": "مخبأ التاج", "loot": {"mat_void_iron": 4, "tome_void": 3}},
	"mx_secret_waste_smithy": {"pos": Vector2(-3600, 900), "name_ar": "حدّادة أولى", "loot": {"mat_void_iron": 3, "mat_waste_ash": 6, "tome_ash": 10}},
}

const MX_SUBAREAS := [
	["mx_ash_market", "سوق الرماد", Vector2(400, 720), 260.0],
	["mx_ember_mines", "مناجم الجمر السفلى", Vector2(2600, 200), 420.0],
	["mx_ashfall_fields", "حقول رماد متساقط", Vector2(3400, 600), 420.0],
	["mx_bridge_far_bank", "الضفة البعيدة", Vector2(4300, 450), 420.0],
	["mx_web_cathedral", "كاتدرائية الشبك", Vector2(3200, -450), 460.0],
	["mx_glowcap_grove", "بستان الفطر المضيء", Vector2(4200, -700), 420.0],
	["mx_copper_delta", "مصبّ النحاس", Vector2(3200, 1400), 460.0],
	["mx_bell_tower", "برج الجرس الغارق", Vector2(4300, 1600), 420.0],
	["mx_south_reeds", "قصب الجنوب", Vector2(1200, 2300), 460.0],
	["mx_dune_sea", "بحر الرمال", Vector2(-600, 2300), 520.0],
	["mx_bone_graveyard", "مقبرة العظام", Vector2(-1000, 2000), 420.0],
	["mx_frost_peaks", "قمم الحديد", Vector2(800, -2300), 460.0],
	["mx_foundry_ruins", "أطلال المسبك", Vector2(1800, -2100), 460.0],
	["mx_sunken_archive", "الأرشيف الغارق", Vector2(-1800, 2300), 460.0],
	["mx_contract_vault", "خزنة العقد", Vector2(-2200, 2600), 380.0],
	["mx_veil_balcony", "شرفة الحجاب", Vector2(-1800, -2300), 480.0],
	["mx_ash_storm_fields", "حقول عاصفة الرماد", Vector2(-3400, 0), 520.0],
	["mx_root_caves", "كهوف الجذر", Vector2(-3900, -800), 460.0],
	["mx_first_smithy", "الحدّادة الأولى", Vector2(-3600, 900), 420.0],
]

var mx_tiles_by_chunk: Dictionary = {}

var mx_active_chunks: Dictionary = {}

var mx_tile_count := 0

var mx_chunk_timer := 0.0

var mx_discover_timer := 0.0

var mx_minimap_shrines: Array = []

var mx_minimap_scale := 1.0

var mx_secret_sprites: Dictionary = {}

var mx_fishing_spots: Array = [Vector2(3050, 1250), Vector2(3350, 1550), Vector2(3650, 1300)]

var mx_shelters: Array = [Vector2(-3200, 0), Vector2(-3550, -350), Vector2(-3550, 350), Vector2(-3900, -800), Vector2(-3600, 900)]


# ================= STAFF SYSTEM v1.1 (_st_) =================
# Staves are weapons; tomes are fuel (1 cast burns 1 tome unless saved).
# Matching element staff+tome = +20% dmg, +50% buildup, +10% save (CoA heart).
const TOMES := {
	"tome_ash": {"name_ar": "كتاب الرماد", "element": "ash", "power": 4, "magic_lv": 1, "xp": 6, "buy": 6},
	"tome_ember": {"name_ar": "كتاب الجمر", "element": "ember", "power": 6, "magic_lv": 1, "xp": 10, "buy": 10},
	"tome_shadow": {"name_ar": "كتاب الظلّ", "element": "shadow", "power": 9, "magic_lv": 10, "xp": 16, "buy": 22},
	"tome_poison": {"name_ar": "كتاب السمّ", "element": "poison", "power": 11, "magic_lv": 18, "xp": 20, "buy": 30},
	"tome_heat": {"name_ar": "كتاب الصهد", "element": "heat", "power": 14, "magic_lv": 28, "xp": 28, "buy": 45},
	"tome_frost": {"name_ar": "كتاب الصقيع", "element": "frost", "power": 17, "magic_lv": 38, "xp": 36, "buy": 60},
	"tome_lightning": {"name_ar": "كتاب البرق", "element": "lightning", "power": 20, "magic_lv": 48, "xp": 46, "buy": 85},
	"tome_void": {"name_ar": "كتاب الفراغ", "element": "void", "power": 26, "magic_lv": 55, "xp": 60, "buy": 150},
}

const ST_ELEMENT_AR := {"ash": "رماد", "ember": "جمر", "shadow": "ظلّ", "poison": "سمّ", "heat": "صهد", "frost": "صقيع", "lightning": "برق", "void": "فراغ", "root": "جذر"}

const ST_ELEMENT_COLOR := {"ash": Color("#8A8D93"), "ember": Color("#E86A2C"), "shadow": Color("#6A4A8C"), "poison": Color("#7FB069"), "heat": Color("#F2B544"), "frost": Color("#5E8CA8"), "lightning": Color("#F2E28A"), "void": Color("#8C7AB8"), "root": Color("#B9C4CC")}

const ST_STRONG := {"ember": ["shadow", "frost"], "shadow": ["heat", "lightning"], "poison": ["ember", "heat"], "heat": ["frost", "poison"], "frost": ["ember", "lightning"], "lightning": ["poison", "shadow"]}

const ST_WEAK := {"ember": ["ember", "heat"], "shadow": ["shadow", "ember"], "poison": ["poison", "frost"], "heat": ["heat", "shadow"], "frost": ["frost", "heat"], "lightning": ["lightning", "frost"]}

const ST_PERK_CHOICES := {
	5: ["جمر أعمق: ضرر سحر +١٠٪", "يد ثابتة: فرصة حفظ الكتاب +١٠٪", "توازن الجمر: ضرر وحفظ +٥٪"],
	15: ["لهب سريع: زمن الإلقاء -١٢٪", "صفحات كثيرة: صنع الكتب +١", "نسج سريع: إلقاء وصنع أسرع"],
	30: ["حالة عميقة: تراكم +٤٠٪ ومدة +٢٥٪", "خطوة خفيفة: حركة أسرع أثناء الإلقاء", "خطوة الحالة: تراكم وحركة معًا"],
	45: ["انفجار العنصر: نوفا أقوى وأوسع", "اقتصاد النسج: مواد أقل", "نوفا اقتصادية: قوة ومواد معًا"],
	60: ["سيد العناصر: مطابقة +٣٠٪ وحفظ +١٠٪", "قلب الجذر: كل رابع إلقاء مجاني", "قلب العناصر: مطابقة وإلقاء مجاني أحيانًا"],
}

const ST_REGION_ELEMENT := {"hub": "ash", "valley": "ember", "forest": "shadow", "marsh": "poison", "desert": "heat", "heights": "frost", "ruins": "lightning", "throne": "void", "waste": "void"}

const ST_STAFF_RECIPES := {
	"ash": {"staff": "wpn_staff_ash", "mats": {"mat_ash_wood": 3, "mat_warm_ash": 1}, "xp": 40},
	"ember": {"staff": "wpn_staff_ember", "mats": {"mat_ember_iron": 2, "mat_ash_wood": 2, "mat_ember_heart": 1}, "xp": 80},
	"shadow": {"staff": "wpn_staff_shadow", "mats": {"mat_darkwood": 2, "mat_shadow_silk": 2}, "xp": 120},
	"poison": {"staff": "wpn_staff_poison", "mats": {"mat_reed": 2, "mat_mud_pearl": 1, "mat_salted_copper": 2}, "xp": 160},
	"heat": {"staff": "wpn_staff_heat", "mats": {"mat_palm_wood": 2, "mat_heat_heart": 1, "mat_sandglass": 2}, "xp": 200},
	"frost": {"staff": "wpn_staff_frost", "mats": {"mat_frost_wood": 2, "mat_ice_crystal": 2, "mat_foundry_heart": 1}, "xp": 240},
	"lightning": {"staff": "wpn_staff_lightning", "mats": {"mat_drowned_wood": 2, "mat_storm_ore": 2, "mat_lightning_scale": 1}, "xp": 300},
	"void": {"staff": "wpn_staff_void", "mats": {"mat_void_wood": 2, "mat_void_iron": 2, "mat_whisper_page": 1}, "xp": 380},
}

const ST_TOME_RECIPES := {
	"ash": {"tome": "tome_ash", "mats": {"mat_warm_ash": 2, "mat_ash_wood": 1}, "yield": 5, "xp": 15},
	"ember": {"tome": "tome_ember", "mats": {"mat_warm_ash": 2, "mat_smoke_thread": 1}, "yield": 5, "xp": 15},
	"shadow": {"tome": "tome_shadow", "mats": {"mat_shadow_silk": 2, "mat_glowcap": 1}, "yield": 3, "xp": 25},
	"poison": {"tome": "tome_poison", "mats": {"mat_poison_herb": 2, "mat_reed": 1}, "yield": 3, "xp": 50},
	"heat": {"tome": "tome_heat", "mats": {"mat_heat_heart": 2, "mat_shade_cloth": 1}, "yield": 3, "xp": 70},
	"frost": {"tome": "tome_frost", "mats": {"mat_ice_crystal": 2, "mat_frost_fur": 1}, "yield": 3, "xp": 100},
	"lightning": {"tome": "tome_lightning", "mats": {"mat_ink_covenant": 2}, "yield": 3, "xp": 140},
	"void": {"tome": "tome_void", "mats": {"mat_whisper_page": 2, "mat_void_thread": 1}, "yield": 2, "xp": 180},
}

var st_cast_root := 0.0

var st_swap_cd := 0.0

var st_cast_count := 0

var st_hotbar_down_at := 0

var st_hotbar_long := false

var st_save_floater_cd := 0.0

var st_fx: Array = []


# ================= V1.1 PHASE 2 (_p2_): tower / enchant-risk / pets / mounts / cosmetics =================
# Enchant tier = existing upgrades dict (0..5); sockets add gem stats on top.
# Field enchantment can FAIL (Lucas risk rule); tower smith = guaranteed once/run.
const P2_STABLE := Vector2(400, 860)

const P2_TOWER_DOOR := Vector2(2450, -2250)

const P2_TOWER_SHRINE := Vector2(2320, -2120)

const VT_ARENA := Rect2(3650, -2620, 850, 680)

const VT_CENTER := Vector2(4075, -2280)

const P2_GEMS := {
	"gem_ember": {"name_ar": "جوهرة الجمر", "dmg": 3, "def": 1, "mat": "mat_ember_heart", "mat_n": 1},
	"gem_shadow": {"name_ar": "جوهرة الظلّ", "dmg": 4, "def": 1, "mat": "mat_shadow_silk", "mat_n": 4},
	"gem_copper": {"name_ar": "جوهرة النحاس", "dmg": 3, "def": 2, "mat": "mat_mud_pearl", "mat_n": 2},
	"gem_mirage": {"name_ar": "جوهرة السراب", "dmg": 5, "def": 2, "mat": "mat_heat_heart", "mat_n": 2},
	"gem_frost": {"name_ar": "جوهرة الصقيع", "dmg": 5, "def": 3, "mat": "mat_ice_crystal", "mat_n": 3},
	"gem_storm": {"name_ar": "جوهرة العاصفة", "dmg": 6, "def": 3, "mat": "mat_lightning_scale", "mat_n": 2},
	"gem_void": {"name_ar": "جوهرة الفراغ", "dmg": 8, "def": 4, "mat": "mat_void_iron", "mat_n": 3},
}

const P2_PETS := {
	"pet_ash_pup": {"name_ar": "جرو رماد", "file": "btv_pet_ash_pup_idle_v02", "role_ar": "يجمع فلوس الختم (+١٠٪) ويعضّ", "cost": 2000, "tint": Color(1.2, 1.1, 0.9), "bonus_kind": "seals", "bonus_value": 0.10, "attack_kind": "bite", "attack_damage": 4, "boss": "bridge"},
	"pet_shadow_owl": {"name_ar": "بومة العتمة", "file": "btv_pet_shadow_owl_idle_v02", "role_ar": "تحذّر من الكمائن", "cost": 3500, "tint": Color.WHITE, "bonus_kind": "ambush_warn", "bonus_value": 1.0, "attack_kind": "mark", "attack_damage": 5, "boss": "nassaj"},
	"pet_copper_crab": {"name_ar": "سرطان صغير", "file": "btv_pet_copper_crab_idle_v02", "role_ar": "+جمع الموارد", "cost": 3500, "tint": Color.WHITE, "bonus_kind": "gather", "bonus_value": 0.10, "attack_kind": "bite", "attack_damage": 5, "boss": "ghawwas"},
	"pet_sahd_falcon": {"name_ar": "صقر الصهد", "file": "btv_pet_sahd_falcon_idle_v02", "role_ar": "سرعة حركة +٥٪", "cost": 4500, "tint": Color(1.2, 1.0, 0.7), "bonus_kind": "speed", "bonus_value": 0.05, "attack_kind": "ranged", "attack_damage": 6, "boss": "marid"},
	"pet_frost_pup": {"name_ar": "ذئب صقيع صغير", "file": "btv_pet_frost_pup_idle_v02", "role_ar": "عضّة قوية", "cost": 5500, "tint": Color.WHITE, "bonus_kind": "bite", "bonus_value": 0.25, "attack_kind": "bite", "attack_damage": 9, "boss": "banna"},
	"pet_ink_wisp": {"name_ar": "وميض الحبر", "file": "btv_pet_ink_wisp_idle_v04", "role_ar": "خبرة +٥٪ ويعلّم الهدف", "cost": 0, "tint": Color(0.7, 0.8, 1.3), "bonus_kind": "xp", "bonus_value": 0.05, "attack_kind": "mark", "attack_damage": 6, "boss": "katib"},
	"pet_throne_hound": {"name_ar": "كلب العرش", "file": "btv_pet_throne_hound_idle_v04", "role_ar": "صحة قصوى +١٥ ويشتّت الزعيم", "cost": 0, "tint": Color(0.85, 0.8, 1.1), "bonus_kind": "max_hp", "bonus_value": 15.0, "attack_kind": "taunt", "attack_damage": 8, "boss": "seventh"},
	"pet_root_sprout": {"name_ar": "برعم الجذر", "file": "btv_pet_root_sprout_idle_v04", "role_ar": "شفاء بطيء ويمسك الأعداء", "cost": 0, "tint": Color(0.8, 1.25, 0.8), "bonus_kind": "regen", "bonus_value": 0.01, "attack_kind": "root", "attack_damage": 6, "boss": "rootheart"},
	"pet_lantern_moth": {"name_ar": "فراشة الفانوس", "file": "btv_pet_lantern_moth_idle_v04", "role_ar": "نور فانوس أوسع ويكشف الضعف", "cost": 0, "tint": Color(1.3, 1.15, 0.7), "bonus_kind": "lantern", "bonus_value": 0.10, "attack_kind": "glow", "attack_damage": 5, "boss": "nebula"},
	"pet_salt_gecko": {"name_ar": "وزغة الملح", "file": "btv_pet_salt_gecko_idle_v04", "role_ar": "مقاومة عطش ويرمي ملحًا", "cost": 0, "tint": Color(1.25, 1.25, 1.15), "bonus_kind": "thirst", "bonus_value": 0.10, "attack_kind": "soften", "attack_damage": 6, "boss": "salt"},
	"pet_reed_heron": {"name_ar": "بلشون القصب", "file": "btv_pet_reed_heron_idle_v04", "role_ar": "صيد أسرع ونقرة بعيدة", "cost": 0, "tint": Color(0.9, 1.15, 1.05), "bonus_kind": "fishing", "bonus_value": 0.05, "attack_kind": "ranged", "attack_damage": 8, "boss": "reed"},
	"pet_ember_fox": {"name_ar": "ثعلب الجمر", "file": "btv_pet_ember_fox_idle_v04", "role_ar": "فرصة ترقية ويحرق", "cost": 0, "tint": Color(1.35, 0.85, 0.6), "bonus_kind": "forge", "bonus_value": 0.05, "attack_kind": "burn", "attack_damage": 7, "boss": "anvil"},
	"pet_well_toad": {"name_ar": "علجوم البئر", "file": "btv_pet_well_toad_idle_v04", "role_ar": "جرعة ماء إضافية ويبلّل", "cost": 0, "tint": Color(0.75, 1.05, 1.1), "bonus_kind": "flask", "bonus_value": 1.0, "attack_kind": "soak", "attack_damage": 6, "boss": "canyon"},
	"pet_veil_cat": {"name_ar": "قط الحجاب", "file": "btv_pet_veil_cat_idle_v04", "role_ar": "تفادٍ +٣٪ ويعثر الزعيم", "cost": 0, "tint": Color(0.8, 0.75, 1.2), "bonus_kind": "dodge", "bonus_value": 0.03, "attack_kind": "trip", "attack_damage": 7, "boss": "balcony"},
	"pet_storm_eel": {"name_ar": "ثعبان ماء العاصفة", "file": "btv_pet_storm_eel_idle_v04", "role_ar": "كسر درع وبرق متسلسل", "cost": 0, "tint": Color(1.15, 1.2, 0.75), "bonus_kind": "shield_break", "bonus_value": 0.02, "attack_kind": "chain", "attack_damage": 8, "boss": "drowned"},
	"pet_ash_beetle": {"name_ar": "خنفساء الرماد", "file": "btv_pet_ash_beetle_idle_v04", "role_ar": "رماد أكثر ويتدحرج", "cost": 0, "tint": Color(1.05, 0.95, 0.85), "bonus_kind": "ash_yield", "bonus_value": 0.10, "attack_kind": "roll", "attack_damage": 9, "boss": "waste_deep"},
	"pet_mirror_wisp": {"name_ar": "وميض المرآة", "file": "btv_pet_mirror_wisp_idle_v04", "role_ar": "ضربة قوية +٣٪ ويقلّد ضربتك", "cost": 0, "tint": Color(0.85, 1.2, 1.1), "bonus_kind": "crit", "bonus_value": 0.03, "attack_kind": "copy", "attack_damage": 8, "boss": "proud"},
	"pet_cinder_imp": {"name_ar": "جمرِيّ صغير", "file": "btv_pet_cinder_imp_idle_v04", "role_ar": "ضرر جمر +١٠٪ ويرمي جمرًا", "cost": 0, "tint": Color(1.4, 0.8, 0.55), "bonus_kind": "ember_dmg", "bonus_value": 0.10, "attack_kind": "burn", "attack_damage": 9, "boss": "qabid"},
}

const P2_MOUNTS := {
	"mount_ash_horse": {"name_ar": "حصان الرماد", "file": "btv_mount_ash_horse_idle_v02", "cost": 250, "speed": 1.7, "region": ""}, # playtest: early traversal
	"mount_bone_camel": {"name_ar": "جمل العظام", "file": "btv_mount_bone_camel_idle_v02", "cost": 1500, "speed": 1.6, "region": "desert"},
	"mount_iron_wolf": {"name_ar": "ذئب الحديد", "file": "btv_mount_iron_wolf_idle_v02", "cost": 2000, "speed": 1.8, "region": "heights"},
	"mount_marsh_frog": {"name_ar": "ضفدع السبخة", "file": "btv_mount_marsh_frog_idle_v02", "cost": 1500, "speed": 1.6, "region": "marsh"},
}

const P2_COSMETICS := {
	"cos_smith": {"name_ar": "زيّ الحدّاد", "cost": 300, "tint": Color(1.15, 0.95, 0.8), "kind": "outfit"},
	"cos_ash_wanderer": {"name_ar": "زيّ جوّال الرماد", "cost": 500, "tint": Color(0.85, 0.85, 0.95), "kind": "outfit"},
	"cos_forest_cloak": {"name_ar": "عباءة الغابة", "cost": 700, "tint": Color(0.7, 1.1, 0.8), "kind": "outfit"},
	"cos_desert_wrap": {"name_ar": "لفافة الصحراء", "cost": 700, "tint": Color(1.2, 1.05, 0.7), "kind": "outfit"},
	"cos_frost_fur": {"name_ar": "فرو الصقيع", "cost": 900, "tint": Color(0.85, 1.0, 1.2), "kind": "outfit"},
	"cos_void_robe": {"name_ar": "رداء الفراغ", "cost": 1500, "tint": Color(0.75, 0.65, 1.15), "kind": "outfit"},
	"cos_lantern_blue": {"name_ar": "فانوس أزرق", "cost": 250, "color": "#6FC7E8", "kind": "lantern"},
	"cos_lantern_ember": {"name_ar": "فانوس جمر", "cost": 250, "color": "#E86A2C", "kind": "lantern"},
	"cos_lantern_void": {"name_ar": "فانوس فراغ", "cost": 0, "color": "#8C7AB8", "kind": "lantern"}, # tower clear
	"cos_title_tower": {"name_ar": "لقب صاعد البرج", "cost": 0, "title": "صاعد البرج", "kind": "title"},
	"cos_title_kings": {"name_ar": "لقب قاهر الملوك", "cost": 0, "title": "قاهر الملوك", "kind": "title"},
}

var p2_pet_spr: Sprite2D

var p2_tower_label: Label

var p2_tower_shrine_label: Label

var p2_mount_spr: Sprite2D

var p2_mounted := false

var p2_mount_stamina := 100.0

var p2_pet_bite_cd := 0.0

var p2_pet_warn_cd := 0.0

var force_enchant: int = -1 # test hook: 1 force success, 0 force fail


# ---------- Veil Tower بُرْج الحِجاب (veil-tower.md) ----------
var vt_active := false

var vt_floor := 0

var vt_monsters: Array = []

var vt_stones: Array = [] # {pos,hp,max_hp,alive,true_stone,spr,kind}

var vt_boss: Dictionary = {}

var vt_keys := 0

var vt_seals_done := 0

var vt_smith_used_run := false

var vt_smith_present := false

var vt_smith_spr: Sprite2D

var vt_exit_spr: Sprite2D

var vt_start_msec := 0

var vt_floor4_true := -1

var vt_braziers: Array = [] # {pos,lit,spr}

var vt_light_circle := Vector2.ZERO

var vt_still_timer := 0.0

var vt_channel_timer := 0.0

var vt_adds_enraged := false


# ---------- phase2 physics: companions + tower AI/completion ----------
var vt_wave_timer := 0.0

var vt_kills_floor := 0

var vt_key_dropped := false


# ================= FINAL RELEASE PUSH (_fr_) =================
# Phase0 stability + map-expansion-2 East + premium HUD/title + touch layout
# + graphics settings + events core + day/night. Modular/append-only.
# No upload/browser in this push; local build/tests only (Lucas order).
const FR_EAST_X := 4800.0

const FR_INNER := Rect2(-4200, -2700, 9000, 5400)

const FR_SHRINES := {
	"mx2_nebula_west": {"pos": Vector2(5200, -2400), "region": "nebula", "name_ar": "مقام أحراش الفوانيس", "lore": "«الفانوس هنا لا يطرد الظلّ، بل يتفاوض معه.»"},
	"mx2_nebula_town": {"pos": Vector2(6200, -3400), "region": "nebula", "name_ar": "مقام بلدة الفوانيس", "lore": "«كل بيتٍ فانوس، وكل فانوسٍ وعد.»"},
	"mx2_nebula_deep": {"pos": Vector2(9000, -2200), "region": "nebula", "name_ar": "مقام قلب السديم", "lore": "«في القلب، النجوم قريبة بما يكفي لتُلمس.»"},
	"mx2_salt_west": {"pos": Vector2(5200, 600), "region": "salt", "name_ar": "مقام ممرّ القوافل", "lore": "«الملح يحفظ اللحم، والطريق يحفظ الحكايات.»"},
	"mx2_salt_town": {"pos": Vector2(6600, 100), "region": "salt", "name_ar": "مقام سوق القوافل", "lore": "«هنا تُوزن البضائع، وتُوزن النوايا أيضًا.»"},
	"mx2_salt_east": {"pos": Vector2(9200, 1200), "region": "salt", "name_ar": "مقام فوهات الشرارة", "lore": "«الأرض تتنفّس جمرًا تحت قشرة بيضاء.»"},
	"mx2_reed_west": {"pos": Vector2(5200, 2400), "region": "reed", "name_ar": "مقام جسور القصب", "lore": "«امشِ على القصب، ولا تثق بالماء الصامت.»"},
	"mx2_reed_town": {"pos": Vector2(6400, 3400), "region": "reed", "name_ar": "مقام ميناء القصب", "lore": "«الميناء بلا بحر، والسفن من قصبٍ وذاكرة.»"},
	"mx2_reed_deep": {"pos": Vector2(9200, 5000), "region": "reed", "name_ar": "مقام مصبّ الأجراس", "lore": "«حين يرنّ الجرس تحت الماء، لا تُجب.»"},
	"mx2_anvil_west": {"pos": Vector2(-3600, -3200), "region": "anvil", "name_ar": "مقام ممرّ المناجم", "lore": "«الحديد هنا يتذكّر كل مطرقة.»"},
	"mx2_anvil_town": {"pos": Vector2(-600, -3600), "region": "anvil", "name_ar": "مقام قرية المناجم", "lore": "«قريةٌ تصحو على صوت السندان.»"},
	"mx2_anvil_east": {"pos": Vector2(4200, -3200), "region": "anvil", "name_ar": "مقام سفوح المسبك", "lore": "«الفرن نائم، لا ميت.»"},
	"mx2_canyon_west": {"pos": Vector2(-3600, 3200), "region": "canyon", "name_ar": "مقام واحة الظلّ", "lore": "«الماء هنا عهدٌ بين الغرباء.»"},
	"mx2_canyon_town": {"pos": Vector2(200, 3600), "region": "canyon", "name_ar": "مقام بلدة الآبار", "lore": "«كل بئرٍ حكاية، وكل حكايةٍ عطش.»"},
	"mx2_canyon_east": {"pos": Vector2(4200, 4200), "region": "canyon", "name_ar": "مقام سهول الآبار", "lore": "«احفر بصبر، لا بغضب.»"},
	"mx2_balcony_east": {"pos": Vector2(-4600, -3200), "region": "balcony", "name_ar": "مقام دروب الشرفة", "lore": "«الحجاب قريبٌ هنا كالنَّفَس.»"},
	"mx2_balcony_outpost": {"pos": Vector2(-6000, -3600), "region": "balcony", "name_ar": "مقام محطة الشرفة", "lore": "«نراقب الفراغ كي لا يراقبنا.»"},
	"mx2_balcony_edge": {"pos": Vector2(-8100, -3000), "region": "balcony", "name_ar": "مقام حافة الحجاب", "lore": "«لا تُطل النظر في الشقّ.»"},
	"mx2_drowned_east": {"pos": Vector2(-4600, 3200), "region": "drowned", "name_ar": "مقام شوارع الغرق", "lore": "«مدينةٌ ثانية، وغرقٌ أقدم.»"},
	"mx2_drowned_town": {"pos": Vector2(-6000, 3600), "region": "drowned", "name_ar": "مقام بلدة المدّ", "lore": "«المدّ يعيد ما أخذه، بثمن.»"},
	"mx2_drowned_deep": {"pos": Vector2(-8100, 5000), "region": "drowned", "name_ar": "مقام أرشيف المدّ", "lore": "«البرق يقرأ الصفحات المبللة.»"},
	"mx2_waste_mid": {"pos": Vector2(-5400, 600), "region": "waste", "name_ar": "مقام حقول الرماد الأسود", "lore": "«الرماد الأسود لا يبرد.»"},
	"mx2_waste_deep2": {"pos": Vector2(-7600, -600), "region": "waste", "name_ar": "مقام غابة الجذور", "lore": "«الجذور تسمع خطوك.»"},
}

const FR_SUBAREAS := [
	["mx2_nebula_lanterns", "أحراش الفوانيس", Vector2(5800, -3000), 620.0],
	["mx2_nebula_lake", "بحيرة المرايا", Vector2(7200, -4200), 620.0],
	["mx2_nebula_heart", "قلب السديم", Vector2(8600, -2600), 620.0],
	["mx2_salt_road", "ممرّ القوافل", Vector2(5800, 0), 620.0],
	["mx2_salt_pans", "أحواض الملح", Vector2(7200, 900), 620.0],
	["mx2_salt_vents", "فوهات الشرارة", Vector2(8600, -900), 620.0],
	["mx2_reed_causeways", "جسور القصب", Vector2(5800, 3000), 620.0],
	["mx2_reed_drowned", "غابات الغرق", Vector2(7200, 4200), 620.0],
	["mx2_reed_bells", "مصبّ الأجراس", Vector2(8600, 3000), 620.0],
	["mx2_anvil_road", "ممرّ المناجم", Vector2(-2400, -3600), 620.0],
	["mx2_anvil_peaks", "قمم الصقيع العليا", Vector2(600, -4600), 620.0],
	["mx2_anvil_foundry", "سفوح المسبك", Vector2(3200, -3600), 620.0],
	["mx2_canyon_oasis", "واحة الظلّ", Vector2(-2400, 3600), 620.0],
	["mx2_canyon_contracts", "أخدود العقود", Vector2(600, 4600), 620.0],
	["mx2_canyon_wells", "سهول الآبار", Vector2(3200, 3600), 620.0],
	["mx2_balcony_paths", "دروب الشرفة", Vector2(-5200, -3600), 620.0],
	["mx2_balcony_seats", "مقاعد البرد", Vector2(-6600, -4600), 620.0],
	["mx2_balcony_edge_sub", "حافة الحجاب", Vector2(-7800, -3400), 620.0],
	["mx2_drowned_streets", "شوارع الغرق", Vector2(-5200, 3600), 620.0],
	["mx2_drowned_archive", "أرشيف المدّ", Vector2(-6600, 4600), 620.0],
	["mx2_drowned_tower", "برج المدّ", Vector2(-7800, 3400), 620.0],
	["mx2_waste_blackash", "حقول الرماد الأسود", Vector2(-5200, 0), 620.0],
	["mx2_waste_roots", "غابة الجذور", Vector2(-6600, -1400), 620.0],
	["mx2_waste_nail", "ميدان المسمار", Vector2(-7800, 1200), 620.0],
]

const FR_SECRETS := {
	"mx2_secret_nebula_lake": {"pos": Vector2(7250, -4250), "name_ar": "مخبأ بحيرة المرايا", "loot": {"mat_mirror_crystal": 4, "tome_shadow": 5}},
	"mx2_secret_nebula_grove": {"pos": Vector2(8550, -2550), "name_ar": "مخبأ قلب السديم", "loot": {"mat_shadow_silk": 8, "gem_shadow": 1}},
	"mx2_secret_nebula_cave": {"pos": Vector2(7350, -5050), "name_ar": "كنز كهف المرايا", "loot": {"seal_fals": 700, "mat_mirror_crystal": 3}},
	"mx2_secret_salt_caravan": {"pos": Vector2(5850, 150), "name_ar": "قافلة الملح المدفونة", "loot": {"seal_fals": 650, "mat_salt_brine": 4}},
	"mx2_secret_salt_pan": {"pos": Vector2(7250, 950), "name_ar": "حوض الملح السرّي", "loot": {"mat_salt_brine": 6, "gem_mirage": 1}},
	"mx2_secret_salt_mine": {"pos": Vector2(8050, 1450), "name_ar": "كنز منجم الملح", "loot": {"mat_cold_iron_ore": 10, "seal_fals": 500}},
	"mx2_secret_reed_bell": {"pos": Vector2(8650, 3050), "name_ar": "جرس الغرق الصغير", "loot": {"mat_mud_pearl": 4, "tome_poison": 5}},
	"mx2_secret_reed_forest": {"pos": Vector2(7250, 4250), "name_ar": "مخبأ غابات الغرق", "loot": {"mat_reed_silk": 6, "mat_drowned_wood": 5}},
	"mx2_secret_reed_grotto": {"pos": Vector2(7850, 4850), "name_ar": "كنز غار الغوّاصين", "loot": {"seal_fals": 800, "gem_copper": 1}},
	"mx2_secret_anvil_road": {"pos": Vector2(-2350, -3550), "name_ar": "مخبأ ممرّ المناجم", "loot": {"mat_frost_iron": 6, "gem_frost": 1}},
	"mx2_secret_anvil_peaks": {"pos": Vector2(650, -4650), "name_ar": "كنز القمم", "loot": {"mat_ice_crystal": 5, "seal_fals": 700}},
	"mx2_secret_anvil_foundry": {"pos": Vector2(1850, -4850), "name_ar": "كنز قلب المسبك", "loot": {"mat_cold_iron_ore": 12, "gem_ember": 1}},
	"mx2_secret_canyon_oasis": {"pos": Vector2(-2350, 3650), "name_ar": "مخبأ الواحة", "loot": {"food_ash_date": 6, "mat_salt_brine": 3}},
	"mx2_secret_canyon_contracts": {"pos": Vector2(1450, 5050), "name_ar": "كنز سرداب العقود", "loot": {"tome_lightning": 6, "seal_fals": 700}},
	"mx2_secret_canyon_wells": {"pos": Vector2(3250, 3650), "name_ar": "بئر الكنز", "loot": {"gem_mirage": 1, "seal_fals": 600}},
	"mx2_secret_balcony_paths": {"pos": Vector2(-5150, -3550), "name_ar": "مخبأ دروب الشرفة", "loot": {"tome_void": 4, "mat_void_thread": 4}},
	"mx2_secret_balcony_seats": {"pos": Vector2(-7250, -5050), "name_ar": "كنز قبو المقاعد", "loot": {"gem_void": 1, "seal_fals": 900}},
	"mx2_secret_balcony_edge": {"pos": Vector2(-7850, -3450), "name_ar": "مخبأ حافة الحجاب", "loot": {"mat_void_iron": 6, "tome_void": 3}},
	"mx2_secret_drowned_streets": {"pos": Vector2(-5150, 3650), "name_ar": "مخبأ شوارع الغرق", "loot": {"mat_tide_ink": 5, "mat_drowned_wood": 5}},
	"mx2_secret_drowned_archive": {"pos": Vector2(-7250, 5050), "name_ar": "كنز أرشيف الغرق", "loot": {"gem_storm": 1, "seal_fals": 900}},
	"mx2_secret_drowned_tower": {"pos": Vector2(-7850, 3450), "name_ar": "مخبأ برج المدّ", "loot": {"mat_storm_ore": 6, "tome_lightning": 4}},
	"mx2_secret_waste_blackash": {"pos": Vector2(-5150, 50), "name_ar": "مخبأ الرماد الأسود", "loot": {"mat_waste_ash": 8, "gem_ember": 1}},
	"mx2_secret_waste_roots": {"pos": Vector2(-7250, -2250), "name_ar": "كنز كهف الجذر", "loot": {"mat_root_heart": 1, "seal_fals": 1000}},
	"mx2_secret_waste_nail": {"pos": Vector2(-7850, 1250), "name_ar": "مخبأ ميدان المسمار", "loot": {"mat_void_iron": 8, "gem_void": 1}},
}

const FR_TOWNS := {
	"lantern_town": {"name_ar": "بلدة الفوانيس", "pos": Vector2(6200, -3600), "region": "nebula", "npcs": [["حارسة الفوانيس", "«أشعل فانوسك قبل أن يراك السديم.»"], ["تاجرة الأعشاب", "«عشب السمّ دواءٌ إن عرفتَ الجرعة.»"], ["صيّاد السديم", "«عيون الظلّ تخاف النور، لا السيف.»"], ["راوية البلدة", "«سمعنا عن حدّادٍ يمشي والقصص تمشي قبله.»"]]},
	"salt_market": {"name_ar": "سوق القوافل", "pos": Vector2(6600, 300), "region": "salt", "npcs": [["شيخ القوافل", "«الطريق شرقًا آمن... لمن يدفع أو يقاتل.»"], ["تاجر الملح", "«ملحنا يكسر قشرة الأمير إن بلّلته.»"], ["بائع المطايا", "«الجمل يعرف الماء قبل أن تراه.»"], ["طبّاخ السوق", "«تمرٌ وملحٌ ونار: وليمة الطريق.»"]]},
	"reed_port": {"name_ar": "ميناء القصب", "pos": Vector2(6400, 3600), "region": "reed", "npcs": [["الملّاح", "«القصب يطفو، والأسرار تغرق.»"], ["تاجرة السمك", "«سمك النحاس طُعمٌ لسيّدة القصب.»"], ["نسّاجة القصب", "«حرير القصب أخفّ من الماء وأقوى من الحبل.»"], ["الغوّاص العجوز", "«ارمِ الطُعم عند الأحواض، وانتظر السطح.»"]]},
	"mine_village": {"name_ar": "قرية المناجم", "pos": Vector2(-600, -3800), "region": "anvil", "npcs": [["رئيس المناجم", "«حديد الصقيع لا يُطرق إلا صبرًا.»"], ["تلميذ الحدّاد", "«حدّاد القمم علّمني أن اليد العالقة فرصة.»"], ["تاجرة الفراء", "«فراءٌ يدفئ، وخبرٌ يدفئ أكثر.»"], ["طبّاخ القرية", "«حساءٌ ساخن قبل القمم.»"]]},
	"well_town": {"name_ar": "بلدة الآبار", "pos": Vector2(200, 3800), "region": "canyon", "npcs": [["حارسة الآبار", "«شارك الماء، يشاركك الطريق.»"], ["تاجر الماء", "«قارورةٌ اليوم خيرٌ من نهرٍ غدًا.»"], ["دليل الأخاديد", "«السراب قافلةٌ لا تصل.»"], ["كاتب البلدة", "«كاتب الآبار يكتب، فقاطع كتابته.»"]]},
	"balcony_outpost": {"name_ar": "محطة الشرفة", "pos": Vector2(-6000, -3800), "region": "balcony", "npcs": [["المراقبة", "«المقاعد الباردة تنكسر بضربة ثقيلة.»"], ["تاجر الكتب", "«كتب الفراغ لا تُباع إلا للصامتين.»"], ["كاتبة الفراغ", "«أكتب ذاكرتك قبل أن يكتبها الحجاب.»"], ["حارسة المقاعد", "«من جلس هنا طويلًا سمع اسمه من الجهة الأخرى.»"]]},
	"tide_town": {"name_ar": "بلدة المدّ", "pos": Vector2(-6000, 3800), "region": "drowned", "npcs": [["حارس المدّ", "«قف قرب القضبان حين يبرق القاضي.»"], ["تاجرة الحطام", "«كل حطامٍ له صاحبٌ غائب.»"], ["كاتبة الأرشيف", "«حبر المدّ لا يمحوه الماء.»"], ["طبّاخ المدّ", "«سمكٌ وملحٌ وبرقٌ بعيد.»"]]},
}

const FR_DUNGEONS := {
	"mirror_cave": {"name_ar": "كهف المرايا", "pos": Vector2(7600, -4800), "arena": Rect2(7000, -5250, 1200, 900), "monsters": ["ayn_alzill", "nasij_saghir", "difdaa_alatma", "haris_alsitar", "ayn_alzill", "nasij_saghir"], "reward": {"mat_mirror_crystal": 5, "seal_fals": 600}},
	"salt_mine": {"name_ar": "منجم الملح العميق", "pos": Vector2(8000, 1400), "arena": Rect2(7400, 950, 1200, 900), "monsters": ["sand_crawler", "shade_thief", "heat_blower", "bone_camel", "sand_crawler", "heat_blower"], "reward": {"mat_salt_brine": 5, "seal_fals": 600}},
	"diver_grotto": {"name_ar": "غار الغوّاصين", "pos": Vector2(7800, 4800), "arena": Rect2(7200, 4350, 1200, 900), "monsters": ["ghatis_saghir", "saratan_alnuhas", "sayyad_alqasab", "wahsh_altin", "ghatis_saghir", "saratan_alnuhas"], "reward": {"mat_reed_silk": 5, "seal_fals": 600}},
	"foundry_heart": {"name_ar": "قلب المسبك", "pos": Vector2(1800, -4800), "arena": Rect2(1200, -5250, 1200, 900), "monsters": ["frost_wolf", "foundry_guard", "ice_sculptor", "iron_bear", "foundry_guard", "frost_wolf"], "reward": {"mat_frost_iron": 6, "seal_fals": 700}},
	"contract_cellar": {"name_ar": "سرداب العقود", "pos": Vector2(1400, 5000), "arena": Rect2(800, 4550, 1200, 900), "monsters": ["sand_crawler", "shahid_alhibr", "kalb_alahd", "heat_blower", "shahid_alhibr", "kalb_alahd"], "reward": {"tome_lightning": 5, "seal_fals": 700}},
	"seat_vault": {"name_ar": "قبو المقاعد", "pos": Vector2(-7200, -5000), "arena": Rect2(-7800, -5350, 1200, 800), "monsters": ["hamsa_saghira", "haris_alfaragh", "hamsa_saghira", "haris_alfaragh", "hamsa_saghira", "haris_alfaragh"], "reward": {"tome_void": 5, "seal_fals": 800}},
	"tide_archive": {"name_ar": "أرشيف الغرق العميق", "pos": Vector2(-7200, 5000), "arena": Rect2(-7800, 4550, 1200, 800), "monsters": ["shahid_alhibr", "thuban_albarq", "haris_alarchive", "qadi_ghariq", "thuban_albarq", "shahid_alhibr"], "reward": {"mat_tide_ink": 6, "seal_fals": 800}},
	"root_cave": {"name_ar": "كهف الجذر العميق", "pos": Vector2(-7200, -2200), "arena": Rect2(-7800, -2650, 1200, 900), "monsters": ["jidhr_jai", "ramad_mashi", "haris_albawwar", "jidhr_jai", "ramad_mashi", "haris_albawwar"], "reward": {"mat_root_small_heart": 1, "seal_fals": 900}},
}

const FR_WARDENS := {
	"nebula": {"id": "warden_nebula", "name_ar": "حارس السديم", "name_en": "Nebula Warden", "pos": Vector2(8800, -3800), "arena": Rect2(8520, -4070, 560, 540), "hp": 3120, "shield": 180, "dmg": 36, "acc": 38, "def": 26, "speed": 72.0, "file": "btv_boss_warden_nebula", "seals": 1600, "xp": 6500, "loot": "armor_nebula_cloak", "weak_ar": "أشعل مرايا المواقد الثلاثة لتعميه", "weak_en": "Light the three brazier mirrors to blind him"},
	"salt": {"id": "warden_salt", "name_ar": "أمير الملح", "name_en": "Prince of Salt", "pos": Vector2(9000, 300), "arena": Rect2(8720, 30, 560, 540), "hp": 4080, "shield": 200, "dmg": 40, "acc": 40, "def": 30, "speed": 66.0, "file": "btv_boss_warden_salt", "seals": 1900, "xp": 7500, "loot": "wpn_salt_sword", "weak_ar": "بلّل أحواض الملح الثلاثة لتكسر قشرته", "weak_en": "Wet the three salt basins to break his crust"},
	"reed": {"id": "warden_reed", "name_ar": "سيّدة القصب", "name_en": "Lady of the Reeds", "pos": Vector2(9000, 4200), "arena": Rect2(8720, 3930, 560, 540), "hp": 3600, "shield": 190, "dmg": 38, "acc": 40, "def": 28, "speed": 70.0, "file": "btv_boss_warden_reed", "seals": 1800, "xp": 7000, "loot": "wpn_reed_spear", "weak_ar": "ارمِ الطُعم عند الأحواض الثلاثة لتطفو مكشوفة", "weak_en": "Cast bait at the three basins so she floats exposed"},
	"anvil": {"id": "warden_anvil", "name_ar": "حدّاد القمم", "name_en": "Smith of the Peaks", "pos": Vector2(3800, -4400), "arena": Rect2(3520, -4670, 560, 540), "hp": 4200, "shield": 220, "dmg": 44, "acc": 42, "def": 34, "speed": 60.0, "file": "btv_boss_warden_anvil", "seals": 2200, "xp": 9000, "loot": "wpn_anvil_hammer", "weak_ar": "دع يده تعلق في جليد السندان ثم اكسر مفاصلها", "weak_en": "Let his hand catch in the anvil ice, then break its joints"},
	"canyon": {"id": "warden_canyon", "name_ar": "كاتب الآبار", "name_en": "Scribe of the Wells", "pos": Vector2(3600, 4600), "arena": Rect2(3320, 4330, 560, 540), "hp": 3800, "shield": 210, "dmg": 42, "acc": 44, "def": 32, "speed": 68.0, "file": "btv_boss_warden_canyon", "seals": 2100, "xp": 8500, "loot": "wpn_well_quill", "weak_ar": "قاطع كتابة العقد وحطّم مكاتبه الثلاثة", "weak_en": "Interrupt the contract writing and smash his three desks"},
	"balcony": {"id": "warden_balcony", "name_ar": "حارس الشرفة", "name_en": "Balcony Warden", "pos": Vector2(-8000, -4400), "arena": Rect2(-8280, -4670, 560, 540), "hp": 4600, "shield": 240, "dmg": 46, "acc": 44, "def": 36, "speed": 70.0, "file": "btv_boss_warden_balcony", "seals": 2400, "xp": 10000, "loot": "armor_balcony", "weak_ar": "اكسر المقاعد الباردة الثلاثة لتعرّيه", "weak_en": "Break the three cold seats to bare him"},
	"drowned": {"id": "warden_drowned", "name_ar": "قاضي المدّ", "name_en": "Judge of the Tide", "pos": Vector2(-8000, 4400), "arena": Rect2(-8280, 4130, 560, 540), "hp": 4400, "shield": 230, "dmg": 45, "acc": 43, "def": 34, "speed": 66.0, "file": "btv_boss_warden_drowned", "seals": 2300, "xp": 9500, "loot": "wpn_tide_hammer", "weak_ar": "فعّل قضبان البرق الثلاثة ليصعقه المدّ", "weak_en": "Charge the three lightning rods so the tide shocks him"},
	"waste_deep": {"id": "warden_waste_deep", "name_ar": "جذر البوار", "name_en": "Root of Ruin", "pos": Vector2(-8000, 0), "arena": Rect2(-8280, -270, 560, 540), "hp": 5200, "shield": 260, "dmg": 50, "acc": 46, "def": 38, "speed": 58.0, "file": "btv_boss_warden_waste_deep", "seals": 2800, "xp": 12000, "loot": "mat_root_small_heart", "weak_ar": "أشعل مواقد الجذور الثلاثة ليُكشف قلبه", "weak_en": "Light the three root braziers so his heart is laid bare"},
}


# v2.3 boss lairs: fixed level ladder, signature, heart, pet, key, themed mobs.
# bridge/throne/rootheart/tower keep existing gates (no lair key).
const BOSS_LAIR := {
	"bridge": {"name_ar": "حارس الجسر", "name_en": "Bridge Keeper", "level": 3, "echo_level": 6, "rank": 1, "region": "valley", "key": "", "signature": "wpn_crossing_hammer", "heart": "heart_bridge", "pet": "pet_ash_pup", "family": "foundry", "prop_ar": "المراسي الباردة الأربع", "prop_en": "The four cold anchors", "mobs": ["crawler", "dancer", "blower"], "arena": Rect2(1970, 180, 560, 540), "weak_ar": "اكسر المراسي الباردة الأربع", "weak_en": "Break the four cold anchors"},
	"nassaj": {"name_ar": "نسّاج الظلّ", "name_en": "Shadow Weaver", "level": 10, "echo_level": 14, "rank": 1, "region": "forest", "key": "key_lair_forest", "signature": "wpn_darkwood_bow", "heart": "heart_nassaj", "pet": "pet_shadow_owl", "family": "cave_forest", "prop_ar": "نول الظلال المعلّقة", "prop_en": "Loom of hanging shadows", "mobs": ["ayn_alzill", "nasij_saghir", "difdaa_alatma", "haris_alsitar"], "arena": Rect2(1720, -720, 560, 540), "weak_ar": "أشعل المواقد لتقلّص ظلّه", "weak_en": "Light the braziers to shrink his shadow"},
	"ghawwas": {"name_ar": "الغوّاص", "name_en": "The Diver", "level": 18, "echo_level": 24, "rank": 2, "region": "marsh", "key": "key_lair_marsh", "signature": "wpn_diver_spear", "heart": "heart_ghawwas", "pet": "pet_copper_crab", "family": "cave_marsh", "prop_ar": "جرس نحاسي نصف غارق", "prop_en": "Half-drowned copper bell", "mobs": ["ghatis_saghir", "saratan_alnuhas", "sayyad_alqasab", "wahsh_altin"], "arena": Rect2(1720, 1080, 560, 540), "weak_ar": "اقرع الجرس واستعمل الطُعم", "weak_en": "Ring the bell and use the bait"},
	"marid": {"name_ar": "المارِد", "name_en": "The Marid", "level": 28, "echo_level": 34, "rank": 2, "region": "desert", "key": "key_lair_desert", "signature": "wpn_shadow_dagger", "heart": "heart_marid", "pet": "pet_sahd_falcon", "family": "ruin_desert", "prop_ar": "بئر جافة بأثر ماء", "prop_en": "Dry well with a trace of water", "mobs": ["sand_crawler", "shade_thief", "heat_blower", "bone_camel"], "arena": Rect2(-1080, 180, 560, 540), "weak_ar": "اسقِ البئر وقف في الظلّ", "weak_en": "Give the well to drink and stand in the shade"},
	"banna": {"name_ar": "البنّاء", "name_en": "The Builder", "level": 38, "echo_level": 44, "rank": 3, "region": "heights", "key": "key_lair_heights", "signature": "wpn_builder_hammer", "heart": "heart_banna", "pet": "pet_frost_pup", "family": "foundry", "prop_ar": "سندان جليد بيد متجمّدة", "prop_en": "Ice anvil with a frozen hand", "mobs": ["frost_wolf", "foundry_guard", "ice_sculptor", "iron_bear"], "arena": Rect2(1770, -1620, 560, 540), "weak_ar": "اكسر مفاصل يده المتجمّدة", "weak_en": "Break the joints of his frozen hand"},
	"katib": {"name_ar": "كاتب العهد", "name_en": "Scribe of the Covenant", "level": 48, "echo_level": 52, "rank": 4, "region": "ruins", "key": "key_lair_ruins", "signature": "wpn_storm_pen", "heart": "heart_katib", "pet": "pet_ink_wisp", "family": "ruin", "prop_ar": "مكتب وختم شمع", "prop_en": "Desk and wax seal", "mobs": ["shahid_alhibr", "kalb_alahd", "thuban_albarq", "qadi_ghariq"], "arena": Rect2(-2080, 630, 560, 540), "weak_ar": "حطّم مكاتب العقد وفعّل القضبان", "weak_en": "Smash the contract desks and charge the rods"},
	"seventh": {"name_ar": "الملك السابع", "name_en": "The Seventh King", "level": 55, "echo_level": 58, "rank": 4, "region": "throne", "key": "", "signature": "crown_void", "heart": "heart_seventh", "pet": "pet_throne_hound", "family": "ruin_void", "prop_ar": "مسمار الختم وحامل تاج فارغ", "prop_en": "Seal Nail and empty crown bearer", "mobs": ["zill_al_arsh", "hamsa_saghira", "haris_alfaragh"], "arena": Rect2(-2080, -1620, 560, 540), "weak_ar": "اكسر المقاعد الباردة حول العرش", "weak_en": "Break the cold seats around the throne"},
	"rootheart": {"name_ar": "قلب الجذر", "name_en": "Rootheart", "level": 60, "echo_level": 60, "rank": 5, "region": "waste", "key": "", "signature": "wpn_heartroot_maul", "heart": "heart_rootheart", "pet": "pet_root_sprout", "family": "cave_ash", "prop_ar": "جذر ينبض تحت الأرض", "prop_en": "Beating root under the earth", "mobs": ["jidhr_jai", "ramad_mashi", "haris_albawwar"], "arena": Rect2(-2980, 380, 560, 540), "weak_ar": "أشعل مواقد الجذور", "weak_en": "Light the root braziers"},
	"nebula": {"name_ar": "حارس السديم", "name_en": "Nebula Warden", "level": 35, "echo_level": 40, "rank": 3, "region": "nebula", "key": "key_lair_nebula", "signature": "armor_nebula_cloak", "heart": "heart_nebula", "pet": "pet_lantern_moth", "family": "cave_east", "prop_ar": "حلقة فوانيس معلّقة", "prop_en": "Ring of hanging lanterns", "mobs": ["ayn_alzill", "nasij_saghir", "difdaa_alatma", "haris_alsitar"], "arena": Rect2(8520, -4070, 560, 540), "weak_ar": "أشعل مرايا المواقد الثلاثة لتعميه", "weak_en": "Light the three brazier mirrors to blind him"},
	"salt": {"name_ar": "أمير الملح", "name_en": "Prince of Salt", "level": 40, "echo_level": 45, "rank": 3, "region": "salt", "key": "key_lair_salt", "signature": "wpn_salt_sword", "heart": "heart_salt", "pet": "pet_salt_gecko", "family": "ruin_white", "prop_ar": "عرش ملح وكوب جاف", "prop_en": "Salt throne and dry cup", "mobs": ["sand_crawler", "shade_thief", "heat_blower", "bone_camel"], "arena": Rect2(8720, 30, 560, 540), "weak_ar": "بلّل أحواض الملح الثلاثة لتكسر قشرته", "weak_en": "Wet the three salt basins to break his crust"},
	"reed": {"name_ar": "سيّدة القصب", "name_en": "Lady of the Reeds", "level": 44, "echo_level": 48, "rank": 3, "region": "reed", "key": "key_lair_reed", "signature": "wpn_reed_spear", "heart": "heart_reed", "pet": "pet_reed_heron", "family": "cave_marsh", "prop_ar": "جرس برونزي على حبال قصب", "prop_en": "Bronze bell on reed ropes", "mobs": ["ghatis_saghir", "saratan_alnuhas", "sayyad_alqasab", "wahsh_altin"], "arena": Rect2(8720, 3930, 560, 540), "weak_ar": "ارمِ الطُعم عند الأحواض الثلاثة لتطفو مكشوفة", "weak_en": "Cast bait at the three basins so she floats exposed"},
	"anvil": {"name_ar": "حدّاد القمم", "name_en": "Smith of the Peaks", "level": 45, "echo_level": 50, "rank": 3, "region": "anvil", "key": "key_lair_anvil", "signature": "wpn_anvil_hammer", "heart": "heart_anvil", "pet": "pet_ember_fox", "family": "foundry", "prop_ar": "حلقات سلسلة لم تكتمل", "prop_en": "Unfinished chain links", "mobs": ["frost_wolf", "foundry_guard", "ice_sculptor", "iron_bear"], "arena": Rect2(3520, -4670, 560, 540), "weak_ar": "دع يده تعلق في جليد السندان ثم اكسر مفاصلها", "weak_en": "Let his hand catch in the anvil ice, then break its joints"},
	"canyon": {"name_ar": "كاتب الآبار", "name_en": "Scribe of the Wells", "level": 48, "echo_level": 52, "rank": 4, "region": "canyon", "key": "key_lair_canyon", "signature": "wpn_well_quill", "heart": "heart_canyon", "pet": "pet_well_toad", "family": "ruin_desert", "prop_ar": "جدار دفاتر الآبار", "prop_en": "Wall of well ledgers", "mobs": ["sand_crawler", "shahid_alhibr", "kalb_alahd"], "arena": Rect2(3320, 4330, 560, 540), "weak_ar": "قاطع كتابة العقد وحطّم مكاتبه الثلاثة", "weak_en": "Interrupt the contract writing and smash his three desks"},
	"balcony": {"name_ar": "حارس الشرفة", "name_en": "Balcony Warden", "level": 55, "echo_level": 58, "rank": 4, "region": "balcony", "key": "key_lair_balcony", "signature": "armor_balcony", "heart": "heart_balcony", "pet": "pet_veil_cat", "family": "ruin_void", "prop_ar": "ثلاثة مقاعد باردة نحو الحجاب", "prop_en": "Three cold seats toward the Veil", "mobs": ["hamsa_saghira", "haris_alfaragh", "zill_al_arsh"], "arena": Rect2(-8280, -4670, 560, 540), "weak_ar": "اكسر المقاعد الباردة الثلاثة لتعرّيه", "weak_en": "Break the three cold seats to bare him"},
	"drowned": {"name_ar": "قاضي المدّ", "name_en": "Judge of the Tide", "level": 56, "echo_level": 60, "rank": 5, "region": "drowned", "key": "key_lair_drowned", "signature": "wpn_tide_hammer", "heart": "heart_drowned", "pet": "pet_storm_eel", "family": "ruin_drowned", "prop_ar": "منصّة قاضٍ تحت ماء يقطر", "prop_en": "Judge's platform under dripping water", "mobs": ["shahid_alhibr", "thuban_albarq", "haris_alarchive", "qadi_ghariq"], "arena": Rect2(-8280, 4130, 560, 540), "weak_ar": "فعّل قضبان البرق الثلاثة ليصعقه المدّ", "weak_en": "Charge the three lightning rods so the tide shocks him"},
	"waste_deep": {"name_ar": "جذر البوار", "name_en": "Root of Ruin", "level": 60, "echo_level": 60, "rank": 5, "region": "waste_deep", "key": "key_lair_waste_deep", "signature": "wpn_ruinroot_scythe", "heart": "heart_waste_deep", "pet": "pet_ash_beetle", "family": "cave_ash", "prop_ar": "شجرة جوفاء مليئة بالرماد", "prop_en": "Hollow tree full of ash", "mobs": ["jidhr_jai", "ramad_mashi", "haris_albawwar"], "arena": Rect2(-8280, -270, 560, 540), "weak_ar": "أشعل مواقد الجذور الثلاثة ليُكشف قلبه", "weak_en": "Light the three root braziers so his heart is laid bare"},
	"proud": {"name_ar": "الملك المتكبّر", "name_en": "The Proud King", "level": 58, "echo_level": 58, "rank": 5, "region": "tower", "key": "", "signature": "wpn_mirror_kingslayer", "heart": "heart_proud", "pet": "pet_mirror_wisp", "family": "tower", "prop_ar": "شظايا مرايا", "prop_en": "Mirror shards", "mobs": ["zill_al_arsh", "haris_alfaragh"], "arena": Rect2(3795, -2550, 560, 540), "weak_ar": "اكسر شظايا المرايا الحقيقية", "weak_en": "Break the true mirror shards"},
	"qabid": {"name_ar": "قابض الرماد", "name_en": "Grasper of Ash", "level": 60, "echo_level": 60, "rank": 5, "region": "tower", "key": "", "signature": "wpn_ashgrip_greatsword", "heart": "heart_qabid", "pet": "pet_cinder_imp", "family": "tower", "prop_ar": "فم المسبك الأول", "prop_en": "Mouth of the first foundry", "mobs": ["ramad_mashi", "haris_albawwar"], "arena": Rect2(3795, -2550, 560, 540), "weak_ar": "أطفئ المواقد أو أشعلها ضدّه في وقتها", "weak_en": "Put out the braziers, or light them against him at the right time"},
}
const RANK_AR := {1: "الرتبة الأولى", 2: "الرتبة الثانية", 3: "الرتبة الثالثة", 4: "الرتبة الرابعة", 5: "الرتبة الخامسة"}
const RANK_EN := {1: "First Rank", 2: "Second Rank", 3: "Third Rank", 4: "Fourth Rank", 5: "Fifth Rank"}
var lair_session: Dictionary = {} # active interior session (not saved)
var lair_door_sprites: Dictionary = {}
var lair_tool_ready := ""
var hero_weapon_spr: Sprite2D
var sig_hit_count := 0
var sig_marks: Dictionary = {}
var sig_stored_damage := 0
var sig_block_ready := true
var hero_pending_stats: Dictionary = {} # unconfirmed hero-screen allocation
var boss_splash_panel: Panel
var boss_splash_label: Label
var boss_splash_timer := 0.0
var boss_splash_seen: Dictionary = {} # session: splash once per boss, echo skips
var d1_seal_key := "" # D1 arena seal: story boss currently sealing its arena
var d1_seal_nodes: Array = [] # D1 seal edge polygons (world space)
var stat_badge: Label
var npc_quest_marks: Dictionary = {} # npc id -> Label "!"
var map_lair_pins: Array = [] # full-map discovered lair pins
var pet_flask_ready := true # well-toad extra flask use, refills at well/shrine
var fix_tick_acc := 0.0

const FR_EVENT_DEFS := {
	"whisper_ambush": {"name_ar": "كمين الهمس", "cooldown": 900, "body": "ظلالٌ تهمس باسمك من بين الطريق. تقاتل، تدفع، أم تُصغي؟"},
	"caravan": {"name_ar": "قافلة التاجر", "cooldown": 1200, "body": "قافلة متوقفة؛ التاجر يلوّح لك بحذر."},
	"veil_meteor": {"name_ar": "شهاب الحِجاب", "cooldown": 1800, "body": "شهابٌ سقط قريبًا، وحفرته تتوهّج."},
	"wounded_traveler": {"name_ar": "مسافر جريح", "cooldown": 900, "body": "مسافر جريح يستند إلى حجر ويطلب ماءً."},
	"veil_tear": {"name_ar": "تمزّق الحِجاب", "cooldown": 1500, "body": "تمزّقٌ صغير في الحِجاب يهمس ويتسع ببطء."},
	"puzzle_shrine": {"name_ar": "مزار اللغز", "cooldown": 2700, "body": "«ما الذي يمشي بلا قدمين ويترك أثرًا في كل بلدة؟»"},
	"honor_duel": {"name_ar": "مبارزة الشرف", "cooldown": 1200, "body": "مبارزٌ ينتظر عند الطريق ويعرض رهانًا شريفًا."},
	"treasure_guardian": {"name_ar": "حارس الكنز", "cooldown": 1800, "body": "حارسٌ ضخم يجلس على صندوقٍ قديم."},
	"monster_migration": {"name_ar": "هجرة الوحوش", "cooldown": 1500, "body": "قطيع وحوشٍ يعبر الطريق نحو سرٍّ ما."},
	"lost_pet": {"name_ar": "حيوان ضائع", "cooldown": 1200, "body": "جروٌ صغير يبكي قرب الحجارة."},
	"weather_surge": {"name_ar": "عاصفة المنطقة", "cooldown": 1800, "body": "عاصفة المنطقة تشتدّ؛ الغنائم أغنى والخطر أقرب."},
	"rare_beast": {"name_ar": "وحشٌ نادر", "cooldown": 2400, "body": "وحشٌ نادر يعبر الطريق، على ظهره غبارٌ يلمع. صِده، اتبعه، أو دعه يمضي."},
	"secret_seller": {"name_ar": "إشاعة: بائع الأسرار", "cooldown": 2700, "body": "إشاعة عن بائعٍ مقنّع يعرض همسًا بثمن. اتبع أثرها إن شئت."},
}

var fr_wardens: Dictionary = {}

var fr_warden_active = ""

var fr_weak_objects: Dictionary = {} # key -> [{pos,lit,timer,spr}]

var fr_secret_sprites: Dictionary = {}

var fr_dungeon_active = ""

var fr_dungeon_monsters: Array = []

var fr_event: Dictionary = {}

var fr_event_timer = 35.0

var fr_event_pity = 0

var fr_event_marker: Label

var fr_event_banner: Label

var fr_day_overlay: ColorRect

var fr_clock_label: Label

var fr_hero_shadow: Polygon2D

var fr_title_art: TextureRect

var fr_spatial_nodes: Dictionary = {}

var fr_spatial_props: Dictionary = {}

var fr_visible_nodes: Array = []

var fr_visible_props: Array = []

var fr_active_monsters: Array = []

var fr_active_timer = 0.0

var fr_node_tick = 0.0

var fr_last_chunk = Vector2i(99999, 99999)

var fr_proc_chunks: Dictionary = {}

var fr_spawn_queue: Array = []

var fr_depth_static_done = false

var fr_hero_tex_key = ""

var fr_chunk_radius = 1400.0

var fr_shake_timer = 0.0

var fr_stuck_timer = 0.0

var fr_last_safe_pos = Vector2(400, 680)

var fr_edit_mode = false

var fr_edit_banner: Label

var fr_edit_done: Button

var fr_touch_base: Dictionary = {}

var fr_discover_timer = 0.0

var fr_hazard_tick = 0.0

var fr_town_npc_sprites: Dictionary = {}


# ---------- P1-3: events into play ----------
# Every event's first button starts a short encounter (kill wave / duel / guarded
# cache / timed escort / hazard crossing / pet follow / trap zone / rumor travel).
# No reward is granted on the first click: payout happens only when the objective
# is played out (kill, timer in zone, or travel). Rewards scale by region index
# and void/storm-tier items are downgraded in starter regions. The one remaining
# menu-style event (secret_seller) is a rumor with a cut reward, paid on arrival.
const P13_REWARD_TABLE := {
	"whisper_ambush": [110, "mat_smoke_thread", 3, "ambush_defeated"],
	"caravan": [120, "food_ash_date", 2, "caravan_escorted"],
	"veil_meteor": [100, "mat_mirror_crystal", 3, "meteor_mined"],
	"wounded_traveler": [90, "mat_glowcap", 2, "traveler_carried"],
	"veil_tear": [120, "mat_void_thread", 2, "tear_sealed"],
	"puzzle_shrine": [80, "", 0, "puzzle_solved"],
	"honor_duel": [130, "item_potion", 1, "duel_won"],
	"treasure_guardian": [140, "gem_ember", 1, "guardian_fight"],
	"monster_migration": [110, "mat_warm_ash", 4, "migration_hunted"],
	"lost_pet": [80, "item_pet_food", 2, "pet_rescued"],
	"weather_surge": [130, "gem_storm", 1, "surge_faced"],
	"rare_beast": [140, "mat_ember_heart", 1, "rare_beast_hunted"],
	"secret_seller": [30, "mat_whisper_page", 1, "secret_bought"],
}


# ---------- Polish pass: inventory icons / texture budget / boss ceremony ----------
var polish_inv_nodes: Array = []

# P1-1 real inventory state
var inv_filter := "all"

var inv_sort := "power"

var inv_selected := ""

var inv_grid_buttons: Array = []

var inv_slot_labels: Array = []

var inv_detail_label: Label

var inv_detail_icon: TextureRect

var inv_action_btn: Button

const INV_EXTRA_AR := {"tool_simple_pickaxe": "معول بسيط", "tool_simple_axe": "فأس بسيطة",
	"tool_fishing_rod": "صنّارة صيد", "tool_copper_rod": "صنّارة نحاسية",
	"tool_iron_pickaxe": "معول حديدي", "tool_iron_axe": "فأس حديدية",
	"tool_void_pickaxe": "معول الفراغ", "tool_void_axe": "فأس الفراغ", "tool_void_rod": "صنّارة الفراغ",
	"tool_simple_hammer": "مطرقة بسيطة", "tool_iron_hammer": "مطرقة حديدية", "tool_void_hammer": "مطرقة الفراغ",
	"tool_simple_pot": "قدر بسيط", "tool_iron_pot": "قدر حديدي", "tool_void_pot": "قدر الفراغ",
	"map_valley": "خريطة الوادي", "key_rusty": "مفتاح صدئ"}

const INV_FILTERS := [["all", "الكل"], ["weapons", "أسلحة"], ["gear", "عتاد"],
	["consumables", "مستهلكات"], ["materials", "مواد"], ["special", "خاص"]]

const INV_SLOT_AR := {"weapon": "سلاح", "tome": "كتاب", "armor": "درع",
	"helm": "خوذة", "boots": "حذاء", "trinket": "تميمة"}

var polish_ceremony: Dictionary = {}

var polish_boss_seen := ""

var polish_boss_frac := 1.0

var polish_phase_seen := 1

var polish_shards_seen := -1

var a04_shard_seen_ids: Array = [] # A04: shard cutscene shown/queued once per id

var a04_pending_shards: Array = [] # A04: queued while a service/boss panel is open


# ---------- Tiles & Drops pass (_td_): premium tiles + world loot display ----------
# Lucas: "map tiles are so basic and drops should display the item".
# Tiles: 8 painted v05 variants/biome (tools/make_premium_tiles_v05.py),
# position-hash variant + tint, detail-overlay scatter (props density),
# soft biome transition blends at region borders. Drops: monster/boss loot
# falls in the world showing the actual item icon + Arabic name + count +
# rarity beam; magnet pickup grants it. Save flush prevents loot loss.
var td_drops: Array = []

var td_detail_count := 0

var td_transition_count := 0

var td_time := 0.0

const TD_BIOME_ALIAS := {"snow": "ice", "reed_bank": "marsh_mud", "web_ground": "forest_ground",
	"forge_floor": "iron_stone", "ruined_stone": "drowned_stone", "sand_cracked": "sand",
	"ice_cracked": "ice", "copper_salt_ground": "copper_salt_ground"}

const TD_DETAIL_BY_BIOME := {
	"ash_ground": ["pebbles", "crack", "rubble", "motes"],
	"scorched_ground": ["scorch", "crack", "motes", "pebbles"],
	"forest_ground": ["tuft_dark", "tuft_glow", "pebbles", "bones"],
	"marsh_mud": ["reeds", "tuft_glow", "pebbles"],
	"marsh_water": ["reeds", "sparkle"],
	"drowned_water": ["sparkle", "reeds"],
	"sand": ["bones", "pebbles", "crack"],
	"copper_salt_ground": ["sparkle", "pebbles", "crack"],
	"ice": ["sparkle", "crack", "pebbles"],
	"frost_rock": ["sparkle", "rubble", "pebbles"],
	"iron_stone": ["rubble", "crack", "pebbles"],
	"ember_rock": ["scorch", "motes", "crack"],
	"drowned_stone": ["rubble", "crack", "pebbles"],
	"void_floor": ["crack", "motes", "rubble"],
	"waste_ash": ["bones", "rubble", "crack", "pebbles"],
}

const TD_RARITY := {
	"common": {"name_ar": "عادي", "color": Color("#D8D2C4")},
	"uncommon": {"name_ar": "غير شائع", "color": Color("#5E9E4E")},
	"rare": {"name_ar": "نادر", "color": Color("#6FC7E8")},
	"epic": {"name_ar": "ملحمي", "color": Color("#B678E8")},
	"legendary": {"name_ar": "أسطوري", "color": Color("#F2B544")},
}


# ================= SCREENSHOT INSPECT-FIX CYCLE (_shot_) =================
# Lucas: team must SEE the game. Rendered hub/combat/boss/menus locally
# (tests/shot_cycle.gd), inspected vs premium/Vampire's Fall world bar.
# Fixes below + stall ring / cobble path / inventory icon sizing above.
var shot_dim: ColorRect


# ================= SCREENSHOT CYCLE 2 (_sc2_) =================
# Painted stalls/forge/bridge props (v04 routing above), premium minimap,
# skills icon cards, ember ground desaturate/dechecker (assets rebuilt by
# tools/make_painted_props_sc2.py). Render-inspect-fix-verify, local only.
var sc2_minimap_overlay: TextureRect

var sc2_minimap_frame: Panel

var sc2_minimap_pill: Panel

var sc2_skill_nodes: Array = []

var sc2_skills_shown := false


# ================= UI/HUD/TOUCH/WORLD CLEANUP (_ui_) =================
# Lucas exact spec (screenshot audit 608588): dedupe potion, left utility
# drawer, clean 4-button radial, hotbar/clock/status/subtitle fixes, idle
# opacity + enlarged hitboxes, y-sort/ground layer/contact shadows/camera.
# Arabic RTL + combat/gathering logic untouched; append-only overrides.
var ui_clock_pill: Panel

var ui_subtitle_scrim: Panel

var ui_drawer_panel: Panel

var ui_drawer_toggle: Button

var ui_drawer_open := false # P1-4: calm HUD, drawer closed by default

var ui_ground_layer: Node2D

var ui_shadow_count := 0

const UI_COMBAT_IDS := ["attack", "dodge", "heavy", "interact", "class_skill"]

var class_skill_cd := 0.0 # S05, declared here so HUD tick (earlier in chain) can read it

const UI_DRAWER_IDS := ["mount", "pet", "tome"]


# ================= MINIMAP POLISH (_map_) =================
# Lucas: bronze/gold rounded frame + docked الخريطة header, silhouettes/
# roads (paths lighter, buildings darker, water distinct), directional
# player arrow, color icons (NPC/forge/stalls/quest), tap -> fullscreen
# world map. Append-only overrides; logic/RTL untouched.
var map_header: Panel

var map_header_line: Panel

var map_detail: TextureRect

var map_detail_tex: ImageTexture

var map_arrow: Polygon2D

var map_arrow_outline: Polygon2D

var map_markers: Array = [] # {node, pos, kind}

var map_quest_marker: Polygon2D

var map_tap_btn: Button

var map_full: Control

var map_full_arrow: Polygon2D

var map_full_quest: Polygon2D

var map_full_open := false
# W03 fog/secrets/pins
var map_fog_cells: Array = [] # ColorRect per 36x24 cell, idx order
var map_poi_nodes: Array = [] # {node,pos,kind,id}
var map_dyn_nodes: Array = [] # secret + pin marks, rebuilt on refresh
var map_mini_fog: Array = [] # 18x12 minimap fog rects
var map_mini_dyn: Array = [] # minimap pin marks
var w03_reveal_timer := 0.0
var w03_pin_color := 0
var map_mini_cache_key := "" # R05: minimap fog/pin rebuild key (revealed+pins+scale+visible)
const W03_PIN_COLORS := [Color("#FF5DA2"), Color("#2EC4B6"), Color("#FFD94D")]

const MAP_FRAME_POS := Vector2(16, 112)

const MAP_FRAME_SIZE := Vector2(176, 145) # mo: header 30 + map 101 + padding

const MAP_INNER_POS := Vector2(20, 148)

const MAP_INNER_SIZE := Vector2(168, 101)

const MAP_FULL_INNER := Rect2(110, 124, 1120, 672)


# ================= QATIR PERSPECTIVE (_qp_) =================
# Lucas spec: large character by hub forge was tall front-facing v04 with
# feet 48px below its logical pos. v05 is a 3/4 top-down re-render
# (tools/make_qatir_topdown_v05.py): head/shoulders prominent, torso/legs
# foreshortened. Wrapper origin = bottom of feet, y-sort on, soft oval
# contact shadow alpha 0.35, LINEAR filtering like illustrated world.
var qp_done := false

var qp_wrapper: Node2D

var qp_sprite: Sprite2D

var qp_shadow: Polygon2D



# ================= QUICK POLISH (_pol2_) =================
# Lucas screenshot 608591: (1) stats line overlapped resource icon row ->
# VBoxContainer separation=6 (stats label above, resource HBox below);
# (2) hotbar كتاب count -> corner badge; (3) delete top-center grey/blue
# compass/radar circle (hub flame cracked-circle decal; minimap الخريطة
# handles navigation); (4) brighten أدوات drawer icons/labels.
var pol2_status_vbox: VBoxContainer

var pol2_resource_row: HBoxContainer

var pol2_tome_badge: Panel

var pol2_tome_badge_label: Label

var pol2_radar_removed := 0



# ================= VF2-STUDY HUB ATMOSPHERE (_vf2_) =================
# Lucas: show Vampire's Fall 2 screenshot to team. Mood lessons only,
# original art: unified muddy ground wash over checker tiles, muted
# weathered stalls, timber houses framing village, warm light pools
# vs cool ambient, clutter props, contact shadows. No copying.
var vf2_done := false

var vf2_stalls_muted := 0

var vf2_houses := 0

var vf2_clutter := 0

var vf2_light_pools: Array = []

var vf2_wash := 0



# ================= VF3 WORLD DRESSING (_vf3_) =================
# VF2 reference lessons applied, original art only: worn lighter paths,
# ash shrine landmark, region braziers + light pools, drifting region
# fog, stone-bronze panel texture. No copying.
var vf3_done := false

var vf3_paths := 0

var vf3_braziers := 0

var vf3_panels := 0

var vf3_fog: Array = []

var vf3_fog_alpha := 0.0


# ================= AGENT BRAINSTORM BEST SET (_idea_) =================
# 120 ideas (24 x visuals/sound/gameplay/UI/controls), scored vs pillars.
# Chosen: hit-stop+combo+pity, perfect dodge, input buffer+stick dodge,
# region grade+embers+dust, low-HP vignette, shard pips, cooldown flash,
# rotating regional bonus (deterministic, offline, advantage never gate).
var idea_done := false

var idea_grade: ColorRect

var idea_vignette: Array = []

var idea_pips: Label

var idea_combo_label: Label

var idea_bonus_label: Label

var idea_motes: Array = []

var idea_dust: Array = []

var idea_combo := 0

var idea_combo_timer := 0.0

var idea_kills_since_pity := 0

var idea_dodge_buffer := 0.0
var attack_buffer := 0.0 # K01
var heavy_buffer := 0.0 # K01
var heat_marks := 0 # K05 heat/quench 0..3

var idea_perfect_done := false

var idea_slow_until := 0

var idea_dust_timer := 0.0

var idea_prev_dodge_cd := 0.0

var idea_time := 0.0

const IDEA_BONUS_REGIONS := ["valley", "forest", "marsh", "desert", "heights", "ruins", "throne"]

const IDEA_BONUS_AR := {"valley": "وادي الجَمْر", "forest": "غابة العُتْمَة", "marsh": "سَبْخَة النُّحاس", "desert": "صحراء الصَّهْد", "heights": "مرتفعات الحديد", "ruins": "أطلال المدينة الغارقة", "throne": "عرش الحِجاب"}

const IDEA_GRADE := {"hub": Color(1.0, 0.62, 0.30, 0.05), "valley": Color(1.0, 0.45, 0.20, 0.06), "forest": Color(0.20, 0.55, 0.35, 0.07), "marsh": Color(0.25, 0.60, 0.55, 0.07), "desert": Color(1.0, 0.80, 0.40, 0.06), "heights": Color(0.55, 0.65, 0.90, 0.06), "ruins": Color(0.30, 0.45, 0.80, 0.07), "throne": Color(0.60, 0.30, 0.85, 0.08), "waste": Color(0.70, 0.70, 0.65, 0.06)}


# ================= VF QUALITY MATCH (_vfq_) =================
# Lucas 2026-12-29: NPCs incomplete, mobs not top-down, match competitor
# quality (Vampire's Fall reference lessons, original art only): complete
# small characters at world scale, dense vegetation/rocks, soft ground,
# large circular ornate buttons, minimal top HUD, grounded shadows.
var vfq_done := false

var vfq_veg := 0

var vfq_shadows: Dictionary = {}

var vfq_npc_cache: Array = [] # P3-4: filtered NPC prop entries, rebuilt if prop count changes

var vfq_npc_cache_size := -1

var hubfix_shuaa_entry: Dictionary = {} # P3-4 cached شُعَاع prop entry

var hubfix_shadow_color_done := false

const VFQ_CHAR_SCALE := 0.62 # 128x192 painted -> ~79x119 world px, complete body


# ================= VISUAL REPAIR BOTH SCREENSHOTS (_vr_) =================
# Lucas 2026-12-29 hub+combat: white jagged/pale nodes+rocks, grey slab
# strip vs dark scorched ground, tile seams, flat bush stickers, clutter,
# detached shadows, loot covering hero, HUD overlap. Asset-source grades
# in tools/visual_repair_pass.py; here: terrain seam crossfade widened,
# unified prop/veg grade+filtering, softer contact shadows, hero read,
# slimmer status card with no text overlap, quieter minimap.
var vr_done := false

var vr_seam := 0

var vr_props := 0


# ================= MASTER VISUAL OVERHAUL (_mo_) =================
# Lucas 2026-12-29 MASTER TASK + clarification: Dark Fantasy Jinn world/
# art/identity already created — NO new art direction, NO new/replacement
# assets, NO medieval reinterpretation. Technical quality of EXISTING art:
# rendering/seams/integration/layering/shadows/lighting in existing
# palette (tools/master_overhaul_pass.py grades existing sprites in
# place) + mobile HUD/control redesign preserving functions/Arabic/save.
var mo_done := false

var mo_world_done := false

var mo_clutter_quieted := 0

var mo_seam := 0


# ================= FIGHT ANIMATIONS (_fa_) =================
# Lucas 2026-12-29 "Fix it": hero attack frames were one static front
# pose (directional variants = same body + baked gold arc) held 0.25s,
# no combo/heavy/dodge/hurt/death motion, feet read floating.
# Painted directional v05 cycles (Agent Sprite Forge sheets, 64 frames:
# idle/walk/atk1-3/heavy/dodge/hurt/death x 4 dirs, sole y176) +
# light procedural lunge/arc (design kept):
# 3-hit directional combo (anticipation -> strike lunge -> recover),
# sweeping weapon arc in facing direction, heavy windup/slam, dodge
# lean + ghost trail, hurt recoil/flash, death-frame ghost at death
# spot. Mechanics/cadence/damage unchanged; transform pivots at feet
# (frame anchor y186, scale 0.62) so boots never leave the ground.
var fa_state := ""

var fa_t := 0.0

var fa_dur := 0.0

var fa_combo := 0

var fa_combo_window := 0.0

var fa_dir := Vector2.RIGHT

var fa_arc: Polygon2D

var fa_ring: Polygon2D

var fa_ghosts: Array = []

var fa_ghost_timer := 0.0

var fa_death: Sprite2D

var fa_death_t := 0.0

const FA_FEET := 53.9 # region-cropped frame (sole y176, centre y89)*0.62


# ================= SPRITE FORGE AUDIT UPGRADE (_sf_) =================
# Division audit 2026-12-29: HUD arbiter, subtitle lifetime, bar clamp,
# speaker portraits, NPC idle cycle, pet/mount move frames + shadows,
# boss/pet/mount contact shadows, fog delta/interior gate.
var sf_status_text := ""

var sf_status_t := 0.0

var sf_last_msec := 0

var sf_npc_phase := -1 # R05: town NPC idle frames only change on 900ms phase

var sf_pet_frame := "" # R05: pet frame path only re-resolved on change


# ================= TOWN HOUSES / COLLISION (_fxc_) =================
# Task C-towns audit: hub timber houses (3, _vf2_), ash shrine, well,
# barrels/crates/fences/forge and every merchant stall (hub ring 6 +
# Shuaa + stable + 6 x 7 FR towns = 50) were visual-only; _obstacles()
# only covered flame/anvil/hub NPCs/bank/board/nodes/mobs. Towns had
# no houses at all. Fix: feet-space Rect2 footprints (front-wall strip,
# so walking behind a house/stall still y-sorts correctly), resolved
# for player (hook in _resolve_collision) and mobs (hook in
# _update_monster). Town NPCs teleport on schedules; every schedule
# spot is asserted clear of footprints in smoke. Thin lantern posts /
# braziers stay passable by design (posts, not walls; one sits on the
# spawn path). Closed decorative doors: doorstep slab + warm threshold
# reads as entry, footprint stays solid (no interior to enter).
var fxc_done := false

var fxc_rects: Array = [] # Array[Rect2] feet-space footprints

var fxc_houses := 0

var fxc_stalls := 0

var fxc_doorsteps := 0

const FXC_HUB_HOUSES := [Vector2(120, 300), Vector2(400, 292), Vector2(680, 300)]


# ================= FIX-REMAINING A (_fx_) =================
# Task A-leftover 2026-12-29: framing, stale messages, boss dialogue queue,
# loot presentation, tower readability, controls, forest fog. Append-only
# helpers + 5 one-line hooks (see HANDOVER/report): _ready awakening,
# start_new_game _fx_awakening(), _vs_say _fx_say(), _unhandled_input
# _fx_dialogue_tap(), _sync_boss_portrait _fx_tick() after _sf_tick().
# Arabic stays LTR layout_direction, right/center aligned; mechanics,
# Jinn identity, Progression/Narrative separation untouched.
var fx_done := false

var fx_prev_region := ""

var fx_prev_vt := ""

var fx_prev_boss := false

var fx_prev_status := ""

var fx_dlg_queue: Array = [] # [{line, blip}] sequential boss/NPC barks

var fx_dlg_current := ""

var fx_dlg_age := 0.0

var fx_move_t := 0.0

var fx_drawer_auto := false

var fx_safe_t := 0.0

var fx_scan_t := 0.0

var fx_in_combat := false

var h03_combat_hud := false # H03: stats/seals/etc hidden while in combat

var fx_interact_locked := true

var fx_lock: Control

var fx_stick_backing: Panel

var fx_tower_rim: Array = []

var fx_tower_floor: Polygon2D

var fx_tower_bottom_shifted := 0

const FX_AWAKENING := "استيقظتَ في عَتَبَة الرَّماد."


# ================= HUB SCREENSHOT FIXES (_hubfix_) =================
# Lucas hub audit: action icons readable, no padlock in safe hub, heavy
# icon = equipped weapon, no floating icon under swap, quick-bar bright
# + no duplicate tome, bonus pill, stalls toned/varied, dirt-border
# feathered, blue NPC scale/outline, contact shadows, crab out of hub.
var hubfix_done := false

var hubfix_bonus_pill: Panel

var hubfix_stalls := 0

var hubfix_shadows := 0

var hubfix_seam := 0

var hubfix_relocated := 0


# ================= LIVE TITLE BACKGROUND (_lt_) =================
# Lucas: like Curse of Aros, title shows live parts of the game.
# Original implementation: the already-built hub world stays visible
# behind the menu — slow camera pan, wandering valley mobs, NPC idle
# bob, ember motes — under a light dim + menu backing for readability.
# No copied assets; performance: ~10 mobs + 40 particles, title only.
var lt_done := false

var lt_active := false

var lt_time := 0.0

var lt_dim: ColorRect

var lt_backing: Panel

var lt_particles: CPUParticles2D

var lt_npc_base: Dictionary = {}

var lt_cam_center := Vector2(520, 470)


# ================= ARABIC CHARACTER NAMING (_name_) =================
# Lucas: user names the character in Arabic; ONLY Arabic letters accepted
# (Latin/digits/symbols rejected with Arabic message). New Game -> name
# entry panel (LineEdit, right-aligned, virtual keyboard on Android);
# empty = default smith name. Name lives in ProgressionData.hero_name
# (save v11, old saves migrate to default); HUD pill under status card;
# NPC lines use {hero} token substituted in _vs_say; rename from pause.
const NAME_DEFAULT := "حَدّاد الرماد"

const NAME_SUGGESTIONS := ["حَدّاد الرماد", "سيف الدين", "نور الهدى", "طارق الحديد", "ليث الرماد", "قمر الدين", "حارس الجمر", "زين العابدين"]

var name_done := false

var name_rename := false

var name_suggest_i := 0

var name_dim: ColorRect

var name_panel: Panel

var name_title: Label

var name_edit: LineEdit

var name_error: Label

var name_confirm_btn: Button

var name_hud_pill: Panel

var name_hud_label: Label

var name_rename_btn: Button


# ================= INTRO STORY CINEMATIC (_intro_) =================
# Lucas: intro = Seal Shards story + Arabic voiceover, no player/hero mention.
# 41s Theora (Godot-native VideoStreamTheora) 1280x720 (P3-3) from existing key
# art + hub shot, throne music in-file, Arabic subtitles overlaid here
# (crisp shaping, hero name inserted). Plays after Arabic name entry,
# before new game; skippable (button / Android Back); replayable from
# title (المقدمة button). Offline, no codec plugin needed.
const INTRO_PATH := "res://assets/video/intro.ogv"

const INTRO_SUBS := [
	[0.0, "كان الختم واحدًا، يحرس الحِجاب العظيم بين العالمين. ثم انكسر إلى سبع قطع من نار ورماد."],
	[9.5, "حارس الجسر: «الشظية لي... والجسر لي!»"],
	[12.9, "نسّاج الظلّ: «الظلّ يحفظ سرّي.»"],
	[15.1, "الغوّاص: «المدّ لا يردّ ما أخذ.»"],
	[18.2, "المارِد: «الصهد لا يرحم.»"],
	[20.6, "البنّاء: «الحديد يبني عرشي!»"],
	[23.3, "كاتب العهد: «العهد مكتوب... لا يُمحى.»"],
	[26.1, "الملك السابع: «العرش اكتمل... والوعد كان الفخّ.»"],
	[29.8, "وعد الهمّاس كل ملك بما يشتهي، وتحقّق الوعد... وكان الوعد هو الفخ. ثلاث شظايا تكفي لفتح باب العرش."],
]

var intro_done := false

var intro_playing := false

var intro_pending_name := ""

var intro_hero_name := ""

var intro_bg: ColorRect

var intro_player: VideoStreamPlayer

var intro_sub: Label

var intro_skip_btn: Button

var intro_replay_btn: Button


# ================= BOSS MECHANISMS (_bm_) =================
# Unique hybrid mechanism per king/warden/tower boss (Lucas 2026-12-29).
# Research: boss-mechanisms-2026-12-29.md (100+ top-down games catalogued).
# Original patterns only: telegraph -> dodge -> punish. Weaknesses unchanged.
const BM_DEFS := {
	"bridge": {"name": "حارس الجسر", "mech": "رنين السلاسل", "hint": "ممرات الرنين تتبدّل — قف في الفجوة، واكسر المراسي", "dmg": 12, "cd": 7.0, "color": Color(0.95, 0.62, 0.18, 0.34)},
	"nassaj": {"name": "نسّاج الظلّ", "mech": "انكماش الظلّ", "hint": "الظلّ ينكمش حولك — اهرب إلى نور المواقد", "dmg": 18, "cd": 8.0, "color": Color(0.45, 0.25, 0.75, 0.38)},
	"ghawwas": {"name": "الغوّاص", "mech": "حلقات المدّ", "hint": "حلقات المدّ تتّسع — اعبر الفجوة أو قف عند الطُعم", "dmg": 20, "cd": 7.5, "color": Color(0.15, 0.65, 0.75, 0.34)},
	"marid": {"name": "المارِد", "mech": "سراب الحرارة", "hint": "ممرات السراب تحرق — الظلّ والبئر ملاذك", "dmg": 24, "cd": 7.0, "color": Color(0.98, 0.45, 0.12, 0.34)},
	"banna": {"name": "البنّاء", "mech": "سندانات ساقطة", "hint": "رقعة السندانات تتبدّل — لا تقف على المربّع المضيء", "dmg": 28, "cd": 8.0, "color": Color(0.55, 0.75, 0.95, 0.34)},
	"katib": {"name": "كاتب العهد", "mech": "سطور العقد", "hint": "سطور الحبر تدور — اقطعها من الفجوة وقاطع كتابته", "dmg": 26, "cd": 7.5, "color": Color(0.20, 0.35, 0.85, 0.36)},
	"seventh": {"name": "الملك السابع", "mech": "مرسوم العرش", "hint": "مرسوم العرش صليبٌ دوّار — المقاعد الباردة تكسره", "dmg": 32, "cd": 8.5, "color": Color(0.85, 0.25, 0.55, 0.34)},
	"rootheart": {"name": "قلب الجذر", "mech": "ممرات الجذور", "hint": "الجذور تزحف من الحواف — المواقد تحرقها", "dmg": 30, "cd": 8.0, "color": Color(0.35, 0.75, 0.30, 0.34)},
	"proud": {"name": "الملك المتكبّر", "mech": "شظايا المرآة", "hint": "شظايا المرآة تنفجر حولك — السكون في النور يعميه", "dmg": 26, "cd": 7.5, "color": Color(0.95, 0.85, 0.35, 0.34)},
	"qabid": {"name": "قابض الرماد", "mech": "دوّامة الرماد", "hint": "الدوّامة تسحبك ومطر الجمر يسقط — أشعل المواقد", "dmg": 30, "cd": 8.0, "color": Color(0.95, 0.35, 0.15, 0.34)},
	"nebula": {"name": "حارس السديم", "mech": "سقوط النجوم", "hint": "كوكبات النجوم تسقط بترتيبها — راقب اللمعة الأولى", "dmg": 26, "cd": 7.5, "color": Color(0.55, 0.45, 0.98, 0.36)},
	"salt": {"name": "أمير الملح", "mech": "أشواك القشرة", "hint": "أشواك الملح تتناوب — بلّل الأحواض لتكسر قشرته", "dmg": 28, "cd": 7.5, "color": Color(0.95, 0.92, 0.80, 0.36)},
	"reed": {"name": "سيّدة القصب", "mech": "موجة القصب", "hint": "موجة الماء تجتاح القاعة — قف خلف الفجوة", "dmg": 26, "cd": 7.0, "color": Color(0.20, 0.80, 0.55, 0.34)},
	"anvil": {"name": "حدّاد القمم", "mech": "مطارق المسبك", "hint": "خطوط المطارق تتقاطع — دع يده تعلق في الجليد", "dmg": 30, "cd": 8.0, "color": Color(0.98, 0.60, 0.20, 0.34)},
	"canyon": {"name": "كاتب الآبار", "mech": "صدى الآبار", "hint": "الآبار تنفجر حيث وقفتَ — لا تتوقّف أبدًا", "dmg": 28, "cd": 6.5, "color": Color(0.30, 0.70, 0.90, 0.36)},
	"balcony": {"name": "حارس الشرفة", "mech": "ريح الشرفة", "hint": "الريح تدفعك والشظايا تسقط — اكسر المقاعد الباردة", "dmg": 30, "cd": 7.5, "color": Color(0.75, 0.85, 0.98, 0.34)},
	"drowned": {"name": "قاضي المدّ", "mech": "حكم المدّ", "hint": "حلقات الحكم تنكمش نحوك — قضبان البرق تصعقه", "dmg": 30, "cd": 7.5, "color": Color(0.15, 0.45, 0.95, 0.36)},
	"waste_deep": {"name": "جذر البوار", "mech": "قبضة الجذور", "hint": "الجذور تقبض حيث تقف — تحرّك وأشعل المواقد", "dmg": 34, "cd": 7.0, "color": Color(0.55, 0.35, 0.15, 0.38)},
}

var bm_key := ""

var bm_timer := 4.0

var bm_step := 0

var bm_zones: Array = [] # {poly,pos,radius,rect,timer,dmg,acc,hit}

var bm_seen: Dictionary = {}

var bm_past_pos: Array = []

var bm_wind_dir := Vector2.RIGHT


# ================= TYPHON FIRE LOGO (_tf_) =================
# Lucas: dragon throws fire, short animation. Godot boot splash is static,
# so this plays first in-game over title: TYPHON company logo only (no game
# name), dragon fire-breath particles from mouth, 2.8s, tap/Back skips.
var tf_done := false

var tf_playing := false

var tf_start_ms := 0

var tf_bg: ColorRect

var tf_logo: TextureRect

var tf_fire: CPUParticles2D

var tf_embers: CPUParticles2D

var tf_glow: ColorRect

var tf_skip_btn: Button



# ================= VERIFICATION RISKS (_vrisk_) =================
# Staged boot loading, New Game overwrite warning. Save/future/atomic and
# Back handling are patched in their original functions above.
var vrisk_boot_ready := false

var vrisk_boot_layer: CanvasLayer

var vrisk_boot_bg: ColorRect

var vrisk_boot_label: Label

var vrisk_boot_bar_bg: ColorRect

var vrisk_boot_bar: ColorRect

var vrisk_overwrite_confirmed := false

var vrisk_warn_done := false

var vrisk_warn_dim: ColorRect

var vrisk_warn_panel: Panel

var vrisk_warn_label: Label

var vrisk_warn_yes: Button

var vrisk_warn_no: Button


# ================= P0-7 SCREEN FIT / SAFE AREA (_p07_) =================
# project.godot uses stretch aspect="expand": the world viewport grows to
# the real aspect (20:9 -> 2000x900 logical, 4:3 -> 1600x1200) instead of
# letterboxing. All HUD controls are authored once in a 1600x900 design
# space; this module maps that design space uniformly into the real
# DisplayServer safe area (notch / rounded corners / gesture bands) via
# the CanvasLayer transform, so no control can sit under a notch and the
# existing layout, Arabic text and touch targets keep their proportions.
# Full-screen dims/overlays are counter-expanded to cover the whole
# expanded viewport; the intro video and TYPHON logo keep their design
# rect (correct aspect, centred in the safe area, black bg fills rest).
const P07_DESIGN_SIZE := Vector2(1600, 900)

var p07_viewport_rect := Rect2(Vector2.ZERO, P07_DESIGN_SIZE)

var p07_safe_rect := Rect2(Vector2.ZERO, P07_DESIGN_SIZE)

var p07_hud_scale := 1.0

var p07_hud_offset := Vector2.ZERO

var p07_last_key := ""


# ================= COMBAT FEEL P1-5 (_cf_) =================
# Soft lock / tap-to-target, real 3-hit combo, family active skills on the
# heavy button, ground telegraph decals, elemental projectile textures,
# hit-stop on crit/kill. Original mechanics; locked pillars unchanged.
var cf_lock_ref: Dictionary = {}

var cf_lock_tapped := false

var cf_combo_step := 0

var cf_combo_window := 0.0

var cf_swing_mult := 1.0

var cf_last_skill := ""

var cf_telegraphs: Dictionary = {}

var h04_rings: Dictionary = {} # H04 ground rings by monster instance id

var h04_hero_ring: Line2D

var cf_lock_marker: Polygon2D

var cf_skill_fx: Array = []


# ================= P1-4 CALM HUD + HELP (_p14_) =================
# Master plan P1-4: default layout is stick, attack, dodge, heavy,
# interact, potion, pause (8th) + أدوات drawer. Mount/pet/tome/save/
# inventory/skills/minimap (plus swap/food/lantern) live in the drawer,
# closed by default. Bonus pill sits under the minimap, not top-center.
# Help page opens from title and pause; Back closes help first.
var p14_done := false

var p14_help_open := false

var p14_help_dim: ColorRect

var p14_help_panel: Panel

var p14_help_title: Label

var p14_help_body: Label

var p14_help_close_btn: Button

var p14_title_help_btn: Button

var p14_pause_help_btn: Button

var p14_drawer_map_btn: Button

const P14_DRAWER_CELL := Vector2(84, 56)

const P14_HELP_TEXT_EN := "Touch:\nJoystick: move\nAttack: hold for combos\nDodge: quick evade; Iron Strike breaks shields\nInteract: talk, gather, open; Potion: quick heal\nTools: bag, skills, map, mount, companion, tome, save, swap weapon, food, lantern\nPause: settings and help\n\nKeyboard:\nWASD or arrows: move\nSpace or J: attack; K or Shift: dodge; L: Iron Strike\nE: interact; C: craft at anvil; Q: swap weapon\nI: bag; T: skills; M: minimap; R: mount\n1 to 4: potion, food, tome, lantern\nShift+3: choose tome\nF5: save; F6: load; Esc: pause or back"
const P14_HELP_TEXT := "باللمس:\nعصا التحكم: الحركة\nهجوم: اضغط مطوّلًا للهجوم المتتابع\nتفادي: مراوغة سريعة، وضربة الحديد: ضربة ثقيلة تكسر الدروع\nتفاعل: حديث وجمع وفتح، وجرعة: علاج سريع\nأدوات: الحقيبة والمهارات والخريطة والمطية والرفيق والكتاب والحفظ وتبديل السلاح والطعام والفانوس\nإيقاف: الإعدادات والمساعدة\n\nبلوحة المفاتيح:\nWASD أو الأسهم: الحركة\nمسافة أو J: هجوم، وK أو Shift: تفادي، وL: ضربة الحديد\nE: تفاعل، وC: صنع عند السندان، وQ: تبديل السلاح\nI: الحقيبة، وT: المهارات، وM: الخريطة المصغرة، وR: المطية\n1 إلى 4: الجرعة والطعام والكتاب والفانوس\nShift مع 3: اختيار الكتاب\nF5: حفظ، وF6: تحميل، وEsc: إيقاف أو رجوع"


# ================= P2-7 REPLAY GOALS (_p27_) =================
# Collection log (mobs/fish/pets/boss drops), boss log (kills/fastest/drops),
# tower floor modifiers, NG+ extra boss pattern layer, 3 offline daily goals
# from the device date. No FOMO: dailies never expire a streak, rewards are
# seals only, nothing gates progress. State lives in ProgressionData.
const P27_TOWER_MODS := {
	"ember_rain": {"name_ar": "مطر الجمر", "desc_ar": "وحوش البرج أصلب (+٤٠٪ صحة) والغنيمة أغنى", "hp": 1.4, "reward": 1.5},
	"swift_wind": {"name_ar": "ريح سريعة", "desc_ar": "وحوش البرج أسرع (+٣٠٪) والغنيمة أغنى", "hp": 1.0, "speed": 1.3, "reward": 1.4},
	"glass_veil": {"name_ar": "حجاب زجاجي", "desc_ar": "ضرر البرج أعلى (+٣٥٪) والغنيمة أغنى بكثير", "hp": 1.15, "dmg": 1.35, "reward": 1.8},
	"ash_famine": {"name_ar": "مجاعة الرماد", "desc_ar": "لا جرع داخل البرج، والغنيمة مضاعفة", "hp": 1.2, "reward": 2.0, "no_potion": true},
}

const P27_DAILY_POOL := [
	{"id": "hunt_crawler", "kind": "hunt", "target": "crawler", "need": 8, "reward": 120, "text_ar": "اصطد ٨ جمرات زاحفة"},
	{"id": "hunt_dancer", "kind": "hunt", "target": "dancer", "need": 6, "reward": 150, "text_ar": "اصطد ٦ من سعالي الدخان"},
	{"id": "hunt_any", "kind": "hunt", "target": "", "need": 15, "reward": 200, "text_ar": "اهزم ١٥ وحشًا أيًّا كان"},
	{"id": "fish_any", "kind": "fish", "target": "", "need": 4, "reward": 140, "text_ar": "اصطد ٤ سمكات"},
	{"id": "gather_any", "kind": "gather", "target": "", "need": 10, "reward": 130, "text_ar": "اجمع ١٠ موارد من العقد"},
	{"id": "craft_any", "kind": "craft", "target": "", "need": 3, "reward": 160, "text_ar": "اصنع ٣ أشياء"},
	{"id": "boss_any", "kind": "boss", "target": "", "need": 1, "reward": 400, "text_ar": "اهزم زعيمًا أو صداه"},
	{"id": "tower_floor", "kind": "tower", "target": "", "need": 2, "reward": 250, "text_ar": "أتمم طابقين في برج الحجاب"},
]

var p27_tower_mod := ""

var p27_fight_key := ""

var p27_fight_start_msec := 0

var p27_fight_inv: Dictionary = {}


# ================= P2-4 BOARD + QUEST TRACKER (_p24_) =================
# Regional board for every region: hunt / gather / craft / elite / dungeon /
# boss_echo. Default generation follows the player's combat-level band;
# town boards pass their own region. Zero story gates: tasks are optional,
# any region can be generated explicitly, rewards never gate progress.
# Task target_pos is stored as [x, y] so old JSON saves stay compatible.
var p24_tracker_panel: Panel

var p24_tracker_label: Label

var p24_tracker_done := false



# ================= P2-1 TOWN REBUILD (_p21_) =================
# Seven real settlements: 5 building footprints each (2 existing houses +
# workshop/storehouse/guard post), physical well/forge/board/shrine, two
# patrolling guards, a 620px safe zone with no hostile spawns/aggro, four
# distinct named NPCs, regional prop sets and one unique local service.
# Layouts/prop sets differ per town; existing Jinn art identity is preserved.
const P21_SAFE_RADIUS := 620.0

const P21_TOWNS := {
	"lantern_town": {"service_id": "lantern_enchanter", "service_ar": "مسحّر الفوانيس", "layout_id": "lantern_ring", "prop_set": "lantern_glow",
		"buildings": [Vector2(-430, 80), Vector2(430, 60), Vector2(0, 350)],
		"services": {"well": Vector2(-255, 255), "forge": Vector2(255, -125), "board": Vector2(-255, -125), "shrine": Vector2(0, -200)},
		"props": ["btv_prop_lantern_post_v05", "btv_prop_brazier_v05", "btv_prop_darkwood_tree_v01", "btv_prop_lantern_post_v05", "btv_prop_barrels_v05", "btv_prop_fence_v05"]},
	"salt_market": {"service_id": "caravan_rotating_stock", "service_ar": "بضاعة القافلة المتجددة", "layout_id": "salt_cross", "prop_set": "salt_caravan",
		"buildings": [Vector2(-410, -40), Vector2(420, 150), Vector2(-80, 360)],
		"services": {"well": Vector2(255, 255), "forge": Vector2(-255, 245), "board": Vector2(255, -125), "shrine": Vector2(0, -200)},
		"props": ["btv_prop_salt_deposit_v01", "btv_prop_barrels_v05", "btv_prop_crates_v05", "btv_mx_prop_signpost_v01", "btv_prop_desert_palm_v01", "btv_prop_fence_v05"]},
	"reed_port": {"service_id": "reed_cooking_trainer", "service_ar": "مدرّبة طبخ القصب", "layout_id": "reed_quay", "prop_set": "reed_quay",
		"buildings": [Vector2(-450, 160), Vector2(400, -70), Vector2(90, 350)],
		"services": {"well": Vector2(-255, -125), "forge": Vector2(255, 255), "board": Vector2(-255, 255), "shrine": Vector2(0, -200)},
		"props": ["btv_prop_reed_clump_v01", "btv_prop_fishing_pool_v01", "btv_prop_crates_v05", "btv_prop_fence_v05", "btv_prop_barrels_v05", "btv_prop_lantern_post_v05"]},
	"mine_village": {"service_id": "mine_smithing_trainer", "service_ar": "مدرّب حدادة المناجم", "layout_id": "mine_terrace", "prop_set": "mine_works",
		"buildings": [Vector2(-390, 190), Vector2(450, 110), Vector2(-140, 340)],
		"services": {"well": Vector2(255, -125), "forge": Vector2(-255, -125), "board": Vector2(255, 255), "shrine": Vector2(0, -200)},
		"props": ["btv_prop_iron_node_v01", "btv_prop_frost_pine_v01", "btv_prop_anvil_v04", "btv_prop_barrels_v05", "btv_prop_crates_v05", "btv_prop_brazier_v05"]},
	"well_town": {"service_id": "well_guide_water", "service_ar": "دليل الآبار والماء", "layout_id": "well_court", "prop_set": "well_oasis",
		"buildings": [Vector2(-440, 20), Vector2(410, 190), Vector2(40, 365)],
		"services": {"well": Vector2(0, 255), "forge": Vector2(255, -125), "board": Vector2(-255, 255), "shrine": Vector2(0, -200)},
		"props": ["btv_prop_old_well_v01", "btv_prop_desert_palm_v01", "btv_prop_shade_pillar_v01", "btv_prop_crates_v05", "btv_prop_barrels_v05", "btv_mx_prop_signpost_v01"]},
	"balcony_outpost": {"service_id": "void_scribe_memory", "service_ar": "كاتبة الفراغ والذاكرة", "layout_id": "balcony_watch", "prop_set": "balcony_void",
		"buildings": [Vector2(-420, 130), Vector2(430, -30), Vector2(-40, 350)],
		"services": {"well": Vector2(255, 255), "forge": Vector2(-255, -125), "board": Vector2(255, -125), "shrine": Vector2(0, -200)},
		"props": ["btv_prop_cold_seat_v01", "btv_prop_veil_crack_v01", "btv_prop_archive_pillar_v01", "btv_prop_lantern_post_v05", "btv_prop_brazier_v05", "btv_prop_fence_v05"]},
	"tide_town": {"service_id": "tide_salvage_archive", "service_ar": "أرشيف حطام المدّ", "layout_id": "tide_archive_yard", "prop_set": "tide_salvage",
		"buildings": [Vector2(-400, -80), Vector2(440, 170), Vector2(120, 340)],
		"services": {"well": Vector2(-255, 255), "forge": Vector2(255, -125), "board": Vector2(-255, -125), "shrine": Vector2(0, -200)},
		"props": ["btv_prop_archive_pillar_v01", "btv_prop_contract_desk_v01", "btv_prop_lightning_rod_v01", "btv_prop_barrels_v05", "btv_prop_crates_v05", "btv_prop_lantern_post_v05"]},
}

const P21_BUILDING_KINDS := ["workshop", "storehouse", "guard_post"]

const P21_BUILDING_AR := ["ورشة", "مخزن", "بيت الحراسة"]

const P21_SERVICE_AR := {"well": "بئر البلدة", "forge": "مسبك البلدة", "board": "لوح مهام البلدة", "shrine": "مقام البلدة"}

var p21_done := false

var p21_buildings := 0

var p21_service_props := 0

var p21_guards: Array = []

var p21_safe_relocated := 0

var p21_last_unique_service := ""


# ================= P2-2 dungeon rebuild =================
# Interiors with walls/path, traps, 2 waves + mini-boss, chest, locked exit,
# free emergency escape (gate menu / pause escape / death / load never soft-lock).
const P22_DEFS := {
	"mirror_cave": {"family": "cave", "variant": 0, "miniboss_type": "haris_alsitar", "miniboss_name": "حارس المرآة الكبرى", "trap_ar": "شظايا مرآة"},
	"salt_mine": {"family": "cave", "variant": 1, "miniboss_type": "bone_camel", "miniboss_name": "جمل الملح العتيق", "trap_ar": "أشواك ملح"},
	"diver_grotto": {"family": "cave", "variant": 2, "miniboss_type": "wahsh_altin", "miniboss_name": "وحش الطين الغارق", "trap_ar": "دوّامة طين"},
	"foundry_heart": {"family": "foundry", "variant": 0, "miniboss_type": "iron_bear", "miniboss_name": "دبّ المسبك", "trap_ar": "فتحة لهب"},
	"contract_cellar": {"family": "ruin", "variant": 1, "miniboss_type": "kalb_alahd", "miniboss_name": "كلب العهد الأكبر", "trap_ar": "حبر حارق"},
	"seat_vault": {"family": "ruin", "variant": 2, "miniboss_type": "haris_alfaragh", "miniboss_name": "حارس المقاعد الباردة", "trap_ar": "صقيع الفراغ"},
	"tide_archive": {"family": "ruin", "variant": 0, "miniboss_type": "qadi_ghariq", "miniboss_name": "قاضي الأرشيف الغارق", "trap_ar": "قضبان برق"},
	"root_cave": {"family": "foundry", "variant": 2, "miniboss_type": "haris_albawwar", "miniboss_name": "جذر البوار الحارس", "trap_ar": "جذور شائكة"},
}

var fr_dungeon_wave := 0

var fr_dungeon_miniboss: Dictionary = {}

var fr_dungeon_exit_unlocked := false

var fr_dungeon_chest_claimed := false

var fr_dungeon_walls: Array = []

var fr_dungeon_traps: Array = []

var fr_dungeon_interior: Node2D = null

var fr_dungeon_chest_spr: Sprite2D = null

var fr_dungeon_gate_spr: Sprite2D = null



# ================= P2-6 QUEST ENGINE (_qst_) =================
# Data-driven story quests: res://data/quests.json (root quests.json copy
# byte-identical, tools/make_quests.py). 1 main chain, 7 regional chains,
# 24 side quests, 18 boss pre/aftermath quests. Objective types are exactly
# kill / gather / craft / talk / light / enter. State lives in
# NarrativeData.quest_state (additive save field); quests react to
# progression and NEVER gate regions, bosses, shards or crafting — deeds
# done before accepting a quest still count (story follows the player).
var qst_data: Dictionary = {}

var qst_by_id: Dictionary = {}

var qst_loaded := false

var qst_filter := "story" # N05: chronicle first

var qst_tick_timer := 0.0
