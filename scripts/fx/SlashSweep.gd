extends Node2D

## 长剑横扫：把长剑贴图放大，绕玩家从一侧扫到另一侧。
##
## 不再画扇形填充和多重虚影，只保留一把清楚的巨剑扫过。
## 用法：实例化后设置 radius / spread_deg / duration，再设置 rotation 朝向目标方向，
## 放在玩家位置即可。

const SWORD_TEX := "res://assets/game/sprites/Weapons/Melee/Weapon_sword.png"

var radius: float = 130.0
var spread_deg: float = 110.0
var duration: float = 0.28
var color: Color = Color(1.0, 1.0, 1.0, 1.0)

var _time: float = 0.0
var _sprite: Sprite2D = null


func _ready() -> void:
	add_to_group("slash_fx")
	z_index = 6
	var tex := load(SWORD_TEX) as Texture2D
	if tex == null:
		queue_free()
		return
	_sprite = Sprite2D.new()
	_sprite.texture = tex
	_sprite.centered = false
	# 以剑柄末端为旋转轴，剑身朝外
	_sprite.offset = Vector2(-26.0, -50.0)
	var s: float = (radius + 45.0) / 200.0
	_sprite.scale = Vector2(s, s)
	_sprite.modulate = color
	add_child(_sprite)


func _process(delta: float) -> void:
	_time += delta
	var k: float = clampf(_time / maxf(duration, 0.001), 0.0, 1.0)
	var half: float = deg_to_rad(spread_deg * 0.5)
	var ease_k: float = 1.0 - pow(1.0 - k, 2.0)
	if _sprite != null:
		_sprite.rotation = lerpf(-half, half, ease_k)
		var fade: float = 1.0 if k < 0.78 else clampf(1.0 - (k - 0.78) / 0.22, 0.0, 1.0)
		_sprite.modulate.a = color.a * fade
	if _time >= duration:
		queue_free()
