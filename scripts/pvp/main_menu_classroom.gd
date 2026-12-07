extends Control
class_name MainMenuClassroom
## 植物大战僵尸 · 课堂答题二合一版（PVE 全 50 关冒险 & PVP 双人同屏对战）统一启动主菜单

const FONT_PVZ := preload("res://assets/fonts/方正少儿_GBK.ttf")
const FONT_SIMSUN := preload("res://assets/fonts/SIMSUN.TTC")
const TEX_BG := preload("res://assets/image/background/background1.jpg")
const TEX_SUN := preload("res://assets/pvp/cards/sun.png")
const TEX_BRAIN := preload("res://assets/image/main_game_item/brain.png")
const TEX_TROPHY := preload("res://assets/image/ui/ui_trophy/trophy_hi_res.png")
const TEX_PLANT_CRYSTAL := preload("res://assets/pvp/plant_crystal.png")
const TEX_ZOMBIE_CRYSTAL := preload("res://assets/pvp/zombie_crystal.png")

const ICO_PLAY := preload("res://assets/pvp/ui_icons/icon_play.png")
const ICO_FOLDER := preload("res://assets/pvp/ui_icons/icon_folder.png")
const ICO_FULLSCREEN := preload("res://assets/pvp/ui_icons/icon_fullscreen.png")
const ICO_CROSS := preload("res://assets/pvp/ui_icons/icon_cross.png")

const PVP_SCENE_PATH := "res://scenes/pvp/MainGamePvp.tscn"

var ui_theme: Theme
var btn_fullscreen: Button
var btn_start_pve: Button
var btn_open_levels: Button
var btn_start_pvp: Button


func _ready() -> void:
	# 支持命令行快捷直达 (--pve / --pvp)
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

	DisplayServer.window_set_title("植物大战僵尸：课堂答题版（PVE 全 50 关 & PVP 双人二合一 · v1.4.0）")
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

	# 1. 原版草坪底图 + 深色影院柔光遮罩
	var bg := TextureRect.new()
	bg.texture = TEX_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.08, 0.12, 0.78)
	add_child(shade)

	# 2. 顶部品牌栏
	var top_bar := Panel.new()
	top_bar.position = Vector2(0, 0)
	top_bar.size = Vector2(1760, 72)
	var tb_sb := _make_box(Color(0.06, 0.10, 0.16, 0.96), Color(0.90, 0.74, 0.28, 0.85), 0, 0, 16, 8)
	tb_sb.border_width_bottom = 2
	top_bar.add_theme_stylebox_override("panel", tb_sb)
	add_child(top_bar)

	var th := HBoxContainer.new()
	th.position = Vector2(24, 12)
	th.size = Vector2(1712, 48)
	th.add_theme_constant_override("separation", 12)
	top_bar.add_child(th)

	th.add_child(_make_icon(TEX_SUN, Vector2(36, 36)))

	var lbl_brand := Label.new()
	lbl_brand.text = "植物大战僵尸 · 课堂答题二合一版"
	lbl_brand.add_theme_font_size_override("font_size", 24)
	lbl_brand.add_theme_color_override("font_color", Color(1.0, 0.92, 0.38))
	th.add_child(lbl_brand)

	var ver_pill := PanelContainer.new()
	ver_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ver_pill.add_theme_stylebox_override("panel", _make_box(Color(0.12, 0.30, 0.20, 0.96), Color(0.42, 0.94, 0.58), 1, 12, 12, 4))
	th.add_child(ver_pill)
	var lbl_ver := Label.new()
	lbl_ver.text = "v1.4.0 · 单文件整合版"
	lbl_ver.add_theme_font_size_override("font_size", 14)
	lbl_ver.add_theme_color_override("font_color", Color(0.76, 1.0, 0.84))
	ver_pill.add_child(lbl_ver)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(spacer)

	btn_fullscreen = Button.new()
	var is_fs := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	btn_fullscreen.text = "退出全屏" if is_fs else "全屏显示"
	btn_fullscreen.icon = ICO_FULLSCREEN
	btn_fullscreen.custom_minimum_size = Vector2(130, 42)
	btn_fullscreen.focus_mode = Control.FOCUS_NONE
	btn_fullscreen.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_fullscreen, Color(0.16, 0.24, 0.36), Color(0.44, 0.66, 0.92))
	btn_fullscreen.pressed.connect(func():
		var m := DisplayServer.window_get_mode()
		if m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			btn_fullscreen.text = "全屏显示"
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			btn_fullscreen.text = "退出全屏"
	)
	th.add_child(btn_fullscreen)

	var btn_quit := Button.new()
	btn_quit.text = "退出程序"
	btn_quit.icon = ICO_CROSS
	btn_quit.custom_minimum_size = Vector2(124, 42)
	btn_quit.focus_mode = Control.FOCUS_NONE
	btn_quit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_btn_color(btn_quit, Color(0.44, 0.18, 0.20), Color(0.88, 0.42, 0.46))
	btn_quit.pressed.connect(func(): get_tree().quit())
	th.add_child(btn_quit)

	# 3. 中央主标题区
	var hero := VBoxContainer.new()
	hero.position = Vector2(120, 96)
	hero.size = Vector2(1520, 108)
	hero.alignment = BoxContainer.ALIGNMENT_CENTER
	hero.add_theme_constant_override("separation", 8)
	add_child(hero)

	var lbl_h1 := Label.new()
	lbl_h1.text = "请选择课堂对战模式"
	lbl_h1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_h1.add_theme_font_size_override("font_size", 42)
	lbl_h1.add_theme_color_override("font_color", Color(1.0, 0.95, 0.52))
	lbl_h1.add_theme_color_override("font_outline_color", Color(0.05, 0.10, 0.06))
	lbl_h1.add_theme_constant_override("outline_size", 8)
	hero.add_child(lbl_h1)

	var lbl_h2 := Label.new()
	lbl_h2.text = "同一程序内置【全 50 关经典 PVE 冒险】与【双人同屏 PVP 水晶对战】 · 共享题库 · 100% 纯鼠标离线操作"
	lbl_h2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_h2.add_theme_font_size_override("font_size", 18)
	lbl_h2.add_theme_color_override("font_color", Color(0.84, 0.94, 1.0))
	hero.add_child(lbl_h2)

	# 4. 左右两大模式入口卡片 (y = 224..892)
	var cards_row := HBoxContainer.new()
	cards_row.position = Vector2(120, 224)
	cards_row.size = Vector2(1520, 668)
	cards_row.add_theme_constant_override("separation", 36)
	add_child(cards_row)

	cards_row.add_child(_build_pve_mode_card())
	cards_row.add_child(_build_pvp_mode_card())

	# 5. 底部快捷说明条
	var foot := PanelContainer.new()
	foot.position = Vector2(120, 916)
	foot.size = Vector2(1520, 68)
	foot.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.10, 0.15, 0.92), Color(0.34, 0.48, 0.66), 1, 12, 20, 10))
	add_child(foot)

	var lbl_foot := Label.new()
	lbl_foot.text = "◆ 课堂贴士：进入任意模式后，均可点击顶栏【切PVP / 切PVE】或【主菜单】随时无缝切换；点击右上角金色【老师调试与题库】即可增改题目、导入 CSV/TXT 题库与调整植物/僵尸数值！"
	lbl_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_foot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_foot.add_theme_font_size_override("font_size", 15)
	lbl_foot.add_theme_color_override("font_color", Color(0.82, 0.92, 1.0))
	foot.add_child(lbl_foot)


func _build_pve_mode_card() -> PanelContainer:
	var lv := PvpSession.get_current_level()
	var cleared := PvpSession.get_cleared_count()

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.14, 0.10, 0.96), Color(0.38, 0.92, 0.54), 3, 20, 28, 24))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	card.add_child(v)

	# 顶部视觉徽章
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	v.add_child(head)

	var ico_wrap := PanelContainer.new()
	ico_wrap.custom_minimum_size = Vector2(96, 96)
	ico_wrap.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.24, 0.15, 0.98), Color(0.45, 0.96, 0.60), 2, 16, 10, 10))
	head.add_child(ico_wrap)
	var ico_h := HBoxContainer.new()
	ico_h.alignment = BoxContainer.ALIGNMENT_CENTER
	ico_wrap.add_child(ico_h)
	ico_h.add_child(_make_icon(TEX_TROPHY, Vector2(68, 72)))

	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.alignment = BoxContainer.ALIGNMENT_CENTER
	title_v.add_theme_constant_override("separation", 6)
	head.add_child(title_v)

	var lbl_t := Label.new()
	lbl_t.text = "经典 PVE 冒险闯关"
	lbl_t.add_theme_font_size_override("font_size", 32)
	lbl_t.add_theme_color_override("font_color", Color(0.50, 1.0, 0.64))
	title_v.add_child(lbl_t)

	var lbl_sub := Label.new()
	lbl_sub.text = "单人 / 全班协作答题 · 原版 5 大关 50 关完整收录"
	lbl_sub.add_theme_font_size_override("font_size", 16)
	lbl_sub.add_theme_color_override("font_color", Color(0.84, 0.96, 0.88))
	title_v.add_child(lbl_sub)

	# 进度状态胶囊
	var prog_box := PanelContainer.new()
	prog_box.add_theme_stylebox_override("panel", _make_box(Color(0.11, 0.22, 0.15, 0.95), Color(0.46, 0.88, 0.56), 1, 10, 14, 10))
	v.add_child(prog_box)
	var lbl_prog := Label.new()
	lbl_prog.text = "★ 当前关卡：第 %s 关【%s】   |   冒险总进度：已通关 %d / 50 关" % [lv["id"], lv["title"], cleared]
	lbl_prog.add_theme_font_size_override("font_size", 16)
	lbl_prog.add_theme_color_override("font_color", Color(1.0, 0.94, 0.44))
	prog_box.add_child(lbl_prog)

	# 特色清单
	var feat_box := PanelContainer.new()
	feat_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	feat_box.add_theme_stylebox_override("panel", _make_box(Color(0.04, 0.09, 0.07, 0.88), Color(0.24, 0.52, 0.34), 1, 12, 18, 14))
	v.add_child(feat_box)

	var lbl_feat := Label.new()
	lbl_feat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_feat.add_theme_font_size_override("font_size", 16)
	lbl_feat.add_theme_color_override("font_color", Color(0.88, 0.96, 0.91))
	lbl_feat.text = """● 全 5 大关 50 关完整体验（1-1 ~ 5-10）：
   1. 前院白天 · 2. 前院黑夜墓碑 · 3. 六行后院泳池
   4. 黑夜浓雾（4-10 雷雨夜） · 5. 斜面屋顶（5-10 终极僵王博士战！）

● 全 48 种经典植物自由选卡（48选7，含全部 8 张紫卡升级植物）
● 左侧答题解锁植物卡 + 顶部【答题速度调节（0x暂停 ~ 2x）】
● 老师面板支持全部 48 种植物 & 20 种经典僵尸实时数值微调"""
	feat_box.add_child(lbl_feat)

	# 底部双操作按钮
	var act_v := VBoxContainer.new()
	act_v.add_theme_constant_override("separation", 10)
	v.add_child(act_v)

	btn_start_pve = Button.new()
	btn_start_pve.text = "▶ 开始 / 继续冒险（第 %s 关 · %s）" % [lv["id"], lv["title"]]
	btn_start_pve.icon = ICO_PLAY
	btn_start_pve.custom_minimum_size = Vector2(0, 62)
	btn_start_pve.focus_mode = Control.FOCUS_NONE
	btn_start_pve.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_start_pve.add_theme_font_size_override("font_size", 21)
	_apply_btn_color(btn_start_pve, Color(0.14, 0.56, 0.28), Color(0.46, 1.0, 0.62))
	btn_start_pve.pressed.connect(func(): launch_pve(false))
	act_v.add_child(btn_start_pve)

	btn_open_levels = Button.new()
	btn_open_levels.text = "打开全 50 关冒险选关地图 & 48 植物自由选卡"
	btn_open_levels.icon = ICO_FOLDER
	btn_open_levels.custom_minimum_size = Vector2(0, 48)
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
	card.add_theme_stylebox_override("panel", _make_box(Color(0.11, 0.08, 0.17, 0.96), Color(0.78, 0.48, 1.0), 3, 20, 28, 24))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	card.add_child(v)

	# 顶部双水晶徽章
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	v.add_child(head)

	var ico_wrap := PanelContainer.new()
	ico_wrap.custom_minimum_size = Vector2(96, 96)
	ico_wrap.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.11, 0.28, 0.98), Color(0.84, 0.56, 1.0), 2, 16, 8, 8))
	head.add_child(ico_wrap)
	var ico_h := HBoxContainer.new()
	ico_h.alignment = BoxContainer.ALIGNMENT_CENTER
	ico_h.add_theme_constant_override("separation", 4)
	ico_wrap.add_child(ico_h)
	ico_h.add_child(_make_icon(TEX_PLANT_CRYSTAL, Vector2(36, 68)))
	ico_h.add_child(_make_icon(TEX_ZOMBIE_CRYSTAL, Vector2(36, 68)))

	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.alignment = BoxContainer.ALIGNMENT_CENTER
	title_v.add_theme_constant_override("separation", 6)
	head.add_child(title_v)

	var lbl_t := Label.new()
	lbl_t.text = "双人同屏 PVP 答题对战"
	lbl_t.add_theme_font_size_override("font_size", 32)
	lbl_t.add_theme_color_override("font_color", Color(0.90, 0.68, 1.0))
	title_v.add_child(lbl_t)

	var lbl_sub := Label.new()
	lbl_sub.text = "植物方 vs 僵尸方同屏竞技 · 双基地水晶攻防"
	lbl_sub.add_theme_font_size_override("font_size", 16)
	lbl_sub.add_theme_color_override("font_color", Color(0.92, 0.84, 1.0))
	title_v.add_child(lbl_sub)

	# 状态标签
	var prog_box := PanelContainer.new()
	prog_box.add_theme_stylebox_override("panel", _make_box(Color(0.18, 0.11, 0.26, 0.95), Color(0.78, 0.52, 1.0), 1, 10, 14, 10))
	v.add_child(prog_box)
	var lbl_prog := Label.new()
	lbl_prog.text = "★ 植物生命水晶 vs 僵尸暗影水晶   |   左右独立异题防偷看"
	lbl_prog.add_theme_font_size_override("font_size", 16)
	lbl_prog.add_theme_color_override("font_color", Color(1.0, 0.90, 0.52))
	prog_box.add_child(lbl_prog)

	# 特色清单
	var feat_box := PanelContainer.new()
	feat_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	feat_box.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.06, 0.13, 0.88), Color(0.46, 0.28, 0.66), 1, 12, 18, 14))
	v.add_child(feat_box)

	var lbl_feat := Label.new()
	lbl_feat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_feat.add_theme_font_size_override("font_size", 16)
	lbl_feat.add_theme_color_override("font_color", Color(0.92, 0.88, 0.98))
	lbl_feat.text = """● 双人实时塔防对决（非常适合教室双人 PK / 小组对抗）：
   · 左侧植物方：答题解锁 7 大精锐植物，在 1~5 列排兵布阵
   · 右侧僵尸方：答题解锁 7 大精锐僵尸，任选 1~5 行出兵冲锋

● 僵尸肉身挡弹机制：有僵尸则挡枪推进，无僵尸则植物子弹直击僵尸水晶！
● 支持【标准局 / 3分钟闪电局 / 拉锯局 / 全卡体验局】与答题速度调节
● 植物/僵尸/双水晶全数值可在老师面板随时实时微调"""
	feat_box.add_child(lbl_feat)

	# 底部主按钮 + 辅助提示
	var act_v := VBoxContainer.new()
	act_v.add_theme_constant_override("separation", 10)
	v.add_child(act_v)

	btn_start_pvp = Button.new()
	btn_start_pvp.text = "▶ 进入双人同屏 PVP 答题对战"
	btn_start_pvp.icon = ICO_PLAY
	btn_start_pvp.custom_minimum_size = Vector2(0, 62)
	btn_start_pvp.focus_mode = Control.FOCUS_NONE
	btn_start_pvp.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_start_pvp.add_theme_font_size_override("font_size", 21)
	_apply_btn_color(btn_start_pvp, Color(0.46, 0.20, 0.68), Color(0.88, 0.58, 1.0))
	btn_start_pvp.pressed.connect(func(): launch_pvp())
	act_v.add_child(btn_start_pvp)

	var pvp_hint := PanelContainer.new()
	pvp_hint.custom_minimum_size = Vector2(0, 48)
	pvp_hint.add_theme_stylebox_override("panel", _make_box(Color(0.12, 0.08, 0.19, 0.90), Color(0.46, 0.30, 0.64), 1, 10, 12, 6))
	act_v.add_child(pvp_hint)
	var lbl_ph := Label.new()
	lbl_ph.text = "双方各自使用纯鼠标选项/数字键盘答题 · 同时支持点击放置与拖拽放置"
	lbl_ph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_ph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_ph.add_theme_font_size_override("font_size", 14)
	lbl_ph.add_theme_color_override("font_color", Color(0.86, 0.78, 0.98))
	pvp_hint.add_child(lbl_ph)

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
