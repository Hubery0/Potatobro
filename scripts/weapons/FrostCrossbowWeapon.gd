extends "res://scripts/weapons/Weapon.gd"

## 冰霜弩：射出冰箭，命中减速并叠加冰霜，叠满 5 层冻结目标。
## 冻结目标受到 30% 额外伤害——冻住后接长剑横扫/回旋镖回程很舒服。
## 升级增加箭数、穿透和减速/冰霜强度。

const ARROW_SPEED := 760.0


func _init() -> void:
	kind = "frostbow"
	display_name = "冰霜弩"
	base_damage = 10.0
	base_interval = 0.95


func _attack() -> void:
	var aim: Vector2 = _aim()
	var count: int = 1
	if tier >= 3:
		count = 2
	if tier >= 4:
		count = 3
	for i in count:
		var spread: float = deg_to_rad((float(i) - (count - 1) * 0.5) * 8.0)
		var hit := roll_hit()
		_spawn_shot(_muzzle(), aim.rotated(spread), ARROW_SPEED, int(hit.damage), "ice", {
			"pierce": 1 if tier < 3 else 2,
			"radius": 12.0,
			"lifetime": 1.6,
			"slow_percent": 0.28 if tier < 3 else 0.36,
			"slow_duration": 0.9 if tier < 3 else 1.1,
			"frost": 1 if tier < 3 else 2,
			"freeze_duration": 1.2,
			"crit": hit.crit,
		})


func _draw_icon(s: float) -> void:
	var col := Color(0.62, 0.86, 1.0)
	draw_line(Vector2(-8.0 * s, 0.0), Vector2(8.0 * s, 0.0), col, 2.0, true)
	draw_line(Vector2(0.0, -7.0 * s), Vector2(0.0, 7.0 * s), col, 2.0, true)
	draw_circle(Vector2.ZERO, 2.0 * s, col)
