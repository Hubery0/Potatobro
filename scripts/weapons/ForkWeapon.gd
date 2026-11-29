extends "res://scripts/weapons/Weapon.gd"

const SLASH := preload("res://scenes/SlashSweep.tscn")


func _init() -> void:
	kind = "fork"
	display_name = "长剑"
	base_damage = 7.0
	base_interval = 0.25


## 横扫前方一整片扇形：范围内的怪都吃伤害，视觉是一把放大的长剑扫过。
func _attack() -> void:
	var origin: Vector2 = player.global_position
	var half: float = 55.0 if tier < 3 else 65.0
	var reach: float = (130.0 if tier < 3 else 150.0) * range_mult()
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
	if count >= 2 and sum.length() > 0.05:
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
	fx.global_position = origin


func _draw_icon(s: float) -> void:
	var col := Color(0.95, 0.62, 0.78)
	draw_rect(Rect2(-1.6 * s, -2.0 * s, 3.2 * s, 10.0 * s), col)
	for i in 3:
		var x: float = (-4.0 + i * 4.0) * s
		draw_rect(Rect2(x - 1.0, -10.0 * s, 2.0 * s, 8.0 * s), col)
