extends Node2D

## 轻量一次性特效：圆环、折线、扇形挥砍。

var mode: String = "ring"
var color: Color = Color(1, 1, 1, 0.8)
var radius: float = 60.0
var duration: float = 0.3
var points: PackedVector2Array = PackedVector2Array()
var line_width: float = 4.0
var spread: float = 60.0

var _time: float = 0.0


func _ready() -> void:
	z_index = 5
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _time >= duration:
		queue_free()


func _draw() -> void:
	var k: float = clampf(_time / maxf(duration, 0.001), 0.0, 1.0)
	var c := color
	c.a = color.a * (1.0 - k)
	match mode:
		"line":
			if points.size() >= 2:
				draw_polyline(points, c, line_width, true)
		"arc":
			draw_arc(Vector2.ZERO, radius, -deg_to_rad(spread * 0.5), deg_to_rad(spread * 0.5), 24, c, line_width, true)
		_:
			var r: float = lerpf(radius * 0.35, radius, k)
			draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, c, line_width, true)
