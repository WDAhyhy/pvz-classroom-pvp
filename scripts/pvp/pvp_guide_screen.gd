extends Panel
class_name PvpGuideScreen
## 独立全屏【玩法介绍与操作说明】界面 —— 从游戏界面与主菜单彻底分离，按四大主题分页查阅

signal closed

const TEX_TROPHY := preload("res://assets/image/ui/ui_trophy/trophy_hi_res.png")
const TEX_ZOMBIE_CRYSTAL := preload("res://assets/pvp/zombie_crystal.png")

const ICO_HELP := preload("res://assets/pvp/ui_icons/icon_help.png")
const ICO_PLAY := preload("res://assets/pvp/ui_icons/icon_play.png")
const ICO_SPEED := preload("res://assets/pvp/ui_icons/icon_speed.png")
const ICO_SLIDERS := preload("res://assets/pvp/ui_icons/icon_sliders.png")

var _tab_buttons := {}
var _tab_pages := {}
var _current_tab: String = "pve"
var _btn_back: Button


func _ready() -> void:
	name = "PvpGuideScreen"
	position = Vector2.ZERO
	size = Vector2(1760, 1020)
	visible = false
	add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.08, 0.13, 1.0), Color(0.32, 0.48, 0.68), 0, 0, 0, 0))
	_build_ui()
	switch_tab("pve")


func open_guide(default_tab: String = "pve", back_label: String = "返回") -> void:
	if is_instance_valid(_btn_back):
		_btn_back.text = back_label
	switch_tab(default_tab)
	visible = true


func close_guide() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func switch_tab(tab_key: String) -> void:
	_current_tab = tab_key
	for k in _tab_pages.keys():
		(_tab_pages[k] as Control).visible = (str(k) == tab_key)
	for k in _tab_buttons.keys():
		var b: Button = _tab_buttons[k]
		if str(k) == tab_key:
			_apply_btn_color(b, Color(0.18, 0.48, 0.78), Color(0.62, 0.90, 1.0), Color.WHITE)
		else:
			_apply_btn_color(b, Color(0.14, 0.19, 0.27), Color(0.30, 0.40, 0.54), Color(0.80, 0.88, 0.96))


func _make_box(bg: Color, border: Color, bw: int = 1, radius: int = 10, pad_h: int = 14, pad_v: int = 10) -> StyleBoxFlat:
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
	btn.add_theme_stylebox_override("normal", _make_box(bg, border, 2, 8, 12, 6))
	btn.add_theme_stylebox_override("hover", _make_box(bg.lightened(0.14), border.lightened(0.20), 2, 8, 12, 6))
	btn.add_theme_stylebox_override("pressed", _make_box(bg.darkened(0.14), Color.WHITE, 2, 8, 12, 6))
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
	# 1. 顶部导航栏
	var header := Panel.new()
	header.position = Vector2.ZERO
	header.size = Vector2(1760, 72)
	var h_sb := _make_box(Color(0.09, 0.13, 0.20, 1.0), Color(0.95, 0.78, 0.28, 0.90), 0, 0, 18, 8)
	h_sb.border_width_bottom = 2
	header.add_theme_stylebox_override("panel", h_sb)
	add_child(header)

	var hh := HBoxContainer.new()
	hh.position = Vector2(24, 12)
	hh.size = Vector2(1712, 48)
	hh.add_theme_constant_override("separation", 12)
	header.add_child(hh)

	hh.add_child(_make_icon(ICO_HELP, Vector2(30, 30)))

	var lbl_t := Label.new()
	lbl_t.text = "玩法介绍与操作说明"
	lbl_t.add_theme_font_size_override("font_size", 22)
	lbl_t.add_theme_color_override("font_color", Color(1.0, 0.92, 0.38))
	hh.add_child(lbl_t)

	var tabs_h := HBoxContainer.new()
	tabs_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs_h.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs_h.add_theme_constant_override("separation", 10)
	hh.add_child(tabs_h)

	var tab_defs := [
		["pve", "经典 PVE 冒险（全50关）", TEX_TROPHY],
		["pvp", "双人同屏 PVP 对战", TEX_ZOMBIE_CRYSTAL],
		["quiz", "答题解锁与调速", ICO_SPEED],
		["teacher", "老师调试与题库", ICO_SLIDERS],
	]
	for td in tab_defs:
		var tb := Button.new()
		tb.text = str(td[1])
		tb.icon = td[2]
		tb.expand_icon = true
		tb.custom_minimum_size = Vector2(230, 42)
		tb.focus_mode = Control.FOCUS_NONE
		tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tb.add_theme_font_size_override("font_size", 15)
		var tk := str(td[0])
		tb.pressed.connect(func():
			switch_tab(tk)
			SoundManager.play_other_SFX("tap")
		)
		tabs_h.add_child(tb)
		_tab_buttons[tk] = tb

	_btn_back = Button.new()
	_btn_back.text = "返回"
	_btn_back.icon = ICO_PLAY
	_btn_back.custom_minimum_size = Vector2(148, 42)
	_btn_back.focus_mode = Control.FOCUS_NONE
	_btn_back.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_btn_back.add_theme_font_size_override("font_size", 16)
	_apply_btn_color(_btn_back, Color(0.15, 0.54, 0.28), Color(0.45, 0.98, 0.60))
	_btn_back.pressed.connect(func():
		SoundManager.play_other_SFX("tap")
		close_guide()
	)
	hh.add_child(_btn_back)

	# 2. 四大分栏内容区 (y = 96..992)
	_build_page("pve", Color(0.36, 0.88, 0.52), [
		["一、全 5 大关 50 关完整冒险（1-1 ~ 5-10）",
"""· 第 1 大关（1-1 ~ 1-10）前院白天：经典 5 行阳光草坪，配备 5 台割草机防线，逐步遭遇路障、撑杆跳、铁桶僵尸。
· 第 2 大关（2-1 ~ 2-10）前院黑夜：夜幕降临且墓碑丛生（大波墓碑钻出僵尸），蘑菇植物夜间苏醒，迎战读报、铁栅门、橄榄球与舞王僵尸。
· 第 3 大关（3-1 ~ 3-10）后院泳池：6 行水陆大战场（4 台割草机 + 2 台泳池清理车），第 3~4 行水面需先放置睡莲再种陆地植物，迎战潜水、冰车、雪橇与海豚僵尸。
· 第 4 大关（4-1 ~ 4-10）黑夜浓雾：6 行迷雾夜池（4-10 为经典雷雨黑夜），善用路灯花与三叶草应对小丑、气球、矿工与跳跳僵尸。
· 第 5 大关（5-1 ~ 5-10）屋顶决战：5 行斜面屋顶（前 4 列自带花盆 + 5 台屋顶清理车 + 空降蹦极），迎战扶梯、投篮车与巨人，5-10 决战终极僵王博士（寒冰菇灭火球、辣椒融冰球）！"""],
		["二、选关地图、48 植物自由选卡与基本操作",
"""· 任意选关与通关存档：点击顶栏绿色【选关】按钮可按 5 大关自由切换任意关卡，系统自动保存已通关进度（X/50），通关结算后可一键进入下一关。
· 48 选 7 自由配队：在选关界面点击【自由选卡 (48选7)】可从全部 48 种经典植物（含 8 张紫卡升级植物）中自由组合 7 卡阵容，也可直接沿用每关推荐阵容。
· 纯鼠标放置手感：同时支持【点击放置】与【按住拖拽放置】——点击顶部已解锁植物卡，再点击草坪 1~9 列合法格子立即种植；点【铲子】再点植物可铲除；右键随时取消手持。
· 阳光自动收集：除自然回复与答题奖励外，向日葵、阳光菇、双子向日葵产出的阳光均自动入账。"""],
	])

	_build_page("pvp", Color(0.78, 0.48, 1.0), [
		["一、双人同屏水晶攻防规则",
"""· 双方基地水晶：植物方守护左侧【植物生命水晶】，僵尸方守护右侧【僵尸暗影水晶】，率先将对方水晶血量击碎归零的一方获胜！
· 僵尸肉身挡子弹：植物常态向右持续射击；若该行有僵尸推进，僵尸会替水晶拦截承受子弹；若该行无僵尸阻挡，植物子弹与抛射物将直接轰击僵尸水晶并扣血（空行时右侧会出现预警）。
· 左右异题防偷看：同一台电脑双人同屏对战，系统保证左侧植物方与右侧僵尸方始终抽取不同题目，避免互相偷看答案。"""],
		["二、双方出兵操作方式（100% 纯鼠标）",
"""· 植物方布阵：左侧答题解锁植物卡后，点击（或按住拖拽）顶部木托盘中的植物卡，点击草坪左半场第 1~5 列绿色格子即可种植；点击【铲子】再点植物即可铲除。
· 僵尸方出怪：右侧答题解锁僵尸卡后，点击（或按住拖拽）顶部暗晶托盘中的僵尸卡，鼠标移到草坪第 1~5 行任意位置即可高亮选中整行，左键点击该行任意处（或点击底部第1~5行快捷按钮），僵尸即在该行最后一格破土出战！
· 取消选中：鼠标右键点击任意位置，或点击底部放下按钮即可取消当前手持卡牌或铲子。"""],
	])

	_build_page("quiz", Color(0.42, 0.86, 1.0), [
		["一、模式 A 答题解锁机制",
"""· 解锁卡牌：开局卡牌默认锁定，每答对 1 题即可永久解锁当前目标卡牌的本局使用权（之后消耗阳光/大脑持续出兵）。
· 自由切换目标：开局或中途点击顶部任意一张带锁卡牌，可立即将其设为优先解锁目标。
· 满卡继续激励：当 7 张卡牌全部解锁后，继续答对题目将直接奖励额外阳光或大脑，鼓励学生持续作答。
· 错题不解锁：回答错误会有红框震动提示且不解锁卡牌，答对自动切换下一题；也可点【换题】跳过难题。"""],
		["二、作答方式与【答题时游戏速度调节】",
"""· 纯鼠标免打字作答：选择题与中文/英语词条题自动生成 4 个大号选项按钮一键秒选；计算题可用面板自带的 4×5 数字软键盘点按输入，也可在老师面板开启【全题四选一秒点模式】让数学题也自动生成 4 选项。
· 答题时游戏进行速度可调：顶栏设有【答题:0.5x】按钮，一键循环切换【原速1x / 0.75x / 0.5x / 0.25x / 暂停0x】（老师面板可精细调节 0.0~2.0）。鼠标移入答题区或聚焦答题框时自动按设定速度运行，移回草坪立即恢复常态倍速！
· 常态战斗倍速：顶栏【1.0x】按钮可随时在 1.0x / 1.25x / 1.5x 间切换，灵活控制课堂节奏。"""],
	])

	_build_page("teacher", Color(1.0, 0.82, 0.30), [
		["一、题库添加、逐条修改与批量导入导出",
"""· 自动暂停：点击顶栏金色【老师调试】进入教师管理台，后台对局自动暂停；点击右上角【返回】立即无缝恢复。
· 增删改查与定向发题：支持现场录入单题（内置纯鼠标快捷符号输入条，答案框可切换星号隐藏防学生偷看），并可在可视化列表中逐条直接修改文字保存、删除或定向发给指定阵营。
· 分科预设与文件导入：内置全科/数学/语文/科学/英语 5 套分科题库一键切换，支持导入导出 .txt / .csv / .json 题库文件（自动兼容 Windows GBK 与 UTF-8 编码），PVE 与 PVP 共享同一套题库。"""],
		["二、节奏模式预设与全 48 植物 / 20 僵尸实时调参",
"""· 4 套课堂节奏预设：一键切换【标准局 / 3分钟闪电局 / 拉锯局 / 全卡解锁体验局】，并支持自定义波次数、出怪倍率、首波延迟、小推车开关、双水晶血量与初始阳光/大脑。
· 全单位实时微调：PVE 版支持展开全部 48 种植物与 20 种经典僵尸（PVP 版支持 7v7 核心单位），用大号鼠标 [-] [+] 步进器微调费用、冷却、血量、护甲、移速、伤害及出怪开关，修改自动持久化保存并支持导出 JSON 备份。
· 二合一无缝切换：顶栏随时可通过【切PVP / 切PVE】或【主菜单】在两大模式间自由切换，无需重启程序。"""],
	])


func _build_page(tab_key: String, accent: Color, sections: Array) -> void:
	var scroll := ScrollContainer.new()
	scroll.visible = false
	scroll.position = Vector2(90, 96)
	scroll.size = Vector2(1580, 896)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_tab_pages[tab_key] = scroll

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 20)
	scroll.add_child(vbox)

	for sec in sections:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _make_box(Color(0.08, 0.12, 0.18, 0.98), accent.darkened(0.12), 2, 14, 26, 22))
		vbox.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 12)
		card.add_child(cv)

		var lt := Label.new()
		lt.text = str(sec[0])
		lt.add_theme_font_size_override("font_size", 22)
		lt.add_theme_color_override("font_color", accent.lightened(0.28))
		cv.add_child(lt)

		var lb := Label.new()
		lb.text = str(sec[1])
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lb.add_theme_font_size_override("font_size", 17)
		lb.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
		cv.add_child(lb)
