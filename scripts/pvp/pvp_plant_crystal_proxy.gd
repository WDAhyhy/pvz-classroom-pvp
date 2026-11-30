extends BrainOnZombieMode
class_name PvpPlantCrystalProxy
## 左侧植物方生命水晶单行受击代理（继承 BrainOnZombieMode，令撑杆跳自动停步不翻越、普通/铁桶/报纸持续啃咬、巨人挥杆重砸，所有伤害汇总至植物总水晶）

signal proxy_hit(dmg: int, hit_pos: Vector2, is_heavy: bool)


func _ready() -> void:
	max_hp = 999999999
	curr_hp = max_hp
	if is_instance_valid(brain_body):
		brain_body.visible = false


func be_attack_once(_attack_value: int = 25) -> void:
	if is_death:
		return
	var dmg := 35
	# 查找当前重叠啃咬本行水晶的僵尸配置伤害
	if is_instance_valid(Global.main_game) and is_instance_valid(Global.main_game.zombie_manager):
		if lane >= 0 and lane < Global.main_game.zombie_manager.all_zombies_2d.size():
			for z: Zombie000Base in Global.main_game.zombie_manager.all_zombies_2d[lane]:
				if is_instance_valid(z) and not z.is_death and absf(z.global_position.x - global_position.x) < 95.0:
					var z_id := _guess_zombie_id(z)
					var z_cfg: Dictionary = PvpSession.cfg["zombies"].get(str(z_id), {})
					dmg = int(z_cfg.get("crystal_dmg", 35))
					if z is Zombie006Paper and z.is_gasp:
						dmg = roundi(dmg * 1.6)
					break
	proxy_hit.emit(maxi(1, dmg), global_position + Vector2(10, -28), false)


func _guess_zombie_id(z: Zombie000Base) -> int:
	if z.has_meta("pvp_zombie_id"):
		return int(z.get_meta("pvp_zombie_id"))
	if z is Zombie024Gargantuar:
		return 24
	if z is Zombie016Jackbox:
		return 16
	if z is Zombie006Paper:
		return 6
	if z is Zombie004PoleVaulter:
		return 4
	if z.name.contains("Bucket"):
		return 5
	if z.name.contains("Cone"):
		return 3
	return 1


func be_flattened() -> void:
	if is_death:
		return
	var g_cfg: Dictionary = PvpSession.cfg["zombies"].get("24", {})
	var smash_dmg: int = int(g_cfg.get("crystal_dmg", 240))
	EventBus.push_event("main_game_camera_shake", [Vector2(6, 8), 0.25, 22.0])
	proxy_hit.emit(maxi(1, smash_dmg), global_position + Vector2(14, -36), true)
