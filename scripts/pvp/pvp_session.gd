extends Node
## 全局课堂双人答题 PVP 会话管理：题库独立防偷看分配 + 植物/僵尸/水晶全数值持久化配置

signal stats_changed
signal bank_changed

const SAVE_STATS_PATH := "user://pvp_custom_stats_v1.json"
const SAVE_PVE_STATS_PATH := "user://pve_custom_stats_v1.json"
const SAVE_PVE_PROGRESS_PATH := "user://pve_progress_v1.json"
const SAVE_BANK_PATH := "user://pvp_question_bank_v1.json"

## 当前是否为独立 PVE 经典版（通过导出特性 pve_edition、命令行 --pve 或 MainGamePve 场景激活）
var is_pve_edition: bool = false
## PVE 冒险模式当前关卡 ID ("1-1" ~ "5-10")、已通关记录与自定义7卡阵容
var current_level_id: String = "1-1"
var cleared_levels: Dictionary = {}
var custom_plant_deck: Array[int] = []
var open_level_select_on_ready: bool = false

## 首期客户指定的 7 大经典植物（对应 CharacterRegistry.PlantType 枚举值）
const PLANT_ORDER: Array[int] = [
	CharacterRegistry.PlantType.P001PeaShooterSingle, # 1 普通豌豆射手
	CharacterRegistry.PlantType.P023TorchWood,        # 23 火炬树桩
	CharacterRegistry.PlantType.P006SnowPea,          # 6 寒冰豌豆射手
	CharacterRegistry.PlantType.P035CornPult,         # 35 玉米投手
	CharacterRegistry.PlantType.P018Squash,           # 18 窝瓜
	CharacterRegistry.PlantType.P004WallNut,          # 4 普通坚果
	CharacterRegistry.PlantType.P040MelonPult,        # 40 西瓜投手
]

## 首期客户指定的 7 大经典僵尸（对应 CharacterRegistry.ZombieType 枚举值）
const ZOMBIE_ORDER: Array[int] = [
	CharacterRegistry.ZombieType.Z001Norm,        # 1 普通僵尸
	CharacterRegistry.ZombieType.Z003Cone,        # 3 路障僵尸
	CharacterRegistry.ZombieType.Z005Bucket,      # 5 铁桶僵尸
	CharacterRegistry.ZombieType.Z004PoleVaulter, # 4 撑杆跳僵尸
	CharacterRegistry.ZombieType.Z016Jackbox,     # 16 小丑僵尸
	CharacterRegistry.ZombieType.Z006Paper,       # 6 报纸僵尸
	CharacterRegistry.ZombieType.Z024Gargantuar,  # 24 巨人僵尸
]

const PLANT_CARD_KEYS := {
	1: "peashooter",
	23: "torchwood",
	6: "snowpea",
	35: "kernelpult",
	18: "squash",
	4: "wallnut",
	40: "melonpult",
}

const ZOMBIE_CARD_KEYS := {
	1: "normal",
	3: "conehead",
	5: "buckethead",
	4: "polevault",
	16: "jackinthebox",
	6: "newspaper",
	24: "gargantuar",
}

var cfg: Dictionary = {}
var bank: Array[Dictionary] = []
var plant_deck: Array[int] = []
var zombie_deck: Array[int] = []
var current_q := {
	"plant": null,
	"zombie": null,
}
var quiz_stats := {
	"plant_correct": 0,
	"plant_wrong": 0,
	"zombie_correct": 0,
	"zombie_wrong": 0,
}
## 纯鼠标一键四选一辅助开关：开启后连数学计算题也会自动生成4个近似数字供鼠标1键点选
var all_quiz_choice_mode: bool = false


func _ready() -> void:
	if not cfg.has("global"):
		is_pve_edition = OS.has_feature("pve_edition") or OS.get_cmdline_user_args().has("--pve")
		cfg = get_default_config()
		_load_saved_stats()
	_load_pve_progress()
	bank = get_default_question_bank()
	_load_saved_bank()
	reset_quiz_for_new_match()


func get_stats_save_path() -> String:
	return SAVE_PVE_STATS_PATH if is_pve_edition else SAVE_STATS_PATH


func set_edition_mode(pve: bool) -> void:
	if is_pve_edition == pve and cfg.has("global"):
		return
	is_pve_edition = pve
	cfg = get_default_config()
	_load_saved_stats()
	if is_pve_edition:
		_load_pve_progress()
	stats_changed.emit()


func _load_pve_progress() -> void:
	if not FileAccess.file_exists(SAVE_PVE_PROGRESS_PATH):
		return
	var txt := FileAccess.get_file_as_string(SAVE_PVE_PROGRESS_PATH)
	var parsed = JSON.parse_string(txt)
	if parsed is Dictionary:
		var cid := str(parsed.get("current_level_id", "1-1"))
		if PveLevels.get_level_by_id(cid).get("id", "") == cid:
			current_level_id = cid
		var cl = parsed.get("cleared_levels", {})
		if cl is Dictionary:
			cleared_levels = cl.duplicate(true)


func _save_pve_progress() -> void:
	var f := FileAccess.open(SAVE_PVE_PROGRESS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"current_level_id": current_level_id,
			"cleared_levels": cleared_levels,
		}, "\t"))
		f.close()


func get_current_level() -> Dictionary:
	return PveLevels.get_level_by_id(current_level_id)


func get_pve_scene_path_for_current_level() -> String:
	var lv := get_current_level()
	return str(PveLevels.SCENE_PATHS.get(str(lv.get("scene", "front")), PveLevels.SCENE_PATHS["front"]))


func get_active_plant_deck() -> Array[int]:
	if not is_pve_edition:
		return PLANT_ORDER.duplicate()
	if custom_plant_deck.size() == 7:
		return custom_plant_deck.duplicate()
	var lv := get_current_level()
	var res: Array[int] = []
	for pid in lv.get("plants", PLANT_ORDER):
		res.append(int(pid))
	return res


func set_custom_plant_deck(deck: Array[int]) -> void:
	custom_plant_deck.clear()
	for pid in deck:
		if not custom_plant_deck.has(int(pid)):
			custom_plant_deck.append(int(pid))
		if custom_plant_deck.size() >= 7:
			break


func clear_custom_plant_deck() -> void:
	custom_plant_deck.clear()


func select_pve_level(level_id: String, reset_custom_deck: bool = true) -> String:
	var lv := PveLevels.get_level_by_id(level_id)
	current_level_id = str(lv["id"])
	if reset_custom_deck:
		custom_plant_deck.clear()
	_save_pve_progress()
	return str(PveLevels.SCENE_PATHS.get(str(lv["scene"]), PveLevels.SCENE_PATHS["front"]))


func mark_level_cleared(level_id: String) -> void:
	cleared_levels[level_id] = true
	_save_pve_progress()


func is_level_cleared(level_id: String) -> bool:
	return bool(cleared_levels.get(level_id, false))


func get_cleared_count() -> int:
	var cnt := 0
	for k in cleared_levels.keys():
		if bool(cleared_levels[k]):
			cnt += 1
	return cnt


func get_default_config() -> Dictionary:
	var plants_map := {}
	var all_p_meta := PveLevels.get_all_plant_meta()
	for pid in PveLevels.ALL_PLANT_ORDER:
		var m: Dictionary = all_p_meta[pid]
		var entry := m.duplicate(true)
		entry["unlock_questions"] = 1
		entry["start_unlocked"] = false
		plants_map[str(pid)] = entry

	# 保留 PVP/经典首发 7 种植物的精细默认参数
	plants_map["1"]["name"] = "普通豌豆射手"
	plants_map["1"]["short"] = "豌豆射手"
	plants_map["1"]["cooldown"] = 5.5
	plants_map["23"]["cooldown"] = 7.5
	plants_map["6"]["name"] = "寒冰豌豆射手"
	plants_map["6"]["cooldown"] = 6.5
	plants_map["35"]["cooldown"] = 6.5
	plants_map["18"]["cooldown"] = 18.0
	plants_map["4"]["name"] = "普通坚果"
	plants_map["4"]["short"] = "普通坚果"
	plants_map["4"]["cooldown"] = 15.0
	plants_map["40"]["cooldown"] = 9.0

	var zombies_map := {}
	var all_z_meta := PveLevels.get_all_zombie_meta()
	for zid in PveLevels.ALL_ZOMBIE_ORDER:
		var zm: Dictionary = all_z_meta[zid]
		var zentry := zm.duplicate(true)
		zentry["cost"] = 100
		zentry["cooldown"] = 6.0
		zentry["crystal_dmg"] = 45
		zentry["unlock_questions"] = 1
		zentry["start_unlocked"] = false
		zentry["pve_enabled"] = true
		zombies_map[str(zid)] = zentry

	# 保留 PVP 首发 7 种僵尸的精细费用/冷却/水晶伤害默认值
	var pvp_z_overrides := {
		"1":  {"cost": 50,  "cooldown": 3.5,  "crystal_dmg": 35},
		"3":  {"cost": 100, "cooldown": 5.5,  "crystal_dmg": 40},
		"5":  {"cost": 175, "cooldown": 8.5,  "crystal_dmg": 45},
		"4":  {"cost": 125, "cooldown": 8.0,  "crystal_dmg": 45},
		"16": {"cost": 150, "cooldown": 11.0, "crystal_dmg": 260, "early_prob": 35},
		"6":  {"cost": 125, "cooldown": 7.5,  "crystal_dmg": 55},
		"24": {"cost": 325, "cooldown": 18.0, "crystal_dmg": 240, "imp_hp": 270},
	}
	for zk in pvp_z_overrides.keys():
		for fk in pvp_z_overrides[zk].keys():
			zombies_map[zk][fk] = pvp_z_overrides[zk][fk]

	return {
		"global": {
			"plant_crystal_max_hp": 2000,
			"zombie_crystal_max_hp": 2000,
			"bullet_to_crystal_mult": 1.0,
			"initial_sun": 150,
			"initial_brain": 150,
			"sun_regen_amount": 25,
			"sun_regen_sec": 5.0,
			"brain_regen_amount": 25,
			"brain_regen_sec": 5.0,
			"unlock_gift_res": 25,
			"quiz_bonus_sun": 75,
			"quiz_bonus_brain": 75,
			"quiz_time_scale": 0.5,
			"auto_collect_sun": true,
			"pve_max_waves": 0,
			"pve_zombie_multy": 1,
			"pve_first_wave_delay": 10.0,
			"pve_enable_lawnmowers": true,
		},
		"plants": plants_map,
		"zombies": zombies_map,
	}


func get_default_question_bank() -> Array[Dictionary]:
	return [
		{"q": "12 × 8 等于多少？", "a": "96"},
		{"q": "15 × 6 等于多少？", "a": "90"},
		{"q": "144 ÷ 12 等于多少？", "a": "12"},
		{"q": "25 × 4 + 18 等于多少？", "a": "118"},
		{"q": "三角形的内角和是多少度？（仅填数字）", "a": "180"},
		{"q": "直角是多少度？（仅填数字）", "a": "90"},
		{"q": "7 的平方（7×7）等于多少？", "a": "49"},
		{"q": "9 的平方（9×9）等于多少？", "a": "81"},
		{"q": "1000 - 365 等于多少？", "a": "635"},
		{"q": "最小质数是几？", "a": "2"},
		{"q": "《静夜思》“举头望明月”的下一句首字是？（A.低 B.垂 C.思）", "a": "A"},
		{"q": "“春眠不觉晓”的作者是谁？（A.李白 B.孟浩然 C.杜甫）", "a": "B"},
		{"q": "“欲穷千里目”的下一句是？（A.黄河入海流 B.更上一层楼 C.一览众山小）", "a": "B"},
		{"q": "“谁知盘中餐，粒粒皆辛苦”描写哪种劳动？（A.捕鱼 B.种田 C.织布）", "a": "B"},
		{"q": "中国四大发明中用于辨别方向的是？（A.造纸术 B.指南针 C.火药）", "a": "B"},
		{"q": "水在标准大气压下沸腾是多少摄氏度？（仅填数字）", "a": "100"},
		{"q": "地球绕太阳公转一圈大约多少天？（A.30 B.365 C.24）", "a": "B"},
		{"q": "植物光合作用主要靠叶片中的什么色素？（A.叶绿素 B.花青素 C.胡萝卜素）", "a": "A"},
		{"q": "声音在真空中能传播吗？（A.能 B.不能）", "a": "B"},
		{"q": "磁铁同极靠近会怎样？（A.相互吸引 B.相互排斥）", "a": "B"},
		{"q": "英语单词 Apple 的中文意思是？（A.香蕉 B.苹果 C.橘子）", "a": "B"},
		{"q": "英语单词 Sun 的中文意思是？（A.月亮 B.星星 C.太阳）", "a": "C"},
		{"q": "英语中星期一 Monday 的首字母是？（A.M B.T C.S）", "a": "A"},
		{"q": "Good morning 用在一天中的什么时候？（A.早上 B.下午 C.晚上）", "a": "A"},
		{"q": "英语单词 Water 指的是什么？（A.火 B.水 C.风）", "a": "B"},
		{"q": "一年有几个季度？（仅填数字）", "a": "4"},
		{"q": "闰年的二月份有多少天？（仅填数字）", "a": "29"},
		{"q": "360 ÷ 9 等于多少？", "a": "40"},
		{"q": "正方形有几条对称轴？（仅填数字）", "a": "4"},
		{"q": "18 + 27 + 32 等于多少？", "a": "77"},
		{"q": "人体最大的解毒器官是什么？（A.心脏 B.肝脏 C.胃）", "a": "B"},
		{"q": "光在同种均匀介质中沿什么传播？（A.直线 B.曲线 C.折线）", "a": "A"},
		{"q": "我国的首都是哪座城市？（A.上海 B.北京 C.广州）", "a": "B"},
		{"q": "黄河注入我国哪个海？（A.渤海 B.黄海 C.南海）", "a": "A"},
		{"q": "1 小时等于多少分钟？（仅填数字）", "a": "60"},
		{"q": "8 × 125 等于多少？", "a": "1000"},
	]


func _merge_dict(target: Dictionary, patch: Dictionary) -> void:
	for k in patch.keys():
		if target.has(k) and target[k] is Dictionary and patch[k] is Dictionary:
			_merge_dict(target[k], patch[k])
		else:
			target[k] = patch[k]


func _load_saved_stats() -> void:
	var sp := get_stats_save_path()
	if not FileAccess.file_exists(sp):
		return
	var txt := FileAccess.get_file_as_string(sp)
	var parsed = JSON.parse_string(txt)
	if parsed is Dictionary:
		_merge_dict(cfg, parsed)


func set_quiz_time_scale(val: float) -> float:
	var clamped := snappedf(clampf(val, 0.0, 2.0), 0.05)
	cfg["global"]["quiz_time_scale"] = clamped
	save_stats()
	return clamped


func cycle_quiz_time_scale() -> float:
	var cur := float(cfg["global"].get("quiz_time_scale", 0.5))
	var stops := [1.0, 0.75, 0.5, 0.25, 0.0]
	var next_val := 1.0
	for i in range(stops.size()):
		if cur > stops[i] - 0.04:
			next_val = stops[(i + 1) % stops.size()]
			break
	return set_quiz_time_scale(next_val)


func format_speed_x(val: float) -> String:
	var s := "%.2f" % val
	while s.contains(".") and (s.ends_with("0") or s.ends_with(".")):
		s = s.left(s.length() - 1)
	return s + "x"


func format_quiz_speed_label(val: float) -> String:
	if val <= 0.001:
		return "暂停(0x)"
	if absf(val - 1.0) < 0.01:
		return "原速(1x)"
	return format_speed_x(val)


func save_stats() -> void:
	var f := FileAccess.open(get_stats_save_path(), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(cfg, "\t"))
		f.close()
	stats_changed.emit()


func reset_stats_to_default() -> void:
	cfg = get_default_config()
	var sp := get_stats_save_path()
	if FileAccess.file_exists(sp):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(sp))
	stats_changed.emit()


func reset_single_unit(category: String, unit_id: String) -> void:
	var def_cfg := get_default_config()
	if def_cfg.has(category) and def_cfg[category].has(unit_id):
		cfg[category][unit_id] = def_cfg[category][unit_id].duplicate(true)
		save_stats()


func apply_classroom_preset(preset_id: String) -> void:
	var base := get_default_config()
	if is_pve_edition:
		match preset_id:
			"standard":
				cfg = base
				cfg["global"]["pve_max_waves"] = 0
				cfg["global"]["pve_zombie_multy"] = 1
				cfg["global"]["pve_first_wave_delay"] = 10.0
			"blitz":
				cfg = base
				cfg["global"]["pve_max_waves"] = 10
				cfg["global"]["pve_zombie_multy"] = 1
				cfg["global"]["pve_first_wave_delay"] = 6.0
				cfg["global"]["initial_sun"] = 250
				cfg["global"]["sun_regen_sec"] = 3.5
				cfg["global"]["unlock_gift_res"] = 50
				for pid in cfg["plants"].keys():
					cfg["plants"][pid]["cooldown"] = snappedf(maxf(1.5, float(cfg["plants"][pid]["cooldown"]) * 0.7), 0.5)
			"endurance":
				cfg = base
				cfg["global"]["pve_max_waves"] = 30
				cfg["global"]["pve_zombie_multy"] = 2
				cfg["global"]["pve_first_wave_delay"] = 10.0
				cfg["global"]["initial_sun"] = 200
				cfg["global"]["quiz_bonus_sun"] = 100
			"all_unlocked":
				cfg = base
				cfg["global"]["pve_max_waves"] = 0
				cfg["global"]["pve_zombie_multy"] = 1
				for pid in cfg["plants"].keys():
					cfg["plants"][pid]["start_unlocked"] = true
		save_stats()
		return

	match preset_id:
		"standard":
			cfg = base
		"blitz":
			cfg = base
			cfg["global"]["plant_crystal_max_hp"] = 1200
			cfg["global"]["zombie_crystal_max_hp"] = 1200
			cfg["global"]["initial_sun"] = 250
			cfg["global"]["initial_brain"] = 250
			cfg["global"]["sun_regen_sec"] = 3.5
			cfg["global"]["brain_regen_sec"] = 3.5
			cfg["global"]["unlock_gift_res"] = 50
			for pid in cfg["plants"].keys():
				cfg["plants"][pid]["cooldown"] = snappedf(maxf(1.5, float(cfg["plants"][pid]["cooldown"]) * 0.7), 0.5)
			for zid in cfg["zombies"].keys():
				cfg["zombies"][zid]["cooldown"] = snappedf(maxf(1.5, float(cfg["zombies"][zid]["cooldown"]) * 0.7), 0.5)
		"endurance":
			cfg = base
			cfg["global"]["plant_crystal_max_hp"] = 3600
			cfg["global"]["zombie_crystal_max_hp"] = 3600
			cfg["global"]["initial_sun"] = 200
			cfg["global"]["initial_brain"] = 200
		"all_unlocked":
			cfg = base
			for pid in cfg["plants"].keys():
				cfg["plants"][pid]["start_unlocked"] = true
			for zid in cfg["zombies"].keys():
				cfg["zombies"][zid]["start_unlocked"] = true
	save_stats()


func import_stats_json_text(txt: String) -> bool:
	var parsed = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return false
	var base := get_default_config()
	_merge_dict(base, parsed)
	cfg = base
	save_stats()
	return true


func _load_saved_bank() -> void:
	if not FileAccess.file_exists(SAVE_BANK_PATH):
		return
	var txt := FileAccess.get_file_as_string(SAVE_BANK_PATH)
	var parsed = JSON.parse_string(txt)
	if parsed is Array and parsed.size() >= 2:
		var clean: Array[Dictionary] = []
		for item in parsed:
			if item is Dictionary and str(item.get("q", "")).strip_edges() != "":
				clean.append({"q": str(item["q"]).strip_edges(), "a": str(item.get("a", "")).strip_edges()})
		if clean.size() >= 2:
			bank = clean


func set_question_bank(new_list: Array[Dictionary]) -> void:
	if new_list.size() < 2:
		return
	bank = new_list.duplicate(true)
	var f := FileAccess.open(SAVE_BANK_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(bank, "\t"))
		f.close()
	plant_deck = _shuffled_indices()
	zombie_deck = _shuffled_indices()
	next_question("plant")
	next_question("zombie")
	bank_changed.emit()


func reset_question_bank() -> void:
	bank = get_default_question_bank()
	if FileAccess.file_exists(SAVE_BANK_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_BANK_PATH))
	plant_deck = _shuffled_indices()
	zombie_deck = _shuffled_indices()
	next_question("plant")
	next_question("zombie")
	bank_changed.emit()


func reset_quiz_for_new_match() -> void:
	quiz_stats = {
		"plant_correct": 0,
		"plant_wrong": 0,
		"zombie_correct": 0,
		"zombie_wrong": 0,
	}
	plant_deck = _shuffled_indices()
	zombie_deck = _shuffled_indices()
	next_question("plant")
	next_question("zombie")


func _shuffled_indices() -> Array[int]:
	var arr: Array[int] = []
	for i in range(bank.size()):
		arr.append(i)
	arr.shuffle()
	return arr


func extract_choices(q_text: String) -> Array[String]:
	var res: Array[String] = []
	var re := RegEx.new()
	re.compile("(?:^|[\\s(（/])([A-Da-d])[.、:：\\s]")
	for m in re.search_all(q_text):
		var ch := m.get_string(1).to_upper()
		if not res.has(ch):
			res.append(ch)
	if res.size() >= 2:
		return res
	return []


func _is_keypad_typable(ans: String) -> bool:
	var norm := normalize_answer(ans)
	if norm.is_empty():
		return true
	var allowed := "0123456789.-/ABCD"
	for i in range(norm.length()):
		if not allowed.contains(norm[i]):
			return false
	return true


func set_all_quiz_choice_mode(enabled: bool) -> void:
	if all_quiz_choice_mode == enabled:
		return
	all_quiz_choice_mode = enabled
	for side in ["plant", "zombie"]:
		var cur = current_q.get(side)
		if cur is Dictionary:
			current_q[side] = _build_question_entry(str(cur.get("q", "")), str(cur.get("a", "")))
	bank_changed.emit()


func toggle_all_quiz_choice_mode() -> bool:
	set_all_quiz_choice_mode(not all_quiz_choice_mode)
	return all_quiz_choice_mode


func apply_subject_preset_bank(subject_id: String) -> int:
	var list: Array[Dictionary] = []
	match subject_id:
		"math":
			list = [
				{"q": "12 × 8 等于多少？", "a": "96"},
				{"q": "15 × 6 等于多少？", "a": "90"},
				{"q": "144 ÷ 12 等于多少？", "a": "12"},
				{"q": "25 × 4 + 18 等于多少？", "a": "118"},
				{"q": "三角形的内角和是多少度？", "a": "180"},
				{"q": "直角是多少度？", "a": "90"},
				{"q": "7 的平方（7×7）等于多少？", "a": "49"},
				{"q": "9 的平方（9×9）等于多少？", "a": "81"},
				{"q": "1000 - 365 等于多少？", "a": "635"},
				{"q": "最小质数是几？", "a": "2"},
				{"q": "360 ÷ 9 等于多少？", "a": "40"},
				{"q": "正方形有几条对称轴？", "a": "4"},
				{"q": "18 + 27 + 32 等于多少？", "a": "77"},
				{"q": "8 × 125 等于多少？", "a": "1000"},
				{"q": "16 × 5 等于多少？", "a": "80"},
				{"q": "24 × 3 等于多少？", "a": "72"},
				{"q": "81 ÷ 9 + 15 等于多少？", "a": "24"},
				{"q": "长方形长8宽5，周长是多少？", "a": "26"},
			]
		"chinese":
			list = [
				{"q": "《静夜思》“举头望明月”下一句首字是？（A.低 B.垂 C.思）", "a": "A"},
				{"q": "“春眠不觉晓”的作者是谁？（A.李白 B.孟浩然 C.杜甫）", "a": "B"},
				{"q": "“欲穷千里目”的下一句是？（A.黄河入海流 B.更上一层楼 C.一览众山小）", "a": "B"},
				{"q": "“谁知盘中餐，粒粒皆辛苦”描写哪种劳动？（A.捕鱼 B.种田 C.织布）", "a": "B"},
				{"q": "“白毛浮绿水”的下一句是？（A.红掌拨清波 B.曲项向天歌 C.春江水暖鸭先知）", "a": "A"},
				{"q": "被称为“诗仙”的唐代诗人是？（A.杜甫 B.白居易 C.李白）", "a": "C"},
				{"q": "《西游记》的作者是谁？（A.罗贯中 B.吴承恩 C.施耐庵）", "a": "B"},
				{"q": "“飞流直下三千尺”描写的是哪座山？（A.泰山 B.庐山 C.黄山）", "a": "B"},
				{"q": "成语“亡羊补牢”中“牢”的意思是？（A.监狱 B.牲口圈 C.牢固）", "a": "B"},
				{"q": "“少壮不努力”的下一句首字是？（A.老 B.徒 C.空）", "a": "A"},
			]
		"science":
			list = [
				{"q": "中国四大发明中用于辨别方向的是？（A.造纸术 B.指南针 C.火药）", "a": "B"},
				{"q": "水在标准大气压下沸腾是多少摄氏度？", "a": "100"},
				{"q": "地球绕太阳公转一圈大约多少天？（A.30 B.365 C.24）", "a": "B"},
				{"q": "植物光合作用主要靠叶片中的什么色素？（A.叶绿素 B.花青素 C.胡萝卜素）", "a": "A"},
				{"q": "声音在真空中能传播吗？（A.能 B.不能）", "a": "B"},
				{"q": "磁铁同极靠近会怎样？（A.相互吸引 B.相互排斥）", "a": "B"},
				{"q": "人体最大的解毒器官是什么？（A.心脏 B.肝脏 C.胃）", "a": "B"},
				{"q": "光在同种均匀介质中沿什么传播？（A.直线 B.曲线 C.折线）", "a": "A"},
				{"q": "太阳系八大行星中离太阳最近的是？（A.金星 B.水星 C.火星）", "a": "B"},
				{"q": "冰融化成水属于什么过程？（A.吸热 B.放热）", "a": "A"},
			]
		"english":
			list = [
				{"q": "英语单词 Apple 的中文意思是？（A.香蕉 B.苹果 C.橘子）", "a": "B"},
				{"q": "英语单词 Sun 的中文意思是？（A.月亮 B.星星 C.太阳）", "a": "C"},
				{"q": "星期一 Monday 的首字母是？（A.M B.T C.S）", "a": "A"},
				{"q": "Good morning 用在一天中的什么时候？（A.早上 B.下午 C.晚上）", "a": "A"},
				{"q": "英语单词 Water 指的是什么？（A.火 B.水 C.风）", "a": "B"},
				{"q": "英语单词 Green 代表什么颜色？（A.红色 B.绿色 C.蓝色）", "a": "B"},
				{"q": "Thank you 的礼貌回答是？（A.Sorry B.You're welcome C.Goodbye）", "a": "B"},
				{"q": "英语单词 Teacher 的意思是？（A.学生 B.医生 C.老师）", "a": "C"},
				{"q": "一年有 12 个月，英语 Month 意为？（A.星期 B.月份 C.季节）", "a": "B"},
				{"q": "I ___ a student. 空格应填？（A.am B.is C.are）", "a": "A"},
			]
		_:
			reset_question_bank()
			return bank.size()
	set_question_bank(list)
	return bank.size()


func _build_numeric_distractors(true_val_str: String) -> Array[String]:
	var opts: Array[String] = [true_val_str]
	if true_val_str.is_valid_int():
		var v := true_val_str.to_int()
		var deltas := [-10, -2, -1, 1, 2, 4, 6, 8, 10, 12, -4, -6]
		deltas.shuffle()
		for d in deltas:
			var cand := v + int(d)
			if v >= 0 and cand < 0:
				cand = v + absi(int(d)) + 3
			var s := str(cand)
			if not opts.has(s):
				opts.append(s)
			if opts.size() >= 4:
				break
	elif true_val_str.is_valid_float():
		var fv := true_val_str.to_float()
		for d in [-1.0, -0.5, 0.5, 1.0, 1.5, 2.0]:
			var s := str(snappedf(fv + d, 0.1))
			if not opts.has(s):
				opts.append(s)
			if opts.size() >= 4:
				break
	while opts.size() < 4:
		var extra := str(randi_range(1, 99))
		if not opts.has(extra):
			opts.append(extra)
	opts.shuffle()
	return opts


func _build_question_entry(q_str: String, a_str: String) -> Dictionary:
	var abcd := extract_choices(q_str)
	if abcd.size() >= 2:
		return {"q": q_str, "a": a_str, "choices": abcd, "choice_mode": "abcd"}

	var primary_a := a_str.replace("；", "/").replace(";", "/").split("/")[0].strip_edges()
	if not _is_keypad_typable(primary_a):
		# 非数字/ABCD 的中文或英文词条题：自动生成 4 个鼠标点击候选项（1真+3干扰）
		var pool: Array[String] = []
		for item in bank:
			var cand := str(item.get("a", "")).replace("；", "/").replace(";", "/").split("/")[0].strip_edges()
			if not cand.is_empty() and normalize_answer(cand) != normalize_answer(primary_a) and not _is_keypad_typable(cand) and not pool.has(cand):
				pool.append(cand)
		var fallback_words := ["叶绿体", "北京", "指南针", "孟浩然", "李白", "光合作用", "太阳", "水", "直线", "渤海"]
		for fw in fallback_words:
			if normalize_answer(fw) != normalize_answer(primary_a) and not pool.has(fw):
				pool.append(fw)
		pool.shuffle()
		var opts: Array[String] = [primary_a]
		for i in range(mini(3, pool.size())):
			opts.append(pool[i])
		opts.shuffle()
		return {"q": q_str, "a": a_str, "choices": opts, "choice_mode": "word"}

	if all_quiz_choice_mode:
		return {"q": q_str, "a": a_str, "choices": _build_numeric_distractors(primary_a), "choice_mode": "num_choice"}

	return {"q": q_str, "a": a_str, "choices": [], "choice_mode": "keypad"}


func next_question(side: String) -> Dictionary:
	var other_side := "zombie" if side == "plant" else "plant"
	var other_q = current_q[other_side]
	var deck: Array[int] = plant_deck if side == "plant" else zombie_deck
	if deck.is_empty():
		deck = _shuffled_indices()
		if side == "plant":
			plant_deck = deck
		else:
			zombie_deck = deck

	var chosen_idx: int = deck.pop_back()
	if bank.size() >= 2 and other_q != null and bank[chosen_idx]["q"] == other_q["q"]:
		if deck.is_empty():
			deck = _shuffled_indices()
			if side == "plant":
				plant_deck = deck
			else:
				zombie_deck = deck
		var swapped := false
		for i in range(deck.size()):
			if bank[deck[i]]["q"] != other_q["q"]:
				var alt: int = deck[i]
				deck[i] = chosen_idx
				chosen_idx = alt
				swapped = true
				break
		if not swapped:
			for i in range(bank.size()):
				if bank[i]["q"] != other_q["q"]:
					chosen_idx = i
					break

	var entry := _build_question_entry(bank[chosen_idx]["q"], bank[chosen_idx]["a"])
	current_q[side] = entry
	return entry


func _persist_bank() -> void:
	var f := FileAccess.open(SAVE_BANK_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(bank, "\t"))
		f.close()


func add_manual_question(q_str: String, a_str: String, target: String) -> bool:
	var q := q_str.strip_edges()
	var a := a_str.strip_edges()
	if q.is_empty() or a.is_empty():
		return false
	bank.push_front({"q": q, "a": a})
	_persist_bank()
	plant_deck = _shuffled_indices()
	zombie_deck = _shuffled_indices()
	var entry := _build_question_entry(q, a)
	if target == "plant":
		current_q["plant"] = entry
	elif target == "zombie":
		current_q["zombie"] = entry
	bank_changed.emit()
	return true


func update_question_at(idx: int, q_str: String, a_str: String) -> bool:
	if idx < 0 or idx >= bank.size():
		return false
	var q := q_str.strip_edges()
	var a := a_str.strip_edges()
	if q.is_empty() or a.is_empty():
		return false
	var old_q := str(bank[idx].get("q", ""))
	bank[idx] = {"q": q, "a": a}
	_persist_bank()
	for side in ["plant", "zombie"]:
		var cur = current_q.get(side)
		if cur is Dictionary and str(cur.get("q", "")) == old_q:
			current_q[side] = _build_question_entry(q, a)
	bank_changed.emit()
	return true


func delete_question_at(idx: int) -> bool:
	if idx < 0 or idx >= bank.size() or bank.size() <= 2:
		return false
	var old_q := str(bank[idx].get("q", ""))
	bank.remove_at(idx)
	_persist_bank()
	plant_deck = _shuffled_indices()
	zombie_deck = _shuffled_indices()
	for side in ["plant", "zombie"]:
		var cur = current_q.get(side)
		if cur is Dictionary and str(cur.get("q", "")) == old_q:
			next_question(side)
	bank_changed.emit()
	return true


func send_question_at_to_side(idx: int, side: String) -> bool:
	if idx < 0 or idx >= bank.size() or not (side in ["plant", "zombie"]):
		return false
	current_q[side] = _build_question_entry(str(bank[idx]["q"]), str(bank[idx]["a"]))
	bank_changed.emit()
	return true


func append_questions_batch(items: Array[Dictionary]) -> int:
	var added := 0
	for it in items:
		var q := str(it.get("q", "")).strip_edges()
		var a := str(it.get("a", "")).strip_edges()
		if not q.is_empty() and not a.is_empty():
			bank.append({"q": q, "a": a})
			added += 1
	if added > 0:
		_persist_bank()
		plant_deck = _shuffled_indices()
		zombie_deck = _shuffled_indices()
		bank_changed.emit()
	return added


func normalize_answer(raw: String) -> String:
	var s := raw.strip_edges()
	var out := ""
	for i in range(s.length()):
		var code := s.unicode_at(i)
		if code == 12288:
			out += " "
		elif code >= 65281 and code <= 65374:
			out += char(code - 65248)
		else:
			out += s[i]
	while out.ends_with("。") or out.ends_with(".") or out.ends_with("！") or out.ends_with("!") or out.ends_with(" "):
		out = out.left(out.length() - 1)
	return out.strip_edges().to_upper()


func check_answer(side: String, user_ans: String) -> bool:
	var cur = current_q.get(side)
	if cur == null:
		return false
	var norm_u := normalize_answer(user_ans)
	if norm_u.is_empty():
		return false
	var raw_a := str(cur["a"]).replace("；", "/").replace(";", "/")
	for part in raw_a.split("/"):
		var cand := normalize_answer(part)
		if not cand.is_empty() and cand == norm_u:
			quiz_stats[side + "_correct"] += 1
			next_question(side)
			return true
	quiz_stats[side + "_wrong"] += 1
	return false


func parse_bank_text(raw_text: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var trimmed := raw_text.strip_edges()
	if trimmed.is_empty():
		return result
	if trimmed.begins_with("[") or trimmed.begins_with("{"):
		var j = JSON.parse_string(trimmed)
		var arr = j if (j is Array) else (j.get("questions", []) if j is Dictionary else [])
		if arr is Array:
			for it in arr:
				if it is Dictionary:
					var q := str(it.get("q", it.get("question", ""))).strip_edges()
					var a := str(it.get("a", it.get("answer", ""))).strip_edges()
					if not q.is_empty() and not a.is_empty():
						result.append({"q": q, "a": a})
			if not result.is_empty():
				return result

	for raw_line in trimmed.split("\n"):
		var line := raw_line.strip_edges()
		if line.is_empty() or line.begins_with("#") or line.begins_with("//"):
			continue
		if line.begins_with("题目") and (line.contains("|") or line.contains(",") or line.contains("\t")) and line.ends_with("答案"):
			continue
		var q := ""
		var a := ""
		if line.contains("|"):
			var idx := line.rfind("|")
			q = line.left(idx).strip_edges()
			a = line.substr(idx + 1).strip_edges()
		elif line.contains("｜"):
			var idx := line.rfind("｜")
			q = line.left(idx).strip_edges()
			a = line.substr(idx + 1).strip_edges()
		elif line.contains("\t"):
			var idx := line.rfind("\t")
			q = line.left(idx).strip_edges()
			a = line.substr(idx + 1).strip_edges()
		elif line.contains(","):
			var idx := line.rfind(",")
			q = line.left(idx).strip_edges().trim_prefix("\"").trim_suffix("\"")
			a = line.substr(idx + 1).strip_edges().trim_prefix("\"").trim_suffix("\"")
		if not q.is_empty() and not a.is_empty():
			result.append({"q": q, "a": a})
	return result


func read_text_file_auto_encoding(file_path: String) -> String:
	var bytes := FileAccess.get_file_as_bytes(file_path)
	if bytes.is_empty():
		return ""
	# Remove UTF-8 BOM if present
	if bytes.size() >= 3 and bytes[0] == 0xEF and bytes[1] == 0xBB and bytes[2] == 0xBF:
		bytes = bytes.slice(3)
	var utf8_str := bytes.get_string_from_utf8()
	if not utf8_str.contains(char(0xFFFD)):
		return utf8_str
	# On Windows, fallback to PowerShell Default (GBK/CP936) reader if file is ANSI/GBK encoded
	if OS.get_name() == "Windows":
		var out := []
		var cmd := "[Console]::OutputEncoding=[Text.Encoding]::UTF8; Get-Content -LiteralPath '%s' -Encoding Default" % file_path.replace("'", "''")
		if OS.execute("powershell", ["-NoProfile", "-WindowStyle", "Hidden", "-Command", cmd], out, false) == 0 and out.size() > 0:
			return str(out[0])
	return utf8_str
