extends "res://scripts/weapons/Weapon.gd"


func _init() -> void:
	kind = "fork"
	display_name = "长剑"
	base_damage = 7.0
	base_interval = 0.25


func _attack() -> void:
	var origin: Vector2 = player.global_position
	var aim: Vector2 = _aim()
	var reach: float = 70.0 * range_mult()
	var half: float = 30.0 if tier < 3 else 60.0
	var hits: int = 1 if tier < 3 else 3
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		var to: Vector2 = node.global_position - origin
		if to.length() > reach + 14.0:
			continue
		if absf(rad_to_deg(aim.angle_to(to))) > half:
			continue
		for h in hits:
			if not is_instance_valid(node):
				break
			var hit := roll_hit()
			node.take_damage(int(hit.damage), hit.crit)
	var fx: Node2D = FX.instantiate()
	fx.mode = "arc"
	fx.radius = reach
	fx.spread = half * 2.0
	fx.color = Color(1.0, 0.6, 0.8, 0.9)
	fx.line_width = 4.0
	fx.duration = 0.12
	fx.rotation = aim.angle()
	_world().add_child(fx)
	fx.global_position = origin


func _draw_icon(s: float) -> void:
	var col := Color(0.95, 0.62, 0.78)
	draw_rect(Rect2(-1.6 * s, -2.0 * s, 3.2 * s, 10.0 * s), col)
	for i in 3:
		var x: float = (-4.0 + i * 4.0) * s
		draw_rect(Rect2(x - 1.0, -10.0 * s, 2.0 * s, 8.0 * s), col)
