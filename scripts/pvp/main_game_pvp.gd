extends MainGameManager
class_name MainGamePvp
## 基于 PVZ-Godot-Dream 原版骨骼引擎的双水晶答题解锁 PVP 主战斗场景控制器

signal pvp_state_changed
signal pvp_match_ended(winner_side: String)

const ZOMBIE_CRYSTAL_SCENE := preload("res://scenes/pvp/PvpZombieCrystal.tscn")
const BRAIN_BASE_SCENE := preload("res://scenes/item/brain_on_zombie_mode.tscn")
const PROXY_SCRIPT := preload("res://scripts/pvp/pvp_plant_crystal_proxy.gd")
const PLANT_CRYSTAL_TEX := preload("res://assets/pvp/plant_crystal.png")
const PLANT_CRYSTAL_DMG_TEX := preload("res://assets/pvp/plant_crystal_damaged.png")
const FONT_PVZ := preload("res://assets/fonts/方正少儿_GBK.ttf")
const EXTERNAL_UI_SCRIPT := preload("res://scripts/pvp/pvp_external_ui.gd")

const CAMERA_PVP_POS := Vector2(-462, -108)
const PLANT_MAX_COL := 4 # 第 1~5 列 (0..4) 种植物

var sun_amount: int = 150
var brain_amount: int = 150
var sun_regen_timer: float = 0.0
var brain_regen_timer: float = 0.0

var plant_crystal_hp: int = 2000
var plant_crystal_max_hp: int = 2000
var zombie_crystal_hp: int = 2000
var zombie_crystal_max_hp: int = 2000

var plant_crystal_node: Node2D
var plant_crystal_sprite: Sprite2D
var plant_crystal_flash: float = 0.0
var crystal_bob_time: float = 0.0
var zombie_crystal: PvpZombieCrystal
var plant_proxies: Array[PvpPlantCrystalProxy] = []

## Mode A 卡牌状态: { id: { "unlocked": bool, "progress": int, "cd": float } }
var plant_cards_state: Dictionary = {}
var zombie_cards_state: Dictionary = {}
var unlock_target := {
	"plant": -1,
	"zombie": -1,
}

var selected_plant_id: int = -1
var selected_zombie_id: int = -1
var is_shovel_selected: bool = false

## 鼠标预览与格子高亮
var cursor_preview: Node2D = null
var hovered_cell: PlantCell = null
var zone_overlay: Node2D = null
var fx_overlay: Node2D = null
var impact_ripples: Array[Dictionary] = []

## 双人键盘独立光标
var kb_plant_row: int = 2
var kb_plant_col: int = 1
var kb_plant_active: bool = false
var kb_zombie_row: int = 2
var kb_zombie_active: bool = false

var is_pvp_paused: bool = false
var is_pvp_over: bool = false
var pvp_winner: String = ""
var current_speed_scale: float = 1.0

var external_ui: CanvasLayer


func _enter_tree() -> void:
	var ld := ResourceLevelData.new()
	ld.game_sences = MainSceneRegistry.MainScenes.MainGameFront
	ld.game_BG = ConstLevelData.GameBg.FrontDay
	ld.game_BGM = ConstLevelData.GameBGM.FrontDay
	ld.is_day = true
	ld.is_day_sun = false
	ld.is_lawn_mover = false
	ld.is_zombie_can_home = false
	ld.look_show_zombie = false
	ld.can_choosed_card = false
	ld.monster_mode = ConstLevelData.E_MonsterMode.Null
	ld.is_bowling_stripe = true
	ld.plant_cell_col_j = PLANT_MAX_COL
	ld.plant_cell_can_use["left_can_plant"] = true
	ld.plant_cell_can_use["right_can_plant"] = false
	ld.plant_cell_can_use["left_can_zombie"] = false
	ld.plant_cell_can_use["right_can_zombie"] = true
	ld.is_shovel = false
	Global.game_para = ld
	game_para = ld
	super._enter_tree()


func _ready() -> void:
	super._ready()
	_setup_pvp_arena()


func main_game_start() -> void:
	# 跳过单机闯关开场红字等待，直接进入实时 PVP 战斗状态
	_round_end_claimed = false
	_round_end_by_boss = false
	_round_transition_pending = false
	main_game_progress = E_MainGameProgress.MAIN_GAME
	if is_instance_valid(zombie_manager) and is_instance_valid(zombie_manager.check_zombie_end_wave_timer):
		zombie_manager.check_zombie_end_wave_timer.stop()


func _setup_pvp_arena() -> void:
	# 1. 隐藏原版单机 UI，保留纯净草坪世界并居中至 (307..1373, 72..672)
	if has_node("CanvasLayerCardSlot"):
		$CanvasLayerCardSlot.visible = false
	if has_node("CanvasLayerUI/All_UI"):
		$CanvasLayerUI/All_UI.visible = false
	if is_instance_valid(level_info):
		level_info.visible = false
	if is_instance_valid(zombie_manager) and is_instance_valid(zombie_manager.label_zombie_sum):
		zombie_manager.label_zombie_sum.visible = false
	if has_node("CanvasLayerBG/Background/Home"):
		$CanvasLayerBG/Background/Home.disable_home()

	camera_2d.position = CAMERA_PVP_POS

	# 2. 初始化经济、水晶与 Mode A 卡牌锁定状态
	var g_cfg: Dictionary = PvpSession.cfg["global"]
	sun_amount = int(g_cfg.get("initial_sun", 150))
	brain_amount = int(g_cfg.get("initial_brain", 150))
	plant_crystal_max_hp = maxi(1, int(g_cfg.get("plant_crystal_max_hp", 2000)))
	plant_crystal_hp = plant_crystal_max_hp
	zombie_crystal_max_hp = maxi(1, int(g_cfg.get("zombie_crystal_max_hp", 2000)))
	zombie_crystal_hp = zombie_crystal_max_hp

	for pid in PvpSession.PLANT_ORDER:
		var u: Dictionary = PvpSession.cfg["plants"][str(pid)]
		var su: bool = bool(u.get("start_unlocked", false))
		plant_cards_state[pid] = {
			"unlocked": su,
			"progress": int(u.get("unlock_questions", 1)) if su else 0,
			"cd": 0.0,
		}
	for zid in PvpSession.ZOMBIE_ORDER:
		var u: Dictionary = PvpSession.cfg["zombies"][str(zid)]
		var su: bool = bool(u.get("start_unlocked", false))
		zombie_cards_state[zid] = {
			"unlocked": su,
			"progress": int(u.get("unlock_questions", 1)) if su else 0,
			"cd": 0.0,
		}

	unlock_target["plant"] = _first_locked_card("plant")
	unlock_target["zombie"] = _first_locked_card("zombie")

	# 3. 绑定草坪格子鼠标交互与子弹监听
	for row_arr in plant_cell_manager.all_plant_cells:
		for cell: PlantCell in row_arr:
			cell.click_cell.connect(_on_pvp_cell_clicked.bind(cell))
			cell.cell_mouse_enter.connect(_on_pvp_cell_enter.bind(cell))
			cell.cell_mouse_exit.connect(_on_pvp_cell_exit.bind(cell))

	bullets.child_entered_tree.connect(_on_bullet_spawned)
	PvpSession.stats_changed.connect(_on_live_stats_changed)

	# 4. 创建左右双阵营基地水晶与领地视觉引导层
	_spawn_dual_crystals()
	_create_zone_overlay()

	# 5. 挂载四周环绕的场外答题框与数值调整面板 UI
	external_ui = EXTERNAL_UI_SCRIPT.new()
	external_ui.name = "PvpExternalUI"
	external_ui.layer = 45
	external_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(external_ui)
	external_ui.setup_with_game(self)

	# 默认静音开场 BGM（右上角按钮可随时开启原版草坪配乐）
	SoundManager.bgm_play.stop()
	pvp_state_changed.emit()


func _spawn_dual_crystals() -> void:
	# 左侧植物方生命水晶视觉主体 + 5行受击代理
	plant_crystal_node = Node2D.new()
	plant_crystal_node.name = "PvpPlantCrystalVisual"
	plant_crystal_node.position = Vector2(-12, 355)
	plant_crystal_node.z_index = 3900
	add_child(plant_crystal_node)

	var p_shadow := Sprite2D.new()
	p_shadow.texture = preload("res://assets/image/plant/plantshadow.png")
	p_shadow.position = Vector2(0, 92)
	p_shadow.scale = Vector2(1.75, 1.35)
	plant_crystal_node.add_child(p_shadow)

	plant_crystal_sprite = Sprite2D.new()
	plant_crystal_sprite.texture = PLANT_CRYSTAL_TEX
	plant_crystal_sprite.position = Vector2(0, -25)
	plant_crystal_sprite.scale = Vector2(0.92, 0.92)
	plant_crystal_node.add_child(plant_crystal_sprite)

	var brain_root := get_node_or_null("%BrainOnZombieMode") as Node2D
	for r in range(zombie_manager.all_zombie_rows.size()):
		var proxy = BRAIN_BASE_SCENE.instantiate()
		proxy.set_script(PROXY_SCRIPT)
		var first_cell: PlantCell = plant_cell_manager.all_plant_cells[r][0]
		proxy.init_brain(first_cell)
		proxy.z_index = r * 50 + 40
		var row_y := zombie_manager.all_zombie_rows[r].zombie_create_position.global_position.y
		proxy.position = Vector2(28.0, row_y) - brain_root.global_position
		brain_root.add_child(proxy)
		proxy.proxy_hit.connect(_on_plant_crystal_hit)
		plant_proxies.append(proxy)

	# 右侧僵尸方暗影水晶（继承 ZB000Base，支持全5行植物检测与受击）
	zombie_crystal = ZOMBIE_CRYSTAL_SCENE.instantiate() as PvpZombieCrystal
	zombie_crystal.position = Vector2(832, 355)
	var zb_root := get_node_or_null("%ZombieBossRoot") as Node2D
	(zb_root if is_instance_valid(zb_root) else self).add_child(zombie_crystal)
	zombie_crystal.setup_crystal_hp(zombie_crystal_max_hp)
	zombie_crystal.crystal_damaged.connect(_on_zombie_crystal_damaged)
	zombie_crystal.crystal_destroyed.connect(func(): _finish_pvp_match("plant"))


func _create_zone_overlay() -> void:
	zone_overlay = Node2D.new()
	zone_overlay.name = "PvpZoneOverlay"
	zone_overlay.z_index = 5
	zone_overlay.draw.connect(_draw_zone_overlay)
	add_child(zone_overlay)

	fx_overlay = Node2D.new()
	fx_overlay.name = "PvpFxOverlay"
	fx_overlay.z_index = 4020
	fx_overlay.draw.connect(_draw_fx_overlay)
	add_child(fx_overlay)


func _row_has_ranged_plant(row: int) -> bool:
	for c in range(PLANT_MAX_COL + 1):
		var cell: PlantCell = plant_cell_manager.all_plant_cells[row][c]
		for p in cell.plant_in_cell.values():
			if is_instance_valid(p) and p is Plant000Base and not (p as Plant000Base).is_death:
				if p.get_node_or_null("AttackComponent") != null:
					return true
	return false


func _row_has_living_zombie(row: int) -> bool:
	for z: Zombie000Base in zombie_manager.all_zombies_2d[row]:
		if is_instance_valid(z) and not z.is_death and z.global_position.x < 832.0:
			return true
	return false


func _draw_zone_overlay() -> void:
	if is_pvp_over:
		return
	var pulse := 0.5 + 0.5 * sin(crystal_bob_time * 3.6)

	# 1. 左右双基地水晶 5 行能量结界导管与行号角标（使第1~5行受击逻辑一目了然）
	zone_overlay.draw_line(Vector2(22, 130), Vector2(22, 532), Color(0.25, 0.92, 0.50, 0.28 + 0.14 * pulse), 4.0)
	zone_overlay.draw_line(Vector2(828, 130), Vector2(828, 532), Color(0.75, 0.36, 0.98, 0.32 + 0.16 * pulse), 4.0)

	for r in range(5):
		var cell0: PlantCell = plant_cell_manager.all_plant_cells[r][0]
		var cell8: PlantCell = plant_cell_manager.all_plant_cells[r][8]
		var cy := cell0.global_position.y + cell0.size.y * 0.52

		# 左侧植物防线符文锚点
		zone_overlay.draw_circle(Vector2(22, cy), 10.0, Color(0.18, 0.85, 0.42, 0.22 + 0.10 * pulse))
		zone_overlay.draw_arc(Vector2(22, cy), 10.0, 0, TAU, 20, Color(0.45, 1.0, 0.65, 0.55), 1.8)

		# 右侧僵尸水晶受击符文靶点
		zone_overlay.draw_circle(Vector2(828, cy), 12.0, Color(0.68, 0.28, 0.95, 0.24 + 0.12 * pulse))
		zone_overlay.draw_arc(Vector2(828, cy), 12.0, 0, TAU, 20, Color(0.88, 0.55, 1.0, 0.62), 2.0)

		# 左右行号标识 (1~5)
		var r_txt := "%d行" % (r + 1)
		zone_overlay.draw_rect(Rect2(46, cy - 11, 28, 18), Color(0.06, 0.14, 0.08, 0.55), true)
		zone_overlay.draw_string(FONT_PVZ, Vector2(49, cy + 3), r_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.78, 0.98, 0.82, 0.88))

		zone_overlay.draw_rect(Rect2(cell8.global_position.x + cell8.size.x - 30, cy - 11, 28, 18), Color(0.14, 0.06, 0.20, 0.58), true)
		zone_overlay.draw_string(FONT_PVZ, Vector2(cell8.global_position.x + cell8.size.x - 27, cy + 3), r_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.92, 0.78, 1.0, 0.90))

		# 空行火力直击僵尸水晶预警提示
		if _row_has_ranged_plant(r) and not _row_has_living_zombie(r):
			var warn_alpha := 0.48 + 0.40 * pulse
			zone_overlay.draw_rect(Rect2(674, cy - 12, 118, 22), Color(0.26, 0.08, 0.38, 0.68 * warn_alpha), true)
			zone_overlay.draw_string(FONT_PVZ, Vector2(680, cy + 4), "空行直击水晶 >>", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.76, 1.0, warn_alpha))

	# 2. 中线楚河汉界柔和分界虚线 (第5列与第6列之间 x=445)
	for seg_y in range(86, 574, 18):
		zone_overlay.draw_line(Vector2(445, seg_y), Vector2(445, minf(seg_y + 10, 576)), Color(1.0, 0.92, 0.55, 0.36), 2.0)

	# 3. 选中植物卡或铲子时高亮第1~5列并检验当前格可种性
	if selected_plant_id != -1 or is_shovel_selected:
		var c := Color(0.95, 0.3, 0.3, 0.15) if is_shovel_selected else Color(0.25, 0.92, 0.45, 0.13)
		zone_overlay.draw_rect(Rect2(45, 82, 5 * 80 - 2, 5 * 99), c, true)
		if is_instance_valid(hovered_cell) and hovered_cell.row_col.y <= PLANT_MAX_COL:
			var ok_to_use := true
			if not is_shovel_selected:
				var cond: ResourcePlantCondition = Global.character_registry.get_plant_info(selected_plant_id, CharacterRegistry.PlantInfoAttribute.PlantConditionResource)
				ok_to_use = cond.judge_is_can_plant(hovered_cell, selected_plant_id)
			else:
				ok_to_use = is_instance_valid(hovered_cell.return_plant_be_shovel_look())
			var fill_c := Color(0.25, 0.95, 0.48, 0.24) if ok_to_use else Color(0.98, 0.28, 0.28, 0.26)
			var border_c := Color(0.35, 1.0, 0.55, 0.95) if ok_to_use else Color(1.0, 0.35, 0.35, 0.95)
			zone_overlay.draw_rect(Rect2(hovered_cell.global_position, hovered_cell.size), fill_c, true)
			zone_overlay.draw_rect(Rect2(hovered_cell.global_position, hovered_cell.size), border_c, false, 3.0)

	# 4. 选中僵尸卡时高亮右侧第6~9列投放行带
	if selected_zombie_id != -1:
		zone_overlay.draw_rect(Rect2(446, 82, 4 * 80 - 2, 5 * 99), Color(0.75, 0.38, 0.98, 0.14), true)
		var target_r := -1
		if is_instance_valid(hovered_cell) and hovered_cell.row_col.y > PLANT_MAX_COL:
			target_r = hovered_cell.row_col.x
		elif kb_zombie_active:
			target_r = kb_zombie_row
		if target_r >= 0 and target_r < 5:
			var c5: PlantCell = plant_cell_manager.all_plant_cells[target_r][5]
			var c8: PlantCell = plant_cell_manager.all_plant_cells[target_r][8]
			var band := Rect2(c5.global_position, Vector2(c8.global_position.x + c8.size.x - c5.global_position.x, c8.size.y))
			zone_overlay.draw_rect(band, Color(0.82, 0.42, 1.0, 0.22), true)
			zone_overlay.draw_rect(Rect2(c8.global_position, c8.size), Color(0.92, 0.58, 1.0, 0.96), false, 3.0)
			zone_overlay.draw_string(FONT_PVZ, c8.global_position + Vector2(6, c8.size.y * 0.55), "<< 放第%d行" % (target_r + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.92, 0.40))

	# 5. 植物键盘独立光标框
	if kb_plant_active and (selected_plant_id != -1 or is_shovel_selected):
		var kc: PlantCell = plant_cell_manager.all_plant_cells[kb_plant_row][kb_plant_col]
		zone_overlay.draw_rect(Rect2(kc.global_position + Vector2(3, 3), kc.size - Vector2(6, 6)), Color(1.0, 0.88, 0.2, 0.95), false, 3.0)


func _draw_fx_overlay() -> void:
	for rip in impact_ripples:
		var p: float = clampf(float(rip["t"]) / 0.38, 0.0, 1.0)
		var rad := lerpf(10.0, 44.0, p)
		var col: Color = rip["color"]
		col.a = (1.0 - p) * 0.88
		fx_overlay.draw_arc(rip["pos"], rad, 0.0, TAU, 28, col, lerpf(4.5, 1.2, p))


func _process(delta: float) -> void:
	if is_pvp_paused or is_pvp_over:
		return

	crystal_bob_time += delta
	if is_instance_valid(plant_crystal_sprite):
		plant_crystal_sprite.position.y = -25.0 + sin(crystal_bob_time * 2.4) * 3.5
		if plant_crystal_flash > 0.0:
			plant_crystal_flash = maxf(0.0, plant_crystal_flash - delta)
			plant_crystal_sprite.modulate = Color(1.85, 1.85, 1.5, 1.0)
		else:
			plant_crystal_sprite.modulate = Color.WHITE

	# 更新水晶受击波纹动画
	if not impact_ripples.is_empty():
		for i in range(impact_ripples.size() - 1, -1, -1):
			impact_ripples[i]["t"] = float(impact_ripples[i]["t"]) + delta
			if float(impact_ripples[i]["t"]) >= 0.38:
				impact_ripples.remove_at(i)
		if is_instance_valid(fx_overlay):
			fx_overlay.queue_redraw()

	# 更新鼠标/格子吸附虚影
	if is_instance_valid(cursor_preview):
		if selected_plant_id != -1 and is_instance_valid(hovered_cell) and hovered_cell.row_col.y <= PLANT_MAX_COL:
			cursor_preview.global_position = hovered_cell.global_position + Vector2(hovered_cell.size.x * 0.5, hovered_cell.size.y * 0.62)
		elif selected_zombie_id != -1 and is_instance_valid(hovered_cell) and hovered_cell.row_col.y > PLANT_MAX_COL:
			var hr := hovered_cell.row_col.x
			var c8: PlantCell = plant_cell_manager.all_plant_cells[hr][8]
			cursor_preview.global_position = c8.global_position + Vector2(c8.size.x * 0.55, c8.size.y * 0.58)
		else:
			cursor_preview.global_position = get_global_mouse_position()

	if is_instance_valid(zone_overlay):
		zone_overlay.queue_redraw()

	# 1. 卡牌冷却推进
	for pid in plant_cards_state.keys():
		if plant_cards_state[pid]["cd"] > 0.0:
			plant_cards_state[pid]["cd"] = maxf(0.0, plant_cards_state[pid]["cd"] - delta)
	for zid in zombie_cards_state.keys():
		if zombie_cards_state[zid]["cd"] > 0.0:
			zombie_cards_state[zid]["cd"] = maxf(0.0, zombie_cards_state[zid]["cd"] - delta)

	# 2. 自然阳光与大脑恢复（零缺字生僻符号）
	var g_cfg: Dictionary = PvpSession.cfg["global"]
	sun_regen_timer += delta
	if sun_regen_timer >= maxf(0.5, float(g_cfg.get("sun_regen_sec", 5.0))):
		sun_regen_timer = 0.0
		var s_gain := int(g_cfg.get("sun_regen_amount", 25))
		if s_gain > 0:
			sun_amount += s_gain
			_spawn_floating_world_text(Vector2(140 + randf_range(-35, 110), 122), "★ +%d 阳光" % s_gain, Color(1.0, 0.94, 0.30), 17)
			pvp_state_changed.emit()

	brain_regen_timer += delta
	if brain_regen_timer >= maxf(0.5, float(g_cfg.get("brain_regen_sec", 5.0))):
		brain_regen_timer = 0.0
		var b_gain := int(g_cfg.get("brain_regen_amount", 25))
		if b_gain > 0:
			brain_amount += b_gain
			_spawn_floating_world_text(Vector2(695 + randf_range(-55, 45), 122), "★ +%d 大脑" % b_gain, Color(0.94, 0.58, 1.0), 17)
			pvp_state_changed.emit()


func _first_locked_card(side: String) -> int:
	var order: Array[int] = PvpSession.PLANT_ORDER if side == "plant" else PvpSession.ZOMBIE_ORDER
	var map: Dictionary = plant_cards_state if side == "plant" else zombie_cards_state
	for cid in order:
		if not map[cid]["unlocked"]:
			return cid
	return -1


func set_unlock_target_card(side: String, card_id: int) -> void:
	var map: Dictionary = plant_cards_state if side == "plant" else zombie_cards_state
	if map.has(card_id) and not map[card_id]["unlocked"]:
		unlock_target[side] = card_id
		SoundManager.play_other_SFX("tap")
		pvp_state_changed.emit()


func on_player_quiz_correct(side: String) -> Dictionary:
	if is_pvp_over:
		return {"type": "ended"}
	var map: Dictionary = plant_cards_state if side == "plant" else zombie_cards_state
	var unit_cfgs: Dictionary = PvpSession.cfg["plants" if side == "plant" else "zombies"]
	var g_cfg: Dictionary = PvpSession.cfg["global"]

	var tid: int = unlock_target[side]
	if tid == -1 or map[tid]["unlocked"]:
		tid = _first_locked_card(side)
		unlock_target[side] = tid

	SoundManager.play_other_SFX("points")

	if tid != -1 and not map[tid]["unlocked"]:
		var u: Dictionary = unit_cfgs[str(tid)]
		var needed := maxi(1, int(u.get("unlock_questions", 1)))
		map[tid]["progress"] += 1
		if map[tid]["progress"] >= needed:
			map[tid]["unlocked"] = true
			var gift := int(g_cfg.get("unlock_gift_res", 25))
			if side == "plant":
				sun_amount += gift
				_spawn_floating_world_text(Vector2(210, 105), "★ 解锁【%s】+%d 阳光！" % [u["name"], gift], Color(0.35, 1.0, 0.55), 21)
			else:
				brain_amount += gift
				_spawn_floating_world_text(Vector2(665, 105), "★ 解锁【%s】+%d 大脑！" % [u["name"], gift], Color(0.92, 0.58, 1.0), 21)
			unlock_target[side] = _first_locked_card(side)
			pvp_state_changed.emit()
			return {"type": "unlocked", "name": u["name"], "gift": gift, "id": tid}
		else:
			pvp_state_changed.emit()
			return {"type": "progress", "name": u["name"], "cur": map[tid]["progress"], "need": needed, "id": tid}
	else:
		if side == "plant":
			var bonus := int(g_cfg.get("quiz_bonus_sun", 75))
			sun_amount += bonus
			_spawn_floating_world_text(Vector2(210, 105), "★ 答题奖励 +%d 阳光！" % bonus, Color(1.0, 0.94, 0.30), 21)
			pvp_state_changed.emit()
			return {"type": "bonus", "amount": bonus, "res": "阳光"}
		else:
			var bonus := int(g_cfg.get("quiz_bonus_brain", 75))
			brain_amount += bonus
			_spawn_floating_world_text(Vector2(665, 105), "★ 答题奖励 +%d 大脑！" % bonus, Color(0.94, 0.58, 1.0), 21)
			pvp_state_changed.emit()
			return {"type": "bonus", "amount": bonus, "res": "大脑"}


func click_pvp_card(side: String, card_id: int) -> void:
	if is_pvp_over or is_pvp_paused:
		return
	var map: Dictionary = plant_cards_state if side == "plant" else zombie_cards_state
	if not map.has(card_id):
		return
	var st: Dictionary = map[card_id]
	if not st["unlocked"]:
		set_unlock_target_card(side, card_id)
		return

	var u: Dictionary = PvpSession.cfg["plants" if side == "plant" else "zombies"][str(card_id)]
	var cost := int(u.get("cost", 50))
	var cur_res := sun_amount if side == "plant" else brain_amount
	if st["cd"] > 0.0 or cur_res < cost:
		SoundManager.play_other_SFX("buzzer")
		return

	SoundManager.play_other_SFX("seedlift")
	if side == "plant":
		is_shovel_selected = false
		selected_plant_id = -1 if selected_plant_id == card_id else card_id
		_refresh_cursor_preview("plant", selected_plant_id)
	else:
		selected_zombie_id = -1 if selected_zombie_id == card_id else card_id
		_refresh_cursor_preview("zombie", selected_zombie_id)
	pvp_state_changed.emit()


func toggle_pvp_shovel() -> void:
	if is_pvp_over or is_pvp_paused:
		return
	is_shovel_selected = not is_shovel_selected
	if is_shovel_selected:
		selected_plant_id = -1
		_clear_cursor_preview()
	SoundManager.play_other_SFX("shovel")
	pvp_state_changed.emit()


func _refresh_cursor_preview(side: String, card_id: int) -> void:
	_clear_cursor_preview()
	if card_id == -1:
		return
	var ref := ResourceCardReference.new()
	ref.card_type = ResourceCardReference.CardType.Plant if side == "plant" else ResourceCardReference.CardType.Zombie
	ref.content_id = card_id
	var prev := AllCards.create_static_preview(ref)
	if prev != null:
		if prev.get_child_count() > 0 and prev.get_child(0) is Node2D:
			(prev.get_child(0) as Node2D).scale = Vector2(0.85, 0.85)
		prev.modulate = Color(1, 1, 1, 0.82)
		prev.z_index = 4100
		add_child(prev)
		cursor_preview = prev


func _clear_cursor_preview() -> void:
	if is_instance_valid(cursor_preview):
		cursor_preview.queue_free()
	cursor_preview = null


func _on_pvp_cell_enter(cell: PlantCell) -> void:
	hovered_cell = cell


func _on_pvp_cell_exit(cell: PlantCell) -> void:
	if hovered_cell == cell:
		hovered_cell = null


func _on_pvp_cell_clicked(cell: PlantCell) -> void:
	if is_pvp_over or is_pvp_paused:
		return
	var r: int = cell.row_col.x
	var c: int = cell.row_col.y

	# 左侧第 1~5 列 (0..4)：植物种植或铲除
	if c <= PLANT_MAX_COL:
		if is_shovel_selected:
			_try_shovel_cell(cell)
			return
		if selected_plant_id != -1:
			try_place_plant_at(r, c)
			return

	# 右侧第 6~9 列 (5..8)：僵尸投放
	if c > PLANT_MAX_COL and selected_zombie_id != -1:
		try_spawn_zombie_in_row(r)


func _try_shovel_cell(cell: PlantCell) -> void:
	var target_plant: Plant000Base = cell.return_plant_be_shovel_look()
	if is_instance_valid(target_plant):
		target_plant.be_shovel()
		SoundManager.play_other_SFX("plant2")
		is_shovel_selected = false
		pvp_state_changed.emit()
	else:
		SoundManager.play_other_SFX("buzzer")


func try_place_plant_at(row: int, col: int) -> bool:
	if is_pvp_over or is_pvp_paused or selected_plant_id == -1:
		return false
	if row < 0 or row >= 5 or col < 0 or col > PLANT_MAX_COL:
		SoundManager.play_other_SFX("buzzer")
		return false

	var pid := selected_plant_id
	var st: Dictionary = plant_cards_state[pid]
	var u: Dictionary = PvpSession.cfg["plants"][str(pid)]
	var cost := int(u.get("cost", 100))
	if not st["unlocked"] or st["cd"] > 0.0 or sun_amount < cost:
		SoundManager.play_other_SFX("buzzer")
		return false

	var cell: PlantCell = plant_cell_manager.all_plant_cells[row][col]
	var cond: ResourcePlantCondition = Global.character_registry.get_plant_info(pid, CharacterRegistry.PlantInfoAttribute.PlantConditionResource)
	if not cond.judge_is_can_plant(cell, pid):
		SoundManager.play_other_SFX("buzzer")
		return false

	var plant: Plant000Base = cell.create_plant(pid, false)
	if plant == null:
		SoundManager.play_other_SFX("buzzer")
		return false

	_apply_custom_stats_to_plant(plant, pid)
	sun_amount -= cost
	st["cd"] = float(u.get("cooldown", 5.0))
	selected_plant_id = -1
	_clear_cursor_preview()
	pvp_state_changed.emit()
	return true


func try_spawn_zombie_in_row(row: int) -> bool:
	if is_pvp_over or is_pvp_paused or selected_zombie_id == -1:
		return false
	if row < 0 or row >= 5:
		return false

	var zid := selected_zombie_id
	var st: Dictionary = zombie_cards_state[zid]
	var u: Dictionary = PvpSession.cfg["zombies"][str(zid)]
	var cost := int(u.get("cost", 50))
	if not st["unlocked"] or st["cd"] > 0.0 or brain_amount < cost:
		SoundManager.play_other_SFX("buzzer")
		return false

	var cell8: PlantCell = plant_cell_manager.all_plant_cells[row][8]
	var spawn_x := cell8.global_position.x + cell8.size.x * 0.65 + randf_range(-8.0, 8.0)
	var spawn_y := zombie_manager.all_zombie_rows[row].zombie_create_position.global_position.y
	var init_para: Dictionary = {
		Zombie000Base.E_ZInitAttr.CharacterInitType: Character000Base.E_CharacterInitType.IsNorm,
		Zombie000Base.E_ZInitAttr.Lane: row,
		Zombie000Base.E_ZInitAttr.ParticipatesNaturalRefresh: false,
	}
	var z: Zombie000Base = zombie_manager.create_norm_zombie(
		zid,
		zombie_manager.all_zombie_rows[row],
		init_para,
		Vector2(spawn_x, spawn_y),
		GlobalUtils.get_special_zombie_callable(zid, cell8)
	)
	if z == null:
		SoundManager.play_other_SFX("buzzer")
		return false

	z.set_meta("pvp_zombie_id", zid)
	_apply_custom_stats_to_zombie(z, zid)
	brain_amount -= cost
	st["cd"] = float(u.get("cooldown", 5.0))
	SoundManager.play_other_SFX("dirt_rise")
	selected_zombie_id = -1
	_clear_cursor_preview()
	pvp_state_changed.emit()
	return true


func _apply_custom_stats_to_plant(plant: Plant000Base, pid: int) -> void:
	var u: Dictionary = PvpSession.cfg["plants"].get(str(pid), {})
	if u.is_empty():
		return
	var new_hp := maxi(10, int(u.get("hp", 300)))
	plant.hp_component.max_hp = new_hp
	plant.hp_component.curr_hp = new_hp

	# 延长远程射手与投手的射线检测距离，确保第 1 列植物也能锁定 x=832 的僵尸方水晶
	if pid in [1, 6, 35, 40]:
		var det := plant.get_node_or_null("DetectComponent") as DetectComponent
		if is_instance_valid(det):
			for area in det.get_children():
				if area is Area2D and area.get_child_count() > 0:
					var cs := area.get_child(0) as CollisionShape2D
					if cs and cs.shape is RectangleShape2D:
						var dup_shape := cs.shape.duplicate() as RectangleShape2D
						dup_shape.size.x = maxf(dup_shape.size.x, 960.0)
						cs.shape = dup_shape
						cs.position.x = dup_shape.size.x * 0.5
			det.need_judge = true

	var atk := plant.get_node_or_null("AttackComponent") as AttackComponentBulletBase
	if is_instance_valid(atk):
		var acd := maxf(0.25, float(u.get("attack_cd", atk.attack_cd)))
		atk.attack_cd = acd
		if is_instance_valid(atk.bullet_attack_cd_timer):
			atk.bullet_attack_cd_timer.base_wait_time = acd
		if atk is AttackComponentBulletCorn:
			(atk as AttackComponentBulletCorn).p_butter = clampf(float(u.get("butter_chance", 0.28)), 0.0, 1.0)

	if plant is Plant018Squash:
		(plant as Plant018Squash).attack_value = maxi(10, int(u.get("damage", 1800)))


func _on_bullet_spawned(node: Node) -> void:
	var bullet := node as Bullet000NormBase
	if bullet == null:
		return
	var p_cfgs: Dictionary = PvpSession.cfg["plants"]
	match bullet.bullet_type:
		BulletRegistry.BulletType.Bullet001Pea:
			bullet.attack_value = int(p_cfgs["1"].get("damage", 20))
		BulletRegistry.BulletType.Bullet002PeaSnow:
			bullet.attack_value = int(p_cfgs["6"].get("damage", 20))
		BulletRegistry.BulletType.Bullet006PeaFire:
			bullet.attack_value = int(p_cfgs["23"].get("fire_damage", 40))
		BulletRegistry.BulletType.Bullet010Corn:
			bullet.attack_value = int(p_cfgs["35"].get("damage", 20))
		BulletRegistry.BulletType.Bullet011Butter:
			bullet.attack_value = int(p_cfgs["35"].get("butter_damage", 40))
			if "butter_time" in bullet:
				bullet.butter_time = float(p_cfgs["35"].get("butter_stun_sec", 4.0))
		BulletRegistry.BulletType.Bullet012Melon:
			bullet.attack_value = int(p_cfgs["40"].get("damage", 80))
			var sp := bullet.get_node_or_null("SpatterComponent") as SpatterComponent
			if is_instance_valid(sp):
				sp.sum_attack_value = int(p_cfgs["40"].get("splash_damage", 40))


func _apply_custom_stats_to_zombie(z: Zombie000Base, zid: int) -> void:
	var u: Dictionary = PvpSession.cfg["zombies"].get(str(zid), {})
	if u.is_empty():
		return
	var hpc := z.hp_component as HpComponentZombie
	var new_hp := maxi(10, int(u.get("hp", 270)))
	hpc.max_hp = new_hp
	hpc.curr_hp = new_hp

	var ar := maxi(0, int(u.get("armor_hp", 0)))
	if zid in [3, 5]:
		hpc.max_hp_armor1 = ar
		hpc.curr_hp_armor1 = ar
	elif zid == 6:
		hpc.max_hp_armor2 = ar
		hpc.curr_hp_armor2 = ar

	var spd_scale := clampf(float(u.get("speed_scale", 1.0)), 0.2, 4.0)
	z.call_deferred("update_speed_factor", spd_scale, Character000Base.E_Influence_Speed_Factor.HammerZombieSpeed)

	var atk := z.get_node_or_null("AttackComponent")
	if is_instance_valid(atk) and atk is AttackComponentZombieNorm:
		var dps := maxi(5, int(u.get("bite_dps", 100)))
		(atk as AttackComponentZombieNorm).init_attack_value_per_min = dps
		(atk as AttackComponentZombieNorm).curr_attack_value_per_min = dps

	if z is Zombie016Jackbox:
		var jb := z.get_node_or_null("BombComponent") as BombComponentJackbox
		if is_instance_valid(jb):
			jb.probability_early_bomb = clampi(int(u.get("early_prob", 35)), 0, 100)
			jb.signal_trigger_bomb.connect(func():
				if is_instance_valid(z) and not is_pvp_over and z.global_position.x <= 155.0:
					_on_plant_crystal_hit(int(u.get("crystal_dmg", 260)), Vector2(28, z.global_position.y - 30), true)
			)

	if z is Zombie024Gargantuar:
		# 巨人半血线随自定义最大血量同步，且监控投掷出的小鬼血量
		var g := z as Zombie024Gargantuar
		var imp_hp := maxi(20, int(u.get("imp_hp", 270)))
		var row_node := zombie_manager.all_zombie_rows[z.lane]
		row_node.child_entered_tree.connect(func(ch: Node):
			if ch is Zombie025Imp:
				ch.hp_component.max_hp = imp_hp
				ch.hp_component.curr_hp = imp_hp
		)
		if g.hp_component.signal_hp_loss.is_connected(g.jugde_throw_imp_form_hp_change):
			g.hp_component.signal_hp_loss.disconnect(g.jugde_throw_imp_form_hp_change)
		g.hp_component.signal_hp_loss.connect(func(cur_hp: int, _drop := true):
			if not g.is_throw_once and g.global_position.x > g.MinXThrowGargantuar and cur_hp <= new_hp * 0.5:
				g.is_throw_once = true
				g.is_throw = true
		)


func _on_live_stats_changed() -> void:
	var g_cfg: Dictionary = PvpSession.cfg["global"]
	var new_p_max := maxi(1, int(g_cfg.get("plant_crystal_max_hp", 2000)))
	if new_p_max != plant_crystal_max_hp:
		var r := float(plant_crystal_hp) / float(maxi(1, plant_crystal_max_hp))
		plant_crystal_max_hp = new_p_max
		if not is_pvp_over:
			plant_crystal_hp = maxi(1, roundi(new_p_max * r))
		_refresh_plant_crystal_tex()

	var new_z_max := maxi(1, int(g_cfg.get("zombie_crystal_max_hp", 2000)))
	if is_instance_valid(zombie_crystal):
		zombie_crystal.sync_max_hp(new_z_max)
		zombie_crystal_max_hp = zombie_crystal.hp_component.max_hp
		zombie_crystal_hp = zombie_crystal.hp_component.curr_hp

	# 同步开局已解锁勾选项
	for pid in PvpSession.PLANT_ORDER:
		if bool(PvpSession.cfg["plants"][str(pid)].get("start_unlocked", false)):
			plant_cards_state[pid]["unlocked"] = true
	for zid in PvpSession.ZOMBIE_ORDER:
		if bool(PvpSession.cfg["zombies"][str(zid)].get("start_unlocked", false)):
			zombie_cards_state[zid]["unlocked"] = true
	if unlock_target["plant"] == -1 or plant_cards_state.get(unlock_target["plant"], {}).get("unlocked", false):
		unlock_target["plant"] = _first_locked_card("plant")
	if unlock_target["zombie"] == -1 or zombie_cards_state.get(unlock_target["zombie"], {}).get("unlocked", false):
		unlock_target["zombie"] = _first_locked_card("zombie")

	pvp_state_changed.emit()


func _on_plant_crystal_hit(dmg: int, hit_pos: Vector2, is_heavy: bool) -> void:
	if is_pvp_over:
		return
	plant_crystal_hp = maxi(0, plant_crystal_hp - dmg)
	plant_crystal_flash = 0.16
	_refresh_plant_crystal_tex()
	impact_ripples.append({"pos": hit_pos, "color": Color(1.0, 0.36, 0.36), "t": 0.0})
	_spawn_floating_world_text(hit_pos, "-%d" % dmg, Color(1.0, 0.32, 0.32), 22 if is_heavy else 18)
	pvp_state_changed.emit()
	if plant_crystal_hp <= 0:
		_finish_pvp_match("zombie")


func _on_zombie_crystal_damaged(new_hp: int, max_hp: int, dmg: int, hit_pos: Vector2) -> void:
	if is_pvp_over:
		return
	zombie_crystal_hp = new_hp
	zombie_crystal_max_hp = max_hp
	impact_ripples.append({"pos": hit_pos, "color": Color(0.92, 0.50, 1.0), "t": 0.0})
	_spawn_floating_world_text(hit_pos, "-%d" % dmg, Color(0.96, 0.52, 1.0), 19)
	pvp_state_changed.emit()


func _refresh_plant_crystal_tex() -> void:
	if not is_instance_valid(plant_crystal_sprite):
		return
	var ratio := float(plant_crystal_hp) / float(maxi(1, plant_crystal_max_hp))
	plant_crystal_sprite.texture = PLANT_CRYSTAL_DMG_TEX if ratio < 0.5 else PLANT_CRYSTAL_TEX


func _finish_pvp_match(winner: String) -> void:
	if is_pvp_over:
		return
	is_pvp_over = true
	pvp_winner = winner
	_clear_cursor_preview()
	main_game_progress = E_MainGameProgress.GAME_OVER
	if winner == "plant":
		SoundManager.play_other_SFX("winmusic")
	else:
		SoundManager.play_other_SFX("losemusic")
	EventBus.push_event("main_game_camera_shake", [Vector2(8, 10), 0.4, 24.0])
	pvp_match_ended.emit(winner)


func toggle_pvp_pause() -> bool:
	if is_pvp_over:
		return is_pvp_paused
	is_pvp_paused = not is_pvp_paused
	get_tree().paused = is_pvp_paused
	return is_pvp_paused


func toggle_pvp_bgm() -> bool:
	if SoundManager.bgm_play.playing:
		SoundManager.bgm_play.stop()
		return false
	if is_instance_valid(bgm_main_game):
		SoundManager.play_bgm(bgm_main_game)
		return true
	return false


func toggle_pvp_sfx() -> bool:
	var bus_idx := SoundManagerClass.Bus.SFX
	var muted := not AudioServer.is_bus_mute(bus_idx)
	AudioServer.set_bus_mute(bus_idx, muted)
	return not muted


func cycle_game_speed() -> float:
	if current_speed_scale < 1.1:
		current_speed_scale = 1.25
	elif current_speed_scale < 1.4:
		current_speed_scale = 1.5
	else:
		current_speed_scale = 1.0
	Global.time_scale = current_speed_scale
	Engine.time_scale = current_speed_scale
	return current_speed_scale


func restart_pvp_match() -> void:
	is_pvp_paused = false
	TreePauseManager.end_tree_pause_clear_all_pause_factors()
	get_tree().paused = false
	current_speed_scale = 1.0
	Global.time_scale = 1.0
	Engine.time_scale = 1.0
	PvpSession.reset_quiz_for_new_match()
	get_tree().reload_current_scene()


func _unhandled_input(event: InputEvent) -> void:
	if is_pvp_over or is_pvp_paused:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		selected_plant_id = -1
		selected_zombie_id = -1
		is_shovel_selected = false
		_clear_cursor_preview()
		pvp_state_changed.emit()
		return

	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var vp := get_viewport()
	var k := (event as InputEventKey).keycode
	var f_owner := vp.gui_get_focus_owner() if vp else null

	if k == KEY_ESCAPE:
		if f_owner != null:
			vp.gui_release_focus()
		else:
			selected_plant_id = -1
			selected_zombie_id = -1
			is_shovel_selected = false
			_clear_cursor_preview()
			pvp_state_changed.emit()
		vp.set_input_as_handled()
		return

	# 全局快捷切入左右答题框：F1 / Tab 聚焦植物答题框；F2 聚焦僵尸答题框
	if k == KEY_F1 or (k == KEY_TAB and not (f_owner is LineEdit)):
		if is_instance_valid(external_ui) and external_ui.has_method("focus_side_input"):
			external_ui.call("focus_side_input", "plant")
			vp.set_input_as_handled()
			return
	elif k == KEY_F2:
		if is_instance_valid(external_ui) and external_ui.has_method("focus_side_input"):
			external_ui.call("focus_side_input", "zombie")
			vp.set_input_as_handled()
			return

	if f_owner is LineEdit or f_owner is TextEdit or f_owner is SpinBox:
		return
	# 植物方键盘操作：1~7选卡，WASD移格子，空格种植
	if k >= KEY_1 and k <= KEY_7:
		kb_plant_active = true
		click_pvp_card("plant", PvpSession.PLANT_ORDER[k - KEY_1])
		vp.set_input_as_handled()
	elif k == KEY_W:
		kb_plant_active = true
		kb_plant_row = posmod(kb_plant_row - 1, 5)
	elif k == KEY_S:
		kb_plant_active = true
		kb_plant_row = posmod(kb_plant_row + 1, 5)
	elif k == KEY_A:
		kb_plant_active = true
		kb_plant_col = maxi(0, kb_plant_col - 1)
	elif k == KEY_D:
		kb_plant_active = true
		kb_plant_col = mini(PLANT_MAX_COL, kb_plant_col + 1)
	elif k == KEY_F:
		kb_plant_active = true
		toggle_pvp_shovel()
		vp.set_input_as_handled()
	elif k == KEY_SPACE:
		kb_plant_active = true
		if is_shovel_selected:
			_try_shovel_cell(plant_cell_manager.all_plant_cells[kb_plant_row][kb_plant_col])
		else:
			try_place_plant_at(kb_plant_row, kb_plant_col)
		vp.set_input_as_handled()

	# 僵尸方键盘操作：U/I/O/P/J/K/L 选卡，↑/↓ 选行，← 投放
	var z_keys := [KEY_U, KEY_I, KEY_O, KEY_P, KEY_J, KEY_K, KEY_L]
	var zi := z_keys.find(k)
	if zi >= 0:
		kb_zombie_active = true
		click_pvp_card("zombie", PvpSession.ZOMBIE_ORDER[zi])
		vp.set_input_as_handled()
	elif k == KEY_UP:
		kb_zombie_active = true
		kb_zombie_row = posmod(kb_zombie_row - 1, 5)
		vp.set_input_as_handled()
	elif k == KEY_DOWN:
		kb_zombie_active = true
		kb_zombie_row = posmod(kb_zombie_row + 1, 5)
		vp.set_input_as_handled()
	elif k == KEY_LEFT:
		kb_zombie_active = true
		try_spawn_zombie_in_row(kb_zombie_row)
		vp.set_input_as_handled()


func _spawn_floating_world_text(world_pos: Vector2, txt: String, col: Color, fsize: int = 18) -> void:
	var lbl := Label.new()
	lbl.text = txt
	var ls := LabelSettings.new()
	ls.font = FONT_PVZ
	ls.font_size = fsize
	ls.font_color = col
	ls.outline_size = 5
	ls.outline_color = Color(0, 0, 0, 0.9)
	lbl.label_settings = ls
	lbl.position = world_pos - Vector2(60, 12)
	lbl.z_index = 4050
	add_child(lbl)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 38.0, 0.95)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.95).set_delay(0.25)
	tw.chain().tween_callback(lbl.queue_free)
