extends Node2D

## 哨戒炮：落地后自动锁定范围内的敌人并旋转炮口，连发射击，到时间后消失。
## 落地时有展开动画和地面阴影/底座圈，玩家可以从炮台上方走过去（炮台 z 比玩家低）。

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
var _deploy_t: float = 0.0
var _dust_done: bool = false


func _ready() -> void:
	add_to_group("sentry")
	# 比玩家（z=3）低，玩家和炮台重合时人在炮台上面
	z_index = 2
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = TEX
	_sprite.scale = Vector2(_base_scale, _base_scale)
	add_child(_sprite)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	if not _dust_done:
		_dust_done = true
		_spawn_dust()
	_deploy_t += delta
	var dk: float = clampf(_deploy_t / 0.28, 0.0, 1.0)
	var grow: float = 0.55 + 0.45 * (1.0 - pow(1.0 - dk, 2.0))
	_recoil = maxf(_recoil - delta * 8.0, 0.0)
	_sprite.scale = Vector2(
		_base_scale * grow * (1.0 - 0.06 * _recoil),
		_base_scale * grow * (1.0 + 0.04 * _recoil))
	if _age > lifetime - 1.5:
		_sprite.modulate.a = 0.55 + 0.45 * sin(_age * 22.0)
	else:
		_sprite.modulate.a = minf(1.0, _deploy_t / 0.12)

	# 炮口朝目标方向旋转（素材炮口朝右上，所以要补 45°）
	var look := _nearest()
	if look != null:
		var want: float = (look.global_position - global_position).angle() + PI * 0.25
		_sprite.rotation = rotate_toward(_sprite.rotation, want, 10.0 * delta)

	_cd -= delta
	if _burst_left > 0:
		# 连发中：每隔 burst_interval 打一发
		_shot_cd -= delta
		if _shot_cd > 0.0:
			return
		var burst_target := _nearest()
		if burst_target == null:
			_burst_left = 0
			# 目标没了就很快重新找，不要空等一整轮
			_cd = 0.2
			return
		_fire(burst_target)
		_burst_left -= 1
		_shot_cd = burst_interval
		if _burst_left <= 0:
			_cd = fire_interval
		return
	if _cd > 0.0:
		return
	if look == null:
		# 没目标时短暂等待，敌人一进范围就能开火
		_cd = 0.2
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
	var parent := get_parent()
	if parent == null:
		return
	var muzzle: Vector2 = global_position + Vector2(24.0, -34.0).rotated(_sprite.rotation)
	var shot := PROJECTILE.instantiate() as Node2D
	shot.direction = dir
	shot.speed = 660.0
	shot.damage = damage
	shot.kind = "sentry"
	shot.radius = 7.0
	shot.lifetime = 1.2
	shot.bounds = bounds
	parent.add_child(shot)
	shot.global_position = muzzle
	_recoil = 1.0

	var fx := FX.instantiate() as Node2D
	fx.mode = "ring"
	fx.radius = 12.0
	fx.color = Color(1.0, 0.9, 0.5, 0.9)
	fx.line_width = 3.0
	fx.duration = 0.12
	parent.add_child(fx)
	fx.global_position = muzzle


## 落地时的灰尘圈，让炮台像“放”在地上而不是凭空出现。
func _spawn_dust() -> void:
	var parent := get_parent()
	if parent == null:
		return
	for i in 2:
		var fx := FX.instantiate() as Node2D
		fx.mode = "ring"
		fx.radius = 24.0 + 16.0 * float(i)
		fx.color = Color(0.78, 0.72, 0.6, 0.55 - 0.18 * float(i))
		fx.line_width = 3.0
		fx.duration = 0.35 + 0.12 * float(i)
		parent.add_child(fx)
		fx.global_position = global_position + Vector2(0.0, 12.0)


func _draw() -> void:
	# 地面阴影 + 底座圈，衬出炮台的体积
	var a: float = clampf(_deploy_t / 0.18, 0.0, 1.0)
	draw_colored_polygon(_ellipse_points(Vector2(0.0, 17.0), 42.0, 14.0),
		Color(0, 0, 0, 0.30 * a))
	draw_polyline(_closed(_ellipse_points(Vector2(0.0, 16.0), 40.0, 13.0)),
		Color(0.08, 0.07, 0.06, 0.35 * a), 2.0, true)


func _ellipse_points(center: Vector2, rx: float, ry: float, count: int = 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in count:
		var ang: float = TAU * float(i) / float(count)
		pts.append(center + Vector2(cos(ang) * rx, sin(ang) * ry))
	return pts


func _closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p)
	if out.size() > 0:
		out.append(out[0])
	return out
