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
const MAIN_MENU_SCENE_PATH := "res://scenes/pvp/MainMenuClassroom.tscn"
const PVP_SCENE_PATH := "res://scenes/pvp/MainGamePvp.tscn"

const CAMERA_PVP_POS := Vector2(-288.4, -145.3)
const CAMERA_PVP_ZOOM := Vector2(1.26, 1.26)
const ARENA_UI_RECT := Rect2(306.0, 190.0, 1148.0, 742.0)

const CAMERA_PVE_POS := Vector2(-350.4, -126.7)
const CAMERA_PVE_ZOOM := Vector2(1.30, 1.30)
const ARENA_PVE_RECT := Rect2(306.0, 166.0, 1454.0, 778.0)

const PLANT_MAX_COL := 4 # PVP 模式下第 1~5 列 (0..4) 种植物；PVE 模式下开放全部 9 列 (0..8)

@export var is_pve_mode: bool = false

var pve_max_waves: int = 20
var pve_curr_wave: int = 0
var pve_first_wave_countdown: float = 0.0
var pve_wave_started: bool = false
var pve_is_end_wave: bool = false
var pve_zombies_killed: int = 0
var pve_status_text: String = "准备布阵"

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

## 鼠标跟随预览 + 格子/行落点半透明虚影（复刻原版 PvZ 双层丝滑放置手感）
var cursor_preview: Node2D = null
var cell_ghost_preview: Node2D = null
var hovered_cell: PlantCell = null
var hovered_grid_rc: Vector2i = Vector2i(-1, -1) # x=row(0..4), y=col(0..8, 从左到右真实列号)
var hovered_zombie_row: int = -1
var shovel_highlight_plant: Plant000Base = null
var _last_canvas_mouse_pos: Vector2 = Vector2(-9999.0, -9999.0)
var _has_mouse_event: bool = false
var zone_overlay: Node2D = null
var fx_overlay: Node2D = null
var impact_ripples: Array[Dictionary] = []

var is_pvp_paused: bool = false
var is_pvp_over: bool = false
var pvp_winner: String = ""
var current_speed_scale: float = 1.0
var is_quiz_answering_active: bool = false
var is_quiz_auto_paused: bool = false

## 当前关卡配置与本局实际携带的 7 张植物卡组（PVE 支持 1-1~5-10 与 48 种植物自由选卡）
var current_level: Dictionary = {}
var active_plant_deck: Array[int] = []
var _pending_scene_redirect: bool = false

var external_ui: CanvasLayer


func get_row_count() -> int:
	if is_instance_valid(plant_cell_manager) and not plant_cell_manager.all_plant_cells.is_empty():
		return plant_cell_manager.all_plant_cells.size()
	return 5


func get_plant_max_col() -> int:
	return 8 if is_pve_mode else PLANT_MAX_COL


func get_arena_rect() -> Rect2:
	return ARENA_PVE_RECT if is_pve_mode else ARENA_UI_RECT


func _detect_scene_kind() -> String:
	var sp := scene_file_path
	if sp.contains("Back"):
		return "back"
	if sp.contains("Roof"):
		return "roof"
	return "front"


func _build_pve_zombie_refresh_types() -> Array[CharacterRegistry.ZombieType]:
	var arr: Array[CharacterRegistry.ZombieType] = []
	var lv_zombies: Array = current_level.get("zombies", PvpSession.ZOMBIE_ORDER)
	for zid_raw in lv_zombies:
		var zid := int(zid_raw)
		var u: Dictionary = PvpSession.cfg["zombies"].get(str(zid), {})
		if bool(u.get("pve_enabled", true)):
			arr.append(zid as CharacterRegistry.ZombieType)
	if arr.is_empty():
		arr.append(CharacterRegistry.ZombieType.Z001Norm)
	return arr


func _enter_tree() -> void:
	if OS.has_feature("pve_edition"):
		is_pve_mode = true
	PvpSession.set_edition_mode(is_pve_mode)

	var g_cfg: Dictionary = PvpSession.cfg["global"]
	var ld := ResourceLevelData.new()
	ld.is_day_sun = false
	ld.look_show_zombie = false
	ld.can_choosed_card = false
	ld.is_shovel = false

	if is_pve_mode:
		current_level = PvpSession.get_current_level()
		var expected_scene := str(current_level.get("scene", "front"))
		var actual_scene := _detect_scene_kind()
		_pending_scene_redirect = (expected_scene != actual_scene and get_tree().current_scene == self)

		# 若当前加载的场景地形与存档关卡一致，按本关配置；否则按本场景安全兜底后在 _ready 瞬切目标场景
		var eff_lv: Dictionary = current_level
		if expected_scene != actual_scene:
			if actual_scene == "back":
				eff_lv = PveLevels.get_level_by_id("3-1")
			elif actual_scene == "roof":
				eff_lv = PveLevels.get_level_by_id("5-1")
			else:
				eff_lv = PveLevels.get_level_by_id("1-1")
			if not _pending_scene_redirect:
				current_level = eff_lv

		DisplayServer.window_set_title("植物大战僵尸：课堂答题PVE经典版 · %s %s" % [eff_lv["id"], eff_lv["title"]])
		match actual_scene:
			"back":
				ld.game_sences = MainSceneRegistry.MainScenes.MainGameBack
			"roof":
				ld.game_sences = MainSceneRegistry.MainScenes.MainGameRoof
			_:
				ld.game_sences = MainSceneRegistry.MainScenes.MainGameFront

		ld.game_BG = eff_lv["bg"]
		ld.game_BGM = eff_lv["bgm"]
		ld.is_day = bool(eff_lv["is_day"])
		ld.is_fog = bool(eff_lv["is_fog"])
		ld.is_rain = bool(eff_lv["is_rain"])
		ld.is_have_tombston = int(eff_lv["tombstones"]) > 0
		ld.init_tombstone_num = int(eff_lv["tombstones"])
		ld.is_bungi = bool(eff_lv["is_bungi"])
		ld.is_lawn_mover = bool(g_cfg.get("pve_enable_lawnmowers", true))
		ld.is_zombie_can_home = true
		ld.game_round = 1

		var pre_pots := int(eff_lv.get("pre_pots", 0))
		if pre_pots > 0:
			var pre_list: Array[PrePlantResource] = []
			for col_idx in range(1, pre_pots + 1):
				var pp := PrePlantResource.new()
				pp.plant_type = CharacterRegistry.PlantType.P034FlowerPot
				pp.plant_cell_pos = Vector2i(0, col_idx)
				pre_list.append(pp)
			ld.all_pre_plant_data = pre_list

		if bool(eff_lv.get("is_boss", false)):
			ld.monster_mode = ConstLevelData.E_MonsterMode.Null
			ld.boss_type = CharacterRegistry.ZombieBossType.ZB001Doctor
			ld.win_on_boss_death = true
			ld.boss_spawn_wave = 0
			pve_max_waves = 10
			ld.max_wave = 10
		else:
			ld.monster_mode = ConstLevelData.E_MonsterMode.Norm
			var override_waves := int(g_cfg.get("pve_max_waves", 0))
			var base_waves := int(eff_lv.get("waves", 20))
			var chosen_waves := override_waves if override_waves >= 10 else base_waves
			pve_max_waves = maxi(10, int(roundi(float(chosen_waves) / 10.0)) * 10)
			ld.max_wave = pve_max_waves
			ld.zombie_multy = maxi(1, int(g_cfg.get("pve_zombie_multy", 1)) * int(eff_lv.get("zombie_multy", 1)))
			ld.zombie_refresh_types = _build_pve_zombie_refresh_types()

		ld.is_bowling_stripe = false
		ld.plant_cell_col_j = 8
		ld.plant_cell_can_use["left_can_plant"] = true
		ld.plant_cell_can_use["right_can_plant"] = true
		ld.plant_cell_can_use["left_can_zombie"] = false
		ld.plant_cell_can_use["right_can_zombie"] = false
	else:
		ld.game_sences = MainSceneRegistry.MainScenes.MainGameFront
		ld.game_BG = ConstLevelData.GameBg.FrontDay
		ld.game_BGM = ConstLevelData.GameBGM.FrontDay
		ld.is_day = true
		ld.is_lawn_mover = false
		ld.is_zombie_can_home = false
		ld.monster_mode = ConstLevelData.E_MonsterMode.Null
		ld.is_bowling_stripe = true
		ld.plant_cell_col_j = PLANT_MAX_COL
		ld.plant_cell_can_use["left_can_plant"] = true
		ld.plant_cell_can_use["right_can_plant"] = false
		ld.plant_cell_can_use["left_can_zombie"] = false
		ld.plant_cell_can_use["right_can_zombie"] = true

	Global.game_para = ld
	game_para = ld
	super._enter_tree()


func _ready() -> void:
	if _pending_scene_redirect:
		call_deferred("load_pve_level", PvpSession.current_level_id, false)
		return
	super._ready()
	_setup_pvp_arena()


func main_game_start() -> void:
	# 跳过单机闯关开场红字等待，直接进入实时战斗状态
	_round_end_claimed = false
	_round_end_by_boss = false
	_round_transition_pending = false
	main_game_progress = E_MainGameProgress.MAIN_GAME
	if is_pve_mode:
		pve_curr_wave = 0
		pve_wave_started = false
		pve_is_end_wave = false
		pve_zombies_killed = 0
		if game_para.is_fog and is_instance_valid(background_manager) and is_instance_valid(background_manager.fog):
			background_manager.fog.start_round()
		if game_para.init_tombstone_num > 0:
			plant_cell_manager.create_tombstone(game_para.init_tombstone_num)
		if game_para.has_boss() and game_para.boss_spawn_wave == 0:
			pve_wave_started = true
			pve_status_text = "终极决战：击败僵王博士！"
			var boss := zombie_manager.create_boss()
			if is_instance_valid(boss) and is_instance_valid(boss.hp_component):
				boss.hp_component.signal_hp_loss.connect(func(_hp, _d = true): pvp_state_changed.emit())
			SoundManager.play_other_SFX("awooga")
			_spawn_floating_world_text(Vector2(380, 120), "★ 终极 BOSS：僵王博士降临屋顶！", Color(1.0, 0.45, 0.35), 24)
		else:
			pve_first_wave_countdown = maxf(2.0, float(PvpSession.cfg["global"].get("pve_first_wave_delay", 10.0)))
			pve_status_text = "准备布阵（%.0fs后首波僵尸进场）" % ceilf(pve_first_wave_countdown)
		pvp_state_changed.emit()
	else:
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
	if not is_pve_mode and has_node("CanvasLayerBG/Background/Home"):
		$CanvasLayerBG/Background/Home.disable_home()

	if is_pve_mode:
		camera_2d.zoom = CAMERA_PVE_ZOOM
		camera_2d.position = CAMERA_PVE_POS
		if is_instance_valid(canvas_layer_ui):
			canvas_layer_ui.layer = 40
		if is_instance_valid(ui_remind_word):
			ui_remind_word.set_anchors_preset(Control.PRESET_TOP_LEFT)
			ui_remind_word.position = ARENA_PVE_RECT.position
			ui_remind_word.size = ARENA_PVE_RECT.size
		if is_instance_valid(zombie_manager) and is_instance_valid(zombie_manager.zombie_wave_manager):
			zombie_manager.zombie_wave_manager.flag_progress_bar.visible = false
	else:
		camera_2d.zoom = CAMERA_PVP_ZOOM
		camera_2d.position = CAMERA_PVP_POS

	# 2. 初始化经济、水晶与 Mode A 卡牌锁定状态（使用当前关卡/自选的 7 张植物卡组）
	var g_cfg: Dictionary = PvpSession.cfg["global"]
	sun_amount = int(g_cfg.get("initial_sun", 150))
	if is_pve_mode and bool(current_level.get("is_boss", false)):
		sun_amount = maxi(sun_amount, 300)
	brain_amount = int(g_cfg.get("initial_brain", 150))
	plant_crystal_max_hp = maxi(1, int(g_cfg.get("plant_crystal_max_hp", 2000)))
	plant_crystal_hp = plant_crystal_max_hp
	zombie_crystal_max_hp = maxi(1, int(g_cfg.get("zombie_crystal_max_hp", 2000)))
	zombie_crystal_hp = zombie_crystal_max_hp

	active_plant_deck = PvpSession.get_active_plant_deck()
	plant_cards_state.clear()
	for pid in active_plant_deck:
		var u: Dictionary = PvpSession.cfg["plants"].get(str(pid), {})
		var su: bool = bool(u.get("start_unlocked", false))
		plant_cards_state[pid] = {
			"unlocked": su,
			"progress": int(u.get("unlock_questions", 1)) if su else 0,
			"cd": 0.0,
		}
	zombie_cards_state.clear()
	for zid in PvpSession.ZOMBIE_ORDER:
		var u: Dictionary = PvpSession.cfg["zombies"].get(str(zid), {})
		var su: bool = bool(u.get("start_unlocked", false))
		zombie_cards_state[zid] = {
			"unlocked": su,
			"progress": int(u.get("unlock_questions", 1)) if su else 0,
			"cd": 0.0,
		}

	# 订阅向日葵/阳光菇/双子向日葵产出的世界阳光，并默认开启顺滑自动拾取
	EventBus.subscribe("add_sun_value", _on_world_sun_collected)
	if is_instance_valid(Global.config_service):
		Global.config_service.auto_collect_sun = bool(g_cfg.get("auto_collect_sun", true))

	unlock_target["plant"] = _first_locked_card("plant")
	unlock_target["zombie"] = _first_locked_card("zombie")

	# 3. 绑定草坪格子信号（禁用单机 RTL 小按钮拦截，由连续坐标引擎实现零死角按下即放 + 拖拽即放）
	for r in range(plant_cell_manager.all_plant_cells.size()):
		var row_arr: Array = plant_cell_manager.all_plant_cells[r]
		for c in range(row_arr.size()):
			var cell: PlantCell = row_arr[c]
			if is_instance_valid(cell.button):
				cell.button.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var rr := r
			var cc := c
			cell.click_cell.connect(func(_emitted = null): _on_pvp_grid_cell_clicked(rr, cc, cell))
			cell.cell_mouse_enter.connect(func(_emitted = null):
				hovered_cell = cell
				hovered_grid_rc = Vector2i(rr, cc)
				hovered_zombie_row = rr
			)
			cell.cell_mouse_exit.connect(func(_emitted = null):
				if hovered_cell == cell:
					hovered_cell = null
					hovered_grid_rc = Vector2i(-1, -1)
			)

	bullets.child_entered_tree.connect(_on_bullet_spawned)
	PvpSession.stats_changed.connect(_on_live_stats_changed)

	# 4. 创建战场机制（PVP 双水晶 vs PVE 经典自然波次钩子）与视觉引导层
	if is_pve_mode:
		_setup_pve_wave_hooks()
	else:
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

	if is_pve_mode and PvpSession.open_level_select_on_ready:
		PvpSession.open_level_select_on_ready = false
		external_ui.call_deferred("open_level_select_modal")


func _on_world_sun_collected(val: int) -> void:
	if is_pvp_over:
		return
	sun_amount += int(val)
	pvp_state_changed.emit()


func get_pve_boss_hp_info() -> Dictionary:
	if not is_pve_mode or not is_instance_valid(zombie_manager):
		return {"active": false, "hp": 0, "max_hp": 1}
	var bosses := zombie_manager.get_living_bosses()
	if bosses.is_empty():
		return {"active": bool(current_level.get("is_boss", false)), "hp": 0, "max_hp": 1}
	var b: ZB000Base = bosses[0]
	if is_instance_valid(b) and is_instance_valid(b.hp_component):
		return {"active": true, "hp": maxi(0, b.hp_component.curr_hp), "max_hp": maxi(1, b.hp_component.max_hp)}
	return {"active": true, "hp": 0, "max_hp": 1}


func complete_boss_victory(_glo_pos: Vector2) -> void:
	if not is_pve_mode or is_pvp_over:
		return
	if is_instance_valid(zombie_manager) and is_instance_valid(zombie_manager.zombie_wave_manager):
		zombie_manager.zombie_wave_manager.stop_wave_refresh()
	if is_instance_valid(ui_remind_word):
		ui_remind_word.visible = false
	_finish_pvp_match("plant")


func _cleanup_before_scene_change() -> void:
	is_pvp_paused = false
	is_quiz_answering_active = false
	is_quiz_auto_paused = false
	if is_instance_valid(zombie_manager) and is_instance_valid(zombie_manager.zombie_wave_manager):
		zombie_manager.zombie_wave_manager.stop_wave_refresh()
	TreePauseManager.end_tree_pause_clear_all_pause_factors()
	get_tree().paused = false
	current_speed_scale = 1.0
	Global.time_scale = 1.0
	Engine.time_scale = 1.0
	SoundManager.bgm_play.stop()
	EventBus.clear_subscriptions()
	PvpSession.reset_quiz_for_new_match()


func load_pve_level(level_id: String, reset_custom_deck: bool = true) -> void:
	_cleanup_before_scene_change()
	var target_scene := PvpSession.select_pve_level(level_id, reset_custom_deck)
	get_tree().change_scene_to_file(target_scene)


func go_to_main_menu() -> void:
	_cleanup_before_scene_change()
	PvpSession.open_level_select_on_ready = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE_PATH)


func switch_mode(to_pve: bool) -> void:
	_cleanup_before_scene_change()
	PvpSession.open_level_select_on_ready = false
	PvpSession.set_edition_mode(to_pve)
	if to_pve:
		get_tree().change_scene_to_file(PvpSession.get_pve_scene_path_for_current_level())
	else:
		get_tree().change_scene_to_file(PVP_SCENE_PATH)


func _setup_pve_wave_hooks() -> void:
	if is_instance_valid(zombie_manager) and is_instance_valid(zombie_manager.zombie_wave_manager):
		if not zombie_manager.zombie_wave_manager.signal_wave_refresh.is_connected(_on_pve_wave_refreshed):
			zombie_manager.zombie_wave_manager.signal_wave_refresh.connect(_on_pve_wave_refreshed)
	for row_node in zombie_manager.all_zombie_rows:
		if is_instance_valid(row_node) and not row_node.child_entered_tree.is_connected(_on_pve_row_child_entered):
			row_node.child_entered_tree.connect(_on_pve_row_child_entered)


func _on_pve_row_child_entered(node: Node) -> void:
	if not is_pve_mode or not (node is Zombie000Base):
		return
	var z := node as Zombie000Base
	if z.is_node_ready():
		_on_pve_zombie_ready(z)
	else:
		z.ready.connect(_on_pve_zombie_ready.bind(z), CONNECT_ONE_SHOT)


func _on_pve_zombie_ready(z: Zombie000Base) -> void:
	if not is_instance_valid(z) or z.get_meta("pve_stats_applied", false):
		return
	z.set_meta("pve_stats_applied", true)
	var zt := int(z.zombie_type)
	if z is Zombie025Imp:
		var g_cfg: Dictionary = PvpSession.cfg["zombies"].get("24", {})
		var imp_hp := maxi(20, int(g_cfg.get("imp_hp", 270)))
		if is_instance_valid(z.hp_component):
			z.hp_component.max_hp = imp_hp
			z.hp_component.curr_hp = imp_hp
	elif zt == int(CharacterRegistry.ZombieType.Z002Flag):
		_apply_custom_stats_to_zombie(z, int(CharacterRegistry.ZombieType.Z001Norm))
	elif PvpSession.cfg["zombies"].has(str(zt)):
		_apply_custom_stats_to_zombie(z, zt)

	if not z.signal_character_death.is_connected(_on_pve_zombie_died):
		z.signal_character_death.connect(_on_pve_zombie_died, CONNECT_ONE_SHOT)
	pvp_state_changed.emit()


func _on_pve_zombie_died() -> void:
	pve_zombies_killed += 1
	pvp_state_changed.emit()


func _on_pve_wave_refreshed(is_end: bool) -> void:
	if not is_pve_mode:
		return
	pve_curr_wave = maxi(1, zombie_manager.zombie_wave_manager.curr_wave + 1)
	pve_is_end_wave = is_end
	if is_end:
		pve_status_text = "最后一波僵尸来袭！清空即获胜！"
	elif pve_curr_wave % 10 == 0:
		pve_status_text = "第 %d 面旗帜大波僵尸正在进攻！" % int(pve_curr_wave / 10)
	else:
		pve_status_text = "第 %d / %d 波进攻中" % [pve_curr_wave, pve_max_waves]
	pvp_state_changed.emit()


func get_pve_progress_ratio() -> float:
	if not is_pve_mode or not is_instance_valid(zombie_manager) or not is_instance_valid(zombie_manager.zombie_wave_manager):
		return 0.0
	var fpb := zombie_manager.zombie_wave_manager.flag_progress_bar
	if is_instance_valid(fpb):
		return clampf(fpb.chase_value / 100.0, 0.0, 1.0)
	return clampf(float(pve_curr_wave) / float(maxi(1, pve_max_waves)), 0.0, 1.0)


func get_pve_alive_zombies() -> int:
	if not is_instance_valid(zombie_manager):
		return 0
	return maxi(0, zombie_manager.curr_zombie_num)


func get_pve_lawnmowers_left() -> int:
	if not is_instance_valid(game_item_manager) or not is_instance_valid(game_item_manager.gim_lawn_mover):
		return 0
	var cnt := 0
	for lm in game_item_manager.gim_lawn_mover.all_lawn_movers:
		if is_instance_valid(lm) and not lm.is_queued_for_deletion() and not lm.is_destroyed and not lm.is_moving:
			cnt += 1
	return cnt


func on_zombie_go_home(zombie: Zombie000Base) -> void:
	if not is_pve_mode or is_pvp_over:
		return
	if is_instance_valid(zombie_manager) and is_instance_valid(zombie_manager.zombie_wave_manager):
		zombie_manager.zombie_wave_manager.stop_wave_refresh()
	if is_instance_valid(ui_remind_word):
		ui_remind_word.visible = false
	SoundManager.play_other_SFX("scream")
	_finish_pvp_match("zombie")


func create_trophy(_glo_pos: Vector2) -> void:
	if not is_pve_mode or is_pvp_over:
		return
	if not try_claim_round_end():
		return
	if is_instance_valid(zombie_manager) and is_instance_valid(zombie_manager.zombie_wave_manager):
		zombie_manager.zombie_wave_manager.stop_wave_refresh()
	if is_instance_valid(ui_remind_word):
		ui_remind_word.visible = false
	_finish_pvp_match("plant")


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
	var max_col := get_plant_max_col()

	if not is_pve_mode:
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

	# 3. 选中植物卡或铲子时：显示可种植格子网格、当前格高亮与虚影引导（自适应 5 行前院/屋顶 & 6 行泳池/浓雾）
	if selected_plant_id != -1 or is_shovel_selected:
		var num_rows := get_row_count()
		var base_tint := Color(0.95, 0.30, 0.30, 0.10) if is_shovel_selected else Color(0.25, 0.92, 0.45, 0.09)
		var grid_border := Color(1.0, 0.48, 0.48, 0.24) if is_shovel_selected else Color(0.42, 0.98, 0.58, 0.26)
		for gr in range(num_rows):
			for gc in range(max_col + 1):
				var gcell: PlantCell = plant_cell_manager.all_plant_cells[gr][gc]
				zone_overlay.draw_rect(Rect2(gcell.global_position, gcell.size), base_tint, true)
				zone_overlay.draw_rect(Rect2(gcell.global_position, gcell.size), grid_border, false, 1.0)

		if is_instance_valid(hovered_cell) and hovered_grid_rc.x >= 0:
			if hovered_grid_rc.y <= max_col:
				var ok_to_use := true
				if not is_shovel_selected:
					var cond: ResourcePlantCondition = Global.character_registry.get_plant_info(selected_plant_id, CharacterRegistry.PlantInfoAttribute.PlantConditionResource)
					ok_to_use = cond.judge_is_can_plant(hovered_cell, selected_plant_id)
				else:
					ok_to_use = is_instance_valid(hovered_cell.return_plant_be_shovel_look())
				var fill_c := Color(0.25, 0.96, 0.48, 0.24) if ok_to_use else Color(0.98, 0.28, 0.28, 0.24)
				var border_c := Color(0.40, 1.0, 0.58, 0.96) if ok_to_use else Color(1.0, 0.35, 0.35, 0.96)
				zone_overlay.draw_rect(Rect2(hovered_cell.global_position, hovered_cell.size), fill_c, true)
				zone_overlay.draw_rect(Rect2(hovered_cell.global_position, hovered_cell.size), border_c, false, 3.0)
				if not ok_to_use and not is_shovel_selected:
					zone_overlay.draw_string(FONT_PVZ, hovered_cell.global_position + Vector2(10, hovered_cell.size.y - 8), "不可种植", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.55, 0.55))
			else:
				zone_overlay.draw_rect(Rect2(hovered_cell.global_position, hovered_cell.size), Color(0.98, 0.28, 0.28, 0.20), true)
				zone_overlay.draw_rect(Rect2(hovered_cell.global_position, hovered_cell.size), Color(1.0, 0.40, 0.40, 0.88), false, 2.5)
				zone_overlay.draw_string(FONT_PVZ, hovered_cell.global_position + Vector2(4, hovered_cell.size.y * 0.55), "← 点左侧绿格", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.80, 0.45))

		var tip_w := 460 if is_pve_mode else 398
		zone_overlay.draw_rect(Rect2(45, 579, tip_w, 20), Color(0.05, 0.14, 0.08, 0.78), true)
		var p_tip := ""
		if is_shovel_selected:
			p_tip = "★ 点击已有植物即可铲除（右键取消）"
		elif is_pve_mode:
			p_tip = "★ 左键点击草坪任意格子即可种植（支持拖拽放置 | 右键取消）"
		else:
			p_tip = "★ 左键点击第1~5列绿格种植（支持拖拽放置 | 右键取消）"
		zone_overlay.draw_string(FONT_PVZ, Vector2(54, 593), p_tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.65, 1.0, 0.75))

	# 4. 选中僵尸卡时（仅 PVP）：全行任意位置悬停即选中该行，虚影与出怪点固定在该行最后一格（第9列）
	if not is_pve_mode and selected_zombie_id != -1:
		for gr in range(5):
			var rc0: PlantCell = plant_cell_manager.all_plant_cells[gr][0]
			var rc8: PlantCell = plant_cell_manager.all_plant_cells[gr][8]
			var full_w := (rc8.global_position.x + rc8.size.x) - rc0.global_position.x
			zone_overlay.draw_rect(Rect2(rc0.global_position, Vector2(full_w, rc8.size.y)), Color(0.75, 0.38, 0.98, 0.18), false, 1.0)
			zone_overlay.draw_rect(Rect2(rc8.global_position, rc8.size), Color(0.78, 0.40, 1.0, 0.14), true)
			zone_overlay.draw_rect(Rect2(rc8.global_position, rc8.size), Color(0.88, 0.55, 1.0, 0.35), false, 1.5)

		if hovered_zombie_row >= 0 and hovered_zombie_row < 5:
			var c0: PlantCell = plant_cell_manager.all_plant_cells[hovered_zombie_row][0]
			var c8: PlantCell = plant_cell_manager.all_plant_cells[hovered_zombie_row][8]
			var row_w := (c8.global_position.x + c8.size.x) - c0.global_position.x
			var full_band := Rect2(c0.global_position, Vector2(row_w, c8.size.y))
			zone_overlay.draw_rect(full_band, Color(0.78, 0.38, 1.0, 0.16), true)
			zone_overlay.draw_rect(full_band, Color(0.92, 0.62, 1.0, 0.85), false, 2.5)

			var spawn_rect := Rect2(c8.global_position, c8.size)
			zone_overlay.draw_rect(spawn_rect, Color(0.88, 0.45, 1.0, 0.28 + 0.12 * pulse), true)
			zone_overlay.draw_rect(spawn_rect, Color(1.0, 0.90, 0.35, 0.98), false, 3.2)
			zone_overlay.draw_rect(Rect2(c8.global_position.x - 2, c8.global_position.y + c8.size.y - 20, c8.size.x + 4, 20), Color(0.16, 0.06, 0.26, 0.86), true)
			zone_overlay.draw_string(FONT_PVZ, Vector2(c8.global_position.x + 5, c8.global_position.y + c8.size.y - 6), "第%d行出怪格" % (hovered_zombie_row + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.92, 0.38))

		zone_overlay.draw_rect(Rect2(446, 579, 412, 20), Color(0.13, 0.06, 0.20, 0.80), true)
		zone_overlay.draw_string(FONT_PVZ, Vector2(454, 593), "★ 鼠标移到哪一行即选中哪行，点击任意处在该行最后一格出怪", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.94, 0.78, 1.0))


func _get_canvas_mouse_pos() -> Vector2:
	if _has_mouse_event:
		return _last_canvas_mouse_pos
	if is_instance_valid(external_ui):
		return external_ui.get_ui_mouse_pos()
	return get_viewport().get_mouse_position()


func _get_world_mouse_pos() -> Vector2:
	if _has_mouse_event:
		return get_canvas_transform().affine_inverse() * _last_canvas_mouse_pos
	return get_global_mouse_position()


func is_mouse_in_arena() -> bool:
	if is_instance_valid(external_ui) and external_ui.is_blocking_arena_input():
		return false
	return get_arena_rect().has_point(_get_canvas_mouse_pos())


func _resolve_row_at_world(wp: Vector2) -> int:
	if wp.x < 12.0 or wp.x > 918.0 or wp.y < 74.0 or wp.y > 592.0:
		return -1
	var best_r := -1
	var best_dist := 54.0
	for r in range(plant_cell_manager.all_plant_cells.size()):
		var c0: PlantCell = plant_cell_manager.all_plant_cells[r][0]
		var cy := c0.global_position.y + c0.size.y * 0.5
		var d := absf(wp.y - cy)
		if d <= best_dist:
			best_dist = d
			best_r = r
	return best_r


func _resolve_grid_rc_at_world(wp: Vector2) -> Vector2i:
	# 优先精确命中每个格子真实矩形（完美适配 5行前院 / 6行泳池浓雾 / 5行斜面屋顶）
	var rows := plant_cell_manager.all_plant_cells
	for r in range(rows.size()):
		var row_arr: Array = rows[r]
		for c in range(row_arr.size()):
			var cell: PlantCell = row_arr[c]
			if Rect2(cell.global_position, cell.size).has_point(wp):
				return Vector2i(r, c)
	# 容错：格子之间 1~3px 缝隙就近吸附最近格心
	var best_rc := Vector2i(-1, -1)
	var best_d2 := 2600.0
	for r in range(rows.size()):
		var row_arr: Array = rows[r]
		for c in range(row_arr.size()):
			var cell: PlantCell = row_arr[c]
			var center := cell.global_position + cell.size * 0.5
			if absf(wp.x - center.x) <= cell.size.x * 0.58 and absf(wp.y - center.y) <= cell.size.y * 0.58:
				var d2 := wp.distance_squared_to(center)
				if d2 < best_d2:
					best_d2 = d2
					best_rc = Vector2i(r, c)
	return best_rc


func _set_shovel_highlight(candidate: Variant) -> void:
	var next_plant: Plant000Base = candidate as Plant000Base if is_instance_valid(candidate) else null
	if shovel_highlight_plant == next_plant:
		return
	if is_instance_valid(shovel_highlight_plant):
		shovel_highlight_plant.be_shovel_look_end()
	shovel_highlight_plant = next_plant
	if is_instance_valid(shovel_highlight_plant):
		shovel_highlight_plant.be_shovel_look()


func _update_arena_hover_from_mouse() -> void:
	if not is_mouse_in_arena():
		hovered_cell = null
		hovered_grid_rc = Vector2i(-1, -1)
		hovered_zombie_row = -1
		_set_shovel_highlight(null)
		return
	var wp := _get_world_mouse_pos()
	hovered_zombie_row = _resolve_row_at_world(wp)
	hovered_grid_rc = _resolve_grid_rc_at_world(wp)
	if hovered_grid_rc.x >= 0 and hovered_grid_rc.y >= 0:
		hovered_cell = plant_cell_manager.all_plant_cells[hovered_grid_rc.x][hovered_grid_rc.y]
	else:
		hovered_cell = null

	if is_shovel_selected and is_instance_valid(hovered_cell) and hovered_grid_rc.y <= get_plant_max_col():
		_set_shovel_highlight(hovered_cell.return_plant_be_shovel_look())
	else:
		_set_shovel_highlight(null)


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

	# PVE 首波进场倒计时（受暂停控制，与经典版一致）
	if is_pve_mode and not pve_wave_started and main_game_progress == E_MainGameProgress.MAIN_GAME:
		var prev_sec := ceili(pve_first_wave_countdown)
		pve_first_wave_countdown = maxf(0.0, pve_first_wave_countdown - delta)
		var cur_sec := ceili(pve_first_wave_countdown)
		if pve_first_wave_countdown <= 0.0:
			pve_wave_started = true
			pve_status_text = "第 1 / %d 波进攻中" % pve_max_waves
			SoundManager.play_other_SFX("awooga")
			if is_instance_valid(zombie_manager) and is_instance_valid(zombie_manager.zombie_wave_manager):
				zombie_manager.zombie_wave_manager.start_first_wave()
				zombie_manager.zombie_wave_manager.flag_progress_bar.visible = false
			_spawn_floating_world_text(Vector2(380, 118), "★ 僵尸来袭！保卫家园！", Color(1.0, 0.88, 0.30), 23)
			pvp_state_changed.emit()
		elif cur_sec != prev_sec:
			pve_status_text = "准备布阵（%ds后首波僵尸进场）" % cur_sec
			pvp_state_changed.emit()

	# 实时同步草坪悬停坐标 + 原版双层跟随/吸附虚影
	_update_arena_hover_from_mouse()
	if is_instance_valid(cursor_preview):
		cursor_preview.global_position = _get_world_mouse_pos()
	if is_instance_valid(cell_ghost_preview):
		if selected_plant_id != -1 and is_instance_valid(hovered_cell) and hovered_grid_rc.y >= 0 and hovered_grid_rc.y <= get_plant_max_col():
			var cond: ResourcePlantCondition = Global.character_registry.get_plant_info(selected_plant_id, CharacterRegistry.PlantInfoAttribute.PlantConditionResource)
			if cond.judge_is_can_plant(hovered_cell, selected_plant_id):
				cell_ghost_preview.visible = true
				cell_ghost_preview.global_position = hovered_cell.get_new_plant_static_shadow_global_position(cond.place_plant_in_cell)
			else:
				cell_ghost_preview.visible = false
		elif not is_pve_mode and selected_zombie_id != -1 and hovered_zombie_row >= 0 and hovered_zombie_row < 5:
			var c8: PlantCell = plant_cell_manager.all_plant_cells[hovered_zombie_row][8]
			var sy := zombie_manager.all_zombie_rows[hovered_zombie_row].zombie_create_position.global_position.y
			cell_ghost_preview.visible = true
			cell_ghost_preview.global_position = Vector2(c8.global_position.x + c8.size.x * 0.5, sy)
		else:
			cell_ghost_preview.visible = false

	if is_instance_valid(zone_overlay):
		zone_overlay.queue_redraw()

	# 1. 卡牌冷却推进
	for pid in plant_cards_state.keys():
		if plant_cards_state[pid]["cd"] > 0.0:
			plant_cards_state[pid]["cd"] = maxf(0.0, plant_cards_state[pid]["cd"] - delta)
	if not is_pve_mode:
		for zid in zombie_cards_state.keys():
			if zombie_cards_state[zid]["cd"] > 0.0:
				zombie_cards_state[zid]["cd"] = maxf(0.0, zombie_cards_state[zid]["cd"] - delta)

	# 2. 自然阳光与大脑恢复（PVE 仅恢复阳光）
	var g_cfg: Dictionary = PvpSession.cfg["global"]
	sun_regen_timer += delta
	if sun_regen_timer >= maxf(0.5, float(g_cfg.get("sun_regen_sec", 5.0))):
		sun_regen_timer = 0.0
		var s_gain := int(g_cfg.get("sun_regen_amount", 25))
		if s_gain > 0:
			sun_amount += s_gain
			_spawn_floating_world_text(Vector2(140 + randf_range(-35, 110), 122), "★ +%d 阳光" % s_gain, Color(1.0, 0.94, 0.30), 17)
			pvp_state_changed.emit()

	if not is_pve_mode:
		brain_regen_timer += delta
		if brain_regen_timer >= maxf(0.5, float(g_cfg.get("brain_regen_sec", 5.0))):
			brain_regen_timer = 0.0
			var b_gain := int(g_cfg.get("brain_regen_amount", 25))
			if b_gain > 0:
				brain_amount += b_gain
				_spawn_floating_world_text(Vector2(695 + randf_range(-55, 45), 122), "★ +%d 大脑" % b_gain, Color(0.94, 0.58, 1.0), 17)
				pvp_state_changed.emit()


func _first_locked_card(side: String) -> int:
	var order: Array[int] = active_plant_deck if side == "plant" else PvpSession.ZOMBIE_ORDER
	var map: Dictionary = plant_cards_state if side == "plant" else zombie_cards_state
	for cid in order:
		if map.has(cid) and not map[cid]["unlocked"]:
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
	if is_quiz_answering_active:
		set_quiz_answering_active(false)
	var map: Dictionary = plant_cards_state if side == "plant" else zombie_cards_state
	if not map.has(card_id):
		return
	var st: Dictionary = map[card_id]
	var u: Dictionary = PvpSession.cfg["plants" if side == "plant" else "zombies"][str(card_id)]
	var msg_pos := Vector2(220, 118) if side == "plant" else Vector2(615, 118)
	if not st["unlocked"]:
		set_unlock_target_card(side, card_id)
		_spawn_floating_world_text(msg_pos, "★【%s】未解锁！先在%s答题区答对1题解锁" % [u["name"], "左侧" if side == "plant" else "右侧"], Color(1.0, 0.90, 0.32), 18)
		if is_instance_valid(external_ui):
			external_ui.notify_locked_attempt(side, card_id)
		return

	var cost := int(u.get("cost", 50))
	var cur_res := sun_amount if side == "plant" else brain_amount
	if st["cd"] > 0.0:
		SoundManager.play_other_SFX("buzzer")
		_spawn_floating_world_text(msg_pos, "★【%s】冷却中 (%.1fs)" % [u["name"], st["cd"]], Color(1.0, 0.64, 0.36), 17)
		return
	if cur_res < cost:
		SoundManager.play_other_SFX("buzzer")
		_spawn_floating_world_text(msg_pos, "★ %s不足！需 %d（当前 %d）" % ["阳光" if side == "plant" else "大脑", cost, cur_res], Color(1.0, 0.50, 0.45), 17)
		return

	SoundManager.play_other_SFX("seedlift")
	_set_shovel_highlight(null)
	if side == "plant":
		is_shovel_selected = false
		selected_zombie_id = -1
		selected_plant_id = -1 if selected_plant_id == card_id else card_id
		_refresh_cursor_preview("plant", selected_plant_id)
	else:
		is_shovel_selected = false
		selected_plant_id = -1
		selected_zombie_id = -1 if selected_zombie_id == card_id else card_id
		_refresh_cursor_preview("zombie", selected_zombie_id)
	_update_arena_hover_from_mouse()
	pvp_state_changed.emit()


func begin_card_drag(side: String, card_id: int) -> void:
	if is_pvp_over or is_pvp_paused:
		return
	var cur_sel := selected_plant_id if side == "plant" else selected_zombie_id
	if cur_sel != card_id:
		var map: Dictionary = plant_cards_state if side == "plant" else zombie_cards_state
		if not map.has(card_id):
			return
		var st: Dictionary = map[card_id]
		var u: Dictionary = PvpSession.cfg["plants" if side == "plant" else "zombies"][str(card_id)]
		var cost := int(u.get("cost", 50))
		var cur_res := sun_amount if side == "plant" else brain_amount
		if not st["unlocked"] or st["cd"] > 0.0 or cur_res < cost:
			return
		click_pvp_card(side, card_id)


func begin_shovel_drag() -> void:
	if is_pvp_over or is_pvp_paused:
		return
	if not is_shovel_selected:
		toggle_pvp_shovel()


func try_drop_active_hand_at_mouse() -> void:
	if is_pvp_over or is_pvp_paused:
		return
	_update_arena_hover_from_mouse()
	if is_mouse_in_arena():
		_handle_arena_left_click_at_world(_get_world_mouse_pos())


func toggle_pvp_shovel() -> void:
	if is_pvp_over or is_pvp_paused:
		return
	if is_quiz_answering_active:
		set_quiz_answering_active(false)
	is_shovel_selected = not is_shovel_selected
	selected_plant_id = -1
	selected_zombie_id = -1
	_clear_cursor_preview()
	if is_shovel_selected:
		var sh_node := Node2D.new()
		var sh_spr := Sprite2D.new()
		sh_spr.texture = preload("res://assets/image/ui/ui_card/Shovel_hi_res.png")
		sh_spr.scale = Vector2(0.62, 0.62)
		sh_spr.position = Vector2(14, -18)
		sh_node.add_child(sh_spr)
		sh_node.z_index = 4080
		add_child(sh_node)
		cursor_preview = sh_node
	_update_arena_hover_from_mouse()
	SoundManager.play_other_SFX("shovel")
	pvp_state_changed.emit()


func clear_hand_selection() -> void:
	if selected_plant_id == -1 and selected_zombie_id == -1 and not is_shovel_selected:
		return
	selected_plant_id = -1
	selected_zombie_id = -1
	is_shovel_selected = false
	_set_shovel_highlight(null)
	_clear_cursor_preview()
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
			var body := prev.get_child(0) as Node2D
			body.scale = Vector2.ONE
			var ghost := body.duplicate() as Node2D
			ghost.modulate = Color(1.0, 1.0, 1.0, 0.52)
			ghost.z_index = 3980
			ghost.visible = false
			add_child(ghost)
			cell_ghost_preview = ghost
		prev.modulate = Color(1.0, 1.0, 1.0, 0.90)
		prev.z_index = 4080
		prev.global_position = _get_world_mouse_pos()
		add_child(prev)
		cursor_preview = prev


func _clear_cursor_preview() -> void:
	if is_instance_valid(cursor_preview):
		cursor_preview.queue_free()
	cursor_preview = null
	if is_instance_valid(cell_ghost_preview):
		cell_ghost_preview.queue_free()
	cell_ghost_preview = null


func _on_pvp_grid_cell_clicked(r: int, c: int, cell: PlantCell) -> void:
	if is_pvp_over or is_pvp_paused:
		return
	if not is_pve_mode and selected_zombie_id != -1:
		try_spawn_zombie_in_row(r)
		return
	if c <= get_plant_max_col():
		if is_shovel_selected:
			_try_shovel_cell(cell)
			return
		if selected_plant_id != -1:
			try_place_plant_at(r, c)
			return
	else:
		if selected_plant_id != -1:
			_spawn_floating_world_text(cell.global_position + Vector2(20, 20), "★ 请点击左侧第1~5列绿色格子种植物", Color(0.45, 1.0, 0.62), 16)
			SoundManager.play_other_SFX("buzzer")
			return


func _handle_arena_left_click_at_world(wp: Vector2) -> bool:
	if is_pvp_over or is_pvp_paused:
		return false

	# 1) 手持僵尸卡（仅 PVP）：点击草坪任意一行任意位置即选中该行，并在该行最后一格出怪
	if not is_pve_mode and selected_zombie_id != -1:
		var zr := _resolve_row_at_world(wp)
		if zr >= 0:
			return try_spawn_zombie_in_row(zr)
		return false

	# 2) 手持植物卡：PVE 全9列均可种植，PVP 限左半场第1~5列
	if selected_plant_id != -1:
		var rc := _resolve_grid_rc_at_world(wp)
		if rc.x >= 0:
			if rc.y <= get_plant_max_col():
				return try_place_plant_at(rc.x, rc.y)
			else:
				_spawn_floating_world_text(wp, "★ 请点击草坪左侧第1~5列绿格种植物！", Color(0.45, 1.0, 0.62), 16)
				SoundManager.play_other_SFX("buzzer")
				return false
		return false

	# 3) 手持铲子：点击可种植区内已有植物立即铲除
	if is_shovel_selected:
		var rc := _resolve_grid_rc_at_world(wp)
		if rc.x >= 0 and rc.y <= get_plant_max_col():
			return _try_shovel_cell(plant_cell_manager.all_plant_cells[rc.x][rc.y])
		SoundManager.play_other_SFX("buzzer")
		return false

	# 4) 空手点击草坪时给出温和引导提示
	if wp.y >= 70.0 and wp.y <= 595.0 and wp.x >= 40.0 and wp.x <= 776.0:
		if is_pve_mode or wp.x <= 445.0:
			var any_p_unlocked := false
			for pid in active_plant_deck:
				if plant_cards_state.get(pid, {}).get("unlocked", false):
					any_p_unlocked = true
					break
			if not any_p_unlocked:
				_spawn_floating_world_text(wp, "★ 先在左侧答题解锁植物卡，再点击卡牌种植", Color(1.0, 0.90, 0.35), 16)
			else:
				_spawn_floating_world_text(wp, "★ 请先点击上方木托盘中已解锁的植物卡", Color(0.48, 1.0, 0.65), 16)
		else:
			var any_z_unlocked := false
			for zid in PvpSession.ZOMBIE_ORDER:
				if zombie_cards_state[zid]["unlocked"]:
					any_z_unlocked = true
					break
			if not any_z_unlocked:
				_spawn_floating_world_text(wp, "★ 先在右侧答题解锁僵尸卡，再点击卡牌出怪", Color(1.0, 0.90, 0.35), 16)
			else:
				_spawn_floating_world_text(wp, "★ 请先点击上方紫托盘中已解锁的僵尸卡", Color(0.92, 0.65, 1.0), 16)
	return false


func _try_shovel_cell(cell: PlantCell) -> bool:
	var target_plant: Plant000Base = cell.return_plant_be_shovel_look()
	if is_instance_valid(target_plant):
		_set_shovel_highlight(null)
		SoundManager.play_other_SFX("plant2")
		target_plant.be_shovel_kill()
		is_shovel_selected = false
		_clear_cursor_preview()
		pvp_state_changed.emit()
		return true
	else:
		SoundManager.play_other_SFX("buzzer")
		return false


func try_place_plant_at(row: int, col: int) -> bool:
	if is_pvp_over or is_pvp_paused or selected_plant_id == -1:
		return false
	if row < 0 or row >= get_row_count() or col < 0 or col > get_plant_max_col():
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
		_spawn_floating_world_text(cell.global_position + Vector2(20, 20), "★ 该格已有植物！", Color(1.0, 0.55, 0.50), 16)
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
	if is_pve_mode or is_pvp_over or is_pvp_paused or selected_zombie_id == -1:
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

	# 僵尸固定在该行草坪最后一格（第9列 cell8）中央生成
	var cell8: PlantCell = plant_cell_manager.all_plant_cells[row][8]
	var spawn_x := cell8.global_position.x + cell8.size.x * 0.5 + randf_range(-4.0, 4.0)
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

	# PVP 模式下延长远程射手与投手的射线检测距离，确保第 1 列植物也能锁定 x=832 的僵尸方水晶；
	# PVE 模式严格保留经典原版射程，僵尸踏入草坪后植物才开火
	if not is_pve_mode and pid in [1, 6, 35, 40]:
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
	var ar_slot := int(u.get("armor_slot", 0))
	if ar_slot == 1 or zid in [3, 5, 8, 17]:
		hpc.max_hp_armor1 = ar
		hpc.curr_hp_armor1 = ar
	elif ar_slot == 2 or zid in [6, 7, 22]:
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
			if not is_pve_mode:
				jb.signal_trigger_bomb.connect(func():
					if is_instance_valid(z) and not is_pvp_over and z.global_position.x <= 155.0:
						_on_plant_crystal_hit(int(u.get("crystal_dmg", 260)), Vector2(28, z.global_position.y - 30), true)
				)

	if z is Zombie024Gargantuar:
		# 巨人半血线随自定义最大血量同步，且监控投掷出的小鬼血量
		var g := z as Zombie024Gargantuar
		if not is_pve_mode:
			var imp_hp := maxi(20, int(u.get("imp_hp", 270)))
			var row_node := zombie_manager.all_zombie_rows[z.lane]
			row_node.child_entered_tree.connect(func(ch: Node):
				if ch is Zombie025Imp:
					if ch.is_node_ready():
						ch.hp_component.max_hp = imp_hp
						ch.hp_component.curr_hp = imp_hp
					else:
						ch.ready.connect(func():
							if is_instance_valid(ch) and is_instance_valid(ch.hp_component):
								ch.hp_component.max_hp = imp_hp
								ch.hp_component.curr_hp = imp_hp
						, CONNECT_ONE_SHOT)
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
	if is_pve_mode:
		if not bool(current_level.get("is_boss", false)) and is_instance_valid(zombie_manager) and is_instance_valid(zombie_manager.zombie_wave_manager):
			var wcm := zombie_manager.zombie_wave_manager.zombie_wave_create_manager
			if is_instance_valid(wcm):
				wcm.zombie_multy = maxi(1, int(g_cfg.get("pve_zombie_multy", 1)) * int(current_level.get("zombie_multy", 1)))
				var new_types := _build_pve_zombie_refresh_types()
				zombie_manager.zombie_refresh_types = new_types
				wcm.update_zombie_refresh_types()
	else:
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
	for pid in active_plant_deck:
		if plant_cards_state.has(pid) and bool(PvpSession.cfg["plants"].get(str(pid), {}).get("start_unlocked", false)):
			plant_cards_state[pid]["unlocked"] = true
	for zid in PvpSession.ZOMBIE_ORDER:
		if zombie_cards_state.has(zid) and bool(PvpSession.cfg["zombies"].get(str(zid), {}).get("start_unlocked", false)):
			zombie_cards_state[zid]["unlocked"] = true
	if unlock_target["plant"] == -1 or plant_cards_state.get(unlock_target["plant"], {}).get("unlocked", false):
		unlock_target["plant"] = _first_locked_card("plant")
	if unlock_target["zombie"] == -1 or zombie_cards_state.get(unlock_target["zombie"], {}).get("unlocked", false):
		unlock_target["zombie"] = _first_locked_card("zombie")

	_apply_effective_game_speed()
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
	if is_pve_mode and winner == "plant" and not current_level.is_empty():
		PvpSession.mark_level_cleared(str(current_level["id"]))
	is_quiz_answering_active = false
	is_quiz_auto_paused = false
	_apply_effective_game_speed()
	_clear_cursor_preview()
	main_game_progress = E_MainGameProgress.GAME_OVER
	if winner == "plant":
		SoundManager.play_other_SFX("winmusic")
	else:
		SoundManager.play_other_SFX("losemusic")
	EventBus.push_event("main_game_camera_shake", [Vector2(8, 10), 0.4, 24.0])
	pvp_match_ended.emit(winner)


func get_quiz_time_scale_setting() -> float:
	return clampf(float(PvpSession.cfg["global"].get("quiz_time_scale", 0.5)), 0.0, 2.0)


func get_effective_game_speed() -> float:
	if is_pvp_paused or is_quiz_auto_paused:
		return 0.0
	if is_quiz_answering_active and not is_pvp_over:
		return current_speed_scale * get_quiz_time_scale_setting()
	return current_speed_scale


func set_quiz_answering_active(active: bool) -> void:
	var next_active := active and not is_pvp_paused and not is_pvp_over
	if is_quiz_answering_active == next_active:
		return
	is_quiz_answering_active = next_active
	_apply_effective_game_speed()
	pvp_state_changed.emit()


func _apply_effective_game_speed() -> void:
	var q_scale := get_quiz_time_scale_setting()
	var want_quiz := is_quiz_answering_active and not is_pvp_paused and not is_pvp_over
	if want_quiz and q_scale <= 0.001:
		is_quiz_auto_paused = true
		get_tree().paused = true
		Global.time_scale = current_speed_scale
		Engine.time_scale = current_speed_scale
	else:
		is_quiz_auto_paused = false
		get_tree().paused = is_pvp_paused
		var eff := current_speed_scale * (q_scale if want_quiz else 1.0)
		Global.time_scale = eff
		Engine.time_scale = eff


func set_pvp_paused(paused: bool) -> bool:
	if is_pvp_over:
		return is_pvp_paused
	is_pvp_paused = paused
	if is_pvp_paused:
		is_quiz_answering_active = false
	_apply_effective_game_speed()
	return is_pvp_paused


func toggle_pvp_pause() -> bool:
	return set_pvp_paused(not is_pvp_paused)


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
	_apply_effective_game_speed()
	return current_speed_scale


func restart_pvp_match() -> void:
	is_pvp_paused = false
	is_quiz_answering_active = false
	is_quiz_auto_paused = false
	if is_instance_valid(zombie_manager) and is_instance_valid(zombie_manager.zombie_wave_manager):
		zombie_manager.zombie_wave_manager.stop_wave_refresh()
	TreePauseManager.end_tree_pause_clear_all_pause_factors()
	get_tree().paused = false
	current_speed_scale = 1.0
	Global.time_scale = 1.0
	Engine.time_scale = 1.0
	EventBus.clear_subscriptions()
	PvpSession.reset_quiz_for_new_match()
	get_tree().reload_current_scene()


func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_last_canvas_mouse_pos = (event as InputEventMouse).position
		_has_mouse_event = true
	if is_pvp_over or is_pvp_paused:
		return
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			if selected_plant_id != -1 or selected_zombie_id != -1 or is_shovel_selected:
				SoundManager.play_other_SFX("tap2")
				clear_hand_selection()
				get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if is_pvp_over or is_pvp_paused:
		return
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and is_mouse_in_arena():
			_update_arena_hover_from_mouse()
			if _handle_arena_left_click_at_world(_get_world_mouse_pos()):
				get_viewport().set_input_as_handled()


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
	lbl.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(lbl)
	var tw := lbl.create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 38.0, 0.95)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.95).set_delay(0.25)
	tw.chain().tween_callback(lbl.queue_free)
