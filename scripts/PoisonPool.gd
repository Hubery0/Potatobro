extends Node2D

## 毒池：毒液瓶落地后留下，持续对范围内的敌人造成伤害并轻微减速。

const TEX := preload("res://assets/game/sprites/Fx/PoisonPool.png")

var radius: float = 85.0
var damage: int = 3
var duration: float = 3.0

var _age: float = 0.0
var _tick: float = 0.15
var _sprite: Sprite2D = null


func _ready() -> void:
	add_to_group("poison_pool")
	z_index = 1
	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.scale = Vector2.ONE * (radius * 2.0 / float(TEX.get_width()))
	_sprite.modulate = Color(1, 1, 1, 0)
	add_child(_sprite)


func _physics_process(delta: float) -> void:
	_age += delta
	var k: float = clampf(_age / duration, 0.0, 1.0)
	var alpha: float = minf(1.0, _age / 0.18)
	if k > 0.7:
		alpha *= clampf(1.0 - (k - 0.7) / 0.3, 0.0, 1.0)
	_sprite.modulate.a = alpha
	_sprite.rotation += 0.08 * delta

	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.5
		for node in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(node) or not (node is Node2D):
				continue
			if node.global_position.distance_to(global_position) > radius:
				continue
			if node.has_method("take_damage"):
				node.take_damage(damage, false, false, true)
			if node.has_method("apply_slow"):
				node.apply_slow(0.15, 0.6)

	if _age >= duration:
		queue_free()
