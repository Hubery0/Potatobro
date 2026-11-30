extends "res://scripts/weapons/Weapon.gd"


func _init() -> void:
	kind = "battery"
	display_name = "激光枪"
	base_damage = 9.0
	base_interval = 1.2


func _attack() -> void:
	var jumps: int = 5 if tier >= 3 else 2
	var current: Node2D = target
	var aim_pos: Vector2 = player.global_position + Vector2.RIGHT
	if manual() and manager != null:
		aim_pos = manager.call("aim_world") as Vector2
		current = _nearest(aim_pos, 46.0, [])
	elif is_instance_valid(target):
		aim_pos = target.global_position
	var hit: Array = []
	var pts: PackedVector2Array = PackedVector2Array()
	pts.append(player.global_position)
	if manual() and not is_instance_valid(current):
		# 手动模式没点中怪时，只画一道指向鼠标的激光，不造成伤害
		pts.append(aim_pos)
	var first_hit := roll_hit()
	var dmg: float = float(first_hit.damage)
	var crit_pending: bool = first_hit.crit
	var last_pos: Vector2 = player.global_position
	while is_instance_valid(current) and hit.size() <= jumps:
		pts.append(current.global_position)
		hit.append(current)
		current.take_damage(maxi(int(round(dmg)), 1), crit_pending)
		crit_pending = false
		dmg *= 0.7
		last_pos = current.global_position
		current = _nearest(last_pos, 170.0 * range_mult(), hit)
	if pts.size() >= 2:
		var fx: Node2D = FX.instantiate()
		fx.mode = "line"
		fx.points = pts
		fx.color = Color(0.6, 0.85, 1.0, 0.95)
		fx.line_width = 3.0
		fx.duration = 0.16
		_world().add_child(fx)
		fx.global_position = Vector2.ZERO
	if tier >= 3 and not hit.is_empty():
		for node in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(node) or not (node is Node2D):
				continue
			if node.global_position.distance_to(last_pos) <= 45.0:
				node.take_damage(maxi(int(round(float(damage_value()) * 0.5)), 1))


func _nearest(from: Vector2, radius: float, exclude: Array) -> Node2D:
	var best: Node2D = null
	var best_d: float = radius
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		if node in exclude:
			continue
		var d: float = from.distance_to(node.global_position)
		if d < best_d:
			best_d = d
			best = node
	return best


func _draw_icon(s: float) -> void:
	draw_rect(Rect2(-3.5 * s, -6.0 * s, 7.0 * s, 12.0 * s), Color(0.42, 0.68, 0.95))
	draw_rect(Rect2(-1.5 * s, -8.0 * s, 3.0 * s, 2.0 * s), Color(0.75, 0.78, 0.8))
	draw_line(Vector2(-2.0 * s, 0.0), Vector2(2.0 * s, 0.0), Color(1, 1, 1, 0.85), 1.5)
	draw_line(Vector2(0.0, -2.0 * s), Vector2(0.0, 2.0 * s), Color(1, 1, 1, 0.85), 1.5)
