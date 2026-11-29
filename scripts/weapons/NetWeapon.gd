extends "res://scripts/weapons/Weapon.gd"


func _init() -> void:
	kind = "net"
	display_name = "法杖"
	base_damage = 3.0
	base_interval = 0.5


func _attack() -> void:
	var center: Vector2 = player.global_position
	var r: float = _radius()
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		var to: Vector2 = node.global_position - center
		if to.length() > r:
			continue
		var hit := roll_hit()
		node.take_damage(int(hit.damage), hit.crit)
		if node.has_method("apply_slow"):
			node.apply_slow(0.3, 0.6)
		if tier >= 3 and node.has_method("apply_knockback") and to.length() > 1.0:
			node.apply_knockback(-to.normalized() * 10.0)


func _radius() -> float:
	return (215.0 if tier >= 3 else 135.0) * range_mult()


func _draw() -> void:
	if not is_instance_valid(player):
		return
	var c: Vector2 = player.global_position - global_position
	var r: float = _radius()
	draw_circle(c, r, Color(0.35, 0.7, 0.5, 0.09))
	for i in 10:
		var a: float = TAU * float(i) / 10.0
		draw_line(c, c + Vector2.RIGHT.rotated(a) * r, Color(0.55, 0.85, 0.65, 0.16), 1.0, true)
	draw_arc(c, r, 0.0, TAU, 48, Color(0.55, 0.85, 0.65, 0.4), 1.5, true)
	draw_circle(c, 3.0, Color(0.6, 0.9, 0.7, 0.5))


func _draw_icon(s: float) -> void:
	var col := Color(0.55, 0.8, 0.62)
	draw_arc(Vector2.ZERO, 6.0 * s, 0.0, TAU, 16, col, 1.5, true)
	draw_line(Vector2(-6.0 * s, 0.0), Vector2(6.0 * s, 0.0), col, 1.0, true)
	draw_line(Vector2(0.0, -6.0 * s), Vector2(0.0, 6.0 * s), col, 1.0, true)
