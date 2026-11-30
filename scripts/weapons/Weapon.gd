extends Node2D

## 垃圾武器基类：Tier、属性缩放、冷却、索敌与武器图标。

const PROJECTILE := preload("res://scenes/Projectile.tscn")
const FX := preload("res://scenes/Fx.tscn")

const TIER_DMG := [1.0, 1.4, 1.85, 2.4]
const TIER_CD := [1.0, 0.93, 0.86, 0.8]

var kind: String = "can"
var display_name: String = "垃圾"
var base_damage: float = 6.0
var base_interval: float = 1.0
var tier: int = 1
var target: Node2D = null
var player: Node2D = null
var manager: Node2D = null

var _cooldown: float = 0.0
var _icon: Sprite2D = null


func _ready() -> void:
	manager = get_parent()
	if manager != null:
		player = manager.get("player")
	_build_icon()
	queue_redraw()


func _build_icon() -> void:
	if manager == null:
		return
	var art = manager.get("WEAPON_ART")
	if art == null or not art.has(kind):
		return
	var path: String = art[kind]["held"]
	var tex := load(path) as Texture2D
	if tex == null:
		return
	_icon = Sprite2D.new()
	_icon.name = "Held"
	_icon.texture = tex
	_icon.scale = Vector2(_held_scale(), _held_scale())
	_icon.rotation = position.angle()
	add_child(_icon)


## 挂头顶那格（第一把武器）缩小一点，别压住角色。
func _held_scale() -> float:
	var s: float = 0.16 + 0.015 * float(tier - 1)
	if position.y < -20.0:
		s *= 0.7
	return s


func _update_icon() -> void:
	if _icon == null:
		return
	var s: float = _held_scale()
	_icon.scale = Vector2(s, s)


func set_tier(value: int) -> void:
	tier = clampi(value, 1, 4)
	_update_icon()
	queue_redraw()


func upgrade() -> void:
	set_tier(tier + 1)


func set_target(enemy: Node2D) -> void:
	target = enemy


## 手动模式：鼠标瞄准、按住左键开火。
func manual() -> bool:
	return manager != null and manager.has_method("manual") and bool(manager.call("manual"))


func _fire_held() -> bool:
	return manager != null and manager.has_method("fire_held") and bool(manager.call("fire_held"))


func _can_manual_fire() -> bool:
	if not _fire_held():
		return false
	if not is_instance_valid(player):
		return false
	return int(player.get("hp")) > 0


func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	_update_held()
	_cooldown -= delta
	if _cooldown > 0.0:
		return
	if not _ready_to_fire():
		return
	_cooldown = cooldown_of()
	_attack()
	_play_attack_sfx()


func _play_attack_sfx() -> void:
	var scene := get_tree().current_scene
	if scene == null or not scene.has_method("play_sfx"):
		return
	match kind:
		"fork", "bone", "shell", "net", "tire":
			scene.call("play_sfx", "punch")
		_:
			scene.call("play_sfx", "shot")


func _update_held() -> void:
	if _icon == null:
		return
	var s: float = _held_scale()
	_icon.scale = Vector2(s, s)
	var aim_dir := position.normalized()
	if manual() and manager != null:
		var to_mouse: Vector2 = (manager.call("aim_world") as Vector2) - global_position
		if to_mouse.length() > 2.0:
			aim_dir = to_mouse.normalized()
	elif is_instance_valid(target):
		aim_dir = (target.global_position - global_position).normalized()
	if aim_dir == Vector2.ZERO:
		aim_dir = Vector2.RIGHT
	_icon.rotation = aim_dir.angle()
	_icon.flip_v = aim_dir.x < 0.0


func _ready_to_fire() -> bool:
	if manual():
		return _can_manual_fire()
	return is_instance_valid(target)


func _attack() -> void:
	pass


func _stat(stat_name: String) -> float:
	if not is_instance_valid(player):
		return 0.0
	return float(player.get(stat_name))


func damage_value(crit: bool = false) -> int:
	var mult: float = (1.0 + _stat("bonus_damage")) * float(TIER_DMG[tier - 1])
	if crit:
		mult *= 2.0
	return maxi(int(round(base_damage * mult)), 1)


## 掷一次攻击，同时返回是否暴击——伤害数字靠它上色。
func roll_hit() -> Dictionary:
	var crit: bool = randf() < _stat("crit_chance")
	return {"damage": damage_value(crit), "crit": crit}


func cooldown_of() -> float:
	var spd: float = 1.0 + _stat("bonus_attack_speed")
	return maxf(0.05, base_interval * float(TIER_CD[tier - 1]) / spd)


func range_mult() -> float:
	return 1.0 + _stat("bonus_range")


func _muzzle() -> Vector2:
	var dir := position.normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT
	return player.global_position + dir * 22.0


func _aim() -> Vector2:
	if manual() and manager != null:
		var to_mouse: Vector2 = (manager.call("aim_world") as Vector2) - _muzzle()
		if to_mouse.length() > 0.001:
			return to_mouse.normalized()
		return Vector2.RIGHT
	if not is_instance_valid(target):
		return Vector2.RIGHT
	return (target.global_position - _muzzle()).normalized()


func _world() -> Node:
	return get_tree().current_scene


func _spawn_shot(pos: Vector2, dir: Vector2, spd: float, dmg: int, shot_kind: String, opts: Dictionary = {}) -> Node2D:
	var shot := PROJECTILE.instantiate() as Node2D
	shot.direction = dir.normalized()
	shot.speed = spd
	shot.damage = dmg
	shot.kind = shot_kind
	for key in opts:
		shot.set(key, opts[key])
	_world().add_child(shot)
	shot.global_position = pos
	return shot


func _draw() -> void:
	if _icon == null:
		_draw_icon(1.0 + 0.12 * float(tier - 1))
	for i in tier:
		draw_circle(Vector2(-5.0 + i * 3.4, 18.0), 1.5, Color(1.0, 0.9, 0.55, 0.95))


func _draw_icon(_s: float) -> void:
	draw_circle(Vector2.ZERO, 6.0, Color(0.8, 0.8, 0.8))
