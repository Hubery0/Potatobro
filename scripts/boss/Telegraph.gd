extends Node2D

## 地面预警：位置固定在世界坐标，绘制形状并随剩余时间脉动。

var shape: String = "circle"
var radius: float = 60.0
var inner_radius: float = 0.0
var width: float = 80.0
var length: float = 400.0
var spread: float = 60.0
var duration: float = 1.0
var color: Color = Color(1.0, 0.8, 0.2, 0.45)

var _time: float = 0.0


func _ready() -> void:
	z_index = 1
	add_to_group("telegraph")
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _time >= duration:
		queue_free()


func _draw() -> void:
	var k: float = clampf(_time / maxf(duration, 0.001), 0.0, 1.0)
	var fill := color
	fill.a = color.a * (0.3 + 0.3 * k)
	var edge := color
	edge.a = minf(color.a + 0.5, 1.0)
	match shape:
		"line":
			draw_rect(Rect2(0.0, -width * 0.5, length * (0.8 + 0.2 * k), width), fill)
			draw_rect(Rect2(0.0, -width * 0.5, length, width), edge, false, 2.0)
		"cone":
			var pts := PackedVector2Array()
			pts.append(Vector2.ZERO)
			for i in 13:
				var a: float = deg_to_rad(-spread * 0.5 + spread * float(i) / 12.0)
				pts.append(Vector2.RIGHT.rotated(a) * radius * (0.85 + 0.15 * k))
			draw_colored_polygon(pts, fill)
			draw_line(Vector2.ZERO, Vector2.RIGHT.rotated(deg_to_rad(-spread * 0.5)) * radius, edge, 2.0, true)
			draw_line(Vector2.ZERO, Vector2.RIGHT.rotated(deg_to_rad(spread * 0.5)) * radius, edge, 2.0, true)
		"ring":
			var thick: float = maxf(radius - inner_radius, 2.0)
			draw_arc(Vector2.ZERO, (radius + inner_radius) * 0.5, 0.0, TAU, 64, fill, thick, true)
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, edge, 2.0, true)
			draw_arc(Vector2.ZERO, inner_radius, 0.0, TAU, 64, edge, 2.0, true)
		_:
			draw_circle(Vector2.ZERO, radius * (0.85 + 0.15 * k), fill)
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 40, edge, 2.0, true)
