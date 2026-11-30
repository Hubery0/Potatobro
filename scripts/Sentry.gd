extends Node2D

## 哨戒炮：落地后自动锁定范围内的敌人并射击，到时间后消失。

const PROJECTILE := preload("res://scenes/Projectile.tscn")
const FX := preload("res://scenes/Fx.tscn")
const TEX := preload("res://assets/game/sprites/Fx/SentryTurret.png")

var damage: int = 7
var lifetime: float = 9.0
var fire_interval: float = 1.5
var burst_count: int = 4
var burst_interval: float = 0.09
var range: float = 250.0
var bounds: Rect2 = Rect2(20.0, 20.0, 1560.0, 860.0)

var _age: float = 0.0
var _cd: float = 0.2
var _burst_left: int = 0
var _shot_cd: float = 0.0
var _sprite: Sprite2D = null
var _base_scale: float = 0.34
var _recoil: float = 0.0


func _ready() -> void:
	add_to_group("sentry")
	z_index = 3
	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.scale = Vector2(_base_scale, _base_scale)
	add_child(_sprite)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	# 快消失时闪烁
	if _age > lifetime - 1.5:
		_sprite.modulate.a = 0.55 + 0.45 * sin(_age * 22.0)
	_recoil = maxf(_recoil - delta * 8.0, 0.0)
	_sprite.scale = Vector2(_base_scale * (1.0 - 0.06 * _recoil), _base_scale * (1.0 + 0.04 * _recoil))

	_cd -= delta
	if _burst_left > 0:
		# 连发中：每隔 burst_interval 打一发
		_shot_cd -= delta
		if _shot_cd > 0.0:
			return
		var burst_target := _nearest()
		if burst_target == null:
			_burst_left = 0
			_cd = fire_interval
			return
		_fire(burst_target)
		_burst_left -= 1
		_shot_cd = burst_interval
		if _burst_left <= 0:
			_cd = fire_interval
		return
	if _cd > 0.0:
		return
	# 开始新一轮连发
	_burst_left = maxi(burst_count, 1)
	_shot_cd = 0.0


func _nearest() -> Node2D:
	var nearest: Node2D = null
	var best: float = range
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		var d: float = node.global_position.distance_to(global_position)
		if d <= best:
			best = d
			nearest = node
	return nearest


func _fire(target: Node2D) -> void:
	var dir: Vector2 = (target.global_position - global_position).normalized()
	var shot := PROJECTILE.instantiate() as Node2D
	shot.direction = dir
	shot.speed = 660.0
	shot.damage = damage
	shot.kind = "sentry"
	shot.radius = 7.0
	shot.lifetime = 1.2
	shot.bounds = bounds
	var parent := get_parent()
	if parent == null:
		return
	parent.add_child(shot)
	shot.global_position = global_position + dir * 26.0
	_recoil = 1.0

	var fx := FX.instantiate() as Node2D
	fx.mode = "ring"
	fx.radius = 12.0
	fx.color = Color(1.0, 0.9, 0.5, 0.9)
	fx.line_width = 3.0
	fx.duration = 0.12
	parent.add_child(fx)
	fx.global_position = shot.global_position
