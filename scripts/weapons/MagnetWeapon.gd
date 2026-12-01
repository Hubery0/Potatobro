extends "res://scripts/weapons/Weapon.gd"

## 磁力枪：发射引力球，展开引力场把周围的怪吸向中心并造成少量持续伤害。

const ORB := preload("res://scenes/MagnetOrb.tscn")


func _init() -> void:
	kind = "magnet"
	display_name = "磁力枪"
	base_damage = 3.0
	base_interval = 2.4


func _attack() -> void:
	var orb: Node2D = ORB.instantiate()
	orb.direction = _aim()
	orb.speed = 520.0
	orb.travel_time = 0.28
	orb.field_time = 1.2 + 0.1 * float(tier)
	orb.radius = (95.0 + 8.0 * float(tier)) * range_mult()
	orb.pull = 150.0 + 12.0 * float(tier)
	orb.tick_damage = damage_value(false)
	orb.bounds = player.arena_bounds
	_world().add_child(orb)
	orb.global_position = _muzzle()


func _draw_icon(s: float) -> void:
	draw_arc(Vector2.ZERO, 7.0 * s, 0.0, TAU, 16, Color(0.75, 0.6, 1.0), 2.0, true)
	draw_circle(Vector2.ZERO, 2.2 * s, Color(0.9, 0.85, 1.0))
