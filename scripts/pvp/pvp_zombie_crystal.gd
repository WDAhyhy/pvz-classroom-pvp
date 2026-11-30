extends ZB000Base
class_name PvpZombieCrystal
## 右侧僵尸方暗影水晶（继承 ZB000Base，天然支持全5行植物锁定、直线子弹命中、投手抛射命中，且有僵尸在前时由僵尸优先挡枪）

signal crystal_damaged(new_hp: int, max_hp: int, dmg: int, hit_pos: Vector2)
signal crystal_destroyed

const TEX_NORMAL := preload("res://assets/pvp/zombie_crystal.png")
const TEX_DAMAGED := preload("res://assets/pvp/zombie_crystal_damaged.png")

var crystal_sprite: Sprite2D
var flash_timer: float = 0.0
var bob_time: float = 0.0


func _ready() -> void:
	character_init_type = E_CharacterInitType.IsNorm
	super()
	crystal_sprite = get_node_or_null("Body/BodyCorrect/CrystalSprite") as Sprite2D
	if is_instance_valid(hp_component):
		hp_component.is_can_look_hp = false
		hp_component.visible = false


func setup_crystal_hp(max_val: int) -> void:
	hp_component.max_hp = maxi(1, max_val)
	hp_component.curr_hp = hp_component.max_hp
	is_death = false
	_refresh_crystal_tex()


func sync_max_hp(new_max: int) -> void:
	new_max = maxi(1, new_max)
	if hp_component.max_hp == new_max:
		return
	var ratio := float(hp_component.curr_hp) / float(maxi(1, hp_component.max_hp))
	hp_component.max_hp = new_max
	if not is_death:
		hp_component.curr_hp = maxi(1, roundi(new_max * ratio))
	_refresh_crystal_tex()


func _process(delta: float) -> void:
	bob_time += delta
	if is_instance_valid(crystal_sprite):
		crystal_sprite.position.y = -118.0 + sin(bob_time * 2.4) * 3.5
		if flash_timer > 0.0:
			flash_timer = maxf(0.0, flash_timer - delta)
			crystal_sprite.modulate = Color(1.9, 1.6, 2.0, 1.0)
		else:
			crystal_sprite.modulate = Color.WHITE


func _refresh_crystal_tex() -> void:
	if not is_instance_valid(crystal_sprite):
		return
	var ratio := float(hp_component.curr_hp) / float(maxi(1, hp_component.max_hp))
	crystal_sprite.texture = TEX_DAMAGED if ratio < 0.5 else TEX_NORMAL


func be_attacked_bullet(attack_value: int, _bullet_mode: BulletRegistry.AttackMode = BulletRegistry.AttackMode.Norm, _is_drop: bool = true, _trigger_be_attack_SFX := true) -> void:
	if is_death or not _can_receive_damage():
		return
	var mult: float = float(PvpSession.cfg["global"].get("bullet_to_crystal_mult", 1.0))
	var final_dmg := maxi(1, roundi(float(attack_value) * mult))
	flash_timer = 0.12
	hp_component.Hp_loss(final_dmg, BulletRegistry.AttackMode.Norm, false, false, false)
	_refresh_crystal_tex()
	crystal_damaged.emit(hp_component.curr_hp, hp_component.max_hp, final_dmg, global_position + Vector2(-18, -110))
	if hp_component.curr_hp <= 0:
		crystal_destroyed.emit()


func be_ice_decelerate(_time: float) -> void:
	# 水晶不受寒冰减速染色影响
	pass


func be_ice_freeze(_time: float, _new_time_ice_end_decelerate: float) -> void:
	pass
