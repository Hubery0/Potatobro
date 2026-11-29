extends Node2D

## 近战横扫特效：整片扇形区域先亮起，一道高光刃从一侧扫到另一侧。
##
## 用法：实例化后设置 radius / spread_deg / duration / color，再设置 rotation
## 让扇形朝向目标方向，放在玩家位置即可。

var radius: float = 130.0
var spread_deg: float = 110.0
var duration: float = 0.26
var color: Color = Color(1.0, 0.88, 0.62, 0.95)
var line_width: float = 8.0

var _time: float = 0.0


func _ready() -> void:
	add_to_group("slash_fx")
	z_index = 5
	# 加法混合，让扫痕在深色地面上发光
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _time >= duration:
		queue_free()


func _draw() -> void:
	var k: float = clampf(_time / maxf(duration, 0.001), 0.0, 1.0)
	var fade: float = 1.0 - k
	var half: float = deg_to_rad(spread_deg * 0.5)
	var ease_k: float = 1.0 - pow(1.0 - k, 2.0)
	var lead: float = lerpf(-half, half, ease_k)

	var inner: float = radius * 0.18
	var steps: int = 26

	# 1) 整片攻击范围先整体亮一下：一眼能看出「前方这一片都被扫到」
	for i in steps:
		var a0: float = lerpf(-half, half, float(i) / float(steps))
		var a1: float = lerpf(-half, half, float(i + 1) / float(steps))
		var p0: Vector2 = Vector2.RIGHT.rotated(a0)
		var p1: Vector2 = Vector2.RIGHT.rotated(a1)
		var ci: Color = Color(color.r, color.g, color.b, 0.04 * fade)
		var co: Color = Color(color.r, color.g, color.b, 0.20 * fade)
		draw_polygon(
			PackedVector2Array([p0 * inner, p1 * inner, p1 * radius, p0 * radius]),
			PackedColorArray([ci, ci, co, co]))

	# 2) 已经扫过的轨迹：越靠近当前刃越亮
	var inner_trail: float = radius * 0.3
	var trail_steps: int = 22
	for i in trail_steps:
		var t0: float = float(i) / float(trail_steps)
		var t1: float = float(i + 1) / float(trail_steps)
		var p0: Vector2 = Vector2.RIGHT.rotated(lerpf(-half, lead, t0))
		var p1: Vector2 = Vector2.RIGHT.rotated(lerpf(-half, lead, t1))
		var c0: Color = Color(color.r, color.g, color.b, (0.10 + 0.45 * t0) * fade)
		var c1: Color = Color(color.r, color.g, color.b, (0.10 + 0.45 * t1) * fade)
		var ci: Color = Color(color.r, color.g, color.b, 0.04 * fade)
		draw_polygon(
			PackedVector2Array([p0 * inner_trail, p1 * inner_trail, p1 * radius, p0 * radius]),
			PackedColorArray([ci, ci, c1, c0]))

	# 3) 整片范围的外圈，让边界更清楚
	draw_arc(Vector2.ZERO, radius, -half, half, 44,
		Color(color.r, color.g, color.b, 0.4 * fade), 3.0, true)

	# 4) 当前刃：白色高光 + 暖色光晕 + 内圈速度线
	var edge: float = 0.26
	draw_arc(Vector2.ZERO, radius * 0.93, lead - edge * 1.5, lead + edge * 1.5, 20,
		Color(color.r, color.g, color.b, 0.35 * fade), 26.0, true)
	draw_arc(Vector2.ZERO, radius * 0.99, lead - edge, lead + edge, 18,
		Color(1.0, 0.98, 0.92, 1.0 * fade), 14.0, true)
	draw_arc(Vector2.ZERO, radius * 0.78, lead - edge * 1.2, lead + edge * 1.2, 14,
		Color(1.0, 0.95, 0.82, 0.5 * fade), 4.0, true)
	draw_arc(Vector2.ZERO, inner_trail, lead - edge * 2.0, lead + edge * 2.0, 12,
		Color(1.0, 0.95, 0.85, 0.4 * fade), 3.0, true)
