extends "res://scripts/weapons/Weapon.gd"

## 火焰喷射器：短距离内持续喷出锥形火焰，命中点燃目标（持续伤害）。
## 射程短、角度宽，适合贴脸清群；和冻结/回旋镖搭配可以边控边烧。

const FLAME := preload("res://scenes/FlameCone.tscn")
## 命中判定给敌人身体留的余量；改成和特效长度一致后，碰到火焰就能吃到伤害。
const HIT_MARGIN := 18.0


func _init() -> void:
	kind = "flame"
	display_name = "火焰喷射器"
	base_damage = 5.0
	base_interval = 0.28


func _reach() -> float:
	return (120.0 + 12.0 * float(tier - 1)) * range_mult()


## 目标不在火焰射程内就不喷，避免对着远处空喷；手动模式按住左键朝鼠标喷。
func _ready_to_fire() -> bool:
	if manual():
		return _can_manual_fire()
	if not is_instance_valid(player) or not is_instance_valid(target):
		return false
	return player.global_position.distance_to(target.global_position) <= _reach() + HIT_MARGIN


func _attack() -> void:
	var origin: Vector2 = player.global_position
	var aim: Vector2 = _aim()
	var reach: float = _reach()
	var half: float = 22.0 + 2.0 * float(tier)
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		var to: Vector2 = node.global_position - origin
		if to.length() > reach + HIT_MARGIN:
			continue
		if absf(rad_to_deg(aim.angle_to(to))) > half:
			continue
		var hit := roll_hit()
		node.take_damage(int(hit.damage), hit.crit)
		if is_instance_valid(node) and node.has_method("apply_burn"):
			node.apply_burn(2 + tier, 2.0)

	var fx: Node2D = FLAME.instantiate()
	fx.radius = reach
	fx.spread_deg = half * 2.0
	fx.duration = 0.3
	fx.rotation = aim.angle()
	_world().add_child(fx)
	fx.global_position = origin


func _draw_icon(s: float) -> void:
	var col := Color(1.0, 0.62, 0.2)
	draw_rect(Rect2(-8.0 * s, -3.0 * s, 12.0 * s, 6.0 * s), col)
	draw_circle(Vector2(6.0 * s, 0.0), 4.0 * s, Color(1.0, 0.85, 0.3))
