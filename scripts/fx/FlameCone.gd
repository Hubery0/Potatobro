extends Node2D

## 火焰喷射特效：把火焰锥贴图按射程缩放，从喷嘴朝目标方向喷出，带闪烁。

const TEX := preload("res://assets/game/sprites/Projectiles/FlameCone.png")

var radius: float = 130.0
var spread_deg: float = 48.0
var duration: float = 0.3
var color: Color = Color(1.0, 0.9, 0.72, 1.0)

var _time: float = 0.0
var _sprite: Sprite2D = null
var _base_scale := Vector2.ONE


func _ready() -> void:
	add_to_group("flame_fx")
	z_index = 4
	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.centered = false
	# 火焰锥的细尖在贴图左侧，把旋转轴放在喷口处
	_sprite.offset = Vector2(0.0, -TEX.get_height() * 0.5)
	# 拉长压扁，看起来像一道喷出去的火焰而不是一团
	_base_scale = Vector2(
		(radius * 1.35) / float(TEX.get_width()),
		(radius * 0.55) / float(TEX.get_height())
	)
	_sprite.scale = _base_scale
	_sprite.modulate = color
	add_child(_sprite)


func _process(delta: float) -> void:
	_time += delta
	var k: float = clampf(_time / maxf(duration, 0.001), 0.0, 1.0)
	if _sprite != null:
		var flicker: float = 1.0 + sin(_time * 70.0) * 0.07
		_sprite.scale = Vector2(
			_base_scale.x * flicker,
			_base_scale.y * (1.0 + sin(_time * 53.0 + 1.7) * 0.09)
		)
		_sprite.rotation = sin(_time * 41.0) * 0.035
		_sprite.modulate.a = color.a * (1.0 - k * k)
	if _time >= duration:
		queue_free()
