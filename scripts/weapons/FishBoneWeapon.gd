extends "res://scripts/weapons/Weapon.gd"


func _init() -> void:
	kind = "bone"
	display_name = "战斧"
	base_damage = 11.0
	base_interval = 1.4


func _attack() -> void:
	var muzzle: Vector2 = _muzzle()
	var aim: Vector2 = _aim()
	var count: int = 3 if tier >= 3 else 1
	if tier >= 4:
		count += 1
	for i in count:
		var a: float = deg_to_rad((float(i) - (count - 1) * 0.5) * 14.0)
		var hit := roll_hit()
		_spawn_shot(muzzle, aim.rotated(a), 700.0, int(hit.damage), "bone", {
			"boomerang": true,
			"return_after": 0.52 * range_mult(),
			"pierce": 3,
			"lifetime": 2.2,
			"crit": hit.crit,
		})


func _draw_icon(s: float) -> void:
	var col := Color(0.95, 0.93, 0.86)
	draw_line(Vector2(-7.0 * s, 0.0), Vector2(7.0 * s, 0.0), col, 2.5, true)
	for i in 3:
		var x: float = (-4.5 + i * 4.5) * s
		draw_line(Vector2(x, -4.0 * s), Vector2(x, 4.0 * s), col, 1.6, true)
	draw_circle(Vector2(-8.0 * s, -3.0 * s), 2.0 * s, col)
	draw_circle(Vector2(8.0 * s, 3.0 * s), 2.0 * s, col)
