extends Node2D

## 磁力枪的引力球：先朝目标飞一小段，然后展开引力场把周围的怪吸向中心。

const ORB_TEX := preload("res://assets/game/sprites/Projectiles/MagnetOrb.png")
const FIELD_TEX := preload("res://assets/game/sprites/Fx/GravityField.png")

var direction: Vector2 = Vector2.RIGHT
var speed: float = 520.0
var travel_time: float = 0.28
var field_time: float = 1.4
var radius: float = 150.0
var pull: float = 170.0
var tick_damage: int = 3
var bounds: Rect2 = Rect2(20.0, 20.0, 1560.0, 860.0)

var _age: float = 0.0
var _field_age: float = 0.0
var _tick: float = 0.0
var _orb: Sprite2D = null
var _field: Sprite2D = null
var _field_scale := Vector2.ONE


func _ready() -> void:
	add_to_group("magnet_field")
	z_index = 3
	_orb = Sprite2D.new()
	_orb.texture = ORB_TEX
	_orb.scale = Vector2(0.42, 0.42)
	add_child(_orb)
	_field = Sprite2D.new()
	_field.texture = FIELD_TEX
	_field_scale = Vector2.ONE * (radius * 2.0 / float(FIELD_TEX.get_width()))
	_field.scale = _field_scale
	_field.modulate = Color(1, 1, 1, 0)
	_field.visible = false
	add_child(_field)


func _physics_process(delta: float) -> void:
	if not _field.visible:
		_orb.rotation += 7.0 * delta
		global_position += direction * speed * delta
		_age += delta
		if _age >= travel_time or not bounds.grow(24.0).has_point(global_position):
			_open_field()
		return

	_field_age += delta
	var k: float = clampf(_field_age / maxf(field_time, 0.001), 0.0, 1.0)
	_field.rotation += 0.5 * delta
	var alpha: float = minf(1.0, _field_age / 0.12)
	if k > 0.72:
		alpha *= clampf(1.0 - (k - 0.72) / 0.28, 0.0, 1.0)
	_field.modulate.a = alpha * 0.95
	_field.scale = _field_scale * (1.0 + sin(_field_age * 9.0) * 0.025)

	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		if node.global_position.distance_to(global_position) > radius:
			continue
		if node.has_method("pull_toward"):
			node.pull_toward(global_position, pull)

	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.5
		for node in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(node) or not (node is Node2D):
				continue
			if node.global_position.distance_to(global_position) <= radius:
				if node.has_method("take_damage"):
					node.take_damage(tick_damage, false)

	if _field_age >= field_time:
		queue_free()


func _open_field() -> void:
	_orb.visible = false
	_field.visible = true
	_field_age = 0.0
	_tick = 0.15
