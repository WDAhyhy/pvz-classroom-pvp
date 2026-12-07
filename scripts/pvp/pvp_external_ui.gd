extends CanvasLayer
class_name PvpExternalUI
## 课堂双人答题 PVP 双面板独立交互系统：
## 【面板一：学生对战面板 (student_panel)】—— 纯净无干扰大屏草坪 + 左右异题答题区 + 丝滑卡牌放置
## 【面板二：老师调试面板 (teacher_panel)】—— 一站式题库增删改查/批量导入 + 模式预设 + 植物/僵尸/水晶全数值调整

const FONT_PVZ := preload("res://assets/fonts/方正少儿_GBK.ttf")
const FONT_SIMSUN := preload("res://assets/fonts/SIMSUN.TTC")

const TEX_SUN := preload("res://assets/pvp/cards/sun.png")
const TEX_BRAIN := preload("res://assets/image/main_game_item/brain.png")
const TEX_SHOVEL_BANK := preload("res://assets/image/ui/ui_card/ShovelBank.png")
const TEX_SHOVEL_HI := preload("res://assets/image/ui/ui_card/Shovel_hi_res.png")
const TEX_PLANT_CRYSTAL := preload("res://assets/pvp/plant_crystal.png")
const TEX_ZOMBIE_CRYSTAL := preload("res://assets/pvp/zombie_crystal.png")
const TEX_TROPHY := preload("res://assets/image/ui/ui_trophy/trophy_hi_res.png")
const TEX_AWARD_RAYS := preload("res://assets/image/ui/ui_trophy/AwardRays.png")
const TEX_FLAG_PARTS := preload("res://assets/image/ui/ui_progress_bar/FlagMeterParts.png")

const TEX_PLANT_BANK := preload("res://assets/pvp/ui_icons/PlantSeedBank_7.png")
const TEX_ZOMBIE_BANK := preload("res://assets/pvp/ui_icons/ZombieSeedBank_7.png")
const TEX_PKT_PLANT_NORM := preload("res://assets/image/ui/ui_card/SeedPacket_Larger.png")
const TEX_PKT_PLANT_GRAY := preload("res://assets/pvp/ui_icons/plant_card_gray.png")
const TEX_PKT_ZOMBIE_NORM := preload("res://assets/pvp/ui_icons/zombie_card_purple_brain.png")
const TEX_PKT_ZOMBIE_GRAY := preload("res://assets/pvp/ui_icons/zombie_card_gray_brain.png")

const ICO_LOCK := preload("res://assets/pvp/ui_icons/icon_lock.png")
const ICO_TARGET := preload("res://assets/pvp/ui_icons/icon_target.png")
const ICO_CHECK := preload("res://assets/pvp/ui_icons/icon_check.png")
const ICO_CROSS := preload("res://assets/pvp/ui_icons/icon_cross.png")
const ICO_EYE_OPEN := preload("res://assets/pvp/ui_icons/icon_eye_open.png")
const ICO_EYE_CLOSED := preload("res://assets/pvp/ui_icons/icon_eye_closed.png")
const ICO_FOLDER := preload("res://assets/pvp/ui_icons/icon_folder.png")
const ICO_PLUS := preload("res://assets/pvp/ui_icons/icon_plus.png")
const ICO_PAUSE := preload("res://assets/pvp/ui_icons/icon_pause.png")
const ICO_PLAY := preload("res://assets/pvp/ui_icons/icon_play.png")
const ICO_REFRESH := preload("res://assets/pvp/ui_icons/icon_refresh.png")
const ICO_SOUND_ON := preload("res://assets/pvp/ui_icons/icon_sound_on.png")
const ICO_SOUND_OFF := preload("res://assets/pvp/ui_icons/icon_sound_off.png")
const ICO_MUSIC_ON := preload("res://assets/pvp/ui_icons/icon_music_on.png")
const ICO_MUSIC_OFF := preload("res://assets/pvp/ui_icons/icon_music_off.png")
const ICO_FULLSCREEN := preload("res://assets/pvp/ui_icons/icon_fullscreen.png")
const ICO_HELP := preload("res://assets/pvp/ui_icons/icon_help.png")
const ICO_SLIDERS := preload("res://assets/pvp/ui_icons/icon_sliders.png")
const ICO_SPEED := preload("res://assets/pvp/ui_icons/icon_speed.png")

const PLANT_ROLES := {
	1: "直线射手",
	23: "火焰增伤",
	6: "寒冰减速",
	35: "黄油定身",
	18: "近身秒杀",
	4: "前排肉盾",
	40: "范围重炮",
}

const ZOMBIE_ROLES := {
	1: "低费挡枪",
	3: "中甲抗线",
	5: "重甲封路",
	4: "翻越坚果",
	16: "自爆破阵",
	6: "碎报狂暴",
	24: "巨锤投鬼",
}

var game: MainGamePvp
var ui_root: Control
var ui_theme: Theme
var ui_font: FontVariation

# ==============================================================================
# 面板一：学生对战面板 (student_panel) 控件引用
# ==============================================================================
var student_panel: Control
var lbl_battle_header_hint: Label
var btn_speed: Button
var btn_quiz_speed: Button
var btn_pause: Button
var btn_sfx: Button
var btn_bgm: Button
var btn_fullscreen: Button
var btn_open_teacher: Button
var btn_open_levels: Button

var side_ui := {
	"plant": {},
	"zombie": {},
}
var side_quiz_panels := {}
var quiz_slow_banner: PanelContainer
var lbl_quiz_slow_banner: Label
var zombie_row_buttons: Array[Button] = []
var btn_cancel_hand: Button
var lbl_footer_guide: Label

var lbl_sun_val: Label
var lbl_brain_val: Label
var shovel_holder: Panel
var shovel_icon_rect: TextureRect
var plant_card_widgets := {}  # pid -> Dictionary
var zombie_card_widgets := {} # zid -> Dictionary

var bar_plant_lag: ProgressBar
var bar_plant_crystal: ProgressBar
var lbl_plant_crystal: Label
var bar_zombie_lag: ProgressBar
var bar_zombie_crystal: ProgressBar
var lbl_zombie_crystal: Label
var _last_p_hp: int = -1
var _last_z_hp: int = -1
var pause_banner: PanelContainer

# PVE 经典关卡波次进度条控件
var pve_wave_bar: ProgressBar
var pve_wave_bar_track: Control
var pve_wave_head: TextureRect
var lbl_pve_wave_title: Label
var lbl_pve_wave_sub: Label
var lbl_pve_mower_pill: Label

# ==============================================================================
# 面板二：老师调试与题库面板 (teacher_panel) 控件引用
# ==============================================================================
var teacher_panel: Panel
var _paused_by_teacher: bool = false
var current_teacher_tab: String = "questions"
var teacher_tab_buttons := {}
var teacher_pages := {}
var lbl_teacher_status: Label

# 老师题库子页控件
var t_new_q_input: LineEdit
var t_new_a_input: LineEdit
var t_btn_secret_new: Button
var t_target_opt: OptionButton
var t_active_edit: LineEdit = null
var t_show_list_answers: bool = false
var t_btn_toggle_all_ans: Button
var lbl_q_list_count: Label
var question_rows_vbox: VBoxContainer
var bank_text_edit: TextEdit
var btn_mode_mixed: Button
var btn_mode_all4: Button

# 老师数值调整子页控件
var plants_tuning_grid: GridContainer
var zombies_tuning_grid: GridContainer
var global_tuning_grid: GridContainer
var _is_rebuilding_tuning: bool = false

# 弹窗与本地文件对话框
var guide_modal: ColorRect
var gameover_modal: ColorRect
var award_rays_rect: TextureRect
var lbl_winner_title: Label
var lbl_winner_summary: Label
var btn_gameover_next: Button
var btn_gameover_levels: Button
var file_dialog_bank: FileDialog
var file_dialog_export_bank: FileDialog
var file_dialog_export_stats: FileDialog
var file_dialog_import_stats: FileDialog

# PVE 全 50 关冒险选关 + 48 植物自由选卡弹窗
var level_select_modal: ColorRect
var _paused_by_level_select: bool = false
var _ls_selected_chapter: int = 1
var _ls_selected_level_id: String = "1-1"
var _ls_in_deck_picker: bool = false
var _ls_draft_deck: Array[int] = []
var _ls_chapter_btns := {}
var _ls_level_grid: GridContainer
var _ls_chapter_desc: Label
var _ls_deck_preview_hbox: HBoxContainer
var _ls_selected_lv_lbl: Label
var _ls_btn_start_level: Button
var _ls_btn_toggle_picker: Button
var _ls_levels_view: VBoxContainer
var _ls_picker_view: VBoxContainer
var _ls_picker_grid: GridContainer
var _ls_picker_count_lbl: Label
var _ls_title_lbl: Label
var _teacher_show_all_plants: bool = false
var _teacher_show_all_zombies: bool = false
var _btn_toggle_all_plants: Button
var _btn_toggle_all_zombies: Button


func _is_pve() -> bool:
	return is_instance_valid(game) and game.is_pve_mode


func setup_with_game(p_game: MainGamePvp) -> void:
	game = p_game
	_build_theme()
	_build_all_ui()
	game.pvp_state_changed.connect(_refresh_all_state)
	game.pvp_match_ended.connect(_on_match_ended)
	PvpSession.bank_changed.connect(_on_bank_changed)
	_refresh_side_question("plant")
	if not _is_pve():
		_refresh_side_question("zombie")
	_refresh_teacher_question_list()
	_populate_bank_editor()
	_refresh_choice_mode_buttons()
	_rebuild_all_tuning_grids()
	_switch_teacher_tab("questions")
	_refresh_all_state()


func _process(delta: float) -> void:
	if not is_instance_valid(game):
		return
	game.set_quiz_answering_active(_compute_is_answering_quiz())
	_update_card_cooldowns_live()
	if _is_pve():
		_update_pve_wave_progress_live()
	if is_instance_valid(award_rays_rect) and gameover_modal.visible:
		award_rays_rect.rotation += delta * 0.55


func _compute_is_answering_quiz() -> bool:
	if not is_instance_valid(game) or game.is_pvp_over or game.is_pvp_paused or is_blocking_arena_input():
		return false
	for side in side_ui.keys():
		var u: Dictionary = side_ui[side]
		if u.has("input") and is_instance_valid(u["input"]):
			if (u["input"] as LineEdit).has_focus():
				return true
	var mpos := get_ui_mouse_pos()
	for panel in side_quiz_panels.values():
		if is_instance_valid(panel) and panel.visible:
			var r := Rect2(panel.position, panel.size)
			if r.has_point(mpos):
				return true
	return false


func get_ui_mouse_pos() -> Vector2:
	if is_instance_valid(ui_root):
		return ui_root.get_local_mouse_position()
	return get_viewport().get_mouse_position()


func is_blocking_arena_input() -> bool:
	if is_instance_valid(teacher_panel) and teacher_panel.visible:
		return true
	if is_instance_valid(level_select_modal) and level_select_modal.visible:
		return true
	if is_instance_valid(guide_modal) and guide_modal.visible:
		return true
	if is_instance_valid(gameover_modal) and gameover_modal.visible:
		return true
	if is_instance_valid(file_dialog_bank) and file_dialog_bank.visible:
		return true
	if is_instance_valid(file_dialog_export_bank) and file_dialog_export_bank.visible:
		return true
	if is_instance_valid(file_dialog_export_stats) and file_dialog_export_stats.visible:
		return true
	if is_instance_valid(file_dialog_import_stats) and file_dialog_import_stats.visible:
		return true
	return false


func notify_locked_attempt(side: String, card_id: int) -> void:
	if not side_ui.has(side):
		return
	var ui: Dictionary = side_ui[side]
	var u: Dictionary = PvpSession.cfg["plants" if side == "plant" else "zombies"].get(str(card_id), {})
	var cname := str(u.get("name", "卡牌"))
	(ui["fb_icon"] as TextureRect).texture = ICO_TARGET
	(ui["feedback"] as Label).text = "已选【%s】为目标，请先答对上方题目解锁！" % cname
	(ui["feedback"] as Label).add_theme_color_override("font_color", Color(1.0, 0.90, 0.34))
	_shake_control(ui["onboard_box"])


func open_teacher_panel(default_tab: String = "") -> void:
	if not is_instance_valid(teacher_panel) or teacher_panel.visible:
		return
	_release_text_focus()
	game.clear_hand_selection()
	if not game.is_pvp_over and not game.is_pvp_paused:
		_paused_by_teacher = true
		game.set_pvp_paused(true)
	else:
		_paused_by_teacher = false
	if not default_tab.is_empty():
		_switch_teacher_tab(default_tab)
	_refresh_teacher_question_list()
	_populate_bank_editor()
	_refresh_choice_mode_buttons()
	_rebuild_all_tuning_grids()
	student_panel.visible = false
	teacher_panel.visible = true
	SoundManager.play_other_SFX("tap")


func close_teacher_panel() -> void:
	if not is_instance_valid(teacher_panel) or not teacher_panel.visible:
		return
	_release_text_focus()
	teacher_panel.visible = false
	student_panel.visible = true
	if _paused_by_teacher and not game.is_pvp_over:
		game.set_pvp_paused(false)
	_paused_by_teacher = false
	pause_banner.visible = game.is_pvp_paused
	btn_pause.text = "继续" if game.is_pvp_paused else "暂停"
	btn_pause.icon = ICO_PLAY if game.is_pvp_paused else ICO_PAUSE
	_refresh_all_state()
	SoundManager.play_other_SFX("tap")


# ==============================================================================
# 主题与公共 UI 构建工具
# ==============================================================================
func _build_theme() -> void:
	ui_font = FontVariation.new()
	ui_font.base_font = FONT_PVZ
	var sys_fb := SystemFont.new()
	sys_fb.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "SimHei", "PingFang SC", "Noto Sans CJK SC", "Segoe UI Symbol"])
	ui_font.fallbacks = [FONT_SIMSUN, sys_fb]

	ui_theme = Theme.new()
	ui_theme.default_font = ui_font
	ui_theme.default_font_size = 15

	var btn_norm := _make_box(Color(0.18, 0.23, 0.31, 0.98), Color(0.36, 0.47, 0.62, 1.0), 1, 6, 8, 4)
	var btn_hover := _make_box(Color(0.25, 0.32, 0.44, 1.0), Color(0.58, 0.78, 1.0, 1.0), 1, 6, 8, 4)
	var btn_press := _make_box(Color(0.13, 0.17, 0.24, 1.0), Color(0.85, 0.92, 1.0, 1.0), 2, 6, 8, 4)
	ui_theme.set_stylebox("normal", "Button", btn_norm)
	ui_theme.set_stylebox("hover", "Button", btn_hover)
	ui_theme.set_stylebox("pressed", "Button", btn_press)
	ui_theme.set_color("font_color", "Button", Color(0.95, 0.97, 1.0))
	ui_theme.set_color("font_hover_color", "Button", Color.WHITE)

	var le_norm := _make_box(Color(0.07, 0.10, 0.15, 1.0), Color(0.38, 0.52, 0.72, 1.0), 2, 6, 8, 4)
	var le_focus := _make_box(Color(0.10, 0.15, 0.23, 1.0), Color(1.0, 0.84, 0.26, 1.0), 2, 6, 8, 4)
	ui_theme.set_stylebox("normal", "LineEdit", le_norm)
	ui_theme.set_stylebox("focus", "LineEdit", le_focus)
	ui_theme.set_color("font_color", "LineEdit", Color(1.0, 0.98, 0.90))
	ui_theme.set_color("font_placeholder_color", "LineEdit", Color(0.56, 0.64, 0.75))


func _make_box(bg: Color, border: Color, bw: int = 1, radius: int = 6, pad_h: int = 6, pad_v: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb


func _apply_btn_color(btn: Button, bg: Color, border: Color, font_col: Color = Color.WHITE) -> void:
	btn.add_theme_stylebox_override("normal", _make_box(bg, border, 2, 6, 8, 4))
	btn.add_theme_stylebox_override("hover", _make_box(bg.lightened(0.13), border.lightened(0.20), 2, 6, 8, 4))
	btn.add_theme_stylebox_override("pressed", _make_box(bg.darkened(0.15), Color.WHITE, 2, 6, 8, 4))
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)


func _make_icon_rect(tex: Texture2D, sz: Vector2) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.custom_minimum_size = sz
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _build_all_ui() -> void:
	ui_root = Control.new()
	ui_root.name = "PvpUIRoot"
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.theme = ui_theme
	add_child(ui_root)

	# 1. 学生对战面板 (默认显示，清爽大屏)
	student_panel = Control.new()
	student_panel.name = "StudentBattlePanel"
	student_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	student_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(student_panel)

	_build_student_top_bar()
	_build_side_quiz_panel("plant", Rect2(0, 54, 306, 966))
	if not _is_pve():
		_build_side_quiz_panel("zombie", Rect2(1454, 54, 306, 966))
	_build_center_arena_hud()
	_build_student_tactical_footer()
	_build_quiz_slow_banner()

	# 2. 老师调试与题库面板 (全屏独立视图，按需切换)
	_build_teacher_panel()

	# 3. 规则指南、胜负结算弹窗与文件对话框
	_build_modals_and_dialogs()


# ==============================================================================
# 【面板一：学生对战面板】 1. 极简清爽顶栏 (0..1760, 0..54)
# ==============================================================================
func _build_student_top_bar() -> void:
	var bar := Panel.new()
	bar.position = Vector2(0, 0)
	bar.size = Vector2(1760, 54)
	var bar_sb := _make_box(Color(0.08, 0.12, 0.18, 1.0), Color(0.82, 0.66, 0.28, 0.85), 0, 0, 10, 4)
	bar_sb.border_width_bottom = 2
	bar.add_theme_stylebox_override("panel", bar_sb)
	student_panel.add_child(bar)

	var hbox := HBoxContainer.new()
	hbox.position = Vector2(14, 6)
	hbox.size = Vector2(1732, 42)
	hbox.add_theme_constant_override("separation", 10)
	bar.add_child(hbox)

	var brand_h := HBoxContainer.new()
	brand_h.add_theme_constant_override("separation", 8)
	brand_h.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(brand_h)
	brand_h.add_child(_make_icon_rect(TEX_SUN, Vector2(28, 28)))

	var lbl_title := Label.new()
	lbl_title.text = "植物大战僵尸·PVE" if _is_pve() else "植物大战僵尸·PVP"
	lbl_title.add_theme_font_size_override("font_size", 17)
	lbl_title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	brand_h.add_child(lbl_title)

	var mode_tag := PanelContainer.new()
	mode_tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mode_tag.add_theme_stylebox_override("panel", _make_box(Color(0.12, 0.28, 0.18, 0.95), Color(0.36, 0.86, 0.52), 1, 10, 8, 3))
	hbox.add_child(mode_tag)
	var lbl_mtag := Label.new()
	if _is_pve() and not game.current_level.is_empty():
		lbl_mtag.text = "第 %s 关 · %s" % [game.current_level["id"], game.current_level["title"]]
	else:
		lbl_mtag.text = "经典PVE闯关" if _is_pve() else "双人同屏对战"
	lbl_mtag.add_theme_font_size_override("font_size", 12)
	lbl_mtag.add_theme_color_override("font_color", Color(0.72, 1.0, 0.80))
	mode_tag.add_child(lbl_mtag)

	var btn_home := Button.new()
	btn_home.text = "主菜单"
	btn_home.tooltip_text = "返回二合一主菜单，自由选择 PVE 全 50 关冒险或 PVP 双人对战"
	btn_home.custom_minimum_size = Vector2(68, 36)
	btn_home.focus_mode = Control.FOCUS_NONE
	btn_home.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_home.add_theme_font_size_override("font_size", 13)
	_apply_btn_color(btn_home, Color(0.20, 0.28, 0.42), Color(0.50, 0.72, 0.96))
	btn_home.pressed.connect(func(): game.go_to_main_menu())
	hbox.add_child(btn_home)

	var btn_switch_mode := Button.new()
	btn_switch_mode.text = "切PVP" if _is_pve() else "切PVE"
	btn_switch_mode.tooltip_text = "一键切换至【双人同屏 PVP 对战】模式" if _is_pve() else "一键切换至【经典 PVE 全 50 关冒险】模式"
	btn_switch_mode.custom_minimum_size = Vector2(70, 36)
	btn_switch_mode.focus_mode = Control.FOCUS_NONE
	btn_switch_mode.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_switch_mode.add_theme_font_size_override("font_size", 13)
	if _is_pve():
		_apply_btn_color(btn_switch_mode, Color(0.42, 0.20, 0.62), Color(0.84, 0.56, 1.0))
	else:
		_apply_btn_color(btn_switch_mode, Color(0.14, 0.48, 0.30), Color(0.45, 0.96, 0.62))
	btn_switch_mode.pressed.connect(func(): game.switch_mode(not _is_pve()))
	hbox.add_child(btn_switch_mode)

	if _is_pve():
		btn_open_levels = Button.new()
		btn_open_levels.text = "冒险选关(%d/50)" % PvpSession.get_cleared_count()
		btn_open_levels.icon = ICO_FOLDER
		btn_open_levels.tooltip_text = "打开全 5 大关 50 关冒险地图，支持任意跳关与 48 种经典植物自由选卡"
		btn_open_levels.custom_minimum_size = Vector2(138, 36)
		btn_open_levels.focus_mode = Control.FOCUS_NONE
		btn_open_levels.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn_open_levels.add_theme_font_size_override("font_size", 13)
		_apply_btn_color(btn_open_levels, Color(0.14, 0.48, 0.30), Color(0.45, 0.96, 0.62), Color(0.95, 1.0, 0.95))
		btn_open_levels.pressed.connect(func(): open_level_select_modal())
		hbox.add_child(btn_open_levels)

	lbl_battle_header_hint = Label.new()
	lbl_battle_header_hint.text = "◆ 左侧答题解锁植物卡 → 在草坪任意格子布阵，击退全部波次僵尸保卫家园！" if _is_pve() else "◆ 两侧独立答题解锁卡牌 → 摧毁对方基地水晶获胜！"
	lbl_battle_header_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_battle_header_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_battle_header_hint.clip_text = true
	lbl_battle_header_hint.add_theme_font_size_override("font_size", 14)
	lbl_battle_header_hint.add_theme_color_override("font_color", Color(0.84, 0.93, 1.0))
	hbox.add_child(lbl_battle_header_hint)

	var ctrl_wrap := HBoxContainer.new()
	ctrl_wrap.add_theme_constant_override("separation", 6)
	ctrl_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(ctrl_wrap)

	btn_speed = Button.new()
	btn_speed.text = "1.0x"
	btn_speed.icon = ICO_SPEED
	btn_speed.tooltip_text = "切换常态战斗倍速 (1.0x / 1.25x / 1.5x)"
	btn_speed.custom_minimum_size = Vector2(68, 36)
	btn_speed.focus_mode = Control.FOCUS_NONE
	btn_speed.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_speed.pressed.connect(func():
		var spd := game.cycle_game_speed()
		btn_speed.text = PvpSession.format_speed_x(spd) if spd != 1.0 else "1.0x"
		if spd > 1.05:
			_apply_btn_color(btn_speed, Color(0.50, 0.34, 0.10), Color(1.0, 0.78, 0.25))
		else:
			_apply_btn_color(btn_speed, Color(0.18, 0.23, 0.31), Color(0.36, 0.47, 0.62))
		_refresh_quiz_slow_banner()
	)
	ctrl_wrap.add_child(btn_speed)

	btn_quiz_speed = Button.new()
	btn_quiz_speed.text = "答题:0.5x"
	btn_quiz_speed.icon = ICO_SPEED
	btn_quiz_speed.tooltip_text = "调节学生答题时游戏进行速度（点击循环切换：原速1x / 0.75x / 0.5x / 0.25x / 暂停0x；可在老师面板精细调 0.0~2.0）"
	btn_quiz_speed.custom_minimum_size = Vector2(108, 36)
	btn_quiz_speed.focus_mode = Control.FOCUS_NONE
	btn_quiz_speed.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_quiz_speed.add_theme_font_size_override("font_size", 13)
	btn_quiz_speed.pressed.connect(func():
		PvpSession.cycle_quiz_time_scale()
		SoundManager.play_other_SFX("tap")
		_refresh_quiz_speed_button()
		_refresh_quiz_slow_banner()
	)
	ctrl_wrap.add_child(btn_quiz_speed)

	btn_pause = Button.new()
	btn_pause.text = "暂停"
	btn_pause.icon = ICO_PAUSE
	btn_pause.custom_minimum_size = Vector2(74, 36)
	btn_pause.focus_mode = Control.FOCUS_NONE
	btn_pause.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_pause.pressed.connect(func():
		var paused := game.toggle_pvp_pause()
		btn_pause.text = "继续" if paused else "暂停"
		btn_pause.icon = ICO_PLAY if paused else ICO_PAUSE
		pause_banner.visible = paused
	)
	ctrl_wrap.add_child(btn_pause)

	var btn_restart := Button.new()
	btn_restart.text = "重开"
	btn_restart.icon = ICO_REFRESH
	btn_restart.custom_minimum_size = Vector2(74, 36)
	btn_restart.focus_mode = Control.FOCUS_NONE
	btn_restart.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_restart, Color(0.46, 0.26, 0.14), Color(0.88, 0.56, 0.26))
	btn_restart.pressed.connect(func(): game.restart_pvp_match())
	ctrl_wrap.add_child(btn_restart)

	btn_sfx = Button.new()
	btn_sfx.text = "音效"
	btn_sfx.icon = ICO_SOUND_ON
	btn_sfx.custom_minimum_size = Vector2(74, 36)
	btn_sfx.focus_mode = Control.FOCUS_NONE
	btn_sfx.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_sfx.pressed.connect(func():
		var on := game.toggle_pvp_sfx()
		btn_sfx.text = "音效" if on else "静音"
		btn_sfx.icon = ICO_SOUND_ON if on else ICO_SOUND_OFF
	)
	ctrl_wrap.add_child(btn_sfx)

	btn_bgm = Button.new()
	btn_bgm.text = "配乐"
	btn_bgm.icon = ICO_MUSIC_OFF
	btn_bgm.custom_minimum_size = Vector2(74, 36)
	btn_bgm.focus_mode = Control.FOCUS_NONE
	btn_bgm.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_bgm.pressed.connect(func():
		var on := game.toggle_pvp_bgm()
		btn_bgm.icon = ICO_MUSIC_ON if on else ICO_MUSIC_OFF
		if on:
			_apply_btn_color(btn_bgm, Color(0.24, 0.44, 0.28), Color(0.48, 0.88, 0.58))
		else:
			_apply_btn_color(btn_bgm, Color(0.18, 0.23, 0.31), Color(0.36, 0.47, 0.62))
	)
	ctrl_wrap.add_child(btn_bgm)

	btn_fullscreen = Button.new()
	btn_fullscreen.text = "全屏"
	btn_fullscreen.icon = ICO_FULLSCREEN
	btn_fullscreen.custom_minimum_size = Vector2(74, 36)
	btn_fullscreen.focus_mode = Control.FOCUS_NONE
	btn_fullscreen.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_fullscreen.pressed.connect(func():
		var mode := DisplayServer.window_get_mode()
		if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			btn_fullscreen.text = "全屏"
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			btn_fullscreen.text = "窗口"
	)
	ctrl_wrap.add_child(btn_fullscreen)

	var btn_help := Button.new()
	btn_help.text = "规则"
	btn_help.icon = ICO_HELP
	btn_help.custom_minimum_size = Vector2(74, 36)
	btn_help.focus_mode = Control.FOCUS_NONE
	btn_help.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_help.pressed.connect(func(): guide_modal.visible = true)
	ctrl_wrap.add_child(btn_help)

	btn_open_teacher = Button.new()
	btn_open_teacher.text = "老师调试与题库"
	btn_open_teacher.icon = ICO_SLIDERS
	btn_open_teacher.tooltip_text = "切换至教师管理面板：添加/修改题目、切换模式、调整植物与僵尸数值（自动暂停当前对局）"
	btn_open_teacher.custom_minimum_size = Vector2(150, 36)
	btn_open_teacher.focus_mode = Control.FOCUS_NONE
	btn_open_teacher.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_open_teacher, Color(0.52, 0.34, 0.08), Color(1.0, 0.84, 0.28), Color(1.0, 0.96, 0.78))
	btn_open_teacher.pressed.connect(func(): open_teacher_panel())
	ctrl_wrap.add_child(btn_open_teacher)


# ==============================================================================
# 【面板一：学生对战面板】 2. 左右双阵营纯净答题区 (306 x 966)
# ==============================================================================
func _build_side_quiz_panel(side: String, rect: Rect2) -> void:
	var is_plant := (side == "plant")
	var accent := Color(0.28, 0.88, 0.48) if is_plant else Color(0.78, 0.46, 1.0)
	var panel_bg := Color(0.07, 0.14, 0.10, 1.0) if is_plant else Color(0.13, 0.09, 0.19, 1.0)

	var panel := Panel.new()
	panel.position = rect.position
	panel.size = rect.size
	panel.add_theme_stylebox_override("panel", _make_box(panel_bg, accent.darkened(0.28), 2, 0, 10, 10))
	student_panel.add_child(panel)
	side_quiz_panels[side] = panel

	var vbox := VBoxContainer.new()
	vbox.position = Vector2(12, 12)
	vbox.size = Vector2(rect.size.x - 24, rect.size.y - 24)
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	# 1) 阵营标题 + 战绩胶囊
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	vbox.add_child(head)
	head.add_child(_make_icon_rect(TEX_SUN if is_plant else TEX_BRAIN, Vector2(26, 26)))

	var lbl_title := Label.new()
	lbl_title.text = "植物方答题区" if is_plant else "僵尸方答题区"
	lbl_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_title.add_theme_font_size_override("font_size", 19)
	lbl_title.add_theme_color_override("font_color", accent.lightened(0.28))
	head.add_child(lbl_title)

	var score_pill := PanelContainer.new()
	score_pill.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.06, 0.09, 0.92), accent.darkened(0.32), 1, 10, 8, 3))
	head.add_child(score_pill)
	var lbl_score := Label.new()
	lbl_score.text = "对 0  错 0"
	lbl_score.add_theme_font_size_override("font_size", 12)
	lbl_score.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0))
	score_pill.add_child(lbl_score)

	# 2) 解锁引导进度条
	var onboard_box := PanelContainer.new()
	onboard_box.custom_minimum_size = Vector2(0, 32)
	onboard_box.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.15, 0.05, 0.95), Color(0.92, 0.76, 0.25), 1, 6, 8, 4))
	vbox.add_child(onboard_box)
	var lbl_onboard := Label.new()
	lbl_onboard.text = "★ 第1步：答对下方题目，解锁首张卡牌！"
	lbl_onboard.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_onboard.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_onboard.add_theme_font_size_override("font_size", 13)
	lbl_onboard.add_theme_color_override("font_color", Color(1.0, 0.92, 0.38))
	onboard_box.add_child(lbl_onboard)

	# 3) 待解锁目标展示卡
	var target_box := PanelContainer.new()
	target_box.custom_minimum_size = Vector2(0, 88)
	target_box.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.12, 0.94), accent.darkened(0.30), 1, 8, 8, 6))
	vbox.add_child(target_box)

	var target_hbox := HBoxContainer.new()
	target_hbox.add_theme_constant_override("separation", 10)
	target_box.add_child(target_hbox)

	var target_card_slot := Control.new()
	target_card_slot.custom_minimum_size = Vector2(50, 70)
	target_card_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	target_hbox.add_child(target_card_slot)

	var target_info := VBoxContainer.new()
	target_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	target_info.alignment = BoxContainer.ALIGNMENT_CENTER
	target_info.add_theme_constant_override("separation", 4)
	target_hbox.add_child(target_info)

	var t_name_row := HBoxContainer.new()
	t_name_row.add_theme_constant_override("separation", 5)
	target_info.add_child(t_name_row)
	var target_badge_ico := _make_icon_rect(ICO_TARGET, Vector2(18, 18))
	t_name_row.add_child(target_badge_ico)

	var lbl_target_name := Label.new()
	lbl_target_name.text = "待解锁：普通豌豆射手"
	lbl_target_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_target_name.clip_text = true
	lbl_target_name.add_theme_font_size_override("font_size", 15)
	lbl_target_name.add_theme_color_override("font_color", Color(1.0, 0.92, 0.36))
	t_name_row.add_child(lbl_target_name)

	var lbl_target_desc := Label.new()
	lbl_target_desc.text = "点击顶部其它锁卡可自由切换优先解锁目标"
	lbl_target_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_target_desc.add_theme_font_size_override("font_size", 12)
	lbl_target_desc.add_theme_color_override("font_color", Color(0.76, 0.85, 0.94))
	target_info.add_child(lbl_target_desc)

	# 4) 宽敞大字号专属题目卡片
	var q_box := PanelContainer.new()
	q_box.custom_minimum_size = Vector2(0, 168)
	q_box.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.13, 0.98), accent, 2, 10, 12, 10))
	vbox.add_child(q_box)

	var q_vbox := VBoxContainer.new()
	q_vbox.add_theme_constant_override("separation", 8)
	q_box.add_child(q_vbox)

	var q_head := HBoxContainer.new()
	q_vbox.add_child(q_head)
	var lbl_q_tag := Label.new()
	lbl_q_tag.text = "◆ 当前题目（答对即解锁植物）" if _is_pve() else "◆ 当前题目（异题防偷看）"
	lbl_q_tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_q_tag.add_theme_font_size_override("font_size", 13)
	lbl_q_tag.add_theme_color_override("font_color", accent.lightened(0.32))
	q_head.add_child(lbl_q_tag)

	var btn_skip := Button.new()
	btn_skip.text = "换题"
	btn_skip.icon = ICO_REFRESH
	btn_skip.custom_minimum_size = Vector2(72, 28)
	btn_skip.focus_mode = Control.FOCUS_NONE
	btn_skip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_skip.add_theme_font_size_override("font_size", 12)
	btn_skip.pressed.connect(func():
		PvpSession.next_question(side)
		_refresh_side_question(side)
		SoundManager.play_other_SFX("tap")
	)
	q_head.add_child(btn_skip)

	var lbl_question := Label.new()
	lbl_question.text = "正在抽取题目..."
	lbl_question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_question.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lbl_question.add_theme_font_size_override("font_size", 19)
	lbl_question.add_theme_color_override("font_color", Color(1.0, 0.99, 0.94))
	q_vbox.add_child(lbl_question)

	# 5) 2x2 大号快捷选项区（零截断）
	var choices_wrap := VBoxContainer.new()
	choices_wrap.custom_minimum_size = Vector2(0, 92)
	choices_wrap.add_theme_constant_override("separation", 5)
	vbox.add_child(choices_wrap)

	# 6) 显眼答案框 + 提交按钮
	var ans_hbox := HBoxContainer.new()
	ans_hbox.add_theme_constant_override("separation", 6)
	vbox.add_child(ans_hbox)

	var ans_input := LineEdit.new()
	ans_input.placeholder_text = "点上方选项或下方数字键..."
	ans_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ans_input.custom_minimum_size = Vector2(0, 44)
	ans_input.add_theme_font_size_override("font_size", 18)
	ans_input.text_submitted.connect(func(_t): _submit_side_answer(side))
	ans_hbox.add_child(ans_input)

	var btn_submit := Button.new()
	btn_submit.text = "提交解锁"
	btn_submit.icon = ICO_CHECK
	btn_submit.custom_minimum_size = Vector2(106, 44)
	btn_submit.focus_mode = Control.FOCUS_NONE
	btn_submit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_submit, Color(0.15, 0.55, 0.28) if is_plant else Color(0.46, 0.22, 0.68), accent)
	btn_submit.pressed.connect(func(): _submit_side_answer(side))
	ans_hbox.add_child(btn_submit)

	# 7) 答题即时反馈条
	var fb_row := HBoxContainer.new()
	fb_row.custom_minimum_size = Vector2(0, 26)
	fb_row.add_theme_constant_override("separation", 6)
	vbox.add_child(fb_row)

	var fb_icon := _make_icon_rect(ICO_TARGET, Vector2(18, 18))
	fb_row.add_child(fb_icon)

	var lbl_feedback := Label.new()
	lbl_feedback.text = "答对 1 题即可永久解锁目标卡！"
	lbl_feedback.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_feedback.clip_text = true
	lbl_feedback.add_theme_font_size_override("font_size", 13)
	lbl_feedback.add_theme_color_override("font_color", Color(0.80, 0.90, 0.98))
	fb_row.add_child(lbl_feedback)

	# 8) 宽敞大按钮 4x5 纯鼠标数字与选项键盘
	var pad_grid := GridContainer.new()
	pad_grid.columns = 5
	pad_grid.add_theme_constant_override("h_separation", 5)
	pad_grid.add_theme_constant_override("v_separation", 5)
	vbox.add_child(pad_grid)

	var keys := [
		"1", "2", "3", "A", "B",
		"4", "5", "6", "C", "D",
		"7", "8", "9", ".", "-",
		"清空", "0", "/", "退格", "确定",
	]
	for k_txt in keys:
		var kb := Button.new()
		kb.text = k_txt
		kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kb.custom_minimum_size = Vector2(0, 44)
		kb.focus_mode = Control.FOCUS_NONE
		kb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		kb.add_theme_font_size_override("font_size", 13 if k_txt.length() >= 2 else 17)
		if k_txt in ["A", "B", "C", "D"]:
			_apply_btn_color(kb, Color(0.18, 0.32, 0.50), Color(0.42, 0.68, 0.95))
		elif k_txt in ["清空", "退格"]:
			_apply_btn_color(kb, Color(0.38, 0.19, 0.21), Color(0.72, 0.38, 0.42))
		elif k_txt == "确定":
			_apply_btn_color(kb, Color(0.16, 0.52, 0.28) if is_plant else Color(0.44, 0.22, 0.66), accent)
		kb.pressed.connect(_on_keypad_pressed.bind(side, k_txt))
		pad_grid.add_child(kb)

	# 9) 精简两行操作口诀
	var tip_card := PanelContainer.new()
	tip_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tip_card.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.07, 0.11, 0.85), accent.darkened(0.42), 1, 8, 10, 8))
	vbox.add_child(tip_card)

	var lbl_tip := Label.new()
	lbl_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_tip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_tip.add_theme_font_size_override("font_size", 13)
	if is_plant:
		if _is_pve():
			lbl_tip.text = "【经典 PVE 出战三步曲】\n1. 在上方答题解锁植物卡\n2. 鼠标点顶部植物卡（或按住拖拽）\n3. 点击草坪任意 1~9 列格子立即种植，守卫家园！"
		else:
			lbl_tip.text = "【植物出战三步曲】\n1. 在上方答题解锁植物卡\n2. 鼠标点顶部植物卡（或按住拖拽）\n3. 点击草坪左侧 1~5 列绿格立即种植！"
		lbl_tip.add_theme_color_override("font_color", Color(0.78, 0.96, 0.84))
	else:
		lbl_tip.text = "【僵尸出战三步曲】\n1. 在上方答题解锁僵尸卡\n2. 鼠标点顶部僵尸卡（或按住拖拽）\n3. 点击草坪任意一行即可在该行末格出怪！"
		lbl_tip.add_theme_color_override("font_color", Color(0.88, 0.78, 0.98))
	tip_card.add_child(lbl_tip)

	side_ui[side] = {
		"score": lbl_score,
		"onboard_box": onboard_box,
		"onboard_lbl": lbl_onboard,
		"target_slot": target_card_slot,
		"target_ico": target_badge_ico,
		"target_name": lbl_target_name,
		"target_desc": lbl_target_desc,
		"question": lbl_question,
		"choices_box": choices_wrap,
		"ans_row": ans_hbox,
		"input": ans_input,
		"fb_icon": fb_icon,
		"feedback": lbl_feedback,
	}


func _on_keypad_pressed(side: String, key_txt: String) -> void:
	if key_txt == "确定":
		_submit_side_answer(side)
		return
	var le: LineEdit = side_ui[side]["input"]
	SoundManager.play_other_SFX("tap")
	if key_txt == "清空":
		le.text = ""
	elif key_txt == "退格":
		if le.text.length() > 0:
			le.text = le.text.left(le.text.length() - 1)
	else:
		le.text += key_txt


func _submit_side_answer(side: String) -> void:
	var ui: Dictionary = side_ui[side]
	var le: LineEdit = ui["input"]
	var raw := le.text.strip_edges()
	if raw.is_empty():
		(ui["fb_icon"] as TextureRect).texture = ICO_CROSS
		ui["feedback"].text = "请先点击选项或输入答案再提交！"
		ui["feedback"].add_theme_color_override("font_color", Color(1.0, 0.78, 0.30))
		_shake_control(ui["ans_row"])
		SoundManager.play_other_SFX("buzzer")
		return

	if PvpSession.check_answer(side, raw):
		le.text = ""
		_release_text_focus()
		var res := game.on_player_quiz_correct(side)
		var rtype := str(res.get("type", ""))
		(ui["fb_icon"] as TextureRect).texture = ICO_CHECK
		if rtype == "unlocked":
			ui["feedback"].text = "答对！已解锁【%s】→ 点顶部卡牌出战！" % res["name"]
			_bounce_unlocked_card(side, int(res.get("id", -1)))
		elif rtype == "progress":
			ui["feedback"].text = "答对！【%s】解锁进度 %d/%d" % [res["name"], res["cur"], res["need"]]
		elif rtype == "bonus":
			ui["feedback"].text = "答对！奖励 +%d %s！" % [res["amount"], res["res"]]
		ui["feedback"].add_theme_color_override("font_color", Color(0.40, 1.0, 0.56))
		_refresh_side_question(side)
		_refresh_all_state()
	else:
		(ui["fb_icon"] as TextureRect).texture = ICO_CROSS
		ui["feedback"].text = "答案不对，未解锁卡牌，再试一次！"
		ui["feedback"].add_theme_color_override("font_color", Color(1.0, 0.44, 0.44))
		_shake_control(ui["ans_row"])
		SoundManager.play_other_SFX("buzzer")
		_refresh_quiz_scores()


func _shake_control(ctrl: Control) -> void:
	if not is_instance_valid(ctrl):
		return
	var base_x := ctrl.position.x
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(ctrl, "position:x", base_x - 6.0, 0.04)
	tw.tween_property(ctrl, "position:x", base_x + 6.0, 0.04)
	tw.tween_property(ctrl, "position:x", base_x - 4.0, 0.04)
	tw.tween_property(ctrl, "position:x", base_x, 0.04)


func _bounce_unlocked_card(side: String, cid: int) -> void:
	var map := plant_card_widgets if side == "plant" else zombie_card_widgets
	if not map.has(cid):
		return
	var root: Control = map[cid]["root"]
	root.pivot_offset = root.size * 0.5
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(root, "scale", Vector2(1.22, 1.22), 0.12).set_ease(Tween.EASE_OUT)
	tw.tween_property(root, "scale", Vector2.ONE, 0.16).set_ease(Tween.EASE_IN_OUT)


func _refresh_side_question(side: String) -> void:
	var ui: Dictionary = side_ui[side]
	var cur = PvpSession.current_q.get(side)
	if cur == null:
		cur = PvpSession.next_question(side)
	ui["question"].text = str(cur.get("q", ""))

	var cbox: VBoxContainer = ui["choices_box"]
	for ch in cbox.get_children():
		ch.queue_free()

	var choices: Array = cur.get("choices", [])
	var cmode := str(cur.get("choice_mode", "keypad"))
	if choices.size() >= 2:
		var grid := GridContainer.new()
		grid.columns = 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		cbox.add_child(grid)
		for opt in choices:
			var b := Button.new()
			b.text = ("选 " + str(opt)) if cmode == "abcd" else str(opt)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 41)
			b.focus_mode = Control.FOCUS_NONE
			b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			b.clip_text = true
			b.add_theme_font_size_override("font_size", 15)
			_apply_btn_color(b, Color(0.19, 0.37, 0.60), Color(0.52, 0.80, 1.0))
			b.pressed.connect(func():
				(ui["input"] as LineEdit).text = str(opt)
				_submit_side_answer(side)
			)
			grid.add_child(b)
	else:
		var tip_panel := PanelContainer.new()
		tip_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tip_panel.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.10, 0.15, 0.85), Color(0.28, 0.42, 0.58), 1, 8, 10, 8))
		cbox.add_child(tip_panel)
		var lbl_tip := Label.new()
		lbl_tip.text = "◆ 计算题：请用鼠标点按下方数字键盘作答\n（老师可在调试面板开启【全题四选一秒点模式】）"
		lbl_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_tip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl_tip.add_theme_font_size_override("font_size", 12)
		lbl_tip.add_theme_color_override("font_color", Color(0.70, 0.84, 0.96))
		tip_panel.add_child(lbl_tip)
	_refresh_quiz_scores()


func _refresh_quiz_scores() -> void:
	var qs := PvpSession.quiz_stats
	if side_ui["plant"].has("score"):
		side_ui["plant"]["score"].text = "对 %d  错 %d" % [qs["plant_correct"], qs["plant_wrong"]]
	if not _is_pve() and side_ui["zombie"].has("score"):
		side_ui["zombie"]["score"].text = "对 %d  错 %d" % [qs["zombie_correct"], qs["zombie_wrong"]]


# ==============================================================================
# 【面板一：学生对战面板】 3. 中央顶部对称卡槽托盘 + 双水晶血条 (306..1454, 54..190)
# ==============================================================================
func _build_center_arena_hud() -> void:
	if _is_pve():
		_build_pve_arena_hud()
		return

	var hud_bg := Panel.new()
	hud_bg.position = Vector2(306, 54)
	hud_bg.size = Vector2(1148, 136)
	hud_bg.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.11, 0.16, 0.98), Color(0.30, 0.38, 0.48, 0.95), 1, 0, 0, 0))
	student_panel.add_child(hud_bg)

	# 1) 左侧木质植物卡槽托盘 (528 x 92)
	var p_tray := TextureRect.new()
	p_tray.texture = TEX_PLANT_BANK
	p_tray.position = Vector2(6, 4)
	p_tray.size = Vector2(528, 92)
	p_tray.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p_tray.stretch_mode = TextureRect.STRETCH_SCALE
	hud_bg.add_child(p_tray)

	lbl_sun_val = Label.new()
	lbl_sun_val.text = "150"
	lbl_sun_val.position = Vector2(12, 62)
	lbl_sun_val.size = Vector2(68, 25)
	lbl_sun_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_sun_val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_sun_val.add_theme_font_size_override("font_size", 17)
	lbl_sun_val.add_theme_color_override("font_color", Color(0.12, 0.08, 0.02))
	p_tray.add_child(lbl_sun_val)

	var p_cards_hbox := HBoxContainer.new()
	p_cards_hbox.position = Vector2(96, 11)
	p_cards_hbox.size = Vector2(420, 70)
	p_cards_hbox.add_theme_constant_override("separation", 9)
	p_tray.add_child(p_cards_hbox)

	for i in range(game.active_plant_deck.size()):
		var pid: int = game.active_plant_deck[i]
		var w := _create_authentic_card_widget("plant", pid)
		p_cards_hbox.add_child(w["root"])
		plant_card_widgets[pid] = w

	# 2) 中央原版铲子槽 (68 x 78) —— 支持单击拿起 & 按住拖拽铲除
	shovel_holder = Panel.new()
	shovel_holder.position = Vector2(540, 11)
	shovel_holder.size = Vector2(68, 78)
	shovel_holder.add_theme_stylebox_override("panel", _make_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 6, 0, 0))
	hud_bg.add_child(shovel_holder)

	var sb_tex := TextureRect.new()
	sb_tex.texture = TEX_SHOVEL_BANK
	sb_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	sb_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sb_tex.stretch_mode = TextureRect.STRETCH_SCALE
	sb_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shovel_holder.add_child(sb_tex)

	shovel_icon_rect = TextureRect.new()
	shovel_icon_rect.texture = TEX_SHOVEL_HI
	shovel_icon_rect.position = Vector2(6, 5)
	shovel_icon_rect.size = Vector2(56, 60)
	shovel_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shovel_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shovel_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shovel_holder.add_child(shovel_icon_rect)

	var sh_hk := Label.new()
	sh_hk.text = "铲子"
	sh_hk.position = Vector2(2, 58)
	sh_hk.size = Vector2(64, 18)
	sh_hk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sh_hk.add_theme_font_size_override("font_size", 11)
	sh_hk.add_theme_color_override("font_color", Color(1.0, 0.96, 0.55))
	sh_hk.add_theme_color_override("font_outline_color", Color.BLACK)
	sh_hk.add_theme_constant_override("outline_size", 3)
	sh_hk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shovel_holder.add_child(sh_hk)

	var btn_shovel := Button.new()
	btn_shovel.set_anchors_preset(Control.PRESET_FULL_RECT)
	btn_shovel.flat = true
	btn_shovel.focus_mode = Control.FOCUS_NONE
	btn_shovel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_shovel.tooltip_text = "鼠标点击（或拖拽）拿起铲子，点击草坪上的植物即可铲除（右键放下）"
	btn_shovel.pressed.connect(func():
		_release_text_focus()
		game.toggle_pvp_shovel()
	)
	btn_shovel.gui_input.connect(func(ev: InputEvent):
		var rect_local := Rect2(Vector2.ZERO, btn_shovel.size)
		if ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			if not rect_local.has_point(ev.position):
				_release_text_focus()
				game.begin_shovel_drag()
		elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
			if not rect_local.has_point(ev.position):
				game.try_drop_active_hand_at_mouse()
	)
	shovel_holder.add_child(btn_shovel)

	# 3) 右侧对称暗晶僵尸卡槽托盘 (528 x 92)
	var z_tray := TextureRect.new()
	z_tray.texture = TEX_ZOMBIE_BANK
	z_tray.position = Vector2(614, 4)
	z_tray.size = Vector2(528, 92)
	z_tray.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	z_tray.stretch_mode = TextureRect.STRETCH_SCALE
	hud_bg.add_child(z_tray)

	var z_cards_hbox := HBoxContainer.new()
	z_cards_hbox.position = Vector2(14, 11)
	z_cards_hbox.size = Vector2(420, 70)
	z_cards_hbox.add_theme_constant_override("separation", 9)
	z_tray.add_child(z_cards_hbox)

	for i in range(PvpSession.ZOMBIE_ORDER.size()):
		var zid: int = PvpSession.ZOMBIE_ORDER[i]
		var w := _create_authentic_card_widget("zombie", zid)
		z_cards_hbox.add_child(w["root"])
		zombie_card_widgets[zid] = w

	lbl_brain_val = Label.new()
	lbl_brain_val.text = "150"
	lbl_brain_val.position = Vector2(448, 62)
	lbl_brain_val.size = Vector2(68, 25)
	lbl_brain_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_brain_val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_brain_val.add_theme_font_size_override("font_size", 17)
	lbl_brain_val.add_theme_color_override("font_color", Color(0.14, 0.05, 0.24))
	z_tray.add_child(lbl_brain_val)

	# 4) 第二排：双基地水晶动态残影血条
	var hp_row := HBoxContainer.new()
	hp_row.position = Vector2(10, 100)
	hp_row.size = Vector2(1128, 30)
	hp_row.add_theme_constant_override("separation", 10)
	hud_bg.add_child(hp_row)

	hp_row.add_child(_make_icon_rect(TEX_PLANT_CRYSTAL, Vector2(22, 30)))

	var p_bar_wrap := Control.new()
	p_bar_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_bar_wrap.custom_minimum_size = Vector2(0, 26)
	hp_row.add_child(p_bar_wrap)

	bar_plant_lag = ProgressBar.new()
	bar_plant_lag.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar_plant_lag.show_percentage = false
	bar_plant_lag.max_value = 2000
	bar_plant_lag.value = 2000
	bar_plant_lag.add_theme_stylebox_override("background", _make_box(Color(0.05, 0.10, 0.07), Color(0.28, 0.72, 0.40), 1, 6, 0, 0))
	bar_plant_lag.add_theme_stylebox_override("fill", _make_box(Color(1.0, 0.92, 0.55, 0.90), Color(0, 0, 0, 0), 0, 6, 0, 0))
	p_bar_wrap.add_child(bar_plant_lag)

	bar_plant_crystal = ProgressBar.new()
	bar_plant_crystal.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar_plant_crystal.show_percentage = false
	bar_plant_crystal.max_value = 2000
	bar_plant_crystal.value = 2000
	bar_plant_crystal.add_theme_stylebox_override("background", _make_box(Color(0, 0, 0, 0), Color(0.32, 0.85, 0.48), 1, 6, 0, 0))
	bar_plant_crystal.add_theme_stylebox_override("fill", _make_box(Color(0.16, 0.78, 0.38), Color(0.45, 0.98, 0.60), 0, 6, 0, 0))
	p_bar_wrap.add_child(bar_plant_crystal)

	lbl_plant_crystal = Label.new()
	lbl_plant_crystal.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl_plant_crystal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_plant_crystal.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_plant_crystal.add_theme_font_size_override("font_size", 14)
	lbl_plant_crystal.add_theme_color_override("font_color", Color.WHITE)
	lbl_plant_crystal.add_theme_color_override("font_outline_color", Color(0.03, 0.12, 0.05))
	lbl_plant_crystal.add_theme_constant_override("outline_size", 3)
	p_bar_wrap.add_child(lbl_plant_crystal)

	var lbl_vs := Label.new()
	lbl_vs.text = "★ VS ★"
	lbl_vs.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_vs.add_theme_font_size_override("font_size", 15)
	lbl_vs.add_theme_color_override("font_color", Color(1.0, 0.88, 0.32))
	hp_row.add_child(lbl_vs)

	var z_bar_wrap := Control.new()
	z_bar_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	z_bar_wrap.custom_minimum_size = Vector2(0, 26)
	hp_row.add_child(z_bar_wrap)

	bar_zombie_lag = ProgressBar.new()
	bar_zombie_lag.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar_zombie_lag.show_percentage = false
	bar_zombie_lag.max_value = 2000
	bar_zombie_lag.value = 2000
	bar_zombie_lag.add_theme_stylebox_override("background", _make_box(Color(0.11, 0.06, 0.16), Color(0.65, 0.35, 0.90), 1, 6, 0, 0))
	bar_zombie_lag.add_theme_stylebox_override("fill", _make_box(Color(1.0, 0.78, 0.98, 0.90), Color(0, 0, 0, 0), 0, 6, 0, 0))
	z_bar_wrap.add_child(bar_zombie_lag)

	bar_zombie_crystal = ProgressBar.new()
	bar_zombie_crystal.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar_zombie_crystal.show_percentage = false
	bar_zombie_crystal.max_value = 2000
	bar_zombie_crystal.value = 2000
	bar_zombie_crystal.add_theme_stylebox_override("background", _make_box(Color(0, 0, 0, 0), Color(0.75, 0.42, 0.98), 1, 6, 0, 0))
	bar_zombie_crystal.add_theme_stylebox_override("fill", _make_box(Color(0.62, 0.25, 0.88), Color(0.88, 0.56, 1.0), 0, 6, 0, 0))
	z_bar_wrap.add_child(bar_zombie_crystal)

	lbl_zombie_crystal = Label.new()
	lbl_zombie_crystal.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl_zombie_crystal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_zombie_crystal.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_zombie_crystal.add_theme_font_size_override("font_size", 14)
	lbl_zombie_crystal.add_theme_color_override("font_color", Color.WHITE)
	lbl_zombie_crystal.add_theme_color_override("font_outline_color", Color(0.12, 0.03, 0.18))
	lbl_zombie_crystal.add_theme_constant_override("outline_size", 3)
	z_bar_wrap.add_child(lbl_zombie_crystal)

	hp_row.add_child(_make_icon_rect(TEX_ZOMBIE_CRYSTAL, Vector2(22, 30)))

	# 暂停横幅
	pause_banner = PanelContainer.new()
	pause_banner.visible = false
	pause_banner.position = Vector2(650, 520)
	pause_banner.size = Vector2(460, 72)
	pause_banner.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.09, 0.15, 0.95), Color(1.0, 0.84, 0.26), 3, 12, 18, 12))
	student_panel.add_child(pause_banner)
	var lbl_pause := Label.new()
	lbl_pause.text = "◆ 课堂对战已暂停（点击右上角【继续】恢复战斗）"
	lbl_pause.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_pause.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_pause.add_theme_font_size_override("font_size", 17)
	lbl_pause.add_theme_color_override("font_color", Color(1.0, 0.92, 0.36))
	pause_banner.add_child(lbl_pause)


func _build_pve_arena_hud() -> void:
	var hud_bg := Panel.new()
	hud_bg.position = Vector2(306, 54)
	hud_bg.size = Vector2(1454, 112)
	hud_bg.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.12, 0.16, 0.98), Color(0.32, 0.46, 0.38, 0.95), 1, 0, 0, 0))
	student_panel.add_child(hud_bg)

	# 1) 左侧木质植物卡槽托盘 (540 x 92)
	var p_tray := TextureRect.new()
	p_tray.texture = TEX_PLANT_BANK
	p_tray.position = Vector2(14, 10)
	p_tray.size = Vector2(540, 92)
	p_tray.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p_tray.stretch_mode = TextureRect.STRETCH_SCALE
	hud_bg.add_child(p_tray)

	lbl_sun_val = Label.new()
	lbl_sun_val.text = "150"
	lbl_sun_val.position = Vector2(12, 62)
	lbl_sun_val.size = Vector2(68, 25)
	lbl_sun_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_sun_val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_sun_val.add_theme_font_size_override("font_size", 17)
	lbl_sun_val.add_theme_color_override("font_color", Color(0.12, 0.08, 0.02))
	p_tray.add_child(lbl_sun_val)

	var p_cards_hbox := HBoxContainer.new()
	p_cards_hbox.position = Vector2(98, 11)
	p_cards_hbox.size = Vector2(430, 70)
	p_cards_hbox.add_theme_constant_override("separation", 10)
	p_tray.add_child(p_cards_hbox)

	for i in range(game.active_plant_deck.size()):
		var pid: int = game.active_plant_deck[i]
		var w := _create_authentic_card_widget("plant", pid)
		p_cards_hbox.add_child(w["root"])
		plant_card_widgets[pid] = w

	# 2) 原版铲子槽 (68 x 78)
	shovel_holder = Panel.new()
	shovel_holder.position = Vector2(566, 17)
	shovel_holder.size = Vector2(68, 78)
	shovel_holder.add_theme_stylebox_override("panel", _make_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 6, 0, 0))
	hud_bg.add_child(shovel_holder)

	var sb_tex := TextureRect.new()
	sb_tex.texture = TEX_SHOVEL_BANK
	sb_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	sb_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sb_tex.stretch_mode = TextureRect.STRETCH_SCALE
	sb_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shovel_holder.add_child(sb_tex)

	shovel_icon_rect = TextureRect.new()
	shovel_icon_rect.texture = TEX_SHOVEL_HI
	shovel_icon_rect.position = Vector2(6, 5)
	shovel_icon_rect.size = Vector2(56, 60)
	shovel_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shovel_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shovel_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shovel_holder.add_child(shovel_icon_rect)

	var sh_hk := Label.new()
	sh_hk.text = "铲子"
	sh_hk.position = Vector2(2, 58)
	sh_hk.size = Vector2(64, 18)
	sh_hk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sh_hk.add_theme_font_size_override("font_size", 11)
	sh_hk.add_theme_color_override("font_color", Color(1.0, 0.96, 0.55))
	sh_hk.add_theme_color_override("font_outline_color", Color.BLACK)
	sh_hk.add_theme_constant_override("outline_size", 3)
	sh_hk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shovel_holder.add_child(sh_hk)

	var btn_shovel := Button.new()
	btn_shovel.set_anchors_preset(Control.PRESET_FULL_RECT)
	btn_shovel.flat = true
	btn_shovel.focus_mode = Control.FOCUS_NONE
	btn_shovel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_shovel.tooltip_text = "鼠标点击（或拖拽）拿起铲子，点击草坪上的植物即可铲除（右键放下）"
	btn_shovel.pressed.connect(func():
		_release_text_focus()
		game.toggle_pvp_shovel()
	)
	btn_shovel.gui_input.connect(func(ev: InputEvent):
		var rect_local := Rect2(Vector2.ZERO, btn_shovel.size)
		if ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			if not rect_local.has_point(ev.position):
				_release_text_focus()
				game.begin_shovel_drag()
		elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
			if not rect_local.has_point(ev.position):
				game.try_drop_active_hand_at_mouse()
	)
	shovel_holder.add_child(btn_shovel)

	# 3) 右侧经典 PVE 关卡波次进度卡 (794 x 92)
	var wave_card := PanelContainer.new()
	wave_card.position = Vector2(648, 10)
	wave_card.size = Vector2(792, 92)
	wave_card.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.11, 0.09, 0.96), Color(0.38, 0.78, 0.48, 0.90), 2, 10, 14, 8))
	hud_bg.add_child(wave_card)

	var wv := VBoxContainer.new()
	wv.add_theme_constant_override("separation", 6)
	wave_card.add_child(wv)

	var w_top := HBoxContainer.new()
	w_top.add_theme_constant_override("separation", 10)
	wv.add_child(w_top)

	lbl_pve_wave_title = Label.new()
	lbl_pve_wave_title.text = "★ 准备布阵（10s后首波僵尸进场）"
	lbl_pve_wave_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_pve_wave_title.add_theme_font_size_override("font_size", 16)
	lbl_pve_wave_title.add_theme_color_override("font_color", Color(1.0, 0.92, 0.36))
	w_top.add_child(lbl_pve_wave_title)

	lbl_pve_wave_sub = Label.new()
	lbl_pve_wave_sub.text = "场上僵尸：0  |  已消灭：0"
	lbl_pve_wave_sub.add_theme_font_size_override("font_size", 14)
	lbl_pve_wave_sub.add_theme_color_override("font_color", Color(0.84, 0.96, 0.88))
	w_top.add_child(lbl_pve_wave_sub)

	var mower_pill := PanelContainer.new()
	mower_pill.add_theme_stylebox_override("panel", _make_box(Color(0.14, 0.24, 0.16, 0.96), Color(0.45, 0.88, 0.56), 1, 8, 10, 2))
	w_top.add_child(mower_pill)
	lbl_pve_mower_pill = Label.new()
	lbl_pve_mower_pill.text = "小推车：5 / 5"
	lbl_pve_mower_pill.add_theme_font_size_override("font_size", 13)
	lbl_pve_mower_pill.add_theme_color_override("font_color", Color(0.75, 1.0, 0.82))
	mower_pill.add_child(lbl_pve_mower_pill)

	# 经典 PvZ 风格右向左推进波次进度条 + 红旗 + 小僵尸头
	pve_wave_bar_track = Control.new()
	pve_wave_bar_track.custom_minimum_size = Vector2(760, 36)
	pve_wave_bar_track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wv.add_child(pve_wave_bar_track)

	pve_wave_bar = ProgressBar.new()
	pve_wave_bar.position = Vector2(12, 12)
	pve_wave_bar.size = Vector2(736, 18)
	pve_wave_bar.min_value = 0.0
	pve_wave_bar.max_value = 100.0
	pve_wave_bar.value = 0.0
	pve_wave_bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN
	pve_wave_bar.show_percentage = false
	pve_wave_bar.add_theme_stylebox_override("background", _make_box(Color(0.05, 0.08, 0.07), Color(0.32, 0.62, 0.42), 2, 8, 0, 0))
	pve_wave_bar.add_theme_stylebox_override("fill", _make_box(Color(0.24, 0.82, 0.36), Color(0.65, 1.0, 0.52), 0, 6, 0, 0))
	pve_wave_bar_track.add_child(pve_wave_bar)

	# 按总波次每 10 波生成原版红旗标（Boss 战显示僵王博士红血条）
	var is_boss_lv := bool(game.current_level.get("is_boss", false))
	if is_boss_lv:
		pve_wave_bar.fill_mode = ProgressBar.FILL_BEGIN_TO_END
		pve_wave_bar.value = 100.0
		pve_wave_bar.add_theme_stylebox_override("background", _make_box(Color(0.14, 0.05, 0.06), Color(0.95, 0.36, 0.28), 2, 8, 0, 0))
		pve_wave_bar.add_theme_stylebox_override("fill", _make_box(Color(0.86, 0.18, 0.16), Color(1.0, 0.56, 0.36), 0, 6, 0, 0))
	else:
		var flag_count := maxi(1, int(game.pve_max_waves / 10))
		var flag_pole_atlas := AtlasTexture.new()
		flag_pole_atlas.atlas = TEX_FLAG_PARTS
		flag_pole_atlas.region = Rect2(25, 4, 25, 25)
		var flag_cloth_atlas := AtlasTexture.new()
		flag_cloth_atlas.atlas = TEX_FLAG_PARTS
		flag_cloth_atlas.region = Rect2(50, 1, 25, 25)
		for fi in range(1, flag_count + 1):
			var frac := float(fi * 10 - 1) / float(maxi(1, flag_count * 10 - 1))
			var fx := 12.0 + 736.0 * (1.0 - frac) - 12.0
			var pole := TextureRect.new()
			pole.texture = flag_pole_atlas
			pole.position = Vector2(fx, 0)
			pole.size = Vector2(24, 24)
			pole.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pve_wave_bar_track.add_child(pole)
			var cloth := TextureRect.new()
			cloth.texture = flag_cloth_atlas
			cloth.position = Vector2(fx, -2)
			cloth.size = Vector2(24, 24)
			cloth.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pve_wave_bar_track.add_child(cloth)

	var head_atlas := AtlasTexture.new()
	head_atlas.atlas = TEX_FLAG_PARTS
	head_atlas.region = Rect2(0, 0, 25, 25)
	pve_wave_head = TextureRect.new()
	pve_wave_head.texture = head_atlas
	pve_wave_head.position = Vector2(734, 4)
	pve_wave_head.size = Vector2(28, 28)
	pve_wave_head.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pve_wave_head.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pve_wave_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pve_wave_head.visible = not is_boss_lv
	pve_wave_bar_track.add_child(pve_wave_head)

	# 暂停横幅（居中于 PVE 大草坪）
	pause_banner = PanelContainer.new()
	pause_banner.visible = false
	pause_banner.position = Vector2(803, 520)
	pause_banner.size = Vector2(460, 72)
	pause_banner.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.09, 0.15, 0.95), Color(1.0, 0.84, 0.26), 3, 12, 18, 12))
	student_panel.add_child(pause_banner)
	var lbl_pause := Label.new()
	lbl_pause.text = "◆ 课堂闯关已暂停（点击右上角【继续】恢复战斗）"
	lbl_pause.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_pause.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_pause.add_theme_font_size_override("font_size", 17)
	lbl_pause.add_theme_color_override("font_color", Color(1.0, 0.92, 0.36))
	pause_banner.add_child(lbl_pause)


func _build_quiz_slow_banner() -> void:
	quiz_slow_banner = PanelContainer.new()
	quiz_slow_banner.visible = false
	quiz_slow_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var arena := game.get_arena_rect()
	var bw := 420.0
	quiz_slow_banner.position = Vector2(arena.position.x + (arena.size.x - bw) * 0.5, arena.position.y + 8.0)
	quiz_slow_banner.size = Vector2(bw, 36)
	quiz_slow_banner.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.16, 0.24, 0.90), Color(0.42, 0.88, 1.0, 0.95), 2, 16, 14, 4))
	student_panel.add_child(quiz_slow_banner)

	lbl_quiz_slow_banner = Label.new()
	lbl_quiz_slow_banner.text = "◆ 答题减速中：当前 0.5x 速度"
	lbl_quiz_slow_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_quiz_slow_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_quiz_slow_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl_quiz_slow_banner.add_theme_font_size_override("font_size", 14)
	lbl_quiz_slow_banner.add_theme_color_override("font_color", Color(0.75, 0.97, 1.0))
	quiz_slow_banner.add_child(lbl_quiz_slow_banner)


func _refresh_quiz_speed_button() -> void:
	if not is_instance_valid(btn_quiz_speed):
		return
	var qs := game.get_quiz_time_scale_setting()
	btn_quiz_speed.text = "答题:" + PvpSession.format_quiz_speed_label(qs)
	if qs <= 0.001:
		_apply_btn_color(btn_quiz_speed, Color(0.54, 0.30, 0.09), Color(1.0, 0.82, 0.28), Color(1.0, 0.96, 0.78))
	elif qs < 0.99:
		_apply_btn_color(btn_quiz_speed, Color(0.13, 0.36, 0.48), Color(0.42, 0.88, 1.0), Color(0.86, 0.98, 1.0))
	elif qs > 1.01:
		_apply_btn_color(btn_quiz_speed, Color(0.50, 0.18, 0.24), Color(1.0, 0.52, 0.56))
	else:
		_apply_btn_color(btn_quiz_speed, Color(0.18, 0.23, 0.31), Color(0.36, 0.47, 0.62))


func _refresh_quiz_slow_banner() -> void:
	if not is_instance_valid(quiz_slow_banner):
		return
	var q_scale := game.get_quiz_time_scale_setting()
	var show := game.is_quiz_answering_active and not game.is_pvp_paused and not game.is_pvp_over and absf(q_scale - 1.0) > 0.01
	quiz_slow_banner.visible = show
	if not show:
		return
	if q_scale <= 0.001:
		quiz_slow_banner.add_theme_stylebox_override("panel", _make_box(Color(0.22, 0.13, 0.04, 0.92), Color(1.0, 0.82, 0.28, 0.96), 2, 16, 14, 4))
		lbl_quiz_slow_banner.text = "◆ 答题自动暂停中（移回草坪立即恢复战斗）"
		lbl_quiz_slow_banner.add_theme_color_override("font_color", Color(1.0, 0.94, 0.52))
	elif q_scale < 1.0:
		var eff := game.get_effective_game_speed()
		quiz_slow_banner.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.16, 0.24, 0.90), Color(0.42, 0.88, 1.0, 0.95), 2, 16, 14, 4))
		lbl_quiz_slow_banner.text = "◆ 答题减速中：当前 %s 速度（移回草坪恢复原速）" % PvpSession.format_speed_x(eff)
		lbl_quiz_slow_banner.add_theme_color_override("font_color", Color(0.75, 0.97, 1.0))
	else:
		var eff := game.get_effective_game_speed()
		quiz_slow_banner.add_theme_stylebox_override("panel", _make_box(Color(0.24, 0.08, 0.12, 0.90), Color(1.0, 0.48, 0.52, 0.95), 2, 16, 14, 4))
		lbl_quiz_slow_banner.text = "◆ 答题加速挑战中：当前 %s 速度！" % PvpSession.format_speed_x(eff)
		lbl_quiz_slow_banner.add_theme_color_override("font_color", Color(1.0, 0.80, 0.82))


func _update_pve_wave_progress_live() -> void:
	if not _is_pve() or not is_instance_valid(pve_wave_bar):
		return
	if bool(game.current_level.get("is_boss", false)):
		var binfo := game.get_pve_boss_hp_info()
		var pct := 100.0 * float(binfo["hp"]) / float(maxi(1, binfo["max_hp"]))
		pve_wave_bar.value = pct
		return
	var ratio := game.get_pve_progress_ratio()
	pve_wave_bar.value = ratio * 100.0
	if is_instance_valid(pve_wave_head):
		pve_wave_head.position.x = 12.0 + 736.0 * (1.0 - ratio) - 14.0


# ==============================================================================
# 【面板一：学生对战面板】 4. 草坪底部轻量学生快捷操作条 (306..1454, 932..1020)
# ==============================================================================
func _build_student_tactical_footer() -> void:
	var footer := Panel.new()
	if _is_pve():
		footer.position = Vector2(306, 944)
		footer.size = Vector2(1454, 76)
	else:
		footer.position = Vector2(306, 932)
		footer.size = Vector2(1148, 88)
	footer.add_theme_stylebox_override("panel", _make_box(Color(0.07, 0.11, 0.16, 0.99), Color(0.30, 0.40, 0.54, 1.0), 2, 0, 12, 8))
	student_panel.add_child(footer)

	var hbox := HBoxContainer.new()
	if _is_pve():
		hbox.position = Vector2(16, 12)
		hbox.size = Vector2(1422, 52)
	else:
		hbox.position = Vector2(14, 10)
		hbox.size = Vector2(1120, 68)
	hbox.add_theme_constant_override("separation", 12)
	footer.add_child(hbox)

	btn_cancel_hand = Button.new()
	btn_cancel_hand.text = "当前未拿起卡牌"
	btn_cancel_hand.icon = ICO_CROSS
	btn_cancel_hand.custom_minimum_size = Vector2(240, 46)
	btn_cancel_hand.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn_cancel_hand.focus_mode = Control.FOCUS_NONE
	btn_cancel_hand.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_cancel_hand.add_theme_font_size_override("font_size", 13)
	btn_cancel_hand.pressed.connect(func(): game.clear_hand_selection())
	hbox.add_child(btn_cancel_hand)

	lbl_footer_guide = Label.new()
	if _is_pve():
		lbl_footer_guide.text = "◆ 经典 PVE 操作：在左侧答题解锁植物卡 → 点顶部木托盘植物卡（或按住拖拽）→ 点击草坪任意 1~9 列格子种植！右键随时取消选卡"
	else:
		lbl_footer_guide.text = "◆ 植物放置：点植物卡 → 点草坪左侧1~5列绿格\n◆ 僵尸放置：点僵尸卡 → 点草坪任意一行（在该行最后一格出怪）"
	lbl_footer_guide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_footer_guide.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_footer_guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_footer_guide.add_theme_font_size_override("font_size", 14 if _is_pve() else 13)
	lbl_footer_guide.add_theme_color_override("font_color", Color(0.80, 0.92, 1.0))
	hbox.add_child(lbl_footer_guide)

	zombie_row_buttons.clear()
	if _is_pve():
		return
	var z_quick_wrap := VBoxContainer.new()
	z_quick_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	z_quick_wrap.add_theme_constant_override("separation", 3)
	hbox.add_child(z_quick_wrap)

	var lbl_zq := Label.new()
	lbl_zq.text = "僵尸快捷选行（也可直接点击草坪对应行）："
	lbl_zq.add_theme_font_size_override("font_size", 11)
	lbl_zq.add_theme_color_override("font_color", Color(0.84, 0.72, 0.98))
	z_quick_wrap.add_child(lbl_zq)

	var row_bar := HBoxContainer.new()
	row_bar.add_theme_constant_override("separation", 5)
	z_quick_wrap.add_child(row_bar)
	for r in range(5):
		var rb := Button.new()
		rb.text = "第%d行" % (r + 1)
		rb.custom_minimum_size = Vector2(66, 36)
		rb.focus_mode = Control.FOCUS_NONE
		rb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		rb.add_theme_font_size_override("font_size", 13)
		_apply_btn_color(rb, Color(0.28, 0.15, 0.42), Color(0.62, 0.38, 0.86))
		var row_idx := r
		rb.pressed.connect(func():
			_release_text_focus()
			game.try_spawn_zombie_in_row(row_idx)
		)
		row_bar.add_child(rb)
		zombie_row_buttons.append(rb)


func _instantiate_native_seed_card(side: String, cid: int) -> Card:
	var ctype := ResourceCardReference.CardType.Plant if side == "plant" else ResourceCardReference.CardType.Zombie
	var ref := ResourceCardReference.create(ctype, cid)
	var card := AllCards.create_card(ref, Card.CardContext.Catalog)
	if card != null:
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return card


func _style_embedded_card_when_ready(card: Card, side: String, show_cost: bool, cost_val: int) -> void:
	var apply_fn := func():
		if not is_instance_valid(card):
			return
		if is_instance_valid(card.button):
			card.button.visible = false
		if is_instance_valid(card._cool_mask):
			card._cool_mask.visible = false
		if is_instance_valid(card.short_cut):
			card.short_cut.visible = false
		if is_instance_valid(card.card_bg):
			card.card_bg.texture = TEX_PKT_PLANT_NORM if side == "plant" else TEX_PKT_ZOMBIE_NORM
		if is_instance_valid(card.cost):
			card.cost.visible = show_cost
			if show_cost:
				card.cost.text = str(cost_val)
	if card.is_node_ready():
		apply_fn.call()
	else:
		card.ready.connect(apply_fn, CONNECT_ONE_SHOT)


func _create_authentic_card_widget(side: String, cid: int) -> Dictionary:
	var root := Control.new()
	root.custom_minimum_size = Vector2(50, 70)
	root.size = Vector2(50, 70)

	var native_card := _instantiate_native_seed_card(side, cid)
	if native_card != null:
		root.add_child(native_card)
		if is_instance_valid(native_card.button):
			native_card.button.visible = false
		if is_instance_valid(native_card._cool_mask):
			native_card._cool_mask.visible = false
		if is_instance_valid(native_card.short_cut):
			native_card.short_cut.visible = false

	var cd_mask := ColorRect.new()
	cd_mask.position = Vector2(0, 0)
	cd_mask.size = Vector2(50, 0)
	cd_mask.color = Color(0.0, 0.0, 0.0, 0.66)
	cd_mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(cd_mask)

	var cd_lbl := Label.new()
	cd_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	cd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cd_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cd_lbl.add_theme_font_size_override("font_size", 12)
	cd_lbl.add_theme_color_override("font_color", Color.WHITE)
	cd_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	cd_lbl.add_theme_constant_override("outline_size", 3)
	cd_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(cd_lbl)

	var lock_mask := ColorRect.new()
	lock_mask.position = Vector2(0, 0)
	lock_mask.size = Vector2(50, 54)
	lock_mask.color = Color(0.03, 0.05, 0.09, 0.46)
	lock_mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(lock_mask)

	var lock_ico := _make_icon_rect(ICO_LOCK, Vector2(22, 22))
	lock_ico.position = Vector2(14, 11)
	root.add_child(lock_ico)

	var lock_tag := Label.new()
	lock_tag.position = Vector2(0, 34)
	lock_tag.size = Vector2(50, 16)
	lock_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lock_tag.add_theme_font_size_override("font_size", 10)
	lock_tag.add_theme_color_override("font_outline_color", Color.BLACK)
	lock_tag.add_theme_constant_override("outline_size", 3)
	lock_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(lock_tag)

	var border_panel := Panel.new()
	border_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	border_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border_panel.visible = false
	root.add_child(border_panel)

	# 顶层交互按钮：同时支持【单击拿起再点草坪】与【按住直接拖到草坪松手即放】
	var btn := Button.new()
	btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.pressed.connect(func():
		_release_text_focus()
		game.click_pvp_card(side, cid)
	)
	btn.gui_input.connect(func(ev: InputEvent):
		var rect_local := Rect2(Vector2.ZERO, btn.size)
		if ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			if not rect_local.has_point(ev.position):
				_release_text_focus()
				game.begin_card_drag(side, cid)
		elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
			if not rect_local.has_point(ev.position):
				game.try_drop_active_hand_at_mouse()
	)
	root.add_child(btn)

	return {
		"root": root,
		"card": native_card,
		"cd_mask": cd_mask,
		"cd_lbl": cd_lbl,
		"lock_mask": lock_mask,
		"lock_ico": lock_ico,
		"lock_tag": lock_tag,
		"border": border_panel,
		"btn": btn,
	}


# ==============================================================================
# 【面板二：老师调试与题库面板】 全屏独立工作台 (0..1760, 0..1020)
# ==============================================================================
func _build_teacher_panel() -> void:
	teacher_panel = Panel.new()
	teacher_panel.name = "TeacherConfigPanel"
	teacher_panel.visible = false
	teacher_panel.position = Vector2(0, 0)
	teacher_panel.size = Vector2(1760, 1020)
	teacher_panel.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.09, 0.14, 1.0), Color(0.40, 0.56, 0.78, 1.0), 0, 0, 0, 0))
	ui_root.add_child(teacher_panel)

	# 1. 老师面板顶部导航栏
	var t_header := Panel.new()
	t_header.position = Vector2(0, 0)
	t_header.size = Vector2(1760, 68)
	var th_sb := _make_box(Color(0.10, 0.14, 0.22, 1.0), Color(0.95, 0.78, 0.28, 0.90), 0, 0, 14, 8)
	th_sb.border_width_bottom = 2
	t_header.add_theme_stylebox_override("panel", th_sb)
	teacher_panel.add_child(t_header)

	var th_hbox := HBoxContainer.new()
	th_hbox.position = Vector2(18, 10)
	th_hbox.size = Vector2(1724, 48)
	th_hbox.add_theme_constant_override("separation", 10)
	t_header.add_child(th_hbox)

	th_hbox.add_child(_make_icon_rect(ICO_SLIDERS, Vector2(28, 28)))

	var title_col := VBoxContainer.new()
	title_col.alignment = BoxContainer.ALIGNMENT_CENTER
	title_col.add_theme_constant_override("separation", 1)
	th_hbox.add_child(title_col)

	var lbl_tt := Label.new()
	lbl_tt.text = "教师管理与数值调试面板"
	lbl_tt.add_theme_font_size_override("font_size", 19)
	lbl_tt.add_theme_color_override("font_color", Color(1.0, 0.90, 0.35))
	title_col.add_child(lbl_tt)

	var lbl_tsub := Label.new()
	lbl_tsub.text = "后台对局已自动暂停 · 修改自动保存"
	lbl_tsub.add_theme_font_size_override("font_size", 11)
	lbl_tsub.add_theme_color_override("font_color", Color(0.68, 0.84, 0.96))
	title_col.add_child(lbl_tsub)

	# 四大功能分类页签（PVE 版支持全部 48 种植物 & 20 种僵尸数值调整）
	var tab_defs := [
		["questions", "题库添加与修改", ICO_FOLDER],
		["mode_global", "闯关模式与全局数值" if _is_pve() else "对战模式与全局数值", ICO_SPEED],
		["plants", "植物属性(48种)" if _is_pve() else "7种植物属性调整", TEX_SUN],
		["zombies", "僵尸属性(20种)" if _is_pve() else "7种僵尸属性调整", TEX_BRAIN],
	]
	var tabs_hbox := HBoxContainer.new()
	tabs_hbox.add_theme_constant_override("separation", 8)
	tabs_hbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	th_hbox.add_child(tabs_hbox)

	for td in tab_defs:
		var tb := Button.new()
		tb.text = td[1]
		tb.icon = td[2]
		tb.expand_icon = true
		tb.custom_minimum_size = Vector2(196, 42)
		tb.focus_mode = Control.FOCUS_NONE
		tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tb.add_theme_font_size_override("font_size", 15)
		var tkey: String = td[0]
		tb.pressed.connect(func():
			_switch_teacher_tab(tkey)
			SoundManager.play_other_SFX("tap")
		)
		tabs_hbox.add_child(tb)
		teacher_tab_buttons[tkey] = tb

	lbl_teacher_status = Label.new()
	lbl_teacher_status.text = "★ 欢迎进入老师调试台"
	lbl_teacher_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_teacher_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl_teacher_status.clip_text = true
	lbl_teacher_status.add_theme_font_size_override("font_size", 13)
	lbl_teacher_status.add_theme_color_override("font_color", Color(0.52, 0.98, 0.68))
	th_hbox.add_child(lbl_teacher_status)

	var btn_apply_restart := Button.new()
	btn_apply_restart.text = "应用并重开新局"
	btn_apply_restart.icon = ICO_REFRESH
	btn_apply_restart.tooltip_text = "用最新修改的开局阳光/水晶血量/解锁规则立即开启一局新对战"
	btn_apply_restart.custom_minimum_size = Vector2(158, 42)
	btn_apply_restart.focus_mode = Control.FOCUS_NONE
	btn_apply_restart.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_apply_restart, Color(0.50, 0.30, 0.12), Color(0.96, 0.68, 0.28))
	btn_apply_restart.pressed.connect(func(): game.restart_pvp_match())
	th_hbox.add_child(btn_apply_restart)

	var btn_back_student := Button.new()
	btn_back_student.text = "返回学生闯关" if _is_pve() else "返回学生对战"
	btn_back_student.icon = ICO_PLAY
	btn_back_student.custom_minimum_size = Vector2(156, 42)
	btn_back_student.focus_mode = Control.FOCUS_NONE
	btn_back_student.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_back_student, Color(0.15, 0.54, 0.28), Color(0.42, 0.96, 0.58))
	btn_back_student.pressed.connect(func(): close_teacher_panel())
	th_hbox.add_child(btn_back_student)

	# 2. 构建四个宽敞子页面 (y = 78..1008)
	_build_teacher_questions_page()
	_build_teacher_mode_global_page()
	_build_teacher_units_page("plants")
	_build_teacher_units_page("zombies")


func _switch_teacher_tab(tab_key: String) -> void:
	current_teacher_tab = tab_key
	for k in teacher_pages.keys():
		(teacher_pages[k] as Control).visible = (str(k) == tab_key)
	for k in teacher_tab_buttons.keys():
		var b: Button = teacher_tab_buttons[k]
		if str(k) == tab_key:
			_apply_btn_color(b, Color(0.18, 0.46, 0.76), Color(0.62, 0.90, 1.0))
		else:
			_apply_btn_color(b, Color(0.15, 0.20, 0.28), Color(0.32, 0.42, 0.56), Color(0.82, 0.88, 0.96))


# ------------------------------------------------------------------------------
# 老师子页 1：题库添加、逐条修改、分科预设与批量导入导出
# ------------------------------------------------------------------------------
func _build_teacher_questions_page() -> void:
	var page := HBoxContainer.new()
	page.position = Vector2(18, 80)
	page.size = Vector2(1724, 924)
	page.add_theme_constant_override("separation", 16)
	teacher_panel.add_child(page)
	teacher_pages["questions"] = page

	# ==================== 左半栏 (950px)：新增题目 + 可视化逐条修改列表 ====================
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(950, 0)
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 12)
	page.add_child(left_col)

	# 卡片 A：快速添加新题 + 纯鼠标符号辅助键盘
	var add_card := PanelContainer.new()
	add_card.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.13, 0.20, 0.98), Color(0.38, 0.72, 0.98), 2, 10, 14, 12))
	left_col.add_child(add_card)

	var add_v := VBoxContainer.new()
	add_v.add_theme_constant_override("separation", 8)
	add_card.add_child(add_v)

	var lbl_add_t := Label.new()
	lbl_add_t.text = "★ 添加新题目（支持计算题、选择题 A.xx B.xx、中文/英语词条；多解用 / 分隔，如 0.5/1/2）"
	lbl_add_t.add_theme_font_size_override("font_size", 15)
	lbl_add_t.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	add_v.add_child(lbl_add_t)

	var add_row := HBoxContainer.new()
	add_row.add_theme_constant_override("separation", 8)
	add_v.add_child(add_row)

	t_new_q_input = LineEdit.new()
	t_new_q_input.placeholder_text = "输入题目内容，例如：25 × 4 + 18 等于多少？"
	t_new_q_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_new_q_input.custom_minimum_size = Vector2(0, 40)
	t_new_q_input.focus_entered.connect(func(): t_active_edit = t_new_q_input)
	add_row.add_child(t_new_q_input)

	t_new_a_input = LineEdit.new()
	t_new_a_input.placeholder_text = "标准答案 (如 118)"
	t_new_a_input.custom_minimum_size = Vector2(180, 40)
	t_new_a_input.secret = false
	t_new_a_input.focus_entered.connect(func(): t_active_edit = t_new_a_input)
	t_new_a_input.text_submitted.connect(func(_t): _on_teacher_add_question())
	add_row.add_child(t_new_a_input)

	t_btn_secret_new = Button.new()
	t_btn_secret_new.text = "隐"
	t_btn_secret_new.icon = ICO_EYE_CLOSED
	t_btn_secret_new.custom_minimum_size = Vector2(62, 40)
	t_btn_secret_new.focus_mode = Control.FOCUS_NONE
	t_btn_secret_new.pressed.connect(func():
		t_new_a_input.secret = not t_new_a_input.secret
		t_btn_secret_new.text = "显" if t_new_a_input.secret else "隐"
		t_btn_secret_new.icon = ICO_EYE_OPEN if t_new_a_input.secret else ICO_EYE_CLOSED
	)
	add_row.add_child(t_btn_secret_new)

	t_target_opt = OptionButton.new()
	t_target_opt.custom_minimum_size = Vector2(138, 40)
	t_target_opt.add_item("加入题库" if _is_pve() else "加入共享题库", 0)
	t_target_opt.add_item("立即出题给学生" if _is_pve() else "立即发给植物方", 1)
	if not _is_pve():
		t_target_opt.add_item("立即发给僵尸方", 2)
	add_row.add_child(t_target_opt)

	var btn_do_add := Button.new()
	btn_do_add.text = "添加题目"
	btn_do_add.icon = ICO_PLUS
	btn_do_add.custom_minimum_size = Vector2(118, 40)
	btn_do_add.focus_mode = Control.FOCUS_NONE
	btn_do_add.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_do_add, Color(0.15, 0.54, 0.28), Color(0.42, 0.96, 0.56))
	btn_do_add.pressed.connect(_on_teacher_add_question)
	add_row.add_child(btn_do_add)

	# 触控大屏免键盘符号快捷输入条（点击任意题目/答案输入框后可直接鼠标点按输入）
	var sym_row := HBoxContainer.new()
	sym_row.add_theme_constant_override("separation", 4)
	add_v.add_child(sym_row)
	var lbl_sym := Label.new()
	lbl_sym.text = "鼠标快捷输入:"
	lbl_sym.add_theme_font_size_override("font_size", 12)
	lbl_sym.add_theme_color_override("font_color", Color(0.72, 0.84, 0.96))
	sym_row.add_child(lbl_sym)

	var syms := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "+", "-", "×", "÷", "=", "?", ".", "/", "A", "B", "C", "D", "退格"]
	for s_txt in syms:
		var sb := Button.new()
		sb.text = s_txt
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.custom_minimum_size = Vector2(28, 30)
		sb.focus_mode = Control.FOCUS_NONE
		sb.add_theme_font_size_override("font_size", 12)
		sb.pressed.connect(func():
			var target_le: LineEdit = t_active_edit if is_instance_valid(t_active_edit) else t_new_q_input
			if s_txt == "退格":
				if target_le.text.length() > 0:
					target_le.text = target_le.text.left(target_le.text.length() - 1)
			else:
				target_le.text += s_txt
			SoundManager.play_other_SFX("tap")
		)
		sym_row.add_child(sb)

	# 卡片 B：现有题库可视化逐条修改与管理列表
	var list_card := PanelContainer.new()
	list_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_card.add_theme_stylebox_override("panel", _make_box(Color(0.07, 0.11, 0.17, 0.98), Color(0.32, 0.48, 0.68), 1, 10, 14, 12))
	left_col.add_child(list_card)

	var list_v := VBoxContainer.new()
	list_v.add_theme_constant_override("separation", 8)
	list_card.add_child(list_v)

	var list_head := HBoxContainer.new()
	list_head.add_theme_constant_override("separation", 10)
	list_v.add_child(list_head)

	lbl_q_list_count = Label.new()
	lbl_q_list_count.text = "◆ 当前题库列表（共 36 题）—— 直接修改文字后点【保存】即可更新题目或答案"
	lbl_q_list_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_q_list_count.add_theme_font_size_override("font_size", 14)
	lbl_q_list_count.add_theme_color_override("font_color", Color(0.86, 0.94, 1.0))
	list_head.add_child(lbl_q_list_count)

	t_btn_toggle_all_ans = Button.new()
	t_btn_toggle_all_ans.text = "显示列表答案"
	t_btn_toggle_all_ans.icon = ICO_EYE_OPEN
	t_btn_toggle_all_ans.custom_minimum_size = Vector2(138, 32)
	t_btn_toggle_all_ans.focus_mode = Control.FOCUS_NONE
	t_btn_toggle_all_ans.pressed.connect(func():
		t_show_list_answers = not t_show_list_answers
		t_btn_toggle_all_ans.text = "隐藏列表答案" if t_show_list_answers else "显示列表答案"
		t_btn_toggle_all_ans.icon = ICO_EYE_CLOSED if t_show_list_answers else ICO_EYE_OPEN
		_refresh_teacher_question_list()
	)
	list_head.add_child(t_btn_toggle_all_ans)

	var q_scroll := ScrollContainer.new()
	q_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	q_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_v.add_child(q_scroll)

	question_rows_vbox = VBoxContainer.new()
	question_rows_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	question_rows_vbox.add_theme_constant_override("separation", 6)
	q_scroll.add_child(question_rows_vbox)

	# ==================== 右半栏 (758px)：答题模式 + 分科题库 + 批量导入导出 ====================
	var right_col := VBoxContainer.new()
	right_col.custom_minimum_size = Vector2(740, 0)
	right_col.add_theme_constant_override("separation", 12)
	page.add_child(right_col)

	# 卡片 C：学生作答交互模式选择
	var cmode_card := PanelContainer.new()
	cmode_card.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.13, 0.20, 0.98), Color(0.42, 0.82, 0.62), 1, 10, 14, 12))
	right_col.add_child(cmode_card)

	var cm_v := VBoxContainer.new()
	cm_v.add_theme_constant_override("separation", 8)
	cmode_card.add_child(cm_v)

	var lbl_cm := Label.new()
	lbl_cm.text = "◆ 学生答题交互方式（全鼠标免键盘）"
	lbl_cm.add_theme_font_size_override("font_size", 15)
	lbl_cm.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	cm_v.add_child(lbl_cm)

	var cm_btns := HBoxContainer.new()
	cm_btns.add_theme_constant_override("separation", 10)
	cm_v.add_child(cm_btns)

	btn_mode_mixed = Button.new()
	btn_mode_mixed.text = "智能混合模式（推荐：计算题点数字键 / 选择题秒选）"
	btn_mode_mixed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_mode_mixed.custom_minimum_size = Vector2(0, 42)
	btn_mode_mixed.focus_mode = Control.FOCUS_NONE
	btn_mode_mixed.add_theme_font_size_override("font_size", 13)
	btn_mode_mixed.pressed.connect(func():
		PvpSession.set_all_quiz_choice_mode(false)
		_refresh_choice_mode_buttons()
		lbl_teacher_status.text = "★ 已切为【智能混合答题模式】"
		SoundManager.play_other_SFX("tap")
	)
	cm_btns.add_child(btn_mode_mixed)

	btn_mode_all4 = Button.new()
	btn_mode_all4.text = "全题四选一秒点模式（数学题也自动生成4选项）"
	btn_mode_all4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_mode_all4.custom_minimum_size = Vector2(0, 42)
	btn_mode_all4.focus_mode = Control.FOCUS_NONE
	btn_mode_all4.add_theme_font_size_override("font_size", 13)
	btn_mode_all4.pressed.connect(func():
		PvpSession.set_all_quiz_choice_mode(true)
		_refresh_choice_mode_buttons()
		lbl_teacher_status.text = "★ 已切为【全题四选一秒点模式】"
		SoundManager.play_other_SFX("tap")
	)
	cm_btns.add_child(btn_mode_all4)

	# 卡片 D：5套内置学科题库一键载入
	var subj_card := PanelContainer.new()
	subj_card.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.12, 0.19, 0.98), Color(0.45, 0.68, 0.96), 1, 10, 14, 12))
	right_col.add_child(subj_card)

	var subj_v := VBoxContainer.new()
	subj_v.add_theme_constant_override("separation", 8)
	subj_card.add_child(subj_v)

	var lbl_sj := Label.new()
	lbl_sj.text = "◆ 一键切换内置分科题库"
	lbl_sj.add_theme_font_size_override("font_size", 15)
	lbl_sj.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	subj_v.add_child(lbl_sj)

	var subj_row := HBoxContainer.new()
	subj_row.add_theme_constant_override("separation", 8)
	subj_v.add_child(subj_row)

	var subj_defs := [
		["all", "全科综合(36题)"],
		["math", "数学速算(18题)"],
		["chinese", "语文古诗(10题)"],
		["science", "自然科学(10题)"],
		["english", "英语词汇(10题)"],
	]
	for sd in subj_defs:
		var sb_btn := Button.new()
		sb_btn.text = sd[1]
		sb_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb_btn.custom_minimum_size = Vector2(0, 38)
		sb_btn.focus_mode = Control.FOCUS_NONE
		sb_btn.add_theme_font_size_override("font_size", 13)
		_apply_btn_color(sb_btn, Color(0.20, 0.30, 0.46), Color(0.48, 0.70, 0.98))
		var skey: String = sd[0]
		var sname: String = sd[1]
		sb_btn.pressed.connect(func():
			var cnt := PvpSession.apply_subject_preset_bank(skey)
			_populate_bank_editor()
			lbl_teacher_status.text = "★ 已载入【%s】（共 %d 题）" % [sname, cnt]
			SoundManager.play_other_SFX("points")
		)
		subj_row.add_child(sb_btn)

	# 卡片 E：文件导入导出 & 多行文本批量编辑
	var batch_card := PanelContainer.new()
	batch_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	batch_card.add_theme_stylebox_override("panel", _make_box(Color(0.07, 0.11, 0.17, 0.98), Color(0.36, 0.56, 0.80), 1, 10, 14, 12))
	right_col.add_child(batch_card)

	var batch_v := VBoxContainer.new()
	batch_v.add_theme_constant_override("separation", 8)
	batch_card.add_child(batch_v)

	var batch_head := HBoxContainer.new()
	batch_head.add_theme_constant_override("separation", 8)
	batch_v.add_child(batch_head)

	var lbl_bt := Label.new()
	lbl_bt.text = "◆ 批量文件导入导出 / 多行粘贴编辑（每行格式：题目|答案 或 题目,答案）"
	lbl_bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_bt.add_theme_font_size_override("font_size", 14)
	lbl_bt.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	batch_head.add_child(lbl_bt)

	var file_btns := HBoxContainer.new()
	file_btns.add_theme_constant_override("separation", 8)
	batch_v.add_child(file_btns)

	var btn_imp_file := Button.new()
	btn_imp_file.text = "导入本地文件 (.txt/.csv/.json)"
	btn_imp_file.icon = ICO_FOLDER
	btn_imp_file.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_imp_file.custom_minimum_size = Vector2(0, 38)
	btn_imp_file.focus_mode = Control.FOCUS_NONE
	_apply_btn_color(btn_imp_file, Color(0.17, 0.40, 0.66), Color(0.46, 0.78, 1.0))
	btn_imp_file.pressed.connect(func(): file_dialog_bank.popup_centered(Vector2i(820, 540)))
	file_btns.add_child(btn_imp_file)

	var btn_exp_file := Button.new()
	btn_exp_file.text = "导出当前题库 (.csv)"
	btn_exp_file.icon = ICO_FOLDER
	btn_exp_file.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_exp_file.custom_minimum_size = Vector2(0, 38)
	btn_exp_file.focus_mode = Control.FOCUS_NONE
	btn_exp_file.pressed.connect(func(): file_dialog_export_bank.popup_centered(Vector2i(820, 540)))
	file_btns.add_child(btn_exp_file)

	bank_text_edit = TextEdit.new()
	bank_text_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bank_text_edit.add_theme_font_size_override("font_size", 14)
	batch_v.add_child(bank_text_edit)

	var batch_act_row := HBoxContainer.new()
	batch_act_row.add_theme_constant_override("separation", 10)
	batch_v.add_child(batch_act_row)

	var btn_append_batch := Button.new()
	btn_append_batch.text = "将上方文本【追加】到题库"
	btn_append_batch.icon = ICO_PLUS
	btn_append_batch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_append_batch.custom_minimum_size = Vector2(0, 42)
	btn_append_batch.focus_mode = Control.FOCUS_NONE
	_apply_btn_color(btn_append_batch, Color(0.18, 0.44, 0.56), Color(0.46, 0.84, 0.98))
	btn_append_batch.pressed.connect(func():
		var parsed := PvpSession.parse_bank_text(bank_text_edit.text)
		var added := PvpSession.append_questions_batch(parsed)
		if added > 0:
			_populate_bank_editor()
			lbl_teacher_status.text = "★ 成功追加 %d 道题目（当前共 %d 题）" % [added, PvpSession.bank.size()]
			SoundManager.play_other_SFX("points")
		else:
			lbl_teacher_status.text = "未识别到有效题目，请按 题目|答案 格式填写"
			SoundManager.play_other_SFX("buzzer")
	)
	batch_act_row.add_child(btn_append_batch)

	var btn_overwrite_batch := Button.new()
	btn_overwrite_batch.text = "用上方文本【覆盖替换】全部题库"
	btn_overwrite_batch.icon = ICO_CHECK
	btn_overwrite_batch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_overwrite_batch.custom_minimum_size = Vector2(0, 42)
	btn_overwrite_batch.focus_mode = Control.FOCUS_NONE
	_apply_btn_color(btn_overwrite_batch, Color(0.16, 0.52, 0.28), Color(0.42, 0.94, 0.56))
	btn_overwrite_batch.pressed.connect(_on_save_bank_from_editor)
	batch_act_row.add_child(btn_overwrite_batch)


func _on_teacher_add_question() -> void:
	var q := t_new_q_input.text.strip_edges()
	var a := t_new_a_input.text.strip_edges()
	var tid := t_target_opt.get_selected_id()
	var target := "pool" if tid == 0 else ("plant" if tid == 1 else "zombie")
	if PvpSession.add_manual_question(q, a, target):
		t_new_q_input.text = ""
		t_new_a_input.text = ""
		_populate_bank_editor()
		lbl_teacher_status.text = "★ 已新增题目！（共 %d 题）" % PvpSession.bank.size()
		SoundManager.play_other_SFX("points")
	else:
		lbl_teacher_status.text = "请先填写完整的题目与标准答案！"
		SoundManager.play_other_SFX("buzzer")


func _refresh_choice_mode_buttons() -> void:
	if not is_instance_valid(btn_mode_mixed) or not is_instance_valid(btn_mode_all4):
		return
	if PvpSession.all_quiz_choice_mode:
		_apply_btn_color(btn_mode_all4, Color(0.16, 0.52, 0.30), Color(0.46, 0.98, 0.62))
		_apply_btn_color(btn_mode_mixed, Color(0.16, 0.20, 0.28), Color(0.32, 0.42, 0.56), Color(0.78, 0.85, 0.94))
	else:
		_apply_btn_color(btn_mode_mixed, Color(0.16, 0.52, 0.30), Color(0.46, 0.98, 0.62))
		_apply_btn_color(btn_mode_all4, Color(0.16, 0.20, 0.28), Color(0.32, 0.42, 0.56), Color(0.78, 0.85, 0.94))


func _refresh_teacher_question_list() -> void:
	if not is_instance_valid(question_rows_vbox):
		return
	for ch in question_rows_vbox.get_children():
		ch.queue_free()

	var total := PvpSession.bank.size()
	if is_instance_valid(lbl_q_list_count):
		lbl_q_list_count.text = "◆ 当前题库列表（共 %d 题）—— 直接修改文字后点击【保存】即刻生效" % total
	if teacher_tab_buttons.has("questions"):
		(teacher_tab_buttons["questions"] as Button).text = "题库添加与修改(%d)" % total

	for idx in range(total):
		var item: Dictionary = PvpSession.bank[idx]
		var row_pc := PanelContainer.new()
		row_pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_pc.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.13, 0.94), Color(0.24, 0.34, 0.48), 1, 6, 8, 5))

		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 6)
		row_pc.add_child(rh)

		var lbl_idx := Label.new()
		lbl_idx.text = "#%d" % (idx + 1)
		lbl_idx.custom_minimum_size = Vector2(40, 0)
		lbl_idx.add_theme_font_size_override("font_size", 13)
		lbl_idx.add_theme_color_override("font_color", Color(0.68, 0.82, 0.96))
		rh.add_child(lbl_idx)

		var q_edit := LineEdit.new()
		q_edit.text = str(item.get("q", ""))
		q_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		q_edit.custom_minimum_size = Vector2(0, 34)
		q_edit.add_theme_font_size_override("font_size", 14)
		q_edit.focus_entered.connect(func(): t_active_edit = q_edit)
		rh.add_child(q_edit)

		var a_edit := LineEdit.new()
		a_edit.text = str(item.get("a", ""))
		a_edit.secret = not t_show_list_answers
		a_edit.custom_minimum_size = Vector2(140, 34)
		a_edit.add_theme_font_size_override("font_size", 14)
		a_edit.focus_entered.connect(func(): t_active_edit = a_edit)
		rh.add_child(a_edit)

		var cur_i := idx
		var save_fn := func():
			if PvpSession.update_question_at(cur_i, q_edit.text, a_edit.text):
				_populate_bank_editor()
				lbl_teacher_status.text = "★ 已保存第 #%d 题修改！" % (cur_i + 1)
				SoundManager.play_other_SFX("points")
			else:
				lbl_teacher_status.text = "题目和答案不能为空！"
				SoundManager.play_other_SFX("buzzer")

		q_edit.text_submitted.connect(func(_t): save_fn.call())
		a_edit.text_submitted.connect(func(_t): save_fn.call())

		var btn_sv := Button.new()
		btn_sv.text = "保存"
		btn_sv.custom_minimum_size = Vector2(54, 34)
		btn_sv.focus_mode = Control.FOCUS_NONE
		btn_sv.add_theme_font_size_override("font_size", 12)
		_apply_btn_color(btn_sv, Color(0.16, 0.48, 0.28), Color(0.40, 0.88, 0.54))
		btn_sv.pressed.connect(save_fn)
		rh.add_child(btn_sv)

		var btn_to_p := Button.new()
		btn_to_p.text = "发题" if _is_pve() else "发植物"
		btn_to_p.custom_minimum_size = Vector2(54 if _is_pve() else 62, 34)
		btn_to_p.focus_mode = Control.FOCUS_NONE
		btn_to_p.add_theme_font_size_override("font_size", 12)
		_apply_btn_color(btn_to_p, Color(0.14, 0.36, 0.24), Color(0.36, 0.78, 0.50))
		btn_to_p.pressed.connect(func():
			PvpSession.send_question_at_to_side(cur_i, "plant")
			lbl_teacher_status.text = "★ 已将第 #%d 题发给当前学生答题区！" % (cur_i + 1) if _is_pve() else "★ 已将第 #%d 题定向发给植物方！" % (cur_i + 1)
			SoundManager.play_other_SFX("tap")
		)
		rh.add_child(btn_to_p)

		if not _is_pve():
			var btn_to_z := Button.new()
			btn_to_z.text = "发僵尸"
			btn_to_z.custom_minimum_size = Vector2(62, 34)
			btn_to_z.focus_mode = Control.FOCUS_NONE
			btn_to_z.add_theme_font_size_override("font_size", 12)
			_apply_btn_color(btn_to_z, Color(0.32, 0.18, 0.46), Color(0.72, 0.46, 0.96))
			btn_to_z.pressed.connect(func():
				PvpSession.send_question_at_to_side(cur_i, "zombie")
				lbl_teacher_status.text = "★ 已将第 #%d 题定向发给僵尸方！" % (cur_i + 1)
				SoundManager.play_other_SFX("tap")
			)
			rh.add_child(btn_to_z)

		var btn_del := Button.new()
		btn_del.text = "删除"
		btn_del.custom_minimum_size = Vector2(54, 34)
		btn_del.focus_mode = Control.FOCUS_NONE
		btn_del.add_theme_font_size_override("font_size", 12)
		_apply_btn_color(btn_del, Color(0.44, 0.18, 0.20), Color(0.86, 0.38, 0.42))
		btn_del.pressed.connect(func():
			if PvpSession.delete_question_at(cur_i):
				_populate_bank_editor()
				lbl_teacher_status.text = "★ 已删除第 #%d 题（剩余 %d 题）" % [cur_i + 1, PvpSession.bank.size()]
				SoundManager.play_other_SFX("tap")
			else:
				lbl_teacher_status.text = "题库至少需保留 2 道题目以保证双方异题！"
				SoundManager.play_other_SFX("buzzer")
		)
		rh.add_child(btn_del)

		question_rows_vbox.add_child(row_pc)


# ------------------------------------------------------------------------------
# 老师子页 2：课堂节奏模式预设 + 双水晶与全局经济数值
# ------------------------------------------------------------------------------
func _build_teacher_mode_global_page() -> void:
	var page := VBoxContainer.new()
	page.visible = false
	page.position = Vector2(18, 80)
	page.size = Vector2(1724, 924)
	page.add_theme_constant_override("separation", 16)
	teacher_panel.add_child(page)
	teacher_pages["mode_global"] = page

	# 1) 四套课堂节奏预设大卡片
	var preset_card := PanelContainer.new()
	preset_card.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.13, 0.20, 0.98), Color(0.92, 0.76, 0.28), 2, 12, 16, 14))
	page.add_child(preset_card)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	preset_card.add_child(pv)

	var lbl_pt := Label.new()
	lbl_pt.text = "★ 课堂对局模式一键预设（点击启用后，建议再点右上角【应用并重开新局】完整生效）"
	lbl_pt.add_theme_font_size_override("font_size", 17)
	lbl_pt.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	pv.add_child(lbl_pt)

	var preset_hbox := HBoxContainer.new()
	preset_hbox.add_theme_constant_override("separation", 12)
	pv.add_child(preset_hbox)

	var presets := []
	if _is_pve():
		presets = [
			["standard", "标准经典局（推荐）", "经典 20 波（2面红旗）· 1x 标准僵尸潮 · 5行小推车\n7 张植物卡默认锁定，答对 1 题解锁 1 卡，原汁原味课堂闯关", Color(0.16, 0.36, 0.54), Color(0.42, 0.76, 1.0)],
			["blitz", "3分钟闪电通关局", "精简 10 波（1面红旗）· 开局 250 阳光 · 回阳更快\n植物冷却缩短 30%，适合课间或随堂快速体验通关", Color(0.46, 0.28, 0.12), Color(0.96, 0.70, 0.26)],
			["endurance", "高难刷题拉锯局", "史诗 30 波（3面红旗）· 2x 双倍僵尸潮 · 答题奖励翻倍\n大规模僵尸压境，鼓励学生高速刷题布下全屏重火力", Color(0.20, 0.36, 0.22), Color(0.48, 0.88, 0.52)],
			["all_unlocked", "全卡解锁体验局", "经典 20 波闯关 · 开局 7 张植物卡直接全部解锁！\n无需先解锁卡牌，答题直接领高额阳光，适合低年级快速上手", Color(0.36, 0.20, 0.50), Color(0.80, 0.50, 1.0)],
		]
	else:
		presets = [
			["standard", "标准平衡局（推荐）", "双水晶 2000 血 · 开局 150 资源\n14 张卡牌默认锁定，答对 1 题解锁 1 卡，适合 5~8 分钟课堂标准 PK", Color(0.16, 0.36, 0.54), Color(0.42, 0.76, 1.0)],
			["blitz", "3分钟下课闪电局", "双水晶 1200 血 · 开局 250 资源 · 回费翻倍\n节奏极快、火力猛烈，适合课间或随堂快速抽查", Color(0.46, 0.28, 0.12), Color(0.96, 0.70, 0.26)],
			["endurance", "持久刷题拉锯局", "双水晶 3600 血 · 答题奖励大幅提升\n基地更耐打，鼓励学生多轮答题积累大军决战", Color(0.20, 0.36, 0.22), Color(0.48, 0.88, 0.52)],
			["all_unlocked", "全卡解锁体验局", "开局双方 14 张王牌直接全部解锁！\n无需先解锁卡牌，答题直接领高额阳光/大脑，适合低年级快速上手", Color(0.36, 0.20, 0.50), Color(0.80, 0.50, 1.0)],
		]
	for pr in presets:
		var p_box := PanelContainer.new()
		p_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p_box.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.13, 0.96), pr[4], 1, 10, 12, 10))
		preset_hbox.add_child(p_box)

		var box_v := VBoxContainer.new()
		box_v.add_theme_constant_override("separation", 8)
		p_box.add_child(box_v)

		var lt := Label.new()
		lt.text = pr[1]
		lt.add_theme_font_size_override("font_size", 16)
		lt.add_theme_color_override("font_color", Color(1.0, 0.94, 0.62))
		box_v.add_child(lt)

		var ld := Label.new()
		ld.text = pr[2]
		ld.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ld.size_flags_vertical = Control.SIZE_EXPAND_FILL
		ld.add_theme_font_size_override("font_size", 12)
		ld.add_theme_color_override("font_color", Color(0.80, 0.89, 0.98))
		box_v.add_child(ld)

		var pb := Button.new()
		pb.text = "启用【%s】" % pr[1]
		pb.custom_minimum_size = Vector2(0, 38)
		pb.focus_mode = Control.FOCUS_NONE
		pb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_apply_btn_color(pb, pr[3], pr[4])
		var pid_s: String = pr[0]
		var pname_s: String = pr[1]
		pb.pressed.connect(func():
			PvpSession.apply_classroom_preset(pid_s)
			_rebuild_all_tuning_grids()
			lbl_teacher_status.text = "★ 已启用【%s】！（点右上角重开新局可完整应用开局资源）" % pname_s
			SoundManager.play_other_SFX("points")
		)
		box_v.add_child(pb)

	# 2) 全局经济与波次/双水晶细项调整网格
	global_tuning_grid = GridContainer.new()
	global_tuning_grid.columns = 3 if _is_pve() else 4
	global_tuning_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	global_tuning_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	global_tuning_grid.add_theme_constant_override("h_separation", 14)
	global_tuning_grid.add_theme_constant_override("v_separation", 14)
	page.add_child(global_tuning_grid)

	# 3) 底部 JSON 配置导入导出与恢复出厂栏
	var cfg_bar := PanelContainer.new()
	cfg_bar.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.12, 0.18, 0.98), Color(0.32, 0.46, 0.64), 1, 10, 14, 10))
	page.add_child(cfg_bar)

	var cb_h := HBoxContainer.new()
	cb_h.add_theme_constant_override("separation", 12)
	cfg_bar.add_child(cb_h)

	var lbl_cb := Label.new()
	lbl_cb.text = "◆ 数值方案备份管理（可将调好的课堂平衡方案导出为 JSON 文件保存到 U 盘或其它电脑）："
	lbl_cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_cb.add_theme_font_size_override("font_size", 14)
	lbl_cb.add_theme_color_override("font_color", Color(0.84, 0.92, 1.0))
	cb_h.add_child(lbl_cb)

	var btn_exp := Button.new()
	btn_exp.text = "导出数值配置 (.json)"
	btn_exp.icon = ICO_FOLDER
	btn_exp.custom_minimum_size = Vector2(180, 40)
	btn_exp.focus_mode = Control.FOCUS_NONE
	btn_exp.pressed.connect(func(): file_dialog_export_stats.popup_centered(Vector2i(800, 520)))
	cb_h.add_child(btn_exp)

	var btn_imp := Button.new()
	btn_imp.text = "导入数值配置 (.json)"
	btn_imp.icon = ICO_FOLDER
	btn_imp.custom_minimum_size = Vector2(180, 40)
	btn_imp.focus_mode = Control.FOCUS_NONE
	btn_imp.pressed.connect(func(): file_dialog_import_stats.popup_centered(Vector2i(800, 520)))
	cb_h.add_child(btn_imp)

	var btn_rst_all := Button.new()
	btn_rst_all.text = "全部恢复默认数值"
	btn_rst_all.icon = ICO_REFRESH
	btn_rst_all.custom_minimum_size = Vector2(180, 40)
	btn_rst_all.focus_mode = Control.FOCUS_NONE
	_apply_btn_color(btn_rst_all, Color(0.46, 0.20, 0.20), Color(0.90, 0.42, 0.42))
	btn_rst_all.pressed.connect(func():
		PvpSession.reset_stats_to_default()
		_rebuild_all_tuning_grids()
		lbl_teacher_status.text = "★ 已恢复全部植物、僵尸与水晶的出厂默认数值！"
		SoundManager.play_other_SFX("points")
	)
	cb_h.add_child(btn_rst_all)


# ------------------------------------------------------------------------------
# 老师子页 3 & 4：7种植物 / 7种僵尸宽敞属性卡片页
# ------------------------------------------------------------------------------
func _build_teacher_units_page(cat_key: String) -> void:
	var is_plants := (cat_key == "plants")
	var page := VBoxContainer.new()
	page.visible = false
	page.position = Vector2(18, 80)
	page.size = Vector2(1724, 924)
	page.add_theme_constant_override("separation", 12)
	teacher_panel.add_child(page)
	teacher_pages[cat_key] = page

	var top_bar := PanelContainer.new()
	var ac := Color(0.32, 0.84, 0.50) if is_plants else Color(0.76, 0.46, 1.0)
	top_bar.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.13, 0.19, 0.98), ac.darkened(0.2), 1, 10, 14, 8))
	page.add_child(top_bar)

	var tb_h := HBoxContainer.new()
	tb_h.add_theme_constant_override("separation", 10)
	top_bar.add_child(tb_h)

	var lbl_info := Label.new()
	if is_plants:
		lbl_info.text = "★ 经典植物属性微调（默认展示本关 7 卡，支持展开全部 48 种植物统一调节）" if _is_pve() else "★ 植物方 7 大参战单位属性微调（鼠标点击【-】【+】即时生效，也可直接输入数字回车）"
	elif _is_pve():
		lbl_info.text = "★ 经典 PVE 僵尸数值调整（默认展示本关出怪，支持展开全部 20 种经典僵尸并控制是否参与出怪）"
	else:
		lbl_info.text = "★ 僵尸方 7 大参战单位属性微调（含路障/铁桶/报纸护甲、小丑早爆率、巨人与小鬼血量）"
	lbl_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_info.add_theme_font_size_override("font_size", 15)
	lbl_info.add_theme_color_override("font_color", ac.lightened(0.30))
	tb_h.add_child(lbl_info)

	if is_plants and _is_pve():
		_btn_toggle_all_plants = Button.new()
		_btn_toggle_all_plants.text = "展开全部48种植物"
		_btn_toggle_all_plants.icon = ICO_SLIDERS
		_btn_toggle_all_plants.custom_minimum_size = Vector2(180, 36)
		_btn_toggle_all_plants.focus_mode = Control.FOCUS_NONE
		_btn_toggle_all_plants.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_apply_btn_color(_btn_toggle_all_plants, Color(0.16, 0.36, 0.56), Color(0.46, 0.78, 1.0))
		_btn_toggle_all_plants.pressed.connect(func():
			_teacher_show_all_plants = not _teacher_show_all_plants
			_btn_toggle_all_plants.text = "仅看本关7种植物" if _teacher_show_all_plants else "展开全部48种植物"
			_rebuild_all_tuning_grids()
			SoundManager.play_other_SFX("tap")
		)
		tb_h.add_child(_btn_toggle_all_plants)

	if not is_plants and _is_pve():
		_btn_toggle_all_zombies = Button.new()
		_btn_toggle_all_zombies.text = "展开全部20种僵尸"
		_btn_toggle_all_zombies.icon = ICO_SLIDERS
		_btn_toggle_all_zombies.custom_minimum_size = Vector2(180, 36)
		_btn_toggle_all_zombies.focus_mode = Control.FOCUS_NONE
		_btn_toggle_all_zombies.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_apply_btn_color(_btn_toggle_all_zombies, Color(0.34, 0.20, 0.52), Color(0.76, 0.52, 1.0))
		_btn_toggle_all_zombies.pressed.connect(func():
			_teacher_show_all_zombies = not _teacher_show_all_zombies
			_btn_toggle_all_zombies.text = "仅看本关僵尸" if _teacher_show_all_zombies else "展开全部20种僵尸"
			_rebuild_all_tuning_grids()
			SoundManager.play_other_SFX("tap")
		)
		tb_h.add_child(_btn_toggle_all_zombies)

		var btn_all_spawn := Button.new()
		btn_all_spawn.text = "全部僵尸参与出怪"
		btn_all_spawn.icon = ICO_CHECK
		btn_all_spawn.custom_minimum_size = Vector2(186, 36)
		btn_all_spawn.focus_mode = Control.FOCUS_NONE
		_apply_btn_color(btn_all_spawn, Color(0.16, 0.48, 0.28), Color(0.42, 0.92, 0.56))
		btn_all_spawn.pressed.connect(func():
			for k in PvpSession.cfg["zombies"].keys():
				PvpSession.cfg["zombies"][k]["pve_enabled"] = true
			PvpSession.save_stats()
			_rebuild_all_tuning_grids()
			lbl_teacher_status.text = "★ 已启用全部 20 种经典僵尸参与关卡自然出怪！"
			SoundManager.play_other_SFX("points")
		)
		tb_h.add_child(btn_all_spawn)

		var btn_basic_spawn := Button.new()
		btn_basic_spawn.text = "仅出普通/路障/铁桶"
		btn_basic_spawn.icon = ICO_SLIDERS
		btn_basic_spawn.custom_minimum_size = Vector2(186, 36)
		btn_basic_spawn.focus_mode = Control.FOCUS_NONE
		btn_basic_spawn.pressed.connect(func():
			for k in PvpSession.cfg["zombies"].keys():
				PvpSession.cfg["zombies"][k]["pve_enabled"] = (str(k) in ["1", "3", "5"])
			PvpSession.save_stats()
			_rebuild_all_tuning_grids()
			lbl_teacher_status.text = "★ 已切换为入门出怪池（仅普通/路障/铁桶僵尸）！"
			SoundManager.play_other_SFX("tap")
		)
		tb_h.add_child(btn_basic_spawn)
	else:
		var btn_unlock_all := Button.new()
		btn_unlock_all.text = "本阵营全部设为【开局已解锁】"
		btn_unlock_all.icon = ICO_CHECK
		btn_unlock_all.custom_minimum_size = Vector2(230, 36)
		btn_unlock_all.focus_mode = Control.FOCUS_NONE
		_apply_btn_color(btn_unlock_all, Color(0.16, 0.48, 0.28), Color(0.42, 0.92, 0.56))
		btn_unlock_all.pressed.connect(func():
			for k in PvpSession.cfg[cat_key].keys():
				PvpSession.cfg[cat_key][k]["start_unlocked"] = true
			PvpSession.save_stats()
			_rebuild_all_tuning_grids()
			lbl_teacher_status.text = "★ 已将该阵营 7 张卡牌全部设为开局解锁！"
			SoundManager.play_other_SFX("points")
		)
		tb_h.add_child(btn_unlock_all)

		var btn_lock_all := Button.new()
		btn_lock_all.text = "本阵营全部设为【需答题解锁】"
		btn_lock_all.icon = ICO_LOCK
		btn_lock_all.custom_minimum_size = Vector2(230, 36)
		btn_lock_all.focus_mode = Control.FOCUS_NONE
		btn_lock_all.pressed.connect(func():
			for k in PvpSession.cfg[cat_key].keys():
				PvpSession.cfg[cat_key][k]["start_unlocked"] = false
			PvpSession.save_stats()
			_rebuild_all_tuning_grids()
			lbl_teacher_status.text = "★ 已恢复为标准答题解锁模式（重开新局生效）！"
			SoundManager.play_other_SFX("tap")
		)
		tb_h.add_child(btn_lock_all)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)

	if is_plants:
		plants_tuning_grid = grid
	else:
		zombies_tuning_grid = grid


func _rebuild_all_tuning_grids() -> void:
	_is_rebuilding_tuning = true

	if is_instance_valid(plants_tuning_grid):
		for ch in plants_tuning_grid.get_children():
			ch.queue_free()
		var p_fields := {
			1: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["damage", "豌豆伤害", 1, 2000, 1], ["attack_cd", "射击间隔", 0.3, 10, 0.1], ["unlock_questions", "解锁题数", 1, 10, 1]],
			23: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["fire_damage", "火球伤害", 1, 2000, 2], ["unlock_questions", "解锁题数", 1, 10, 1]],
			6: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["damage", "冰豆伤害", 1, 2000, 1], ["attack_cd", "射击间隔", 0.3, 10, 0.1], ["unlock_questions", "解锁题数", 1, 10, 1]],
			35: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["damage", "玉米粒伤", 1, 2000, 1], ["butter_damage", "黄油伤害", 1, 2000, 2], ["butter_chance", "黄油概率", 0.0, 1.0, 0.05], ["butter_stun_sec", "定身秒数", 0.5, 20.0, 0.5], ["attack_cd", "投掷间隔", 0.3, 10, 0.1]],
			18: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["damage", "压扁伤害", 50, 20000, 50], ["unlock_questions", "解锁题数", 1, 10, 1]],
			4: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "坚果血量", 100, 50000, 100], ["unlock_questions", "解锁题数", 1, 10, 1]],
			40: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["damage", "西瓜主伤", 5, 5000, 5], ["splash_damage", "溅射总伤", 0, 5000, 5], ["attack_cd", "投掷间隔", 0.3, 10, 0.1]],
		}
		var plant_ids: Array[int] = []
		if _is_pve():
			plant_ids = PveLevels.ALL_PLANT_ORDER.duplicate() if _teacher_show_all_plants else game.active_plant_deck.duplicate()
		else:
			plant_ids = PvpSession.PLANT_ORDER.duplicate()
		for pid in plant_ids:
			var dict_ref: Dictionary = PvpSession.cfg["plants"].get(str(pid), {})
			if dict_ref.is_empty():
				continue
			var fields: Array = p_fields.get(pid, [])
			if fields.is_empty():
				fields = [
					["cost", "阳光消耗", 0, 2000, 5],
					["cooldown", "冷却秒数", 0.5, 60, 0.5],
					["hp", "植物血量", 20, 20000, 10],
				]
				if dict_ref.has("damage"):
					fields.append(["damage", "攻击伤害", 1, 5000, 2])
				if dict_ref.has("attack_cd"):
					fields.append(["attack_cd", "攻击间隔", 0.3, 10, 0.1])
				fields.append(["unlock_questions", "解锁题数", 1, 10, 1])
			var role_str := str(dict_ref.get("role", PLANT_ROLES.get(pid, "经典植物")))
			plants_tuning_grid.add_child(_create_unit_tuning_card("plant", pid, dict_ref, role_str, fields, Color(0.24, 0.72, 0.40)))

	if is_instance_valid(zombies_tuning_grid):
		for ch in zombies_tuning_grid.get_children():
			ch.queue_free()
		var z_fields := {}
		if _is_pve():
			z_fields = {
				1: [["hp", "本体血量", 20, 20000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["bite_dps", "啃咬秒伤", 10, 2000, 10]],
				3: [["hp", "本体血量", 20, 20000, 10], ["armor_hp", "路障护甲", 0, 20000, 20], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["bite_dps", "啃咬秒伤", 10, 2000, 10]],
				5: [["hp", "本体血量", 20, 20000, 10], ["armor_hp", "铁桶护甲", 0, 30000, 50], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["bite_dps", "啃咬秒伤", 10, 2000, 10]],
				4: [["hp", "本体血量", 20, 20000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["bite_dps", "啃咬秒伤", 10, 2000, 10]],
				16: [["hp", "本体血量", 20, 20000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["early_prob", "早爆率%", 0, 100, 5]],
				6: [["hp", "本体血量", 20, 20000, 10], ["armor_hp", "报纸护甲", 0, 10000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["bite_dps", "啃咬秒伤", 10, 2000, 10]],
				24: [["hp", "巨人血量", 100, 50000, 100], ["imp_hp", "小鬼血量", 20, 5000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1]],
			}
		else:
			z_fields = {
				1: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["bite_dps", "啃咬秒伤", 10, 2000, 10], ["crystal_dmg", "水晶单伤", 5, 2000, 5], ["unlock_questions", "解锁题数", 1, 10, 1]],
				3: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["armor_hp", "路障护甲", 0, 20000, 20], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["crystal_dmg", "水晶单伤", 5, 2000, 5], ["unlock_questions", "解锁题数", 1, 10, 1]],
				5: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["armor_hp", "铁桶护甲", 0, 30000, 50], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["crystal_dmg", "水晶单伤", 5, 2000, 5], ["unlock_questions", "解锁题数", 1, 10, 1]],
				4: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["bite_dps", "啃咬秒伤", 10, 2000, 10], ["crystal_dmg", "水晶单伤", 5, 2000, 5], ["unlock_questions", "解锁题数", 1, 10, 1]],
				16: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["early_prob", "早爆率%", 0, 100, 5], ["crystal_dmg", "炸水晶伤", 10, 5000, 20], ["unlock_questions", "解锁题数", 1, 10, 1]],
				6: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["armor_hp", "报纸护甲", 0, 10000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["crystal_dmg", "水晶单伤", 5, 2000, 5], ["unlock_questions", "解锁题数", 1, 10, 1]],
				24: [["cost", "大脑消耗", 0, 3000, 10], ["cooldown", "冷却秒数", 0.5, 90, 0.5], ["hp", "巨人血量", 100, 50000, 100], ["imp_hp", "小鬼血量", 20, 5000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["crystal_dmg", "砸水晶伤", 20, 5000, 20], ["unlock_questions", "解锁题数", 1, 10, 1]],
			}
		var zombie_ids: Array[int] = []
		if _is_pve():
			if _teacher_show_all_zombies:
				zombie_ids = PveLevels.ALL_ZOMBIE_ORDER.duplicate()
			else:
				for lz in game.current_level.get("zombies", PvpSession.ZOMBIE_ORDER):
					var iz := int(lz)
					if not zombie_ids.has(iz):
						zombie_ids.append(iz)
		else:
			zombie_ids = PvpSession.ZOMBIE_ORDER.duplicate()
		for zid in zombie_ids:
			var dict_ref: Dictionary = PvpSession.cfg["zombies"].get(str(zid), {})
			if dict_ref.is_empty():
				continue
			var fields: Array = z_fields.get(zid, [])
			if fields.is_empty():
				fields = [["hp", "本体血量", 20, 50000, 10]]
				if int(dict_ref.get("armor_slot", 0)) > 0:
					fields.append(["armor_hp", "护甲耐久", 0, 30000, 20])
				fields.append(["speed_scale", "移速倍率", 0.2, 4.0, 0.1])
				fields.append(["bite_dps", "啃咬秒伤", 10, 2000, 10])
			var role_str := str(dict_ref.get("role", ZOMBIE_ROLES.get(zid, "经典僵尸")))
			zombies_tuning_grid.add_child(_create_unit_tuning_card("zombie", zid, dict_ref, role_str, fields, Color(0.70, 0.40, 0.96)))

	if is_instance_valid(global_tuning_grid):
		for ch in global_tuning_grid.get_children():
			ch.queue_free()
		var g_ref: Dictionary = PvpSession.cfg["global"]
		var groups := []
		if _is_pve():
			groups = [
				["◆ 经典波次与防线配置", [
					["pve_max_waves", "总波次(0=按原版关卡)", 0, 50, 10],
					["pve_zombie_multy", "僵尸出怪倍率", 1, 5, 1],
					["pve_first_wave_delay", "首波进场延迟(秒)", 2.0, 40.0, 1.0],
				], true, false],
				["◆ 植物方阳光经济", [
					["initial_sun", "开局初始阳光", 0, 9999, 25],
					["sun_regen_amount", "每次恢复阳光", 0, 500, 5],
					["sun_regen_sec", "恢复间隔秒数", 0.5, 60.0, 0.5],
				], false, false],
				["◆ 课堂答题与调速配置", [
					["unlock_gift_res", "解锁赠礼阳光", 0, 1000, 5],
					["quiz_bonus_sun", "满卡答对奖阳光", 0, 1000, 5],
					["quiz_time_scale", "答题时游戏速度(0=暂停)", 0.0, 2.0, 0.05],
				], false, true],
			]
		else:
			groups = [
				["◆ 基地双水晶配置", [
					["plant_crystal_max_hp", "植物水晶总血量", 100, 50000, 100],
					["zombie_crystal_max_hp", "僵尸水晶总血量", 100, 50000, 100],
					["bullet_to_crystal_mult", "植物打水晶倍率", 0.1, 10.0, 0.1],
				], false, false],
				["◆ 植物方阳光经济", [
					["initial_sun", "开局初始阳光", 0, 9999, 25],
					["sun_regen_amount", "每次恢复阳光", 0, 500, 5],
					["sun_regen_sec", "恢复间隔秒数", 0.5, 60.0, 0.5],
				], false, false],
				["◆ 僵尸方大脑经济", [
					["initial_brain", "开局初始大脑", 0, 9999, 25],
					["brain_regen_amount", "每次恢复大脑", 0, 500, 5],
					["brain_regen_sec", "恢复间隔秒数", 0.5, 60.0, 0.5],
				], false, false],
				["◆ 课堂答题与调速配置", [
					["unlock_gift_res", "解锁赠礼资源", 0, 1000, 5],
					["quiz_bonus_sun", "满卡答对奖阳光", 0, 1000, 5],
					["quiz_bonus_brain", "满卡答对奖大脑", 0, 1000, 5],
					["quiz_time_scale", "答题时游戏速度(0=暂停)", 0.0, 2.0, 0.05],
				], false, true],
			]
		for grp in groups:
			global_tuning_grid.add_child(_create_global_tuning_card(str(grp[0]), g_ref, grp[1], bool(grp[2]), bool(grp[3])))

	_is_rebuilding_tuning = false


func _create_unit_tuning_card(side: String, cid: int, dict_ref: Dictionary, role_txt: String, fields: Array, border_col: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.custom_minimum_size = Vector2(415, 0)
	pc.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.13, 0.98), border_col.darkened(0.18), 1, 10, 12, 10))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	pc.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	v.add_child(top)

	var mini_holder := Control.new()
	mini_holder.custom_minimum_size = Vector2(42, 58)
	top.add_child(mini_holder)
	var mini_card := _instantiate_native_seed_card(side, cid)
	if mini_card != null:
		mini_card.scale = Vector2(0.82, 0.82)
		mini_holder.add_child(mini_card)
		_style_embedded_card_when_ready(mini_card, side, false, 0)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.alignment = BoxContainer.ALIGNMENT_CENTER
	title_col.add_theme_constant_override("separation", 2)
	top.add_child(title_col)

	var lbl_n := Label.new()
	lbl_n.text = str(dict_ref.get("name", ""))
	lbl_n.add_theme_font_size_override("font_size", 16)
	lbl_n.add_theme_color_override("font_color", border_col.lightened(0.35))
	title_col.add_child(lbl_n)

	var lbl_role := Label.new()
	lbl_role.text = "定位：" + role_txt
	lbl_role.add_theme_font_size_override("font_size", 12)
	lbl_role.add_theme_color_override("font_color", Color(0.70, 0.80, 0.92))
	title_col.add_child(lbl_role)

	var cb := CheckBox.new()
	if side == "zombie" and _is_pve():
		cb.text = "参与出怪"
		cb.button_pressed = bool(dict_ref.get("pve_enabled", true))
		cb.focus_mode = Control.FOCUS_NONE
		cb.add_theme_font_size_override("font_size", 12)
		cb.toggled.connect(func(pressed: bool):
			if _is_rebuilding_tuning:
				return
			dict_ref["pve_enabled"] = pressed
			PvpSession.save_stats()
			lbl_teacher_status.text = "★ 已更新【%s】自然出怪开关（下一波立即生效）" % dict_ref.get("name", "")
		)
	else:
		cb.text = "开局解锁"
		cb.button_pressed = bool(dict_ref.get("start_unlocked", false))
		cb.focus_mode = Control.FOCUS_NONE
		cb.add_theme_font_size_override("font_size", 12)
		cb.toggled.connect(func(pressed: bool):
			if _is_rebuilding_tuning:
				return
			dict_ref["start_unlocked"] = pressed
			PvpSession.save_stats()
			lbl_teacher_status.text = "★ 已更新【%s】开局解锁设置" % dict_ref.get("name", "")
		)
	top.add_child(cb)

	var btn_rst := Button.new()
	btn_rst.text = "重置"
	btn_rst.custom_minimum_size = Vector2(54, 30)
	btn_rst.focus_mode = Control.FOCUS_NONE
	btn_rst.add_theme_font_size_override("font_size", 12)
	var cat_key := "plants" if side == "plant" else "zombies"
	btn_rst.pressed.connect(func():
		PvpSession.reset_single_unit(cat_key, str(cid))
		_rebuild_all_tuning_grids()
		lbl_teacher_status.text = "★ 已重置【%s】默认属性" % dict_ref.get("name", "")
	)
	top.add_child(btn_rst)

	var lbl_desc := Label.new()
	lbl_desc.text = str(dict_ref.get("desc", ""))
	lbl_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_desc.add_theme_font_size_override("font_size", 11)
	lbl_desc.add_theme_color_override("font_color", Color(0.64, 0.74, 0.86))
	v.add_child(lbl_desc)

	var fg := VBoxContainer.new()
	fg.add_theme_constant_override("separation", 6)
	v.add_child(fg)

	for f in fields:
		fg.add_child(_create_spin_field(dict_ref, str(f[0]), str(f[1]), float(f[2]), float(f[3]), float(f[4])))

	return pc


func _create_global_tuning_card(title: String, dict_ref: Dictionary, fields: Array, include_mower_toggle: bool = false, include_quiz_speed_presets: bool = false) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.custom_minimum_size = Vector2(415, 0)
	pc.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.13, 0.98), Color(0.38, 0.68, 0.96), 1, 10, 14, 12))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pc.add_child(v)

	var lbl := Label.new()
	lbl.text = title
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	v.add_child(lbl)

	for f in fields:
		v.add_child(_create_spin_field(dict_ref, str(f[0]), str(f[1]), float(f[2]), float(f[3]), float(f[4])))

	if include_mower_toggle:
		var cb_m := CheckBox.new()
		cb_m.text = "启用经典小推车防线（前院/屋顶5行 · 泳池6行，重开生效）"
		cb_m.button_pressed = bool(dict_ref.get("pve_enable_lawnmowers", true))
		cb_m.focus_mode = Control.FOCUS_NONE
		cb_m.add_theme_font_size_override("font_size", 13)
		cb_m.toggled.connect(func(pressed: bool):
			if _is_rebuilding_tuning:
				return
			dict_ref["pve_enable_lawnmowers"] = pressed
			PvpSession.save_stats()
			lbl_teacher_status.text = "★ 已%s经典小推车防线（点右上角重开生效）" % ("启用" if pressed else "关闭")
		)
		v.add_child(cb_m)

	if include_quiz_speed_presets:
		var qsp_lbl := Label.new()
		qsp_lbl.text = "答题时速度快捷档位（鼠标移入答题区或聚焦答题框自动生效）："
		qsp_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		qsp_lbl.add_theme_font_size_override("font_size", 12)
		qsp_lbl.add_theme_color_override("font_color", Color(0.72, 0.88, 0.98))
		v.add_child(qsp_lbl)

		var qsp_row := HBoxContainer.new()
		qsp_row.add_theme_constant_override("separation", 5)
		v.add_child(qsp_row)
		var cur_qs := float(dict_ref.get("quiz_time_scale", 0.5))
		var q_presets := [
			[0.0, "暂停0x"],
			[0.25, "0.25x"],
			[0.5, "0.5x"],
			[0.75, "0.75x"],
			[1.0, "原速1x"],
		]
		for qp in q_presets:
			var qb := Button.new()
			qb.text = str(qp[1])
			qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			qb.custom_minimum_size = Vector2(0, 32)
			qb.focus_mode = Control.FOCUS_NONE
			qb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			qb.add_theme_font_size_override("font_size", 12)
			var qv: float = float(qp[0])
			if absf(cur_qs - qv) < 0.02:
				_apply_btn_color(qb, Color(0.14, 0.46, 0.56), Color(0.46, 0.92, 1.0))
			else:
				_apply_btn_color(qb, Color(0.14, 0.20, 0.28), Color(0.32, 0.44, 0.58))
			qb.pressed.connect(func():
				PvpSession.set_quiz_time_scale(qv)
				_rebuild_all_tuning_grids()
				lbl_teacher_status.text = "★ 已设置答题时游戏速度为【%s】" % PvpSession.format_quiz_speed_label(qv)
				SoundManager.play_other_SFX("tap")
			)
			qsp_row.add_child(qb)

	return pc


func _create_spin_field(dict_ref: Dictionary, field_key: String, label_txt: String, min_v: float, max_v: float, step_v: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 6)

	var lbl := Label.new()
	lbl.text = label_txt
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(0.86, 0.92, 0.98))
	row.add_child(lbl)

	var is_int := (step_v >= 1.0)
	var cur_val := float(dict_ref.get(field_key, min_v))

	var btn_dec := Button.new()
	btn_dec.text = "-"
	btn_dec.custom_minimum_size = Vector2(34, 32)
	btn_dec.focus_mode = Control.FOCUS_NONE
	btn_dec.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_dec.add_theme_font_size_override("font_size", 16)
	_apply_btn_color(btn_dec, Color(0.30, 0.18, 0.22), Color(0.68, 0.40, 0.48))
	row.add_child(btn_dec)

	var val_box := LineEdit.new()
	val_box.custom_minimum_size = Vector2(78, 32)
	val_box.alignment = HORIZONTAL_ALIGNMENT_CENTER
	val_box.add_theme_font_size_override("font_size", 14)
	val_box.text = str(roundi(cur_val)) if is_int else ("%.2f" % cur_val).trim_suffix("0").trim_suffix(".")
	row.add_child(val_box)

	var btn_inc := Button.new()
	btn_inc.text = "+"
	btn_inc.custom_minimum_size = Vector2(34, 32)
	btn_inc.focus_mode = Control.FOCUS_NONE
	btn_inc.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_inc.add_theme_font_size_override("font_size", 16)
	_apply_btn_color(btn_inc, Color(0.16, 0.38, 0.26), Color(0.40, 0.82, 0.58))
	row.add_child(btn_inc)

	var apply_val := func(new_raw: float):
		var clamped := clampf(new_raw, min_v, max_v)
		var final_v = int(roundi(clamped)) if is_int else snappedf(clamped, 0.01)
		dict_ref[field_key] = final_v
		val_box.text = str(final_v)
		if not _is_rebuilding_tuning:
			PvpSession.save_stats()
			lbl_teacher_status.text = "★ 已调整【%s = %s】" % [label_txt, str(final_v)]
			SoundManager.play_other_SFX("tap")

	btn_dec.pressed.connect(func(): apply_val.call(float(dict_ref.get(field_key, min_v)) - step_v))
	btn_inc.pressed.connect(func(): apply_val.call(float(dict_ref.get(field_key, min_v)) + step_v))
	val_box.text_submitted.connect(func(txt: String):
		if txt.is_valid_float():
			apply_val.call(txt.to_float())
			_release_text_focus()
		else:
			val_box.text = str(dict_ref.get(field_key, min_v))
	)
	return row


# ==============================================================================
# 规则指南弹窗 + 胜负结算弹窗 + 本地文件选择器
# ==============================================================================
func _build_modals_and_dialogs() -> void:
	# 1) 课堂规则与操作指南弹窗
	guide_modal = ColorRect.new()
	guide_modal.visible = false
	guide_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	guide_modal.color = Color(0, 0, 0, 0.74)
	ui_root.add_child(guide_modal)

	var gm_box := PanelContainer.new()
	gm_box.position = Vector2(410, 140)
	gm_box.size = Vector2(940, 700)
	gm_box.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.12, 0.18, 0.99), Color(0.95, 0.78, 0.30), 2, 14, 24, 20))
	guide_modal.add_child(gm_box)

	var gm_v := VBoxContainer.new()
	gm_v.add_theme_constant_override("separation", 14)
	gm_box.add_child(gm_v)

	var gm_head := HBoxContainer.new()
	gm_v.add_child(gm_head)
	var gm_title := Label.new()
	gm_title.text = "★ 植物大战僵尸 · 课堂答题 PVE 经典版玩法指南" if _is_pve() else "★ 植物大战僵尸 · 课堂双人 PVP 玩法与双面板指南"
	gm_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gm_title.add_theme_font_size_override("font_size", 21)
	gm_title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	gm_head.add_child(gm_title)

	var btn_close_gm := Button.new()
	btn_close_gm.text = "我知道了"
	btn_close_gm.icon = ICO_CHECK
	btn_close_gm.custom_minimum_size = Vector2(118, 38)
	_apply_btn_color(btn_close_gm, Color(0.16, 0.52, 0.28), Color(0.42, 0.92, 0.56))
	btn_close_gm.pressed.connect(func(): guide_modal.visible = false)
	gm_head.add_child(btn_close_gm)

	var gm_body := Label.new()
	gm_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gm_body.add_theme_font_size_override("font_size", 15)
	gm_body.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
	if _is_pve():
		gm_body.text = """【一、经典 PVE 冒险闯关（全 5 大关 50 关完整收录）】
1. 完整 50 关冒险地图（点顶栏绿色【冒险选关】任意切换）：
   · 第1大关 1-1~1-10 前院白天（5行草坪） · 第2大关 2-1~2-10 前院黑夜（墓碑夜战）
   · 第3大关 3-1~3-10 后院泳池（6行水陆+睡莲） · 第4大关 4-1~4-10 黑夜浓雾（4-10雷雨夜）
   · 第5大关 5-1~5-10 屋顶决战（5行斜面花盆 + 5-10 终极僵王博士 Boss 战！）
2. 全 48 种植物自由选卡：在【冒险选关】弹窗中可点【自由选卡(48选7)】，任选全部 48 种经典植物（含 8 张紫卡升级植物）组合出战；也支持直接使用每关推荐 7 卡阵容！
3. 答题解锁植物（模式 A）：每关 7 张植物卡默认锁定，左侧答对 1 题永久解锁目标卡；全解锁后答对直接领额外阳光！向日葵/阳光菇/双子向日葵产出的阳光自动入账。
4. 答题时游戏速度可调：顶栏【答题:0.5x】支持循环切换（暂停0x / 0.25x / 0.5x / 0.75x / 原速1x，老师面板可精调 0.0~2.0），移入答题区自动减速/暂停，移回草坪立即恢复。
5. 丝滑纯鼠标操作：点顶部植物卡（或按住拖拽）→ 点击草坪合法格子种植（泳池需睡莲、屋顶需花盆）；右键随时取消。

【二、老师调试与题库面板（点击右上角金色按钮进入）】
1. 题库增删改查：随时新增/修改题目、切换 5 大学科题库、开启【全题四选一】或导入导出 TXT/CSV/JSON。
2. 全 48 植物 & 全 20 经典僵尸数值调整：默认显示本关阵容，一键展开全部 48 种植物与 20 种僵尸，支持实时微调费用/血量/护甲/移速/波次倍率！"""
	else:
		gm_body.text = """【一、学生对战面板（纯净课堂对战视图）】
1. 双方水晶胜负：植物方守护左侧【植物生命水晶】，僵尸方守护右侧【僵尸暗影水晶】，先击碎对方水晶者获胜！
2. 僵尸肉身挡弹：植物常态向右射击；若该行有僵尸推进，僵尸会替水晶挡下子弹；若该行无僵尸阻挡，子弹将直击僵尸水晶！
3. 异题答题开卡：开局双方卡牌默认锁定，左右双方同时抽取不同题目，每答对 1 题永久解锁目标卡牌（点击其它锁卡可切换目标）。
4. 答题时游戏速度可调：顶栏设有【答题:0.5x】快捷档位（支持 暂停0x / 0.25x / 0.5x / 0.75x / 原速1x，并在老师调试面板支持 0.0~2.0 精细调节）；鼠标移入任一侧答题区或聚焦答题框时自动生效，移回草坪立即恢复常态倍速！
5. 丝滑鼠标放置（支持【点击放置】与【按住拖拽放置】两种手感）：
   · 种植物：点顶部已解锁植物卡 → 点击草坪左半场第 1~5 列绿色格子即可种植；点【铲子】再点植物可铲除。
   · 放僵尸：点顶部已解锁僵尸卡 → 鼠标移到草坪任意一行即可选中整行，点击该行任意位置即在该行最后一格（第9格）出怪！
   · 取消选中：鼠标右键点击任意处，或点击草坪下方【放下卡牌/铲子】按钮。

【二、老师调试与题库面板（点击右上角金色按钮进入）】
1. 进入老师面板时后台对局会自动暂停，点击【返回学生对战】即可无缝恢复对局。
2. 题库增删改查：可随时添加新题、逐条修改现有题目与答案、定向发题、一键切换 5 大学科预设，或导入导出 TXT/CSV/JSON 题库。
3. 数值与模式调试：一键切换【标准局 / 闪电局 / 拉锯局 / 全卡解锁体验局】，并支持鼠标微调全部植物、僵尸、双水晶与经济数值！"""
	gm_v.add_child(gm_body)

	# 2) 游戏胜负结算弹窗
	gameover_modal = ColorRect.new()
	gameover_modal.visible = false
	gameover_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	gameover_modal.color = Color(0, 0, 0, 0.72)
	ui_root.add_child(gameover_modal)

	var go_box := PanelContainer.new()
	go_box.position = Vector2(490, 230)
	go_box.size = Vector2(780, 440)
	go_box.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.12, 0.19, 0.98), Color(1.0, 0.85, 0.28), 3, 18, 28, 24))
	gameover_modal.add_child(go_box)

	var go_v := VBoxContainer.new()
	go_v.alignment = BoxContainer.ALIGNMENT_CENTER
	go_v.add_theme_constant_override("separation", 14)
	go_box.add_child(go_v)

	var trophy_stage := Control.new()
	trophy_stage.custom_minimum_size = Vector2(140, 130)
	trophy_stage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go_v.add_child(trophy_stage)

	award_rays_rect = TextureRect.new()
	award_rays_rect.texture = TEX_AWARD_RAYS
	award_rays_rect.position = Vector2(-5, -10)
	award_rays_rect.size = Vector2(150, 150)
	award_rays_rect.pivot_offset = Vector2(75, 75)
	award_rays_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	award_rays_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	award_rays_rect.modulate = Color(1.0, 0.95, 0.65, 0.85)
	trophy_stage.add_child(award_rays_rect)

	var trophy_img := TextureRect.new()
	trophy_img.texture = TEX_TROPHY
	trophy_img.position = Vector2(25, 16)
	trophy_img.size = Vector2(90, 98)
	trophy_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	trophy_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	trophy_stage.add_child(trophy_img)

	lbl_winner_title = Label.new()
	lbl_winner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_winner_title.add_theme_font_size_override("font_size", 28)
	go_v.add_child(lbl_winner_title)

	lbl_winner_summary = Label.new()
	lbl_winner_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_winner_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_winner_summary.add_theme_font_size_override("font_size", 16)
	lbl_winner_summary.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0))
	go_v.add_child(lbl_winner_summary)

	var go_btns := HBoxContainer.new()
	go_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	go_btns.add_theme_constant_override("separation", 12)
	go_v.add_child(go_btns)

	if _is_pve():
		btn_gameover_next = Button.new()
		btn_gameover_next.text = "▶ 进入下一关"
		btn_gameover_next.icon = ICO_PLAY
		btn_gameover_next.custom_minimum_size = Vector2(210, 50)
		btn_gameover_next.focus_mode = Control.FOCUS_NONE
		btn_gameover_next.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_apply_btn_color(btn_gameover_next, Color(0.14, 0.56, 0.28), Color(0.45, 0.98, 0.60))
		btn_gameover_next.add_theme_font_size_override("font_size", 18)
		btn_gameover_next.pressed.connect(func():
			var next_id := PveLevels.get_next_level_id(str(game.current_level.get("id", "1-1")))
			if not next_id.is_empty():
				game.load_pve_level(next_id, true)
		)
		go_btns.add_child(btn_gameover_next)

		var btn_again := Button.new()
		btn_again.text = "重玩本关"
		btn_again.icon = ICO_REFRESH
		btn_again.custom_minimum_size = Vector2(150, 50)
		btn_again.focus_mode = Control.FOCUS_NONE
		btn_again.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_apply_btn_color(btn_again, Color(0.24, 0.38, 0.56), Color(0.56, 0.80, 1.0))
		btn_again.add_theme_font_size_override("font_size", 17)
		btn_again.pressed.connect(func(): game.restart_pvp_match())
		go_btns.add_child(btn_again)

		btn_gameover_levels = Button.new()
		btn_gameover_levels.text = "冒险选关(50关)"
		btn_gameover_levels.icon = ICO_FOLDER
		btn_gameover_levels.custom_minimum_size = Vector2(180, 50)
		btn_gameover_levels.focus_mode = Control.FOCUS_NONE
		btn_gameover_levels.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_apply_btn_color(btn_gameover_levels, Color(0.46, 0.30, 0.12), Color(1.0, 0.80, 0.30))
		btn_gameover_levels.add_theme_font_size_override("font_size", 17)
		btn_gameover_levels.pressed.connect(func():
			gameover_modal.visible = false
			open_level_select_modal()
		)
		go_btns.add_child(btn_gameover_levels)

		var btn_go_home := Button.new()
		btn_go_home.text = "主菜单"
		btn_go_home.custom_minimum_size = Vector2(102, 50)
		btn_go_home.focus_mode = Control.FOCUS_NONE
		btn_go_home.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_apply_btn_color(btn_go_home, Color(0.22, 0.28, 0.40), Color(0.52, 0.70, 0.94))
		btn_go_home.add_theme_font_size_override("font_size", 16)
		btn_go_home.pressed.connect(func(): game.go_to_main_menu())
		go_btns.add_child(btn_go_home)
	else:
		var btn_again := Button.new()
		btn_again.text = "再战一局（重新随机发题）"
		btn_again.icon = ICO_REFRESH
		btn_again.custom_minimum_size = Vector2(280, 50)
		btn_again.focus_mode = Control.FOCUS_NONE
		btn_again.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_apply_btn_color(btn_again, Color(0.16, 0.56, 0.30), Color(0.45, 0.96, 0.58))
		btn_again.add_theme_font_size_override("font_size", 19)
		btn_again.pressed.connect(func(): game.restart_pvp_match())
		go_btns.add_child(btn_again)

		var btn_go_home := Button.new()
		btn_go_home.text = "返回主菜单"
		btn_go_home.custom_minimum_size = Vector2(140, 50)
		btn_go_home.focus_mode = Control.FOCUS_NONE
		btn_go_home.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_apply_btn_color(btn_go_home, Color(0.22, 0.28, 0.40), Color(0.52, 0.70, 0.94))
		btn_go_home.add_theme_font_size_override("font_size", 17)
		btn_go_home.pressed.connect(func(): game.go_to_main_menu())
		go_btns.add_child(btn_go_home)

	# 3) 本地文件选择器
	file_dialog_bank = FileDialog.new()
	file_dialog_bank.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog_bank.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog_bank.use_native_dialog = true
	file_dialog_bank.filters = PackedStringArray(["*.txt,*.csv,*.tsv,*.json ; 题库文件 (TXT/CSV/JSON)"])
	file_dialog_bank.file_selected.connect(func(path: String):
		var content := PvpSession.read_text_file_auto_encoding(path)
		var parsed := PvpSession.parse_bank_text(content)
		if parsed.size() >= 2:
			PvpSession.set_question_bank(parsed)
			_populate_bank_editor()
			lbl_teacher_status.text = "★ 成功从文件导入 %d 道题目！" % parsed.size()
			SoundManager.play_other_SFX("points")
		else:
			lbl_teacher_status.text = "文件中有效题目不足 2 道，请检查分隔符格式"
			SoundManager.play_other_SFX("buzzer")
	)
	add_child(file_dialog_bank)

	file_dialog_export_bank = FileDialog.new()
	file_dialog_export_bank.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dialog_export_bank.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog_export_bank.use_native_dialog = true
	file_dialog_export_bank.current_file = "pvz_classroom_questions.csv"
	file_dialog_export_bank.filters = PackedStringArray(["*.csv ; CSV 题库表格", "*.txt ; TXT 文本题库"])
	file_dialog_export_bank.file_selected.connect(func(path: String):
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			var lines := PackedStringArray(["题目,答案"])
			for it in PvpSession.bank:
				var q_s := str(it.get("q", "")).replace("\"", "\"\"")
				var a_s := str(it.get("a", "")).replace("\"", "\"\"")
				if path.ends_with(".txt"):
					lines.append("%s|%s" % [it.get("q", ""), it.get("a", "")])
				else:
					lines.append("\"%s\",\"%s\"" % [q_s, a_s])
			if path.ends_with(".txt"):
				lines.remove_at(0)
			# Store UTF-8 with BOM so Windows Excel opens Chinese directly without mojibake
			f.store_buffer(PackedByteArray([0xEF, 0xBB, 0xBF]))
			f.store_string("\r\n".join(lines))
			f.close()
			lbl_teacher_status.text = "★ 已导出题库文件：%s" % path.get_file()
			SoundManager.play_other_SFX("points")
	)
	add_child(file_dialog_export_bank)

	file_dialog_export_stats = FileDialog.new()
	file_dialog_export_stats.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dialog_export_stats.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog_export_stats.use_native_dialog = true
	file_dialog_export_stats.current_file = "pvz_pve_stats.json" if _is_pve() else "pvz_pvp_stats.json"
	file_dialog_export_stats.filters = PackedStringArray(["*.json ; 数值配置 JSON"])
	file_dialog_export_stats.file_selected.connect(func(path: String):
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(PvpSession.cfg, "\t"))
			f.close()
			lbl_teacher_status.text = "★ 已导出数值配置：%s" % path.get_file()
	)
	add_child(file_dialog_export_stats)

	file_dialog_import_stats = FileDialog.new()
	file_dialog_import_stats.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog_import_stats.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog_import_stats.use_native_dialog = true
	file_dialog_import_stats.filters = PackedStringArray(["*.json ; 数值配置 JSON"])
	file_dialog_import_stats.file_selected.connect(func(path: String):
		var txt := PvpSession.read_text_file_auto_encoding(path)
		if PvpSession.import_stats_json_text(txt):
			_rebuild_all_tuning_grids()
			lbl_teacher_status.text = "★ 已导入数值配置：%s" % path.get_file()
		else:
			lbl_teacher_status.text = "JSON 格式解析失败"
	)
	add_child(file_dialog_import_stats)

	if _is_pve():
		_build_level_select_modal()


# ==============================================================================
# PVE 全 5 大关 50 关冒险选关地图 + 全 48 植物自由选卡弹窗
# ==============================================================================
func _build_level_select_modal() -> void:
	level_select_modal = ColorRect.new()
	level_select_modal.name = "PveLevelSelectModal"
	level_select_modal.visible = false
	level_select_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	level_select_modal.color = Color(0.0, 0.0, 0.0, 0.78)
	ui_root.add_child(level_select_modal)

	var box := PanelContainer.new()
	box.position = Vector2(110, 48)
	box.size = Vector2(1540, 924)
	box.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.10, 0.15, 0.99), Color(0.44, 0.88, 0.56), 2, 16, 20, 16))
	level_select_modal.add_child(box)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	box.add_child(root_v)

	# 顶部标题栏
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	root_v.add_child(head)
	head.add_child(_make_icon_rect(TEX_SUN, Vector2(30, 30)))

	_ls_title_lbl = Label.new()
	_ls_title_lbl.text = "★ 经典冒险模式 · 全 5 大关 50 关地图（已通关 0 / 50）"
	_ls_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ls_title_lbl.add_theme_font_size_override("font_size", 22)
	_ls_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.36))
	head.add_child(_ls_title_lbl)

	var btn_close := Button.new()
	btn_close.text = "关闭并返回"
	btn_close.icon = ICO_CROSS
	btn_close.custom_minimum_size = Vector2(130, 38)
	btn_close.focus_mode = Control.FOCUS_NONE
	btn_close.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_close, Color(0.38, 0.18, 0.20), Color(0.84, 0.42, 0.44))
	btn_close.pressed.connect(func(): close_level_select_modal())
	head.add_child(btn_close)

	# 视图 1：5 大关 × 10 小关地图视图
	_ls_levels_view = VBoxContainer.new()
	_ls_levels_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_ls_levels_view.add_theme_constant_override("separation", 10)
	root_v.add_child(_ls_levels_view)

	var ch_bar := HBoxContainer.new()
	ch_bar.add_theme_constant_override("separation", 10)
	_ls_levels_view.add_child(ch_bar)
	_ls_chapter_btns.clear()
	for cinfo in PveLevels.CHAPTER_INFO:
		var cid: int = int(cinfo["id"])
		var cb := Button.new()
		cb.text = str(cinfo["short"])
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.custom_minimum_size = Vector2(0, 44)
		cb.focus_mode = Control.FOCUS_NONE
		cb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		cb.add_theme_font_size_override("font_size", 15)
		cb.pressed.connect(func():
			_ls_selected_chapter = cid
			_refresh_level_select_chapter()
			SoundManager.play_other_SFX("tap")
		)
		ch_bar.add_child(cb)
		_ls_chapter_btns[cid] = cb

	var desc_pc := PanelContainer.new()
	desc_pc.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.14, 0.20, 0.96), Color(0.34, 0.56, 0.72), 1, 8, 14, 8))
	_ls_levels_view.add_child(desc_pc)
	_ls_chapter_desc = Label.new()
	_ls_chapter_desc.add_theme_font_size_override("font_size", 14)
	_ls_chapter_desc.add_theme_color_override("font_color", Color(0.84, 0.95, 1.0))
	desc_pc.add_child(_ls_chapter_desc)

	_ls_level_grid = GridContainer.new()
	_ls_level_grid.columns = 5
	_ls_level_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ls_level_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_ls_level_grid.add_theme_constant_override("h_separation", 12)
	_ls_level_grid.add_theme_constant_override("v_separation", 12)
	_ls_levels_view.add_child(_ls_level_grid)

	# 视图 2：全 48 种经典植物自由选卡视图 (48选7)
	_ls_picker_view = VBoxContainer.new()
	_ls_picker_view.visible = false
	_ls_picker_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_ls_picker_view.add_theme_constant_override("separation", 10)
	root_v.add_child(_ls_picker_view)

	var p_bar := HBoxContainer.new()
	p_bar.add_theme_constant_override("separation", 10)
	_ls_picker_view.add_child(p_bar)

	_ls_picker_count_lbl = Label.new()
	_ls_picker_count_lbl.text = "★ 全 48 种经典植物自由选卡：已选 7 / 7 张（点击植物卡勾选或取消）"
	_ls_picker_count_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ls_picker_count_lbl.add_theme_font_size_override("font_size", 16)
	_ls_picker_count_lbl.add_theme_color_override("font_color", Color(0.55, 1.0, 0.68))
	p_bar.add_child(_ls_picker_count_lbl)

	var btn_rec_deck := Button.new()
	btn_rec_deck.text = "恢复本关推荐 7 卡"
	btn_rec_deck.icon = ICO_REFRESH
	btn_rec_deck.custom_minimum_size = Vector2(170, 36)
	btn_rec_deck.focus_mode = Control.FOCUS_NONE
	btn_rec_deck.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_rec_deck, Color(0.18, 0.36, 0.56), Color(0.46, 0.78, 1.0))
	btn_rec_deck.pressed.connect(func():
		var lv := PveLevels.get_level_by_id(_ls_selected_level_id)
		_ls_draft_deck.clear()
		for pid in lv.get("plants", PvpSession.PLANT_ORDER):
			_ls_draft_deck.append(int(pid))
		_rebuild_deck_picker_grid()
		_refresh_level_select_footer()
		SoundManager.play_other_SFX("tap")
	)
	p_bar.add_child(btn_rec_deck)

	var btn_clr_deck := Button.new()
	btn_clr_deck.text = "清空已选"
	btn_clr_deck.icon = ICO_CROSS
	btn_clr_deck.custom_minimum_size = Vector2(110, 36)
	btn_clr_deck.focus_mode = Control.FOCUS_NONE
	btn_clr_deck.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_clr_deck, Color(0.44, 0.20, 0.22), Color(0.86, 0.42, 0.44))
	btn_clr_deck.pressed.connect(func():
		_ls_draft_deck.clear()
		_rebuild_deck_picker_grid()
		_refresh_level_select_footer()
		SoundManager.play_other_SFX("tap")
	)
	p_bar.add_child(btn_clr_deck)

	var p_scroll := ScrollContainer.new()
	p_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_ls_picker_view.add_child(p_scroll)

	_ls_picker_grid = GridContainer.new()
	_ls_picker_grid.columns = 8
	_ls_picker_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ls_picker_grid.add_theme_constant_override("h_separation", 8)
	_ls_picker_grid.add_theme_constant_override("v_separation", 8)
	p_scroll.add_child(_ls_picker_grid)

	# 底部出战确认与阵容预览栏
	var foot_pc := PanelContainer.new()
	foot_pc.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.13, 0.19, 0.99), Color(0.92, 0.78, 0.30), 2, 12, 16, 12))
	root_v.add_child(foot_pc)

	var foot_v := VBoxContainer.new()
	foot_v.add_theme_constant_override("separation", 8)
	foot_pc.add_child(foot_v)

	_ls_selected_lv_lbl = Label.new()
	_ls_selected_lv_lbl.add_theme_font_size_override("font_size", 15)
	_ls_selected_lv_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.56))
	foot_v.add_child(_ls_selected_lv_lbl)

	var foot_row := HBoxContainer.new()
	foot_row.add_theme_constant_override("separation", 10)
	foot_v.add_child(foot_row)

	var lbl_dk := Label.new()
	lbl_dk.text = "出战7卡:"
	lbl_dk.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_dk.add_theme_font_size_override("font_size", 14)
	lbl_dk.add_theme_color_override("font_color", Color(0.76, 0.94, 0.84))
	foot_row.add_child(lbl_dk)

	_ls_deck_preview_hbox = HBoxContainer.new()
	_ls_deck_preview_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ls_deck_preview_hbox.add_theme_constant_override("separation", 6)
	foot_row.add_child(_ls_deck_preview_hbox)

	_ls_btn_toggle_picker = Button.new()
	_ls_btn_toggle_picker.text = "自由选卡 (48选7)"
	_ls_btn_toggle_picker.icon = ICO_SLIDERS
	_ls_btn_toggle_picker.custom_minimum_size = Vector2(188, 46)
	_ls_btn_toggle_picker.focus_mode = Control.FOCUS_NONE
	_ls_btn_toggle_picker.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_ls_btn_toggle_picker.add_theme_font_size_override("font_size", 15)
	_apply_btn_color(_ls_btn_toggle_picker, Color(0.24, 0.34, 0.56), Color(0.56, 0.82, 1.0))
	_ls_btn_toggle_picker.pressed.connect(func():
		_ls_in_deck_picker = not _ls_in_deck_picker
		_ls_levels_view.visible = not _ls_in_deck_picker
		_ls_picker_view.visible = _ls_in_deck_picker
		_ls_btn_toggle_picker.text = "返回 50 关地图" if _ls_in_deck_picker else "自由选卡 (48选7)"
		if _ls_in_deck_picker:
			_rebuild_deck_picker_grid()
		SoundManager.play_other_SFX("tap")
	)
	foot_row.add_child(_ls_btn_toggle_picker)

	_ls_btn_start_level = Button.new()
	_ls_btn_start_level.text = "▶ 开始挑战第 1-1 关"
	_ls_btn_start_level.icon = ICO_PLAY
	_ls_btn_start_level.custom_minimum_size = Vector2(236, 46)
	_ls_btn_start_level.focus_mode = Control.FOCUS_NONE
	_ls_btn_start_level.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_ls_btn_start_level.add_theme_font_size_override("font_size", 16)
	_apply_btn_color(_ls_btn_start_level, Color(0.14, 0.56, 0.28), Color(0.45, 0.98, 0.60))
	_ls_btn_start_level.pressed.connect(_start_selected_level_from_modal)
	foot_row.add_child(_ls_btn_start_level)


func open_level_select_modal() -> void:
	if not _is_pve() or not is_instance_valid(level_select_modal):
		return
	_release_text_focus()
	game.clear_hand_selection()
	if not game.is_pvp_over and not game.is_pvp_paused:
		_paused_by_level_select = true
		game.set_pvp_paused(true)
	else:
		_paused_by_level_select = false

	_ls_selected_level_id = str(game.current_level.get("id", "1-1"))
	_ls_selected_chapter = int(game.current_level.get("chapter", 1))
	_ls_draft_deck = game.active_plant_deck.duplicate()
	_ls_in_deck_picker = false
	_ls_levels_view.visible = true
	_ls_picker_view.visible = false
	_ls_btn_toggle_picker.text = "自由选卡 (48选7)"
	_ls_title_lbl.text = "★ 经典冒险模式 · 全 5 大关 50 关地图（已通关 %d / 50）" % PvpSession.get_cleared_count()
	_refresh_level_select_chapter()
	_refresh_level_select_footer()
	level_select_modal.visible = true
	SoundManager.play_other_SFX("tap")


func close_level_select_modal() -> void:
	if not is_instance_valid(level_select_modal) or not level_select_modal.visible:
		return
	level_select_modal.visible = false
	if _paused_by_level_select and not game.is_pvp_over:
		game.set_pvp_paused(false)
	_paused_by_level_select = false
	pause_banner.visible = game.is_pvp_paused
	btn_pause.text = "继续" if game.is_pvp_paused else "暂停"
	btn_pause.icon = ICO_PLAY if game.is_pvp_paused else ICO_PAUSE
	SoundManager.play_other_SFX("tap")


func _refresh_level_select_chapter() -> void:
	var ch_meta: Dictionary = PveLevels.CHAPTER_INFO[clampi(_ls_selected_chapter - 1, 0, PveLevels.CHAPTER_INFO.size() - 1)]
	var ch_col: Color = ch_meta["color"]
	_ls_chapter_desc.text = "◆ %s — %s" % [ch_meta["name"], ch_meta["desc"]]

	for cinfo in PveLevels.CHAPTER_INFO:
		var cid: int = int(cinfo["id"])
		var btn: Button = _ls_chapter_btns[cid]
		var cl_cnt := 0
		for lv in PveLevels.get_chapter_levels(cid):
			if PvpSession.is_level_cleared(str(lv["id"])):
				cl_cnt += 1
		btn.text = "%s (%d/10)" % [cinfo["short"], cl_cnt]
		var c: Color = cinfo["color"]
		if cid == _ls_selected_chapter:
			_apply_btn_color(btn, c, Color(1.0, 0.92, 0.36), Color.WHITE)
		else:
			_apply_btn_color(btn, c.darkened(0.55), c.darkened(0.1), Color(0.84, 0.90, 0.96))

	for ch in _ls_level_grid.get_children():
		_ls_level_grid.remove_child(ch)
		ch.queue_free()

	for lv in PveLevels.get_chapter_levels(_ls_selected_chapter):
		var lid := str(lv["id"])
		var is_sel := (lid == _ls_selected_level_id)
		var is_cur := (lid == str(game.current_level.get("id", "")))
		var is_clr := PvpSession.is_level_cleared(lid)
		var is_boss := bool(lv.get("is_boss", false))

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var bg_c := ch_col.darkened(0.62) if not is_sel else ch_col.darkened(0.28)
		var bd_c := Color(1.0, 0.90, 0.28) if is_sel else (Color(0.42, 0.95, 0.58) if is_clr else ch_col.lightened(0.15))
		card.add_theme_stylebox_override("panel", _make_box(bg_c, bd_c, 3 if is_sel else 1, 10, 10, 8))

		var wrap := Control.new()
		wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.add_child(wrap)

		var cv := VBoxContainer.new()
		cv.set_anchors_preset(Control.PRESET_FULL_RECT)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_theme_constant_override("separation", 6)
		wrap.add_child(cv)

		var top_r := HBoxContainer.new()
		top_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(top_r)

		var l_id := Label.new()
		l_id.text = "第 %s 关" % lid
		l_id.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_id.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l_id.add_theme_font_size_override("font_size", 18)
		l_id.add_theme_color_override("font_color", Color(1.0, 0.92, 0.36) if is_boss else Color.WHITE)
		top_r.add_child(l_id)

		var tag_txt := "僵王BOSS" if is_boss else ("%d波" % int(lv["waves"]))
		if bool(lv.get("is_rain", false)):
			tag_txt = "雷雨·%s" % tag_txt
		var l_tag := Label.new()
		l_tag.text = tag_txt
		l_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l_tag.add_theme_font_size_override("font_size", 12)
		l_tag.add_theme_color_override("font_color", Color(1.0, 0.56, 0.44) if is_boss else Color(0.75, 0.94, 1.0))
		top_r.add_child(l_tag)

		var l_title := Label.new()
		l_title.text = str(lv["title"]) + (" [当前]" if is_cur else "")
		l_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l_title.add_theme_font_size_override("font_size", 16)
		l_title.add_theme_color_override("font_color", Color(0.68, 1.0, 0.78) if is_clr else Color(0.92, 0.96, 1.0))
		cv.add_child(l_title)

		var l_desc := Label.new()
		l_desc.text = str(lv["desc"])
		l_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l_desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		l_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l_desc.add_theme_font_size_override("font_size", 12)
		l_desc.add_theme_color_override("font_color", Color(0.76, 0.85, 0.94))
		cv.add_child(l_desc)

		var bot_r := HBoxContainer.new()
		bot_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(bot_r)
		var l_zcnt := Label.new()
		l_zcnt.text = "僵尸种类：%d 种" % (lv["zombies"] as Array).size()
		l_zcnt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_zcnt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l_zcnt.add_theme_font_size_override("font_size", 11)
		l_zcnt.add_theme_color_override("font_color", Color(0.82, 0.76, 0.96))
		bot_r.add_child(l_zcnt)

		var l_st := Label.new()
		l_st.text = "✓ 已通关" if is_clr else "待挑战"
		l_st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l_st.add_theme_font_size_override("font_size", 12)
		l_st.add_theme_color_override("font_color", Color(0.42, 1.0, 0.56) if is_clr else Color(0.70, 0.78, 0.86))
		bot_r.add_child(l_st)

		var hit_btn := Button.new()
		hit_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		hit_btn.flat = true
		hit_btn.focus_mode = Control.FOCUS_NONE
		hit_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hit_btn.pressed.connect(func():
			_ls_selected_level_id = lid
			_ls_draft_deck.clear()
			for pid in lv.get("plants", PvpSession.PLANT_ORDER):
				_ls_draft_deck.append(int(pid))
			_refresh_level_select_chapter()
			_refresh_level_select_footer()
			SoundManager.play_other_SFX("tap")
		)
		wrap.add_child(hit_btn)

		_ls_level_grid.add_child(card)


func _refresh_level_select_footer() -> void:
	var lv := PveLevels.get_level_by_id(_ls_selected_level_id)
	var extra := "僵王博士决战" if bool(lv.get("is_boss", false)) else ("%d 波僵尸" % int(lv["waves"]))
	_ls_selected_lv_lbl.text = "★ 已选关卡：第 %s 关【%s】（%s）— %s" % [lv["id"], lv["title"], extra, lv["desc"]]
	_ls_btn_start_level.text = "▶ 开始挑战第 %s 关" % lv["id"]
	if is_instance_valid(_ls_picker_count_lbl):
		_ls_picker_count_lbl.text = "★ 全 48 种经典植物自由选卡：已选 %d / 7 张（点击下方卡片切换，紫卡需配合对应基础植物使用）" % _ls_draft_deck.size()

	for ch in _ls_deck_preview_hbox.get_children():
		_ls_deck_preview_hbox.remove_child(ch)
		ch.queue_free()
	for i in range(7):
		var pill := PanelContainer.new()
		pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pill.custom_minimum_size = Vector2(0, 40)
		var has_p := i < _ls_draft_deck.size()
		pill.add_theme_stylebox_override("panel", _make_box(
			Color(0.11, 0.24, 0.16, 0.96) if has_p else Color(0.08, 0.10, 0.14, 0.90),
			Color(0.40, 0.88, 0.56) if has_p else Color(0.32, 0.38, 0.46),
			1, 8, 6, 4
		))
		var lbl := Label.new()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.clip_text = true
		lbl.add_theme_font_size_override("font_size", 13)
		if has_p:
			var pid := _ls_draft_deck[i]
			var u: Dictionary = PvpSession.cfg["plants"].get(str(pid), {})
			lbl.text = "%d.%s(%d)" % [i + 1, str(u.get("short", u.get("name", "?"))), int(u.get("cost", 50))]
			lbl.add_theme_color_override("font_color", Color(0.88, 1.0, 0.90))
		else:
			lbl.text = "%d. 待选" % (i + 1)
			lbl.add_theme_color_override("font_color", Color(0.55, 0.62, 0.72))
		pill.add_child(lbl)
		_ls_deck_preview_hbox.add_child(pill)


func _rebuild_deck_picker_grid() -> void:
	if not is_instance_valid(_ls_picker_grid):
		return
	for ch in _ls_picker_grid.get_children():
		_ls_picker_grid.remove_child(ch)
		ch.queue_free()

	for pid in PveLevels.ALL_PLANT_ORDER:
		var u: Dictionary = PvpSession.cfg["plants"].get(str(pid), {})
		var sel_idx := _ls_draft_deck.find(pid)
		var is_sel := sel_idx >= 0

		var tile := PanelContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.custom_minimum_size = Vector2(0, 108)
		tile.add_theme_stylebox_override("panel", _make_box(
			Color(0.12, 0.30, 0.18, 0.98) if is_sel else Color(0.07, 0.10, 0.15, 0.96),
			Color(0.45, 1.0, 0.62) if is_sel else Color(0.28, 0.38, 0.50),
			2 if is_sel else 1, 8, 6, 6
		))

		var wrap := Control.new()
		wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tile.add_child(wrap)

		var row := HBoxContainer.new()
		row.set_anchors_preset(Control.PRESET_FULL_RECT)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 6)
		wrap.add_child(row)

		var slot := Control.new()
		slot.custom_minimum_size = Vector2(44, 62)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(slot)
		var card := _instantiate_native_seed_card("plant", pid)
		if card != null:
			card.scale = Vector2(0.86, 0.86)
			slot.add_child(card)
			_style_embedded_card_when_ready(card, "plant", true, int(u.get("cost", 50)))

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.alignment = BoxContainer.ALIGNMENT_CENTER
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)

		var ln := Label.new()
		ln.text = str(u.get("name", "植物"))
		ln.clip_text = true
		ln.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ln.add_theme_font_size_override("font_size", 13)
		ln.add_theme_color_override("font_color", Color(1.0, 0.94, 0.45) if is_sel else Color.WHITE)
		info.add_child(ln)

		var lr := Label.new()
		lr.text = "%s · %d阳" % [str(u.get("role", "")), int(u.get("cost", 50))]
		lr.clip_text = true
		lr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lr.add_theme_font_size_override("font_size", 11)
		lr.add_theme_color_override("font_color", Color(0.72, 0.86, 0.96))
		info.add_child(lr)

		var ls := Label.new()
		ls.text = "✓ 已选 #%d" % (sel_idx + 1) if is_sel else "点击加入"
		ls.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ls.add_theme_font_size_override("font_size", 11)
		ls.add_theme_color_override("font_color", Color(0.45, 1.0, 0.62) if is_sel else Color(0.56, 0.66, 0.78))
		info.add_child(ls)

		var btn := Button.new()
		btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.tooltip_text = "【%s】（%d 阳光）\n%s" % [str(u.get("name", "")), int(u.get("cost", 50)), str(u.get("desc", ""))]
		var plant_id := pid
		btn.pressed.connect(func():
			var idx := _ls_draft_deck.find(plant_id)
			if idx >= 0:
				_ls_draft_deck.remove_at(idx)
				SoundManager.play_other_SFX("tap2")
			elif _ls_draft_deck.size() < 7:
				_ls_draft_deck.append(plant_id)
				SoundManager.play_other_SFX("tap")
			else:
				SoundManager.play_other_SFX("buzzer")
			_rebuild_deck_picker_grid()
			_refresh_level_select_footer()
		)
		wrap.add_child(btn)

		_ls_picker_grid.add_child(tile)


func _start_selected_level_from_modal() -> void:
	var lv := PveLevels.get_level_by_id(_ls_selected_level_id)
	var final_deck: Array[int] = _ls_draft_deck.duplicate()
	for pid in lv.get("plants", PvpSession.PLANT_ORDER):
		if final_deck.size() >= 7:
			break
		if not final_deck.has(int(pid)):
			final_deck.append(int(pid))
	var default_deck: Array[int] = []
	for pid in lv.get("plants", PvpSession.PLANT_ORDER):
		default_deck.append(int(pid))
	var is_custom := (final_deck != default_deck)
	if is_custom:
		PvpSession.set_custom_plant_deck(final_deck)
	else:
		PvpSession.clear_custom_plant_deck()
	level_select_modal.visible = false
	_paused_by_level_select = false
	game.load_pve_level(_ls_selected_level_id, not is_custom)


func _populate_bank_editor() -> void:
	if not is_instance_valid(bank_text_edit):
		return
	var lines := PackedStringArray()
	for item in PvpSession.bank:
		lines.append("%s|%s" % [item["q"], item["a"]])
	bank_text_edit.text = "\n".join(lines)


func _on_save_bank_from_editor() -> void:
	var parsed := PvpSession.parse_bank_text(bank_text_edit.text)
	if parsed.size() < 2:
		lbl_teacher_status.text = "至少需要 2 道有效题目才能确保双方题目不重复！"
		SoundManager.play_other_SFX("buzzer")
		return
	PvpSession.set_question_bank(parsed)
	lbl_teacher_status.text = "★ 成功覆盖启用 %d 道题目！" % parsed.size()
	SoundManager.play_other_SFX("points")


func _on_bank_changed() -> void:
	_refresh_teacher_question_list()
	_refresh_choice_mode_buttons()
	_refresh_side_question("plant")
	if not _is_pve():
		_refresh_side_question("zombie")


# ==============================================================================
# 实时界面状态同步与动态残影血条动画
# ==============================================================================
func _refresh_all_state() -> void:
	if not is_instance_valid(game):
		return
	lbl_sun_val.text = str(game.sun_amount)
	if not _is_pve() and is_instance_valid(lbl_brain_val):
		lbl_brain_val.text = str(game.brain_amount)
	_refresh_quiz_speed_button()
	_refresh_quiz_slow_banner()

	# 铲子状态
	shovel_icon_rect.visible = not game.is_shovel_selected
	if game.is_shovel_selected:
		shovel_holder.add_theme_stylebox_override("panel", _make_box(Color(0.85, 0.22, 0.22, 0.35), Color(1.0, 0.88, 0.25), 3, 6, 0, 0))
	else:
		shovel_holder.add_theme_stylebox_override("panel", _make_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 6, 0, 0))

	# 顶部状态提示与底部手持操作栏联动
	if game.is_shovel_selected:
		btn_cancel_hand.disabled = false
		btn_cancel_hand.text = "放下【铲子】(或右键)"
		_apply_btn_color(btn_cancel_hand, Color(0.55, 0.22, 0.20), Color(1.0, 0.86, 0.28))
		lbl_battle_header_hint.text = "★ 当前手持【铲子】→ 请点击草坪上已种植的植物将其铲除（右键取消）"
		lbl_battle_header_hint.add_theme_color_override("font_color", Color(1.0, 0.78, 0.55))
		lbl_footer_guide.text = "★ 已拿起【铲子】→ 鼠标移到草坪已有植物上点击左键即可铲除（右键取消）"
	elif game.selected_plant_id != -1:
		var pn := str(PvpSession.cfg["plants"][str(game.selected_plant_id)].get("name", "植物"))
		btn_cancel_hand.disabled = false
		btn_cancel_hand.text = "放下【%s】(或右键)" % pn
		_apply_btn_color(btn_cancel_hand, Color(0.18, 0.46, 0.26), Color(0.45, 0.98, 0.60))
		if _is_pve():
			lbl_battle_header_hint.text = "★ 已选中【%s】→ 请点击草坪任意绿色格子种植（右键取消）" % pn
			lbl_footer_guide.text = "★ 已拿起植物【%s】→ 鼠标移到草坪任意 1~9 列格子，单击左键立即种植！" % pn
		else:
			lbl_battle_header_hint.text = "★ 已选中【%s】→ 请点击草坪左侧第 1~5 列绿色发光格子种植（右键取消）" % pn
			lbl_footer_guide.text = "★ 已拿起植物【%s】→ 鼠标移到草坪左半场绿色格子（1~5列），单击左键立即种植！" % pn
		lbl_battle_header_hint.add_theme_color_override("font_color", Color(0.52, 1.0, 0.68))
	elif not _is_pve() and game.selected_zombie_id != -1:
		var zn := str(PvpSession.cfg["zombies"][str(game.selected_zombie_id)].get("name", "僵尸"))
		btn_cancel_hand.disabled = false
		btn_cancel_hand.text = "放下【%s】(或右键)" % zn
		_apply_btn_color(btn_cancel_hand, Color(0.42, 0.20, 0.62), Color(0.88, 0.56, 1.0))
		lbl_battle_header_hint.text = "★ 已选中【%s】→ 点击草坪任意一行即可选中，僵尸将在该行最后一格出怪！" % zn
		lbl_battle_header_hint.add_theme_color_override("font_color", Color(0.92, 0.68, 1.0))
		lbl_footer_guide.text = "★ 已拿起僵尸【%s】→ 鼠标移到草坪任意一行（1~5行）单击左键，即在该行最后一格出怪！" % zn
	else:
		btn_cancel_hand.disabled = true
		btn_cancel_hand.text = "当前未拿起卡牌"
		_apply_btn_color(btn_cancel_hand, Color(0.12, 0.16, 0.20), Color(0.26, 0.34, 0.42), Color(0.62, 0.70, 0.78))
		if _is_pve():
			lbl_battle_header_hint.text = "◆ 左侧答题解锁植物卡 → 在草坪任意格子布阵，击退全部波次僵尸保卫家园！"
			lbl_footer_guide.text = "◆ 经典 PVE 操作：在左侧答题解锁植物卡 → 点顶部木托盘植物卡（或按住拖拽）→ 点击草坪任意 1~9 列格子种植！右键取消"
		else:
			lbl_battle_header_hint.text = "◆ 两侧独立答题解锁卡牌 → 摧毁对方基地水晶获胜！"
			lbl_footer_guide.text = "◆ 植物放置：点植物卡 → 点草坪左侧1~5列绿格   |   ◆ 僵尸放置：点僵尸卡 → 点草坪任意一行（在该行最后一格出怪）"
		lbl_battle_header_hint.add_theme_color_override("font_color", Color(0.84, 0.93, 1.0))

	if _is_pve():
		if is_instance_valid(btn_open_levels):
			btn_open_levels.text = "冒险选关(%d/50)" % PvpSession.get_cleared_count()
		if is_instance_valid(lbl_pve_wave_title):
			lbl_pve_wave_title.text = "★ " + game.pve_status_text
		if is_instance_valid(lbl_pve_wave_sub):
			if bool(game.current_level.get("is_boss", false)):
				var binfo := game.get_pve_boss_hp_info()
				lbl_pve_wave_sub.text = "僵王博士血量：%d / %d  |  场上僵尸：%d" % [binfo["hp"], binfo["max_hp"], game.get_pve_alive_zombies()]
			else:
				lbl_pve_wave_sub.text = "场上僵尸：%d  |  已消灭：%d" % [game.get_pve_alive_zombies(), game.pve_zombies_killed]
		if is_instance_valid(lbl_pve_mower_pill):
			var mowers_left := game.get_pve_lawnmowers_left()
			var mowers_total := game.get_row_count()
			var mowers_enabled := bool(PvpSession.cfg["global"].get("pve_enable_lawnmowers", true))
			lbl_pve_mower_pill.text = ("小推车：%d / %d" % [mowers_left, mowers_total]) if mowers_enabled else "小推车：已关闭"
		_update_pve_wave_progress_live()
	else:
		var z_sel := (game.selected_zombie_id != -1)
		for rb in zombie_row_buttons:
			if z_sel:
				_apply_btn_color(rb, Color(0.48, 0.22, 0.72), Color(1.0, 0.88, 0.32))
			else:
				_apply_btn_color(rb, Color(0.28, 0.15, 0.42), Color(0.62, 0.38, 0.86))

		# 双水晶血条 + 残影过渡
		bar_plant_crystal.max_value = maxi(1, game.plant_crystal_max_hp)
		bar_plant_lag.max_value = bar_plant_crystal.max_value
		bar_plant_crystal.value = game.plant_crystal_hp
		if _last_p_hp < 0 or game.plant_crystal_hp > _last_p_hp:
			bar_plant_lag.value = game.plant_crystal_hp
		elif game.plant_crystal_hp < _last_p_hp:
			create_tween().set_ignore_time_scale(true).tween_property(bar_plant_lag, "value", float(game.plant_crystal_hp), 0.42).set_ease(Tween.EASE_OUT)
		_last_p_hp = game.plant_crystal_hp
		var p_pct := roundi(100.0 * float(game.plant_crystal_hp) / float(maxi(1, game.plant_crystal_max_hp)))
		lbl_plant_crystal.text = "植物生命水晶  %d / %d (%d%%)" % [game.plant_crystal_hp, game.plant_crystal_max_hp, p_pct]

		bar_zombie_crystal.max_value = maxi(1, game.zombie_crystal_max_hp)
		bar_zombie_lag.max_value = bar_zombie_crystal.max_value
		bar_zombie_crystal.value = game.zombie_crystal_hp
		if _last_z_hp < 0 or game.zombie_crystal_hp > _last_z_hp:
			bar_zombie_lag.value = game.zombie_crystal_hp
		elif game.zombie_crystal_hp < _last_z_hp:
			create_tween().set_ignore_time_scale(true).tween_property(bar_zombie_lag, "value", float(game.zombie_crystal_hp), 0.42).set_ease(Tween.EASE_OUT)
		_last_z_hp = game.zombie_crystal_hp
		var z_pct := roundi(100.0 * float(game.zombie_crystal_hp) / float(maxi(1, game.zombie_crystal_max_hp)))
		lbl_zombie_crystal.text = "僵尸暗影水晶  %d / %d (%d%%)" % [game.zombie_crystal_hp, game.zombie_crystal_max_hp, z_pct]

	for pid in game.active_plant_deck:
		if plant_card_widgets.has(pid):
			_refresh_single_card_widget("plant", pid, plant_card_widgets[pid])
	if not _is_pve():
		for zid in PvpSession.ZOMBIE_ORDER:
			_refresh_single_card_widget("zombie", zid, zombie_card_widgets[zid])

	_refresh_unlock_target_box("plant")
	if not _is_pve():
		_refresh_unlock_target_box("zombie")
	_refresh_quiz_scores()


func _refresh_single_card_widget(side: String, cid: int, w: Dictionary) -> void:
	var is_plant := (side == "plant")
	var st: Dictionary = game.plant_cards_state[cid] if is_plant else game.zombie_cards_state[cid]
	var u: Dictionary = PvpSession.cfg["plants" if is_plant else "zombies"][str(cid)]
	var cost := int(u.get("cost", 50))
	var cur_res := game.sun_amount if is_plant else game.brain_amount
	var unlocked: bool = st["unlocked"]
	var cd: float = st["cd"]
	var is_selected: bool = (game.selected_plant_id == cid) if is_plant else (game.selected_zombie_id == cid)
	var is_target: bool = (int(game.unlock_target[side]) == cid) and not unlocked

	var card: Card = w["card"]
	if is_instance_valid(card):
		if is_plant:
			card.card_bg.texture = TEX_PKT_PLANT_NORM if unlocked else TEX_PKT_PLANT_GRAY
		else:
			card.card_bg.texture = TEX_PKT_ZOMBIE_NORM if unlocked else TEX_PKT_ZOMBIE_GRAY
		if is_instance_valid(card.cost):
			card.cost.text = str(cost)
			card.cost.add_theme_color_override("font_color", Color(0.08, 0.06, 0.04) if (cur_res >= cost or not unlocked) else Color(0.86, 0.12, 0.12))
		if is_instance_valid(card.character_static):
			if not unlocked:
				card.character_static.modulate = Color(0.62, 0.65, 0.72, 0.92)
			elif cur_res < cost or cd > 0.02:
				card.character_static.modulate = Color(0.68, 0.68, 0.70, 1.0)
			else:
				card.character_static.modulate = Color.WHITE

	(w["lock_mask"] as ColorRect).visible = not unlocked
	(w["lock_ico"] as TextureRect).visible = not unlocked
	(w["lock_tag"] as Label).visible = not unlocked
	if not unlocked:
		(w["lock_ico"] as TextureRect).texture = ICO_TARGET if is_target else ICO_LOCK
		var lt: Label = w["lock_tag"]
		lt.text = "待解锁" if is_target else "未解锁"
		lt.add_theme_color_override("font_color", Color(1.0, 0.92, 0.28) if is_target else Color(0.84, 0.88, 0.94))

	var bp: Panel = w["border"]
	if is_selected:
		bp.visible = true
		bp.add_theme_stylebox_override("panel", _make_box(Color(0, 0, 0, 0), Color(1.0, 0.92, 0.20), 3, 4, 0, 0))
	elif is_target:
		bp.visible = true
		bp.add_theme_stylebox_override("panel", _make_box(Color(0, 0, 0, 0), Color(0.36, 0.98, 0.62) if is_plant else Color(0.88, 0.52, 1.0), 2, 4, 0, 0))
	else:
		bp.visible = false

	(w["btn"] as Button).tooltip_text = "【%s】（费用:%d | 冷却:%.1fs）\n%s" % [
		str(u.get("name", "")), cost, float(u.get("cooldown", 5.0)), str(u.get("desc", ""))
	]


func _update_card_cooldowns_live() -> void:
	for pid in game.active_plant_deck:
		if plant_card_widgets.has(pid):
			_sync_single_cd("plant", pid, plant_card_widgets[pid])
	if not _is_pve():
		for zid in PvpSession.ZOMBIE_ORDER:
			_sync_single_cd("zombie", zid, zombie_card_widgets[zid])


func _sync_single_cd(side: String, cid: int, w: Dictionary) -> void:
	var is_plant := (side == "plant")
	var st: Dictionary = game.plant_cards_state[cid] if is_plant else game.zombie_cards_state[cid]
	var cd: float = st["cd"]
	var u: Dictionary = PvpSession.cfg["plants" if is_plant else "zombies"][str(cid)]
	var max_cd := maxf(0.1, float(u.get("cooldown", 5.0)))
	var mask: ColorRect = w["cd_mask"]
	var lbl: Label = w["cd_lbl"]
	if cd > 0.02:
		mask.size.y = clampf(cd / max_cd, 0.0, 1.0) * 70.0
		lbl.text = "%.1fs" % cd
	else:
		if mask.size.y > 0.0:
			mask.size.y = 0.0
			lbl.text = ""
			_refresh_single_card_widget(side, cid, w)


func _refresh_unlock_target_box(side: String) -> void:
	var ui: Dictionary = side_ui[side]
	var is_plant := (side == "plant")
	var order: Array[int] = game.active_plant_deck if is_plant else PvpSession.ZOMBIE_ORDER
	var map: Dictionary = game.plant_cards_state if is_plant else game.zombie_cards_state
	var g_cfg: Dictionary = PvpSession.cfg["global"]

	var unlocked_cnt := 0
	for cid in order:
		if map[cid]["unlocked"]:
			unlocked_cnt += 1

	var ob_box: PanelContainer = ui["onboard_box"]
	var ob_lbl: Label = ui["onboard_lbl"]
	if unlocked_cnt == 0:
		ob_box.add_theme_stylebox_override("panel", _make_box(Color(0.22, 0.17, 0.05, 0.96), Color(1.0, 0.84, 0.26), 1, 6, 8, 4))
		ob_lbl.text = "★ 第1步：答对下方题目，解锁首张卡牌！"
		ob_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.36))
	elif unlocked_cnt < order.size():
		var ac := Color(0.25, 0.85, 0.45) if is_plant else Color(0.76, 0.46, 0.98)
		ob_box.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.12, 0.16, 0.92), ac.darkened(0.2), 1, 6, 8, 4))
		ob_lbl.text = "◆ 已解锁卡牌：%d / %d 张（点顶部卡牌出战）" % [unlocked_cnt, order.size()]
		ob_lbl.add_theme_color_override("font_color", ac.lightened(0.3))
	else:
		ob_box.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.24, 0.14, 0.95), Color(0.42, 0.96, 0.58), 1, 6, 8, 4))
		ob_lbl.text = "★ 7 张王牌已全部解锁！继续答题直接领资源"
		ob_lbl.add_theme_color_override("font_color", Color(0.55, 1.0, 0.68))

	var slot: Control = ui["target_slot"]
	for ch in slot.get_children():
		ch.queue_free()

	var tid: int = game.unlock_target[side]
	if tid == -1 or map.get(tid, {}).get("unlocked", true):
		slot.add_child(_make_icon_rect(TEX_SUN if is_plant else TEX_BRAIN, Vector2(46, 62)))
		(ui["target_ico"] as TextureRect).texture = ICO_CHECK
		(ui["target_name"] as Label).text = "全部 7 张卡牌已解锁！"
		var bonus := int(g_cfg.get("quiz_bonus_sun" if is_plant else "quiz_bonus_brain", 75))
		(ui["target_desc"] as Label).text = "继续答对每题额外奖励 +%d %s！" % [bonus, "阳光" if is_plant else "大脑"]
	else:
		var preview_card := _instantiate_native_seed_card(side, tid)
		if preview_card != null:
			var u_cost := int(PvpSession.cfg["plants" if is_plant else "zombies"][str(tid)].get("cost", 50))
			slot.add_child(preview_card)
			_style_embedded_card_when_ready(preview_card, side, true, u_cost)
		var u: Dictionary = PvpSession.cfg["plants" if is_plant else "zombies"][str(tid)]
		var need := maxi(1, int(u.get("unlock_questions", 1)))
		var prog: int = map[tid]["progress"]
		(ui["target_ico"] as TextureRect).texture = ICO_TARGET
		(ui["target_name"] as Label).text = "待解锁：%s (%d/%d题)" % [u["name"], prog, need]
		(ui["target_desc"] as Label).text = "%s（点顶部锁卡切换目标）" % str(u.get("desc", ""))


func _on_match_ended(winner: String) -> void:
	if is_instance_valid(teacher_panel) and teacher_panel.visible:
		teacher_panel.visible = false
		student_panel.visible = true
	var qs := PvpSession.quiz_stats
	if _is_pve():
		var lid := str(game.current_level.get("id", "1-1"))
		var ltitle := str(game.current_level.get("title", "经典草坪"))
		var next_id := PveLevels.get_next_level_id(lid)
		var is_boss := bool(game.current_level.get("is_boss", false))
		if is_instance_valid(btn_open_levels):
			btn_open_levels.text = "冒险选关(%d/50)" % PvpSession.get_cleared_count()
		if winner == "plant":
			if is_boss:
				lbl_winner_title.text = "★ 恭喜击败僵王博士！第 %s 关通关！" % lid
			else:
				lbl_winner_title.text = "★ 第 %s 关【%s】通关！" % [lid, ltitle]
			lbl_winner_title.add_theme_color_override("font_color", Color(0.38, 1.0, 0.56))
			lbl_winner_summary.text = "冒险总进度：已通关 %d / 50 关\n答对题目：%d 题  |  答错：%d 次\n本关消灭僵尸：%d 只  |  剩余小推车：%d / %d 辆" % [
				PvpSession.get_cleared_count(),
				qs["plant_correct"], qs["plant_wrong"],
				game.pve_zombies_killed, game.get_pve_lawnmowers_left(), game.get_row_count(),
			]
			if is_instance_valid(btn_gameover_next):
				btn_gameover_next.visible = not next_id.is_empty()
				if not next_id.is_empty():
					var nlv := PveLevels.get_level_by_id(next_id)
					btn_gameover_next.text = "▶ 下一关 %s %s" % [next_id, str(nlv.get("title", ""))]
		else:
			lbl_winner_title.text = "★ 第 %s 关防守失败！僵尸吃掉了你的脑子！" % lid
			lbl_winner_title.add_theme_color_override("font_color", Color(1.0, 0.44, 0.44))
			lbl_winner_summary.text = "第 %s 关【%s】 · 防守至第 %d / %d 波\n答对题目：%d 题  |  答错：%d 次  |  累计消灭僵尸：%d 只" % [
				lid, ltitle, maxi(1, game.pve_curr_wave), game.pve_max_waves,
				qs["plant_correct"], qs["plant_wrong"], game.pve_zombies_killed,
			]
			if is_instance_valid(btn_gameover_next):
				btn_gameover_next.visible = false
	else:
		if winner == "plant":
			lbl_winner_title.text = "★ 植物方获胜！成功击碎僵尸暗影水晶！"
			lbl_winner_title.add_theme_color_override("font_color", Color(0.38, 1.0, 0.56))
		else:
			lbl_winner_title.text = "★ 僵尸方获胜！成功攻破植物生命水晶！"
			lbl_winner_title.add_theme_color_override("font_color", Color(0.90, 0.56, 1.0))

		lbl_winner_summary.text = "本局课堂答题战报：\n植物方：答对 %d 题  |  答错 %d 次\n僵尸方：答对 %d 题  |  答错 %d 次" % [
			qs["plant_correct"], qs["plant_wrong"],
			qs["zombie_correct"], qs["zombie_wrong"],
		]
	gameover_modal.visible = true


func _release_text_focus() -> void:
	var vp := get_viewport()
	if vp and vp.gui_get_focus_owner():
		vp.gui_release_focus()
