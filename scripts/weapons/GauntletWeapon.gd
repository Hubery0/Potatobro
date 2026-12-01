extends "res://scripts/weapons/Weapon.gd"

## 格斗拳套：贴脸快速连拳，范围短、出手快，附带击退。
## 每次攻击打出一组左右交替的两拳（A→B / B→A），用武器本地素材。

const STRIKE := preload("res://scenes/MeleeStrike.tscn")
const TEX_A := preload("res://assets/game/sprites/Fx/GauntletA.png")
const TEX_B := preload("res://assets/game/sprites/Fx/GauntletB.png")

var _hand: int = 0


func _init() -> void:
	kind = "gauntlet"
	display_name = "格斗拳套"
	base_damage = 3.5
	base_interval = 0.3


func _attack() -> void:
	var origin: Vector2 = player.global_position
	var aim: Vector2 = _aim()
	var reach: float = 96.0 * range_mult()
	var half: float = 38.0
	var lead: int = _hand
	for i in 2:
		var hand: int = (lead + i) % 2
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
			if is_instance_valid(node) and node.has_method("apply_knockback"):
				node.apply_knockback(aim * 55.0)
		var strike: Node2D = STRIKE.instantiate()
		strike.texture = TEX_A if hand == 0 else TEX_B
		strike.direction = aim
		strike.start_offset = 16.0
		strike.distance = 50.0 * range_mult()
		strike.lateral = -12.0 if hand == 0 else 12.0
		strike.art_scale = 0.36
		strike.duration = 0.15
		strike.delay = 0.075 * float(i)
		_world().add_child(strike)
		strike.global_position = origin
	_hand = 1 - _hand


func _draw_icon(s: float) -> void:
	draw_circle(Vector2(-2.0 * s, 0.0), 6.0 * s, Color(0.65, 0.25, 0.2))
	draw_circle(Vector2(4.0 * s, 0.0), 3.5 * s, Color(0.5, 0.18, 0.15))
