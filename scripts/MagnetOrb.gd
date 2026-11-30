extends Node2D

## 磁力枪的引力球：先朝目标飞一小段，然后展开引力场把周围的怪吸向中心。
## 引力场画成压扁的椭圆 + 阴影 + 暗色中心，看起来像地面上的一个漩涡。

const ORB_TEX := preload("res://assets/game/sprites/Projectiles/MagnetOrb.png")
const FIELD_TEX := preload("res://assets/game/sprites/Fx/GravityField.png")

var direction: Vector2 = Vector2.RIGHT
var speed: float = 520.0
var travel_time: float = 0.28
var field_time: float = 1.4
var radius: float = 100.0
var pull: float = 170.0
var tick_damage: int = 3
var bounds: Rect2 = Rect2(20.0, 20.0, 1560.0, 860.0)

var _age: float = 0.0
var _field_age: float = 0.0
var _tick: float = 0.0
var _orb: Sprite2D = null
var _field_open: bool = false
var _field_rot: float = 0.0


func _ready() -> void:
	add_to_group("magnet_field")
	z_index = 3
	_orb = Sprite2D.new()
	_orb.texture = ORB_TEX
	_orb.scale = Vector2(0.42, 0.42)
	add_child(_orb)


func _physics_process(delta: float) -> void:
	if not _field_open:
		_orb.rotation += 7.0 * delta
		global_position += direction * speed * delta
		_age += delta
		if _age >= travel_time or not bounds.grow(24.0).has_point(global_position):
			_open_field()
		return

	_field_age += delta
	_field_rot += 0.5 * delta
	queue_redraw()

	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		if not _inside(node.global_position):
			continue
		if node.has_method("pull_toward"):
			node.pull_toward(global_position, pull)

	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.5
		for node in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(node) or not (node is Node2D):
				continue
			if _inside(node.global_position):
				if node.has_method("take_damage"):
					node.take_damage(tick_damage, false)

	if _field_age >= field_time:
		queue_free()


func _open_field() -> void:
	_field_open = true
	_orb.visible = false
	z_index = 2
	_field_age = 0.0
	_tick = 0.15
	queue_redraw()


func _draw() -> void:
	if not _field_open:
		return
	var k: float = clampf(_field_age / maxf(field_time, 0.001), 0.0, 1.0)
	var alpha: float = minf(1.0, _field_age / 0.12)
	if k > 0.72:
		alpha *= clampf(1.0 - (k - 0.72) / 0.28, 0.0, 1.0)
	var ry: float = radius * 0.78

	# 地面阴影
	draw_colored_polygon(_ellipse_points(Vector2(0.0, 8.0), radius * 1.04, ry * 1.04),
		Color(0, 0, 0, 0.34 * alpha))
	# 漩涡贴图：旋转 + 压扁
	draw_set_transform(Vector2.ZERO, _field_rot, Vector2(1.0, 0.78))
	draw_texture_rect(FIELD_TEX, Rect2(-radius, -radius, radius * 2.0, radius * 2.0), false,
		Color(1, 1, 1, alpha * 0.9))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# 中心暗洞
	draw_colored_polygon(_ellipse_points(Vector2.ZERO, radius * 0.30, ry * 0.30),
		Color(0.06, 0.02, 0.14, 0.55 * alpha))
	# 内圈暗边（让外沿有厚度）
	draw_polyline(_closed(_ellipse_points(Vector2.ZERO, radius * 0.94, ry * 0.94)),
		Color(0.12, 0.05, 0.22, 0.55 * alpha), 4.0, true)
	# 外沿
	draw_polyline(_closed(_ellipse_points(Vector2(0.0, 1.0), radius, ry)),
		Color(0.15, 0.06, 0.28, 0.75 * alpha), 3.0, true)
	# 上缘高光
	draw_polyline(_arc_points(Vector2.ZERO, radius * 0.86, ry * 0.86, 205.0, 335.0),
		Color(0.75, 0.6, 1.0, 0.32 * alpha), 2.0, true)
	# 中心能量点
	draw_circle(Vector2.ZERO, maxf(radius * 0.05, 2.0), Color(0.9, 0.75, 1.0, 0.35 * alpha))


func _inside(pos: Vector2) -> bool:
	# 和压扁后的引力场形状一致（椭圆）
	var dx: float = pos.x - global_position.x
	var dy: float = pos.y - global_position.y
	var ry: float = radius * 0.78
	return (dx * dx) / (radius * radius) + (dy * dy) / (ry * ry) <= 1.0


func _ellipse_points(center: Vector2, rx: float, ry: float, count: int = 32) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in count:
		var a: float = TAU * float(i) / float(count)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p)
	if out.size() > 0:
		out.append(out[0])
	return out


func _arc_points(center: Vector2, rx: float, ry: float, from_deg: float, to_deg: float,
		count: int = 20) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in count + 1:
		var a: float = deg_to_rad(lerpf(from_deg, to_deg, float(i) / float(count)))
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts
