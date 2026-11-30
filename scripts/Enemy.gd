extends CharacterBody2D

signal died

const ENEMY_ORB := preload("res://scenes/EnemyOrb.tscn")

@export var speed: float = 80.0
@export var hp: int = 30
@export var max_hp: int = 30
@export var contact_damage: int = 10
@export var hit_cooldown: float = 0.5

# ---- 跑动动作（每种怪在 Main.ENEMY_VARIANTS 里单独调）----
## 每一步跳多高（像素；会按贴图缩放换算）。
@export var anim_hop: float = 4.5
## 步频倍率：越大步子越急。
@export var anim_rate: float = 1.0
## 起跳拉长 / 落地压扁的幅度倍率。
@export var anim_squash: float = 1.0
## 移动时左右摇摆的角度。
@export var anim_sway: float = 0.04
## 悬浮高度：>0 时离地飘着走（影子更淡）。
@export var anim_float: float = 0.0

# ---- 远程攻击（Main.ENEMY_VARIANTS 里给特定怪打开）----
## 是否发射红色光球。
@export var shot_enabled: bool = false
## 单颗光球伤害。
@export var shot_damage: int = 8
## 两次射击的间隔。
@export var shot_cooldown: float = 3.0
## 进入这个距离内才会开火。
@export var shot_range: float = 420.0
## 光球飞行速度。
@export var shot_speed: float = 240.0
## 开火前的蓄力（红色预警）时间。
@export var shot_windup: float = 0.5
## 想和玩家保持的距离：太近后退、太远靠近、这个区间内站着打。
@export var prefer_distance: float = 240.0

var _cooldown_left: float = 0.0
var _slow_left: float = 0.0
var _slow_factor: float = 1.0
const FREEZE_STACKS: int = 5
var _frost_stacks: int = 0
var _frost_decay: float = 0.0
var _freeze_left: float = 0.0
var _burn_left: float = 0.0
var _burn_tick: float = 0.0
var _burn_damage: int = 0
var _knockback: Vector2 = Vector2.ZERO
var _flash: float = 0.0
var _time: float = 0.0
var _bob_seed: float = 0.0
var _sprite: Sprite2D = null
var _shadow: Sprite2D = null
var _phase: float = 0.0
var _hop: float = 0.0
var _base_scale := Vector2.ONE
var _shadow_scale := Vector2.ONE
var _shadow_alpha: float = 0.3
var _shot_cd: float = 0.0
var _shot_charge: float = 0.0
var _spawn_t: float = 0.0
var _face_dx: float = 0.0


func _ready() -> void:
	add_to_group("enemies")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	hp = max_hp
	_bob_seed = randf() * TAU
	_shot_cd = randf_range(0.4, maxf(shot_cooldown, 0.7))
	_sprite = get_node_or_null("Sprite") as Sprite2D
	_shadow = get_node_or_null("Shadow") as Sprite2D
	if _sprite != null:
		_base_scale = _sprite.scale
	if _shadow != null:
		_shadow_scale = _shadow.scale
		_shadow_alpha = _shadow.modulate.a


func _physics_process(delta: float) -> void:
	_time += delta
	_flash = maxf(_flash - delta, 0.0)
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	if _slow_left > 0.0:
		_slow_left -= delta
		if _slow_left <= 0.0:
			_slow_factor = 1.0
	if _frost_decay > 0.0:
		_frost_decay -= delta
		if _frost_decay <= 0.0:
			_frost_stacks = 0
	if _freeze_left > 0.0:
		_freeze_left = maxf(_freeze_left - delta, 0.0)
	if _burn_left > 0.0:
		_burn_left -= delta
		_burn_tick -= delta
		if _burn_tick <= 0.0:
			_burn_tick = 0.5
			take_damage(maxi(_burn_damage, 1), false, true)
			if hp <= 0:
				return
		if _burn_left <= 0.0:
			_burn_damage = 0
	_knockback = _knockback.move_toward(Vector2.ZERO, 640.0 * delta)

	var player := get_tree().get_first_node_in_group("player") as Node2D
	var dir := Vector2.ZERO
	var dist: float = INF
	_face_dx = 0.0
	if is_instance_valid(player):
		var to_player: Vector2 = player.global_position - global_position
		dist = to_player.length()
		dir = to_player.normalized()
		_face_dx = to_player.x

	_update_shot(delta, player, dist)
	if _freeze_left > 0.0:
		dir = Vector2.ZERO
	elif _shot_charge > 0.0:
		dir = Vector2.ZERO
	elif shot_enabled and is_instance_valid(player):
		dir = _ranged_move(dir, dist)

	velocity = dir * speed * _slow_factor + _knockback
	move_and_slide()
	_touch_player()
	_animate(delta)
	queue_redraw()


## 远程怪：太近后退、太远靠近、舒服的距离内站桩输出。
func _ranged_move(dir: Vector2, dist: float) -> Vector2:
	if dist < prefer_distance * 0.8:
		return -dir
	if dist > shot_range:
		return dir
	return Vector2.ZERO


func _update_shot(delta: float, player: Node2D, dist: float) -> void:
	if not shot_enabled:
		return
	_shot_cd = maxf(_shot_cd - delta, 0.0)
	if _shot_charge > 0.0:
		_shot_charge = maxf(_shot_charge - delta, 0.0)
		if _shot_charge <= 0.0:
			_fire_orb(player)
		return
	if not is_instance_valid(player) or dist > shot_range:
		return
	if _shot_cd > 0.0:
		return
	_shot_charge = maxf(shot_windup, 0.12)
	_shot_cd = maxf(shot_cooldown, 0.6)


func _fire_orb(player: Node2D) -> void:
	if not is_instance_valid(player):
		return
	var world := get_tree().get_first_node_in_group("main")
	if world == null:
		world = get_parent()
	if world == null:
		return
	var orb = ENEMY_ORB.instantiate()
	orb.damage = shot_damage
	orb.speed = shot_speed
	var dir: Vector2 = (player.global_position - global_position).normalized()
	orb.direction = dir
	world.add_child(orb)
	orb.global_position = global_position + dir * 26.0


func _animate(delta: float) -> void:
	if _sprite == null:
		return
	var moving: bool = velocity.length() > 5.0
	var step: float = (delta * (8.0 + velocity.length() * 0.05) * anim_rate) if moving else (delta * 2.0)
	_phase += step
	var target_hop: float = absf(sin(_phase)) if moving else 0.0
	_hop = lerpf(_hop, target_hop, 1.0 - exp(-delta * 20.0))

	var amp: float = anim_hop * (_base_scale.x / 0.45)
	var squash: float = 0.06 * (1.0 - _hop) * anim_squash - 0.03 * _hop * anim_squash
	var stretch: float = -0.07 * (1.0 - _hop) * anim_squash + 0.05 * _hop * anim_squash
	# 出生时从 45% 弹到 100%，配合 × 闪烁的出现方式
	_spawn_t = minf(_spawn_t + delta, 0.18)
	var spawn_k: float = clampf(_spawn_t / 0.18, 0.0, 1.0)
	var spawn_scale: float = 0.45 + 0.55 * (1.0 - pow(1.0 - spawn_k, 2.0))
	_sprite.scale = Vector2(
		_base_scale.x * (1.0 + squash) * spawn_scale,
		_base_scale.y * (1.0 + stretch) * spawn_scale
	)
	_sprite.position = Vector2(0.0, -anim_float - _hop * amp + sin(_time * 3.0 + _bob_seed) * 0.3)
	_sprite.rotation = (sin(_phase) * anim_sway) if moving else 0.0

	if absf(velocity.x) > 4.0:
		_sprite.flip_h = velocity.x < 0.0
	elif shot_enabled and absf(_face_dx) > 1.0:
		_sprite.flip_h = _face_dx < 0.0

	if _shadow != null:
		_shadow.scale = Vector2(
			_shadow_scale.x * (1.0 - 0.12 * _hop) * spawn_scale,
			_shadow_scale.y * (1.0 - 0.12 * _hop) * spawn_scale
		)
		_shadow.modulate.a = _shadow_alpha * (1.0 - 0.3 * _hop) * (1.0 - clampf(anim_float / 24.0, 0.0, 0.55))

	if _flash > 0.0:
		_sprite.modulate = Color(1.9, 1.9, 1.9)
	elif _shot_charge > 0.0:
		# 蓄力时泛红，蓄满瞬间几乎白光
		var charge_k: float = 1.0 - _shot_charge / maxf(shot_windup, 0.01)
		_sprite.modulate = Color(1.0, 0.5 + 0.42 * charge_k, 0.45)
	elif _freeze_left > 0.0:
		_sprite.modulate = Color(0.62, 0.82, 1.2)
	elif _burn_left > 0.0:
		_sprite.modulate = Color(1.0, 0.72 + 0.06 * sin(_time * 24.0), 0.5)
	elif _slow_left > 0.0:
		_sprite.modulate = Color(0.75, 0.88, 1.0)
	else:
		_sprite.modulate = Color.WHITE


func _touch_player() -> void:
	if _cooldown_left > 0.0:
		return
	for i in get_slide_collision_count():
		var body := get_slide_collision(i).get_collider() as Node
		if body and body.is_in_group("player") and body.has_method("take_damage"):
			body.take_damage(contact_damage)
			_cooldown_left = hit_cooldown
			return


func take_damage(amount: int, crit: bool = false, burn: bool = false, poison: bool = false) -> void:
	if hp <= 0:
		return
	# 冻结目标受到额外伤害，方便近战/回旋镖补刀
	if _freeze_left > 0.0:
		amount = int(round(float(amount) * 1.3))
	hp -= amount
	_flash = 0.08
	var scene := get_tree().current_scene
	if scene != null and scene.has_method("play_sfx"):
		scene.call("play_sfx", "hit")
	var popup := get_tree().get_first_node_in_group("damage_popup")
	if burn and popup != null and popup.has_method("pop_burn"):
		popup.call("pop_burn", global_position + Vector2(0.0, -26.0), amount)
	elif poison and popup != null and popup.has_method("pop_poison"):
		popup.call("pop_poison", global_position + Vector2(0.0, -26.0), amount)
	elif popup != null and popup.has_method("pop_damage"):
		popup.call("pop_damage", global_position + Vector2(0.0, -26.0), amount, crit)
	if crit or hp <= 0:
		var m := get_tree().get_first_node_in_group("main")
		if m != null and m.has_method("feel_hit"):
			m.call("feel_hit", crit, hp <= 0)
	if hp <= 0:
		died.emit()
		queue_free()


func apply_slow(percent: float, duration: float) -> void:
	_slow_factor = minf(_slow_factor, clampf(1.0 - percent, 0.1, 1.0))
	_slow_left = maxf(_slow_left, duration)


## 冰霜：命中叠层，叠满 5 层后冻结；冻结期间不能移动/攻击，并受到 30% 额外伤害。
func apply_frost(stacks: int, freeze_time: float = 1.2) -> void:
	if hp <= 0 or stacks <= 0:
		return
	if _freeze_left > 0.0:
		return
	_frost_stacks += stacks
	_frost_decay = 2.6
	if _frost_stacks >= FREEZE_STACKS:
		_frost_stacks = 0
		_freeze_left = maxf(freeze_time, 0.4)
		_shot_charge = 0.0
		_flash = 0.05


func apply_knockback(impulse: Vector2) -> void:
	_knockback += impulse


## 被引力场拉向中心：每帧把击退速度设成朝向中心，形成持续吸附。
func pull_toward(center: Vector2, strength: float) -> void:
	var to := center - global_position
	if to.length() > 6.0:
		_knockback = to.normalized() * strength


## 点燃：每 0.5 秒跳一次伤害，重复命中会刷新时间并取更高的每跳伤害。
func apply_burn(amount: int, duration: float = 2.0) -> void:
	if hp <= 0 or amount <= 0:
		return
	_burn_damage = maxi(_burn_damage, amount)
	_burn_left = maxf(_burn_left, duration)
	if _burn_tick <= 0.0:
		_burn_tick = 0.2


func _draw() -> void:
	if _sprite == null:
		return
	if _freeze_left > 0.0:
		var r: float = 26.0 * (_base_scale.x / 0.45)
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 24, Color(0.6, 0.9, 1.0, 0.75), 3.0, true)
		draw_circle(Vector2.ZERO, r * 0.8, Color(0.5, 0.8, 1.0, 0.08))
	if _shot_charge > 0.0:
		# 开火预警：收缩的红环 + 核心聚光
		var charge_k: float = 1.0 - _shot_charge / maxf(shot_windup, 0.01)
		var ring_r: float = lerpf(44.0, 18.0, charge_k)
		draw_arc(Vector2.ZERO, ring_r, 0.0, TAU, 32, Color(1.0, 0.22, 0.15, 0.3 + 0.55 * charge_k), 3.0, true)
		draw_circle(Vector2.ZERO, 10.0 * charge_k, Color(1.0, 0.25, 0.2, 0.3 * charge_k))
	if hp < max_hp and hp > 0:
		var w: float = 24.0
		var top: float = -30.0 * (_base_scale.x / 0.45)
		draw_rect(Rect2(-w * 0.5, top, w, 4.0), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(-w * 0.5, top, w * float(hp) / float(max_hp), 4.0), Color(0.92, 0.4, 0.32))
