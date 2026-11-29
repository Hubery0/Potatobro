extends "res://scripts/weapons/Weapon.gd"


func _init() -> void:
	kind = "can"
	display_name = "手枪"
	base_damage = 8.0
	base_interval = 0.25


func _attack() -> void:
	var dir := _aim()
	var count: int = 3 if tier >= 3 else 1
	if tier >= 4:
		count += 1
	for i in count:
		var a: float = deg_to_rad((float(i) - (count - 1) * 0.5) * 12.0)
		var hit := roll_hit()
		_spawn_shot(_muzzle(), dir.rotated(a), 700.0, int(hit.damage), "can", {
			"lifetime": 1.3 * range_mult(),
			"crit": hit.crit,
		})


func _draw_icon(s: float) -> void:
	draw_rect(Rect2(-4.0 * s, -7.0 * s, 8.0 * s, 14.0 * s), Color(0.82, 0.84, 0.88))
	draw_rect(Rect2(-4.0 * s, -2.0 * s, 8.0 * s, 5.0 * s), Color(0.86, 0.28, 0.22))
	draw_line(Vector2(-3.0 * s, -5.5 * s), Vector2(3.0 * s, -5.5 * s), Color(1, 1, 1, 0.7), 1.0)
