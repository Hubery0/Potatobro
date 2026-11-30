extends "res://scripts/weapons/Weapon.gd"


func _init() -> void:
	kind = "bottle"
	display_name = "霰弹枪"
	base_damage = 15.0
	base_interval = 1.25


func _attack() -> void:
	var muzzle: Vector2 = _muzzle()
	var count: int = 3 if tier >= 3 else 1
	if tier >= 4:
		count += 1
	var area: float = 60.0 * range_mult()
	var aim_pos: Vector2 = target.global_position if is_instance_valid(target) else player.global_position + Vector2.RIGHT
	if manual() and manager != null:
		aim_pos = manager.call("aim_world") as Vector2
	for i in count:
		var dest: Vector2 = aim_pos + Vector2(0.0, (float(i) - (count - 1) * 0.5) * 42.0)
		var dir: Vector2 = (dest - muzzle).normalized()
		var flight: float = clampf(muzzle.distance_to(dest) / 540.0, 0.3, 1.2)
		var hit := roll_hit()
		_spawn_shot(muzzle, dir, 540.0, int(hit.damage), "bottle", {
			"lifetime": flight,
			"explode_radius": area,
			"crit": hit.crit,
		})


func _draw_icon(s: float) -> void:
	draw_circle(Vector2(0.0, 2.0 * s), 5.0 * s, Color(0.36, 0.8, 0.5))
	draw_rect(Rect2(-1.8 * s, -8.0 * s, 3.6 * s, 6.0 * s), Color(0.32, 0.72, 0.45))
	draw_circle(Vector2(-1.5 * s, 0.0), 1.5 * s, Color(1, 1, 1, 0.55))
