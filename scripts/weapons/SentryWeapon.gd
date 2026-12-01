extends "res://scripts/weapons/Weapon.gd"

## 哨戒炮：部署自动炮台，普通角色最多同时 2 台（工程师 3 台）；炮台到时间会自动消失。

const SENTRY := preload("res://scenes/Sentry.tscn")

var _turrets: Array = []


func _init() -> void:
	kind = "sentry"
	display_name = "哨戒炮"
	base_damage = 7.0
	base_interval = 4.5


func _is_engineer() -> bool:
	return is_instance_valid(player) and String(player.get("passive")) == "engineer"


func _max_turrets() -> int:
	return 3 if _is_engineer() else 2


func _ready_to_fire() -> bool:
	if not is_instance_valid(player):
		return false
	if manual():
		if not _can_manual_fire():
			return false
	elif not is_instance_valid(target):
		return false
	_turrets = _turrets.filter(func(t): return is_instance_valid(t))
	return _turrets.size() < _max_turrets()


func _attack() -> void:
	var s: Node2D = SENTRY.instantiate()
	s.damage = damage_value(false)
	var life_mult: float = 1.3 if _is_engineer() else 1.0
	s.lifetime = (9.0 + float(tier)) * life_mult
	# 初始 4 连发，升级同时增加连发数、缩短连发间隔与轮间隔
	s.burst_count = 3 + tier
	s.burst_interval = 0.09
	s.fire_interval = maxf(0.85, 1.75 - 0.16 * float(tier))
	s.range = (230.0 + 12.0 * float(tier)) * range_mult()
	_world().add_child(s)
	var pos: Vector2
	if manual() and manager != null:
		# 手动模式：炮台放在鼠标点的位置，放好后仍然自动攻击
		pos = manager.call("aim_world") as Vector2
	else:
		pos = player.global_position + _aim() * 34.0
	var b: Rect2 = player.arena_bounds.grow(-30.0)
	pos.x = clampf(pos.x, b.position.x, b.end.x)
	pos.y = clampf(pos.y, b.position.y, b.end.y)
	s.global_position = pos
	_turrets.append(s)


func _draw_icon(s: float) -> void:
	draw_rect(Rect2(-6.0 * s, -3.0 * s, 10.0 * s, 6.0 * s), Color(0.55, 0.55, 0.6))
	draw_circle(Vector2(5.0 * s, 0.0), 2.0 * s, Color(0.9, 0.3, 0.25))
