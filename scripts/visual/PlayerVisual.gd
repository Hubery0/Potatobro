extends Node2D

## 主角表现：土豆兄弟式弹跳步（上下跳 + 落地压扁 + 影子缩放）。

var player: Node2D = null
var sprite: Sprite2D = null
var shadow: Sprite2D = null
var _time: float = 0.0
var _phase: float = 0.0
var _hop: float = 0.0
var _base_scale := Vector2.ONE
var _shadow_scale := Vector2.ONE
var _shadow_alpha: float = 0.35
var _weapon_manager: Node2D = null


func _ready() -> void:
	player = get_parent()
	sprite = get_node_or_null("Sprite") as Sprite2D
	shadow = get_node_or_null("Shadow") as Sprite2D
	_weapon_manager = get_node_or_null("../WeaponManager") as Node2D
	if sprite != null:
		_base_scale = sprite.scale
	if shadow != null:
		_shadow_scale = shadow.scale
		_shadow_alpha = shadow.modulate.a
	z_index = 0


func _process(delta: float) -> void:
	_time += delta
	if sprite == null or player == null:
		return

	var velocity: Vector2 = player.get("velocity")
	var alive: bool = int(player.get("hp")) > 0
	var moving: bool = velocity.length() > 10.0 and alive
	_phase += delta * (14.0 if moving else 2.0)

	var target_hop: float = absf(sin(_phase)) if moving else 0.0
	_hop = lerpf(_hop, target_hop, 1.0 - exp(-delta * 22.0))
	var breathe: float = sin(_time * 2.4) * 0.012
	if not moving:
		breathe = sin(_time * 2.4) * 0.018

	var squash: float = 0.07 * (1.0 - _hop) - 0.04 * _hop
	var stretch: float = -0.08 * (1.0 - _hop) + 0.06 * _hop
	sprite.scale = Vector2(
		_base_scale.x * (1.0 + squash + breathe),
		_base_scale.y * (1.0 + stretch - breathe)
	)
	sprite.position = Vector2(0.0, -_hop * 6.0)
	sprite.rotation = (sin(_phase) * 0.05) if moving else 0.0

	var facing: Vector2 = player.get("facing")
	sprite.flip_h = facing.x < 0.0

	if _weapon_manager != null:
		_weapon_manager.position.y = -_hop * 3.0

	if shadow != null:
		shadow.scale = Vector2(
			_shadow_scale.x * (1.0 - 0.14 * _hop),
			_shadow_scale.y * (1.0 - 0.14 * _hop)
		)
		shadow.modulate.a = _shadow_alpha * (1.0 - 0.3 * _hop)

	if not alive:
		sprite.modulate = Color(0.55, 0.55, 0.55, 0.7)
		return

	var invuln: float = player.get("invuln_left")
	if invuln > 0.0:
		sprite.modulate = Color(1.0, 1.0, 1.0, 0.5 + 0.5 * absf(sin(_time * 28.0)))
	else:
		sprite.modulate = Color.WHITE
