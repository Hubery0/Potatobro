extends "res://scripts/weapons/Weapon.gd"


func _init() -> void:
	kind = "tire"
	display_name = "电锯"
	base_damage = 18.0
	base_interval = 2.2


func _attack() -> void:
	var aim: Vector2 = _aim()
	var big: bool = tier >= 3
	var start: Vector2 = player.global_position + aim * 30.0
	var bounds: Rect2 = player.arena_bounds
	var hit := roll_hit()
	_spawn_shot(start, aim, 300.0 if big else 260.0, int(hit.damage), "tire", {
		"radius": 38.0 if big else 26.0,
		"pierce": 99,
		"lifetime": 4.0,
		"bounces": 3,
		"bounds": bounds,
		"knockback": 70.0 if big else 40.0,
		"spin": 12.0,
		"crit": hit.crit,
	})


func _draw_icon(s: float) -> void:
	draw_circle(Vector2.ZERO, 7.0 * s, Color(0.15, 0.15, 0.17))
	draw_circle(Vector2.ZERO, 4.0 * s, Color(0.26, 0.26, 0.3))
	draw_circle(Vector2.ZERO, 1.6 * s, Color(0.6, 0.55, 0.45))
