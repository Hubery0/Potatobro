extends CharacterBody2D
class_name Player

signal died
signal health_changed(hp: int, max_hp: int)

@export var speed: float = 200.0
@export var arena_bounds: Rect2 = Rect2(48.0, 72.0, 1504.0, 756.0)
@export var max_hp: int = 120

var hp: int = 120
var facing: Vector2 = Vector2.RIGHT
var invuln_left: float = 0.0
var debug_invincible: bool = false

var bonus_damage: float = 0.0
var bonus_attack_speed: float = 0.0
var bonus_move_speed: float = 0.0
var bonus_range: float = 0.0
var crit_chance: float = 0.05
var armor: int = 0
var dodge: float = 0.0
var luck: float = 0.0
var harvesting: float = 0.0
var regen: float = 0.0
var pickup_radius: float = 70.0
var passive: String = ""

var _slow_left: float = 0.0
var _slow_factor: float = 1.0
var _camera: Camera2D = null
var _shake_left: float = 0.0
var _shake_power: float = 0.0
var _regen_acc: float = 0.0


func _ready() -> void:
	add_to_group("player")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	hp = max_hp
	_camera = get_node_or_null("Camera2D")
	health_changed.emit(hp, max_hp)


func _physics_process(delta: float) -> void:
	_tick_timers(delta)
	if hp <= 0:
		velocity = Vector2.ZERO
		return

	var dir: Vector2 = _read_move_input()
	if dir != Vector2.ZERO:
		facing = dir
	if Profile.manual_aim:
		var to_mouse: Vector2 = get_global_mouse_position() - global_position
		if to_mouse.length() > 8.0:
			facing = to_mouse.normalized()
	velocity = dir * speed * (1.0 + bonus_move_speed) * _slow_factor
	move_and_slide()
	global_position = global_position.clamp(arena_bounds.position, arena_bounds.end)


func _tick_timers(delta: float) -> void:
	if invuln_left > 0.0:
		invuln_left = maxf(invuln_left - delta, 0.0)
	if _slow_left > 0.0:
		_slow_left -= delta
		if _slow_left <= 0.0:
			_slow_factor = 1.0
	if _shake_left > 0.0 and _camera != null:
		_shake_left -= delta
		var k: float = maxf(_shake_left / 0.25, 0.0)
		_camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_power * k
		if _shake_left <= 0.0:
			_camera.offset = Vector2.ZERO
	if hp > 0 and regen > 0.0:
		_regen_acc += regen * delta
		if _regen_acc >= 1.0:
			var add: int = int(_regen_acc)
			_regen_acc -= float(add)
			hp = mini(hp + add, max_hp)


func _read_move_input() -> Vector2:
	var dir := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		dir.y += 1.0
	return dir.normalized()


func is_alive() -> bool:
	return hp > 0


func take_damage(amount: int) -> void:
	if hp <= 0 or debug_invincible or invuln_left > 0.0:
		return
	if dodge > 0.0 and randf() < dodge:
		invuln_left = 0.2
		return
	var taken: int = maxi(amount - armor, 1)
	hp = maxi(hp - taken, 0)
	invuln_left = 0.8
	shake(5.0)
	var m := get_tree().get_first_node_in_group("main")
	if m != null and m.has_method("feel_player_hurt"):
		m.call("feel_player_hurt")
	health_changed.emit(hp, max_hp)
	if hp <= 0:
		died.emit()


func heal(amount: int) -> void:
	if hp <= 0:
		return
	hp = mini(hp + amount, max_hp)
	health_changed.emit(hp, max_hp)


func apply_slow(percent: float, duration: float) -> void:
	_slow_factor = clampf(1.0 - percent, 0.1, 1.0)
	_slow_left = duration


func shake(power: float = 5.0, duration: float = 0.25) -> void:
	_shake_power = maxf(_shake_power if _shake_left > 0.0 else 0.0, power)
	_shake_left = maxf(_shake_left, duration)


func apply_stat(key: String, value: float) -> void:
	match key:
		"max_hp":
			max_hp += int(value)
			hp += int(value)
		"damage":
			bonus_damage += value
		"attack_speed":
			bonus_attack_speed += value
		"move_speed":
			bonus_move_speed += value
		"range":
			bonus_range += value
		"crit":
			crit_chance = minf(crit_chance + value, 1.0)
		"armor":
			armor += int(value)
		"dodge":
			dodge = minf(dodge + value, 0.6)
		"luck":
			luck += value
		"harvesting":
			harvesting += value
		"regen":
			regen += value
		"pickup":
			pickup_radius += value
	health_changed.emit(hp, max_hp)


func apply_stats(stats: Dictionary) -> void:
	for key in stats:
		apply_stat(String(key), float(stats[key]))
