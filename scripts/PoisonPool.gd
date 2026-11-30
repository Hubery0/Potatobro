extends Node2D

## 毒池：毒液瓶落地后留下，持续对范围内的敌人造成伤害并轻微减速。
## 用压扁的椭圆贴图 + 地面阴影 + 边沿高光/气泡，让毒看起来是摊在地板上的。

const TEX := preload("res://assets/game/sprites/Fx/PoisonPool.png")

var radius: float = 64.0
var damage: int = 3
var duration: float = 3.0

var _age: float = 0.0
var _tick: float = 0.15
var _bubbles: Array = []


func _ready() -> void:
	add_to_group("poison_pool")
	z_index = 1
	for i in 6:
		_bubbles.append({
			"x": randf_range(-0.55, 0.55),
			"phase": randf(),
			"r": randf_range(1.8, 4.2),
		})


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= duration:
		queue_free()
		return
	queue_redraw()

	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.5
		for node in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(node) or not (node is Node2D):
				continue
			if not _inside(node.global_position):
				continue
			if node.has_method("take_damage"):
				node.take_damage(damage, false, false, true)
			if node.has_method("apply_slow"):
				node.apply_slow(0.15, 0.6)


func _draw() -> void:
	var k: float = clampf(_age / maxf(duration, 0.001), 0.0, 1.0)
	var alpha: float = minf(1.0, _age / 0.15)
	if k > 0.7:
		alpha *= clampf(1.0 - (k - 0.7) / 0.3, 0.0, 1.0)
	var ry: float = radius * 0.76

	# 地面阴影（稍微往下错开，看起来是贴在地上的）
	draw_colored_polygon(_ellipse_points(Vector2(0.0, 8.0), radius * 1.06, ry * 1.06),
		Color(0, 0, 0, 0.34 * alpha))
	# 池体：压扁成椭圆
	draw_texture_rect(TEX, Rect2(-radius, -ry, radius * 2.0, ry * 2.0), false,
		Color(1, 1, 1, 0.96 * alpha))
	# 底部内阴影 = 液体的厚度
	draw_polyline(_arc_points(Vector2.ZERO, radius * 0.94, ry * 0.94, 15.0, 165.0),
		Color(0.02, 0.06, 0.02, 0.35 * alpha), 4.0, true)
	# 外沿暗边 = 一点厚度
	draw_polyline(_closed(_ellipse_points(Vector2(0.0, 1.0), radius, ry)),
		Color(0.03, 0.08, 0.02, 0.85 * alpha), 3.0, true)
	# 顶面湿润反光
	draw_colored_polygon(
		_ellipse_points(Vector2(-radius * 0.22, -ry * 0.32), radius * 0.30, ry * 0.10),
		Color(0.75, 1.0, 0.6, 0.16 * alpha))
	# 上缘反光
	draw_polyline(_arc_points(Vector2.ZERO, radius * 0.78, ry * 0.78, 200.0, 340.0),
		Color(0.7, 1.0, 0.55, 0.22 * alpha), 2.0, true)
	# 表面气泡
	for b in _bubbles:
		var t: float = fmod(_age * 0.4 + float(b.get("phase", 0.0)), 1.0)
		var bx: float = float(b.get("x", 0.0)) * radius * 1.4
		var by: float = ry * 0.55 - t * ry * 0.85
		var br: float = float(b.get("r", 2.0)) * (1.0 - t * 0.45)
		draw_circle(Vector2(bx, by), br, Color(0.6, 0.95, 0.45, 0.35 * (1.0 - t) * alpha))
		draw_arc(Vector2(bx, by), br + 1.0, 0.0, TAU, 10,
			Color(0.08, 0.25, 0.06, 0.4 * (1.0 - t) * alpha), 1.0, true)


func _inside(pos: Vector2) -> bool:
	# 命中范围和压扁后的毒池形状一致（椭圆）
	var dx: float = pos.x - global_position.x
	var dy: float = pos.y - global_position.y
	var ry: float = radius * 0.76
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
