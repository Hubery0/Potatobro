extends "res://scripts/weapons/Weapon.gd"

## 格斗拳套：贴脸快速连拳，范围短、出手快，附带击退。
## 攻击时用左右两只手套的本地素材交替出拳。

const STRIKE := preload("res://scenes/MeleeStrike.tscn")
const TEX_A := preload("res://assets/game/sprites/Fx/GauntletA.png")
const TEX_B := preload("res://assets/game/sprites/Fx/GauntletB.png")

var _hand: int = 0


func _init() -> void:
	kind = "gauntlet"
	display_name = "格斗拳套"
	base_damage = 3.5
	base_interval = 0.16


func _attack() -> void:
	var origin: Vector2 = player.global_position
	var aim: Vector2 = _aim()
	var reach: float = 82.0 * range_mult()
	var half: float = 35.0
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		var to: Vector2 = node.global_position - origin
		if to.length() > reach + 16.0:
			continue
		if absf(rad_to_deg(aim.angle_to(to))) > half:
			continue
		var hit := roll_hit()
		node.take_damage(int(hit.damage), hit.crit)
		if node.has_method("apply_knockback"):
			node.apply_knockback(aim * 70.0)

	_hand = 1 - _hand
	var strike: Node2D = STRIKE.instantiate()
	strike.texture = TEX_A if _hand == 0 else TEX_B
	strike.direction = aim
	strike.start_offset = 16.0
	strike.distance = 40.0
	strike.lateral = -9.0 if _hand == 0 else 9.0
	strike.art_scale = 0.34
	strike.duration = 0.15
	_world().add_child(strike)
	strike.global_position = origin


func _draw_icon(s: float) -> void:
	draw_circle(Vector2(-2.0 * s, 0.0), 6.0 * s, Color(0.65, 0.25, 0.2))
	draw_circle(Vector2(4.0 * s, 0.0), 3.5 * s, Color(0.5, 0.18, 0.15))
