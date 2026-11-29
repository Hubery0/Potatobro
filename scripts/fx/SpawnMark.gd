extends Node2D

## 刷怪预警：先在目标点闪一个红色 ×，闪烁几次后发出 finished，主场景再真正刷怪。
##
## Main.gd 里的用法：
##   var mark = SPAWN_MARK.instantiate()
##   mark.position = pos
##   mark.delay = 0.55
##   add_child(mark)
##   mark.finished.connect(_on_spawn_mark_done.bind(pos))

signal finished

@export var delay: float = 0.55
@export var mark_scale: float = 0.58
@export var tint: Color = Color(1.0, 0.24, 0.18, 1.0)

var _time: float = 0.0
var _sprite: Sprite2D = null


func _ready() -> void:
	add_to_group("spawn_mark")
	z_index = 6
	_sprite = get_node_or_null("Sprite") as Sprite2D
	if _sprite != null:
		_sprite.modulate = tint
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	var k: float = clampf(_time / maxf(delay, 0.05), 0.0, 1.0)
	# 越接近出现，闪得越急、越亮
	var blink_speed: float = 7.0 + 16.0 * k
	var blink: float = 0.5 + 0.5 * sin(_time * blink_speed * TAU)
	if _sprite != null:
		var alpha: float = 0.12 + 0.88 * blink * (0.5 + 0.5 * k)
		_sprite.modulate = Color(tint.r, tint.g, tint.b, alpha)
		var sc: float = mark_scale * (0.86 + 0.24 * blink + 0.12 * k)
		_sprite.scale = Vector2(sc, sc)
	queue_redraw()
	if _time >= delay:
		finished.emit()
		queue_free()
