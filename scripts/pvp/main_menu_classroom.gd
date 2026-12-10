extends Control
class_name MainMenuClassroom
## 植物大战僵尸 · 课堂答题二合一版（极简启动主菜单，玩法说明独立放置于 PvpGuideScreen）

const FONT_PVZ := preload("res://assets/fonts/方正少儿_GBK.ttf")
const FONT_SIMSUN := preload("res://assets/fonts/SIMSUN.TTC")
const TEX_BG := preload("res://assets/image/background/background1.jpg")
const TEX_SUN := preload("res://assets/pvp/cards/sun.png")
const TEX_TROPHY := preload("res://assets/image/ui/ui_trophy/trophy_hi_res.png")
const TEX_PLANT_CRYSTAL := preload("res://assets/pvp/plant_crystal.png")
const TEX_ZOMBIE_CRYSTAL := preload("res://assets/pvp/zombie_crystal.png")

const ICO_PLAY := preload("res://assets/pvp/ui_icons/icon_play.png")
const ICO_FOLDER := preload("res://assets/pvp/ui_icons/icon_folder.png")
const ICO_HELP := preload("res://assets/pvp/ui_icons/icon_help.png")
const ICO_FULLSCREEN := preload("res://assets/pvp/ui_icons/icon_fullscreen.png")
const ICO_CROSS := preload("res://assets/pvp/ui_icons/icon_cross.png")

const PVP_SCENE_PATH := "res://scenes/pvp/MainGamePvp.tscn"

var ui_theme: Theme
var menu_layer: Control
var guide_screen: PvpGuideScreen
var btn_fullscreen: Button
var btn_open_guide: Button
var btn_start_pve: Button
var btn_open_levels: Button
var btn_start_pvp: Button


func _ready() -> void:
	var uargs := OS.get_cmdline_user_args()
	if uargs.has("--pve"):
		call_deferred("launch_pve", false)
		return
	if uargs.has("--pvp"):
		call_deferred("launch_pvp")
		return

	get_tree().paused = false
	Global.time_scale = 1.0
	Engine.time_scale = 1.0
	TreePauseManager.end_tree_pause_clear_all_pause_factors()
	SoundManager.bgm_play.stop()

	DisplayServer.window_set_title("植物大战僵尸：课堂答题版 · v1.5.0")
	_build_theme()
	theme = ui_theme
	_build_ui()


func _build_theme() -> void:
	var ui_font := FontVariation.new()
	ui_font.base_font = FONT_PVZ
	var sys_fb := SystemFont.new()
	sys_fb.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "SimHei", "PingFang SC", "Noto Sans CJK SC"])
	ui_font.fallbacks = [FONT_SIMSUN, sys_fb]

	ui_theme = Theme.new()
	ui_theme.default_font = ui_font
	ui_theme.default_font_size = 16


func _make_box(bg: Color, border: Color, bw: int = 2, radius: int = 12, pad_h: int = 14, pad_v: int = 10) -> StyleBoxFlat:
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
	btn.add_theme_stylebox_override("normal", _make_box(bg, border, 2, 10, 14, 8))
	btn.add_theme_stylebox_override("hover", _make_box(bg.lightened(0.14), border.lightened(0.20), 2, 10, 14, 8))
	btn.add_theme_stylebox_override("pressed", _make_box(bg.darkened(0.14), Color.WHITE, 2, 10, 14, 8))
	btn.add_theme_color_override("font_color", font_col)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)


func _make_icon(tex: Texture2D, sz: Vector2) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.custom_minimum_size = sz
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	menu_layer = Control.new()
	menu_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu_layer)

	# 1. 原版草坪底图 + 柔暗遮罩
	var bg := TextureRect.new()
	bg.texture = TEX_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	menu_layer.add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.08, 0.12, 0.78)
	menu_layer.add_child(shade)

	# 2. 极简顶栏
	var top_bar := Panel.new()
	top_bar.position = Vector2(0, 0)
	top_bar.size = Vector2(1760, 68)
	var tb_sb := _make_box(Color(0.06, 0.10, 0.16, 0.96), Color(0.90, 0.74, 0.28, 0.85), 0, 0, 16, 8)
	tb_sb.border_width_bottom = 2
	top_bar.add_theme_stylebox_override("panel", tb_sb)
	menu_layer.add_child(top_bar)

	var th := HBoxContainer.new()
	th.position = Vector2(24, 12)
	th.size = Vector2(1712, 44)
	th.add_theme_constant_override("separation", 12)
	top_bar.add_child(th)

	th.add_child(_make_icon(TEX_SUN, Vector2(34, 34)))

	var lbl_brand := Label.new()
	lbl_brand.text = "植物大战僵尸 · 课堂答题版"
	lbl_brand.add_theme_font_size_override("font_size", 24)
	lbl_brand.add_theme_color_override("font_color", Color(1.0, 0.92, 0.38))
	th.add_child(lbl_brand)

	var ver_pill := PanelContainer.new()
	ver_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ver_pill.add_theme_stylebox_override("panel", _make_box(Color(0.12, 0.30, 0.20, 0.96), Color(0.42, 0.94, 0.58), 1, 12, 10, 3))
	th.add_child(ver_pill)
	var lbl_ver := Label.new()
	lbl_ver.text = "v1.5.0"
	lbl_ver.add_theme_font_size_override("font_size", 13)
	lbl_ver.add_theme_color_override("font_color", Color(0.76, 1.0, 0.84))
	ver_pill.add_child(lbl_ver)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(spacer)

	btn_open_guide = Button.new()
	btn_open_guide.text = "玩法介绍"
	btn_open_guide.icon = ICO_HELP
	btn_open_guide.custom_minimum_size = Vector2(126, 40)
	btn_open_guide.focus_mode = Control.FOCUS_NONE
	btn_open_guide.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_open_guide, Color(0.16, 0.38, 0.58), Color(0.48, 0.82, 1.0))
	btn_open_guide.pressed.connect(func(): open_guide_screen("pve"))
	th.add_child(btn_open_guide)

	btn_fullscreen = Button.new()
	var is_fs := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	btn_fullscreen.text = "窗口" if is_fs else "全屏"
	btn_fullscreen.icon = ICO_FULLSCREEN
	btn_fullscreen.custom_minimum_size = Vector2(96, 40)
	btn_fullscreen.focus_mode = Control.FOCUS_NONE
	btn_fullscreen.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_fullscreen, Color(0.16, 0.24, 0.36), Color(0.44, 0.66, 0.92))
	btn_fullscreen.pressed.connect(func():
		var m := DisplayServer.window_get_mode()
		if m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			btn_fullscreen.text = "全屏"
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			btn_fullscreen.text = "窗口"
	)
	th.add_child(btn_fullscreen)

	var btn_quit := Button.new()
	btn_quit.text = "退出"
	btn_quit.icon = ICO_CROSS
	btn_quit.custom_minimum_size = Vector2(96, 40)
	btn_quit.focus_mode = Control.FOCUS_NONE
	btn_quit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_quit, Color(0.44, 0.18, 0.20), Color(0.88, 0.42, 0.46))
	btn_quit.pressed.connect(func(): get_tree().quit())
	th.add_child(btn_quit)

	# 3. 简洁主标题 + 两大模式卡片（居中清爽排布，零冗长说明）
	var lbl_h1 := Label.new()
	lbl_h1.text = "选择模式"
	lbl_h1.position = Vector2(180, 148)
	lbl_h1.size = Vector2(1400, 68)
	lbl_h1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_h1.add_theme_font_size_override("font_size", 46)
	lbl_h1.add_theme_color_override("font_color", Color(1.0, 0.95, 0.52))
	lbl_h1.add_theme_color_override("font_outline_color", Color(0.05, 0.10, 0.06))
	lbl_h1.add_theme_constant_override("outline_size", 8)
	menu_layer.add_child(lbl_h1)

	var cards_row := HBoxContainer.new()
	cards_row.position = Vector2(220, 260)
	cards_row.size = Vector2(1320, 500)
	cards_row.add_theme_constant_override("separation", 48)
	menu_layer.add_child(cards_row)

	cards_row.add_child(_build_pve_mode_card())
	cards_row.add_child(_build_pvp_mode_card())

	# 4. 独立全屏【玩法介绍】界面（单独一层，默认隐藏）
	guide_screen = PvpGuideScreen.new()
	guide_screen.closed.connect(func():
		menu_layer.visible = true
	)
	add_child(guide_screen)


func open_guide_screen(default_tab: String = "pve") -> void:
	SoundManager.play_other_SFX("tap")
	menu_layer.visible = false
	guide_screen.open_guide(default_tab, "返回主菜单")


func _build_pve_mode_card() -> PanelContainer:
	var lv := PvpSession.get_current_level()
	var cleared := PvpSession.get_cleared_count()

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.14, 0.10, 0.95), Color(0.38, 0.92, 0.54), 3, 22, 34, 30))

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 22)
	card.add_child(v)

	var ico_wrap := PanelContainer.new()
	ico_wrap.custom_minimum_size = Vector2(112, 112)
	ico_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ico_wrap.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.24, 0.15, 0.98), Color(0.45, 0.96, 0.60), 2, 20, 12, 12))
	v.add_child(ico_wrap)
	var ico_h := HBoxContainer.new()
	ico_h.alignment = BoxContainer.ALIGNMENT_CENTER
	ico_wrap.add_child(ico_h)
	ico_h.add_child(_make_icon(TEX_TROPHY, Vector2(78, 82)))

	var lbl_t := Label.new()
	lbl_t.text = "经典 PVE 冒险"
	lbl_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_t.add_theme_font_size_override("font_size", 36)
	lbl_t.add_theme_color_override("font_color", Color(0.50, 1.0, 0.64))
	v.add_child(lbl_t)

	var prog_box := PanelContainer.new()
	prog_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	prog_box.add_theme_stylebox_override("panel", _make_box(Color(0.11, 0.22, 0.15, 0.95), Color(0.46, 0.88, 0.56), 1, 12, 18, 8))
	v.add_child(prog_box)
	var lbl_prog := Label.new()
	lbl_prog.text = "第 %s 关 · %s   |   已通关 %d / 50" % [lv["id"], lv["title"], cleared]
	lbl_prog.add_theme_font_size_override("font_size", 17)
	lbl_prog.add_theme_color_override("font_color", Color(1.0, 0.94, 0.44))
	prog_box.add_child(lbl_prog)

	var act_v := VBoxContainer.new()
	act_v.add_theme_constant_override("separation", 12)
	v.add_child(act_v)

	btn_start_pve = Button.new()
	btn_start_pve.text = "开始冒险（第 %s 关）" % lv["id"]
	btn_start_pve.icon = ICO_PLAY
	btn_start_pve.custom_minimum_size = Vector2(0, 64)
	btn_start_pve.focus_mode = Control.FOCUS_NONE
	btn_start_pve.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_start_pve.add_theme_font_size_override("font_size", 22)
	_apply_btn_color(btn_start_pve, Color(0.14, 0.56, 0.28), Color(0.46, 1.0, 0.62))
	btn_start_pve.pressed.connect(func(): launch_pve(false))
	act_v.add_child(btn_start_pve)

	btn_open_levels = Button.new()
	btn_open_levels.text = "选择关卡（50关 / 自由选卡）"
	btn_open_levels.icon = ICO_FOLDER
	btn_open_levels.custom_minimum_size = Vector2(0, 50)
	btn_open_levels.focus_mode = Control.FOCUS_NONE
	btn_open_levels.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_open_levels.add_theme_font_size_override("font_size", 17)
	_apply_btn_color(btn_open_levels, Color(0.14, 0.36, 0.54), Color(0.48, 0.84, 1.0))
	btn_open_levels.pressed.connect(func(): launch_pve(true))
	act_v.add_child(btn_open_levels)

	return card


func _build_pvp_mode_card() -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _make_box(Color(0.11, 0.08, 0.17, 0.95), Color(0.78, 0.48, 1.0), 3, 22, 34, 30))

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 22)
	card.add_child(v)

	var ico_wrap := PanelContainer.new()
	ico_wrap.custom_minimum_size = Vector2(112, 112)
	ico_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ico_wrap.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.11, 0.28, 0.98), Color(0.84, 0.56, 1.0), 2, 20, 10, 10))
	v.add_child(ico_wrap)
	var ico_h := HBoxContainer.new()
	ico_h.alignment = BoxContainer.ALIGNMENT_CENTER
	ico_h.add_theme_constant_override("separation", 6)
	ico_wrap.add_child(ico_h)
	ico_h.add_child(_make_icon(TEX_PLANT_CRYSTAL, Vector2(40, 78)))
	ico_h.add_child(_make_icon(TEX_ZOMBIE_CRYSTAL, Vector2(40, 78)))

	var lbl_t := Label.new()
	lbl_t.text = "双人同屏 PVP"
	lbl_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_t.add_theme_font_size_override("font_size", 36)
	lbl_t.add_theme_color_override("font_color", Color(0.90, 0.68, 1.0))
	v.add_child(lbl_t)

	var prog_box := PanelContainer.new()
	prog_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	prog_box.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.11, 0.26, 0.95), Color(0.78, 0.52, 1.0), 1, 12, 18, 8))
	v.add_child(prog_box)
	var lbl_prog := Label.new()
	lbl_prog.text = "植物水晶 vs 僵尸水晶"
	lbl_prog.add_theme_font_size_override("font_size", 17)
	lbl_prog.add_theme_color_override("font_color", Color(1.0, 0.90, 0.52))
	prog_box.add_child(lbl_prog)

	var act_v := VBoxContainer.new()
	act_v.add_theme_constant_override("separation", 12)
	v.add_child(act_v)

	btn_start_pvp = Button.new()
	btn_start_pvp.text = "开始双人对战"
	btn_start_pvp.icon = ICO_PLAY
	btn_start_pvp.custom_minimum_size = Vector2(0, 64)
	btn_start_pvp.focus_mode = Control.FOCUS_NONE
	btn_start_pvp.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_start_pvp.add_theme_font_size_override("font_size", 22)
	_apply_btn_color(btn_start_pvp, Color(0.46, 0.20, 0.68), Color(0.88, 0.58, 1.0))
	btn_start_pvp.pressed.connect(func(): launch_pvp())
	act_v.add_child(btn_start_pvp)

	var btn_pvp_guide := Button.new()
	btn_pvp_guide.text = "查看 PVP 玩法介绍"
	btn_pvp_guide.icon = ICO_HELP
	btn_pvp_guide.custom_minimum_size = Vector2(0, 50)
	btn_pvp_guide.focus_mode = Control.FOCUS_NONE
	btn_pvp_guide.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_pvp_guide.add_theme_font_size_override("font_size", 17)
	_apply_btn_color(btn_pvp_guide, Color(0.24, 0.16, 0.36), Color(0.66, 0.46, 0.90))
	btn_pvp_guide.pressed.connect(func(): open_guide_screen("pvp"))
	act_v.add_child(btn_pvp_guide)

	return card


func launch_pve(open_map_immediately: bool = false) -> void:
	SoundManager.play_other_SFX("tap")
	EventBus.clear_subscriptions()
	PvpSession.set_edition_mode(true)
	PvpSession.open_level_select_on_ready = open_map_immediately
	PvpSession.reset_quiz_for_new_match()
	var target_scene := PvpSession.get_pve_scene_path_for_current_level()
	get_tree().change_scene_to_file(target_scene)


func launch_pvp() -> void:
	SoundManager.play_other_SFX("tap")
	EventBus.clear_subscriptions()
	PvpSession.set_edition_mode(false)
	PvpSession.open_level_select_on_ready = false
	PvpSession.reset_quiz_for_new_match()
	get_tree().change_scene_to_file(PVP_SCENE_PATH)
