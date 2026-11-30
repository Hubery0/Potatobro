extends "res://scripts/weapons/Weapon.gd"

const SLASH := preload("res://scenes/SlashSweep.tscn")

## 每级成长：攻击距离、扇形半角（度）。
const REACH := [150.0, 165.0, 185.0, 210.0]
const HALF := [55.0, 60.0, 67.5, 75.0]


func _init() -> void:
	kind = "fork"
	display_name = "长剑"
	base_damage = 7.0
	base_interval = 0.25


func _reach() -> float:
	return float(REACH[tier - 1]) * range_mult()


func _half_angle() -> float:
	return float(HALF[tier - 1])


## 目标在剑够不到的距离时就别挥了，避免空挥；手动模式则点一下挥一下。
func _ready_to_fire() -> bool:
	if manual():
		return _can_manual_fire()
	if not is_instance_valid(player) or not is_instance_valid(target):
		return false
	return player.global_position.distance_to(target.global_position) <= _reach() + 18.0


## 横扫前方一整片扇形：范围内的怪都吃伤害，视觉是一把放大的长剑扫过。
## 每升一级，距离、扇形角度、伤害都会变大，剑本身也会变大。
func _attack() -> void:
	var origin: Vector2 = player.global_position
	var half: float = _half_angle()
	var reach: float = _reach()
	var aim: Vector2 = _aim()
	# 以攻击范围内怪物的平均方向作为横扫中心，人群偏在一侧时也能尽量扫全
	var sum := Vector2.ZERO
	var count: int = 0
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		var to: Vector2 = node.global_position - origin
		if to.length() > reach + 18.0 or to.length() < 0.01:
			continue
		sum += to.normalized()
		count += 1
	if not manual() and count >= 2 and sum.length() > 0.05:
		aim = sum.normalized()

	var hits: int = 1
	if tier >= 3:
		hits = 2
	if tier >= 4:
		hits = 3
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		var to: Vector2 = node.global_position - origin
		if to.length() > reach + 18.0:
			continue
		if absf(rad_to_deg(aim.angle_to(to))) > half:
			continue
		for h in hits:
			if not is_instance_valid(node):
				break
			var hit := roll_hit()
			node.take_damage(int(hit.damage), hit.crit)

	var fx: Node2D = SLASH.instantiate()
	fx.radius = reach
	fx.spread_deg = half * 2.0
	fx.color = Color(1.0, 1.0, 1.0, 1.0)
	fx.duration = 0.28
	fx.rotation = aim.angle()
	_world().add_child(fx)
	# 剑柄落在人物外侧一点，而不是插在人物中心
	fx.global_position = origin + aim * 20.0


func _draw_icon(s: float) -> void:
	var col := Color(0.95, 0.62, 0.78)
	draw_rect(Rect2(-1.6 * s, -2.0 * s, 3.2 * s, 10.0 * s), col)
	for i in 3:
		var x: float = (-4.0 + i * 4.0) * s
		draw_rect(Rect2(x - 1.0, -10.0 * s, 2.0 * s, 8.0 * s), col)
