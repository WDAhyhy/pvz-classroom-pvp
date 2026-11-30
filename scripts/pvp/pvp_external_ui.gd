extends CanvasLayer
class_name PvpExternalUI
## 课堂双人答题 PVP 场外交互总面板（深度美化与课堂可用性增强版）：
## 1) 顶部栏 (0..1760, 0..64)：场外录题 + 防偷看标准答案框 + 批量题库管理 + 倍速/暂停/重开/音画/玩法指南
## 2) 左侧栏 (0..347, 64..708)：植物方独立防偷看答题区 + 智能选项辅助 + 4x5全功能触控键盘
## 3) 右侧栏 (1413..1760, 64..708)：僵尸方独立防偷看答题区 + 4x5触控键盘 + 1~5行快捷放怪栏
## 4) 中上栏 (347..1413, 64..186)：原版对称式木质/暗晶卡槽托盘 + 原版高清骨骼卡牌 + 双水晶动态残影血条
## 5) 底部栏 (0..1760, 708..1020)：游戏外专门数值调整框（支持4种课堂节奏预设 + 单兵重置 + JSON导入导出）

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

const PLANT_HOTKEYS := ["1", "2", "3", "4", "5", "6", "7"]
const ZOMBIE_HOTKEYS := ["U", "I", "O", "P", "J", "K", "L"]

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

# 顶部栏控件
var top_q_input: LineEdit
var top_a_input: LineEdit
var btn_toggle_secret: Button
var top_target_opt: OptionButton
var top_toast_lbl: Label
var btn_bank_import: Button
var btn_choice_mode: Button
var btn_speed: Button
var btn_pause: Button
var btn_sfx: Button
var btn_bgm: Button
var btn_fullscreen: Button
var btn_cancel_hand: Button

# 左右答题区控件字典
var side_ui := {
	"plant": {},
	"zombie": {},
}
var zombie_row_buttons: Array[Button] = []

# 中央顶部原版卡槽托盘与双水晶血条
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

# 底部数值调整框控件
var current_tuning_tab: String = "plants"
var tab_buttons := {}
var tuning_grid: GridContainer
var lbl_tuning_status: Label
var _is_rebuilding_tuning: bool = false

# 弹窗与文件对话框
var bank_modal: ColorRect
var bank_text_edit: TextEdit
var lbl_bank_modal_status: Label
var guide_modal: ColorRect
var gameover_modal: ColorRect
var award_rays_rect: TextureRect
var lbl_winner_title: Label
var lbl_winner_summary: Label
var file_dialog_bank: FileDialog
var file_dialog_export_stats: FileDialog
var file_dialog_import_stats: FileDialog


func setup_with_game(p_game: MainGamePvp) -> void:
	game = p_game
	_build_theme()
	_build_all_ui()
	game.pvp_state_changed.connect(_refresh_all_state)
	game.pvp_match_ended.connect(_on_match_ended)
	PvpSession.bank_changed.connect(_on_bank_changed)
	_refresh_side_question("plant")
	_refresh_side_question("zombie")
	_refresh_bank_count()
	_rebuild_tuning_panel()
	_refresh_all_state()


func _process(delta: float) -> void:
	if not is_instance_valid(game):
		return
	_update_card_cooldowns_live()
	if is_instance_valid(award_rays_rect) and gameover_modal.visible:
		award_rays_rect.rotation += delta * 0.55


func focus_side_input(side: String) -> void:
	if side_ui.has(side) and side_ui[side].has("input"):
		var le: LineEdit = side_ui[side]["input"]
		le.grab_focus()
		le.caret_column = le.text.length()


func _build_theme() -> void:
	ui_font = FontVariation.new()
	ui_font.base_font = FONT_PVZ
	var sys_fb := SystemFont.new()
	sys_fb.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "SimHei", "PingFang SC", "Noto Sans CJK SC", "Segoe UI Symbol"])
	ui_font.fallbacks = [FONT_SIMSUN, sys_fb]

	ui_theme = Theme.new()
	ui_theme.default_font = ui_font
	ui_theme.default_font_size = 15

	var btn_norm := _make_box(Color(0.18, 0.23, 0.31, 0.98), Color(0.36, 0.47, 0.62, 1.0), 1, 6, 7, 4)
	var btn_hover := _make_box(Color(0.25, 0.32, 0.44, 1.0), Color(0.58, 0.78, 1.0, 1.0), 1, 6, 7, 4)
	var btn_press := _make_box(Color(0.13, 0.17, 0.24, 1.0), Color(0.85, 0.92, 1.0, 1.0), 2, 6, 7, 4)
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
	btn.add_theme_stylebox_override("normal", _make_box(bg, border, 2, 6, 7, 4))
	btn.add_theme_stylebox_override("hover", _make_box(bg.lightened(0.13), border.lightened(0.20), 2, 6, 7, 4))
	btn.add_theme_stylebox_override("pressed", _make_box(bg.darkened(0.15), Color.WHITE, 2, 6, 7, 4))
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

	_build_top_bar()
	_build_side_quiz_panel("plant", Rect2(0, 64, 347, 644))
	_build_side_quiz_panel("zombie", Rect2(1413, 64, 347, 644))
	_build_center_arena_hud()
	_build_bottom_tuning_panel()
	_build_modals_and_dialogs()


# ==============================================================================
# 1. 顶部场外录题框 + 题库管理 + 全局课堂控制栏 (0..1760, 0..64)
# ==============================================================================
func _build_top_bar() -> void:
	var bar := Panel.new()
	bar.position = Vector2(0, 0)
	bar.size = Vector2(1760, 64)
	var bar_sb := _make_box(Color(0.09, 0.13, 0.19, 1.0), Color(0.82, 0.66, 0.28, 0.85), 0, 0, 8, 4)
	bar_sb.border_width_bottom = 2
	bar.add_theme_stylebox_override("panel", bar_sb)
	ui_root.add_child(bar)

	var hbox := HBoxContainer.new()
	hbox.position = Vector2(10, 7)
	hbox.size = Vector2(1740, 48)
	hbox.add_theme_constant_override("separation", 6)
	bar.add_child(hbox)

	# 品牌徽标
	var brand_h := HBoxContainer.new()
	brand_h.add_theme_constant_override("separation", 6)
	brand_h.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(brand_h)
	brand_h.add_child(_make_icon_rect(TEX_SUN, Vector2(30, 30)))

	var title_v := VBoxContainer.new()
	title_v.add_theme_constant_override("separation", 0)
	brand_h.add_child(title_v)
	var lbl_t1 := Label.new()
	lbl_t1.text = "植物大战僵尸·课堂PVP"
	lbl_t1.add_theme_font_size_override("font_size", 16)
	lbl_t1.add_theme_color_override("font_color", Color(1.0, 0.90, 0.35))
	title_v.add_child(lbl_t1)
	var lbl_t2 := Label.new()
	lbl_t2.text = "全鼠标操作 · 同屏异题防偷看"
	lbl_t2.add_theme_font_size_override("font_size", 11)
	lbl_t2.add_theme_color_override("font_color", Color(0.68, 0.82, 0.94))
	title_v.add_child(lbl_t2)

	# 显眼场外录题组
	var q_wrap := HBoxContainer.new()
	q_wrap.add_theme_constant_override("separation", 5)
	q_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(q_wrap)

	var lbl_q := Label.new()
	lbl_q.text = "加题:"
	lbl_q.add_theme_font_size_override("font_size", 13)
	lbl_q.add_theme_color_override("font_color", Color(0.85, 0.93, 1.0))
	q_wrap.add_child(lbl_q)

	top_q_input = LineEdit.new()
	top_q_input.placeholder_text = "新题目(如 24×5=?)"
	top_q_input.custom_minimum_size = Vector2(182, 36)
	top_q_input.add_theme_font_size_override("font_size", 14)
	q_wrap.add_child(top_q_input)

	top_a_input = LineEdit.new()
	top_a_input.placeholder_text = "答案(多解用/)"
	top_a_input.secret = true
	top_a_input.custom_minimum_size = Vector2(114, 36)
	top_a_input.add_theme_font_size_override("font_size", 14)
	top_a_input.text_submitted.connect(func(_t): _on_add_manual_question())
	q_wrap.add_child(top_a_input)

	btn_toggle_secret = Button.new()
	btn_toggle_secret.text = "显"
	btn_toggle_secret.icon = ICO_EYE_OPEN
	btn_toggle_secret.tooltip_text = "显示/隐藏标准答案，防止学生偷看"
	btn_toggle_secret.custom_minimum_size = Vector2(54, 36)
	btn_toggle_secret.focus_mode = Control.FOCUS_NONE
	btn_toggle_secret.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_toggle_secret.pressed.connect(func():
		top_a_input.secret = not top_a_input.secret
		btn_toggle_secret.text = "隐" if not top_a_input.secret else "显"
		btn_toggle_secret.icon = ICO_EYE_CLOSED if not top_a_input.secret else ICO_EYE_OPEN
	)
	q_wrap.add_child(btn_toggle_secret)

	top_target_opt = OptionButton.new()
	top_target_opt.custom_minimum_size = Vector2(110, 36)
	top_target_opt.add_theme_font_size_override("font_size", 13)
	top_target_opt.add_item("入共享题库", 0)
	top_target_opt.add_item("发给植物方", 1)
	top_target_opt.add_item("发给僵尸方", 2)
	q_wrap.add_child(top_target_opt)

	var btn_add_q := Button.new()
	btn_add_q.text = "录入"
	btn_add_q.icon = ICO_PLUS
	btn_add_q.custom_minimum_size = Vector2(74, 36)
	btn_add_q.focus_mode = Control.FOCUS_NONE
	btn_add_q.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_add_q, Color(0.15, 0.50, 0.27), Color(0.36, 0.88, 0.52))
	btn_add_q.pressed.connect(_on_add_manual_question)
	q_wrap.add_child(btn_add_q)

	btn_bank_import = Button.new()
	btn_bank_import.text = "题库(36题)"
	btn_bank_import.icon = ICO_FOLDER
	btn_bank_import.custom_minimum_size = Vector2(126, 36)
	btn_bank_import.focus_mode = Control.FOCUS_NONE
	btn_bank_import.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_bank_import, Color(0.17, 0.36, 0.62), Color(0.42, 0.70, 0.98))
	btn_bank_import.pressed.connect(_open_bank_modal)
	hbox.add_child(btn_bank_import)

	btn_choice_mode = Button.new()
	btn_choice_mode.text = "全四选一:关"
	btn_choice_mode.tooltip_text = "开启后连数学计算题也自动生成4个选项，全程只需鼠标单击1下即可作答"
	btn_choice_mode.custom_minimum_size = Vector2(100, 36)
	btn_choice_mode.focus_mode = Control.FOCUS_NONE
	btn_choice_mode.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_choice_mode.add_theme_font_size_override("font_size", 13)
	btn_choice_mode.pressed.connect(func():
		var on := PvpSession.toggle_all_quiz_choice_mode()
		btn_choice_mode.text = "全四选一:开" if on else "全四选一:关"
		if on:
			_apply_btn_color(btn_choice_mode, Color(0.18, 0.48, 0.36), Color(0.45, 0.95, 0.68))
		else:
			_apply_btn_color(btn_choice_mode, Color(0.18, 0.23, 0.31), Color(0.36, 0.47, 0.62))
		SoundManager.play_other_SFX("tap")
	)
	hbox.add_child(btn_choice_mode)

	top_toast_lbl = Label.new()
	top_toast_lbl.text = ""
	top_toast_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_toast_lbl.clip_text = true
	top_toast_lbl.add_theme_font_size_override("font_size", 12)
	top_toast_lbl.add_theme_color_override("font_color", Color(0.48, 0.98, 0.62))
	hbox.add_child(top_toast_lbl)

	# 右侧课堂控制组
	var ctrl_wrap := HBoxContainer.new()
	ctrl_wrap.add_theme_constant_override("separation", 5)
	ctrl_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(ctrl_wrap)

	btn_speed = Button.new()
	btn_speed.text = "1.0x"
	btn_speed.icon = ICO_SPEED
	btn_speed.tooltip_text = "切换课堂战斗倍速 (1.0x / 1.25x / 1.5x)"
	btn_speed.custom_minimum_size = Vector2(72, 36)
	btn_speed.focus_mode = Control.FOCUS_NONE
	btn_speed.pressed.connect(func():
		var spd := game.cycle_game_speed()
		btn_speed.text = "%.2gx" % spd if spd != 1.0 else "1.0x"
		if spd > 1.05:
			_apply_btn_color(btn_speed, Color(0.50, 0.34, 0.10), Color(1.0, 0.78, 0.25))
		else:
			_apply_btn_color(btn_speed, Color(0.18, 0.23, 0.31), Color(0.36, 0.47, 0.62))
	)
	ctrl_wrap.add_child(btn_speed)

	btn_pause = Button.new()
	btn_pause.text = "暂停"
	btn_pause.icon = ICO_PAUSE
	btn_pause.custom_minimum_size = Vector2(72, 36)
	btn_pause.focus_mode = Control.FOCUS_NONE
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
	btn_restart.custom_minimum_size = Vector2(72, 36)
	btn_restart.focus_mode = Control.FOCUS_NONE
	_apply_btn_color(btn_restart, Color(0.46, 0.26, 0.14), Color(0.88, 0.56, 0.26))
	btn_restart.pressed.connect(func(): game.restart_pvp_match())
	ctrl_wrap.add_child(btn_restart)

	btn_sfx = Button.new()
	btn_sfx.text = "音效"
	btn_sfx.icon = ICO_SOUND_ON
	btn_sfx.custom_minimum_size = Vector2(72, 36)
	btn_sfx.focus_mode = Control.FOCUS_NONE
	btn_sfx.pressed.connect(func():
		var on := game.toggle_pvp_sfx()
		btn_sfx.text = "音效" if on else "静音"
		btn_sfx.icon = ICO_SOUND_ON if on else ICO_SOUND_OFF
	)
	ctrl_wrap.add_child(btn_sfx)

	btn_bgm = Button.new()
	btn_bgm.text = "配乐"
	btn_bgm.icon = ICO_MUSIC_OFF
	btn_bgm.custom_minimum_size = Vector2(72, 36)
	btn_bgm.focus_mode = Control.FOCUS_NONE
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
	btn_fullscreen.custom_minimum_size = Vector2(72, 36)
	btn_fullscreen.focus_mode = Control.FOCUS_NONE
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
	btn_help.text = "指南"
	btn_help.icon = ICO_HELP
	btn_help.tooltip_text = "查看双人操作快捷键与课堂规则说明"
	btn_help.custom_minimum_size = Vector2(72, 36)
	btn_help.focus_mode = Control.FOCUS_NONE
	_apply_btn_color(btn_help, Color(0.38, 0.30, 0.12), Color(0.92, 0.76, 0.28))
	btn_help.pressed.connect(func(): guide_modal.visible = true)
	ctrl_wrap.add_child(btn_help)


func _on_add_manual_question() -> void:
	var q := top_q_input.text.strip_edges()
	var a := top_a_input.text.strip_edges()
	var tid := top_target_opt.get_selected_id()
	var target := "pool" if tid == 0 else ("plant" if tid == 1 else "zombie")
	if PvpSession.add_manual_question(q, a, target):
		top_q_input.text = ""
		top_a_input.text = ""
		top_toast_lbl.text = "★ 已录入新题！"
		top_toast_lbl.add_theme_color_override("font_color", Color(0.45, 0.98, 0.60))
		if target == "plant":
			_refresh_side_question("plant")
		elif target == "zombie":
			_refresh_side_question("zombie")
		_refresh_bank_count()
		SoundManager.play_other_SFX("points")
	else:
		top_toast_lbl.text = "请填写题目与答案"
		top_toast_lbl.add_theme_color_override("font_color", Color(1.0, 0.65, 0.35))
		SoundManager.play_other_SFX("buzzer")


# ==============================================================================
# 2 & 3. 左右双阵营独立答题解锁面板 (0..347 与 1413..1760, y=64..708)
# ==============================================================================
func _build_side_quiz_panel(side: String, rect: Rect2) -> void:
	var is_plant := (side == "plant")
	var accent := Color(0.28, 0.88, 0.48) if is_plant else Color(0.78, 0.46, 1.0)
	var panel_bg := Color(0.07, 0.14, 0.10, 1.0) if is_plant else Color(0.13, 0.09, 0.19, 1.0)

	var panel := Panel.new()
	panel.position = rect.position
	panel.size = rect.size
	var psb := _make_box(panel_bg, accent.darkened(0.28), 2, 0, 8, 8)
	panel.add_theme_stylebox_override("panel", psb)
	ui_root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.position = Vector2(11, 8)
	vbox.size = Vector2(rect.size.x - 22, rect.size.y - 16)
	vbox.add_theme_constant_override("separation", 5)
	panel.add_child(vbox)

	# 1) 阵营标题头 + 答题战绩胶囊
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	vbox.add_child(head)
	head.add_child(_make_icon_rect(TEX_SUN if is_plant else TEX_BRAIN, Vector2(24, 24)))

	var lbl_title := Label.new()
	lbl_title.text = "植物方独立答题区" if is_plant else "僵尸方独立答题区"
	lbl_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_title.add_theme_font_size_override("font_size", 18)
	lbl_title.add_theme_color_override("font_color", accent.lightened(0.28))
	head.add_child(lbl_title)

	var score_pill := PanelContainer.new()
	score_pill.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.06, 0.09, 0.9), accent.darkened(0.35), 1, 10, 8, 2))
	head.add_child(score_pill)
	var lbl_score := Label.new()
	lbl_score.text = "答对 0  答错 0"
	lbl_score.add_theme_font_size_override("font_size", 12)
	lbl_score.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0))
	score_pill.add_child(lbl_score)

	# 2) 新手引导 / 解锁总进度条
	var onboard_box := PanelContainer.new()
	onboard_box.custom_minimum_size = Vector2(0, 26)
	onboard_box.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.15, 0.05, 0.95), Color(0.92, 0.76, 0.25), 1, 6, 8, 3))
	vbox.add_child(onboard_box)
	var lbl_onboard := Label.new()
	lbl_onboard.text = "★ 第1步：先答对下方1题，立即解锁首张卡牌！"
	lbl_onboard.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_onboard.add_theme_font_size_override("font_size", 12)
	lbl_onboard.add_theme_color_override("font_color", Color(1.0, 0.92, 0.38))
	onboard_box.add_child(lbl_onboard)

	# 3) 当前待解锁目标展示卡（内嵌原版高清小卡包）
	var target_box := PanelContainer.new()
	target_box.custom_minimum_size = Vector2(0, 80)
	target_box.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.12, 0.94), accent.darkened(0.30), 1, 8, 8, 5))
	vbox.add_child(target_box)

	var target_hbox := HBoxContainer.new()
	target_hbox.add_theme_constant_override("separation", 10)
	target_box.add_child(target_hbox)

	var target_card_slot := Control.new()
	target_card_slot.custom_minimum_size = Vector2(50, 70)
	target_hbox.add_child(target_card_slot)

	var target_info := VBoxContainer.new()
	target_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	target_info.alignment = BoxContainer.ALIGNMENT_CENTER
	target_info.add_theme_constant_override("separation", 3)
	target_hbox.add_child(target_info)

	var t_name_row := HBoxContainer.new()
	t_name_row.add_theme_constant_override("separation", 5)
	target_info.add_child(t_name_row)
	var target_badge_ico := _make_icon_rect(ICO_TARGET, Vector2(18, 18))
	t_name_row.add_child(target_badge_ico)

	var lbl_target_name := Label.new()
	lbl_target_name.text = "待解锁：普通豌豆射手"
	lbl_target_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_target_name.add_theme_font_size_override("font_size", 15)
	lbl_target_name.add_theme_color_override("font_color", Color(1.0, 0.92, 0.36))
	t_name_row.add_child(lbl_target_name)

	var lbl_target_desc := Label.new()
	lbl_target_desc.text = "点击上方其它未解锁卡可自由切换优先解锁目标"
	lbl_target_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_target_desc.add_theme_font_size_override("font_size", 11)
	lbl_target_desc.add_theme_color_override("font_color", Color(0.76, 0.85, 0.94))
	target_info.add_child(lbl_target_desc)

	# 4) 高对比度羊皮卷/暗石专属题目框
	var q_box := PanelContainer.new()
	q_box.custom_minimum_size = Vector2(0, 98)
	q_box.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.13, 0.98), accent, 2, 8, 10, 6))
	vbox.add_child(q_box)

	var q_vbox := VBoxContainer.new()
	q_vbox.add_theme_constant_override("separation", 4)
	q_box.add_child(q_vbox)

	var q_head := HBoxContainer.new()
	q_vbox.add_child(q_head)
	var lbl_q_tag := Label.new()
	lbl_q_tag.text = "◆ 专属考题（双方异题防偷看）"
	lbl_q_tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_q_tag.add_theme_font_size_override("font_size", 12)
	lbl_q_tag.add_theme_color_override("font_color", accent.lightened(0.32))
	q_head.add_child(lbl_q_tag)

	var btn_skip := Button.new()
	btn_skip.text = "换题"
	btn_skip.icon = ICO_REFRESH
	btn_skip.custom_minimum_size = Vector2(68, 25)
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
	lbl_question.custom_minimum_size = Vector2(0, 56)
	lbl_question.add_theme_font_size_override("font_size", 17)
	lbl_question.add_theme_color_override("font_color", Color(1.0, 0.99, 0.94))
	q_vbox.add_child(lbl_question)

	# 5) 智能快捷选项栏（ABCD秒选 或 中文词条免打字4选1）
	var choices_hbox := HBoxContainer.new()
	choices_hbox.custom_minimum_size = Vector2(0, 32)
	choices_hbox.add_theme_constant_override("separation", 5)
	vbox.add_child(choices_hbox)

	# 6) 显眼答案输入框 + 提交按钮
	var ans_hbox := HBoxContainer.new()
	ans_hbox.add_theme_constant_override("separation", 6)
	vbox.add_child(ans_hbox)

	var ans_input := LineEdit.new()
	ans_input.placeholder_text = "鼠标点击下方选项或数字键..."
	ans_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ans_input.custom_minimum_size = Vector2(0, 42)
	ans_input.add_theme_font_size_override("font_size", 17)
	ans_input.text_submitted.connect(func(_t): _submit_side_answer(side))
	ans_hbox.add_child(ans_input)

	var btn_submit := Button.new()
	btn_submit.text = "提交解锁"
	btn_submit.icon = ICO_CHECK
	btn_submit.custom_minimum_size = Vector2(104, 42)
	btn_submit.focus_mode = Control.FOCUS_NONE
	btn_submit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(
		btn_submit,
		Color(0.15, 0.55, 0.28) if is_plant else Color(0.46, 0.22, 0.68),
		accent
	)
	btn_submit.pressed.connect(func(): _submit_side_answer(side))
	ans_hbox.add_child(btn_submit)

	# 7) 答题即时反馈条（带状态图标）
	var fb_row := HBoxContainer.new()
	fb_row.custom_minimum_size = Vector2(0, 22)
	fb_row.add_theme_constant_override("separation", 5)
	vbox.add_child(fb_row)

	var fb_icon := _make_icon_rect(ICO_TARGET, Vector2(18, 18))
	fb_row.add_child(fb_icon)

	var lbl_feedback := Label.new()
	lbl_feedback.text = "鼠标点击作答，答对1题永久解锁目标卡！"
	lbl_feedback.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_feedback.clip_text = true
	lbl_feedback.add_theme_font_size_override("font_size", 13)
	lbl_feedback.add_theme_color_override("font_color", Color(0.80, 0.90, 0.98))
	fb_row.add_child(lbl_feedback)

	# 8) 4x5 纯鼠标点按数字与选项键盘（全程无需触碰物理键盘）
	var pad_grid := GridContainer.new()
	pad_grid.columns = 5
	pad_grid.add_theme_constant_override("h_separation", 4)
	pad_grid.add_theme_constant_override("v_separation", 4)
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
		kb.custom_minimum_size = Vector2(0, 34)
		kb.focus_mode = Control.FOCUS_NONE
		kb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		kb.add_theme_font_size_override("font_size", 13 if k_txt.length() >= 2 else 15)
		if k_txt in ["A", "B", "C", "D"]:
			_apply_btn_color(kb, Color(0.18, 0.32, 0.50), Color(0.42, 0.68, 0.95))
		elif k_txt in ["清空", "退格"]:
			_apply_btn_color(kb, Color(0.38, 0.19, 0.21), Color(0.72, 0.38, 0.42))
		elif k_txt == "确定":
			_apply_btn_color(kb, Color(0.16, 0.52, 0.28) if is_plant else Color(0.44, 0.22, 0.66), accent)
		kb.pressed.connect(_on_keypad_pressed.bind(side, k_txt))
		pad_grid.add_child(kb)

	# 9) 底部纯鼠标战术操作区
	if not is_plant:
		zombie_row_buttons.clear()
		var row_bar := HBoxContainer.new()
		row_bar.add_theme_constant_override("separation", 4)
		vbox.add_child(row_bar)
		for r in range(5):
			var rb := Button.new()
			rb.text = "放%d行" % (r + 1)
			rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rb.custom_minimum_size = Vector2(0, 36)
			rb.focus_mode = Control.FOCUS_NONE
			rb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			rb.add_theme_font_size_override("font_size", 13)
			_apply_btn_color(rb, Color(0.30, 0.16, 0.46), Color(0.68, 0.40, 0.92))
			var row_idx := r
			rb.pressed.connect(func():
				_release_text_focus()
				game.try_spawn_zombie_in_row(row_idx)
			)
			row_bar.add_child(rb)
			zombie_row_buttons.append(rb)

		var lbl_z_hint := Label.new()
		lbl_z_hint.text = "纯鼠标部署：点击上方已解锁僵尸卡 → 直接点击草坪右侧紫色区域任意行，或点击上方【放1~5行】投放（右键取消选中）"
		lbl_z_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_z_hint.add_theme_font_size_override("font_size", 11)
		lbl_z_hint.add_theme_color_override("font_color", Color(0.80, 0.72, 0.92))
		vbox.add_child(lbl_z_hint)
	else:
		btn_cancel_hand = Button.new()
		btn_cancel_hand.text = "放下当前选中的卡牌 / 铲子（或按鼠标右键）"
		btn_cancel_hand.icon = ICO_CROSS
		btn_cancel_hand.custom_minimum_size = Vector2(0, 32)
		btn_cancel_hand.focus_mode = Control.FOCUS_NONE
		btn_cancel_hand.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn_cancel_hand.add_theme_font_size_override("font_size", 12)
		btn_cancel_hand.pressed.connect(func(): game.clear_hand_selection())
		vbox.add_child(btn_cancel_hand)

		var lbl_p_hint := Label.new()
		lbl_p_hint.text = "纯鼠标部署：点击上方已解锁植物卡 → 点击左侧绿区草坪（1~5列）种植；点铲子再点植物可铲除。同行无僵尸时子弹直击僵尸水晶！"
		lbl_p_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_p_hint.add_theme_font_size_override("font_size", 11)
		lbl_p_hint.add_theme_color_override("font_color", Color(0.76, 0.94, 0.80))
		vbox.add_child(lbl_p_hint)

	side_ui[side] = {
		"score": lbl_score,
		"onboard_box": onboard_box,
		"onboard_lbl": lbl_onboard,
		"target_slot": target_card_slot,
		"target_ico": target_badge_ico,
		"target_name": lbl_target_name,
		"target_desc": lbl_target_desc,
		"question": lbl_question,
		"choices_box": choices_hbox,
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
		ui["feedback"].text = "请先输入答案再提交！"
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
			ui["feedback"].text = "答对！已解锁【%s】+%d资源！" % [res["name"], res["gift"]]
			_bounce_unlocked_card(side, int(res.get("id", -1)))
		elif rtype == "progress":
			ui["feedback"].text = "答对！【%s】解锁进度 %d/%d" % [res["name"], res["cur"], res["need"]]
		elif rtype == "bonus":
			ui["feedback"].text = "答对！全卡已开，奖励 +%d %s！" % [res["amount"], res["res"]]
		ui["feedback"].add_theme_color_override("font_color", Color(0.40, 1.0, 0.56))
		_refresh_side_question(side)
		_refresh_all_state()
	else:
		(ui["fb_icon"] as TextureRect).texture = ICO_CROSS
		ui["feedback"].text = "答案不对，未解锁卡牌，请再算算！"
		ui["feedback"].add_theme_color_override("font_color", Color(1.0, 0.44, 0.44))
		_shake_control(ui["ans_row"])
		SoundManager.play_other_SFX("buzzer")
		_refresh_quiz_scores()


func _shake_control(ctrl: Control) -> void:
	if not is_instance_valid(ctrl):
		return
	var base_x := ctrl.position.x
	var tw := create_tween()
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
	tw.tween_property(root, "scale", Vector2(1.22, 1.22), 0.12).set_ease(Tween.EASE_OUT)
	tw.tween_property(root, "scale", Vector2.ONE, 0.16).set_ease(Tween.EASE_IN_OUT)


func _refresh_side_question(side: String) -> void:
	var ui: Dictionary = side_ui[side]
	var cur = PvpSession.current_q.get(side)
	if cur == null:
		cur = PvpSession.next_question(side)
	ui["question"].text = str(cur.get("q", ""))

	var cbox: HBoxContainer = ui["choices_box"]
	for ch in cbox.get_children():
		ch.queue_free()

	var choices: Array = cur.get("choices", [])
	var cmode := str(cur.get("choice_mode", "keypad"))
	if choices.size() >= 2:
		var lbl_fast := Label.new()
		lbl_fast.text = "秒点:"
		lbl_fast.add_theme_font_size_override("font_size", 12)
		lbl_fast.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0))
		cbox.add_child(lbl_fast)
		for opt in choices:
			var b := Button.new()
			b.text = ("选 " + str(opt)) if cmode == "abcd" else str(opt)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 32)
			b.focus_mode = Control.FOCUS_NONE
			b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			b.clip_text = true
			b.add_theme_font_size_override("font_size", 14)
			_apply_btn_color(b, Color(0.20, 0.38, 0.62), Color(0.52, 0.80, 1.0))
			b.pressed.connect(func():
				(ui["input"] as LineEdit).text = str(opt)
				_submit_side_answer(side)
			)
			cbox.add_child(b)
	else:
		var lbl_tip := Label.new()
		lbl_tip.text = "◆ 鼠标点按下方数字键作答（顶栏可切全四选一）"
		lbl_tip.add_theme_font_size_override("font_size", 12)
		lbl_tip.add_theme_color_override("font_color", Color(0.68, 0.82, 0.94))
		cbox.add_child(lbl_tip)
	_refresh_quiz_scores()


func _refresh_quiz_scores() -> void:
	var qs := PvpSession.quiz_stats
	side_ui["plant"]["score"].text = "答对 %d  答错 %d" % [qs["plant_correct"], qs["plant_wrong"]]
	side_ui["zombie"]["score"].text = "答对 %d  答错 %d" % [qs["zombie_correct"], qs["zombie_wrong"]]


# ==============================================================================
# 4. 中央战场顶部原版对称卡槽托盘 + 双水晶动态残影血条 (x=347..1413, y=64..186)
# ==============================================================================
func _build_center_arena_hud() -> void:
	var hud_bg := Panel.new()
	hud_bg.position = Vector2(347, 64)
	hud_bg.size = Vector2(1066, 122)
	hud_bg.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.11, 0.16, 0.97), Color(0.30, 0.38, 0.48, 0.95), 1, 0, 0, 0))
	ui_root.add_child(hud_bg)

	# 1) 左侧原版木质植物卡槽托盘 (488 x 87)
	var p_tray := TextureRect.new()
	p_tray.texture = TEX_PLANT_BANK
	p_tray.position = Vector2(4, 2)
	p_tray.size = Vector2(488, 87)
	p_tray.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p_tray.stretch_mode = TextureRect.STRETCH_SCALE
	hud_bg.add_child(p_tray)

	lbl_sun_val = Label.new()
	lbl_sun_val.text = "150"
	lbl_sun_val.position = Vector2(11, 59)
	lbl_sun_val.size = Vector2(62, 24)
	lbl_sun_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_sun_val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_sun_val.add_theme_font_size_override("font_size", 16)
	lbl_sun_val.add_theme_color_override("font_color", Color(0.12, 0.08, 0.02))
	p_tray.add_child(lbl_sun_val)

	var p_cards_hbox := HBoxContainer.new()
	p_cards_hbox.position = Vector2(87, 8)
	p_cards_hbox.size = Vector2(392, 70)
	p_cards_hbox.add_theme_constant_override("separation", 6)
	p_tray.add_child(p_cards_hbox)

	for i in range(PvpSession.PLANT_ORDER.size()):
		var pid: int = PvpSession.PLANT_ORDER[i]
		var w := _create_authentic_card_widget("plant", pid, PLANT_HOTKEYS[i])
		p_cards_hbox.add_child(w["root"])
		plant_card_widgets[pid] = w

	# 2) 中间原版铲子槽 (ShovelBank 62x72)
	shovel_holder = Panel.new()
	shovel_holder.position = Vector2(500, 9)
	shovel_holder.size = Vector2(66, 72)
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
	shovel_icon_rect.position = Vector2(6, 4)
	shovel_icon_rect.size = Vector2(54, 58)
	shovel_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shovel_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shovel_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shovel_holder.add_child(shovel_icon_rect)

	var sh_hk := Label.new()
	sh_hk.text = "铲子"
	sh_hk.position = Vector2(2, 53)
	sh_hk.size = Vector2(62, 17)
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
	btn_shovel.tooltip_text = "鼠标点击拿起铲子，再点草坪上的植物即可铲除（右键放下）"
	btn_shovel.pressed.connect(func():
		_release_text_focus()
		game.toggle_pvp_shovel()
	)
	shovel_holder.add_child(btn_shovel)

	# 3) 右侧对称暗晶僵尸卡槽托盘 (488 x 87)
	var z_tray := TextureRect.new()
	z_tray.texture = TEX_ZOMBIE_BANK
	z_tray.position = Vector2(574, 2)
	z_tray.size = Vector2(488, 87)
	z_tray.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	z_tray.stretch_mode = TextureRect.STRETCH_SCALE
	hud_bg.add_child(z_tray)

	var z_cards_hbox := HBoxContainer.new()
	z_cards_hbox.position = Vector2(12, 8)
	z_cards_hbox.size = Vector2(392, 70)
	z_cards_hbox.add_theme_constant_override("separation", 6)
	z_tray.add_child(z_cards_hbox)

	for i in range(PvpSession.ZOMBIE_ORDER.size()):
		var zid: int = PvpSession.ZOMBIE_ORDER[i]
		var w := _create_authentic_card_widget("zombie", zid, ZOMBIE_HOTKEYS[i])
		z_cards_hbox.add_child(w["root"])
		zombie_card_widgets[zid] = w

	lbl_brain_val = Label.new()
	lbl_brain_val.text = "150"
	lbl_brain_val.position = Vector2(414, 59)
	lbl_brain_val.size = Vector2(64, 24)
	lbl_brain_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_brain_val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_brain_val.add_theme_font_size_override("font_size", 16)
	lbl_brain_val.add_theme_color_override("font_color", Color(0.14, 0.05, 0.24))
	z_tray.add_child(lbl_brain_val)

	# 4) 第二排：双基地水晶 Boss 级动态残影血条 (y=91..119)
	var hp_row := HBoxContainer.new()
	hp_row.position = Vector2(8, 91)
	hp_row.size = Vector2(1050, 28)
	hp_row.add_theme_constant_override("separation", 8)
	hud_bg.add_child(hp_row)

	hp_row.add_child(_make_icon_rect(TEX_PLANT_CRYSTAL, Vector2(20, 28)))

	var p_bar_wrap := Control.new()
	p_bar_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_bar_wrap.custom_minimum_size = Vector2(0, 24)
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
	lbl_plant_crystal.add_theme_font_size_override("font_size", 13)
	lbl_plant_crystal.add_theme_color_override("font_color", Color.WHITE)
	lbl_plant_crystal.add_theme_color_override("font_outline_color", Color(0.03, 0.12, 0.05))
	lbl_plant_crystal.add_theme_constant_override("outline_size", 3)
	p_bar_wrap.add_child(lbl_plant_crystal)

	var lbl_vs := Label.new()
	lbl_vs.text = "★ VS ★"
	lbl_vs.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_vs.add_theme_font_size_override("font_size", 14)
	lbl_vs.add_theme_color_override("font_color", Color(1.0, 0.88, 0.32))
	hp_row.add_child(lbl_vs)

	var z_bar_wrap := Control.new()
	z_bar_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	z_bar_wrap.custom_minimum_size = Vector2(0, 24)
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
	lbl_zombie_crystal.add_theme_font_size_override("font_size", 13)
	lbl_zombie_crystal.add_theme_color_override("font_color", Color.WHITE)
	lbl_zombie_crystal.add_theme_color_override("font_outline_color", Color(0.12, 0.03, 0.18))
	lbl_zombie_crystal.add_theme_constant_override("outline_size", 3)
	z_bar_wrap.add_child(lbl_zombie_crystal)

	hp_row.add_child(_make_icon_rect(TEX_ZOMBIE_CRYSTAL, Vector2(20, 28)))

	# 暂停横幅提示
	pause_banner = PanelContainer.new()
	pause_banner.visible = false
	pause_banner.position = Vector2(650, 390)
	pause_banner.size = Vector2(460, 72)
	pause_banner.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.09, 0.15, 0.95), Color(1.0, 0.84, 0.26), 3, 12, 18, 12))
	ui_root.add_child(pause_banner)
	var lbl_pause := Label.new()
	lbl_pause.text = "◆ 课堂对战已暂停（点击右上角【继续】恢复战斗）"
	lbl_pause.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_pause.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_pause.add_theme_font_size_override("font_size", 17)
	lbl_pause.add_theme_color_override("font_color", Color(1.0, 0.92, 0.36))
	pause_banner.add_child(lbl_pause)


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


func _create_authentic_card_widget(side: String, cid: int, _hotkey: String) -> Dictionary:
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

	# 冷却进度帘幕 + 倒计时秒数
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

	# 未解锁遮罩层（带高清锁头/准星图标）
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

	# 选中/待解锁边框高亮
	var border_panel := Panel.new()
	border_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	border_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border_panel.visible = false
	root.add_child(border_panel)

	# 顶层透明交互按钮
	var btn := Button.new()
	btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.pressed.connect(func():
		_release_text_focus()
		game.click_pvp_card(side, cid)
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
# 5. 底部游戏外专门数值调整框 (x=0..1760, y=708..1020)
# ==============================================================================
func _build_bottom_tuning_panel() -> void:
	var panel := Panel.new()
	panel.position = Vector2(0, 708)
	panel.size = Vector2(1760, 312)
	panel.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.11, 0.16, 1.0), Color(0.34, 0.46, 0.64, 1.0), 2, 0, 10, 6))
	ui_root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.position = Vector2(12, 6)
	vbox.size = Vector2(1736, 300)
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	# 标题栏 + 分类Tab + 课堂一键预设 + 导入导出
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	vbox.add_child(header)

	header.add_child(_make_icon_rect(ICO_SLIDERS, Vector2(22, 22)))
	var lbl_title := Label.new()
	lbl_title.text = "游戏外专门数值调整框:"
	lbl_title.add_theme_font_size_override("font_size", 16)
	lbl_title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.35))
	header.add_child(lbl_title)

	var tabs_def := [
		["plants", "7种植物数值"],
		["zombies", "7种僵尸数值"],
		["global", "双水晶与全局经济"],
	]
	for td in tabs_def:
		var tb := Button.new()
		tb.text = td[1]
		tb.custom_minimum_size = Vector2(132, 32)
		tb.focus_mode = Control.FOCUS_NONE
		var t_key: String = td[0]
		tb.pressed.connect(func():
			current_tuning_tab = t_key
			_rebuild_tuning_panel()
			SoundManager.play_other_SFX("tap")
		)
		header.add_child(tb)
		tab_buttons[t_key] = tb

	# 课堂一键节奏预设
	var sep_lbl := Label.new()
	sep_lbl.text = " | 课堂预设:"
	sep_lbl.add_theme_font_size_override("font_size", 12)
	sep_lbl.add_theme_color_override("font_color", Color(0.75, 0.85, 0.96))
	header.add_child(sep_lbl)

	var presets := [
		["standard", "标准平衡局", Color(0.16, 0.34, 0.48), Color(0.38, 0.72, 0.96)],
		["blitz", "3分钟闪电局", Color(0.42, 0.28, 0.12), Color(0.95, 0.68, 0.26)],
		["endurance", "持久拉锯局", Color(0.24, 0.32, 0.22), Color(0.52, 0.82, 0.48)],
		["all_unlocked", "全卡解锁体验", Color(0.36, 0.20, 0.48), Color(0.78, 0.48, 0.98)],
	]
	for pr in presets:
		var pb := Button.new()
		pb.text = pr[1]
		pb.custom_minimum_size = Vector2(98, 30)
		pb.focus_mode = Control.FOCUS_NONE
		pb.add_theme_font_size_override("font_size", 12)
		_apply_btn_color(pb, pr[2], pr[3])
		var pid_str: String = pr[0]
		var pname: String = pr[1]
		pb.pressed.connect(func():
			PvpSession.apply_classroom_preset(pid_str)
			_rebuild_tuning_panel()
			lbl_tuning_status.text = "★ 已应用【%s】（重开一局可完整体验开局经济）" % pname
			SoundManager.play_other_SFX("points")
		)
		header.add_child(pb)

	lbl_tuning_status = Label.new()
	lbl_tuning_status.text = "改数立即生效并自动保存"
	lbl_tuning_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_tuning_status.clip_text = true
	lbl_tuning_status.add_theme_font_size_override("font_size", 12)
	lbl_tuning_status.add_theme_color_override("font_color", Color(0.58, 0.92, 0.68))
	header.add_child(lbl_tuning_status)

	var btn_export := Button.new()
	btn_export.text = "导出JSON"
	btn_export.custom_minimum_size = Vector2(88, 30)
	btn_export.focus_mode = Control.FOCUS_NONE
	btn_export.add_theme_font_size_override("font_size", 12)
	btn_export.pressed.connect(func(): file_dialog_export_stats.popup_centered(Vector2i(760, 500)))
	header.add_child(btn_export)

	var btn_import := Button.new()
	btn_import.text = "导入JSON"
	btn_import.custom_minimum_size = Vector2(88, 30)
	btn_import.focus_mode = Control.FOCUS_NONE
	btn_import.add_theme_font_size_override("font_size", 12)
	btn_import.pressed.connect(func(): file_dialog_import_stats.popup_centered(Vector2i(760, 500)))
	header.add_child(btn_import)

	var btn_reset_cfg := Button.new()
	btn_reset_cfg.text = "恢复默认"
	btn_reset_cfg.icon = ICO_REFRESH
	btn_reset_cfg.custom_minimum_size = Vector2(98, 30)
	btn_reset_cfg.focus_mode = Control.FOCUS_NONE
	btn_reset_cfg.add_theme_font_size_override("font_size", 12)
	_apply_btn_color(btn_reset_cfg, Color(0.45, 0.20, 0.20), Color(0.88, 0.42, 0.42))
	btn_reset_cfg.pressed.connect(func():
		PvpSession.reset_stats_to_default()
		_rebuild_tuning_panel()
		lbl_tuning_status.text = "★ 已恢复全部默认数值！"
	)
	header.add_child(btn_reset_cfg)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	tuning_grid = GridContainer.new()
	tuning_grid.columns = 4
	tuning_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tuning_grid.add_theme_constant_override("h_separation", 8)
	tuning_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(tuning_grid)


func _rebuild_tuning_panel() -> void:
	_is_rebuilding_tuning = true
	for k in tab_buttons.keys():
		var active: bool = (str(k) == current_tuning_tab)
		var b: Button = tab_buttons[k]
		if active:
			_apply_btn_color(b, Color(0.18, 0.46, 0.74), Color(0.58, 0.88, 1.0))
		else:
			_apply_btn_color(b, Color(0.15, 0.19, 0.26), Color(0.30, 0.38, 0.50), Color(0.80, 0.86, 0.94))

	for ch in tuning_grid.get_children():
		ch.queue_free()

	if current_tuning_tab == "plants":
		var p_fields := {
			1: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["damage", "豌豆伤害", 1, 2000, 1], ["attack_cd", "射击间隔", 0.3, 10, 0.1], ["unlock_questions", "解锁题数", 1, 10, 1]],
			23: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["fire_damage", "火球伤害", 1, 2000, 2], ["unlock_questions", "解锁题数", 1, 10, 1]],
			6: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["damage", "冰豆伤害", 1, 2000, 1], ["attack_cd", "射击间隔", 0.3, 10, 0.1], ["unlock_questions", "解锁题数", 1, 10, 1]],
			35: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["damage", "玉米粒伤", 1, 2000, 1], ["butter_damage", "黄油伤害", 1, 2000, 2], ["butter_chance", "黄油概率", 0.0, 1.0, 0.05], ["butter_stun_sec", "定身秒数", 0.5, 20.0, 0.5], ["attack_cd", "投掷间隔", 0.3, 10, 0.1]],
			18: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["damage", "压扁伤害", 50, 20000, 50], ["unlock_questions", "解锁题数", 1, 10, 1]],
			4: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "坚果血量", 100, 50000, 100], ["unlock_questions", "解锁题数", 1, 10, 1]],
			40: [["cost", "阳光消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "植物血量", 20, 20000, 10], ["damage", "西瓜主伤", 5, 5000, 5], ["splash_damage", "溅射总伤", 0, 5000, 5], ["attack_cd", "投掷间隔", 0.3, 10, 0.1]],
		}
		for pid in PvpSession.PLANT_ORDER:
			var dict_ref: Dictionary = PvpSession.cfg["plants"][str(pid)]
			tuning_grid.add_child(_create_unit_tuning_card("plant", pid, dict_ref, PLANT_ROLES[pid], p_fields[pid], Color(0.24, 0.72, 0.40)))

	elif current_tuning_tab == "zombies":
		var z_fields := {
			1: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["bite_dps", "啃咬秒伤", 10, 2000, 10], ["crystal_dmg", "水晶单伤", 5, 2000, 5]],
			3: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["armor_hp", "路障护甲", 0, 20000, 20], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["crystal_dmg", "水晶单伤", 5, 2000, 5]],
			5: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["armor_hp", "铁桶护甲", 0, 30000, 50], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["crystal_dmg", "水晶单伤", 5, 2000, 5]],
			4: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["bite_dps", "啃咬秒伤", 10, 2000, 10], ["crystal_dmg", "水晶单伤", 5, 2000, 5]],
			16: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["early_prob", "早爆率%", 0, 100, 5], ["crystal_dmg", "炸水晶伤", 10, 5000, 20]],
			6: [["cost", "大脑消耗", 0, 2000, 5], ["cooldown", "冷却秒数", 0.5, 60, 0.5], ["hp", "本体血量", 20, 20000, 10], ["armor_hp", "报纸护甲", 0, 10000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["crystal_dmg", "水晶单伤", 5, 2000, 5]],
			24: [["cost", "大脑消耗", 0, 3000, 10], ["cooldown", "冷却秒数", 0.5, 90, 0.5], ["hp", "巨人血量", 100, 50000, 100], ["imp_hp", "小鬼血量", 20, 5000, 10], ["speed_scale", "移速倍率", 0.2, 4.0, 0.1], ["crystal_dmg", "砸水晶伤", 20, 5000, 20]],
		}
		for zid in PvpSession.ZOMBIE_ORDER:
			var dict_ref: Dictionary = PvpSession.cfg["zombies"][str(zid)]
			tuning_grid.add_child(_create_unit_tuning_card("zombie", zid, dict_ref, ZOMBIE_ROLES[zid], z_fields[zid], Color(0.70, 0.40, 0.96)))

	else:
		var g_ref: Dictionary = PvpSession.cfg["global"]
		var groups := [
			["◆ 基地双水晶配置", [
				["plant_crystal_max_hp", "植物水晶总血量", 100, 50000, 100],
				["zombie_crystal_max_hp", "僵尸水晶总血量", 100, 50000, 100],
				["bullet_to_crystal_mult", "植物打水晶倍率", 0.1, 10.0, 0.1],
			]],
			["◆ 植物方阳光经济", [
				["initial_sun", "开局初始阳光", 0, 9999, 25],
				["sun_regen_amount", "每次恢复阳光", 0, 500, 5],
				["sun_regen_sec", "恢复间隔秒数", 0.5, 60.0, 0.5],
			]],
			["◆ 僵尸方大脑经济", [
				["initial_brain", "开局初始大脑", 0, 9999, 25],
				["brain_regen_amount", "每次恢复大脑", 0, 500, 5],
				["brain_regen_sec", "恢复间隔秒数", 0.5, 60.0, 0.5],
			]],
			["◆ 课堂答题激励配置", [
				["unlock_gift_res", "解锁赠礼资源", 0, 1000, 5],
				["quiz_bonus_sun", "满卡答对奖阳光", 0, 1000, 5],
				["quiz_bonus_brain", "满卡答对奖大脑", 0, 1000, 5],
			]],
		]
		for grp in groups:
			tuning_grid.add_child(_create_global_tuning_card(str(grp[0]), g_ref, grp[1]))

	_is_rebuilding_tuning = false


func _create_unit_tuning_card(side: String, cid: int, dict_ref: Dictionary, role_txt: String, fields: Array, border_col: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.custom_minimum_size = Vector2(418, 0)
	pc.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.12, 0.97), border_col.darkened(0.22), 1, 8, 8, 6))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	pc.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	v.add_child(top)

	# 缩略原版小卡包展示
	var mini_holder := Control.new()
	mini_holder.custom_minimum_size = Vector2(33, 44)
	top.add_child(mini_holder)
	var mini_card := _instantiate_native_seed_card(side, cid)
	if mini_card != null:
		mini_card.scale = Vector2(0.64, 0.64)
		mini_holder.add_child(mini_card)
		_style_embedded_card_when_ready(mini_card, side, false, 0)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 1)
	top.add_child(title_col)

	var lbl_n := Label.new()
	lbl_n.text = str(dict_ref.get("name", ""))
	lbl_n.add_theme_font_size_override("font_size", 14)
	lbl_n.add_theme_color_override("font_color", border_col.lightened(0.35))
	title_col.add_child(lbl_n)

	var lbl_role := Label.new()
	lbl_role.text = "定位：" + role_txt
	lbl_role.add_theme_font_size_override("font_size", 11)
	lbl_role.add_theme_color_override("font_color", Color(0.66, 0.76, 0.88))
	title_col.add_child(lbl_role)

	var cb := CheckBox.new()
	cb.text = "开局解锁"
	cb.button_pressed = bool(dict_ref.get("start_unlocked", false))
	cb.focus_mode = Control.FOCUS_NONE
	cb.add_theme_font_size_override("font_size", 11)
	cb.toggled.connect(func(pressed: bool):
		if _is_rebuilding_tuning:
			return
		dict_ref["start_unlocked"] = pressed
		PvpSession.save_stats()
		lbl_tuning_status.text = "★ 已保存【%s】开局解锁设置" % dict_ref.get("name", "")
	)
	top.add_child(cb)

	var btn_rst := Button.new()
	btn_rst.text = "重置"
	btn_rst.custom_minimum_size = Vector2(46, 24)
	btn_rst.focus_mode = Control.FOCUS_NONE
	btn_rst.add_theme_font_size_override("font_size", 11)
	var cat_key := "plants" if side == "plant" else "zombies"
	btn_rst.pressed.connect(func():
		PvpSession.reset_single_unit(cat_key, str(cid))
		_rebuild_tuning_panel()
		lbl_tuning_status.text = "★ 已重置【%s】默认属性" % dict_ref.get("name", "")
	)
	top.add_child(btn_rst)

	var fg := GridContainer.new()
	fg.columns = 2
	fg.add_theme_constant_override("h_separation", 8)
	fg.add_theme_constant_override("v_separation", 4)
	v.add_child(fg)

	for f in fields:
		fg.add_child(_create_spin_field(dict_ref, str(f[0]), str(f[1]), float(f[2]), float(f[3]), float(f[4])))

	return pc


func _create_global_tuning_card(title: String, dict_ref: Dictionary, fields: Array) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.custom_minimum_size = Vector2(418, 0)
	pc.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.13, 0.97), Color(0.36, 0.64, 0.90), 1, 8, 10, 8))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	pc.add_child(v)

	var lbl := Label.new()
	lbl.text = title
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	v.add_child(lbl)

	for f in fields:
		v.add_child(_create_spin_field(dict_ref, str(f[0]), str(f[1]), float(f[2]), float(f[3]), float(f[4])))

	return pc


func _create_spin_field(dict_ref: Dictionary, field_key: String, label_txt: String, min_v: float, max_v: float, step_v: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 3)

	var lbl := Label.new()
	lbl.text = label_txt
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color(0.84, 0.90, 0.97))
	row.add_child(lbl)

	var is_int := (step_v >= 1.0)
	var cur_val := float(dict_ref.get(field_key, min_v))

	var btn_dec := Button.new()
	btn_dec.text = "-"
	btn_dec.custom_minimum_size = Vector2(24, 26)
	btn_dec.focus_mode = Control.FOCUS_NONE
	btn_dec.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_dec.add_theme_font_size_override("font_size", 14)
	_apply_btn_color(btn_dec, Color(0.28, 0.18, 0.22), Color(0.62, 0.38, 0.46))
	row.add_child(btn_dec)

	var val_box := LineEdit.new()
	val_box.custom_minimum_size = Vector2(56, 26)
	val_box.alignment = HORIZONTAL_ALIGNMENT_CENTER
	val_box.add_theme_font_size_override("font_size", 12)
	val_box.text = str(roundi(cur_val)) if is_int else ("%.2f" % cur_val).trim_suffix("0").trim_suffix(".")
	row.add_child(val_box)

	var btn_inc := Button.new()
	btn_inc.text = "+"
	btn_inc.custom_minimum_size = Vector2(24, 26)
	btn_inc.focus_mode = Control.FOCUS_NONE
	btn_inc.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_inc.add_theme_font_size_override("font_size", 14)
	_apply_btn_color(btn_inc, Color(0.16, 0.36, 0.26), Color(0.38, 0.78, 0.56))
	row.add_child(btn_inc)

	var apply_val := func(new_raw: float):
		var clamped := clampf(new_raw, min_v, max_v)
		var final_v = int(roundi(clamped)) if is_int else snappedf(clamped, 0.01)
		dict_ref[field_key] = final_v
		val_box.text = str(final_v)
		if not _is_rebuilding_tuning:
			PvpSession.save_stats()
			lbl_tuning_status.text = "★ 鼠标已调【%s = %s】" % [label_txt, str(final_v)]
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
# 6. 题库管理弹窗 + 课堂规则指南弹窗 + 原版光芒奖杯结算窗 + 文件选择器
# ==============================================================================
func _build_modals_and_dialogs() -> void:
	# 1) 批量题库弹窗
	bank_modal = ColorRect.new()
	bank_modal.visible = false
	bank_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	bank_modal.color = Color(0, 0, 0, 0.74)
	ui_root.add_child(bank_modal)

	var bm_box := PanelContainer.new()
	bm_box.position = Vector2(380, 120)
	bm_box.size = Vector2(1000, 760)
	bm_box.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.12, 0.18, 0.99), Color(0.45, 0.74, 1.0), 2, 14, 20, 18))
	bank_modal.add_child(bm_box)

	var bm_v := VBoxContainer.new()
	bm_v.add_theme_constant_override("separation", 10)
	bm_box.add_child(bm_v)

	var bm_head := HBoxContainer.new()
	bm_head.add_theme_constant_override("separation", 8)
	bm_v.add_child(bm_head)
	bm_head.add_child(_make_icon_rect(ICO_FOLDER, Vector2(26, 26)))

	var bm_title := Label.new()
	bm_title.text = "课堂题库批量导入 / 在线编辑（兼容 .txt / .csv / .json，自动识别 UTF-8 与 Windows GBK）"
	bm_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bm_title.add_theme_font_size_override("font_size", 18)
	bm_title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	bm_head.add_child(bm_title)

	var btn_close_bm := Button.new()
	btn_close_bm.text = "关闭"
	btn_close_bm.icon = ICO_CROSS
	btn_close_bm.custom_minimum_size = Vector2(84, 34)
	btn_close_bm.pressed.connect(func(): bank_modal.visible = false)
	bm_head.add_child(btn_close_bm)

	var bm_desc := Label.new()
	bm_desc.text = "◆ 格式说明：每行一题，支持【题目|答案】、【题目,答案】(Excel另存CSV) 或【题目<Tab>答案】；同一题多个标准答案用 / 分隔（如 100/一百）。\n◆ 智能课堂适配：选择题写明 A.xx B.xx 会自动生成秒选键；中文词条答案会自动生成 4 选 1 候选键，双人同屏免抢拼音输入法！"
	bm_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bm_desc.add_theme_font_size_override("font_size", 13)
	bm_desc.add_theme_color_override("font_color", Color(0.78, 0.89, 0.98))
	bm_v.add_child(bm_desc)

	var bm_file_row := HBoxContainer.new()
	bm_file_row.add_theme_constant_override("separation", 8)
	bm_v.add_child(bm_file_row)

	var btn_pick_file := Button.new()
	btn_pick_file.text = "鼠标选择本地题库文件 (.txt/.csv/.json)"
	btn_pick_file.icon = ICO_FOLDER
	btn_pick_file.custom_minimum_size = Vector2(310, 36)
	btn_pick_file.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_pick_file, Color(0.18, 0.42, 0.68), Color(0.45, 0.76, 1.0))
	btn_pick_file.pressed.connect(func(): file_dialog_bank.popup_centered(Vector2i(800, 520)))
	bm_file_row.add_child(btn_pick_file)

	lbl_bank_modal_status = Label.new()
	lbl_bank_modal_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_bank_modal_status.add_theme_font_size_override("font_size", 14)
	lbl_bank_modal_status.add_theme_color_override("font_color", Color(0.44, 0.98, 0.58))
	bm_file_row.add_child(lbl_bank_modal_status)

	# 内置 5 套课堂分科题库：鼠标单击 1 下免打字直接切题库！
	var subj_row := HBoxContainer.new()
	subj_row.add_theme_constant_override("separation", 8)
	bm_v.add_child(subj_row)
	var lbl_subj := Label.new()
	lbl_subj.text = "鼠标一键切换内置分科题库:"
	lbl_subj.add_theme_font_size_override("font_size", 13)
	lbl_subj.add_theme_color_override("font_color", Color(1.0, 0.90, 0.38))
	subj_row.add_child(lbl_subj)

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
		sb_btn.custom_minimum_size = Vector2(132, 32)
		sb_btn.focus_mode = Control.FOCUS_NONE
		sb_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		sb_btn.add_theme_font_size_override("font_size", 13)
		_apply_btn_color(sb_btn, Color(0.22, 0.30, 0.44), Color(0.48, 0.68, 0.96))
		var skey: String = sd[0]
		var sname: String = sd[1]
		sb_btn.pressed.connect(func():
			var cnt := PvpSession.apply_subject_preset_bank(skey)
			_populate_bank_editor()
			lbl_bank_modal_status.text = "★ 已切换至【%s】（共 %d 题）！" % [sname, cnt]
			SoundManager.play_other_SFX("points")
		)
		subj_row.add_child(sb_btn)

	bank_text_edit = TextEdit.new()
	bank_text_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bank_text_edit.add_theme_font_size_override("font_size", 15)
	bm_v.add_child(bank_text_edit)

	var btn_save_bank := Button.new()
	btn_save_bank.text = "保存并立即启用上方全部题目"
	btn_save_bank.icon = ICO_CHECK
	btn_save_bank.custom_minimum_size = Vector2(0, 44)
	_apply_btn_color(btn_save_bank, Color(0.16, 0.54, 0.28), Color(0.40, 0.94, 0.56))
	btn_save_bank.add_theme_font_size_override("font_size", 17)
	btn_save_bank.pressed.connect(_on_save_bank_from_modal)
	bm_v.add_child(btn_save_bank)

	# 2) 课堂规则与双人操作指南弹窗
	guide_modal = ColorRect.new()
	guide_modal.visible = false
	guide_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	guide_modal.color = Color(0, 0, 0, 0.74)
	ui_root.add_child(guide_modal)

	var gm_box := PanelContainer.new()
	gm_box.position = Vector2(410, 150)
	gm_box.size = Vector2(940, 680)
	gm_box.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.12, 0.18, 0.99), Color(0.95, 0.78, 0.30), 2, 14, 24, 20))
	guide_modal.add_child(gm_box)

	var gm_v := VBoxContainer.new()
	gm_v.add_theme_constant_override("separation", 14)
	gm_box.add_child(gm_v)

	var gm_head := HBoxContainer.new()
	gm_v.add_child(gm_head)
	var gm_title := Label.new()
	gm_title.text = "★ 植物大战僵尸 · 课堂双人 PVP 全鼠标操作指南"
	gm_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gm_title.add_theme_font_size_override("font_size", 21)
	gm_title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
	gm_head.add_child(gm_title)

	var btn_close_gm := Button.new()
	btn_close_gm.text = "我知道了"
	btn_close_gm.icon = ICO_CHECK
	btn_close_gm.custom_minimum_size = Vector2(110, 36)
	_apply_btn_color(btn_close_gm, Color(0.16, 0.52, 0.28), Color(0.42, 0.92, 0.56))
	btn_close_gm.pressed.connect(func(): guide_modal.visible = false)
	gm_head.add_child(btn_close_gm)

	var gm_body := Label.new()
	gm_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gm_body.add_theme_font_size_override("font_size", 15)
	gm_body.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
	gm_body.text = """【一、核心胜负规则：双基地水晶 + 僵尸肉身挡子弹】
1. 植物方守护左侧【植物生命水晶】，僵尸方守护右侧【僵尸暗影水晶】，任一水晶血量归零即判负。
2. 植物种在草坪左半场（第 1~5 列）后会常态向右侧开火：
   · 若该行有僵尸推进，僵尸会优先替水晶挡下子弹与投掷物！
   · 若该行没有僵尸阻挡（画面出现“空行直击水晶”提示），植物子弹与西瓜/玉米会直接轰击右侧僵尸水晶扣血！
3. 僵尸从右半场向左推进，突破植物防线抵达左底线后将持续啃咬/重砸左侧植物水晶！

【二、模式 A 答题解锁机制（单机异题防偷看）】
1. 左右双方同时抽取不同题目，互不雷同。
2. 开局双方 7 张卡牌默认锁定；每答对 1 题即可永久解锁当前目标卡并获赠启动资源（答错不解锁）。
3. 鼠标点击顶部任意未解锁卡可随时切换“优先想解锁哪张王牌”；7 张卡全部解锁后，继续答题每次直接奖励大量阳光/大脑！

【三、100% 全鼠标 / 大屏触控操作流程（无需触碰物理键盘）】
1. 鼠标答题：选择题与中文题直接点击选项秒答；计算题用鼠标点按面板上的数字键（或开启顶栏【全四选一:开】实现全题 1 键秒点）！
2. 种植植物：鼠标点击顶部已解锁植物卡 → 点击草坪左半场绿色区域（第 1~5 列）即可种植；点【铲子】再点植物即可铲除。
3. 投放僵尸：鼠标点击顶部已解锁僵尸卡 → 直接点击草坪右半场紫色区域任意行（或右侧面板【放1~5行】）即可出兵。
4. 取消选卡：鼠标右键点击任意处，或左键点击左侧面板【放下当前选中的卡牌/铲子】按钮，即可随时取消选中！
5. 场外改数：底部专门数值面板每一项均配有鼠标【-】【+】微调按钮及 4 套课堂一键预设，全程零键盘操作！"""
	gm_v.add_child(gm_body)

	# 3) 游戏胜负结算弹窗（含原版旋转圣光 + 金杯）
	gameover_modal = ColorRect.new()
	gameover_modal.visible = false
	gameover_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	gameover_modal.color = Color(0, 0, 0, 0.72)
	ui_root.add_child(gameover_modal)

	var go_box := PanelContainer.new()
	go_box.position = Vector2(540, 230)
	go_box.size = Vector2(680, 440)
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

	var btn_again := Button.new()
	btn_again.text = "再战一局（重新随机发题）"
	btn_again.icon = ICO_REFRESH
	btn_again.custom_minimum_size = Vector2(280, 50)
	btn_again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_apply_btn_color(btn_again, Color(0.16, 0.56, 0.30), Color(0.45, 0.96, 0.58))
	btn_again.add_theme_font_size_override("font_size", 19)
	btn_again.pressed.connect(func(): game.restart_pvp_match())
	go_v.add_child(btn_again)

	# 4) 本地文件选择器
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
			lbl_bank_modal_status.text = "★ 成功从文件导入 %d 道题目！" % parsed.size()
		else:
			lbl_bank_modal_status.text = "文件中有效题目不足 2 道，请检查分隔符格式"
	)
	add_child(file_dialog_bank)

	file_dialog_export_stats = FileDialog.new()
	file_dialog_export_stats.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dialog_export_stats.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog_export_stats.use_native_dialog = true
	file_dialog_export_stats.current_file = "pvz_pvp_stats.json"
	file_dialog_export_stats.filters = PackedStringArray(["*.json ; 数值配置 JSON"])
	file_dialog_export_stats.file_selected.connect(func(path: String):
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(PvpSession.cfg, "\t"))
			f.close()
			lbl_tuning_status.text = "★ 已导出数值配置：%s" % path.get_file()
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
			_rebuild_tuning_panel()
			lbl_tuning_status.text = "★ 已导入数值配置：%s" % path.get_file()
		else:
			lbl_tuning_status.text = "JSON 格式解析失败"
	)
	add_child(file_dialog_import_stats)


func _open_bank_modal() -> void:
	_populate_bank_editor()
	lbl_bank_modal_status.text = "当前题库共有 %d 道题目" % PvpSession.bank.size()
	bank_modal.visible = true


func _populate_bank_editor() -> void:
	var lines := PackedStringArray()
	for item in PvpSession.bank:
		lines.append("%s|%s" % [item["q"], item["a"]])
	bank_text_edit.text = "\n".join(lines)


func _on_save_bank_from_modal() -> void:
	var parsed := PvpSession.parse_bank_text(bank_text_edit.text)
	if parsed.size() < 2:
		lbl_bank_modal_status.text = "至少需要 2 道有效题目才能确保双方题目不重复！"
		SoundManager.play_other_SFX("buzzer")
		return
	PvpSession.set_question_bank(parsed)
	lbl_bank_modal_status.text = "★ 成功保存并启用 %d 道题目！" % parsed.size()
	SoundManager.play_other_SFX("points")
	bank_modal.visible = false


func _on_bank_changed() -> void:
	_refresh_bank_count()
	_refresh_side_question("plant")
	_refresh_side_question("zombie")


func _refresh_bank_count() -> void:
	if is_instance_valid(btn_bank_import):
		btn_bank_import.text = "题库(%d题)" % PvpSession.bank.size()


# ==============================================================================
# 7. 实时界面状态同步与动态残影血条动画
# ==============================================================================
func _refresh_all_state() -> void:
	if not is_instance_valid(game):
		return
	lbl_sun_val.text = str(game.sun_amount)
	lbl_brain_val.text = str(game.brain_amount)

	# 铲子拿起/放下原版交互反馈
	shovel_icon_rect.visible = not game.is_shovel_selected
	if game.is_shovel_selected:
		shovel_holder.add_theme_stylebox_override("panel", _make_box(Color(0.85, 0.22, 0.22, 0.35), Color(1.0, 0.88, 0.25), 3, 6, 0, 0))
	else:
		shovel_holder.add_theme_stylebox_override("panel", _make_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 6, 0, 0))

	# 当前鼠标手持状态提示按钮
	if is_instance_valid(btn_cancel_hand):
		if game.is_shovel_selected:
			btn_cancel_hand.disabled = false
			btn_cancel_hand.text = "点击放下【铲子】（或按鼠标右键）"
			_apply_btn_color(btn_cancel_hand, Color(0.55, 0.22, 0.20), Color(1.0, 0.86, 0.28))
		elif game.selected_plant_id != -1:
			var pn := str(PvpSession.cfg["plants"][str(game.selected_plant_id)].get("name", "植物"))
			btn_cancel_hand.disabled = false
			btn_cancel_hand.text = "点击放下【%s】（或右键）" % pn
			_apply_btn_color(btn_cancel_hand, Color(0.18, 0.46, 0.26), Color(0.45, 0.98, 0.60))
		elif game.selected_zombie_id != -1:
			var zn := str(PvpSession.cfg["zombies"][str(game.selected_zombie_id)].get("name", "僵尸"))
			btn_cancel_hand.disabled = false
			btn_cancel_hand.text = "点击放下【%s】（或右键）" % zn
			_apply_btn_color(btn_cancel_hand, Color(0.42, 0.20, 0.62), Color(0.88, 0.56, 1.0))
		else:
			btn_cancel_hand.disabled = true
			btn_cancel_hand.text = "当前未拿起卡牌（鼠标点上方卡牌即可出战）"
			_apply_btn_color(btn_cancel_hand, Color(0.12, 0.16, 0.20), Color(0.26, 0.34, 0.42), Color(0.62, 0.70, 0.78))

	# 僵尸选卡时联动高亮右侧 1~5 行投放按钮
	var z_sel := (game.selected_zombie_id != -1)
	for rb in zombie_row_buttons:
		if z_sel:
			_apply_btn_color(rb, Color(0.48, 0.22, 0.72), Color(1.0, 0.88, 0.32))
		else:
			_apply_btn_color(rb, Color(0.28, 0.15, 0.42), Color(0.62, 0.38, 0.86))

	# 双水晶血条 + 动态受击残影平滑过渡
	bar_plant_crystal.max_value = maxi(1, game.plant_crystal_max_hp)
	bar_plant_lag.max_value = bar_plant_crystal.max_value
	bar_plant_crystal.value = game.plant_crystal_hp
	if _last_p_hp < 0 or game.plant_crystal_hp > _last_p_hp:
		bar_plant_lag.value = game.plant_crystal_hp
	elif game.plant_crystal_hp < _last_p_hp:
		create_tween().tween_property(bar_plant_lag, "value", float(game.plant_crystal_hp), 0.42).set_ease(Tween.EASE_OUT)
	_last_p_hp = game.plant_crystal_hp
	var p_pct := roundi(100.0 * float(game.plant_crystal_hp) / float(maxi(1, game.plant_crystal_max_hp)))
	lbl_plant_crystal.text = "植物生命水晶  %d / %d (%d%%)" % [game.plant_crystal_hp, game.plant_crystal_max_hp, p_pct]

	bar_zombie_crystal.max_value = maxi(1, game.zombie_crystal_max_hp)
	bar_zombie_lag.max_value = bar_zombie_crystal.max_value
	bar_zombie_crystal.value = game.zombie_crystal_hp
	if _last_z_hp < 0 or game.zombie_crystal_hp > _last_z_hp:
		bar_zombie_lag.value = game.zombie_crystal_hp
	elif game.zombie_crystal_hp < _last_z_hp:
		create_tween().tween_property(bar_zombie_lag, "value", float(game.zombie_crystal_hp), 0.42).set_ease(Tween.EASE_OUT)
	_last_z_hp = game.zombie_crystal_hp
	var z_pct := roundi(100.0 * float(game.zombie_crystal_hp) / float(maxi(1, game.zombie_crystal_max_hp)))
	lbl_zombie_crystal.text = "僵尸暗影水晶  %d / %d (%d%%)" % [game.zombie_crystal_hp, game.zombie_crystal_max_hp, z_pct]

	for pid in PvpSession.PLANT_ORDER:
		_refresh_single_card_widget("plant", pid, plant_card_widgets[pid])
	for zid in PvpSession.ZOMBIE_ORDER:
		_refresh_single_card_widget("zombie", zid, zombie_card_widgets[zid])

	_refresh_unlock_target_box("plant")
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
	for pid in PvpSession.PLANT_ORDER:
		_sync_single_cd("plant", pid, plant_card_widgets[pid])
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
	var order: Array[int] = PvpSession.PLANT_ORDER if is_plant else PvpSession.ZOMBIE_ORDER
	var map: Dictionary = game.plant_cards_state if is_plant else game.zombie_cards_state
	var g_cfg: Dictionary = PvpSession.cfg["global"]

	var unlocked_cnt := 0
	for cid in order:
		if map[cid]["unlocked"]:
			unlocked_cnt += 1

	var ob_box: PanelContainer = ui["onboard_box"]
	var ob_lbl: Label = ui["onboard_lbl"]
	if unlocked_cnt == 0:
		ob_box.add_theme_stylebox_override("panel", _make_box(Color(0.22, 0.17, 0.05, 0.96), Color(1.0, 0.84, 0.26), 1, 6, 8, 3))
		ob_lbl.text = "★ 第1步：答对下方题目，立即解锁首张卡牌出战！"
		ob_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.36))
	elif unlocked_cnt < order.size():
		var ac := Color(0.25, 0.85, 0.45) if is_plant else Color(0.76, 0.46, 0.98)
		ob_box.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.12, 0.16, 0.92), ac.darkened(0.2), 1, 6, 8, 3))
		ob_lbl.text = "◆ 本局卡牌解锁进度：已解锁 %d / %d 张" % [unlocked_cnt, order.size()]
		ob_lbl.add_theme_color_override("font_color", ac.lightened(0.3))
	else:
		ob_box.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.24, 0.14, 0.95), Color(0.42, 0.96, 0.58), 1, 6, 8, 3))
		ob_lbl.text = "★ 7 张王牌已全部解锁！继续答题直接领资源奖励"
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
		(ui["target_desc"] as Label).text = "继续答对每题额外奖励 +%d %s，全力摧毁对方基地水晶！" % [bonus, "阳光" if is_plant else "大脑"]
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
		(ui["target_desc"] as Label).text = "%s（点上方其它锁卡可切换目标）" % str(u.get("desc", ""))


func _on_match_ended(winner: String) -> void:
	var qs := PvpSession.quiz_stats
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
