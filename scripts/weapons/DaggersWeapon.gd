extends "res://scripts/weapons/Weapon.gd"

## 双持匕首：极快的短刺，范围窄，暴击率额外 +12%，一次两下。


func _init() -> void:
	kind = "daggers"
	display_name = "双持匕首"
	base_damage = 4.5
	base_interval = 0.26


func _attack() -> void:
	var origin: Vector2 = player.global_position
	var aim: Vector2 = _aim()
	var reach: float = 96.0 * range_mult()
	var half: float = 20.0
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		var to: Vector2 = node.global_position - origin
		if to.length() > reach + 16.0:
			continue
		if absf(rad_to_deg(aim.angle_to(to))) > half:
			continue
		for i in 2:
			if not is_instance_valid(node):
				break
			var crit: bool = randf() < (_stat("crit_chance") + 0.12)
			node.take_damage(damage_value(crit), crit)

	var fx: Node2D = FX.instantiate()
	fx.mode = "arc"
	fx.radius = reach
	fx.spread = 34.0
	fx.color = Color(0.92, 0.96, 1.0, 0.8)
	fx.line_width = 3.0
	fx.duration = 0.08
	fx.rotation = aim.angle()
	_world().add_child(fx)
	fx.global_position = origin


func _draw_icon(s: float) -> void:
	var col := Color(0.85, 0.88, 0.92)
	draw_line(Vector2(-6.0 * s, 0.0), Vector2(6.0 * s, 0.0), col, 1.6, true)
	draw_line(Vector2(-6.0 * s, 3.0 * s), Vector2(4.0 * s, 3.0 * s), col, 1.6, true)
