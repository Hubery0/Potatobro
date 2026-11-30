extends Node2D

## 近战挥击/出拳的视觉：直接用武器贴图中的单只手套/匕首，向前快速伸出再收回。
## 左右手由 lateral（横向偏移）区分。

var texture: Texture2D = null
var direction: Vector2 = Vector2.RIGHT
var start_offset: float = 16.0
var distance: float = 46.0
var lateral: float = 0.0
var art_scale: float = 0.35
var duration: float = 0.15
var delay: float = 0.0
var color: Color = Color(1.0, 1.0, 1.0, 1.0)

var _time: float = 0.0
var _sprite: Sprite2D = null
var _perp := Vector2.ZERO


func _ready() -> void:
	add_to_group("melee_strike")
	z_index = 5
	if texture == null:
		queue_free()
		return
	_perp = direction.orthogonal()
	_sprite = Sprite2D.new()
	_sprite.texture = texture
	_sprite.scale = Vector2.ONE * art_scale
	_sprite.rotation = direction.angle()
	_sprite.modulate = color
	if delay > 0.0:
		_sprite.modulate.a = 0.0
	add_child(_sprite)


func _process(delta: float) -> void:
	_time += delta
	if _time < delay:
		return
	var t: float = _time - delay
	var k: float = clampf(t / maxf(duration, 0.001), 0.0, 1.0)
	# 先快速伸出，最后 45% 稍微回收并淡出
	var out_k: float = clampf(k / 0.55, 0.0, 1.0)
	var extend: float = 1.0 - pow(1.0 - out_k, 2.0)
	var pull_back: float = 0.0
	if k > 0.55:
		pull_back = (k - 0.55) / 0.45 * 7.0
	if _sprite != null:
		_sprite.position = direction * (start_offset + distance * extend - pull_back) + _perp * lateral
		_sprite.rotation = direction.angle() + sin(k * PI) * 0.06 * signf(lateral)
		_sprite.scale = Vector2.ONE * art_scale * (1.0 + 0.12 * (1.0 - k))
		_sprite.modulate.a = color.a * (1.0 - pow(k, 3.0))
	if t >= duration:
		queue_free()
