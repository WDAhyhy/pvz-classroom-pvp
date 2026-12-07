extends RefCounted
class_name PveLevels
## 植物大战僵尸经典冒险模式：全 5 大关 × 10 小关 = 50 关完整配置 + 全 48 植物 & 全 20 经典僵尸元数据

const CHAPTER_INFO := [
	{"id": 1, "name": "第1大关 · 前院白天", "short": "1 前院白天", "scene": "front", "color": Color(0.22, 0.66, 0.32), "desc": "阳光明媚的 5 行草坪，熟悉经典基础植物与僵尸攻防"},
	{"id": 2, "name": "第2大关 · 前院黑夜", "short": "2 前院黑夜", "scene": "front", "color": Color(0.28, 0.34, 0.68), "desc": "夜幕降临、墓碑丛生！蘑菇类植物夜间苏醒，迎战读报/铁门/橄榄/舞王"},
	{"id": 3, "name": "第3大关 · 后院泳池", "short": "3 后院泳池", "scene": "back", "color": Color(0.14, 0.56, 0.74), "desc": "6 行水陆大战场（3~4行泳池需睡莲）！迎战潜水/冰车/雪橇/海豚僵尸"},
	{"id": 4, "name": "第4大关 · 黑夜浓雾", "short": "4 黑夜浓雾", "scene": "back", "color": Color(0.32, 0.44, 0.52), "desc": "迷雾笼罩的 6 行夜池（4-10 雷雨黑夜）！善用路灯花/三叶草抗衡小丑/气球/矿工/跳跳"},
	{"id": 5, "name": "第5大关 · 屋顶决战", "short": "5 屋顶决战", "scene": "roof", "color": Color(0.68, 0.30, 0.22), "desc": "5 行斜面屋顶（需花盆与投手）！迎战蹦极/梯子/投篮/巨人，5-10 决战僵王博士！"},
]

const ALL_PLANT_ORDER: Array[int] = [
	1, 2, 3, 4, 5, 6, 7, 8,
	9, 10, 11, 12, 13, 14, 15, 16,
	17, 18, 19, 20, 21, 22, 23, 24,
	25, 26, 27, 28, 29, 30, 31, 32,
	33, 34, 35, 36, 37, 38, 39, 40,
	41, 42, 43, 44, 45, 46, 47, 48,
]

const ALL_ZOMBIE_ORDER: Array[int] = [
	1, 3, 4, 5, 6, 7, 8, 9,
	12, 13, 14, 15, 16, 17, 18, 19,
	22, 23, 24, 20,
]

const SCENE_PATHS := {
	"front": "res://scenes/pvp/MainGamePve.tscn",
	"back": "res://scenes/pvp/MainGamePveBack.tscn",
	"roof": "res://scenes/pvp/MainGamePveRoof.tscn",
}


static func get_all_plant_meta() -> Dictionary:
	return {
		1:  {"name": "豌豆射手", "short": "豌豆", "role": "基础射手", "cost": 100, "cooldown": 6.5, "hp": 300, "damage": 20, "attack_cd": 1.4, "desc": "基础远程射手，持续向右发射豌豆"},
		2:  {"name": "向日葵", "short": "向日葵", "role": "阳光生产", "cost": 50, "cooldown": 7.5, "hp": 300, "desc": "定期生产额外阳光（自动收集），加速经济发展"},
		3:  {"name": "樱桃炸弹", "short": "樱桃炸弹", "role": "3x3秒杀", "cost": 150, "cooldown": 35.0, "hp": 300, "desc": "落地瞬间引爆周围 3×3 范围内的所有僵尸"},
		4:  {"name": "坚果墙", "short": "坚果", "role": "前排肉盾", "cost": 50, "cooldown": 20.0, "hp": 4000, "desc": "高血量防御坚果，阻挡僵尸保护后排火力"},
		5:  {"name": "土豆雷", "short": "土豆雷", "role": "延时地雷", "cost": 25, "cooldown": 22.0, "hp": 300, "desc": "破土就绪后炸飞首个踩上的僵尸，前期神卡"},
		6:  {"name": "寒冰射手", "short": "寒冰射手", "role": "冰冻减速", "cost": 175, "cooldown": 7.0, "hp": 300, "damage": 20, "attack_cd": 1.4, "desc": "发射寒冰豌豆，令命中的僵尸移动与攻速减半"},
		7:  {"name": "大嘴花", "short": "大嘴花", "role": "吞噬秒杀", "cost": 150, "cooldown": 7.5, "hp": 300, "desc": "一口吞掉面前一整只僵尸，咀嚼时较脆弱"},
		8:  {"name": "双发射手", "short": "双发射手", "role": "双倍火力", "cost": 200, "cooldown": 7.5, "hp": 300, "damage": 20, "attack_cd": 1.4, "desc": "每次齐射两颗豌豆，中后期主力直线输出"},
		9:  {"name": "小喷菇", "short": "小喷菇", "role": "0费夜战", "cost": 0, "cooldown": 6.5, "hp": 300, "desc": "免费短程蘑菇，黑夜与浓雾关前期零费守线神器"},
		10: {"name": "阳光菇", "short": "阳光菇", "role": "夜间产阳", "cost": 25, "cooldown": 7.5, "hp": 300, "desc": "低费夜间产阳植物，长大后产出标准大阳光"},
		11: {"name": "大喷菇", "short": "大喷菇", "role": "穿透群体", "cost": 75, "cooldown": 7.5, "hp": 300, "desc": "喷射孢子穿透铁门与人群，克制铁栅门与舞王"},
		12: {"name": "墓碑吞噬者", "short": "啃墓碑", "role": "清除墓碑", "cost": 75, "cooldown": 7.5, "hp": 300, "desc": "种在墓碑上将其啃除，防止大波时墓碑钻出僵尸"},
		13: {"name": "魅惑菇", "short": "魅惑菇", "role": "策反僵尸", "cost": 75, "cooldown": 25.0, "hp": 300, "desc": "被僵尸啃食后策反该僵尸调头替你作战"},
		14: {"name": "胆小菇", "short": "胆小菇", "role": "低费远程", "cost": 25, "cooldown": 7.5, "hp": 300, "desc": "25阳光超值远程射手，僵尸靠近时会缩头躲藏"},
		15: {"name": "寒冰菇", "short": "寒冰菇", "role": "全屏冰冻", "cost": 75, "cooldown": 38.0, "hp": 300, "desc": "冻结全屏所有僵尸并可熄灭僵王博士的火球！"},
		16: {"name": "毁灭菇", "short": "毁灭菇", "role": "全屏核爆", "cost": 125, "cooldown": 42.0, "hp": 300, "desc": "超大范围毁灭性核爆，清场终极底牌"},
		17: {"name": "睡莲", "short": "睡莲", "role": "水面承载", "cost": 25, "cooldown": 6.0, "hp": 300, "desc": "种在水池中，允许在其上方种植陆地植物"},
		18: {"name": "窝瓜", "short": "窝瓜", "role": "近身秒杀", "cost": 50, "cooldown": 22.0, "hp": 300, "damage": 1800, "desc": "发现近身僵尸跃起压扁，专治巨人/铁桶/冰车"},
		19: {"name": "三线射手", "short": "三线射手", "role": "三行覆盖", "cost": 325, "cooldown": 7.5, "hp": 300, "desc": "同时向上、中、下三条路线发射豌豆"},
		20: {"name": "缠绕水草", "short": "水草", "role": "水路秒杀", "cost": 25, "cooldown": 24.0, "hp": 300, "desc": "直接种在泳池水中，将靠近的僵尸拖入水底秒杀"},
		21: {"name": "火爆辣椒", "short": "辣椒", "role": "整行清场", "cost": 125, "cooldown": 38.0, "hp": 300, "desc": "焚毁整行所有僵尸与冰道，并可融化僵王的冰球！"},
		22: {"name": "地刺", "short": "地刺", "role": "扎破冰车", "cost": 100, "cooldown": 7.5, "hp": 300, "desc": "持续扎伤路过僵尸，可瞬间扎爆冰车轮胎"},
		23: {"name": "火炬树桩", "short": "火炬树桩", "role": "火焰增伤", "cost": 175, "cooldown": 7.5, "hp": 350, "fire_damage": 40, "desc": "穿过的普通豌豆点燃为双倍伤害的溅射火球"},
		24: {"name": "高坚果", "short": "高坚果", "role": "防跳重盾", "cost": 125, "cooldown": 24.0, "hp": 8000, "desc": "超高血量高墙，彻底拦截撑杆跳、海豚与跳跳僵尸"},
		25: {"name": "海蘑菇", "short": "海蘑菇", "role": "0费水战", "cost": 0, "cooldown": 22.0, "hp": 300, "desc": "直接种在泳池里的免费短程蘑菇"},
		26: {"name": "路灯花", "short": "路灯花", "role": "驱散浓雾", "cost": 25, "cooldown": 22.0, "hp": 300, "desc": "照亮周围大片区域，驱散浓雾看清来袭僵尸"},
		27: {"name": "仙人掌", "short": "仙人掌", "role": "防空气球", "cost": 125, "cooldown": 7.5, "hp": 300, "desc": "可伸长发射尖刺击落空中飞行的气球僵尸"},
		28: {"name": "三叶草", "short": "三叶草", "role": "吹雾吹球", "cost": 100, "cooldown": 7.5, "hp": 300, "desc": "瞬间吹散全场浓雾并将空中气球僵尸全部吹走"},
		29: {"name": "裂荚射手", "short": "裂荚射手", "role": "前后双射", "cost": 125, "cooldown": 7.5, "hp": 300, "desc": "向前发 1 豆、向后发 2 豆，专克偷家矿工僵尸"},
		30: {"name": "杨桃", "short": "杨桃", "role": "五向星弹", "cost": 125, "cooldown": 7.5, "hp": 300, "desc": "向五个方向同时发射星星，铺满后火力极其恐怖"},
		31: {"name": "南瓜头", "short": "南瓜头", "role": "护甲外套", "cost": 125, "cooldown": 24.0, "hp": 4000, "desc": "可套在其它植物外层提供 4000 血额外保护壳"},
		32: {"name": "磁力菇", "short": "磁力菇", "role": "吸铁卸甲", "cost": 100, "cooldown": 7.5, "hp": 300, "desc": "吸走铁桶、铁门、橄榄球帽、小丑盒、矿工镐与梯子"},
		33: {"name": "卷心菜投手", "short": "卷心菜", "role": "屋顶曲射", "cost": 100, "cooldown": 7.0, "hp": 300, "desc": "越过斜面屋顶与铁门精准砸击僵尸头顶"},
		34: {"name": "花盆", "short": "花盆", "role": "屋顶底座", "cost": 25, "cooldown": 6.0, "hp": 300, "desc": "屋顶关卡必需底座，放置后可在其上种植植物"},
		35: {"name": "玉米投手", "short": "玉米投手", "role": "黄油定身", "cost": 100, "cooldown": 7.0, "hp": 300, "damage": 20, "butter_damage": 40, "butter_chance": 0.28, "butter_stun_sec": 4.0, "attack_cd": 2.8, "desc": "曲射玉米粒，概率投出黄油将僵尸定身数秒"},
		36: {"name": "咖啡豆", "short": "咖啡豆", "role": "唤醒蘑菇", "cost": 75, "cooldown": 7.5, "hp": 300, "desc": "种在白天休眠的蘑菇上立即将其唤醒"},
		37: {"name": "大蒜", "short": "大蒜", "role": "驱离换行", "cost": 50, "cooldown": 7.5, "hp": 400, "desc": "僵尸咬一口后嫌弃变道，可把僵尸集中到主力行"},
		38: {"name": "叶子保护伞", "short": "保护伞", "role": "防蹦防篮", "cost": 100, "cooldown": 7.5, "hp": 300, "desc": "弹飞周围 3×3 内的蹦极僵尸与投篮僵尸篮球"},
		39: {"name": "金盏花", "short": "金盏花", "role": "产金币", "cost": 50, "cooldown": 25.0, "hp": 300, "desc": "定期产出金币与银币的趣味植物"},
		40: {"name": "西瓜投手", "short": "西瓜投手", "role": "范围重炮", "cost": 300, "cooldown": 8.0, "hp": 300, "damage": 80, "splash_damage": 40, "attack_cd": 2.9, "desc": "曲射巨型西瓜造成高额直伤与 3×3 范围溅射"},
		41: {"name": "机枪射手", "short": "机枪射手", "role": "紫卡四发", "cost": 250, "cooldown": 35.0, "hp": 300, "desc": "紫卡升级（需种在双发射手上）：一次连发 4 颗豌豆"},
		42: {"name": "双子向日葵", "short": "双子葵", "role": "紫卡双阳", "cost": 150, "cooldown": 35.0, "hp": 300, "desc": "紫卡升级（需种在向日葵上）：双倍阳光产量"},
		43: {"name": "忧郁蘑菇", "short": "曾哥", "role": "紫卡环喷", "cost": 150, "cooldown": 35.0, "hp": 300, "desc": "紫卡升级（需种在大喷菇上）：3×3 疯狂高频穿透环喷"},
		44: {"name": "香蒲", "short": "香蒲", "role": "紫卡全屏", "cost": 225, "cooldown": 35.0, "hp": 300, "desc": "紫卡升级（需种在睡莲上）：全屏追踪尖刺还能打气球"},
		45: {"name": "冰瓜", "short": "冰瓜", "role": "紫卡群冻", "cost": 200, "cooldown": 35.0, "hp": 300, "desc": "紫卡升级（需种在西瓜投手上）：高伤范围溅射+群体冰冻"},
		46: {"name": "吸金磁", "short": "吸金磁", "role": "紫卡吸钱", "cost": 50, "cooldown": 35.0, "hp": 300, "desc": "紫卡升级（需种在磁力菇上）：自动吸附场上金银币"},
		47: {"name": "地刺王", "short": "地刺王", "role": "紫卡抗碾", "cost": 125, "cooldown": 35.0, "hp": 300, "desc": "紫卡升级（需种在地刺上）：超高伤害且能抗多次冰车/巨人砸击"},
		48: {"name": "玉米加农炮", "short": "玉米炮", "role": "紫卡核弹", "cost": 500, "cooldown": 40.0, "hp": 300, "desc": "紫卡升级（需种在相邻两株玉米投手上）：点击发射巨型玉米导弹"},
	}


static func get_all_zombie_meta() -> Dictionary:
	return {
		1:  {"name": "普通僵尸", "short": "普通", "role": "基础步兵", "hp": 270, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "bite_dps": 100, "desc": "经典基础步兵僵尸"},
		3:  {"name": "路障僵尸", "short": "路障", "role": "轻甲抗线", "hp": 270, "armor_hp": 370, "armor_slot": 1, "speed_scale": 1.0, "bite_dps": 100, "desc": "头戴塑料路障，血量较普通僵尸翻倍以上"},
		4:  {"name": "撑杆跳僵尸", "short": "撑杆跳", "role": "飞跃首株", "hp": 500, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "bite_dps": 100, "desc": "持杆快跑，直接跳过第一株非高坚果植物"},
		5:  {"name": "铁桶僵尸", "short": "铁桶", "role": "重甲前排", "hp": 270, "armor_hp": 1100, "armor_slot": 1, "speed_scale": 1.0, "bite_dps": 100, "desc": "头顶高耐久铁桶，极抗常规直线豌豆火力"},
		6:  {"name": "报纸僵尸", "short": "报纸", "role": "碎报狂暴", "hp": 270, "armor_hp": 150, "armor_slot": 2, "speed_scale": 1.0, "bite_dps": 100, "desc": "报纸破损后惊愕暴怒，移速与啃咬大幅飙升"},
		7:  {"name": "铁栅门僵尸", "short": "铁门", "role": "盾牌格挡", "hp": 270, "armor_hp": 1100, "armor_slot": 2, "speed_scale": 1.0, "bite_dps": 100, "desc": "手持铁门格挡正面豌豆，畏惧大喷菇与投手"},
		8:  {"name": "橄榄球僵尸", "short": "橄榄球", "role": "高速重甲", "hp": 270, "armor_hp": 1400, "armor_slot": 1, "speed_scale": 1.0, "bite_dps": 100, "desc": "披甲冲锋的猛男僵尸，高防高速极具压迫感"},
		9:  {"name": "舞王僵尸", "short": "舞王", "role": "召唤伴舞", "hp": 500, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "bite_dps": 100, "desc": "迈着太空步进场，不断在上下左右召唤伴舞僵尸"},
		12: {"name": "潜水僵尸", "short": "潜水", "role": "水下潜行", "hp": 270, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "bite_dps": 100, "desc": "在泳池水下潜行免疫直线子弹，啃植物时才露头"},
		13: {"name": "冰车僵尸", "short": "冰车", "role": "碾压铺冰", "hp": 1350, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "bite_dps": 100, "desc": "碾碎沿途植物并留下冰道，畏惧地刺/窝瓜/辣椒"},
		14: {"name": "雪橇车僵尸", "short": "雪橇车", "role": "冰道四人", "hp": 270, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "bite_dps": 100, "desc": "沿冰道俯冲出四名雪橇小队（无冰道时自动出冰车）"},
		15: {"name": "海豚骑士僵尸", "short": "海豚", "role": "水路飞跃", "hp": 500, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "bite_dps": 100, "desc": "骑海豚高速冲刺并跃过水路第一株植物"},
		16: {"name": "小丑僵尸", "short": "小丑", "role": "自爆破阵", "hp": 500, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "early_prob": 35, "desc": "怀抱玩偶匣狂奔，随机弹开自爆摧毁周围 3×3 植物"},
		17: {"name": "气球僵尸", "short": "气球", "role": "空中飞越", "hp": 270, "armor_hp": 20, "armor_slot": 1, "speed_scale": 1.0, "bite_dps": 100, "desc": "飘浮空中越过地面防线，需仙人掌/三叶草/香蒲克制"},
		18: {"name": "矿工僵尸", "short": "矿工", "role": "地道偷家", "hp": 370, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "bite_dps": 100, "desc": "钻地直达草坪最左侧破土反向啃食后排，需裂荚/磁力菇"},
		19: {"name": "跳跳僵尸", "short": "跳跳", "role": "连跳越阵", "hp": 500, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "bite_dps": 100, "desc": "踩着弹跳杆连续越过植物，畏惧高坚果与磁力菇"},
		20: {"name": "僵尸雪人", "short": "雪人", "role": "稀有彩蛋", "hp": 1350, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "bite_dps": 100, "desc": "稀有的神秘高血量僵尸，走半程会掉头逃跑"},
		22: {"name": "扶梯僵尸", "short": "扶梯", "role": "搭梯越盾", "hp": 500, "armor_hp": 500, "armor_slot": 2, "speed_scale": 1.0, "bite_dps": 100, "desc": "给坚果搭上梯子让后续僵尸直接爬过防线"},
		23: {"name": "投篮车僵尸", "short": "投篮车", "role": "远程砸后", "hp": 850, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "bite_dps": 100, "desc": "远距离投掷篮球狂砸后排植物，畏惧叶子保护伞"},
		24: {"name": "巨人僵尸", "short": "巨人", "role": "终极巨霸", "hp": 3000, "armor_hp": 0, "armor_slot": 0, "speed_scale": 1.0, "imp_hp": 270, "desc": "一锤砸扁植物，半血向后排投掷小鬼僵尸"},
	}


static var _cached_levels: Array[Dictionary] = []

static func get_all_levels() -> Array[Dictionary]:
	if not _cached_levels.is_empty():
		return _cached_levels

	var L: Array[Dictionary] = []

	# ==================== 第 1 大关：前院白天 (1-1 ~ 1-10) ====================
	var day_defs := [
		["1-1", "初入草坪", 10, 1, [1], [1, 2, 4, 5, 6, 3, 8], "入门第一关：普通僵尸来袭，体验答题解锁植物防线"],
		["1-2", "向日葵初绽", 10, 1, [1], [1, 2, 3, 4, 5, 6, 8], "僵尸数量增多，善用向日葵与樱桃炸弹扩大优势"],
		["1-3", "路障初现", 10, 1, [1, 3], [1, 2, 3, 4, 5, 6, 8], "路障僵尸登场！坚果与土豆雷能有效拖住前期攻势"],
		["1-4", "坚果防线", 10, 1, [1, 3], [1, 2, 3, 4, 5, 6, 8], "双路障夹击，搭建坚果前排 + 豌豆火力网"],
		["1-5", "白天反击战", 20, 1, [1, 3], [1, 2, 3, 4, 5, 6, 8], "首场 20 波双旗大战，检验火力布局与答题节奏"],
		["1-6", "撑杆飞跃", 20, 1, [1, 3, 4], [1, 2, 3, 4, 5, 6, 7], "撑杆跳僵尸登场！用前置炮灰或寒冰射手限制冲刺"],
		["1-7", "寒冰与大嘴", 20, 1, [1, 3, 4], [1, 2, 4, 6, 7, 8, 3], "寒冰减速配大嘴花吞噬，稳健化解撑杆跳突袭"],
		["1-8", "铁桶压境", 20, 1, [1, 3, 4, 5], [1, 2, 3, 4, 5, 6, 8], "高耐久铁桶僵尸来袭！双发射手与樱桃炸弹显神威"],
		["1-9", "前院决战前夜", 20, 1, [1, 3, 4, 5], [2, 3, 4, 6, 7, 8, 23], "路障/撑杆/铁桶齐聚，火炬配双发打出爆炸火力"],
		["1-10", "前院白天总攻", 30, 1, [1, 3, 4, 5], [2, 3, 4, 6, 7, 8, 23], "第1大关终极 30 波三面红旗大战！守住阳光草坪"],
	]
	for idx in range(day_defs.size()):
		var d = day_defs[idx]
		L.append({
			"id": d[0], "chapter": 1, "stage": idx + 1, "title": d[1],
			"scene": "front", "bg": ConstLevelData.GameBg.FrontDay, "bgm": ConstLevelData.GameBGM.FrontDay,
			"is_day": true, "is_fog": false, "is_rain": false, "tombstones": 0, "pre_pots": 0,
			"waves": d[2], "zombie_multy": d[3], "is_bungi": false, "is_boss": false,
			"zombies": d[4], "plants": d[5], "desc": d[6],
		})

	# ==================== 第 2 大关：前院黑夜 (2-1 ~ 2-10) ====================
	var night_defs := [
		["2-1", "夜幕降临", 10, 1, [1, 3, 6], [9, 10, 1, 4, 3, 6, 11], 4, "黑夜首关！0费小喷菇与阳光菇苏醒，迎战报纸僵尸"],
		["2-2", "墓碑初现", 20, 1, [1, 3, 5, 6], [9, 10, 11, 12, 4, 3, 8], 5, "墓碑在大波时会钻出僵尸，派墓碑吞噬者提前清理"],
		["2-3", "铁门重盾", 20, 1, [1, 3, 6, 7], [9, 10, 11, 12, 13, 4, 3], 5, "铁栅门僵尸格挡普通豌豆，大喷菇穿透孢子直击本体！"],
		["2-4", "魅惑反击", 20, 1, [1, 3, 4, 7], [9, 10, 11, 12, 13, 14, 4], 6, "魅惑菇可策反铁门/撑杆跳，胆小菇 25 阳光超高性价比"],
		["2-5", "墓碑夜袭", 20, 1, [1, 3, 5, 6, 7], [9, 10, 11, 12, 14, 15, 4], 7, "满屏墓碑夜间突袭，大喷菇 + 寒冰菇稳控全场"],
		["2-6", "橄榄球冲锋", 20, 1, [1, 3, 6, 7, 8], [9, 10, 11, 12, 13, 15, 4], 6, "高速高防橄榄球僵尸登场！魅惑菇或窝瓜樱桃强杀"],
		["2-7", "寒冰凝夜", 20, 1, [1, 3, 5, 7, 8], [9, 10, 11, 12, 14, 15, 3], 6, "铁桶与橄榄球双肉盾压阵，寒冰菇全屏定身救场"],
		["2-8", "舞王登台", 20, 1, [1, 3, 6, 7, 8, 9], [9, 10, 11, 12, 15, 16, 4], 7, "舞王僵尸召唤四周伴舞！毁灭菇与大喷菇群攻克制"],
		["2-9", "毁灭之夜", 20, 1, [1, 3, 4, 5, 7, 8, 9], [9, 10, 11, 12, 14, 15, 16], 7, "黑夜全员精锐集结，合理留存毁灭菇化解大波危机"],
		["2-10", "黑夜墓园总攻", 30, 1, [1, 3, 4, 5, 6, 7, 8, 9], [9, 10, 11, 12, 14, 15, 16], 8, "第2大关终极 30 波三旗夜战！全黑夜军团倾巢而出"],
	]
	for idx in range(night_defs.size()):
		var d = night_defs[idx]
		L.append({
			"id": d[0], "chapter": 2, "stage": idx + 1, "title": d[1],
			"scene": "front", "bg": ConstLevelData.GameBg.FrontNight, "bgm": ConstLevelData.GameBGM.FrontNight,
			"is_day": false, "is_fog": false, "is_rain": false, "tombstones": d[6], "pre_pots": 0,
			"waves": d[2], "zombie_multy": d[3], "is_bungi": false, "is_boss": false,
			"zombies": d[4], "plants": d[5], "desc": d[7],
		})

	# ==================== 第 3 大关：后院泳池 (3-1 ~ 3-10) ====================
	var pool_defs := [
		["3-1", "后院泳池", 10, 1, [1, 3], [17, 2, 1, 18, 4, 6, 8], "6 行水陆大战场开启！第 3~4 行泳池需先放置睡莲"],
		["3-2", "水下潜行", 20, 1, [1, 3, 5, 12], [17, 2, 18, 19, 20, 4, 8], "潜水僵尸潜伏水面！用缠绕水草或陆地窝瓜精准反制"],
		["3-3", "三线水火", 20, 1, [1, 3, 4, 12], [17, 2, 18, 19, 20, 21, 23], "三线射手配火炬树桩覆盖水陆三行，辣椒一键清行"],
		["3-4", "冰车压境", 20, 1, [1, 3, 5, 12, 13], [17, 2, 18, 20, 21, 22, 8], "冰车僵尸登场并铺设冰道！地刺可瞬间扎破冰车轮胎"],
		["3-5", "水陆反击战", 20, 1, [1, 3, 5, 12, 13], [17, 2, 19, 21, 22, 23, 24], "三线火炬 + 地刺组合，粉碎冰车与水下突击"],
		["3-6", "雪橇小队", 20, 1, [1, 3, 4, 13, 14], [17, 2, 18, 21, 22, 23, 24], "冰车与雪橇车联手！及时用辣椒融冰或地刺扎车"],
		["3-7", "高坚果防线", 20, 1, [1, 3, 5, 12, 13, 14], [17, 2, 19, 20, 22, 23, 24], "8000 血高坚果筑起铜墙铁壁，彻底挡住撑杆跳"],
		["3-8", "海豚飞跃", 20, 1, [1, 3, 5, 12, 15], [17, 2, 18, 19, 20, 24, 23], "海豚骑士僵尸飞跃水路！高坚果或水草直接截杀"],
		["3-9", "泳池大混战", 30, 1, [1, 3, 4, 5, 12, 13, 14, 15], [17, 2, 19, 21, 22, 23, 24], "泳池全明星军团三旗来袭，兼顾水路与陆地冰道"],
		["3-10", "后院泳池总攻", 30, 1, [1, 3, 4, 5, 6, 8, 12, 13, 14, 15], [17, 2, 19, 21, 22, 23, 24], "第3大关终极 30 波三旗水陆大战！"],
	]
	for idx in range(pool_defs.size()):
		var d = pool_defs[idx]
		L.append({
			"id": d[0], "chapter": 3, "stage": idx + 1, "title": d[1],
			"scene": "back", "bg": ConstLevelData.GameBg.Pool, "bgm": ConstLevelData.GameBGM.Pool,
			"is_day": true, "is_fog": false, "is_rain": false, "tombstones": 0, "pre_pots": 0,
			"waves": d[2], "zombie_multy": d[3], "is_bungi": false, "is_boss": false,
			"zombies": d[4], "plants": d[5], "desc": d[6],
		})

	# ==================== 第 4 大关：黑夜浓雾 (4-1 ~ 4-10) ====================
	var fog_defs := [
		["4-1", "迷雾初起", 10, 1, [1, 3, 6, 12], [17, 9, 10, 25, 26, 11, 24], false, "浓雾笼罩 6 行夜池！路灯花照亮迷雾，海蘑菇免费守水"],
		["4-2", "小丑惊魂", 20, 1, [1, 3, 5, 16], [17, 9, 10, 25, 26, 18, 24], false, "小丑僵尸潜行雾中自爆！尽快击杀或用磁力菇收走玩偶匣"],
		["4-3", "雾中防空", 20, 1, [1, 3, 12, 16, 17], [17, 10, 25, 26, 27, 28, 11], false, "气球僵尸低空飞来！仙人掌精准点射、三叶草一键吹飞"],
		["4-4", "三叶清雾", 20, 1, [1, 3, 5, 15, 17], [17, 10, 26, 27, 28, 29, 31], false, "三叶草同时吹散浓雾与气球，海豚气球立体夹击"],
		["4-5", "雾海突围", 20, 1, [1, 3, 5, 16, 17], [17, 10, 26, 28, 30, 31, 32], false, "杨桃五向火力 + 南瓜头套甲，稳守迷雾后院"],
		["4-6", "地道矿工", 20, 1, [1, 3, 5, 18], [17, 10, 26, 29, 30, 31, 32], false, "矿工僵尸从最左端破土偷家！裂荚射手与磁力菇完美克制"],
		["4-7", "星光护甲", 20, 1, [1, 3, 12, 16, 17, 18], [17, 10, 26, 28, 29, 30, 32], false, "气球 + 矿工 + 小丑多维进攻，磁力菇一人克制三路威胁"],
		["4-8", "弹跳危机", 20, 1, [1, 3, 5, 17, 19], [17, 10, 26, 28, 24, 31, 32], false, "跳跳僵尸连跳越阵！高坚果拦截或磁力菇没收弹跳杆"],
		["4-9", "浓雾全军", 30, 1, [1, 3, 5, 15, 16, 17, 18, 19], [17, 10, 26, 28, 29, 31, 32], false, "浓雾全兵种三旗决战，考验综合防空、防矿与防跳"],
		["4-10", "雷雨黑夜终章", 30, 1, [1, 3, 5, 7, 15, 16, 17, 18, 19], [17, 10, 26, 28, 30, 31, 32], true, "经典 4-10 雷雨黑夜！暴雨倾盆中的 30 波迷雾终极考验"],
	]
	for idx in range(fog_defs.size()):
		var d = fog_defs[idx]
		L.append({
			"id": d[0], "chapter": 4, "stage": idx + 1, "title": d[1],
			"scene": "back", "bg": ConstLevelData.GameBg.Fog, "bgm": ConstLevelData.GameBGM.Fog,
			"is_day": false, "is_fog": true, "is_rain": d[6], "tombstones": 0, "pre_pots": 0,
			"waves": d[2], "zombie_multy": d[3], "is_bungi": false, "is_boss": false,
			"zombies": d[4], "plants": d[5], "desc": d[7],
		})

	# ==================== 第 5 大关：屋顶决战 (5-1 ~ 5-10) ====================
	var roof_defs := [
		["5-1", "登上屋顶", 10, 1, false, false, [1, 3, 5], [34, 2, 33, 35, 4, 18, 3], "5 行斜面屋顶开启！前 4 列自带花盆，用卷心菜/玉米投手越坡攻击"],
		["5-2", "空降蹦极", 20, 1, true, false, [1, 3, 5, 19], [34, 2, 33, 35, 38, 24, 3], "大波时蹦极僵尸从天而降偷植物！种叶子保护伞全面防护"],
		["5-3", "黄油定身", 20, 1, true, false, [1, 3, 5, 8, 16], [34, 2, 33, 35, 38, 18, 21], "玉米投手黄油控场，搭配辣椒和窝瓜稳破橄榄/小丑"],
		["5-4", "扶梯登墙", 20, 1, true, false, [1, 3, 5, 7, 22], [34, 2, 33, 35, 38, 31, 40], "扶梯僵尸给防线搭梯子！西瓜投手与磁力菇/辣椒强力清梯"],
		["5-5", "屋顶大反攻", 20, 1, true, false, [1, 3, 5, 16, 22], [34, 2, 35, 38, 40, 21, 3], "重炮西瓜登场！3×3 范围溅射横扫屋顶大军"],
		["5-6", "投篮对轰", 20, 1, true, false, [1, 3, 5, 22, 23], [34, 2, 35, 38, 40, 31, 21], "投篮车僵尸远程狂砸后排！叶子保护伞完美弹飞全部篮球"],
		["5-7", "冰瓜重炮", 20, 1, true, false, [1, 3, 5, 8, 22, 23], [34, 2, 35, 38, 40, 45, 21], "解锁紫卡冰瓜（种在西瓜上）！全屏溅射+冰冻减速主宰屋顶"],
		["5-8", "巨人降临", 20, 1, true, false, [1, 3, 5, 22, 23, 24], [34, 2, 35, 38, 40, 18, 3], "终极巨人僵尸登场！一锤砸扁植物并扔小鬼，用樱桃/窝瓜/辣椒伺候"],
		["5-9", "屋顶最终防线", 30, 1, true, false, [1, 3, 5, 8, 16, 22, 23, 24], [34, 2, 35, 38, 40, 45, 21], "僵王前最后一战！30 波三旗屋顶全精锐总攻"],
		["5-10", "终极僵王博士战", 10, 1, true, true, [1, 3, 5, 6, 7, 8, 9, 15, 22, 24], [34, 33, 35, 40, 15, 21, 38], "冒险模式大结局！寒冰菇熄灭僵王火球、辣椒融化僵王冰球，击败僵王博士！"],
	]
	for idx in range(roof_defs.size()):
		var d = roof_defs[idx]
		var is_boss: bool = d[5]
		L.append({
			"id": d[0], "chapter": 5, "stage": idx + 1, "title": d[1],
			"scene": "roof",
			"bg": ConstLevelData.GameBg.RoofNight if is_boss else ConstLevelData.GameBg.Roof,
			"bgm": ConstLevelData.GameBGM.Boss if is_boss else ConstLevelData.GameBGM.Roof,
			"is_day": not is_boss, "is_fog": false, "is_rain": false, "tombstones": 0, "pre_pots": 4,
			"waves": d[2], "zombie_multy": d[3], "is_bungi": d[4], "is_boss": is_boss,
			"zombies": d[6], "plants": d[7], "desc": d[8],
		})

	_cached_levels = L
	return _cached_levels


static func get_level_by_id(level_id: String) -> Dictionary:
	for lv in get_all_levels():
		if str(lv["id"]) == level_id:
			return lv
	return get_all_levels()[0]


static func get_next_level_id(level_id: String) -> String:
	var all := get_all_levels()
	for i in range(all.size()):
		if str(all[i]["id"]) == level_id:
			if i + 1 < all.size():
				return str(all[i + 1]["id"])
			return ""
	return ""


static func get_chapter_levels(chapter_id: int) -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	for lv in get_all_levels():
		if int(lv["chapter"]) == chapter_id:
			res.append(lv)
	return res
